//! Modern Dynamics — the item and fluid pipes, their connections and attachments, as one
//! `impl Hooks`.
//!
//! Upstream a pipe is a block entity whose node keeps, per side, one attachment and the two
//! connection masks; the item host runs each extractor's operation every forty ticks, and the
//! fluid host moves millibuckets every tick into a combined network tank. Here the attachments
//! are the pipe block entity's saved masks, the connections are the block's six boolean
//! properties (recomputed in the pipe's own tick), the item pipe moves its batches through the
//! `horizon:items` capability and the fluid pipe keeps its own saved tank, moving through
//! `horizon:fluids`.
//!
//! The rules — the faces, the rates, the network walk, the destination order, the batch
//! budget and the tank arithmetic — live in [`runtime`] and are tested by `cargo test` without
//! the game. This file is only the game glue.
pub mod runtime;

use std::collections::BTreeSet;

use mod_api::{
    self, BlockEntityPart, BlockEntityRef, BlockEntityTickEvent, BlockEntityTicksEvent, BlockPart,
    BlockSide, BlockState, BlockUpdateFlags, Capability, CapabilityKey, Command,
    CommandArgumentValue, Compound, Direction, ENERGY, EnergyHandler, FLUIDS, Flow, FluidIdentity,
    FluidResource, FluidStack, Hand, Hooks, HostTransaction, ITEMS, Identifier, InteractionResult,
    ItemKey, ItemPlace, ItemResource, ItemStack, LevelRef, LevelTicksHost, ModEnergyBuffer,
    RegisterCommandsEvent, Registrar, RegistrationContext, ResourceHandler, RunModCommandEvent,
    ServerHost, Tag, Text, Transaction, UpdateShapeEvent, UseItemOnEvent, move_resources,
};

use runtime::{
    ADMIN_LEVEL, AttachmentKind, Attachments, CableTier, Endpoint, FACE_COUNT, FACE_NAMES, Face,
    Filter, FilterMode, Filters, ITEMS_PER_OPERATION, MAX_NETWORK_PIPES, Neighbour,
    OPERATION_TICK_DELAY, Pos, Reach, Tank, affordable, attractor_sources, clamp_energy,
    connection_bits, demote, destination_order, face_named, face_normal, fluid_distribution_order,
    grant_credit, is_connected, is_operation_tick, may_administer, phase_of, reachable, separate,
    spend_budget, step, transferable,
};
use runtime::{Blacklist, WrenchAction, opposite, wrench_action};

/// The item pipe block (and its item).
const PIPE: &str = "moderndynamics:item_pipe";
/// The fluid pipe block (and its item).
const FLUID_PIPE: &str = "moderndynamics:fluid_pipe";
/// The extractor attachment item.
const EXTRACTOR: &str = "moderndynamics:extractor";
/// The attractor attachment item.
const ATTRACTOR: &str = "moderndynamics:attractor";
/// The filter attachment item.
const FILTER: &str = "moderndynamics:filter";
/// The inhibitor attachment item.
const INHIBITOR: &str = "moderndynamics:inhibitor";
/// The wrench item: it toggles a pipe side's connection, takes an attachment off and
/// changes a placement when held in the off hand.
const WRENCH: &str = "moderndynamics:wrench";
/// The machine extender block (and its item): it forwards the block below's capability.
const MACHINE_EXTENDER: &str = "moderndynamics:machine_extender";
/// The five energy cables, weakest first: the block ids and the tier each carries.
const CABLES: [(&str, CableTier); 5] = [
    ("moderndynamics:lv_cable", CableTier::Lv),
    ("moderndynamics:mv_cable", CableTier::Mv),
    ("moderndynamics:hv_cable", CableTier::Hv),
    ("moderndynamics:ev_cable", CableTier::Ev),
    (
        "moderndynamics:superconductor_cable",
        CableTier::Superconductor,
    ),
];

/// What a pipe carries. The two hosts' networks never join upstream, so a pipe only
/// connects to its own kind and only reaches the matching capability.
#[derive(Clone, Copy, PartialEq, Eq)]
enum Medium {
    Item,
    Fluid,
}

impl Medium {
    /// The pipe block this medium's network is made of.
    const fn pipe_id(self) -> &'static str {
        match self {
            Medium::Item => PIPE,
            Medium::Fluid => FLUID_PIPE,
        }
    }

    /// The name the `/moderndynamics info` readout opens with.
    const fn title(self) -> &'static str {
        match self {
            Medium::Item => "Item Pipe",
            Medium::Fluid => "Fluid Pipe",
        }
    }
}

// The pipe's saved attachments are kept in the shapes a mod block entity's compound holds, as the
// retired bundle saved them: one `attachments` int, a bit per side.
//
// A compound's key type is UTF-16 and the API does not export it, so a key is taken from
// `Tag::String`'s own payload: the same conversion a mod's NBT string uses, with no name needed.

fn key_tag(name: &str) -> Tag {
    Tag::String(name.into())
}

fn tag<'a>(nbt: &'a Compound, name: &str) -> Option<&'a Tag> {
    let Tag::String(utf16) = key_tag(name) else {
        return None;
    };
    nbt.get(&utf16)
}

fn put(nbt: &mut Compound, name: &str, value: Tag) {
    if let Tag::String(utf16) = key_tag(name) {
        nbt.insert(utf16, value);
    }
}

fn drop_tag(nbt: &mut Compound, name: &str) {
    if let Tag::String(utf16) = key_tag(name) {
        nbt.remove(&utf16);
    }
}

fn int(nbt: &Compound, name: &str) -> Option<i32> {
    match tag(nbt, name) {
        Some(Tag::Int(value)) => Some(*value),
        _ => None,
    }
}

/// A pipe's saved attachments; a fresh pipe has none.
fn read_attachments(nbt: &Compound) -> Attachments {
    Attachments::from_saved(
        int(nbt, "attachments").unwrap_or(0),
        int(nbt, "attractors").unwrap_or(0),
        int(nbt, "filters").unwrap_or(0),
        int(nbt, "inhibitors").unwrap_or(0),
    )
}

fn write_attachments(nbt: &mut Compound, attachments: &Attachments) {
    put(nbt, "attachments", Tag::Int(attachments.extractor_mask()));
    put(nbt, "attractors", Tag::Int(attachments.attractor_mask()));
    put(nbt, "filters", Tag::Int(attachments.filter_mask()));
    put(nbt, "inhibitors", Tag::Int(attachments.inhibitor_mask()));
}

/// A pipe's saved connection blacklist; a fresh pipe has none.
fn read_blacklist(nbt: &Compound) -> Blacklist {
    Blacklist::from_saved(int(nbt, "connection_blacklist").unwrap_or(0))
}

fn write_blacklist(nbt: &mut Compound, blacklist: Blacklist) {
    put(nbt, "connection_blacklist", Tag::Int(blacklist.mask()));
}

/// A list of strings from a saved tag, dropping entries of other kinds.
fn string_list(nbt: &Compound, name: &str) -> Vec<String> {
    match tag(nbt, name) {
        Some(Tag::List(entries)) => entries
            .iter()
            .filter_map(|entry| match entry {
                Tag::String(id) => Some(id.to_string_lossy()),
                _ => None,
            })
            .collect(),
        _ => Vec::new(),
    }
}

/// The filter on each side that carries a filter attachment, as saved: a list
/// and a mode per side, so a side without one keeps the default.
fn read_filters(nbt: &Compound, attachments: &Attachments) -> Filters {
    let mut filters = Filters::new();
    for (face, name) in FACE_NAMES.iter().enumerate() {
        if attachments.kind(face) != Some(AttachmentKind::Filter) {
            continue;
        }
        let side = *name;
        let mode = match tag(nbt, &format!("filter_{side}_mode")) {
            Some(Tag::String(mode)) => Some(mode.to_string_lossy()),
            _ => None,
        };
        filters.set(
            face,
            Filter::from_saved(mode.as_deref(), string_list(nbt, &format!("filter_{side}"))),
        );
    }
    filters
}

/// Write every side's filter, dropping the saved keys of sides that no longer
/// carry a filter attachment.
fn write_filters(nbt: &mut Compound, attachments: &Attachments, filters: &Filters) {
    for (face, name) in FACE_NAMES.iter().enumerate() {
        let side = *name;
        drop_tag(nbt, &format!("filter_{side}"));
        drop_tag(nbt, &format!("filter_{side}_mode"));
        if attachments.kind(face) != Some(AttachmentKind::Filter) {
            continue;
        }
        let filter = filters.get(face);
        let mut items: Vec<Tag> = Vec::new();
        for id in filter.items() {
            items.push(Tag::String(id.as_str().into()));
        }
        put(nbt, &format!("filter_{side}"), Tag::List(items));
        put(
            nbt,
            &format!("filter_{side}_mode"),
            Tag::String(filter.mode().name().into()),
        );
    }
}

/// One move's filter, resolved: the listed items as the game's keys and which
/// side of the rule they are on. A side with no filter is the empty blacklist,
/// which takes everything.
#[derive(Default)]
struct Gate {
    keys: Vec<ItemKey>,
    whitelist: bool,
}

impl Gate {
    /// Whether `item` may pass: upstream `ItemCachedFilter.matchesItem`.
    fn accepts(&self, item: ItemKey) -> bool {
        let listed = self.keys.contains(&item);
        listed == self.whitelist
    }
}

