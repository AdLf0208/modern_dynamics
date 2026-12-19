// Pure pipe logic for Modern Dynamics (standalone crate lib, injected as
// `crate::game::moderndynamics`). No game access lives here.
//
// Upstream's pipes move nothing by themselves: an attachment on one of six
// sides moves the resource. An `extractor` pulls up to `ITEMS_PER_OPERATION`
// items from the inventory on its side, every `OPERATION_TICK_DELAY` ticks, and
// inserts them into the inventories at the network's other endpoints, nearest
// first (`RoutingMode.CLOSEST`, the default); an `attractor` is the reverse — it
// pulls from the network's other inventories into the inventory on its side.
// A fluid pipe moves millibuckets through its own saved tank at
// `FLUID_PER_TICK`, banking an unused allowance so a whole cauldron level can
// be moved. Connections are per side: another pipe of the same kind continues
// the network, a container of the matching capability is an endpoint, anything
// else is not connected.

use std::collections::BTreeSet;

/// One of a pipe's six sides, in vanilla's `Direction.values()` order.
pub type Face = usize;

/// A block position, as the glue reads it from the level.
pub type Pos = [i32; 3];

pub const FACE_COUNT: usize = 6;

pub const DOWN: Face = 0;
pub const UP: Face = 1;
pub const NORTH: Face = 2;
pub const SOUTH: Face = 3;
pub const WEST: Face = 4;
pub const EAST: Face = 5;

/// `Direction.values()`'s names, which are also the block's state properties.
pub const FACE_NAMES: [&str; FACE_COUNT] = ["down", "up", "north", "south", "west", "east"];

/// Upstream `UpgradeContainer::getItemsPerOperation` with no upgrades: the
/// most items one extraction operation takes.
pub const ITEMS_PER_OPERATION: u32 = 4;

/// Upstream `UpgradeContainer::getItemOperationTickDelay` with no upgrades:
/// the ticks between two extraction operations.
pub const OPERATION_TICK_DELAY: u64 = 40;

/// The most fluid one attachment side moves per tick, unupgraded: upstream
/// `Constants.Fluids.BASE_IO` (`FluidType.BUCKET_VOLUME / 50`, 20 mB).
pub const FLUID_PER_TICK: u32 = 20;

/// The fluid one pipe saves: upstream `Constants.Fluids.CAPACITY`, one bucket.
pub const FLUID_CAPACITY: u32 = 1000;

/// The most one side's unused allowance banks: upstream `TransferLimits`'
/// buffer (`FluidType.BUCKET_VOLUME`), so a cauldron's whole level can be taken.
pub const FLUID_CREDIT_MAX: u32 = 1000;

/// One energy cable tier: upstream `MICableTier`'s base EU, whose `getMax()`
/// (base x 8) is both one cable's buffer and the most one side moves per tick
/// (`getMaxConnectionTransfer`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum CableTier {
    /// 32 EU: the LV cable.
    Lv,
    /// 128 EU: the MV cable.
    Mv,
    /// 1,024 EU: the HV cable.
    Hv,
    /// 8,192 EU: the EV cable.
    Ev,
    /// 128,000,000 EU: the superconductor cable.
    Superconductor,
}

impl CableTier {
    /// Every tier, weakest first.
    pub const ALL: [CableTier; 5] = [
        CableTier::Lv,
        CableTier::Mv,
        CableTier::Hv,
        CableTier::Ev,
        CableTier::Superconductor,
    ];

    /// The word the cable's id and a readout use (`lv`).
    pub const fn name(self) -> &'static str {
        match self {
            CableTier::Lv => "lv",
            CableTier::Mv => "mv",
            CableTier::Hv => "hv",
            CableTier::Ev => "ev",
            CableTier::Superconductor => "superconductor",
        }
    }

    /// The energy one cable of this tier holds (`MICableTier.getMax()`).
    pub const fn capacity(self) -> u32 {
        match self {
            CableTier::Lv => 256,
            CableTier::Mv => 1024,
            CableTier::Hv => 8192,
            CableTier::Ev => 65_536,
            CableTier::Superconductor => 1_024_000_000,
        }
    }

    /// The most one side moves per tick: upstream's `getMaxConnectionTransfer`,
    /// the same number as the capacity.
    pub const fn transfer(self) -> u32 {
        self.capacity()
    }

    /// The tier a name picks (`lv`), if it names one.
    pub fn named(name: &str) -> Option<Self> {
        Self::ALL.into_iter().find(|tier| tier.name() == name)
    }
}

/// The energy a saved cable holds: never negative, never above its tier's
/// capacity (upstream `readNbt`'s `Math.max(0, Math.min(saved, getMaxEnergy()))`).
pub fn clamp_energy(saved: i32, capacity: u32) -> u32 {
    u32::try_from(saved).unwrap_or(0).min(capacity)
}

/// How much room a buffer of `capacity` has left with `stored` in it.
pub fn room(capacity: u32, stored: u32) -> u32 {
    capacity.saturating_sub(stored)
}

/// How much one transfer moves: what the side's rate, the source and the
/// destination's room allow.
pub fn transferable(rate: u32, available: u32, room: u32) -> u32 {
    rate.min(available).min(room)
}

/// Split `stored` across nodes by capacity, as upstream `EnergyCache.doSeparate`
/// does: the lowest capacity first, each taking
/// `min(its capacity, what is left / nodes left)`, so an equal network shares
/// equally and a full node passes the rest on. Callers keep `stored` within the
/// capacities' sum; anything beyond it is dropped, as upstream's would be.
pub fn separate(stored: u32, capacities: &[u32]) -> Vec<u32> {
    let mut order: Vec<usize> = (0..capacities.len()).collect();
    order.sort_unstable_by_key(|&index| (capacities[index], index));
    let mut shares = vec![0u32; capacities.len()];
    let mut left = stored;
    for (done, &index) in order.iter().enumerate() {
        let nodes = (capacities.len() - done) as u32;
        let share = capacities[index].min(left / nodes.max(1));
        shares[index] = share;
        left -= share;
    }
    shares
}

/// Every face's connection bit, for [`connection_bits`]' `u8`.
const ALL_FACES: u8 = (1 << FACE_COUNT) - 1;

/// The most pipes one network walk visits before it stops and says it is
/// incomplete. Upstream has no cap: a pipe line long enough to be a server-thread
/// stall is a griefed or machine-built network, not a design, so one operation
/// walks at most this many pipes and moves items to the endpoints it found. The
/// number is the campaign's budget for one synchronous graph walk (review
/// 1202-moderndynamics: "budget graph traversal").
pub const MAX_NETWORK_PIPES: usize = 256;

/// The operator level `/moderndynamics attach|detach` requires: level 2, "game
/// masters", the level `/setblock` and `/fill` need. The two sides edit another
/// player's pipe from any distance, so they are administrative (review
/// 1202-moderndynamics: "restrict the administrative paths to operators").
pub const ADMIN_LEVEL: u8 = 2;

/// Whether a command source's permission level may run the administrative sides.
pub const fn may_administer(level: u8) -> bool {
    level >= ADMIN_LEVEL
}

/// The side opposite `face`, as `Direction.getOpposite()` gives it (the pairs are
/// `down`/`up`, `north`/`south`, `west`/`east`).
pub const fn opposite(face: Face) -> Face {
    if face < FACE_COUNT { face ^ 1 } else { face }
}

/// The face's unit vector, as `Direction.normal()` gives it.
pub const fn face_normal(face: Face) -> [i32; 3] {
    match face {
        DOWN => [0, -1, 0],
        UP => [0, 1, 0],
        NORTH => [0, 0, -1],
        SOUTH => [0, 0, 1],
        WEST => [-1, 0, 0],
        EAST => [1, 0, 0],
        _ => [0, 0, 0],
    }
}