/// One destination of an extraction: its index in the order, its handler and its filter.
type Target = (usize, Capability<dyn ResourceHandler<ItemResource>>, Gate);

/// One side's filter as a [`Gate`], its item ids resolved against the level.
fn gate_at(host: &mut dyn ServerHost, filters: &Filters, face: Face) -> Gate {
    let filter = filters.get(face);
    let mut gate = Gate {
        whitelist: filter.mode() == FilterMode::Whitelist,
        ..Gate::default()
    };
    for id in filter.items() {
        let Some(id) = Identifier::parse_namespaced(id) else {
            continue;
        };
        if let Some(key) = host.item_key(&id) {
            gate.keys.push(key);
        }
    }
    gate
}

/// The filter on each side of the pipe at `pos`, read from its saved compound.
fn filters_at(host: &mut dyn ServerHost, level: LevelRef, pos: Pos) -> Filters {
    pipe_at(host, level, pos, None)
        .and_then(|entity| entity.data(host))
        .map(|data| read_filters(&data, &read_attachments(&data)))
        .unwrap_or_default()
}

/// The (pipe, side) pairs of `pipes` whose attachment `pick` names; the ticked
/// pipe's mask is passed in because its entity is out of the world.
fn attachment_sites(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pipes: &[Pos],
    own_pos: Pos,
    own: &Attachments,
    pick: impl Fn(AttachmentKind) -> bool,
) -> BTreeSet<(Pos, Face)> {
    let mut sites = BTreeSet::new();
    for &pipe in pipes {
        let attachments = if pipe == own_pos {
            *own
        } else {
            attachments_at(host, level, pipe)
        };
        for face in 0..FACE_COUNT {
            if let Some(kind) = attachments.kind(face)
                && pick(kind)
            {
                sites.insert((pipe, face));
            }
        }
    }
    sites
}

/// The item a kind is placed with, and the item it drops as.
const fn item_of(kind: AttachmentKind) -> &'static str {
    match kind {
        AttachmentKind::Extractor => EXTRACTOR,
        AttachmentKind::Attractor => ATTRACTOR,
        AttachmentKind::Filter => FILTER,
        AttachmentKind::Inhibitor => INHIBITOR,
    }
}

/// The authoritative level the server ticks now: the one a block entity's tick belongs to (a
/// parked level's block entities are not ticked, and a client of a server ticks no level).
fn in_place_level(host: &mut dyn ServerHost) -> Option<LevelRef> {
    host.levels()
        .list_levels()
        .into_iter()
        .find(|level| level.in_place(host))
}

/// The pipe block entity at `pos`: of `medium`'s kind, or of either kind when `None`.
fn pipe_at(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    medium: Option<Medium>,
) -> Option<BlockEntityRef> {
    let block = level.block(host, pos)?;
    let id = block.id(host);
    let is_pipe = match medium {
        Some(medium) => id == medium.pipe_id(),
        None => id == PIPE || id == FLUID_PIPE,
    };
    is_pipe.then(|| host.block_entity(level, pos)).flatten()
}

/// The attachments the pipe at `pos` carries, read from its saved compound. The pipe being
/// ticked is out of the world, so a tick passes its own mask instead (see `own` in
/// [`pipe_tick`]).
fn attachments_at(host: &mut dyn ServerHost, level: LevelRef, pos: Pos) -> Attachments {
    pipe_at(host, level, pos, None)
        .and_then(|entity| entity.data(host))
        .map(|data| read_attachments(&data))
        .unwrap_or_default()
}

/// The connection blacklist the pipe at `pos` carries, from its saved compound.
fn blacklist_at(host: &mut dyn ServerHost, level: LevelRef, pos: Pos) -> Blacklist {
    pipe_at(host, level, pos, None)
        .and_then(|entity| entity.data(host))
        .map(|data| read_blacklist(&data))
        .unwrap_or_default()
}

/// What the block beside face `face` of the pipe at `pos` is, given that pipe's attachments and
/// connection blacklist. A side carrying one of the moving attachments does not continue into
/// another pipe (the port's rule for the extractor and attractor; see
/// `Attachments::blocks_pipe_connection`), so it can only be a container or nothing. A filter,
/// an inhibitor or a blacklisted side never continues. A side the wrench blacklisted is neither
/// a pipe continuation nor an inventory endpoint, as upstream's connection masks drop it.
fn neighbour(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
    attachments: &Attachments,
    blacklist: Blacklist,
    medium: Medium,
) -> Neighbour {
    if blacklist.blocked(face) {
        return Neighbour::Nothing;
    }
    let beside = step(pos, face);
    if !attachments.blocks_pipe_connection(face)
        && let Some(block) = level.block(host, beside)
        && block.id(host) == medium.pipe_id()
    {
        return Neighbour::Pipe;
    }
    if has_container(host, level, beside, face, medium) {
        Neighbour::Inventory
    } else {
        Neighbour::Nothing
    }
}

fn neighbours(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    attachments: &Attachments,
    blacklist: Blacklist,
    medium: Medium,
) -> [Neighbour; FACE_COUNT] {
    std::array::from_fn(|face| neighbour(host, level, pos, face, attachments, blacklist, medium))
}

/// Whether the block beside a pipe's face reaches a container of the pipe's medium.
fn has_container(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
    medium: Medium,
) -> bool {
    match medium {
        Medium::Item => container(host, level, pos, face, &ITEMS).is_some(),
        Medium::Fluid => container(host, level, pos, face, &FLUIDS).is_some(),
    }
}

/// A resource handler of the block beside face `face` of a pipe, if that block has one
/// reachable from the touching side: the pin's `ITEMS` capability (NeoForge's
/// `Capabilities.Item.BLOCK`) or `FLUIDS` one (`Capabilities.Fluid.BLOCK`).
fn container<R: 'static>(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
    key: &CapabilityKey<dyn ResourceHandler<R>>,
) -> Option<Capability<dyn ResourceHandler<R>>> {
    // The neighbour is reached through the side facing the pipe.
    let side = Direction::ALL[face].opposite();
    let handler = level.capability(host, key, pos, Some(side))?;
    (handler.size(host) > 0).then_some(handler)
}

/// Give the pipe at `pos` the drawn connection state `bits`, writing only the faces that
/// changed. The state is the block's six boolean properties, so the drawn arms follow it.
fn show_connections(host: &mut dyn ServerHost, level: LevelRef, pos: Pos, bits: u8) {
    for (face, name) in FACE_NAMES.iter().enumerate() {
        let want = if is_connected(bits, face) {
            "true"
        } else {
            "false"
        };
        if level.block_property(host, pos, name).as_deref() == Some(want) {
            continue;
        }
        // `UPDATE_CLIENTS`, as a crop's growth: the clients get the write and neighbours'
        // shapes update, without neighbour updates of their own.
        host.set_block_property_with(pos, name, want, BlockUpdateFlags::CLIENTS.bits());
    }
}

/// Every pipe reachable from `start` through pipe-to-pipe links, at most
/// [`MAX_NETWORK_PIPES`] of them: the same budget the runtime's walk keeps, so a
/// griefed or machine-built pipe line cannot make one operation walk it all. A set
/// answers membership, as the runtime's walk does.
fn network_of(
    host: &mut dyn ServerHost,
    level: LevelRef,
    start: Pos,
    own: &Attachments,
    own_blacklist: Blacklist,
    medium: Medium,
) -> Vec<Pos> {
    let mut found = vec![start];
    let mut seen: BTreeSet<Pos> = BTreeSet::new();
    seen.insert(start);
    let mut next = 0;
    while next < found.len() && found.len() < MAX_NETWORK_PIPES {
        let pos = found[next];
        next += 1;
        let attachments = if pos == start {
            *own
        } else {
            attachments_at(host, level, pos)
        };
        let blacklist = if pos == start {
            own_blacklist
        } else {
            blacklist_at(host, level, pos)
        };
        for face in 0..FACE_COUNT {
            let kind = neighbour(host, level, pos, face, &attachments, blacklist, medium);
            if kind != Neighbour::Pipe {
                continue;
            }
            let beside = step(pos, face);
            if seen.insert(beside) {
                found.push(beside);
                if found.len() == MAX_NETWORK_PIPES {
                    break;
                }
            }
        }
    }
    found.sort_unstable();
    found
}

/// The inventories the network's pipes reach, in pipe then face order. `own` is the ticked
/// pipe's mask, which its out-of-the-world entity cannot be read for. A side whose attachment
/// is an extractor is not an endpoint: its inventory is what that extractor takes from
/// (upstream's `allowsItemConnection`, false for a servo only).
fn endpoints(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pipes: &[Pos],
    own_pos: Pos,
    own: &Attachments,
    own_blacklist: Blacklist,
    medium: Medium,
) -> Vec<Endpoint> {
    let mut endpoints = Vec::new();
    for &pipe in pipes {
        let attachments = if pipe == own_pos {
            *own
        } else {
            attachments_at(host, level, pipe)
        };
        let blacklist = if pipe == own_pos {
            own_blacklist
        } else {
            blacklist_at(host, level, pipe)
        };
        for face in 0..FACE_COUNT {
            if !attachments.accepts_endpoints(face) {
                continue;
            }
            let kind = neighbour(host, level, pipe, face, &attachments, blacklist, medium);
            if kind == Neighbour::Inventory {
                endpoints.push(Endpoint { pipe, face });
            }
        }
    }
    endpoints
}