/// The position one step from `pos` through `face`.
pub const fn step(pos: Pos, face: Face) -> Pos {
    let [dx, dy, dz] = face_normal(face);
    [pos[0] + dx, pos[1] + dy, pos[2] + dz]
}

/// The face a state property or command names (`down`..`east`), if it names one.
pub fn face_named(name: &str) -> Option<Face> {
    FACE_NAMES.iter().position(|known| *known == name)
}

/// What a side of a pipe reaches, read from the block beside it.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Neighbour {
    /// Air, or a block that is neither a pipe nor an item container.
    Nothing,
    /// Another item pipe, which the network continues through.
    Pipe,
    /// A block with an item container reachable from the touching side.
    Inventory,
}

/// The drawn connection state: a side connects to another pipe or to a
/// container, as upstream's `pipeConnections | inventoryConnections` does.
pub fn connection_bits(neighbours: [Neighbour; FACE_COUNT]) -> u8 {
    neighbours
        .iter()
        .enumerate()
        .filter(|(_, neighbour)| matches!(neighbour, Neighbour::Pipe | Neighbour::Inventory))
        .fold(0, |bits, (face, _)| bits | (1 << face))
}

/// Whether `face` is connected in a state from [`connection_bits`].
pub fn is_connected(bits: u8, face: Face) -> bool {
    face < FACE_COUNT && bits & (1 << face) != 0
}

/// The attachments a pipe's side can carry: upstream's IO attachments
/// (`EXTRACTOR`, `ATTRACTOR`, `FILTER`) plus the inhibitor, which is not an IO
/// attachment but a path-weight one.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AttachmentKind {
    /// Pulls items out of the inventory on its side into the network.
    Extractor,
    /// Pulls items out of the network into the inventory on its side.
    Attractor,
    /// Gates what may enter the inventory on its side, by its saved list.
    Filter,
    /// Demotes paths through its side, so they are taken last.
    Inhibitor,
}

impl AttachmentKind {
    /// The word a command or a state readout names this kind by.
    pub const fn name(self) -> &'static str {
        match self {
            AttachmentKind::Extractor => "extractor",
            AttachmentKind::Attractor => "attractor",
            AttachmentKind::Filter => "filter",
            AttachmentKind::Inhibitor => "inhibitor",
        }
    }

    /// The kind a command names, if it names one.
    pub fn named(name: &str) -> Option<Self> {
        match name {
            "extractor" => Some(AttachmentKind::Extractor),
            "attractor" => Some(AttachmentKind::Attractor),
            "filter" => Some(AttachmentKind::Filter),
            "inhibitor" => Some(AttachmentKind::Inhibitor),
            _ => None,
        }
    }
}

/// The attachments a pipe carries, one per side at most (upstream's node host
/// keeps one attachment per side), as one bit mask per kind: the saved form is
/// one int per kind, so a pipe from an older slice keeps its attachments.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct Attachments {
    extractors: u8,
    attractors: u8,
    filters: u8,
    inhibitors: u8,
}

impl Attachments {
    /// No attachment on any side, as a freshly placed pipe.
    pub const fn new() -> Self {
        Attachments {
            extractors: 0,
            attractors: 0,
            filters: 0,
            inhibitors: 0,
        }
    }

    /// Whether the pipe carries no attachment at all.
    pub const fn is_empty(&self) -> bool {
        self.extractors == 0 && self.attractors == 0 && self.filters == 0 && self.inhibitors == 0
    }

    /// Whether `face` carries an attachment of any kind.
    pub const fn has(&self, face: Face) -> bool {
        self.kind(face).is_some()
    }

    /// The attachment on `face`, if any.
    pub const fn kind(&self, face: Face) -> Option<AttachmentKind> {
        if face >= FACE_COUNT {
            return None;
        }
        let bit = 1 << face;
        if self.extractors & bit != 0 {
            Some(AttachmentKind::Extractor)
        } else if self.attractors & bit != 0 {
            Some(AttachmentKind::Attractor)
        } else if self.filters & bit != 0 {
            Some(AttachmentKind::Filter)
        } else if self.inhibitors & bit != 0 {
            Some(AttachmentKind::Inhibitor)
        } else {
            None
        }
    }

    /// The attachments with `face` carrying `kind`, replacing whatever was
    /// there: one attachment per side.
    pub const fn with(self, face: Face, kind: Option<AttachmentKind>) -> Self {
        if face >= FACE_COUNT {
            return self;
        }
        let bit = 1 << face;
        let mut next = Attachments {
            extractors: self.extractors & !bit,
            attractors: self.attractors & !bit,
            filters: self.filters & !bit,
            inhibitors: self.inhibitors & !bit,
        };
        match kind {
            Some(AttachmentKind::Extractor) => next.extractors |= bit,
            Some(AttachmentKind::Attractor) => next.attractors |= bit,
            Some(AttachmentKind::Filter) => next.filters |= bit,
            Some(AttachmentKind::Inhibitor) => next.inhibitors |= bit,
            None => {}
        }
        next
    }

    /// Whether an inventory beside this side can be a path target: upstream's
    /// `allowsItemConnection`, which is false for a servo only. An extractor
    /// pulls out of its side, so that side is never also a destination; an
    /// attractor's side is where the network's items are pushed.
    pub const fn accepts_endpoints(&self, face: Face) -> bool {
        !matches!(self.kind(face), Some(AttachmentKind::Extractor))
    }

    /// Whether the attachment on `face` stops the pipe network from continuing
    /// into a pipe beside it. The port's rule for the two moving attachments
    /// (slices 1-2); upstream's node connections ignore attachments entirely
    /// (only the wrench's blacklist cuts one), so that is a recorded deviation.
    /// A filter and an inhibitor never cut a connection: they gate what enters
    /// an inventory and weigh a path, and a cut network would make the weight
    /// meaningless.
    pub const fn blocks_pipe_connection(&self, face: Face) -> bool {
        matches!(
            self.kind(face),
            Some(AttachmentKind::Extractor | AttachmentKind::Attractor)
        )
    }

    /// The extractor mask the block entity saves.
    pub const fn extractor_mask(&self) -> i32 {
        self.extractors as i32
    }

    /// The attractor mask the block entity saves.
    pub const fn attractor_mask(&self) -> i32 {
        self.attractors as i32
    }

    /// The filter mask the block entity saves.
    pub const fn filter_mask(&self) -> i32 {
        self.filters as i32
    }

    /// The inhibitor mask the block entity saves.
    pub const fn inhibitor_mask(&self) -> i32 {
        self.inhibitors as i32
    }

    /// Restore the four masks the getters above wrote. Bits past the six sides
    /// are dropped, a value that is not a mask at all falls back to none, and a
    /// side that a damaged save puts in several masks keeps the oldest kind
    /// (extractor, then attractor, then filter) so a side never carries two.
    pub fn from_saved(extractors: i32, attractors: i32, filters: i32, inhibitors: i32) -> Self {
        let mask = |value: i32| u8::try_from(value).map_or(0, |mask| mask & ALL_FACES);
        let extractors = mask(extractors);
        let attractors = mask(attractors) & !extractors;
        let filters = mask(filters) & !(extractors | attractors);
        let inhibitors = mask(inhibitors) & !(extractors | attractors | filters);
        Attachments {
            extractors,
            attractors,
            filters,
            inhibitors,
        }
    }
}

/// A pipe's connection blacklist: one bit per side the wrench turned off
/// (upstream `PipeBlockEntity.connectionBlacklist`). A blacklisted side joins
/// neither pipe nor inventory connections, and the walk does not cross it.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct Blacklist {
    mask: u8,
}

impl Blacklist {
    /// No side blacklisted, as a freshly placed pipe.
    pub const fn new() -> Self {
        Blacklist { mask: 0 }
    }

    /// The saved form: bits past the six sides are dropped and a value that is
    /// not a mask falls back to none, as the attachments' saved masks do.
    pub fn from_saved(saved: i32) -> Self {
        let mask = u8::try_from(saved).map_or(0, |mask| mask & ALL_FACES);
        Blacklist { mask }
    }

    /// The int the block entity saves.
    pub const fn mask(&self) -> i32 {
        self.mask as i32
    }

    /// Whether no side is blacklisted.
    pub const fn is_empty(&self) -> bool {
        self.mask == 0
    }

    /// Whether `face` is blacklisted.
    pub const fn blocked(&self, face: Face) -> bool {
        face < FACE_COUNT && self.mask & (1 << face) != 0
    }

    /// Blacklists `face`.
    pub fn block(&mut self, face: Face) {
        if face < FACE_COUNT {
            self.mask |= 1 << face;
        }
    }

    /// Re-enables `face`.
    pub fn clear(&mut self, face: Face) {
        if face < FACE_COUNT {
            self.mask &= !(1 << face);
        }
    }

    /// Flips `face`: the wrench's second click re-enables a side.
    pub fn toggle(&mut self, face: Face) {
        if face < FACE_COUNT {
            self.mask ^= 1 << face;
        }
    }

    /// The neighbours with every blacklisted side read as nothing, which is
    /// upstream's `inventoryConnections = ALL - (pipeConnections | blacklist)`:
    /// a blocked side is neither a pipe continuation nor an inventory endpoint.
    pub fn mask_neighbours(self, neighbours: [Neighbour; FACE_COUNT]) -> [Neighbour; FACE_COUNT] {
        std::array::from_fn(|face| {
            if self.blocked(face) {
                Neighbour::Nothing
            } else {
                neighbours[face]
            }
        })
    }
}

/// What a wrench click on one side of a pipe does (upstream
/// `PipeBlockEntity.useItemOn`): an attachment there is taken off first, a
/// blacklisted side is re-enabled, and any other side is blacklisted.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum WrenchAction {
    /// Take the attachment on the side off.
    Remove(AttachmentKind),
    /// Disable the side's connection.
    Block,
    /// Re-enable the side's connection.
    Unblock,
}

/// The wrench's decision for one side, from what the pipe carries there.
pub fn wrench_action(attachments: &Attachments, blacklist: Blacklist, face: Face) -> WrenchAction {
    match attachments.kind(face) {
        Some(kind) => WrenchAction::Remove(kind),
        None if blacklist.blocked(face) => WrenchAction::Unblock,
        None => WrenchAction::Block,
    }
}

/// The most items one filter lists: upstream `Constants.Upgrades.MAX_FILTER`.
pub const FILTER_SLOTS: usize = 3;

/// Which items a filter passes, upstream's `FilterInversionMode`: a whitelist
/// passes only what it lists, a blacklist passes everything else (and an empty
/// blacklist passes all, upstream's default).
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub enum FilterMode {
    /// Only the listed items pass.
    Whitelist,
    /// Everything but the listed items passes (the default).
    #[default]
    Blacklist,
}

impl FilterMode {
    /// The word a command or a readout names this mode by.
    pub const fn name(self) -> &'static str {
        match self {
            FilterMode::Whitelist => "whitelist",
            FilterMode::Blacklist => "blacklist",
        }
    }

    /// The mode a command names, if it names one.
    pub fn named(name: &str) -> Option<Self> {
        match name {
            "whitelist" => Some(FilterMode::Whitelist),
            "blacklist" => Some(FilterMode::Blacklist),
            _ => None,
        }
    }
}

/// An id as a readout prints it: vanilla's namespace is left out, a mod's is kept.
pub fn short_id(id: &str) -> &str {
    id.strip_prefix("minecraft:").unwrap_or(id)
}

/// One side's filter: up to [`FILTER_SLOTS`] item ids and a mode (upstream's
/// `ItemCachedFilter` over an attachment's saved filter list).
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Filter {
    items: Vec<String>,
    mode: FilterMode,
}

impl Filter {
    /// An empty blacklist, upstream's default: it passes everything.
    pub fn new() -> Self {
        Self::default()
    }

    /// The filter a saved compound describes: the mode by name (an unknown one
    /// is the default) and at most [`FILTER_SLOTS`] non-empty item ids.
    pub fn from_saved(mode: Option<&str>, items: impl IntoIterator<Item = String>) -> Self {
        let mut filter = Filter {
            items: Vec::new(),
            mode: mode.and_then(FilterMode::named).unwrap_or_default(),
        };
        for item in items {
            filter.add(&item);
        }
        filter
    }

    /// A whitelist of one item.
    pub fn with_item(item: &str) -> Self {
        Filter {
            items: vec![item.to_owned()],
            mode: FilterMode::Whitelist,
        }
    }

    /// A blacklist of one item.
    pub fn blacklisting(item: &str) -> Self {
        Filter {
            items: vec![item.to_owned()],
            mode: FilterMode::Blacklist,
        }
    }

    /// The mode it passes by.
    pub fn mode(&self) -> FilterMode {
        self.mode
    }

    /// Changes the mode, keeping the list.
    pub fn set_mode(&mut self, mode: FilterMode) {
        self.mode = mode;
    }

    /// The listed item ids, in listing order.
    pub fn items(&self) -> &[String] {
        &self.items
    }

    /// Lists one more item: false when the list is full or already has it.
    pub fn add(&mut self, item: &str) -> bool {
        if item.is_empty()
            || self.items.len() >= FILTER_SLOTS
            || self.items.iter().any(|known| known == item)
        {
            return false;
        }
        self.items.push(item.to_owned());
        true
    }

    /// Empties the list, keeping the mode.
    pub fn clear(&mut self) {
        self.items.clear();
    }

    /// Whether `item` passes: upstream `ItemCachedFilter.matchesItem`,
    /// `isListed == (inversion == WHITELIST)`.
    pub fn accepts(&self, item: &str) -> bool {
        let listed = self.items.iter().any(|known| known == item);
        listed == (self.mode == FilterMode::Whitelist)
    }

    /// The readout `info` prints: the listed ids, or `none`, and a blacklist's
    /// mode marked.
    pub fn readout(&self) -> String {
        if self.items.is_empty() {
            return "none".to_string();
        }
        let mut names: Vec<&str> = Vec::new();
        for id in &self.items {
            names.push(short_id(id));
        }
        let list = names.join(",");
        match self.mode {
            FilterMode::Whitelist => list,
            FilterMode::Blacklist => format!("{list} (blacklist)"),
        }
    }
}

/// Every side's filter, one per side (an unattached side keeps the default,
/// which passes everything).
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Filters {
    sides: [Filter; FACE_COUNT],
}

impl Filters {
    /// No side filtered.
    pub fn new() -> Self {
        Self::default()
    }

    /// The filter on `face` (the default one when the side has none).
    pub fn get(&self, face: Face) -> &Filter {
        self.sides.get(face).unwrap_or(&self.sides[0])
    }

    /// Sets `face`'s filter.
    pub fn set(&mut self, face: Face, filter: Filter) {
        if face < FACE_COUNT {
            self.sides[face] = filter;
        }
    }

    /// Whether `item` passes the filter on `face`.
    pub fn accepts(&self, face: Face, item: &str) -> bool {
        self.get(face).accepts(item)
    }
}

/// A pipe's operation phase, from its position: it spreads a level's pipes
/// over the 40-tick cadence instead of moving them all on the same tick
/// (upstream ticks each attachment on its own counter).
pub fn phase_of(pos: Pos) -> u64 {
    (i64::from(pos[0]) + i64::from(pos[1]) + i64::from(pos[2]))
        .rem_euclid(OPERATION_TICK_DELAY as i64) as u64
}