/// The pipe-to-pipe links of `pipes`, as (pipe, face) pairs the network walk follows.
fn pipe_links(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pipes: &[Pos],
    own_pos: Pos,
    own: &Attachments,
    own_blacklist: Blacklist,
    medium: Medium,
) -> BTreeSet<(Pos, Face)> {
    let mut links = BTreeSet::new();
    for &pipe in pipes {
        let attachments = if pipe == own_pos {
            *own
        } else {
            attachments_at(host, level, pipe)
        };
        let blacklist = if pipe == own_pos {
            own_blacklist
        } else {
            blacklist_at(host, level, pipe)
        };
        for face in 0..FACE_COUNT {
            let kind = neighbour(host, level, pipe, face, &attachments, blacklist, medium);
            if kind == Neighbour::Pipe {
                links.insert((pipe, face));
            }
        }
    }
    links
}

/// Run the extraction operations of the pipe at `pos` for this tick: each attached side that
/// reaches an inventory moves up to [`ITEMS_PER_OPERATION`] items into the network's other
/// endpoints, nearest first, one destination after another until the batch is spent. A
/// destination carrying a filter takes only what it lists, and one carrying an inhibitor is
/// tried after every plain one (upstream's endpoint filter and path weighting).
fn run_extractors(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    own: &Attachments,
    own_blacklist: Blacklist,
    own_filters: &Filters,
) {
    if (0..FACE_COUNT).all(|face| own.kind(face) != Some(AttachmentKind::Extractor)) {
        return;
    }
    let Some(game_time) = level.game_time(host) else {
        return;
    };
    let game_time = game_time.max(0) as u64;
    if !is_operation_tick(game_time, phase_of(pos)) {
        return;
    }
    // The extracting sides first: a pipe whose attachments all face air or another pipe has
    // no source, so it never builds the network at all (six neighbour reads instead of a walk).
    let mut sources: Vec<Face> = Vec::new();
    for face in 0..FACE_COUNT {
        if own.kind(face) != Some(AttachmentKind::Extractor) {
            continue;
        }
        let kind = neighbour(host, level, pos, face, own, own_blacklist, Medium::Item);
        if kind == Neighbour::Inventory {
            sources.push(face);
        }
    }
    if sources.is_empty() {
        return;
    }
    let pipes = network_of(host, level, pos, own, own_blacklist, Medium::Item);
    let endpoints = endpoints(host, level, &pipes, pos, own, own_blacklist, Medium::Item);
    // `reachable` takes a read-only predicate, so the links are worked out first: the
    // neighbour read needs the host mutably.
    let links = pipe_links(host, level, &pipes, pos, own, own_blacklist, Medium::Item);
    let reach = reachable(&pipes, pos, |pipe, face| links.contains(&(pipe, face)));
    // The inhibitor sides are worked out first, as `pipe_links` is: `demote`'s
    // predicate is read-only.
    let inhibitor_sites = attachment_sites(host, level, &pipes, pos, own, |kind| {
        kind == AttachmentKind::Inhibitor
    });
    for face in sources {
        let source = Endpoint { pipe: pos, face };
        let order = demote(
            destination_order(&reach, &endpoints, source),
            &endpoints,
            |pipe, site| inhibitor_sites.contains(&(pipe, site)),
        );
        if order.is_empty() {
            continue;
        }
        let Some(from) = container(host, level, step(pos, face), face, &ITEMS) else {
            continue;
        };
        let mut targets: Vec<Target> = Vec::new();
        for &index in &order {
            let endpoint = endpoints[index];
            let Some(to) = container(
                host,
                level,
                step(endpoint.pipe, endpoint.face),
                endpoint.face,
                &ITEMS,
            ) else {
                continue;
            };
            let gate = if endpoint.pipe == pos {
                gate_at(host, own_filters, endpoint.face)
            } else {
                let filters = filters_at(host, level, endpoint.pipe);
                gate_at(host, &filters, endpoint.face)
            };
            targets.push((index, to, gate));
        }
        if targets.is_empty() {
            continue;
        }
        spend_budget(ITEMS_PER_OPERATION, &order, |index, remaining| {
            let Some((_, to, gate)) = targets.iter().find(|(target, ..)| *target == index) else {
                return 0;
            };
            let accepts = |item: &ItemResource| gate.accepts(item.item());
            host.transaction(|host, tx| move_resources(host, &from, to, accepts, remaining, tx))
                .unwrap_or(0)
        });
    }
}

/// Run the attractor operations of the pipe at `pos` for this tick: each attractor side that
/// faces an inventory pulls up to [`ITEMS_PER_OPERATION`] items out of the network's other
/// inventories, nearest first, one source after another until the batch is spent (upstream's
/// `ItemHost.tickAttractor`, the reverse of the extractor).
fn run_attractors(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    own: &Attachments,
    own_blacklist: Blacklist,
    own_filters: &Filters,
) {
    if (0..FACE_COUNT).all(|face| own.kind(face) != Some(AttachmentKind::Attractor)) {
        return;
    }
    let Some(game_time) = level.game_time(host) else {
        return;
    };
    let game_time = game_time.max(0) as u64;
    if !is_operation_tick(game_time, phase_of(pos)) {
        return;
    }
    // Only an attractor whose side reaches an inventory has anywhere to put its batch.
    let mut targets: Vec<(Face, Capability<dyn ResourceHandler<ItemResource>>)> = Vec::new();
    for face in 0..FACE_COUNT {
        if own.kind(face) != Some(AttachmentKind::Attractor) {
            continue;
        }
        let kind = neighbour(host, level, pos, face, own, own_blacklist, Medium::Item);
        if kind != Neighbour::Inventory {
            continue;
        }
        if let Some(to) = container(host, level, step(pos, face), face, &ITEMS) {
            targets.push((face, to));
        }
    }
    if targets.is_empty() {
        return;
    }
    let pipes = network_of(host, level, pos, own, own_blacklist, Medium::Item);
    let endpoints = endpoints(host, level, &pipes, pos, own, own_blacklist, Medium::Item);
    let links = pipe_links(host, level, &pipes, pos, own, own_blacklist, Medium::Item);
    let reach = reachable(&pipes, pos, |pipe, face| links.contains(&(pipe, face)));
    // Which endpoint sides carry an attractor of their own: the predicate `attractor_sources`
    // takes is read-only, so the masks are worked out first, as `pipe_links` does. The
    // inhibitor sites demote their endpoints the same way.
    let attractor_sites = attachment_sites(host, level, &pipes, pos, own, |kind| {
        kind == AttachmentKind::Attractor
    });
    let inhibitor_sites = attachment_sites(host, level, &pipes, pos, own, |kind| {
        kind == AttachmentKind::Inhibitor
    });
    for (face, to) in &targets {
        let source = Endpoint {
            pipe: pos,
            face: *face,
        };
        let order = demote(
            attractor_sources(&reach, &endpoints, source, |pipe, site| {
                attractor_sites.contains(&(pipe, site))
            }),
            &endpoints,
            |pipe, site| inhibitor_sites.contains(&(pipe, site)),
        );
        spend_budget(ITEMS_PER_OPERATION, &order, |index, remaining| {
            let endpoint = endpoints[index];
            let Some(from) = container(
                host,
                level,
                step(endpoint.pipe, endpoint.face),
                endpoint.face,
                &ITEMS,
            ) else {
                return 0;
            };
            // The source side's filter gates what the attractor pulls, as upstream's
            // `endpointFilter` does; it is resolved before the transaction, whose
            // closure may not read the host.
            let gate = if endpoint.pipe == pos {
                gate_at(host, own_filters, endpoint.face)
            } else {
                let filters = filters_at(host, level, endpoint.pipe);
                gate_at(host, &filters, endpoint.face)
            };
            let accepts = |item: &ItemResource| gate.accepts(item.item());
            host.transaction(|host, tx| move_resources(host, &from, to, accepts, remaining, tx))
                .unwrap_or(0)
        });
    }
}

/// One server tick of a pipe: recompute its six connections, then let each attachment move
/// its batch — the item pipe's extractors out of their sides and attractors into theirs every
/// forty ticks; the fluid pipe's into and out of its own saved tank every tick.
fn pipe_tick(host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>, medium: Medium) {
    let Some(level) = in_place_level(host) else {
        return;
    };
    let pos = event.pos;
    let own = read_attachments(&event.entity.nbt);
    let own_filters = read_filters(&event.entity.nbt, &own);
    let mut own_blacklist = read_blacklist(&event.entity.nbt);
    let saved_blacklist = own_blacklist;
    // A neighbour pipe that blacklisted its facing side blocks ours too: upstream's
    // PipeItem.placeBlock copies the bit when a pipe is placed; here the pipe reconciles in its
    // tick, so it also survives a save. A wrench clears both sides at once, so this never
    // re-blocks a connection the player re-enabled.
    for face in 0..FACE_COUNT {
        let beside = step(pos, face);
        if pipe_at(host, level, beside, None).is_none() {
            continue;
        }
        if blacklist_at(host, level, beside).blocked(opposite(face)) {
            own_blacklist.block(face);
        }
    }
    if own_blacklist != saved_blacklist {
        write_blacklist(&mut event.entity.nbt, own_blacklist);
    }
    let bits = connection_bits(neighbours(host, level, pos, &own, own_blacklist, medium));
    show_connections(host, level, pos, bits);
    // The transfer reads the saved mask, so the tick's nbt snapshot is taken before any
    // property write: the attachment masks themselves are not changed by a tick.
    match medium {
        Medium::Item => {
            run_extractors(host, level, pos, &own, own_blacklist, &own_filters);
            run_attractors(host, level, pos, &own, own_blacklist, &own_filters);
        }
        Medium::Fluid => {
            let mut tank = read_tank(&event.entity.nbt);
            let mut extract_credit = credit(&event.entity.nbt, "extract_credit");
            let mut attract_credit = credit(&event.entity.nbt, "attract_credit");
            run_fluid_attachments(
                host,
                level,
                pos,
                &own,
                own_blacklist,
                &mut tank,
                &mut extract_credit,
                &mut attract_credit,
            );
            write_tank(&mut event.entity.nbt, &tank, extract_credit, attract_credit);
        }
    }
}