/// Whether this tick is the pipe's extraction tick.
pub fn is_operation_tick(game_time: u64, phase: u64) -> bool {
    game_time
        .wrapping_add(phase)
        .is_multiple_of(OPERATION_TICK_DELAY)
}

/// Every pipe reachable from `start` through pipe-to-pipe links, with its graph
/// distance, as one bounded breadth-first walk. The walk keeps the nearest pipes
/// ([`MAX_NETWORK_PIPES`] of them) and reports whether it finished, so one
/// operation can never walk an unbounded network on the server thread. `linked(pos,
/// face)` answers whether the pipe at `pos` continues into the pipe beside that face.
pub struct Reach {
    found: Vec<(Pos, u32)>,
    complete: bool,
}

impl Reach {
    /// A walk's result from its parts (the tests build one directly).
    pub fn from_parts(found: Vec<(Pos, u32)>) -> Self {
        Self {
            found,
            complete: true,
        }
    }

    /// The pipes the walk visited, with their distance from the start.
    pub fn found(&self) -> &[(Pos, u32)] {
        &self.found
    }

    /// Whether the walk visited the whole network (false when it hit the budget).
    pub fn complete(&self) -> bool {
        self.complete
    }

    /// The distance from the start to `pos`, or `None` for a pipe this walk did not reach.
    pub fn distance(&self, pos: Pos) -> Option<u32> {
        self.found
            .iter()
            .find(|(seen, _)| *seen == pos)
            .map(|(_, distance)| *distance)
    }
}

/// Walk the network from `start`: breadth first over pipe-to-pipe links, at most
/// [`MAX_NETWORK_PIPES`] pipes, with a set for membership (the old walk asked a
/// `Vec` twice per link, which made it quadratic). `start` is always in the
/// result, as before.
pub fn reachable(pipes: &[Pos], start: Pos, linked: impl Fn(Pos, Face) -> bool) -> Reach {
    let known: BTreeSet<Pos> = pipes.iter().copied().collect();
    let mut found: Vec<(Pos, u32)> = vec![(start, 0)];
    let mut seen: BTreeSet<Pos> = BTreeSet::new();
    seen.insert(start);
    let mut next = 0;
    let mut complete = true;
    while next < found.len() {
        let (pos, distance) = found[next];
        next += 1;
        for face in 0..FACE_COUNT {
            let beside = step(pos, face);
            if !known.contains(&beside) || !linked(pos, face) || seen.contains(&beside) {
                continue;
            }
            if found.len() >= MAX_NETWORK_PIPES {
                complete = false;
                break;
            }
            seen.insert(beside);
            found.push((beside, distance + 1));
        }
        if !complete {
            break;
        }
    }
    Reach { found, complete }
}

/// One inventory a pipe reaches: the pipe and the face that reaches it.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Endpoint {
    pub pipe: Pos,
    pub face: Face,
}

/// The order an extraction operation tries the network's destinations in: the
/// endpoints nearest the extracting pipe first, then face order (upstream's
/// `RoutingMode.CLOSEST`, its default). The extractor's own side is left out,
/// so it never sends items back into the inventory it took them from, and an
/// endpoint with no pipe in `reachable` is not in this network at all.
pub fn destination_order(
    reachable: &Reach,
    endpoints: &[Endpoint],
    source: Endpoint,
) -> Vec<usize> {
    let mut order: Vec<(u32, Face, usize)> = endpoints
        .iter()
        .enumerate()
        .filter(|(_, endpoint)| **endpoint != source)
        .filter_map(|(index, endpoint)| {
            let distance = reachable.distance(endpoint.pipe)?;
            Some((distance, endpoint.face, index))
        })
        .collect();
    order.sort_unstable();
    order.into_iter().map(|(_, _, index)| index).collect()
}

/// `order` with the demoted endpoints moved behind every other one, keeping
/// each group's order: upstream's path distances charge +1000 for a side that
/// carries an inhibitor, so such a path is taken only after every plain one.
pub fn demote(
    order: Vec<usize>,
    endpoints: &[Endpoint],
    demoted: impl Fn(Pos, Face) -> bool,
) -> Vec<usize> {
    let mut plain: Vec<usize> = Vec::new();
    let mut inhibited: Vec<usize> = Vec::new();
    for index in order {
        let endpoint = endpoints[index];
        if demoted(endpoint.pipe, endpoint.face) {
            inhibited.push(index);
        } else {
            plain.push(index);
        }
    }
    plain.extend(inhibited);
    plain
}

/// The order an attractor's operation tries the network's sources in: the same
/// nearest-first walk an extractor uses, minus every endpoint that carries an
/// attractor of its own (upstream's `tickAttractor`: "don't allow attractors to
/// pull from other attractors"), so two attractors never pump the same chest in
/// opposite directions.
pub fn attractor_sources(
    reachable: &Reach,
    endpoints: &[Endpoint],
    source: Endpoint,
    is_attractor_site: impl Fn(Pos, Face) -> bool,
) -> Vec<usize> {
    destination_order(reachable, endpoints, source)
        .into_iter()
        .filter(|&index| {
            let endpoint = endpoints[index];
            !is_attractor_site(endpoint.pipe, endpoint.face)
        })
        .collect()
}

/// Run one operation's budget down the destination `order`: each destination
/// takes what it can, and the rest goes to the next. Returns how much moved,
/// never more than `budget`.
pub fn spend_budget(
    budget: u32,
    order: &[usize],
    mut insert: impl FnMut(usize, u32) -> u32,
) -> u32 {
    let mut spent = 0;
    for &index in order {
        let remaining = budget - spent;
        if remaining == 0 {
            break;
        }
        spent += insert(index, remaining).min(remaining);
    }
    spent
}

/// One pipe's saved fluid: one variant at a time, up to [`FLUID_CAPACITY`]
/// (upstream `FluidHost`'s `variant` + `amount`; this port keeps a share on every
/// pipe instead of one combined network storage).
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Tank {
    fluid: Option<String>,
    amount: u32,
}

impl Tank {
    /// An empty tank, as a freshly placed pipe.
    pub const fn new() -> Self {
        Tank {
            fluid: None,
            amount: 0,
        }
    }

    /// The tank a saved compound describes: the capacity clamps the amount, and
    /// a tank with no fluid or no amount is empty.
    pub fn from_saved(fluid: Option<String>, amount: u32) -> Self {
        match fluid {
            Some(fluid) if !fluid.is_empty() && amount > 0 => Tank {
                fluid: Some(fluid),
                amount: amount.min(FLUID_CAPACITY),
            },
            _ => Tank::new(),
        }
    }

    /// The fluid it holds, if any.
    pub fn fluid(&self) -> Option<&str> {
        self.fluid.as_deref()
    }

    /// How much of it.
    pub const fn amount(&self) -> u32 {
        self.amount
    }

    /// Whether it holds nothing.
    pub const fn is_empty(&self) -> bool {
        self.amount == 0
    }

    /// How much more it can take.
    pub const fn free(&self) -> u32 {
        FLUID_CAPACITY - self.amount
    }

    /// Whether `fluid` may go in: an empty tank takes any fluid, a filled one only
    /// its own (upstream's one variant per network).
    pub fn accepts(&self, fluid: &str) -> bool {
        !fluid.is_empty() && (self.fluid.is_none() || self.fluid() == Some(fluid))
    }

    /// Puts up to `amount` of `fluid` in: how much went in. Another fluid is
    /// refused whole.
    pub fn insert(&mut self, fluid: &str, amount: u32) -> u32 {
        if !self.accepts(fluid) {
            return 0;
        }
        let took = amount.min(self.free());
        if took > 0 {
            self.fluid = Some(fluid.to_owned());
            self.amount += took;
        }
        took
    }