/// The pipe's saved fluid: one variant and an amount, clamped to the capacity.
fn read_tank(nbt: &Compound) -> Tank {
    let fluid = match tag(nbt, "fluid") {
        Some(Tag::String(id)) => {
            let id = id.to_string_lossy();
            (!id.is_empty()).then_some(id)
        }
        _ => None,
    };
    let amount = int(nbt, "amount").unwrap_or(0).max(0) as u32;
    Tank::from_saved(fluid, amount)
}

/// Write the pipe's fluid and its banked transfer allowances back into its saved compound.
fn write_tank(nbt: &mut Compound, tank: &Tank, extract_credit: u32, attract_credit: u32) {
    match tank.fluid() {
        Some(fluid) => put(nbt, "fluid", Tag::String(fluid.into())),
        None => drop_tag(nbt, "fluid"),
    }
    put(nbt, "amount", Tag::Int(tank.amount() as i32));
    put(nbt, "extract_credit", Tag::Int(extract_credit as i32));
    put(nbt, "attract_credit", Tag::Int(attract_credit as i32));
}

/// One side's banked transfer allowance, from the pipe's saved compound.
fn credit(nbt: &Compound, name: &str) -> u32 {
    int(nbt, name).unwrap_or(0).max(0) as u32
}

/// The saved id of a fluid identity: its canonical id, or an unresolved name verbatim.
fn fluid_id(host: &mut dyn ServerHost, fluid: FluidIdentity) -> String {
    match fluid {
        FluidIdentity::Resolved(key) => key.id(host),
        FluidIdentity::Unresolved(handle) => host.unresolved_fluid_id(handle),
        _ => String::new(),
    }
}

/// Move what the banked credit, the source and the tank's room allow out of `from` into
/// `tank`, one tank index at a time. Each take is its own transaction, so a refused move
/// leaves the source as it was.
fn pull_fluid(
    host: &mut dyn ServerHost,
    from: &Capability<dyn ResourceHandler<FluidResource>>,
    tank: &mut Tank,
    credit: &mut u32,
) {
    for index in 0..from.size(host) {
        let Some(resource) = from.resource(host, index) else {
            continue;
        };
        let id = fluid_id(host, *resource.fluid());
        if id.is_empty() {
            continue;
        }
        let want = affordable(*credit, from.amount(host, index), tank.free());
        if want == 0 {
            continue;
        }
        let took = host
            .transaction(|host, tx| Ok::<u32, ()>(from.extract(host, tx, index, &resource, want)))
            .unwrap_or(0);
        if took == 0 {
            continue;
        }
        tank.insert(&id, took);
        *credit -= took;
    }
}

/// Push `tank`'s fluid into the network's endpoint tanks, attractor sides first (upstream
/// fills attractors before the other endpoints), nearest first inside each group, until the
/// tank is empty or every endpoint refused.
fn distribute_fluid(
    host: &mut dyn ServerHost,
    level: LevelRef,
    endpoints: &[Endpoint],
    reach: &Reach,
    attractor_sites: &BTreeSet<(Pos, Face)>,
    tank: &mut Tank,
) {
    let Some(fluid) = tank.fluid().map(str::to_owned) else {
        return;
    };
    let Some(key) = host.fluid_key(&fluid) else {
        return;
    };
    let resource = FluidResource::of(&FluidStack::new(key, 1));
    let order = fluid_distribution_order(reach, endpoints, |pipe, face| {
        attractor_sites.contains(&(pipe, face))
    });
    for index in order {
        if tank.is_empty() {
            break;
        }
        let endpoint = endpoints[index];
        let Some(to) = container(
            host,
            level,
            step(endpoint.pipe, endpoint.face),
            endpoint.face,
            &FLUIDS,
        ) else {
            continue;
        };
        let want = tank.amount();
        let took = host
            .transaction(|host, tx| Ok::<u32, ()>(to.insert_any(host, tx, &resource, want)))
            .unwrap_or(0);
        tank.extract(took);
    }
}

/// Run the fluid operations of the pipe at `pos` for this tick: fill the pipe's tank from its
/// extractor sides and from the network for its attractors, then push the tank back out to
/// the network's tanks (upstream `FluidCache.doTick`, with the pipe's own tank as the share of
/// the combined network storage this pipe carries).
#[expect(
    clippy::too_many_arguments,
    reason = "one pipe's tick: its place, what it carries, its tank and two allowances"
)]
fn run_fluid_attachments(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    own: &Attachments,
    own_blacklist: Blacklist,
    tank: &mut Tank,
    extract_credit: &mut u32,
    attract_credit: &mut u32,
) {
    if own.is_empty() {
        return;
    }
    let pipes = network_of(host, level, pos, own, own_blacklist, Medium::Fluid);
    let endpoints = endpoints(host, level, &pipes, pos, own, own_blacklist, Medium::Fluid);
    let links = pipe_links(host, level, &pipes, pos, own, own_blacklist, Medium::Fluid);
    let reach = reachable(&pipes, pos, |pipe, face| links.contains(&(pipe, face)));
    // Which endpoint sides carry an attractor of their own: the predicate is read-only.
    let mut attractor_sites: BTreeSet<(Pos, Face)> = BTreeSet::new();
    for &pipe in &pipes {
        let attachments = if pipe == pos {
            *own
        } else {
            attachments_at(host, level, pipe)
        };
        for face in 0..FACE_COUNT {
            if attachments.kind(face) == Some(AttachmentKind::Attractor) {
                attractor_sites.insert((pipe, face));
            }
        }
    }
    for face in 0..FACE_COUNT {
        if own.kind(face) != Some(AttachmentKind::Extractor) {
            continue;
        }
        *extract_credit = grant_credit(*extract_credit);
        let Some(from) = container(host, level, step(pos, face), face, &FLUIDS) else {
            continue;
        };
        pull_fluid(host, &from, tank, extract_credit);
    }
    for face in 0..FACE_COUNT {
        if own.kind(face) != Some(AttachmentKind::Attractor) {
            continue;
        }
        *attract_credit = grant_credit(*attract_credit);
        let source = Endpoint { pipe: pos, face };
        let order = attractor_sources(&reach, &endpoints, source, |pipe, site| {
            attractor_sites.contains(&(pipe, site))
        });
        for index in order {
            if *attract_credit == 0 {
                break;
            }
            let endpoint = endpoints[index];
            let Some(from) = container(
                host,
                level,
                step(endpoint.pipe, endpoint.face),
                endpoint.face,
                &FLUIDS,
            ) else {
                continue;
            };
            pull_fluid(host, &from, tank, attract_credit);
        }
    }
    distribute_fluid(host, level, &endpoints, &reach, &attractor_sites, tank);
}

// ---------------------------------------------------------------------------
// The energy cables: one buffer per cable, one network per tier, machines at the sides
// ---------------------------------------------------------------------------

/// The tier a block id names, if it is one of the five cables.
fn cable_tier(id: &str) -> Option<CableTier> {
    CABLES
        .iter()
        .find(|(name, _)| *name == id)
        .map(|(_, tier)| *tier)
}

/// The energy handler of the block beside face `face` of `pos`, reached from the touching
/// side (the pin's `horizon:energy`, NeoForge's `Capabilities.Energy.BLOCK`).
fn energy_at(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
) -> Option<Capability<dyn EnergyHandler>> {
    let side = Direction::ALL[face].opposite();
    level.capability(host, &ENERGY, pos, Some(side))
}

/// What one side of an energy cable reaches: another cable of the same tier continues the
/// network, a block with an energy handler is a machine, anything else is not connected.
fn cable_neighbour(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
    tier: CableTier,
) -> Neighbour {
    let beside = step(pos, face);
    if let Some(block) = level.block(host, beside)
        && cable_tier(&block.id(host)) == Some(tier)
    {
        return Neighbour::Pipe;
    }
    if energy_at(host, level, beside, face).is_some() {
        Neighbour::Inventory
    } else {
        Neighbour::Nothing
    }
}

/// Every cable of `tier` reachable from `start` through same-tier links, at most
/// [`MAX_NETWORK_PIPES`] of them (the same walk and budget as the item and fluid pipes).
fn cable_network(
    host: &mut dyn ServerHost,
    level: LevelRef,
    start: Pos,
    tier: CableTier,
) -> Vec<Pos> {
    let mut found = vec![start];
    let mut seen: BTreeSet<Pos> = BTreeSet::new();
    seen.insert(start);
    let mut next = 0;
    while next < found.len() && found.len() < MAX_NETWORK_PIPES {
        let pos = found[next];
        next += 1;
        for face in 0..FACE_COUNT {
            if cable_neighbour(host, level, pos, face, tier) != Neighbour::Pipe {
                continue;
            }
            let beside = step(pos, face);
            if seen.insert(beside) {
                found.push(beside);
                if found.len() == MAX_NETWORK_PIPES {
                    break;
                }
            }
        }
    }
    found.sort_unstable();
    found
}

/// The energy a cable saves in its block entity's compound (`energy`, the key the pin's
/// default energy buffer reads).
fn cable_energy(host: &mut dyn ServerHost, level: LevelRef, pos: Pos) -> u32 {
    host.block_entity(level, pos)
        .and_then(|entity| entity.data(host))
        .map(|data| int(&data, "energy").unwrap_or(0).max(0) as u32)
        .unwrap_or(0)
}

/// Write a cable's saved energy (the network's share of it).
fn write_cable_energy(host: &mut dyn ServerHost, level: LevelRef, pos: Pos, energy: u32) -> bool {
    let Some(entity) = host.block_entity(level, pos) else {
        return false;
    };
    let Some(mut data) = entity.data(host) else {
        return false;
    };
    put(&mut data, "energy", Tag::Int(energy as i32));
    entity.replace_data(host, data).is_ok()
}

/// The machine sides of a cable network: every face of a network cable that reaches an
/// energy handler which is not a same-tier cable, in network then face order.
fn cable_endpoints(
    host: &mut dyn ServerHost,
    level: LevelRef,
    network: &[Pos],
    tier: CableTier,
) -> Vec<Capability<dyn EnergyHandler>> {
    let mut endpoints = Vec::new();
    for &pipe in network {
        for face in 0..FACE_COUNT {
            if cable_neighbour(host, level, pipe, face, tier) != Neighbour::Inventory {
                continue;
            }
            if let Some(handler) = energy_at(host, level, step(pipe, face), face) {
                endpoints.push(handler);
            }
        }
    }
    endpoints
}

/// Run the energy network the cable at `pos` belongs to, once per tick: the network's
/// lowest cable does the work for all of them (upstream's `EnergyCache` is one storage per
/// network). It first pulls from the machine sides into the network while it has room, then
/// pushes the network's energy back into them, then separates what is left across the
/// cables by capacity (upstream `EnergyCache.doTick` with `doSeparate`).
fn run_energy(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    tier: CableTier,
    nbt: &mut Compound,
) {
    let network = cable_network(host, level, pos, tier);
    if network.first() != Some(&pos) {
        return;
    }
    let capacity = tier.capacity();
    let total_capacity = capacity.saturating_mul(network.len() as u32);
    let saved: Vec<u32> = network
        .iter()
        .map(|&pipe| {
            if pipe == pos {
                clamp_energy(int(nbt, "energy").unwrap_or(0), capacity)
            } else {
                cable_energy(host, level, pipe).min(capacity)
            }
        })
        .collect();
    let mut stored: u32 = saved.iter().sum();
    let endpoints = cable_endpoints(host, level, &network, tier);
    for endpoint in &endpoints {
        let room = total_capacity.saturating_sub(stored);
        if room == 0 {
            break;
        }
        let want = transferable(tier.transfer(), endpoint.amount(host), room);
        if want == 0 {
            continue;
        }
        let took = host
            .transaction(|host, tx| Ok::<u32, ()>(endpoint.extract(host, tx, want)))
            .unwrap_or(0);
        stored = stored.saturating_add(took.min(room));
    }
    for endpoint in &endpoints {
        if stored == 0 {
            break;
        }
        let room = endpoint
            .capacity(host)
            .saturating_sub(endpoint.amount(host));
        let want = transferable(tier.transfer(), stored, room);
        if want == 0 {
            continue;
        }
        let gave = host
            .transaction(|host, tx| Ok::<u32, ()>(endpoint.insert(host, tx, want)))
            .unwrap_or(0);
        stored = stored.saturating_sub(gave.min(stored));
    }
    let capacities = vec![capacity; network.len()];
    let shares = separate(stored, &capacities);
    for (index, &pipe) in network.iter().enumerate() {
        let share = shares[index];
        if pipe == pos {
            put(nbt, "energy", Tag::Int(share as i32));
        } else if share != saved[index] {
            write_cable_energy(host, level, pipe, share);
        }
    }
}

/// One tick of an energy cable: refresh its six connections, then run its network's
/// operation.
fn cable_tick(host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
    let Some(level) = in_place_level(host) else {
        return;
    };
    let pos = event.pos;
    let Some(tier) = level
        .block(host, pos)
        .and_then(|block| cable_tier(&block.id(host)))
    else {
        return;
    };
    let neighbours: [Neighbour; FACE_COUNT] =
        std::array::from_fn(|face| cable_neighbour(host, level, pos, face, tier));
    show_connections(host, level, pos, connection_bits(neighbours));
    run_energy(host, level, pos, tier, &mut event.entity.nbt);
}

// ---------------------------------------------------------------------------
// The machine extender: the block below's capability, answered on its own sides
// ---------------------------------------------------------------------------

/// How far a machine extender column is followed down before giving up.
const MAX_EXTENDER_DEPTH: u32 = 64;

/// The handler `key` answers at `at`, looking through a column of machine extenders to
/// the block under its bottom one. Upstream's `MachineExtenderBlockEntity.forwardApi`
/// queries `getBlockPos().below()` with the direction it was asked about.
fn extended_handler<T: ?Sized + 'static>(
    host: &mut dyn ServerHost,
    at: BlockSide,
    key: &CapabilityKey<T>,
) -> Option<Capability<T>> {
    let BlockSide { level, pos, side } = at;
    let mut pos = pos;
    for _ in 0..MAX_EXTENDER_DEPTH {
        let below = [pos[0], pos[1] - 1, pos[2]];
        let block = level.block(host, below)?;
        if block.id(host) != MACHINE_EXTENDER {
            return level.capability(host, key, below, side);
        }
        pos = below;
    }
    None
}

/// An energy handler passed through a machine extender: every call goes to the handler
/// the extended block answered.
struct ForwardedEnergy(Capability<dyn EnergyHandler>);

impl EnergyHandler for ForwardedEnergy {
    fn amount(&self, host: &mut dyn ServerHost) -> u32 {
        self.0.amount(host)
    }
    fn capacity(&self, host: &mut dyn ServerHost) -> u32 {
        self.0.capacity(host)
    }
    fn insert(&self, host: &mut dyn ServerHost, tx: &Transaction, amount: u32) -> u32 {
        self.0.insert(host, tx, amount)
    }
    fn extract(&self, host: &mut dyn ServerHost, tx: &Transaction, amount: u32) -> u32 {
        self.0.extract(host, tx, amount)
    }
}

/// A resource handler passed through a machine extender, the same way.
struct ForwardedResource<R>(Capability<dyn ResourceHandler<R>>);

impl<R> ResourceHandler<R> for ForwardedResource<R> {
    fn set_max_stack_size(&self, host: &mut dyn ServerHost, tx: &Transaction, limit: u32) -> bool {
        self.0.set_max_stack_size(host, tx, limit)
    }
    fn size(&self, host: &mut dyn ServerHost) -> usize {
        self.0.size(host)
    }
    fn resource(&self, host: &mut dyn ServerHost, index: usize) -> Option<R> {
        self.0.resource(host, index)
    }
    fn amount(&self, host: &mut dyn ServerHost, index: usize) -> u32 {
        self.0.amount(host, index)
    }
    fn capacity(&self, host: &mut dyn ServerHost, index: usize, resource: &R) -> u32 {
        self.0.capacity(host, index, resource)
    }
    fn is_valid(&self, host: &mut dyn ServerHost, index: usize, resource: &R) -> bool {
        self.0.is_valid(host, index, resource)
    }
    fn insert(
        &self,
        host: &mut dyn ServerHost,
        tx: &Transaction,
        index: usize,
        resource: &R,
        amount: u32,
    ) -> u32 {
        self.0.insert(host, tx, index, resource, amount)
    }
    fn extract(
        &self,
        host: &mut dyn ServerHost,
        tx: &Transaction,
        index: usize,
        resource: &R,
        amount: u32,
    ) -> u32 {
        self.0.extract(host, tx, index, resource, amount)
    }
    fn insert_any(
        &self,
        host: &mut dyn ServerHost,
        tx: &Transaction,
        resource: &R,
        amount: u32,
    ) -> u32 {
        self.0.insert_any(host, tx, resource, amount)
    }
    fn extract_any(
        &self,
        host: &mut dyn ServerHost,
        tx: &Transaction,
        resource: &R,
        amount: u32,
    ) -> u32 {
        self.0.extract_any(host, tx, resource, amount)
    }
}

/// The face a clicked normal names, if it names one.
fn face_of_normal(normal: [i32; 3]) -> Option<Face> {
    (0..FACE_COUNT).find(|&face| face_normal(face) == normal)
}