    /// Takes up to `amount` out: how much came out. The fluid is forgotten with
    /// the last drop.
    pub fn extract(&mut self, amount: u32) -> u32 {
        let took = amount.min(self.amount);
        self.amount -= took;
        if self.amount == 0 {
            self.fluid = None;
        }
        took
    }
}

/// The allowance after a tick that banked [`FLUID_PER_TICK`], up to the buffer:
/// upstream `TransferLimits` keeps a side's unused transfer allowance for later
/// ticks, so a cauldron level (333 mB or more, in whole levels) is takeable
/// although one tick allows 20.
pub fn grant_credit(credit: u32) -> u32 {
    credit.saturating_add(FLUID_PER_TICK).min(FLUID_CREDIT_MAX)
}

/// How much one step may move: what the banked allowance, the source and the
/// tank's room allow.
pub fn affordable(credit: u32, available: u32, room: u32) -> u32 {
    credit.min(available).min(room)
}

/// The order the network's tanks are filled in: sides carrying an attractor first
/// (upstream distributes into attractors before the other endpoints), nearest
/// first then face order inside each group.
pub fn fluid_distribution_order(
    reachable: &Reach,
    endpoints: &[Endpoint],
    is_attractor_site: impl Fn(Pos, Face) -> bool,
) -> Vec<usize> {
    let mut order: Vec<(bool, u32, Face, usize)> = endpoints
        .iter()
        .enumerate()
        .filter_map(|(index, endpoint)| {
            let distance = reachable.distance(endpoint.pipe)?;
            Some((
                !is_attractor_site(endpoint.pipe, endpoint.face),
                distance,
                endpoint.face,
                index,
            ))
        })
        .collect();
    order.sort_unstable();
    order.into_iter().map(|(_, _, _, index)| index).collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn faces_follow_vanillas_direction_order() {
        assert_eq!(FACE_NAMES, ["down", "up", "north", "south", "west", "east"]);
        for (index, name) in FACE_NAMES.iter().enumerate() {
            assert_eq!(face_named(name), Some(index), "{name}");
        }
        assert_eq!(face_named("sideways"), None);
        assert_eq!(face_normal(NORTH), [0, 0, -1]);
        assert_eq!(face_normal(EAST), [1, 0, 0]);
        assert_eq!(face_normal(SOUTH), [0, 0, 1]);
        assert_eq!(step([4, 5, 6], UP), [4, 6, 6]);
        assert_eq!(step([4, 5, 6], WEST), [3, 5, 6]);
        // The opposite of a side is its pair, as `Direction.getOpposite()` gives it.
        for face in 0..FACE_COUNT {
            assert_eq!(opposite(opposite(face)), face);
            assert_eq!(face_normal(opposite(face)), face_normal(face).map(|v| -v));
        }
        assert_eq!(opposite(EAST), WEST);
        assert_eq!(opposite(NORTH), SOUTH);
    }

    #[test]
    fn the_rate_is_four_items_every_forty_ticks() {
        assert_eq!(ITEMS_PER_OPERATION, 4, "upstream `getItemsPerOperation`");
        assert_eq!(OPERATION_TICK_DELAY, 40, "upstream 40 / (1 + upgrades)");
    }

    #[test]
    fn an_operation_runs_every_forty_ticks_offset_by_the_pipe_position() {
        // The pipe at (1, 100, 0) has phase 101 % 40 == 21.
        let phase = phase_of([1, 100, 0]);
        assert_eq!(phase, 21);
        assert!(is_operation_tick(19, phase));
        assert!(!is_operation_tick(20, phase));
        assert!(is_operation_tick(59, phase));
        assert!(!is_operation_tick(60, phase));
    }

    #[test]
    fn a_face_connects_to_a_pipe_or_an_inventory_only() {
        let neighbours = [
            Neighbour::Inventory,
            Neighbour::Pipe,
            Neighbour::Nothing,
            Neighbour::Inventory,
            Neighbour::Nothing,
            Neighbour::Nothing,
        ];
        let bits = connection_bits(neighbours);
        assert!(is_connected(bits, DOWN));
        assert!(is_connected(bits, UP));
        assert!(!is_connected(bits, NORTH));
        assert!(is_connected(bits, SOUTH));
        assert!(!is_connected(bits, WEST));
        assert!(!is_connected(bits, EAST));
        assert_eq!(connection_bits([Neighbour::Nothing; FACE_COUNT]), 0);
    }

    #[test]
    fn a_side_carries_at_most_one_attachment_and_names_its_kind() {
        let none = Attachments::new();
        assert!(none.is_empty());
        assert_eq!(none.kind(EAST), None);
        assert_eq!(none.extractor_mask(), 0);
        assert_eq!(none.attractor_mask(), 0);
        // Placing a kind names it; placing the other kind on the same side replaces it,
        // because upstream's node host keeps one attachment per side.
        let extractor = none.with(EAST, Some(AttachmentKind::Extractor));
        assert_eq!(extractor.kind(EAST), Some(AttachmentKind::Extractor));
        assert!(extractor.has(EAST));
        let attractor = extractor.with(EAST, Some(AttachmentKind::Attractor));
        assert_eq!(attractor.kind(EAST), Some(AttachmentKind::Attractor));
        assert_eq!(attractor.extractor_mask(), 0);
        assert_eq!(attractor.attractor_mask(), 1 << EAST);
        // A side is cleared on its own; the other sides keep their kind.
        let both = attractor.with(WEST, Some(AttachmentKind::Extractor));
        let cleared = both.with(EAST, None);
        assert_eq!(cleared.kind(EAST), None);
        assert_eq!(cleared.kind(WEST), Some(AttachmentKind::Extractor));
        assert!(!cleared.is_empty());
        // The other two kinds fill the remaining sides; a side is one kind.
        let filter = both.with(NORTH, Some(AttachmentKind::Filter));
        let inhibitor = filter.with(SOUTH, Some(AttachmentKind::Inhibitor));
        assert_eq!(inhibitor.kind(NORTH), Some(AttachmentKind::Filter));
        assert_eq!(inhibitor.kind(SOUTH), Some(AttachmentKind::Inhibitor));
        assert_eq!(inhibitor.filter_mask(), 1 << NORTH);
        assert_eq!(inhibitor.inhibitor_mask(), 1 << SOUTH);
        // All four masks survive the save/restore round trip, and a damaged
        // save behaves as a fresh pipe: one kind per side, six sides.
        assert_eq!(
            Attachments::from_saved(
                inhibitor.extractor_mask(),
                inhibitor.attractor_mask(),
                inhibitor.filter_mask(),
                inhibitor.inhibitor_mask(),
            ),
            inhibitor
        );
        assert_eq!(Attachments::from_saved(-1, -1, -1, -1), Attachments::new());
        let contested = Attachments::from_saved(1 << EAST, 1 << EAST, 1 << EAST, 1 << EAST);
        assert_eq!(contested.kind(EAST), Some(AttachmentKind::Extractor));
        assert_eq!(contested.attractor_mask(), 0, "one kind per side");
        assert_eq!(
            Attachments::from_saved(0, 0, 1 << EAST, 1 << EAST).kind(EAST),
            Some(AttachmentKind::Filter),
            "the older kind wins a damaged side"
        );
        // The command and the placement read kinds by name.
        assert_eq!(
            AttachmentKind::named("attractor"),
            Some(AttachmentKind::Attractor)
        );
        assert_eq!(
            AttachmentKind::named("extractor"),
            Some(AttachmentKind::Extractor)
        );
        assert_eq!(
            AttachmentKind::named("filter"),
            Some(AttachmentKind::Filter)
        );
        assert_eq!(
            AttachmentKind::named("inhibitor"),
            Some(AttachmentKind::Inhibitor)
        );
        assert_eq!(AttachmentKind::named("wrench"), None);
        for kind in [
            AttachmentKind::Extractor,
            AttachmentKind::Attractor,
            AttachmentKind::Filter,
            AttachmentKind::Inhibitor,
        ] {
            assert_eq!(AttachmentKind::named(kind.name()), Some(kind));
        }
    }

    #[test]
    fn an_extractor_side_is_never_a_network_endpoint() {
        // Upstream's `allowsItemConnection` is false for one attachment only: a servo,
        // whose source inventory must not also be a destination. An attractor's side,
        // by contrast, is where other attachments push their items.
        let bare = Attachments::new();
        assert!(bare.accepts_endpoints(NORTH));
        let attractor = bare.with(NORTH, Some(AttachmentKind::Attractor));
        assert!(
            attractor.accepts_endpoints(NORTH),
            "an attractor side is a valid destination"
        );
        let extractor = bare.with(NORTH, Some(AttachmentKind::Extractor));
        assert!(!extractor.accepts_endpoints(NORTH));
        // A filter and an inhibitor gate or demote a side; they do not take it
        // out of the network.
        let filter = bare.with(NORTH, Some(AttachmentKind::Filter));
        assert!(filter.accepts_endpoints(NORTH));
        let inhibitor = bare.with(NORTH, Some(AttachmentKind::Inhibitor));
        assert!(inhibitor.accepts_endpoints(NORTH));
    }

    #[test]
    fn a_filter_and_an_inhibitor_do_not_sever_a_pipe_connection() {
        let bare = Attachments::new();
        assert!(!bare.blocks_pipe_connection(NORTH));
        let moving = [AttachmentKind::Extractor, AttachmentKind::Attractor];
        for kind in moving {
            let attachments = bare.with(NORTH, Some(kind));
            assert!(attachments.blocks_pipe_connection(NORTH), "{}", kind.name());
        }
        for kind in [AttachmentKind::Filter, AttachmentKind::Inhibitor] {
            let attachments = bare.with(NORTH, Some(kind));
            assert!(
                !attachments.blocks_pipe_connection(NORTH),
                "{} must not cut the network",
                kind.name()
            );
        }
    }

    #[test]
    fn a_blacklisted_side_never_connects() {
        // Upstream: `inventoryConnections = ALL - (pipeConnections | connectionBlacklist)`
        // and `NodeHost.canConnectTo` refuses a blacklisted side of either pipe.
        let neighbours = [
            Neighbour::Inventory,
            Neighbour::Pipe,
            Neighbour::Nothing,
            Neighbour::Inventory,
            Neighbour::Nothing,
            Neighbour::Nothing,
        ];
        let mut blacklist = Blacklist::new();
        assert!(blacklist.is_empty());
        assert_eq!(blacklist.mask_neighbours(neighbours), neighbours);
        blacklist.block(UP);
        blacklist.block(SOUTH);
        let masked = blacklist.mask_neighbours(neighbours);
        assert_eq!(masked[UP], Neighbour::Nothing, "a blocked pipe side");
        assert_eq!(masked[SOUTH], Neighbour::Nothing, "a blocked chest side");
        assert_eq!(
            masked[DOWN],
            Neighbour::Inventory,
            "other sides keep theirs"
        );
        let bits = connection_bits(masked);
        assert!(!is_connected(bits, UP));
        assert!(!is_connected(bits, SOUTH));
        assert!(is_connected(bits, DOWN));
        blacklist.clear(UP);
        assert!(!blacklist.blocked(UP));
        assert!(blacklist.blocked(SOUTH));
    }

    #[test]
    fn a_saved_blacklist_keeps_only_the_six_sides() {
        assert_eq!(Blacklist::from_saved(-1), Blacklist::new());
        assert_eq!(Blacklist::from_saved(0b11_1111).mask(), 0b11_1111);
        assert_eq!(
            Blacklist::from_saved(0b1111_1111).mask(),
            0b11_1111,
            "bits past the six sides are dropped"
        );
        let mut blacklist = Blacklist::new();
        blacklist.toggle(EAST);
        assert!(blacklist.blocked(EAST));
        blacklist.toggle(EAST);
        assert!(!blacklist.blocked(EAST), "the second click re-enables it");
    }

    #[test]
    fn the_wrench_takes_an_attachment_first_then_toggles_the_side() {
        let attachments = Attachments::new()
            .with(NORTH, Some(AttachmentKind::Extractor))
            .with(SOUTH, Some(AttachmentKind::Filter));
        let mut blacklist = Blacklist::new();
        assert_eq!(
            wrench_action(&attachments, blacklist, NORTH),
            WrenchAction::Remove(AttachmentKind::Extractor)
        );
        assert_eq!(
            wrench_action(&attachments, blacklist, SOUTH),
            WrenchAction::Remove(AttachmentKind::Filter)
        );
        assert_eq!(
            wrench_action(&attachments, blacklist, EAST),
            WrenchAction::Block
        );
        blacklist.block(EAST);
        assert_eq!(
            wrench_action(&attachments, blacklist, EAST),
            WrenchAction::Unblock
        );
    }

    #[test]
    fn an_attractor_pulls_nearest_first_and_never_from_another_attractor() {
        let reachable = Reach::from_parts(vec![([0, 0, 0], 0), ([1, 0, 0], 1), ([2, 0, 0], 2)]);
        let endpoints = [
            Endpoint {
                pipe: [2, 0, 0],
                face: UP,
            },
            Endpoint {
                pipe: [1, 0, 0],
                face: NORTH,
            },
            Endpoint {
                pipe: [0, 0, 0],
                face: WEST,
            },
            // The attractor's own side, the inventory it fills.
            Endpoint {
                pipe: [0, 0, 0],
                face: EAST,
            },
        ];
        let source = endpoints[3];
        // Nothing else carries an attractor: nearest first, its own side left out.
        assert_eq!(
            attractor_sources(&reachable, &endpoints, source, |_, _| false),
            vec![2, 1, 0]
        );
        // The nearest endpoint carries an attractor too: it is not a source, the
        // next-nearest is (upstream's "don't allow attractors to pull from other attractors").
        let is_attractor = |pipe: Pos, face: Face| pipe == [1, 0, 0] && face == NORTH;
        assert_eq!(
            attractor_sources(&reachable, &endpoints, source, is_attractor),
            vec![2, 0]
        );
        // A network of attractors only has no source at all.
        assert!(
            attractor_sources(&reachable, &endpoints, source, |_, _| true).is_empty(),
            "an attractor never pulls from another attractor"
        );
    }

    #[test]
    fn a_walk_stops_at_the_network_budget() {
        // A line of 5,000 pipes is far past the cap. The walk visits at most
        // MAX_NETWORK_PIPES of them, says so, and never looks at more than six
        // links per pipe it visited (the old walk was quadratic on top of that).
        let pipes: Vec<Pos> = (0..5_000).map(|x| [x, 0, 0]).collect();
        let looked = std::cell::Cell::new(0usize);
        let linked = |pos: Pos, face: Face| {
            looked.set(looked.get() + 1);
            face == EAST && pos[0] < 4_999
        };
        let reach = reachable(&pipes, [0, 0, 0], linked);
        assert_eq!(MAX_NETWORK_PIPES, 256, "one walk's pipe budget");
        assert_eq!(reach.found().len(), MAX_NETWORK_PIPES);
        assert!(
            !reach.complete(),
            "a walk that hit the cap says it did not finish"
        );
        assert!(
            looked.get() <= MAX_NETWORK_PIPES * FACE_COUNT,
            "the walk looked at {} links for {} pipes",
            looked.get(),
            MAX_NETWORK_PIPES
        );
        assert_eq!(
            reach.distance([255, 0, 0]),
            Some(255),
            "the nearest pipes are kept"
        );
        assert_eq!(
            reach.distance([4_999, 0, 0]),
            None,
            "the far end is past the budget"
        );
    }

    #[test]
    fn a_walk_that_fits_is_complete_and_finds_every_pipe() {
        let pipes = [[0, 0, 0], [1, 0, 0], [2, 0, 0]];
        let reach = reachable(&pipes, [0, 0, 0], |pos, face| {
            matches!(
                (pos, face),
                ([0, 0, 0], EAST) | ([1, 0, 0], WEST) | ([1, 0, 0], EAST) | ([2, 0, 0], WEST)
            )
        });
        assert!(reach.complete());
        assert_eq!(reach.found().len(), 3);
        assert_eq!(reach.distance([2, 0, 0]), Some(2));
    }

    #[test]
    fn the_administrative_sides_need_an_operator() {
        assert_eq!(ADMIN_LEVEL, 2, "the level /setblock needs");
        assert!(!may_administer(0));
        assert!(!may_administer(1));
        assert!(may_administer(2));
        assert!(may_administer(3));
        assert!(may_administer(4));
    }

    #[test]
    fn reachable_follows_pipe_links_and_reports_their_distance() {
        let pipes = [[0, 0, 0], [1, 0, 0], [2, 0, 0], [9, 9, 9]];
        let linked = |pos: Pos, face: Face| {
            matches!(
                (pos, face),
                ([0, 0, 0], EAST) | ([1, 0, 0], WEST) | ([1, 0, 0], EAST) | ([2, 0, 0], WEST)
            )
        };
        let reach = reachable(&pipes, [0, 0, 0], linked);
        let mut found = reach.found().to_vec();
        found.sort_unstable();
        assert_eq!(found, vec![([0, 0, 0], 0), ([1, 0, 0], 1), ([2, 0, 0], 2)]);
        assert!(reach.complete());
    }

    #[test]
    fn destinations_are_nearest_first_then_face_order() {
        let reachable = Reach::from_parts(vec![([0, 0, 0], 0), ([1, 0, 0], 1), ([2, 0, 0], 2)]);
        let endpoints = [
            Endpoint {
                pipe: [2, 0, 0],
                face: UP,
            },
            Endpoint {
                pipe: [1, 0, 0],
                face: NORTH,
            },
            Endpoint {
                pipe: [1, 0, 0],
                face: DOWN,
            },
            Endpoint {
                pipe: [0, 0, 0],
                face: EAST,
            },
        ];
        let source = endpoints[3];
        assert_eq!(
            destination_order(&reachable, &endpoints, source),
            vec![2, 1, 0]
        );
    }

    #[test]
    fn the_extractors_own_side_is_never_a_destination() {
        let reachable = Reach::from_parts(vec![([0, 0, 0], 0)]);
        let endpoints = [
            Endpoint {
                pipe: [0, 0, 0],
                face: WEST,
            },
            Endpoint {
                pipe: [0, 0, 0],
                face: EAST,
            },
        ];
        assert_eq!(
            destination_order(&reachable, &endpoints, endpoints[0]),
            vec![1]
        );
        // A pipe whose network is not in `reachable` has no destination.
        assert!(
            destination_order(&Reach::from_parts(Vec::new()), &endpoints, endpoints[0]).is_empty()
        );
    }

    #[test]
    fn the_budget_is_four_items_per_operation_and_spills_to_the_next_destination() {
        let mut calls: Vec<(usize, u32)> = Vec::new();
        let spent = spend_budget(ITEMS_PER_OPERATION, &[0, 1], |index, remaining| {
            calls.push((index, remaining));
            // The first destination takes two, the second takes one.
            remaining.min(if index == 0 { 2 } else { 1 })
        });
        assert_eq!(spent, 3);
        assert_eq!(calls, vec![(0, 4), (1, 2)]);
    }

    #[test]
    fn a_full_network_takes_nothing_and_keeps_the_budget_zero() {
        let mut calls = 0;
        let spent = spend_budget(ITEMS_PER_OPERATION, &[0], |_, _| {
            calls += 1;
            0
        });
        assert_eq!(spent, 0);
        assert_eq!(calls, 1);
        assert_eq!(
            spend_budget(ITEMS_PER_OPERATION, &[], |_, _| unreachable!()),
            0
        );
    }

    #[test]
    fn the_fluid_rate_is_twenty_millibuckets_a_tick_banked_to_a_bucket() {
        assert_eq!(FLUID_PER_TICK, 20, "upstream BASE_IO = BUCKET_VOLUME / 50");
        assert_eq!(FLUID_CAPACITY, 1000, "upstream CAPACITY = BUCKET_VOLUME");
        // A cauldron gives only whole levels (water's first level is 333 mB), so the
        // banked allowance is what lets one be taken at all.
        let mut credit = 0;
        for _ in 0..16 {
            credit = grant_credit(credit);
        }
        assert_eq!(credit, 320);
        assert!(credit < 333, "16 ticks cannot take a water level");
        credit = grant_credit(credit);
        assert!(credit >= 333, "17 ticks can");
        // The bank stops at one bucket, however long a side sits idle.
        for _ in 0..100 {
            credit = grant_credit(credit);
        }
        assert_eq!(credit, FLUID_CREDIT_MAX);
    }

    #[test]
    fn a_pipe_tank_holds_one_fluid_up_to_a_bucket() {
        let mut tank = Tank::new();
        assert!(tank.is_empty());
        assert_eq!(tank.free(), FLUID_CAPACITY);
        assert_eq!(tank.insert("minecraft:water", 600), 600);
        assert_eq!(tank.fluid(), Some("minecraft:water"));
        assert_eq!(tank.amount(), 600);
        // One variant at a time: another fluid is refused whole ...
        assert_eq!(tank.insert("minecraft:lava", 100), 0);
        assert_eq!(tank.fluid(), Some("minecraft:water"));
        // ... and its own fluid fills it to capacity, no further.
        assert_eq!(tank.insert("minecraft:water", 600), 400);
        assert_eq!(tank.amount(), FLUID_CAPACITY);
        assert_eq!(tank.free(), 0);
        assert_eq!(tank.extract(500), 500);
        assert_eq!(tank.amount(), 500);
        assert_eq!(tank.extract(1000), 500);
        assert!(tank.is_empty());
        assert_eq!(tank.fluid(), None);
        // A damaged save is clamped to the capacity; an empty tank forgets its fluid.
        assert_eq!(
            Tank::from_saved(Some("minecraft:water".into()), 5000).amount(),
            FLUID_CAPACITY
        );
        assert!(Tank::from_saved(Some("minecraft:water".into()), 0).is_empty());
        assert!(Tank::from_saved(None, 500).is_empty());
    }

    #[test]
    fn a_transfer_is_what_the_credit_source_and_room_allow() {
        assert_eq!(affordable(0, 1000, 1000), 0);
        assert_eq!(affordable(340, 334, 1000), 334, "the source holds 334");
        assert_eq!(affordable(340, 1000, 7), 7, "the tank has room for 7");
        assert_eq!(affordable(340, 1000, 1000), 340, "the credit is 340");
    }

    #[test]
    fn an_energy_cable_tier_holds_its_upstream_capacity_and_rate() {
        // Upstream `MICableTier.getMax()` = base EU x 8, both one cable's buffer and the
        // most one side moves per tick (`getMaxConnectionTransfer`).
        assert_eq!(CableTier::Lv.capacity(), 256);
        assert_eq!(CableTier::Mv.capacity(), 1024);
        assert_eq!(CableTier::Hv.capacity(), 8192);
        assert_eq!(CableTier::Ev.capacity(), 65_536);
        assert_eq!(CableTier::Superconductor.capacity(), 1_024_000_000);
        for tier in CableTier::ALL {
            assert_eq!(tier.transfer(), tier.capacity(), "{}", tier.name());
        }
        assert_eq!(CableTier::named("lv"), Some(CableTier::Lv));
        assert_eq!(
            CableTier::named("superconductor"),
            Some(CableTier::Superconductor)
        );
        assert_eq!(CableTier::named("hv_cable"), None);
        assert_eq!(CableTier::Lv.name(), "lv");
    }

    #[test]
    fn a_saved_cable_energy_is_clamped_to_its_tier() {
        // Upstream `readNbt`: Math.max(0, Math.min(saved, getMaxEnergy())).
        assert_eq!(clamp_energy(-5, 256), 0);
        assert_eq!(clamp_energy(200, 256), 200);
        assert_eq!(clamp_energy(5000, 256), 256);
        assert_eq!(clamp_energy(i32::MAX, 1_024_000_000), 1_024_000_000);
        assert_eq!(room(256, 200), 56);
        assert_eq!(room(256, 256), 0);
        assert_eq!(room(256, 300), 0);
    }

    #[test]
    fn a_transfer_moves_no_more_than_the_rate_the_source_and_the_room() {
        assert_eq!(transferable(256, 1000, 1000), 256);
        assert_eq!(transferable(256, 100, 1000), 100);
        assert_eq!(transferable(256, 1000, 7), 7);
        assert_eq!(transferable(256, 0, 1000), 0);
        assert_eq!(transferable(256, 1000, 0), 0);
    }

    #[test]
    fn a_networks_energy_is_separated_lowest_capacity_first() {
        // Below the smallest capacity: an equal share each.
        assert_eq!(separate(200, &[256, 256]), vec![100, 100]);
        // Every share is kept when the total fits; beyond the capacities the excess is
        // dropped, as upstream's leftover in the combined storage would be.
        for stored in [0, 1, 137, 511, 512] {
            let shares = separate(stored, &[256, 256]);
            assert_eq!(shares.iter().sum::<u32>(), stored, "stored {stored}");
        }
        assert_eq!(separate(700, &[256, 256]), vec![256, 256]);
        // A full network takes exactly its capacities.
        assert_eq!(separate(256 * 3, &[256, 256, 256]), vec![256, 256, 256]);
        // One node's cap binds: the smallest nodes fill first, the rest flows on.
        assert_eq!(separate(700, &[256, 1024]), vec![256, 444]);
        assert_eq!(separate(400, &[1024, 256]), vec![200, 200]);
    }

    #[test]
    fn an_attractors_side_is_filled_before_other_endpoints() {
        let reachable = Reach::from_parts(vec![([0, 0, 0], 0), ([1, 0, 0], 1), ([2, 0, 0], 2)]);
        let endpoints = [
            Endpoint {
                pipe: [2, 0, 0],
                face: UP,
            },
            Endpoint {
                pipe: [1, 0, 0],
                face: NORTH,
            },
            Endpoint {
                pipe: [0, 0, 0],
                face: WEST,
            },
            Endpoint {
                pipe: [1, 0, 0],
                face: SOUTH,
            },
        ];
        // Plain endpoints: nearest first, then face order.
        assert_eq!(
            fluid_distribution_order(&reachable, &endpoints, |_, _| false),
            vec![2, 1, 3, 0]
        );
        // The far attractor is filled first (upstream distributes into attractors
        // before the other endpoints), the rest keep their order.
        let attractor = |pipe: Pos, face: Face| (pipe, face) == ([2, 0, 0], UP);
        assert_eq!(
            fluid_distribution_order(&reachable, &endpoints, attractor),
            vec![0, 2, 1, 3]
        );
    }

    #[test]
    fn a_filter_passes_what_its_list_and_mode_allow() {
        // Upstream `ItemCachedFilter.matchesItem`: isListed == (inversion == WHITELIST).
        let mut filter = Filter::new();
        assert_eq!(
            filter.mode(),
            FilterMode::Blacklist,
            "upstream's default inversion"
        );
        assert!(
            filter.accepts("minecraft:stone"),
            "an empty blacklist passes everything"
        );
        assert!(filter.add("minecraft:dirt"));
        assert!(!filter.accepts("minecraft:dirt"));
        assert!(filter.accepts("minecraft:stone"));
        assert!(
            !filter.add("minecraft:dirt"),
            "a listed item is not listed twice"
        );
        // Three entries at most (upstream's MAX_FILTER); the next is refused.
        assert!(filter.add("minecraft:stone"));
        assert!(filter.add("minecraft:gravel"));
        assert!(!filter.add("minecraft:sand"), "the filter is full");
        assert_eq!(filter.items().len(), FILTER_SLOTS);
        // A whitelist passes only what it lists, and an empty one nothing.
        filter.set_mode(FilterMode::Whitelist);
        assert!(filter.accepts("minecraft:dirt"));
        assert!(!filter.accepts("minecraft:sand"));
        filter.clear();
        assert!(
            !filter.accepts("minecraft:dirt"),
            "an empty whitelist refuses"
        );
        // The readout names the items, and a blacklist is marked.
        assert_eq!(filter.readout(), "none");
        assert_eq!(
            Filter::blacklisting("minecraft:stone").readout(),
            "stone (blacklist)"
        );
        assert_eq!(Filter::with_item("minecraft:stone").readout(), "stone");
        // A saved filter is clamped to three items and a known mode.
        let ids = ["a", "b", "c", "d"].map(str::to_owned);
        let saved = Filter::from_saved(Some("whitelist"), ids);
        assert_eq!(saved.mode(), FilterMode::Whitelist);
        assert_eq!(saved.items().len(), FILTER_SLOTS);
        let odd = Filter::from_saved(Some("sideways"), std::iter::empty());
        assert_eq!(odd.mode(), FilterMode::Blacklist);
        assert_eq!(FilterMode::named("whitelist"), Some(FilterMode::Whitelist));
        assert_eq!(FilterMode::named("both"), None);
    }

    #[test]
    fn filters_are_per_side_and_an_unfiltered_side_takes_everything() {
        let mut filters = Filters::new();
        assert_eq!(filters.get(EAST), &Filter::new());
        assert!(
            filters.accepts(EAST, "minecraft:stone"),
            "no filter passes all"
        );
        filters.set(EAST, Filter::with_item("minecraft:stone"));
        assert!(filters.accepts(EAST, "minecraft:stone"));
        assert!(!filters.accepts(EAST, "minecraft:dirt"));
        assert!(
            filters.accepts(WEST, "minecraft:dirt"),
            "the other side is unfiltered"
        );
    }

    #[test]
    fn an_inhibited_endpoint_sorts_after_every_plain_one() {
        let reachable = Reach::from_parts(vec![([0, 0, 0], 0), ([1, 0, 0], 1)]);
        let endpoints = [
            Endpoint {
                pipe: [0, 0, 0],
                face: NORTH,
            },
            Endpoint {
                pipe: [1, 0, 0],
                face: EAST,
            },
        ];
        let source = Endpoint {
            pipe: [0, 0, 0],
            face: WEST,
        };
        let order = destination_order(&reachable, &endpoints, source);
        assert_eq!(order, vec![0, 1]);
        assert_eq!(demote(order.clone(), &endpoints, |_, _| false), order);
        // An inhibitor on the nearest side sends the operation to the far one first.
        let near = |pipe: Pos, face: Face| pipe == [0, 0, 0] && face == NORTH;
        assert_eq!(demote(order, &endpoints, near), vec![1, 0]);
    }
}