/// Set one side of the pipe at `pos` to `kind`, or clear it with `None`. Answers whether it
/// could be written. Used by the right-click placement and by the `/moderndynamics attach|detach`
/// harness path: upstream decides the side from the click *point* on the connector, which the
/// pin's hooks only give as the clicked face. A placed attachment re-enables a side the wrench
/// had blacklisted (upstream: "Re-enable connection when an attachment is added to it if it was
/// previously disabled"), and `wrench_offhand` inverts a new filter's mode, as upstream's
/// `AttachedIo.onPlaced` does.
fn set_attachment(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
    kind: Option<AttachmentKind>,
    wrench_offhand: bool,
) -> bool {
    let Some(entity) = pipe_at(host, level, pos, None) else {
        return false;
    };
    let Some(mut data) = entity.data(host) else {
        return false;
    };
    let current = read_attachments(&data);
    let mut filters = read_filters(&data, &current);
    let attachments = current.with(face, kind);
    if kind == Some(AttachmentKind::Filter) && current.kind(face) != Some(AttachmentKind::Filter) {
        // A newly placed filter starts empty and inverted, upstream's default (an
        // empty blacklist passes everything); `/moderndynamics filter` then
        // configures it. A wrench in the off hand inverts it to a whitelist.
        let mut filter = Filter::new();
        if wrench_offhand {
            filter.set_mode(FilterMode::Whitelist);
        }
        filters.set(face, filter);
    }
    write_attachments(&mut data, &attachments);
    write_filters(&mut data, &attachments, &filters);
    if kind.is_some() {
        let mut blacklist = read_blacklist(&data);
        blacklist.clear(face);
        write_blacklist(&mut data, blacklist);
    }
    if entity.replace_data(host, data).is_err() {
        return false;
    }
    if kind.is_some() {
        mirror_blacklist(host, level, pos, face, false);
    }
    true
}

/// Write the pipe beside `pos`'s `face` the same connection decision (its opposite side):
/// upstream's `updateConnectionBlacklist` updates the neighbour pipe's mask too, so both
/// drawn arms agree.
fn mirror_blacklist(host: &mut dyn ServerHost, level: LevelRef, pos: Pos, face: Face, block: bool) {
    let beside = step(pos, face);
    let Some(entity) = pipe_at(host, level, beside, None) else {
        return;
    };
    let Some(mut data) = entity.data(host) else {
        return;
    };
    let mut blacklist = read_blacklist(&data);
    if block {
        blacklist.block(opposite(face));
    } else {
        blacklist.clear(opposite(face));
    }
    write_blacklist(&mut data, blacklist);
    let _ = entity.replace_data(host, data);
}

/// Whether an item id is one of this mod's pipe block items: the placement a wrench in the
/// off hand affects.
fn is_pipe_item(id: &str) -> bool {
    id == PIPE || id == FLUID_PIPE || cable_tier(id).is_some()
}

/// Whether the player's off hand holds the wrench (upstream `WrenchHelper.isWrench` on
/// `player.getOffhandItem()`).
fn offhand_is_wrench(host: &mut dyn ServerHost, player: u128) -> bool {
    let place = ItemPlace::PlayerHand {
        player,
        hand: Hand::Off,
    };
    let Some(resource) = place.resource(host) else {
        return false;
    };
    let Some(stack) = resource.to_stack(1) else {
        return false;
    };
    stack.item().id(&*host) == WRENCH
}

/// The game's key for one attachment kind's item.
fn item_key_of(host: &mut dyn ServerHost, kind: AttachmentKind) -> Option<ItemKey> {
    let id = Identifier::parse_namespaced(item_of(kind))?;
    host.item_key(&id)
}

/// Give one attachment item back to the player who wrenched it off, as upstream drops the
/// attachment's drops: a creative player gets nothing.
fn refund_attachment(host: &mut dyn ServerHost, player: u128, kind: AttachmentKind) {
    let Some(player_ref) = host.player(player) else {
        return;
    };
    if player_ref.is_creative(&*host) == Some(true) {
        return;
    }
    let Some(key) = item_key_of(host, kind) else {
        return;
    };
    let _ = player_ref.drop_stack(host, ItemStack::of(key), true);
}

/// The wrench's right-click on one side of the pipe at `pos`: an attachment there is taken off
/// (and dropped outside creative), otherwise the side's connection is toggled. Either decision
/// is mirrored onto the neighbouring pipe, as upstream `updateConnectionBlacklist` does.
fn wrench_use(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
    player: u128,
) -> Option<InteractionResult> {
    let entity = pipe_at(host, level, pos, None)?;
    let mut data = entity.data(host)?;
    let attachments = read_attachments(&data);
    let mut blacklist = read_blacklist(&data);
    let action = wrench_action(&attachments, blacklist, face);
    if let WrenchAction::Remove(kind) = action {
        let next = attachments.with(face, None);
        let filters = read_filters(&data, &attachments);
        write_attachments(&mut data, &next);
        write_filters(&mut data, &next, &filters);
        if entity.replace_data(host, data).is_err() {
            return None;
        }
        refund_attachment(host, player, kind);
        tell(
            host,
            player,
            format!(
                "Modern Dynamics: {} removed from the {} side",
                kind.name(),
                FACE_NAMES[face]
            ),
        );
        return Some(InteractionResult::Success);
    }
    let block = action == WrenchAction::Block;
    if block {
        blacklist.block(face);
    } else {
        blacklist.clear(face);
    }
    write_blacklist(&mut data, blacklist);
    if entity.replace_data(host, data).is_err() {
        return None;
    }
    mirror_blacklist(host, level, pos, face, block);
    tell(
        host,
        player,
        format!(
            "Modern Dynamics: the {} side's connection is {}",
            FACE_NAMES[face],
            if block { "disabled" } else { "re-enabled" }
        ),
    );
    Some(InteractionResult::Success)
}

/// The faces a predicate picks, as `north,south`.
fn face_list(pick: impl Fn(Face) -> bool) -> String {
    let names: Vec<&str> = (0..FACE_COUNT)
        .filter(|&face| pick(face))
        .map(|face| FACE_NAMES[face])
        .collect();
    if names.is_empty() {
        "none".to_string()
    } else {
        names.join(",")
    }
}

fn feedback(host: &mut dyn ServerHost, line: &str) {
    let _ = host.commands().feedback(Text::literal(line));
}

fn tell(host: &mut dyn ServerHost, player: u128, line: String) {
    if let Some(player) = host.player(player) {
        let _ = player.tell(host, Text::literal(line));
    }
}

/// The energy buffer one cable declares to the game: its tier's capacity, the same as the
/// most one insert or extract moves, on every face (upstream's network storage answers
/// every side).
fn cable_battery(tier: CableTier) -> ModEnergyBuffer {
    let capacity = i32::try_from(tier.capacity()).unwrap_or(i32::MAX);
    ModEnergyBuffer {
        capacity,
        max_insert: capacity,
        max_extract: capacity,
        insert_faces: [true; FACE_COUNT],
        extract_faces: [true; FACE_COUNT],
    }
}

/// The five energy cables: one block entity type for every tier, each tick reading its
/// tier from the block it stands on.
struct Cable;

#[mod_api::horizon_part]
impl BlockPart for Cable {}

#[mod_api::horizon_part]
impl BlockEntityPart for Cable {
    /// A cable's block entity ticks on the server.
    fn block_entity_ticks(&self, _host: &dyn mod_api::Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    fn block_entity_tick(&self, host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        cable_tick(host, event);
    }
}

/// The machine extender's block: its `top` state says whether another extender stands above
/// it (upstream's `MachineExtenderBlock.updateShape`), and the capability providers answer
/// the block below's handlers on its own sides.
struct MachineExtenderPart;

#[mod_api::horizon_part]
impl BlockPart for MachineExtenderPart {
    fn update_shape(
        &self,
        level: &mut dyn LevelTicksHost,
        event: &mut UpdateShapeEvent,
    ) -> Option<BlockState> {
        if !matches!(event.direction, Direction::Up | Direction::Down) {
            return None;
        }
        let above = [event.pos.x, event.pos.y + 1, event.pos.z];
        let above_is_extender = level
            .block_state(above)
            .is_some_and(|state| state.block() == event.state.block());
        let want = if above_is_extender { "false" } else { "true" };
        let next = level.state_with_property(event.state, "top", want)?;
        (next != event.state).then_some(next)
    }
}

/// One pipe kind: its block entity (the saved attachments, the fluid tank and the tick) and
/// its block (the right-click placement with an attachment item).
struct Pipe {
    medium: Medium,
}

#[mod_api::horizon_part]
impl BlockPart for Pipe {
    /// Right-clicking a pipe with an attachment item places it on the clicked side, as
    /// upstream's `PipeBlockEntity.useItemOn` does; the item is consumed outside creative. A side
    /// that already carries one is left for the (unported) screen. A wrench toggles the side's
    /// connection or takes an attachment off, and a wrench in the off hand changes a placement.
    fn use_item_on(
        &self,
        host: &mut dyn ServerHost,
        event: &mut UseItemOnEvent<'_>,
    ) -> Option<InteractionResult> {
        let click = event.click;
        let stack = click.stack?;
        let held = stack.item().id(host);
        let level = in_place_level(host)?;
        let face = face_of_normal(click.hit.face)?;
        let wrench_offhand = offhand_is_wrench(host, click.player);
        if held == WRENCH {
            return wrench_use(host, level, click.pos, face, click.player);
        }
        if wrench_offhand && is_pipe_item(&held) {
            // Upstream `PipeItem.placeBlock`: a wrench in the off hand blacklists every side of
            // the pipe being placed (and the facing sides of its neighbours). The pin's hook
            // reaches the clicked pipe, not the one about to appear, so its side is blocked
            // here and the new pipe adopts the bit in its own tick.
            let entity = pipe_at(host, level, click.pos, None)?;
            let mut data = entity.data(host)?;
            let mut blacklist = read_blacklist(&data);
            blacklist.block(face);
            write_blacklist(&mut data, blacklist);
            if entity.replace_data(host, data).is_err() {
                return None;
            }
            mirror_blacklist(host, level, click.pos, face, true);
            return None;
        }
        let kind = match held.as_str() {
            EXTRACTOR => AttachmentKind::Extractor,
            ATTRACTOR => AttachmentKind::Attractor,
            FILTER => AttachmentKind::Filter,
            INHIBITOR => AttachmentKind::Inhibitor,
            _ => return None,
        };
        let entity = pipe_at(host, level, click.pos, None)?;
        let data = entity.data(host)?;
        if let Some(already) = read_attachments(&data).kind(face) {
            // Upstream opens the attachment's screen here; this slice has no screen.
            tell(
                host,
                click.player,
                format!(
                    "Modern Dynamics: this side already has a {} attachment ({})",
                    already.name(),
                    FACE_NAMES[face]
                ),
            );
            return Some(InteractionResult::Success);
        }
        // One item leaves the hand and the side gets the attachment, or neither happens: both
        // writes share a transaction, so a failed placement never eats the item and a lost item
        // never leaves a free attachment behind. A creative player's hand gives without losing
        // any, as upstream's `stack.shrink` guard does.
        let place = ItemPlace::PlayerHand {
            player: click.player,
            hand: click.hand,
        };
        let resource = ItemResource::of(stack);
        let placed = host
            .transaction(|host, tx| {
                if place.extract(host, tx, &resource, 1) == 0 {
                    return Err(());
                }
                if set_attachment(host, level, click.pos, face, Some(kind), wrench_offhand) {
                    Ok(())
                } else {
                    Err(())
                }
            })
            .is_ok();
        if !placed {
            return None;
        }
        tell(
            host,
            click.player,
            format!(
                "Modern Dynamics: {} placed on the {} side",
                kind.name(),
                FACE_NAMES[face]
            ),
        );
        Some(InteractionResult::Success)
    }
}

#[mod_api::horizon_part]
impl BlockEntityPart for Pipe {
    /// A pipe's block entity ticks on the server (`EntityBlock.getTicker`).
    fn block_entity_ticks(&self, _host: &dyn mod_api::Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    fn block_entity_tick(&self, host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        pipe_tick(host, event, self.medium);
    }
}

#[derive(Default)]
struct Mod;

#[mod_api::horizon_mod]
impl Hooks for Mod {
    /// Declare each pipe's block entity type and attach that pipe's behaviour to it.
    fn register(&self, r: &mut dyn Registrar, _: &RegistrationContext) {
        let item = r.block_entity_type("item_pipe").blocks(&[PIPE]).build();
        let _ = r.block_entity_part(
            &item,
            Pipe {
                medium: Medium::Item,
            },
        );
        let fluid = r
            .block_entity_type("fluid_pipe")
            .blocks(&[FLUID_PIPE])
            .build();
        let _ = r.block_entity_part(
            &fluid,
            Pipe {
                medium: Medium::Fluid,
            },
        );
        // The five cables share one block entity type; each block declares its own buffer.
        let cable_ids: Vec<&str> = CABLES.iter().map(|(id, _)| *id).collect();
        let cable = r
            .block_entity_type("energy_cable")
            .blocks(&cable_ids)
            .build();
        let _ = r.block_entity_part(&cable, Cable);
        for tier in CableTier::ALL {
            let id = format!("moderndynamics:{}_cable", tier.name());
            let block = r.block_key(&id);
            r.block_energy(&block, cable_battery(tier));
        }
        // The machine extender answers what the block under its column answers, on its own
        // sides (upstream forwards every proxyable API this way).
        let extender = r.block_key(MACHINE_EXTENDER);
        r.block_capability(&ENERGY, &extender, |host, at, _state, _entity| {
            extended_handler(host, at, &ENERGY)
                .map(|handler| Box::new(ForwardedEnergy(handler)) as Box<dyn EnergyHandler>)
        });
        r.block_capability(&ITEMS, &extender, |host, at, _state, _entity| {
            extended_handler(host, at, &ITEMS).map(|handler| {
                Box::new(ForwardedResource(handler)) as Box<dyn ResourceHandler<ItemResource>>
            })
        });
        r.block_capability(&FLUIDS, &extender, |host, at, _state, _entity| {
            extended_handler(host, at, &FLUIDS).map(|handler| {
                Box::new(ForwardedResource(handler)) as Box<dyn ResourceHandler<FluidResource>>
            })
        });
        r.block_part(extender, MachineExtenderPart);
    }

    /// `/moderndynamics info|attach|detach`. `info` is a readout of the pipe a player names
    /// and needs no authority; `attach`/`detach` edit another player's pipe from any
    /// distance, so they are registered at the operator level `/setblock` needs.
    fn register_commands(&self, _host: &mut dyn ServerHost, event: &mut RegisterCommandsEvent<'_>) {
        event
            .commands
            .push(Command::new("moderndynamics info <pos:block_pos>"));
        event.commands.push(Command::op(
            "moderndynamics attach <pos:block_pos> <side:word> [kind:word]",
            ADMIN_LEVEL,
        ));
        event.commands.push(Command::op(
            "moderndynamics detach <pos:block_pos> <side:word>",
            ADMIN_LEVEL,
        ));
        // The harness write path for the filter's screen-backed configuration:
        // `<item>` lists one item, `clear` empties the list, and the optional
        // mode (whitelist, the default, or blacklist) says which way it passes.
        // The item argument is the game's own `item` type, not a `word`: a word
        // cannot contain the `:` of `minecraft:stone`.
        event.commands.push(Command::op(
            "moderndynamics filter <pos:block_pos> <side:word> <item:item> [mode:word]",
            ADMIN_LEVEL,
        ));
        event.commands.push(Command::op(
            "moderndynamics filter clear <pos:block_pos> <side:word>",
            ADMIN_LEVEL,
        ));
    }

    /// Run the `/moderndynamics` commands a player types: the connections, the attachments and
    /// the extraction cadence (the harness readout; upstream's screen is a gap).
    fn run_mod_command(
        &self,
        host: &mut dyn ServerHost,
        event: &mut RunModCommandEvent<'_>,
    ) -> Flow {
        let invocation = event.command;
        let words: Vec<&str> = invocation.literals.iter().map(String::as_str).collect();
        if words.first() != Some(&"moderndynamics") {
            return Flow::Continue;
        }
        let Some(action) = words.get(1).copied() else {
            return Flow::Continue;
        };
        if !matches!(action, "info" | "attach" | "detach" | "filter") {
            return Flow::Continue;
        }
        let Some(CommandArgumentValue::BlockPos(pos)) = invocation.argument("pos") else {
            feedback(
                host,
                "Usage: /moderndynamics info <x> <y> <z> or attach|detach <x> <y> <z> <side>",
            );
            return Flow::Cancel;
        };
        let pos = *pos;
        let level = host
            .levels()
            .list_levels()
            .into_iter()
            .find(|level| level.dimension() == invocation.dimension);
        let Some(level) = level else {
            feedback(host, "Modern Dynamics: no item pipe there.");
            return Flow::Cancel;
        };
        match action {
            "info" => {
                let id = level
                    .block(host, pos)
                    .map(|block| block.id(host))
                    .unwrap_or_default();
                if let Some(tier) = cable_tier(&id) {
                    let mut drawn = [false; FACE_COUNT];
                    for (face, bit) in drawn.iter_mut().enumerate() {
                        *bit = level.block_property(host, pos, FACE_NAMES[face]).as_deref()
                            == Some("true");
                    }
                    let connected = face_list(|face| drawn[face]);
                    let energy = cable_energy(host, level, pos);
                    feedback(
                        host,
                        &format!(
                            "Energy Cable ({}) at {},{},{}: links {connected}, {}/{} FE",
                            tier.name(),
                            pos[0],
                            pos[1],
                            pos[2],
                            energy,
                            tier.capacity()
                        ),
                    );
                    return Flow::Cancel;
                }
                if id == MACHINE_EXTENDER {
                    feedback(
                        host,
                        &format!(
                            "Machine Extender at {},{},{}: forwards the block below",
                            pos[0], pos[1], pos[2]
                        ),
                    );
                    return Flow::Cancel;
                }
                let Some(entity) = pipe_at(host, level, pos, None) else {
                    feedback(host, "Modern Dynamics: no pipe there.");
                    return Flow::Cancel;
                };
                let Some(data) = entity.data(host) else {
                    feedback(host, "Modern Dynamics: no pipe there.");
                    return Flow::Cancel;
                };
                let attachments = read_attachments(&data);
                let medium = if let Some(block) = level.block(host, pos)
                    && block.id(host) == FLUID_PIPE
                {
                    Medium::Fluid
                } else {
                    Medium::Item
                };
                let title = medium.title();
                let connected = face_list(|face| {
                    level.block_property(host, pos, FACE_NAMES[face]).as_deref() == Some("true")
                });
                feedback(
                    host,
                    &format!(
                        "{title} at {},{},{}: links {connected}",
                        pos[0], pos[1], pos[2]
                    ),
                );
                let extractors =
                    face_list(|face| attachments.kind(face) == Some(AttachmentKind::Extractor));
                let attractors =
                    face_list(|face| attachments.kind(face) == Some(AttachmentKind::Attractor));
                let inhibitors =
                    face_list(|face| attachments.kind(face) == Some(AttachmentKind::Inhibitor));
                let blacklist = read_blacklist(&data);
                let blocked = face_list(|face| blacklist.blocked(face));
                let filters = read_filters(&data, &attachments);
                let mut filter_lines = String::new();
                for (face, name) in FACE_NAMES.iter().enumerate() {
                    if attachments.kind(face) == Some(AttachmentKind::Filter) {
                        filter_lines
                            .push_str(&format!("; filter {name}: {}", filters.get(face).readout()));
                    }
                }
                filter_lines.push_str(&format!("; blacklist {blocked}"));
                match medium {
                    Medium::Item => feedback(
                        host,
                        &format!(
                            "{title} at {},{},{}: extractors {extractors}; attractors \
                             {attractors}; inhibitors {inhibitors}{filter_lines}; \
                             {ITEMS_PER_OPERATION} items every {OPERATION_TICK_DELAY} ticks",
                            pos[0], pos[1], pos[2]
                        ),
                    ),
                    Medium::Fluid => {
                        let tank = read_tank(&data);
                        feedback(
                            host,
                            &format!(
                                "{title} at {},{},{}: extractors {extractors}; attractors \
                                 {attractors}; inhibitors {inhibitors}{filter_lines}; tank {} mB \
                                 of {}",
                                pos[0],
                                pos[1],
                                pos[2],
                                tank.amount(),
                                tank.fluid().unwrap_or("nothing")
                            ),
                        );
                    }
                }
            }
            _ => {
                // Defence in depth: the tree already refuses a usage below its level, but a
                // merged command tree is not a guarantee this body should rely on.
                if !may_administer(event.source.permission().level()) {
                    feedback(
                        host,
                        &format!(
                            "Modern Dynamics: /moderndynamics {action} needs an operator (permission level {ADMIN_LEVEL})."
                        ),
                    );
                    return Flow::Cancel;
                }
                let Some(CommandArgumentValue::String(side)) = invocation.argument("side") else {
                    feedback(
                        host,
                        "Usage: /moderndynamics attach <x> <y> <z> <side> [extractor|attractor], detach <x> <y> <z> <side>",
                    );
                    return Flow::Cancel;
                };
                let Some(face) = face_named(&side.to_lowercase()) else {
                    feedback(
                        host,
                        &format!("Unknown side '{side}': down, up, north, south, west or east."),
                    );
                    return Flow::Cancel;
                };
                if action == "filter" {
                    // No item argument is the `clear` usage: the tree only
                    // offers one without it under the `clear` literal.
                    let item = match invocation.argument("item") {
                        Some(CommandArgumentValue::Item(stack)) => Some(stack.item().id(host)),
                        None => None,
                        Some(_) => {
                            feedback(
                                host,
                                "Usage: /moderndynamics filter <x> <y> <z> <side> <item> [whitelist|blacklist]",
                            );
                            return Flow::Cancel;
                        }
                    };
                    let mode = match invocation.argument("mode") {
                        None => FilterMode::Whitelist,
                        Some(CommandArgumentValue::String(word)) => {
                            match FilterMode::named(&word.to_lowercase()) {
                                Some(mode) => mode,
                                None => {
                                    feedback(
                                        host,
                                        &format!(
                                            "Unknown filter mode '{word}': whitelist or blacklist."
                                        ),
                                    );
                                    return Flow::Cancel;
                                }
                            }
                        }
                        Some(_) => {
                            feedback(host, "Usage: the filter mode is whitelist or blacklist.");
                            return Flow::Cancel;
                        }
                    };
                    match set_filter_command(host, level, pos, face, item.as_deref(), mode) {
                        Ok(line) | Err(line) => feedback(host, &line),
                    }
                    return Flow::Cancel;
                }
                // `attach` without a kind is the extractor, as the extractor-only slice's
                // form always meant; `detach` clears whatever the side carries.
                let kind = if action == "attach" {
                    match invocation.argument("kind") {
                        None => Some(AttachmentKind::Extractor),
                        Some(CommandArgumentValue::String(word)) => {
                            let named = AttachmentKind::named(&word.to_lowercase());
                            if named.is_none() {
                                feedback(
                                    host,
                                    &format!(
                                        "Unknown attachment '{word}': extractor, attractor, filter or inhibitor."
                                    ),
                                );
                                return Flow::Cancel;
                            }
                            named
                        }
                        Some(_) => {
                            feedback(
                                host,
                                "Usage: /moderndynamics attach <x> <y> <z> <side> [extractor|attractor|filter|inhibitor]",
                            );
                            return Flow::Cancel;
                        }
                    }
                } else {
                    None
                };
                if !set_attachment_command(host, level, pos, face, kind, attach_payer(event)) {
                    feedback(
                        host,
                        "Modern Dynamics: no item pipe there, or the attachment item is not in hand.",
                    );
                    return Flow::Cancel;
                }
                feedback(
                    host,
                    &format!(
                        "Item Pipe: {} on the {} side {}",
                        kind.unwrap_or(AttachmentKind::Extractor).name(),
                        FACE_NAMES[face],
                        if kind.is_some() { "on" } else { "off" }
                    ),
                );
            }
        }
        Flow::Cancel
    }
}

/// Who pays for an `/moderndynamics attach`: the acting player's main hand, or nobody when the
/// source has no hand (the console, a command block, a function). The administrative path is an
/// operator's, so its write is the write `/setblock` makes; the item is still the player's cost
/// when a player is the one attaching, exactly as the right-click path charges it.
fn attach_payer(event: &RunModCommandEvent<'_>) -> Option<u128> {
    match event.source {
        mod_api::CommandSource::Player { player, .. } => Some(player.uuid()),
        _ => None,
    }
}

/// Set one side to `kind`, or clear it, from a command: an `attach` from a player takes that
/// kind's item from the player's main hand inside the same transaction as the mask write (so a
/// refused placement never eats an item, and a lost item never leaves a free attachment behind).
/// `detach` costs nothing and never returns the item, as upstream's wrench takes it off.
fn set_attachment_command(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
    kind: Option<AttachmentKind>,
    payer: Option<u128>,
) -> bool {
    let Some(kind) = kind else {
        return set_attachment(host, level, pos, face, None, false);
    };
    let Some(player) = payer else {
        // No hand: the console's own path costs nothing, as `/setblock` does.
        return set_attachment(host, level, pos, face, Some(kind), false);
    };
    let Some(id) = Identifier::parse_namespaced(item_of(kind)) else {
        return false;
    };
    let Some(key) = host.item_key(&id) else {
        return false;
    };
    let resource = ItemResource::of(&ItemStack::of(key));
    let place = ItemPlace::PlayerHand {
        player,
        hand: Hand::Main,
    };
    host.transaction(|host, tx| {
        if place.extract(host, tx, &resource, 1) == 0 {
            return Err(());
        }
        if set_attachment(host, level, pos, face, Some(kind), false) {
            Ok(())
        } else {
            Err(())
        }
    })
    .is_ok()
}

/// Configure one side's filter from `/moderndynamics filter`: the side gets a
/// filter attachment if it has none, and its list gains `item` (or is emptied
/// when it is `None`, the `clear` usage) under `mode`. Answers the readout line,
/// or why nothing was written.
fn set_filter_command(
    host: &mut dyn ServerHost,
    level: LevelRef,
    pos: Pos,
    face: Face,
    item: Option<&str>,
    mode: FilterMode,
) -> Result<String, String> {
    let Some(entity) = pipe_at(host, level, pos, None) else {
        return Err("Modern Dynamics: no pipe there.".to_string());
    };
    let Some(mut data) = entity.data(host) else {
        return Err("Modern Dynamics: no pipe there.".to_string());
    };
    let current = read_attachments(&data);
    match current.kind(face) {
        Some(AttachmentKind::Filter) | None => {}
        Some(other) => {
            return Err(format!(
                "Modern Dynamics: the {} side carries an {}; detach it first.",
                FACE_NAMES[face],
                other.name()
            ));
        }
    }
    let attachments = current.with(face, Some(AttachmentKind::Filter));
    let mut filters = read_filters(&data, &current);
    let mut filter = filters.get(face).clone();
    match item {
        None => filter.clear(),
        Some(item) => {
            filter.set_mode(mode);
            if !filter.add(item) {
                return Err(format!(
                    "Modern Dynamics: '{item}' is already listed or the filter is full."
                ));
            }
        }
    }
    filters.set(face, filter);
    write_attachments(&mut data, &attachments);
    write_filters(&mut data, &attachments, &filters);
    if entity.replace_data(host, data).is_err() {
        return Err("Modern Dynamics: the filter could not be saved.".to_string());
    }
    Ok(format!(
        "Item Pipe at {},{},{}: filter {}: {}",
        pos[0],
        pos[1],
        pos[2],
        FACE_NAMES[face],
        filters.get(face).readout()
    ))
}
