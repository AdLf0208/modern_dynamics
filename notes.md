# Modern Dynamics → Horizon

Port of **Modern Dynamics 0.9.6** (`Technici4n/Modern-Dynamics`, **LGPLv3** per
the jar's `neoforge.mods.toml`), Minecraft 1.21.1 NeoForge, from the exact
ATM10 jar: `Modern-Dynamics-0.9.6.jar`, **707,745 B**, SHA-1
`3f206d55dc002f217a2a4e5b1cce9327fd67bfa6` (matches the pack's
`modrinthHash`), SHA-256
`4357833f16a8f890e4399de3c606a27644add1384d5d1e7246648a818e9cbdab`,
CurseForge hash `1914015235`. Provenance and the carried files:
[`../_shared/carry-work/moderndynamics/SOURCE.md`](../_shared/carry-work/moderndynamics/SOURCE.md).

**Slice 1 scope.** The **item pipe**: the `moderndynamics:item_pipe` block,
its six-side connection state, and item transfer between the inventories it
joins through the **extractor** attachment (`moderndynamics:extractor`) at
upstream's defaults. Fluid/energy pipes, the attractor/filter/inhibitor, the
wrench, upgrades, the screen and the rest of the mod are gaps.

**Slice 2 (2026-11-21).** The **attractor** attachment
(`moderndynamics:attractor`): the reverse of the extractor — it pulls from the
pipe network into the inventory on its side — at SDK nightly `0a875da`,
package **0.2.2**. The whole slice, its red→green, its in-game transcript and
its coverage table are in [`## Slice 2 — the attractor`](#slice-2--the-attractor-package-022)
at the end of this file.

**Slice 3 (2026-12-18).** The **fluid pipe** (`moderndynamics:fluid_pipe`):
the same pipe block and attachment model with a fluid host, a saved tank on
each pipe, the banked 20 mB/tick allowance and the attractor-first
distribution, at the campaign pin **`7ec3f5b`**, package **0.2.3**. The whole
slice, its red→green, its in-game transcript and its coverage table are in
[`## Slice 3 — the fluid pipe`](#slice-3--the-fluid-pipe-package-023) at the end
of this file.

**Slice 4 (2026-12-19).** The **energy cables** (`lv_cable` … `superconductor_cable`)
and the **machine extender**, at the campaign pin **`7ec3f5b`**, package **0.2.4**.
The whole slice, its red→green, its in-game transcript and its coverage table are in
[`## Slice 4 — the energy cables and the machine extender`](#slice-4--the-energy-cables-and-the-machine-extender-package-024)
at the end of this file.

**Slice 5 (2026-12-19).** The **filter and inhibitor attachments** (a saved per-side filter
list gating insertion, the inhibitor's endpoint demotion, `/moderndynamics filter`), at the
campaign pin **`7ec3f5b`**, package **0.2.5**. The whole slice is in
[`## Slice 5 — the filter and inhibitor attachments`](#slice-5--the-filter-and-inhibitor-attachments-package-025)
at the end of this file.

**Slice 6 (2026-12-19).** The **wrench** (a saved per-side connection blacklist, the wrench
right-click toggling a side or taking an attachment off, and the off-hand rules on
placement), at the campaign pin **`7ec3f5b`**, package **0.2.6**. The whole slice is in
[`## Slice 6 — the wrench`](#slice-6--the-wrench-package-026) at the end of this file.

**Slice 7 (2026-12-20).** The **attachment screen** (an empty-hand right-click opens the pipe's
menu: six rows of three filter slots, one mode data slot per side; the filter lists are edited
there), at the campaign pin **`7ec3f5b`**, package **0.2.7**. The whole slice is in
[`## Slice 7 — the attachment screen`](#slice-7--the-attachment-screen-package-027) at the end of
this file.

**Slice 8 (2026-12-20).** The attachments' **redstone mode** (`IGNORED`/`HIGH`/`LOW`, upstream
`RedstoneMode`): a saved per-side mode that stops an extractor or attractor while the pipe's
redstone signal disagrees with it, written by `/moderndynamics mode` and shown on the screen's
data slots, at the campaign pin **`7ec3f5b`**, package **0.2.8**. The whole slice is in
[`## Slice 8 — the attachment redstone mode`](#slice-8--the-attachment-redstone-mode-package-028)
at the end of this file.

**Slice 9 (2026-12-20).** **LOW mode in game** (T rig: unpowered moves, powered stops,
`SELFTEST=redstone` untouched) and the **destination-side gate** (an endpoint's attachment
redstone mode is consulted before insertion, upstream's travel-end check), at the campaign pin
**`7ec3f5b`**, package **0.2.9**. The whole slice is in
[`## Slice 9 — LOW mode in game and the destination-side gate`](#slice-9--low-mode-in-game-and-the-destination-side-gate-package-029)
at the end of this file.

**Slice 10 (2026-12-20).** The **max-items setting** (`MaxItems`, upstream `AttachedIo.maxItemsExtracted`):
a saved per-side budget that the extractor's and attractor's operation spends, written by
`/moderndynamics max` and printed by `info`, at the campaign pin **`7ec3f5b`**, package **0.2.10**. The
whole slice is in
[`## Slice 10 — the max-items setting`](#slice-10--the-max-items-setting-package-0210) at the end of this file.

**Slice 11 (2026-12-20).** The **max-in-inventory setting** (upstream `AttachedIo.maxItemsInInventory`,
the other half of the max-items pair: a cap on the total items a destination inventory may hold,
0 = Infinite), written by `/moderndynamics maxinv` and printed by `info`, at the campaign pin
**`7ec3f5b`**, package **0.2.11**. The whole slice is in
[`## Slice 11 — the max-in-inventory setting`](#slice-11--the-max-in-inventory-setting-package-0211) at the end of this file.

**Slice 12 (2026-12-20).** The **routing modes** (upstream `RoutingMode`: FURTHEST, RANDOM and
ROUND_ROBIN beside the default CLOSEST) as a saved per-side mode read by the extractor's and
attractor's destination order, with a saved round-robin cursor, written by
`/moderndynamics route` and printed by `info`, at the campaign pin **`7ec3f5b`**, package
**0.2.12**. The whole slice is in
[`## Slice 12 — the routing modes`](#slice-12--the-routing-modes-package-0212) at the end of this file.

**Slice 17 (2026-12-21).** The **screen's upgrade panel and the filter-slot growth** (four upgrade
slots per side in the pipe's container and on its screen, a side's filter list reading
`filter_size = clamp(3 + addFilterSlots, 0, 15)` slots, and the menu rules behind both), at the
campaign pin **`7ec3f5b`**, package **0.2.16**. The whole slice is in
[`## Slice 17`](#slice-17--the-screens-upgrade-panel-and-the-filter-slot-growth-package-0216) at the
end of this file. (Slices 13–16 are recorded only as their own sections at the end of the file.)

**Class + tier:** `content` / **`machines`** (`ports/ledger.csv`; provenance
`ports/_shared/source-map/atm10-sources.csv` row `moderndynamics`). Approach
per Horizon's `docs/modpacks.md`: a machines mod is a block entity plus a
capability-style transfer on its own tick, so this is a native slice with a
content half (block, item, models, textures, lang, recipes, loot), not a
data-only carry. `precheck-mod.py moderndynamics` reports `content · machines ·
core · P0`, licence `LGPL-3.0-only` rank 1.

**Licence:** LGPL-3.0-only → **rank 1** (copyleft). A published port may be
redistributed under the same licence with its complete corresponding source;
local-only until the maintainer approves publishing (ARCHITECTURE.md §8).
**Why now:** the licence-first, core-before-add-ons queue; Modern Dynamics is a
core mechanics mod with no required parent (its optional MI/AE2/IE/RS/TR
integrations are data-file compat, not dependencies).

**Format (2026-11-18): migrated to the SDK layout.** This port is now **one flat
`moderndynamics.hmod`** — `horizon-mod.toml` + `Cargo.toml` + `src/` + `assets/` +
`data/` — built by `cargo horizon-mod` against the SDK nightly
**`0b14f8acfd97fa2c750e42795249dcc981178ca4`** (mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, launcher ≥ 0.2.70), version
**0.2.0**. The retired `.hnmod` container, `mixins/<id>/`, `horizon-mixin.toml`,
`compatibility.json`, `rust-toolchain.toml`, the `tools/horizon.py` stage/build
wrapper and the AE2 content embedding are gone; `src/runtime.rs` is
**byte-identical** to the retired file and so are its 10 tests. The whole recipe,
the helper→hook table, the traps and the current gaps are in
[`## Migration to the SDK format`](#migration-to-the-sdk-format); the sections
below describe the retired bundle and are history.

**Upstream analysis:** repository <https://github.com/Technici4n/Modern-Dynamics>,
commit `e8e40f02966406acca712fbd36ee847f70bd528e` (2026-07-19, shallow clone in
`ports/_shared/upstream/moderndynamics`, deleted after these notes were
written). Files read and the behaviour extracted (connections, the extractor's
defaults, path order, insertion) are in [`FINDINGS.md`](FINDINGS.md). No Java
was copied or translated and the jar was not decompiled.

## What slice 1 does

- **The block.** `moderndynamics:item_pipe` (template `minecraft:stone`,
  hardness 0.2 from upstream's `destroyTime`, no occlusion, no tool, no
  redstone conduction, a 6 px core outline) with six boolean state properties
  `down`…`east` and a `multipart` blockstate (6 px core + one 6 px arm per
  connected side, the carried `pipe/item_pipe/base` and `straight` textures).
  A self-drop loot table and the jar's recipe (glass + iron ingot → 8).
- **Connections.** A side connects to another item pipe, or to a block with an
  item container reachable from the touching side (the pin's
  `native_container_slots`, API 48). The state is recomputed after every level
  tick and written only when it changed.
- **The extractor.** `moderndynamics:extractor` (carried texture and model,
  the jar's recipe) is placed on a pipe side by right-clicking the pipe with it
  (`right_click_block`, API 21; consumed outside creative), exactly upstream's
  `useItemOn` on a visible side. The side is saved in the block entity as an
  `attachments` mask, so it survives a relaunch.
- **Transfer.** Every **40 ticks** (`getItemOperationTickDelay` with no
  upgrades) each extractor moves up to **4 items** (`getItemsPerOperation`)
  from the inventory on its side into the network's other inventories, nearest
  first (`RoutingMode.CLOSEST`, the default), one destination after another
  until the batch is spent, through `native_move_items` (API 48) so an item the
  target refuses stays in its slot. An attached side never continues the pipe
  network (upstream's `ItemHost.canConnectTo`).
- **Readout.** `/moderndynamics info <x> <y> <z>` prints the connections, the
  extractor sides and the cadence; `/moderndynamics attach|detach <x> <y> <z>
  <side>` is the harness path for the side selection upstream takes from the
  click point.

### Deliberate deviations

| Upstream | Here | Why |
|---|---|---|
| Connections are block-entity data drawn by a custom model loader | six boolean states + `multipart` | the pin has no custom model loader; this is `docs/mods.md`'s own pipe example |
| `waterlogged` state | none | content blocks cannot waterlog here; the pipe is not a water source |
| A pipe/tank arm style for pipes vs an 8 px connector for inventories | one arm style for both | the drawn state only says "connected"; cosmetic |
| Outline is core + arms + connectors | the 6 px core only | one shape table cannot vary with six booleans without 64 entries (same as `enderio`) |
| Each extractor ticks on its own `lastOperationTick` | an operation every 40 ticks offset by the pipe's position | the pin reverts block-entity writes made from a tick, so a saved per-side cursor would not stick; the rate and batch are upstream's |
| Items travel as `TravelingItem`s along the paths, with a stuffed buffer for refused items | `native_move_items` moves them between the two inventories in one call; a refused item stays in the source | no item-travel renderer or stuffed buffer in this slice; nothing is lost |
| The attached side is chosen from the click point on the connector | the clicked face, or `/moderndynamics attach` | the pin's hook gives the clicked face only; a side facing a chest is occluded by that chest |
| Extractor settings in a screen (filters, redstone, routing) | none | screen work; upstream's defaults are baked |

## Slice boundary and gaps

Implemented: the pipe block/item and carried content, the six-side connection
state, extractor placement (item and command), the 40-tick / 4-item operation
with nearest-first insertion, refusal (no loss), `/moderndynamics info`
`attach|detach`, and persistence across a relaunch. Slice 2 added the attractor,
slice 3 the fluid pipe, slice 4 the energy cables and the machine extender, and
slice 5 the filter and inhibitor attachments with `/moderndynamics filter`.

Not implemented (planned slices):

1. ~~the five energy cables (LV/MV/HV/EV/superconductor) and the machine
   extender~~ — **ported in slice 4** (0.2.4); the fluid pipe was slice 3;
2. **attractor**, **filter** and **inhibitor** attachments, the **wrench**
   (connection blacklist, attachment removal, off-hand placement rules) and the
   attachment **screen** (filters; oversending, max items and redstone mode
   remain) plus the **attachment upgrade** data (item/fluid speed, count,
   frequency) — the wrench is **ported in slice 6** (0.2.6), the screen in
   slice 7 (0.2.7), the redstone mode in slice 8 (0.2.8) and the max-items
   setting in slice 10 (0.2.10), the upgrade data in slice 16 (0.2.15) and the
   screen's **upgrade panel plus the filter-slot growth** in slice 17 (0.2.16);
   the screen's oversending setting remains;
3. the **routing modes** other than CLOSEST (FURTHEST, RANDOM, ROUND_ROBIN),
   priorities, and the stuffed-item retry path — the four modes are **ported in
   slice 12** (0.2.12) and the stuffed-item retry path in slice 13 (0.2.13);
   the "priorities" item is **retracted** (measured 2026-12-20: upstream has no
   attachment priority setting, see the slice 14 audit and
   `ports/_shared/evidence/moderndynamics-priority-audit/`);
4. **item travel** rendering, the pipe's own textures on the arms per type,
   waterlogging, the pickup/clone behaviours;
5. the **JEI/EMI/REI/Jade** plugins, the debug tool and the config.

Known limits: a refused batch is retried from the source next operation (no
stuffed buffer); the connection refresh runs for every loaded pipe each level
tick (fine for a handful, a per-chunk cache is later work); `/moderndynamics
attach` exists only because the pin's right-click gives the face, not the point.

## Migration to the SDK format

*Written 2026-11-18 from this port, after `imfast` (code-only) and `rangedpumps`
(block entity + content) proved the recipe. This port is the first **machines**
one with a carried content half, so its file map is the one to copy.*

**Why.** Horizon's mod-API merge (#16941, launcher ≥ 0.2.70) retired `.hnmod` and
the registry closed this port's submission (PR **#826**) with *"republish this as
a native `.hmod` with the SDK from the next Nightly"*. One flat `.hmod` is now the
unit: content, native code, or both. Pins: SDK nightly
**`0b14f8acfd97fa2c750e42795249dcc981178ca4`** (package_format 6, content API 0.2,
rust 1.99.1), mixins **`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`**, game 26.3,
`cargo-horizon-mod` from `horizon-rust/horizon@main`.

### Files created, moved and deleted

| Action | Path |
|---|---|
| created | `horizon-mod.toml` — the only manifest and the only identity (`id`, `version = "0.2.0"`, `api = "0.2"`, `side = "both"`, `capabilities = ["registries"]`, `[native]` pins) |
| created | `Cargo.toml` — one crate, `moderndynamics` 0.2.0, edition 2024, `publish = false`, only `horizon-mod-api` from `.horizon/sdk/` |
| created | `src/lib.rs` — the one `impl Hooks` plus the pipe's `BlockPart` and `BlockEntityPart` |
| created | `.gitignore` — `/target`, `/.horizon`, `/Cargo.lock` (trap 8) |
| created | `src/runtime.rs` — `cp` from the retired tree, byte-identical: sha256 `c2def55decb2f76048f7852139cd3a64f6cfe01f7c96e4535d144d1c0a54082e` (the same bytes are inside the package) |
| moved | `content/assets/moderndynamics/` → `assets/moderndynamics/`; `content/data/moderndynamics/` → `data/moderndynamics/` (byte-identical, same 20 files) |
| rewritten | `README.md`, `LICENSE-NOTICE.md`, `tools/e2e.sh`, this section |
| deleted → evidence | `mixins/moderndynamics/` (11 files: `horizon-mixin.toml`, `runtime.rs`, `support.rs`, `block_entity.rs`, `level_tick.rs`, `right_click.rs`, `register.rs`, `perform.rs`, `embedded_content.rs`, `data/moderndynamics-content.hmod`), `moderndynamics.hnmod` (27,024 B), `compatibility.json`, `rust-toolchain.toml`, the old `Cargo.toml`/`Cargo.lock`, `content/` (`horizon-mod.toml`, the built `.hmod`), `tools/horizon.py`, `tools/package.py`, `tools/package.sh`, `tools/stamp_license.py`, `tools/hmod-load.sh`, `tools/test_stage.py`, `tools/test_template.py`, `tools/audit/`, the retired `tools/e2e.sh` |
| kept | `notes.md`, `FINDINGS.md`, `LICENSE`, `moderndynamics.hmod` (rebuilt at the port root) |

The retired tree's last state is kept, for reading only, at
[`ports/_shared/evidence/moderndynamics/retired-hnmod-0.1.0/`](../_shared/evidence/moderndynamics/retired-hnmod-0.1.0/)
(`mixins/`, the `.hnmod`, `content/` with its 20-entry `.hmod`, the old tools and
`e2e.sh`).

### One package, content included

The retired bundle had to embed its content (AE2's `content_root` pattern) because
the registry keeps one file per project. **The SDK package carries the content
itself** — `assets/` and `data/` sit at the package root beside `src/` — so the
`embedded-content` injection, `native_data!`, the `.horizon-cache` write and its
byte-identity check are all gone, and the portrait is the whole deliverable.

### Helper → hook → SDK method

| Old `.hnmod` injection | Old helper | New SDK surface |
|---|---|---|
| `block_entity` HEAD (`(id, NBT)` factory) | `block_entity.rs` → `support.rs` | `Registrar::block_entity_type("item_pipe").blocks(&[PIPE]).build()` + `Registrar::block_entity_part(&kind, Pipe)` — the game creates the entity, starting empty |
| — (no tick hook was needed: a level sweep did the work) | — | `BlockEntityPart::block_entity_ticks` → `event.ticks = true`, then `BlockEntityPart::block_entity_tick` per pipe |
| `level_tick_post` HEAD (walk **every** pipe in `game.world.block_entities`) | `level_tick.rs` → `support.rs` | **no world scan exists**: each pipe refreshes its own six connections in its own tick, and the network walk starts from that pipe (`LevelRef::block`, `LevelRef::capability(&ITEMS, ..)`, `BlockEntityRef::data`) |
| `native_container_slots` / `native_move_items` | `support.rs` | `LevelRef::capability(host, &ITEMS, pos, Some(side))` → `ResourceHandler<ItemResource>`, then `move_resources(..)` inside `host.transaction(..)` |
| `native_block_property` / `native_set_block_property_with` | `support.rs` | `LevelRef::block_property(host, pos, key)` / `host.set_block_property_with(pos, key, value, BlockUpdateFlags::CLIENTS.bits())` |
| `right_click_block` HEAD (held item, take it, creative guard) | `right_click.rs` → `support.rs` | `BlockPart::use_item_on` on the pipe block (`BlockClick { pos, hit.face, stack, hand, player }`), consumption through `ItemPlace::PlayerHand { player, hand }.extract(..)` **in the same transaction as the attachment write** — which already leaves a creative player's hand alone |
| `register_commands` HEAD | `register.rs` | `Hooks::register_commands` + `Command::new(..)` (same three usage strings) |
| `perform_command` HEAD (`&str` line) | `perform.rs` | `Hooks::run_mod_command` with a parsed `CommandInvocation` (`literals`, `argument("pos") -> BlockPos`, `argument("side") -> String`) |
| `content_root` HEAD (AE2 embedding) | `embedded_content.rs` | **not needed** — one package carries content and code |
| `game.native_feedback(Text)` | `support.rs` | `host.commands().feedback(Text)` for commands, `PlayerRef::tell(host, Text)` for the right-click readout |
| `game.world.block_entities` (direct map) | `support.rs` | `event.entity.nbt` in the pipe's own tick (writable and written back), `BlockEntityRef::data`/`replace_data` elsewhere |

`src/runtime.rs`'s decisions (the 40-tick / 4-item rate, the phase, the network
walk, nearest-first order, the batch budget, the attachment mask and its saved
form) are unchanged; only the game calls around them are typed now.

**One placement deviation, for the better:** the retired helper wrote the
attachment and then took the item, so a refused write still consumed it. The SDK
version puts both writes in one `host.transaction(..)`: one item leaves the hand
*iff* the side gets its extractor, and an abort rolls both back. A creative
player's hand is left alone by `ItemPlace::extract`, as upstream's
`stack.shrink` guard intends.

### Build and check (the SDK ladder)

`build-slot.sh` still speaks the retired tool, so — as the brief says — the SDK
commands run **directly in the port** (`CARGO_INCREMENTAL=0`, no staging, no
`--target-dir`); the runner is used only as the lease around them:

```sh
cd ports/moderndynamics
cargo horizon-mod build                   # fetches .horizon/sdk/ on first use, packs
cp target/horizon-mod/moderndynamics.hmod ./moderndynamics.hmod
rm -f Cargo.lock                          # trap 8, before the final build
cargo horizon-mod check moderndynamics.hmod
cargo horizon-mod check moderndynamics.hmod --json
cargo horizon-mod fits moderndynamics.hmod --build nightly
```

### Traps (measured on this migration)

1. **`cargo horizon-mod` must run inside the package.** From the campaign root it
   answers `error: horizon-mod.toml: No such file or directory (os error 2)`.
2. **`build-slot.sh run --step check -- bash -c 'cd ports/moderndynamics && …'`
   is the right shape**, but the SDK tool does the compile itself: there is no
   staged tree and no `python3 tools/horizon.py` any more.
3. **`runtime.rs` is `impl Fn`-only where it walks.** `reachable(pipes, start,
   linked: impl Fn(..))` cannot call the host, so the pipe-to-pipe links are
   worked out first (`pipe_links`, a `BTreeSet<(Pos, Face)>`) and the predicate
   only reads them. A closure that tried `attachments_at(host, ..)` failed with
   `E0596: cannot borrow *host as mutable … Fn closure`.
4. **There is no `host.game_extract`.** `game_stack`/`game_insert`/`game_extract`
   live on `ItemsBackendMut`, the game-side backend, not on any host trait. The
   mod-facing write is `ItemPlace::extract` (or `insert`/`exchange`) inside
   `host.transaction(..)`; `ItemPlace::PlayerHand` is a player's hand.
5. **`host.set_block_property_with` takes `i32` flags, not `BlockUpdateFlags`.**
   Pass `BlockUpdateFlags::CLIENTS.bits()` (`bits()` is `doc(hidden)` but public).
6. **A pipe's entity is out of the world during its own tick.** `host.block_entity`
   answers `None` for it, so the tick passes its own attachment mask down instead
   of reading it back; a `neighbour(..)` that asked `attachments_at` for the pipe
   being ticked would silently lose its extractor sides.
7. **Rust 1.97 clippy denies `question_mark`**: `let Some(x) = f() else { return
   None };` must be `let x = f()?;` in an `Option` function.
8. **`Cargo.lock` must not be packed.** `cargo test`/`clippy` write one;
   `cargo horizon-mod build` then adds it and the artifact changes. `rm -f
   Cargo.lock` immediately before the final build; the delivered package has 25
   entries and no lock.
9. **The builder packs root files.** `README.md`, `LICENSE`, `LICENSE-NOTICE.md`
   are inside the `.hmod`, so editing the README changes the sha256: rebuild
   before quoting one. `notes.md`, `FINDINGS.md` and `tools/` are not packed.
10. **`check --json` reports `"capabilities":[]` and `"side":null`** for a native
    package even though the manifest carries both (`rangedpumps`' check reports the
    same). Read `side`/`capabilities` from the manifest, not from the report.
11. **No `--dev-mod`, no embedded copy, no negative control leg.** With one package
    the old `EMBEDDED`/`CONTROL` legs and the `.horizon-cache` comparison are
    meaningless; `tools/e2e.sh` keeps the A–F scenario and takes
    `GAME=<launcher-built horizon-client>`.

### Gaps (current, superseding the retired-format list below)

1. ~~The five energy cables (LV…EV, superconductor) and the machine extender~~
   are **ported in slice 4** (0.2.4; the fluid pipe was slice 3).
2. **Filter and inhibitor** attachments, the **wrench** (connection blacklist,
   attachment removal, off-hand rules), the attachment **screen** (filters,
   oversending, max items, redstone mode) and the attachment **upgrade** data
   (speed, count, frequency). The **attractor** was this gap's first item and is
   now ported (slice 2); the **filter and inhibitor are ported in slice 5**; the
   **wrench is ported in slice 6**, the **attachment screen in slice 7**
   (0.2.7, the filter lists and modes), the **redstone mode in slice 8**
   (0.2.8) and the **max-items setting in slice 10** (0.2.10); what remains here
   is the screen's oversending setting and the upgrade data.
3. **Routing modes** other than `CLOSEST` (FURTHEST, RANDOM, ROUND_ROBIN),
   priorities, and the stuffed-item retry path. The four modes are **ported in
   slice 12** (0.2.12) and the retry path in slice 13 (0.2.13); **priorities is
   retracted** — no attachment priority exists upstream (measured 2026-12-20,
   slice 14 audit).
4. **Item travel** rendering, per-type pipe textures on the arms, waterlogging,
   the pickup/clone behaviours.
5. **JEI/EMI/REI/Jade** plugins, the debug tool and the config.
6. **No in-game re-proof at this build.** The scenario needs a game the launcher
   built from this package at SDK `0b14f8a`; this machine has neither a
   `0b14f8a` game nor `horizon-launcher`. `tools/e2e.sh` was rewritten for the
   new layout and its assertions are unchanged; the 0.1.0 run's four logs
   (`e2e.log`, `e2e-selftest.log`, `e2e-embedded.log`,
   `e2e-embedded-selftest.log`) remain the behaviour's evidence and
   `check-e2e-logs.py moderndynamics --strict` still audits them.
7. **The connections refresh per pipe, in that pipe's tick** (the pin has no
   loaded-block-entity scan), so a pipe shows a neighbour change at most one
   server tick late; the 0.1.0 level sweep had the same one-tick latency but
   walked every pipe in one place. Two extractors that fall on the same tick
   now run in the game's block-entity order rather than in pipe-position order —
   only visible when two extractions contend for one destination in the same
   operation; upstream ticks its attachments in their own insertion order too.
8. **`/moderndynamics attach|detach` remains** because the pin's click gives the
   clicked face, not the click point on the connector.
9. **`BlockClick.dimension` is a `LevelDimension` while `LevelRef::dimension()` is
   a `DimensionKey`**, so `use_item_on` takes the in-place level rather than
   matching the click's dimension. It cannot matter (the click runs in the level
   being ticked), but the two types should agree — worth an upstream note.
10. **No `icon.png`**: optional (square, ≤512×512, ≤256 KiB); upstream ships none,
    so none is packed.
11. **The ARCHITECTURE §3 gap "block-entity writes inside a tick are reverted" is
    lifted** by the SDK: `BlockEntityTickEvent` carries a writable `entity.nbt`
    that is written back. This port still derives the operation phase from the
    pipe's position (byte-identical `runtime.rs`), so it does not use the new
    freedom yet; a future slice may keep a real per-side cursor instead.

### Changelog for the resubmission (0.2.0)

> Supersedes **#826**, closed because Horizon retired `.hnmod` (#17992). Changes:
> one flat SDK package (`horizon-mod.toml`, `api = "0.2"`, `[native]` pinned to
> `0b14f8a` / mixins `e59da90`, game 26.3) instead of an `.hnmod` plus a separate
> content mod; the carried content now travels **inside** the package
> (`assets/moderndynamics/`, `data/moderndynamics/`), so the AE2 embedded-content
> shim is gone; the six injection helpers became one `impl mod_api::Hooks` plus
> the pipe's `BlockPart`/`BlockEntityPart` (a declared block entity type instead of
> a factory hook, a tick on the pipe itself instead of a level sweep, the
> right-click placement as `use_item_on` with `ItemPlace` consumption, the
> transfer through the `horizon:items` capability and `move_resources`, the
> commands as `register_commands` + `run_mod_command`); `src/runtime.rs` and its
> 10 tests are unchanged, byte for byte. Behaviour is the same item pipe, its six
> connections, the extractor at 4 items per 40 ticks nearest-first, and
> `/moderndynamics info|attach|detach`.

### Migration verification (SDK `0b14f8a`, 2026-11-18)

Every compile/test step ran through `ports/tools/build-slot.sh` (`BUILD_LOCAL=1`,
`CARGO_INCREMENTAL=0`); logs in `ports/_shared/evidence/moderndynamics/`.

| Check | Command | Result |
|---|---|---|
| Runtime unit tests | `cargo test` | **10 passed**, 0 failed (`sdk-test.log`) |
| Lints | `cargo clippy --all-targets -- -D warnings` | exit 0, 0 warnings (`sdk-clippy.log`) |
| Formatting | `cargo fmt --check` | clean (`sdk-fmt.log`) |
| Package | `cargo horizon-mod build` | `target/horizon-mod/moderndynamics.hmod`, EXIT 0 (`sdk-build.log`) |
| Registry check | `cargo horizon-mod check moderndynamics.hmod` | `moderndynamics 0.2.0 (native-mod, format native-1/0b14f8acfd97fa2c750e42795249dcc981178ca4/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)`, **33,593 B**, sha256 `20fca6d83481645936840daa4259fdc84914bcccf7bcae76ef3db5498bf6f7d8`, **EXIT 0** (`sdk-check.log`) |
| Check, machine form | `cargo horizon-mod check … --json` | `{"ok":true,…,"id":"moderndynamics","kind":"native-mod","version":"0.2.0","size":33593}` (`sdk-check-json.log`) |
| What it uses | `--uses` / the package's `uses.json` | **294** surface entries; the hooks are `block_entity(_tick/_ticks)`, `use_item_on`, `register_commands`, `run_mod_command` (`sdk-uses.log`) |
| Fits the pinned build | `cargo horizon-mod fits moderndynamics.hmod --build nightly` | `0b14f8a  made for`, **EXIT 0** (`sdk-fits.log`) |
| `runtime.rs` untouched | `unzip -p … src/runtime.rs \| sha256sum` | `c2def55d…082e`, byte for byte the retired file, and `cmp` clean |
| Package contents | `unzip -l` | **25 entries**: manifests, `LICENSE`, `LICENSE-NOTICE.md`, `README.md`, `src/lib.rs`, `src/runtime.rs`, `uses.json`, all 10 asset files and all 5 data files; **no `Cargo.lock`** |
| Fresh-clone repeat | `.horizon/`, `target/` and `Cargo.lock` removed, then `cargo horizon-mod build` | SDK fetched by itself; same **33,593 B**, same sha256 (`sdk-fresh-clone.log`) |

### Not re-run in this migration

- **The in-game e2e** (A–F, the relaunch, the selftest) — no launcher-built game
  at `0b14f8a` and no `horizon-launcher` here; gap 6. The 0.1.0 logs stand, and
  the scenario is the same code with the calls renamed in the table above.
- **The staged ladder** (`tools/horizon.py stage/check/test/build`) — those tools
  are deleted with the retired format.
- **The `.hmod` load check and its unmodded negative control**
  (`tools/hmod-load.sh`) — it launched the shared `1d63e0a` game with
  `--dev-mod content`; a native package needs the launcher's native build, so the
  script is archived rather than rewritten.

Skills: superpowers/using-superpowers,brainstorming,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-port

## Review fixes (2026-11-18) — the registry's source review, package 0.2.1

The reviewer's file is `var/review/1202-moderndynamics.md` (**held: this blocked listing**). Every
item below is a change in the tree plus the test or run that pins it. New package:
**`moderndynamics.hmod` — 34,206 B, sha256 `af740f062fc54a97489f5d52dd01fd931e4987098a72083ba479c9622807f976`**,
25 entries, `check` = `moderndynamics 0.2.1 (native-mod, …)`, `fits --build nightly` = `0b14f8a made for`.

### 1. The carried art was upstream's, under CC-BY-NC-SA-4.0 (the licence finding)

**Reproduced.** The entry says LGPL-3.0-only, but the upstream repository's README puts the **art**
under CC-BY-NC-SA-4.0 while the code is LGPL-3.0. Comparing the 0.2.0 package's files against the
jar by sha256 found **seven** jar-identical files, not only the three the reviewer named:

| file | what it was |
|---|---|
| `textures/pipe/item_pipe/base.png`, `…/straight.png`, `textures/item/extractor.png` | upstream art (the three the reviewer cited) |
| `models/item/extractor.json` | the jar's own bytes |
| `loot_table/blocks/item_pipe.json` | the jar's own bytes |
| `recipe/extractor.json`, `recipe/item_pipe.json` | the jar's own bytes |

**Fixed the campaign way (ARCHITECTURE §8, the twilightforest ruling): regenerate the art, never carry
it.**

- `tools/gen_textures.py` **draws** the three textures from a fixed palette and closed-form patterns
  (a 32×32 steel plate with a bevelled rim and four rivets; a 32×32 arm band with a brass groove and
  an eight-pixel seam; a 16×16 brass funnel — ring, throat, nozzle). No randomness, no upstream file,
  `--check` re-renders and compares byte for byte.
- `tools/assemble_content.py` **rewrites** the item model, the loot table and both recipes from what
  they express (same ingredients, pattern, drop and model layer) in this port's own key order,
  indentation and trailing newline — the twilightforest "rewritten-from-semantics" category.
- `tools/check_provenance.py` is the machine check: it compares the sha256 of **every** packaged file
  against **every** entry of the jar and asserts **0 matches**, then writes `PROVENANCE.md` (one line
  per file, naming the generator or the rewrite).
- `LICENSE-NOTICE.md` and `README.md` now say the art is the port's own, why, and how to regenerate it.

**Pinned by:** `tools/check_provenance.py --check`. It is fail-capable and was **watched failing** on
the 0.2.0 package — `ports/_shared/evidence/moderndynamics/provenance-red-0.2.0.log`: `7 identical to a
jar entry`, exit 1. On 0.2.1: `25 packaged files; 0 identical to a jar entry`, exit 0
(`evidence/moderndynamics/provenance-green-0.2.1.log`).

### 2. `/moderndynamics attach|detach` edited any pipe with no reach, no ownership and no cost

**Reproduced** (`src/lib.rs:470` in 0.2.0): the two usages were plain `Command::new`, so any player
could put an extractor on — or strip one off — another player's pipe anywhere in the level, for free.

**Fixed** with the operator gate the level's own administrative commands use, plus the item cost:

- both usages are registered with **`Command::op(…, ADMIN_LEVEL)`** (`ADMIN_LEVEL = 2`, the level
  `/setblock` needs), so the server's command tree refuses them below it;
- the body re-checks `event.source.permission().level() >= 2` (defence in depth — a merged tree is not
  a guarantee a body may lean on) and answers `… needs an operator (permission level 2)`;
- an `attach` **from a player** takes one extractor from that player's main hand, in **one
  transaction** with the mask write (a refused placement never eats an item; a lost item never leaves
  a free extractor), exactly as the right-click path charges it. A source with no hand (console,
  command block, function) places without cost, as `/setblock` does. A **detach** costs nothing and
  returns nothing, as upstream's wrench takes the item off.
- `info` stays level 0: it only reads the caller-named pipe this mod owns.

**Pinned by:** `the_administrative_sides_need_an_operator` (runtime, `ADMIN_LEVEL` and
`may_administer` at 0/1/2/4) and, in game, the e2e's two new phases — the attach on a **fresh** pipe at
`56,100,0` must take exactly one extractor outside creative (survival: hand goes N→N−1), and an attach
with an **empty** hand must answer `no extractor in hand` and leave the mask at `extractors east`
(no `west`).

### 3. Each active extractor rebuilt and walked the whole network, quadratically

**Reproduced** (`src/lib.rs:262`, `:190`, `src/runtime.rs:164` in 0.2.0): `network_of` and
`reachable` asked a `Vec` for membership twice per link (`found.contains`, `pipes.contains`), so one
operation was quadratic in the network's size, with **no cap at all** — a long pipe line on the server
thread.

**Fixed:**

- `reachable` returns a **`Reach`** that carries whether the walk finished, and stops at
  **`MAX_NETWORK_PIPES = 256`** (the nearest pipes, because the walk is breadth-first, so
  nearest-first ordering survives the cap);
- membership is a `BTreeSet` in both the runtime walk and the glue's `network_of` (which keeps the
  same cap), so a link is looked up in log time instead of a linear scan;
- `run_extractors` resolves the **extracting sides first** and returns before any walk when none faces
  an inventory, so a pipe whose extractor faces air costs six neighbour reads, not a network walk.

**Pinned by:** `a_walk_stops_at_the_network_budget` — a 5,000-pipe line: the walk keeps exactly 256
pipes, reports `complete() == false`, and the `linked` predicate is called at most `6 × 256` times
(the quadratic version looked at every pipe on every link). `a_walk_that_fits_is_complete_and_finds_every_pipe`
keeps the old behaviour for a network inside the budget.

### 4. Upstream defect fixed: both recipes could never load at 26.3

**Proved from the artefact and the engine.** The jar's recipe files write an ingredient as
`{"item": "minecraft:glass"}`, the 1.21.1 NeoForge object form. At 26.3 an ingredient object must
carry a `type`/`neoforge:ingredient_type` (`crates/horizon-mod-vocab/src/__private/ingredient_parser.rs:186`,
`let kind = ingredient_kind(o)?`), and a plain item is the **string** form — vanilla's own
`data/minecraft/recipe/glass_pane.json` in the prepared 26.3 resources writes `"#": "minecraft:glass"`.
Carried as-is, the engine logged `recipes: invalid ingredient (unresolved tag or malformed input)` for
all six ingredients and **neither recipe loaded** (measured in the first in-game run at
`~/.cache/horizon-e2e/…/e2e-launcher.log`, before the fix).

**Fixed** in `tools/assemble_content.py`: ingredients are the 26.3 string form (`"minecraft:glass"`,
`"#tag"`), same pattern, same counts, same result shape. A player notices the pipe (8 per craft) and
the extractor are craftable again. Not an upstream report: 1.21.1 data is correct for 1.21.1.
`notes.md` records it here under the campaign's "fix, never reproduce" ruling.

**Pinned by:** the in-game run loads with **0** `invalid ingredient` lines (grep over the final
`e2e-launcher.log`) and the recipe is craftable — the same run that proves the behaviour.

### Ladder and in-game leg for 0.2.1

| Step | Command | Result |
|---|---|---|
| runtime RED | `cargo test --lib` before the budget/auth code | `error[E0433]: cannot find type Reach`, 12 errors — `evidence/moderndynamics/review-red-budget.log` |
| unit tests | `cargo test --lib --offline` | **13 passed**, 0 failed (was 10; +3) |
| lints | `cargo clippy --all-targets --offline -- -D warnings` | exit 0, 0 warnings |
| formatting | `cargo fmt --check` | clean (`runtime.rs` compared after the pass) |
| package | `cargo horizon-mod build` (+ `cp`), twice | `34,206 B`, sha256 `af740f06…07f976`, **byte-identical** runs |
| registry check | `cargo horizon-mod check moderndynamics.hmod` | `moderndynamics 0.2.1 (native-mod, format native-1/0b14f8a…/e59da90…, for 26.3)`, 34206 bytes, EXIT 0 |
| fits | `cargo horizon-mod fits moderndynamics.hmod --build nightly` | `0b14f8a made for`, EXIT 0 |
| provenance | `python3 tools/check_provenance.py --check` | `25 packaged files; 0 identical to a jar entry`, EXIT 0 |
| in-game | `ports/tools/launcher-game.sh run moderndynamics` | **PASS** + `EXIT:0` — `evidence/moderndynamics-e2e/e2e-launcher.log` |
| control | `GAME=$CONTROL_GAME` (the same Nightly, no package) | `FAIL: the game does not know moderndynamics:item_pipe…` + `EXIT:1` — `…-control.log` |
| selftest | `SELFTEST=1` | `FAIL: SELFTEST: the target chest holds 20 stone…` + `EXIT:1` — `…-selftest.log` |
| log gate | `check-e2e-logs.py moderndynamics-e2e --strict` | `logs=3 ok=3 missing-exit=0 bad-exit=0`, exit 0 |

**Trap recorded:** `horizon-launcher native-build` reuses a build while the package's **version** is
unchanged, so edits inside one version are invisible until the old `versions/native-…` folder and the
export are removed (or the version bumped). Two in-game runs failed on stale data before this was
noticed.

## Verification

*This table is the **0.1.0 (retired `.hnmod`) ladder**, kept as the behaviour's
evidence. The SDK package's own verification is the table in
[`## Migration to the SDK format`](#migration-to-the-sdk-format) above.*

Pin **`1d63e0a5a37a7a708eb0b32b49bf0dfeb28ed8a9`**, mixins
**`5a64af938ec86b00d53d16a408aabc0038fb3e57`** (schema 6). Every build, test
and e2e ran through `ports/tools/build-slot.sh` (`CARGO_INCREMENTAL=0`, no bare
cargo, no `--target-dir`); the in-game run used the pin-matched shared
`horizon-ctl` (`ports/_shared/bin/horizon-1d63e0a5/horizon-ctl`) and the
port-built fast game, built and run in **one** e2e lease.

### Ladder

| Step | Command (through the slot runner) | Result |
|---|---|---|
| runtime RED | `cargo test --locked --offline` (port) | `exit=101`, **80** `error[E…]` (the API did not exist yet) |
| runtime GREEN | `cargo test --locked --offline` | **10 passed**, 0 failed — `evidence/moderndynamics/test.log` |
| fmt + clippy | `cargo fmt --all --check`; `cargo clippy --all-targets --locked --offline -- -D warnings` | pass, **0 warnings** |
| stage | `python3 tools/horizon.py stage --horizon …/pins/horizon-1d63e0a` | `status: ok`, **6 injections, 2 modules** |
| check | `python3 tools/horizon.py check …` | `cargo_exit: 0`, **0 warnings** — `evidence/moderndynamics/check.log` |
| embedded tests | `python3 tools/horizon.py test …` (`--lib game::moderndynamics::tests`) | **10 passed**, 0 failed, 1240 filtered — `evidence/moderndynamics/test.log` |
| fast build | `python3 tools/horizon.py build …` | `cargo_exit: 0` — `evidence/moderndynamics/build.json` |
| e2e | `build-slot.sh e2e -- … -- bash tools/e2e.sh` | **PASS**, `EXIT:0` — `evidence/moderndynamics/e2e.log` |
| selftest | `SELFTEST=1` the same way | **exit 1**, `FAIL: SELFTEST: the target chest holds 16 stone, so the check is alive` — `evidence/moderndynamics/e2e-selftest.log` |
| embed ladder | `cargo fmt --check`; `rustfmt --check mixins/moderndynamics/embedded_content.rs`; `cargo clippy … -D warnings`; `cargo test`; `tools/horizon.py check/test/build` | 0 warnings, **10 passed**, `cargo_exit: 0` on all three |
| e2e, one file only | `EMBEDDED=1 CONTROL=1 … tools/e2e.sh` | **PASS**, `EXIT:0`; the control shows the ids unknown — `evidence/moderndynamics/e2e-embedded.log` |
| embed fail-capability | `EMBEDDED=1 SELFTEST=1 … tools/e2e.sh` | **exit 1** — `evidence/moderndynamics/e2e-embedded-selftest.log` |
| content `.hmod` | `tools/package.sh` (`cargo-horizon-mod build` + `check`) | **9,188 B**, SHA-256 `990b6690872c10dfcef3ee4701a719968ef1d33cbd730507f4c8630f67ce934b`, **18 entries**, `moderndynamics 0.9.6 (mod, API 0.2, both)`, "no code: content only" |
| native `.hnmod` (content embedded) | `tools/package.sh` (`tools/package.py` + `check --kind native-mod`) | **20,220 B**, SHA-256 `488a6780a3b9537904dc0c750639f95078281de53d281a76170f5ec82468d211`, **11 entries** incl. `mixins/moderndynamics/data/moderndynamics-content.hmod`; `native-mod, format native-1/1d63e0a5…/5a64af93…, for 26.3` |
| `.hmod` load check | `tools/hmod-load.sh` (shared game) | `PASS`: the packaged `.hmod` registers `moderndynamics:item_pipe` and `moderndynamics:extractor` |
| `.hmod` negative control | same script, second launch **without** `--dev-mod` | `{"chat":["Unknown block type 'moderndynamics:item_pipe'…]}` and `{"chat":["Unknown item 'moderndynamics:extractor'…]}`, control block `minecraft:air` — the check is not vacuous |

## Embedded content (AE2 pattern) — one listable file

*Retired 2026-11-18: the SDK package carries its content itself, so nothing is
embedded. Kept as history for the `.hnmod` era.*

The registry keeps **one file per project** (playbook §1.0), so a port with both
halves could not be listed faithfully. This bundle now carries its content,
exactly as the merged AE2 entry does:

- **`mixins/moderndynamics/data/moderndynamics-content.hmod`** is the built
  `content/moderndynamics.hmod`, byte for byte (9,188 B,
  `990b6690872c10dfcef3ee4701a719968ef1d33cbd730507f4c8630f67ce934b`).
  `tools/package.sh` rebuilds the content mod, copies it in, and
  `tools/package.py` packs `data/**` as `mixins/<id>/data/…` with fixed zip
  timestamps, refusing a copy that is not byte-identical to
  `content/<id>.hmod` so a rebuilt content mod can never ship stale inside the
  bundle.
- **`mixins/moderndynamics/embedded_content.rs`** with the `embedded-content`
  `[[injection]]` (`target = "horizon_client::game::mods::content_root"`,
  `kind = "HEAD"`, `cancellable = true`, bindings `root`/`enabled`/`dev`)
  compiles the file in with `native_data!` (API 41), writes it to
  `.horizon-cache/moderndynamics-embedded-content.hmod` when the copy on disk
  differs, appends it to the dev-mod list and returns its `content_root`; the
  one-level `dev.contains(&file)` guard makes the recursive call run the vanilla
  body, as AE2 does. An unwritable cache logs a warning and `Continue`s.

Verified in game with **only the bundle** (`EMBEDDED=1`, no `--dev-mod`): the
whole scenario A–F passes (a 20-stone transfer at 4 items per 40-tick operation,
the right-click extractor, the relaunch) and the file the helper wrote is
byte-identical to `content/moderndynamics.hmod`. The control (`CONTROL=1`)
launches the same binary with `.horizon-cache` replaced by a plain file, so the
helper refuses its content: the extractor item never arrives and
`setblock … moderndynamics:item_pipe` leaves `minecraft:air`.

This makes the `.hnmod` the **single deliverable** of this port: one file
installs the item pipe, the extractor, their models, textures, recipes and lang
**and** the block entity, the connection state and the extractor operations. It
does not by itself publish it (licence approval and the copyleft reviewer note
are the publisher's step, ARCHITECTURE.md §8).

```
== control: the same game with no embedded content file ==
  without the embedded file: no extractor item, the block stayed minecraft:air
  launch: no --dev-mod; the bundle carries its own content
  embedded content: 9188 B at /tmp/opencode/moderndynamics-home.5OAfyq/.horizon-cache/moderndynamics-embedded-content.hmod, identical to content/moderndynamics.hmod
PASS: an extractor on a pipe moved 20 stone from one chest to another, exactly 4 items at each 40-tick operation, … a pipe without an extractor moved nothing
EXIT:0
```

The same scenario with `SELFTEST=1` (still one file) ends `EXIT:1`, so the
one-file run is fail-capable. `check-e2e-logs.py moderndynamics --strict` →
4/4; `upstream_ready.py --copyleft moderndynamics` → **READY**.

Evidence for this slice:
[`ports/_shared/evidence/moderndynamics/`](../_shared/evidence/moderndynamics/)
(`embed-ladder.log` — fmt/clippy/test/package/check/test/build,
`package.log` — both artifacts and the native check, `e2e-lease.log` — the three
legs, `e2e-embedded.log`, `e2e-embedded-selftest.log`).

`tools/test_template.py` and `tools/test_stage.py` are the template's own
fixtures: the first asserts a one-injection fixture workspace (it fails here at
the missing `native-hooks.json` and on the injection count), the second points
at the old in-tree `ports/horizon` checkout. Neither is the ladder; the staged
check/test/build above is the evidence, as `enderio` records for the same
scaffold.

The first slice's scratch capture `e2e-early-debug.log` (no verdict line, an
intermediate debugging run) was renamed `early-debug.log`: it is not an e2e
verdict log, and `check-e2e-logs.py` audits every `e2e*.log`.

### In-game scenario (quoted from `evidence/moderndynamics/e2e.log`)

```
== A: an extractor moves 20 stone from the west chest to the east chest ==
  Item Pipe at 1,100,0: extractors west; 4 items every 40 ticks
  Item Pipe at 1,100,0: links west,east
  pipe state: moderndynamics:item_pipe[down=false,east=true,north=false,south=false,up=false,west=true]
  4 operations in 7 s: source 4, target 16
  source after: 0, target after: 20
== B: two chests with no pipe between move nothing (control) ==
  source: 4, target: 0
== C: a pipe with an extractor but no inventory beside it moves nothing (control) ==
  Item Pipe at 16,100,0: extractors west; 4 items every 40 ticks
  Item Pipe at 16,100,0: links none
  source: 4, target: 0
== D: a full target refuses the items (control) ==
  source: 4, target stone: 0, target dirt: 1728
== E: a connected pipe with no extractor moves nothing (control) ==
  source: 4, target: 0
  Item Pipe at 33,100,0: extractors none; 4 items every 40 ticks
  Item Pipe at 33,100,0: links west,east
== F: right-clicking a pipe with the extractor item places it (upstream's path) ==
  Item Pipe at 40,100,0: extractors south; 4 items every 40 ticks
  Item Pipe at 40,100,0: links east
== the extractor is saved with the pipe across a relaunch ==
  Item Pipe at 1,100,0: extractors west; 4 items every 40 ticks
  relaunched pipe state: moderndynamics:item_pipe[down=false,east=true,north=false,south=false,up=false,west=true]
PASS: an extractor on a pipe moved 20 stone from one chest to another, exactly 4 items at each 40-tick operation, the pipe's state showed both connections, a right-click placed an extractor, and chests with no pipe / a disconnected pipe / a full target / a pipe without an extractor moved nothing
EXIT:0
```

What the scenario proves: the 20 stone is the extractor's own transfer (the
same pipe moves nothing in E without one), the batch is **exactly 4 per
operation** (every sampled step is +4, and 7 s holds 4 operations, not 70), the
state carries both connections, a **disconnected** pipe moves nothing (C), a
**full** target refuses and the source keeps its stone (D), and the attachment
survives a **relaunch**. `SELFTEST=1` flips the target assertion and the run
fails (`target chest holds 16 stone`), so the check can fail.

Harness notes for the next slice: the arena is The End at y=100 with a stone
floor at y=99; `ctl container X Y Z ITEM 64` fills **one** slot, so 27 calls
fill a chest; a native command must be typed with `ctl chat "/cmd"` (the
`perform_command` hook); `ctl interact X Y Z FACE` only aims at a face visible
from the player's eye (a face against a chest is not clickable), hence the
`attach` command; `ctl tp` next to each pipe before an `interact`.

## Reviewer repairs (2026-11-11) — PR review items and what changed


Each item below is quoted from `ports/_shared/horizon-mods/reviews/pr-*-moderndynamics.md` (the review is the specification), with what this repair did about it.

- **Reviewer:** [packaging defect found while repairing] the `.hnmod` did not contain its `data/` folder
  **Repair:** Fixed: `tools/package.py` packed only the bundle root, so `native_data!` had no `botanypots`-style content file to compile. It now packs `data/`; the artifact grew from 16,724 to 27,024 bytes.
- **Reviewer:** LGPL-3.0 source review is the reviewer's limitation
  **Repair:** Not a code item: the registry accepts LGPL and the complete corresponding source travels with the repository. The notice states it.
- **Reviewer:** licence notice
  **Repair:** `LICENSE` + `LICENSE-NOTICE.md` in the `.hnmod`, `data/moderndynamics/license/` in the carried `.hmod`.
- **Reviewer:** registry artifact delivery
  **Repair:** **Staging (orchestrator, not ours)**: the artifact is not in registry release/staging as `<sha256>.<ext>`; the orchestrator answers it with `horizon-mods#686` (no write access to the registry's releases). Every repackaged artifact below has a fresh sha256 for that re-push, and the author release must be re-uploaded from the port repository.

Skills: superpowers/using-superpowers,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Slice 2 — the attractor (package 0.2.2)

*Written 2026-11-21 at the campaign pin **Horizon `0a875da91dbb0fdcb7ba8c42c11341aa229af51a`**
(Nightly 2026-11-20) + mixins `e59da9094f0c2fdda6c627fe9eff22dec6a906f0`; the port was repinned from
`0b14f8a` in this slice.*

**The slice.** Gap list item 2 said *"**Attractor**, filter and inhibitor attachments, the **wrench** …, the
attachment **screen** … and the attachment **upgrade** data"*. The attractor is that gap's first item: the
**reverse of the extractor**, and the attachment that makes a pipe useful without a source machine to pull
from. Tier `machines` unchanged (a capability move on the pipe's own tick; no renderer, no screen, no new
block).

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` commit `e8e40f02966406acca712fbd36ee847f70bd528e` (no Java copied;
see `FINDINGS.md`):

- `network/item/ItemHost.java::tickAttractor` — every `getItemOperationTickDelay()` (40 ticks unupgraded) an
  attractor walks the network's paths from its own pipe, and for each path **extracts** from the inventory at
  the path's end into `SimulatedInsertionTargets.getTarget(pipe.relative(side))`, the inventory **on its own
  side**. `maxItemsExtracted` defaults to `getMaxItemsExtractedMaximum()` = `getItemsPerOperation()` = 4.
- It skips a path whose end attachment is another `ATTRACTOR` ("Don't allow attractors to pull from other
  attractors"), and `ItemPathCache.computePaths` never offers an **extractor's** side as a path end
  (`AttachedAttachment.allowsItemConnection()` is false for a servo only) — an attractor's side, by contrast,
  **is** a valid end, which is how extractors push into a machine that faces an attractor.
- `IoAttachmentItem` + `IoAttachmentType` — one attachment per side, kind named by the item
  (`attractor`/`extractor`), so placement is the same right-click on a pipe side with either item.

### What the port does now

- `src/runtime.rs` — `AttachmentKind { Extractor, Attractor }` (`name()`, `named()`), and `Attachments`
  carries **two masks** (`extractor_mask()`/`attractor_mask()`, one kind per side, `from_saved(extractors,
  attractors)` with the six-side sanitiser and "extractor wins a damaged save" so a side never has two).
  `accepts_endpoints(face)` is upstream's `allowsItemConnection`; `attractor_sources(reach, endpoints,
  source, is_attractor_site)` is the nearest-first source order minus the attractor's own side and minus
  other attractors' sides.
- `src/lib.rs` — the block entity saves `attachments` (extractors, the slice-1 key, so old pipes keep their
  servos) **and** `attractors`; `endpoints()` skips extractor sides; `run_attractors()` mirrors
  `run_extractors()` on the same 40-tick position phase and 4-item budget, moving through
  `move_resources` in a transaction so a refused item stays where it was. The right-click takes its kind from
  the held item, and `/moderndynamics attach <pos> <side> [kind]` gained the optional kind (`extractor` when
  omitted, so the slice-1 form still works); `detach` clears whichever kind is there; `info` prints
  `extractors …; attractors …`.
- Content: `moderndynamics:attractor` item (`minecraft:paper` template), its 26.3 item definition and model,
  a **drawn** texture (`tools/gen_textures.py`, `attractor_face()`: a brass suction port — ring + hub —
  the opposite reading of the extractor's funnel), the jar's recipe (` e `/`mrm`/` p ` → 1: ender pearl over
  iron/redstone/iron over paper, rewritten from its semantics by `tools/assemble_content.py`), the lang key
  and the creative tab entry.

### Upstream defects fixed / port defects fixed

- **Port defect (this slice): the pipe's loot table was in the 1.21.1 shape and the pipe dropped nothing.**
  `check_261_dialect.py` flagged `pools[0].conditions` as the list form — one of the three
  game-confirmed-fatal data shapes — plus `bonus_rolls` and `"rolls": 1.0`. Rewritten in
  `tools/assemble_content.py` to 26.3's shape (one typed `"condition": {"type":
  "minecraft:survives_explosion"}`, integral `rolls`, no `bonus_rolls`), which is exactly vanilla 26.3's
  `data/minecraft/loot_table/blocks/hopper.json`. **Proved in game:** breaking a pipe in survival now
  reports `"drops":{"moderndynamics:item_pipe":1}` (e2e, `== the pipe drops itself`).
- **Brought to upstream's rule: an extractor's side is not a network endpoint.** Slice 1 listed every
  inventory-facing side as an endpoint, so two extractors on one pipe would have sent into each other's
  chests; upstream never offers a servo's side as a path end. `endpoints()` now skips extractor sides
  (`accepts_endpoints`), unit-tested by `an_extractor_side_is_never_a_network_endpoint`.
- No upstream defect was invented for the attractor: its behaviour at 0.9.6 is self-consistent, so the
  port reproduces it with the deviations below.

### Deliberate deviations (attractor)

| Upstream | Here | Why |
|---|---|---|
| Each attachment keeps its own `lastOperationTick[side]` | the same 40-tick cadence derived from the pipe's position | unchanged slice-1 deviation (the pin reverts block-entity writes made inside a tick); rate and batch are upstream's |
| a traveling item's insertion is simulated first (`SimulatedInsertionTargets`) and refusals become **stuffed** items on the attachment | `move_resources` moves in one transaction; a refused item stays in its source | no item travel / stuffed buffer in this slice (gap 3); nothing is lost |
| routing modes, filters, redstone mode, upgrades | CLOSEST, empty filter, IGNORED, none | screen and upgrade data are gaps |
| the attractor's model/screen on the pipe side | the item only (`info` reads the side) | no attachment renderer in this slice |

### Red → green

**RED** (the rule as a test before the API existed), `evidence/moderndynamics/red-attractor-api.log`:

```
error[E0433]: cannot find type `AttachmentKind` in this scope
error[E0599]: no method named `accepts_endpoints` found for struct `runtime::Attachments` in the current scope
error[E0425]: cannot find function `attractor_sources` in this scope
error: could not compile `moderndynamics` (lib test) due to 41 previous errors
```

**GREEN**: `cargo test --lib --offline` → **15 passed; 0 failed** (was 13; the two new rules are
`an_attractor_pulls_nearest_first_and_never_from_another_attractor`,
`an_extractor_side_is_never_a_network_endpoint`, and `a_side_carries_at_most_one_attachment_and_names_its_kind`
replaces the slice-1 mask test with the same round-trip plus kinds).

### Ladder and in-game leg for 0.2.2

Every compile step ran through `ports/tools/build-slot.sh` with `BUILD_LOCAL=1` (the SDK tool is only
installed on this box) and `CARGO_INCREMENTAL=0`; evidence in
[`../_shared/evidence/moderndynamics/`](../_shared/evidence/moderndynamics/), each log quoting the sha256 of
the delivered file it ran against.

| Step | Command | Result |
|---|---|---|
| repin | `[native] horizon = 0a875da…` + `.horizon/` deleted | SDK fetched at `0a875da` (`sdk-fetch-0a875da.log`), no source edit needed (no changed hook is used) |
| runtime RED | `cargo test --lib --offline` | `EXIT:101`, 41 errors (`red-attractor-api.log`) |
| unit tests | `cargo test --lib --offline` | **15 passed**, 0 failed (`sdk-test.log`) |
| lints | `cargo clippy --all-targets --offline -- -D warnings` | exit 0, 0 warnings (`sdk-clippy.log`) |
| formatting | `cargo fmt --check` | clean (`sdk-fmt.log`) |
| package, build A | `rm -f Cargo.lock && cargo horizon-mod build` | **38,469 B**, sha256 `2b848091f46272db89c2d7ed2a91e6a075c63486b3898704a746f5e8b940bf05` (`sdk-build-a.log`) |
| package, build B | the same, second time | same size and sha; `cmp` against build A is clean (`sdk-build-b.log`, `sdk-build-cmp.log`) |
| registry check | `cargo horizon-mod check moderndynamics.hmod` | `moderndynamics 0.2.2 (native-mod, format native-1/0a875da…/e59da90…, for 26.3)`, 38469 bytes, EXIT 0 (`sdk-check.log`, `sdk-check-json.log`) |
| fits, the pin | `cargo horizon-mod fits moderndynamics.hmod --build 0a875da` | `0a875da  made for`, EXIT 0 (`sdk-fits-0a875da.log`) |
| fits, another build | `… --build 0b14f8a` | `0b14f8a  fits`, EXIT 0 (`sdk-fits-0b14f8a.log`) |
| surface used | `cargo horizon-mod check … --uses` | 306 entries (`sdk-uses.log`, `uses.json` in the package) |
| data dialect | `python3 ../tools/check_261_dialect.py moderndynamics.hmod` | 4/4 in the 26.3 dialect, EXIT 0 (`sdk-dialect.log`) |
| provenance | `python3 tools/check_provenance.py --check` | `30 packaged files; 0 identical to a jar entry` (`sdk-provenance.log`) |
| gate | `python3 ports/tools/verify-sdk-package.py moderndynamics` | **1/1** (`sdk-package.txt`) |
| in-game | `launcher-game.sh build moderndynamics` (`Compiling moderndynamics (1 of 1)`) then the leg | **PASS** + `EXIT:0` (`../_shared/evidence/moderndynamics-e2e/e2e-launcher.log`) |
| control | `GAME=$CONTROL_GAME` (the same Nightly, no package) | `FAIL: the game does not know moderndynamics:item_pipe…` + `EXIT:1` (`…-control.log`) |
| selftest | `SELFTEST=1` | `FAIL: SELFTEST: the target chest holds 20 stone, so the check is alive` + `EXIT:1` (`…-selftest.log`) |
| log gate | `check-e2e-logs.py moderndynamics-e2e --strict` | `logs=3 ok=3 missing-exit=0 bad-exit=0`, exit 0 |

Package contents: **30 entries**, no `Cargo.lock`; `src/runtime.rs` in the package is the tree's file byte
for byte. `README.md`, `LICENSE-NOTICE.md` and the manifest are inside, so they were final before build A.

### In-game transcript (from `evidence/moderndynamics-e2e/e2e-launcher.log`, abridged)

```
== R: every carried recipe crafts in a real crafting table ==
PASS attractor: 1 moderndynamics:attractor, the grid emptied and the 5 ingredients were consumed
PASS extractor: 1 moderndynamics:extractor, the grid emptied and the 5 ingredients were consumed
PASS item_pipe: 8 moderndynamics:item_pipe, the grid emptied and the 3 ingredients were consumed
PASS negative: attractor grid with lapis instead of an ender pearl crafts nothing
== A: an extractor moves 20 stone from the west chest to the east chest ==
  Item Pipe at 1,100,0: extractors west; attractors none; 4 items every 40 ticks
  pipe state: moderndynamics:item_pipe[down=false,east=true,north=false,south=false,up=false,west=true]
  4 operations in 7 s: source 0, target 20
== G: an attractor pulls 20 stone into the chest on its own side ==
  Item Pipe at 66,100,0: extractors none; attractors east; 4 items every 40 ticks
  4 operations in 7 s: attractor source 0, target 20
== G2: the same geometry with an extractor moves the items the other way (differential) ==
  Item Pipe at 74,100,0: extractors east; attractors none; 4 items every 40 ticks
  chest 75 (the extractor's side): 0, chest 72 (the far end): 4
== G3: two attractors move nothing (an attractor never pulls from another) ==
  Item Pipe at 81,100,0: extractors none; attractors west; 4 items every 40 ticks
  Item Pipe at 82,100,0: extractors none; attractors east; 4 items every 40 ticks
  source: 4, target: 0
== the pipe drops itself when broken (its loot table) ==
  {"block":"minecraft:air",…,"drops":{"moderndynamics:item_pipe":1}}
== the administrative paths: cost, detach, and a refusal ==
  Item Pipe at 56,100,0: extractors none; attractors east; 4 items every 40 ticks
  Item Pipe at 56,100,0: extractors none; attractors none; 4 items every 40 ticks
== both attachments are saved with their pipes across a relaunch ==
  Item Pipe at 1,100,0: extractors west; attractors none; 4 items every 40 ticks
  Item Pipe at 66,100,0: extractors none; attractors east; 4 items every 40 ticks
PASS: every carried recipe crafts its declared output and consumes its ingredients (the attractor's grid
with lapis crafts nothing), an extractor moved 20 stone into the far chest while an attractor pulled 20
stone into its own and the extractor on the same geometry moved items the other way, two attractors moved
nothing, a pipe broken in survival dropped itself, the administrative attach cost one attachment and a
detach cleared the side, both attachments survived a relaunch, and chests with no pipe / a disconnected
pipe / a full target / a pipe without an attachment moved nothing
EXIT:0
```

What the leg proves that a unit test cannot: the attractor's **direction** (G: the far chest empties, its own
chest fills) against the **same geometry with an extractor** (G2: the chest the attachment faces empties and
the far one fills) — one variable, opposite result; the 4-per-40-ticks batch of the attractor from its own
operation sampling; the "never pull from another attractor" rule (G3); the crafted items are the items the
placement paths use; and both kinds survive a relaunch (two masks in the saved compound).

### Harness lessons (measured this slice, for the next one)

- **`ctl messages` lists chat `newest first`**, and one `/moderndynamics info` call answers **two** lines
  (`links …`, then `extractors …; attractors …`), so an assertion reads `head -2` of the lines about that
  pipe — the slice-1 form (`tail -1`) picked the oldest line and failed on a pipe that was correct.
- **`ctl tp` moves the client, and a survival server corrects it back** ("moved wrongly" in the log), so a
  survival-phase position is set with `ctl command "tp @s …"` and read back from `.player.block_pos` before
  anything relies on reach (`tp_to`).
- **`ctl select <item>` needs a tick before a command reads the main hand**: without it the attach reported
  "the attachment item is not in hand" with the item selected in the hotbar. `select_item` waits and reads
  `.held.item` back.
- A **side facing a chest cannot be right-clicked** (the chest occludes it), so the attractor placed by
  right-click goes on a side facing air and the ones facing chests are placed by
  `/moderndynamics attach … <kind>`; the readout is what proves the side.
- `--offscreen`, not `--headless`: the recipe phase opens a real crafting-table menu (the same reason
  `pocketstorage` and `additional_lights` launch offscreen for their craft phases).

### Coverage — every family in the jar

| family | status |
|---|---|
| `item_pipe` block: six connection states, multipart shape, outline, explosion-safe self drop | **tested** — A/C/E/F block states, `== the pipe drops itself` |
| `item_pipe` item: give, read back, craft (8 per craft), place | **tested** — R, A–G |
| `extractor` item + attachment: craft, right-click placement, command placement, cost, operation (4/40 ticks, nearest first, refusal) | **tested** — R, A–F, D |
| `attractor` item + attachment: craft, right-click placement, command placement, cost, operation (4/40 ticks into its own side), "never from another attractor" | **tested** — R, F, G, G2, G3, admin phases |
| carried recipes (pipe 8, extractor 1, attractor 1) | **tested** by `tools/recipe_check.py`: output id **and** count, grid emptied, ingredients consumed, plus a negative grid |
| pipe loot table | **tested** — survival break drops exactly 1 |
| creative tab + lang (data) | **not asserted in game** (data only; the item ids and names are proven by give/craft/placement) |
| fluid pipe | **tested** (slice 3) — H/H2/I, its recipe (8), its loot table, the tank readout |
| the five energy cables (LV…EV, superconductor), machine extender | **tested** (slice 4) — E1–E3, F2, H3 |
| filter, inhibitor | **tested** (slice 5) — R, P, P2, Q, the relaunch |
| wrench (connection blacklist, attachment removal, off-hand rules) | **tested** (slice 6) — W, W2, O, `SELFTEST=wrench` |
| attachment screen (filters, oversending, max items, redstone mode) and upgrade data (speed, count, frequency) | **screen and redstone mode tested** (slice 7: S; slice 8: T); oversending, max items and upgrade data **not ported** — gap 2 |
| routing modes FURTHEST/RANDOM/ROUND_ROBIN, priorities, stuffed-item retry | **not ported** — gap 3 (round robin is upgrade-gated upstream) |
| item travel rendering, per-type arm textures, waterlogging, pickup/clone | **not ported** — gap 4 (client/deep work, outside this tier's slice) |
| JEI/EMI/REI/Jade plugins, debug tool, config | **not ported** — gap 5 (integration/client) |

Skills: superpowers/using-superpowers,brainstorming,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-review

## Slice 3 — the fluid pipe (package 0.2.3)

*Written 2026-12-18 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap list item 1 said *"the five energy cables (LV…EV, superconductor) and the machine
extender are not ported"* and the fluid pipe was its first family. It is the smallest of them: the same
pipe block, connection state and attachment model as the item pipe, with a fluid host instead of an item
host. Tier `machines` unchanged (a capability move on the pipe's own tick; no renderer, no screen, no new
attachment type).

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` commit `e8e40f02966406acca712fbd36ee847f70bd528e` (no Java copied;
the files and what was extracted are in `FINDINGS.md`, `## Slice 3 analysis: the fluid pipe`):

- the network behaves as one shared tank: each node saves `variant` + `amount`, the cache **combines**
  them (one variant, summed), capacity is `nodes × Constants.Fluids.CAPACITY` (1000 mB per pipe), and it
  **separates** the remainder back, each node up to 1000 mB;
- every tick it finds a variant when blank (from an extractor's adjacent tank first, else an attractor's),
  extracts into the tank from extractor sides and from all tanks for attractors, then distributes;
  attractor sides are filled first, then the others;
- one extractor side moves at most `FluidAttachedIo.getFluidMaxIo()` = `1 × 1 × BASE_IO` =
  1000/50 = **20 mB per tick** unupgraded, and `TransferLimits` **banks unused allowance** (up to one
  bucket), which is what lets a whole cauldron level (333 mB) be taken at all.

### What the port does now

- `src/runtime.rs` — `Tank` (one variant, ≤1000 mB, `accepts`/`insert`/`extract`, a clamped
  `from_saved`), `grant_credit` (20 mB per tick, banked to 1000), `affordable` (credit, source, room)
  and `fluid_distribution_order` (attractor sides first, nearest first inside each group).
- `src/lib.rs` — a second block entity type (`fluid_pipe`) with its own `Pipe` part; the pipe saves
  `fluid`, `amount`, `extract_credit` and `attract_credit` in its compound and moves through the pin's
  `horizon:fluids` capability with transaction-guarded extract/insert. The item and fluid pipes share
  the connection state, the attachment masks and the placement/commands; `Medium` picks the block id,
  the capability and the readout's title. `/moderndynamics info` prints the tank.
- Content: `moderndynamics:fluid_pipe` block and item, its blockstate (multipart core + arms), two
  drawn textures (`gen_textures.py`, water-blue channel), the jar's recipe (glass + copper ingot → 8,
  rewritten from its semantics), its 26.3 loot table, the lang key and the creative tab entry.

### Deliberate deviations (fluid pipe)

| Upstream | Here | Why |
|---|---|---|
| one combined network tank, the variant chosen by the cache | a tank on each pipe (≤1000 mB), one variant per pipe | the pin moves resources through a capability; each node's share is what the pipe saves, as the retired bundle did |
| per-side `TransferLimits` | one banked allowance per pipe and kind | one credit field per kind in the saved compound; the rate and the bucket-sized bank are upstream's |
| the network tank exposed to adjacent machines as one storage | the pipe's tank is internal (the pipe still reads/inserts through its neighbours' `FLUIDS`) | exposing our own block entity's tank is a separate capability registration; a recorded gap |
| a connection blacklist on incompatible variants | an incompatible neighbour simply refuses the fluid | no wrench; the blacklist is cosmetic without it |

### Red → green

**RED** (the rules as tests before they existed), hosted run **50198330131** on
`test/github-actions-moderndynamics` (`ROUTE_DECISION backend=groundbox kind=full`):

```
error[E0425]: cannot find value `FLUID_PER_TICK` in this scope
error[E0425]: cannot find function `grant_credit` in this scope
error[E0433]: cannot find type `Tank` in this scope
error[E0425]: cannot find function `affordable` in this scope
error[E0425]: cannot find function `fluid_distribution_order` in this scope
error: could not compile `moderndynamics` (lib test) due to 19 previous errors
EXIT:101
```

The e2e job was skipped by the `needs: ladder` gate, which is the red run's shape.

**GREEN**: hosted run **50205832788** (the same branch, the final bytes):
`running 19 tests … test result: ok. 19 passed; 0 failed; 0 ignored` (was 15; the four new rules are
`the_fluid_rate_is_twenty_millibuckets_a_tick_banked_to_a_bucket`,
`a_pipe_tank_holds_one_fluid_up_to_a_bucket`,
`a_transfer_is_what_the_credit_source_and_room_allow` and
`an_attractors_side_is_filled_before_other_endpoints`).

### Ladder and in-game leg for 0.2.3

Hosted: `test/github-actions-moderndynamics`, run **50205832788**, `ROUTE_DECISION backend=groundbox
kind=full runner_label=groundbox-2vcpu-ubuntu-2404`; logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50205832788/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50205832788/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50198330131, `cargo test` | EXIT:101, 19 errors (that run's `unit.log`) |
| unit tests | `cargo test` | **19 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 47,667 B, sha256 `7654e9ba…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `package-manifest.txt` says `BUILD_CMP=identical` (`package-2.log`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.3 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, 47667 bytes, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest | `SELFTEST=1` (inverted A) | `FAIL: SELFTEST: the target chest holds 16 stone, so the check is alive` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 47,667 B, sha256
`7654e9bae2001c4427577086e9abad53976795843b4fa52112e54e17b1103a1a`, 40 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`) and verified by
`verify-sdk-package.py moderndynamics` (1/1).

### In-game transcript (from run 50205832788's `e2e-human.log`, the fluid phases)

```
== H: an extractor on a fluid pipe moves water from one cauldron to another ==
  Fluid Pipe at 85,100,4: extractors west; attractors none; tank 0 mB of nothing
  Fluid Pipe at 85,100,4: links west,east
  source level: 0, target level: 3
== H2: the same geometry with no attachment moves nothing (control) ==
  source level: 3, target level: 0
== I: an attractor pulls the far cauldron into its own (the fluid differential) ==
  Fluid Pipe at 85,100,2: extractors none; attractors east; tank 0 mB of nothing
  Fluid Pipe at 85,100,2: links west,east
  source level: 0, target level: 3
…
  {"block":"minecraft:air","block_before":"moderndynamics:fluid_pipe[down=false,east=true,north=false,south=false,up=false,west=true]","drops":{"moderndynamics:fluid_pipe":1}}
…
  Fluid Pipe at 85,100,2: extractors none; attractors east; tank 0 mB of nothing
  Fluid Pipe at 85,100,2: links west,east
PASS: every carried recipe crafts its declared output and consumes its ingredients (the attractor's grid with lapis crafts nothing), an extractor moved 20 stone into the far chest while an attractor pulled 20 stone into its own and the extractor on the same geometry moved items the other way, two attractors moved nothing, an extractor on a fluid pipe moved all three water levels of a cauldron into another while the same geometry without an attachment moved nothing and an attractor pulled the far cauldron into its own, item and fluid pipes broken in survival dropped themselves, the administrative attach cost one attachment and a detach cleared the side, both attachments survived a relaunch, and chests with no pipe / a disconnected pipe / a full target / a pipe without an attachment moved nothing
EXIT:0
```

What the leg proves that a unit test cannot: the cauldron's whole levels (333 mB) actually move because the
20 mB/tick allowance is banked (a per-tick transfer without the bank could never take one), the direction
is the attachment's (H: extractor west empties 84 into 86; I: attractor east pulls 84 into 86 through the
same pipe), the no-attachment control keeps both cauldrons as they were (H2), the fluid pipe drops itself
when broken, and its attachments survive a relaunch.

### Harness lessons (measured this slice)

- **A cauldron beside a pipe occludes it.** The first fluid-pipe break stood west of the pipe and the
  game answered `no face of block [85, 100, 6] is visible from here: minecraft:water_cauldron at
  [84, 100, 6] is in the way`; the break now stands south (`85,100,7`), where the pipe's south face is
  open.
- The fluid proof reads the **cauldron level** (`water_cauldron[level=N]`), not an amount: the
  capability gives and takes whole levels, so a level count is the observable unit.
- `--offscreen` is required for the shot, and the shot lands in `e2e-shots/` (`SHOT_DIR`).

### Coverage

| family | status |
|---|---|
| `fluid_pipe` block: six connection states, multipart shape, self drop | **tested** — H/H2/I states, the survival break drops 1 |
| `fluid_pipe` item + recipe (8 per craft) | **tested** — R (`PASS fluid_pipe: 8 … the 3 ingredients were consumed`) |
| extractor on a fluid pipe: banking 20 mB/tick up to a bucket, moving a cauldron's levels | **tested** — H (source 3→0, target 0→3) |
| attractor on a fluid pipe: pull from the far tank, attractor-first distribution | **tested** — I (source 3→0, target 0→3), differential against H |
| no attachment: nothing moves | **tested** — H2 |
| tank and attachment persistence across a relaunch | **partly tested** — the relaunch reads the I pipe's attractor and its tank readout; no non-empty tank was asserted across a relaunch |
| the five energy cables, machine extender | **not ported** — gap 1 |
| the network tank exposed to machines; the combined cache | **not ported** — deviation (per-pipe tank) |
| fluid renderer, filter/redstone/upgrade settings | **not ported** — gap 2 |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
Visual: screenshots read-open 1 frame(s), sha256 a4c2fddfbc30214f2c34f372ebb7efd6a91ad86363ef3893db917387900d8ae5, verdict recorded, PNGs deleted
CI: backend=groundbox (ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404; the intermediate observation runs on the same branch were push-triggered on GitHub-hosted ubuntu-24.04); the recorded green pipeline: no other backend tried

## Slice 4 top-up audit (2026-12-19) — the remaining gaps re-derived at 7ec3f5b, package 0.2.3 unchanged

*Written at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110. Audit only: no product
byte changed, so the delivered **0.2.3** stays (`moderndynamics.hmod` 47,667 B, sha256
`7654e9bae2001c4427577086e9abad53976795843b4fa52112e54e17b1103a1a`).*

**The slice.** Slice 3's `## Next slice` named the energy cables with the gate *"the cable's own
`[native]` surface check (`block_entity_energy`, `Capabilities.Energy.BLOCK`) is the gate before any
code is written"*. That old hook name does not exist at 7ec3f5b; this audit looked for the real
symbols of every remaining family instead of trusting the recorded names. It is evidence-only: the
pin is already 7ec3f5b (nothing newer to re-pin to), so the result is a re-gate, not a repin.

**Reproducible evidence:** `ports/_shared/evidence/moderndynamics-audit-7ec3f5b/audit-7ec3f5b.sh` →
`audit-7ec3f5b.txt` (read-only greps over `ports/_shared/sdk/7ec3f5b/api-source/crates`, 1,807 `.rs`
files, plus the carried jar and the delivered package): **35 checks, found=35, missing=0,
`AUDIT_EXIT=0`** ("no family blocked by the pin").

**Verdict per remaining family** (the exact symbol at 7ec3f5b → available unless noted):

| family (gap) | exact symbol(s) at 7ec3f5b | verdict |
|---|---|---|
| five energy cables (1) | `ENERGY` (`item/energy_capability.rs:27`), `EnergyHandler` (:12), `move_energy` (:72), `DefaultCapabilitiesRegistrar::block_energy` (`parts/default_capabilities.rs:40`), `ModEnergyBuffer` (`item/containers.rs:241`), `LevelRef::capability` (`item/capability.rs:184`) | **available** |
| machine extender (1) | `Registrar::block_capability` (`parts/blocks.rs:68`), `BlockCapabilityCache` (`exports/capability_cache.rs:1`) | **available** |
| filter, inhibitor (2) | `BlockPart::use_item_on`, `LivingRef::hand_item` (off hand), `Registrar::register_item_container` | **available** |
| attachment screen (2) | `MenuPart`, `BlockEntityPart::screen/_draw/_click`, `menu_button`, `PlayerRef::open_mod_menu`, `MenusRegistrar`, `PayloadsRegistrar` | **available** |
| upgrade data (2) | `BlockEntityRef::item_slot` + the port's own saved NBT | **available** |
| routing modes, priorities (3) | pure `runtime.rs` logic, no pin symbol needed | **available by construction**; routing modes ported; priorities **retracted 2026-12-20** (no such upstream setting) |
| stuffed-item retry (3) | `block_entity_tick` may "change its saved compound `nbt`" (`mod_api_generated.rs:10541`) — the §3 pin gap is lifted | **available** |
| item-travel rendering (4) | `BlockEntityPart::block_entity_submit` (`mod_api_generated.rs:10624`) + `native_draw_item` | **available** |
| per-type arm textures (4) | content models/state properties (`content-mods.md`) | **available** |
| waterlogging (4) | declared `waterlogged` state property (`content-mods.md:297`), `state_for_placement`, `Host::state_fluid_state`, `fluid_util::try_place_fluid` | **available** |
| pickup/clone (4) | `LevelRef::item_entities` (`mod_api_generated_host.rs:1969`), `ItemEntityRef` (`entity/types.rs:674`) | **available** |
| JEI/EMI/REI/Jade (5) | `RecipeBooksRegistrar` (`parts/recipe_books.rs:6`) is Horizon's counterpart; the Java plugins themselves are integration with Java-only mods | **available (counterpart)** |
| debug tool (5) | `register_commands` / `run_mod_command` (already used) | **available** |
| config (5) | `ConfigHost` (`host/config.rs:7`), `register_configs` hook | **available** |

**What this changes.** No remaining family is `blocked(<symbol>)` at this pin: gaps 1–5 are
unported work, not pin blocks, and each is its own slice. The carried jar is 428 entries (248
classes, 140 assets, 92 data); **104** of them name cable/filter/inhibitor/wrench/machine_extender/
screen assets and data that are still to be carried (the upstream art regenerated, never copied).
The next family is the **energy cables** (gap 1), `lv_cable` first.

**Gate state (2026-12-19).** `licence-gate.py` exit 0 (`LGPL-3.0-only status=ported ->
dispatchable`); `dispatch-gate.py` exit 0 (`OURS on main … publish an Update, never an Add`).
Registry `main` head `44d9c49e334f005fe4f54bdc2b368dad03afa19e`; `mods/moderndynamics.toml`
carries **0.2.3** (2026-12-17, sha `7654e9ba…`), 0.2.2 and 0.2.1, owners `["AdLf0208"]`; **no open
PR** for `submit/moderndynamics-*`. Nothing was published or PR'd from this slice; the next unused
version is 0.2.4 and it was not spent.

**Package facts (unchanged).** 0.2.3, 40 entries, no `Cargo.lock`, 349 `uses.json` entries,
`verify-sdk-package.py moderndynamics` 1/1. The standing hosted run **50205832788**
(`AdLf0208/modern_dynamics`, `ROUTE_DECISION backend=groundbox kind=full
runner_label=groundbox-2vcpu-ubuntu-2404`, jobs `ladder=success e2e=success`) built, checked,
fitted and e2e'd these exact bytes: 19 tests passed, clippy EXIT:0, `BUILD_CMP=identical`,
`check`/`fits` EXIT:0, default e2e PASS+EXIT:0, inverted SELFTEST EXIT:1. No new run was
dispatched for a byte-identical audit.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-review

Visual: headless (evidence-only audit: no product byte changed, so no e2e leg ran and no offscreen capture was taken), no frames, no visual claim

CI: backend=groundbox (standing accepted run 50205832788, ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404, which built and deployed this exact package; no new run dispatched for this audit); single backend: no other backend tried

## Slice 4 — the energy cables and the machine extender (package 0.2.4)

*Written 2026-12-19 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 1 of the list above: *"the five energy cables (LV…EV, superconductor) and the
machine extender"*. The cables are the pipe block with an energy host instead of an item or fluid
one, and the extender carries the capability of the block under its column through its own sides.
Tier `machines` unchanged (block entities, a capability, no renderer or screen of our own).

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` commit `e8e40f02966406acca712fbd36ee847f70bd528e`
(no Java copied; the files and what was extracted are in `FINDINGS.md`, `## Slice 4 analysis`):

- one saved energy value per cable, a capacity per tier and a per-side transfer limit;
  `MICableTier.getMax()` = base EU × 8 is both: LV 256, MV 1,024, HV 8,192, EV 65,536,
  superconductor 1,024,000,000;
- the network is **one storage**: the cache combines the nodes (capacity = the sum), and each tick
  it pulls from the adjacent machine storages into the network while it has room, pushes the
  network's energy back into them, then separates what is left across the nodes (lowest
  capacity first, an equal share each);
- energy hosts accept no attachments;
- the machine extender forwards every proxyable block capability from the block below with the
  direction it was asked about, and its `top` state says whether another extender stands above.

### What the port does now

- `src/runtime.rs` — `CableTier` (`Lv`…`Superconductor`: `capacity()`/`transfer()` from the table
  above, `named()`), `clamp_energy` (upstream `readNbt`'s clamp), `room`, `transferable` and
  `separate` (upstream `doSeparate`: lowest capacity first, `min(cap, left / nodes left)`).
- `src/lib.rs` — one block entity type for the five cable blocks (`Cable`), each tick reading its
  tier from its block id: it refreshes the six connection states (a same-tier cable is a pipe
  continuation, any energy handler is a machine) and the network's **lowest cable** runs the
  operation once for all of them (upstream's network cache): reads every node's saved `energy`,
  pulls from the machine sides through `horizon:energy` while the network has room (per-side rate
  = the tier), pushes the network's energy back, then separates it across the nodes and writes
  each one (its own through the tick's `nbt`, the others through `BlockEntityRef::replace_data`).
  Each cable declares `Registrar::block_energy` with its tier's `ModEnergyBuffer`, so its buffer
  is the game's `ENERGY` handler and its amount is the int `energy` in the saved compound.
  The machine extender registers `block_capability` for `ENERGY`, `ITEMS` and `FLUIDS`: the
  provider looks down its column (bounded) and wraps the block below's handler in a forwarder.
  Its `top` property is kept by `BlockPart::update_shape`.
- Content: the five cable blocks and items, the machine extender block and item, drawn textures
  (one steel plate/arm band per tier with the channel in the tier's colour, four extender faces by
  `tools/gen_textures.py`), multipart blockstates, models, item definitions, loot tables and the
  extender's recipe. **The cables have no carried recipe**: upstream's only cable recipes are
  Modern Industrialization conversions (`lv_from_mi`/`lv_to_mi`…), and MI is not in this game, so
  they are not carried (a recorded gap: the cables are creative-only until an MI port exists).

### Deliberate deviations (energy)

| Upstream | Here | Why |
|---|---|---|
| MI long EU per cable, one combined network storage | FE `u32` and its own buffer per cable; the network still shares through one tick | the pin's `horizon:energy` is NeoForge's `EnergyHandler`; a per-cable buffer is what each block entity saves, as the fluid pipe keeps its own tank |
| the network storage answered on every side | each cable's buffer answered on every side (`block_energy`) | the network separates every tick, so a machine sees the network's capacity one tick late |
| every proxyable capability forwarded by the extender | `ENERGY`, `ITEMS` and `FLUIDS` | the three capabilities this mod can declare; forwarding an arbitrary key needs a registrar per key |
| cables connect only across the same tier (MI voltage) | a same-tier cable continues the network; **any** other energy handler is a machine | FE has no voltage: a different tier is just a slower or faster storage |
| attachments on cables | none | upstream's energy host accepts none |

### Red → green

**RED**, hosted run **50427745842** on `test/github-actions-moderndynamics` (the new rules before
the API existed):

```
error[E0433]: cannot find type `CableTier` in this scope
error[E0425]: cannot find function `clamp_energy` in this scope
error[E0425]: cannot find function `room` in this scope
error[E0425]: cannot find function `transferable` in this scope
error[E0425]: cannot find function `separate` in this scope
error: could not compile `moderndynamics` (lib test) due to 29 previous errors
EXIT:101
```

The e2e job was skipped by the `needs: ladder` gate, which is the red run's shape. The first green
attempts then found, in order: three rustfmt diffs, two compile errors (`Cable: BlockPart`, a double
mutable borrow of `host` in one `format!`), one wrong test expectation (`separate` drops energy beyond
the capacities, so 700 cannot fit two 256 nodes) and one clippy `question_mark`.

**GREEN**: hosted run **50438187507** (the final bytes): `running 23 tests … test result: ok. 23
passed; 0 failed` (was 19; the four new rules are
`an_energy_cable_tier_holds_its_upstream_capacity_and_rate`,
`a_saved_cable_energy_is_clamped_to_its_tier`,
`a_transfer_moves_no_more_than_the_rate_the_source_and_the_room` and
`a_networks_energy_is_separated_lowest_capacity_first`).

### Ladder and in-game leg for 0.2.4

Hosted: `test/github-actions-moderndynamics`, run **50438187507**, `ROUTE_DECISION backend=github
kind=full runner_label=ubuntu-24.04` (the push-triggered Tier G run); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50438187507/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50438187507/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| unit tests | `cargo test` | **23 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 76,943 B, sha256 `26bd0196…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `package-manifest.txt` says `BUILD_CMP=identical` (`package-2.log`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.4 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, 76943 bytes, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest | `SELFTEST=1` (inverted E2) | `FAIL: SELFTEST: the machine gained 200 FE through the cable, so the check is alive (selftest, must fail)` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 76,943 B, sha256
`26bd019684f2d06ede673a191b4a219996c049df3f1ed276c982003dcf865c95`, 97 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`) and verified by
`verify-sdk-package.py moderndynamics` (1/1). The branch carries the current `README.md` and
`LICENSE-NOTICE.md` in one extra commit (the hosted subset does not copy them, and the author repo's
`main` still had the item-pipe-era ones, so the package would otherwise embed stale documents).

### In-game transcript (from run 50438187507's `e2e-human.log`, the energy and extender phases)

```
== E1: with no machine extender the line moves nothing (control) ==
  no extender: the line holds 200 FE, the machine 0 FE
== E2: the machine extender carries the cable's FE to the machine ==
  the line: 200 -> 0 FE; the machine: 0 -> 200 FE
== E3: a machine that cannot take it all leaves the remainder in the cable ==
  the line: 384 -> 128 FE; the machine: 0 -> 256 FE
…
  below the extender: 0, the far chest: 20
  no extender: below 4, the far chest 20
…
  source level: 0, target level: 3
```

What the leg proves that a unit test cannot: the saved `energy` of a cable is real energy the
network moves (E1 vs E2: the same rig, one extender, 0 → 200 FE in the machine while the line goes
200 → 0), the machine cannot take more than its tier's rate (E3: 256 of 384, the cable keeps 128),
the extender's forwarding is load-bearing (E1's control and F2's control move nothing once it is
gone), and it forwards all three capabilities in game (E2 energy, F2 items, H3 fluids).

### Harness lessons (measured this slice)

- **Seed a joined energy network one end at a time while the other is absent.** The network
  separates between two `data merge` commands, so a second seed overwrites the first one's share
  (measured: the first E1 run read 100 FE instead of 200 and failed
  `the unconnected line lost energy: 100 FE`).
- `data get block X Y Z energy` answers `X, Y, Z has the following block data: <value>` (the same
  message as the whole compound), so the parser looks for `energy: N` first and the bare value
  after the prefix second.
- The cable under a machine extender answers the extender's query as the machine below it, but the
  cable ticking is out of the world during its own tick, so it never pulls the energy back through
  the extender: the transfer is one-way (E2/E3 keep what they receive), which is upstream's
  `inApiQuery` guard seen from the other side.
- `setblock air` over air answers `Could not set the block`; the harness ignores it (`>/dev/null`).

### Coverage

| family | status |
|---|---|
| the five energy cables (LV…EV, superconductor) | **tested** (the LV line in E1–E3; every tier's capacity/rate by the unit test), block/item give in E0 |
| machine extender: ENERGY forwarding | **tested** — E2/E3 (the machine below the extender receives) |
| machine extender: ITEMS forwarding | **tested** — F2 (an extractor moves 20 items through it; control: nothing once it is gone) |
| machine extender: FLUIDS forwarding | **tested** — H3 (a cauldron under it drains into the target cauldron) |
| the extender's recipe (4) | **tested** by `tools/recipe_check.py` |
| cable recipes | **not ported** — upstream's are Modern Industrialization conversions only; MI is not in this game |
| cable network combined storage exposed per side | **not ported** — deviation: each cable exposes its own buffer |
| cable attachments, filter, wrench, screen | **not ported** — gap 2 (upstream cables accept no attachments) |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 2 frame(s), sha256 cca70f49a981a2dfc6bcccfc68cb3443487fae9ec45d70527f8c4bb80c596855 (energy-rig.png: two LV cables on the floor and the machine extender column with its brass top cap over the machine cable), b5db7b55ab3e59a4b28139e3cea42a8893e7c63c7a850d474485e5d9b67f0867 (fluid-rig.png: the fluid pipe's water-blue channel between two cauldrons, one holding water), verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 5 — the filter and inhibitor attachments (package 0.2.5)

*Written 2026-12-19 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's first remaining item: *"Filter and inhibitor attachments, the wrench …, the
attachment screen … and the attachment upgrade data"*. The **filter** and the **inhibitor** are ported;
the wrench, the screen and the upgrade data stay gaps. Tier `machines` unchanged (an attachment on the
existing pipe block entity, no renderer, no new block entity).

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` commit `e8e40f02966406acca712fbd36ee847f70bd528e` (no Java copied;
see `FINDINGS.md`):

- `ItemCachedFilter.matchesItem(variant)` is `isItemListed(variant) == (filterInversion == WHITELIST)`:
  a whitelist passes only what it lists, a blacklist everything else, and the **default inversion is
  BLACKLIST**, so an empty filter passes everything. The list holds `Constants.Upgrades.MAX_FILTER` =
  **3** entries. The damage/NBT/mod/similar matching modes are screen settings (not ported).
- The **filter** is an `IoAttachmentItem` of type `FILTER`: it has no operation of its own. It gates
  insertion at the side it sits on (`ItemHost` checks the endpoint's `matchesItemFilter` when a
  traveling item arrives, and `tickAttractor` checks `endpointFilter` on each source), and an
  attachment's own filter config gates that attachment's operation.
- The **inhibitor** is not an IO attachment (`AttachedInhibitor` extends `AttachedAttachment`):
  `ItemPathCache` charges **+1000** to an edge whose side at either end carries one (and +1000 to a
  target side), so paths through an inhibitor are taken **last**, not forbidden.
- Attachments do **not** cut pipe-to-pipe connections upstream: only the wrench's
  `connectionBlacklist` does (`NodeHost.canConnectTo`); placing an attachment even re-enables a
  blacklisted connection.

### What the port does now

- `src/runtime.rs` — `AttachmentKind` gained `Filter` and `Inhibitor`; `Attachments` saves **four**
  masks (`attachments`, `attractors`, `filters`, `inhibitors`, one kind per side, damaged saves
  resolved oldest-kind-first); `Filter`/`FilterMode`/`Filters` are the list (≤3 ids) and inversion;
  `short_id` is the readout form; `demote` moves inhibited endpoints behind every plain one;
  `blocks_pipe_connection` pins which kinds cut a pipe link.
- `src/lib.rs` — the pipe saves `filter_<side>` (a list) and `filter_<side>_mode` per filter side,
  read/written with the masks; the extractor's destination and the attractor's source resolve their
  side's filter to a `Gate` (the listed ids as `ItemKey`s) **before** the move transaction, and
  `move_resources` takes only what the gate accepts; inhibited endpoint sides are demoted in both
  orders; `info` prints `inhibitors …` and `filter <side>: <list>[ (blacklist)]`; the right-click and
  `/moderndynamics attach` place all four attachment items; `/moderndynamics filter <pos> <side>
  <item> [whitelist|blacklist]` and `/moderndynamics filter clear <pos> <side>` are the harness write
  path for what the screen would configure (operator level 2, no item cost: it is configuration).
- Content: `moderndynamics:filter` and `moderndynamics:inhibitor` items, their 26.3 item definitions,
  models, **drawn** textures (`tools/gen_textures.py`: a brass sieve and a brass hazard bar), the
  jar's recipes rewritten from their semantics (`tools/assemble_content.py`: filter `" l " / "mrm" /
  " p "` → 1; inhibitor `mnm` → 4), the lang keys and the creative tab entries.

### Deliberate deviations (filter and inhibitor)

| Upstream | Here | Why |
|---|---|---|
| three filter slots plus damage/NBT/mod/similar matching modes | item ids only (3 slots), whitelist/blacklist | those modes are screen settings; no screen yet |
| every IO attachment carries its own filter list and inversion | one list per side, carried by the filter attachment; the extractor/attractor have no own config | the attachment screen is the gap; the side's filter is what gates it |
| inhibitor = +1000 per crossed side, so two inhibited paths still order by their distance | inhibited endpoints sort after every plain one | the same observable ordering for one inhibitor; the exact weight only differs between two already-inhibited paths |
| attachments never cut pipe links | extractor/attractor sides still do (slices 1–2, pre-existing); filter and inhibitor sides do not | the new kinds follow upstream; the old rule is recorded here as a pre-existing deviation |
| `ItemCachedFilter.matchesFluid` (returns false, refusing every fluid) | fluid paths do not consult filters | upstream's stub is a defect; a fluid filter is a gap |

### Red → green

**RED**, hosted run **50443800161** on `test/github-actions-moderndynamics` (the rules as tests before
they existed): `23 passed; 3 failed` — exactly the three new tests, each `panicked … not yet
implemented`: `a_filter_passes_what_its_list_and_mode_allow`,
`filters_are_per_side_and_an_unfiltered_side_takes_everything`,
`an_inhibited_endpoint_sorts_after_every_plain_one`. The e2e job was skipped by the `needs: ladder`
gate, the red run's shape.

**GREEN**, hosted run **50464468463** (the final bytes): `27 passed; 0 failed`, clippy `EXIT:0` with 0
warnings, the package built twice (`BUILD_CMP=identical`), `check`/`fits` `EXIT:0`, the default e2e
`PASS` + `EXIT:0`, and the **family** inverted leg `SELFTEST=filter` failing with its marker
`FAIL: SELFTEST: the whitelist kept the dirt out, so the check is alive (selftest: must fail)` +
`EXIT:1`. The five new rules are `a_filter_passes_what_its_list_and_mode_allow`,
`filters_are_per_side_and_an_unfiltered_side_takes_everything`,
`an_inhibited_endpoint_sorts_after_every_plain_one`,
`a_filter_and_an_inhibitor_do_not_sever_a_pipe_connection`, and the extended
`a_side_carries_at_most_one_attachment_and_names_its_kind` (four kinds and four saved masks).
The generic `SELFTEST=1` leg of run **50453783377** inverts the energy phase (E2) before reaching this
phase, so the filter's own inversion is proven by the family leg above.

### Ladder and in-game leg for 0.2.5

Hosted: `test/github-actions-moderndynamics`, final run **50464468463** (`test-pipeline filter`,
`workflow_dispatch` on GitHub-hosted `ubuntu-24.04`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50464468463/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50464468463/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50443800161, `cargo test` | `23 passed; 3 failed` (that run's `unit.log`) |
| unit tests | `cargo test` | **27 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 85,984 B `0a7ff960…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.5 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=filter` (inverted P) | `FAIL: SELFTEST: … (selftest: must fail)` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 85,984 B, sha256
`0a7ff9604cdf51a1bc528c51ff66a139300a21acbdf91fb381b3c77df9f74510`, 107 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.
The branch also carries the port's current `README.md` and `LICENSE-NOTICE.md` (one extra commit: the
hosted subset does not copy them, and the author repo's `main` has older ones).

### In-game transcript (from run 50464468463's `e2e-human.log`, the new phases)

```
== P: a filter on the pipe's east side passes only its whitelisted item ==
  Item Pipe at 1,100,0: extractors west; attractors none; inhibitors none; filter east: stone; 4 items every 40 ticks
  whitelist: source stone 0, dirt 20; target stone 20, dirt 0
== P2: the same filter as a blacklist passes the dirt only ==
  Item Pipe at 1,100,0: extractors west; attractors none; inhibitors none; filter east: none; 4 items every 40 ticks
  Item Pipe at 1,100,0: extractors west; attractors none; inhibitors none; filter east: stone (blacklist); 4 items every 40 ticks
  blacklist: target stone 20, dirt 20
== Q: an inhibitor on the near destination sends the batch to the far one ==
  no inhibitor: near 4, far 0
  Item Pipe at 21,100,8: extractors west; attractors none; inhibitors north; 4 items every 40 ticks
  with the inhibitor: near 4, far 4
…
  Item Pipe at 44,100,0: extractors none; attractors north; inhibitors none; filter east: dirt; 4 items every 40 ticks
```

What the leg proves that a unit test cannot: the filter gates a real `move_resources` into the chest on
its side (whitelist: all 20 stone in, 0 dirt; blacklist: the dirt in, the stone refused), the saved
list and mode round-trip through the block entity (the readout before and after the relaunch), and the
inhibitor's demotion changes a real destination choice (the same rig without it fills the near chest,
with it the far one). `SELFTEST=filter` inverts the whitelist assertion and the run ends `EXIT:1`.

### Harness lessons (measured this slice)

- `/setblock chest` over a chest is a **no-op that keeps the block entity's contents**: a rig is reset
  through `air` first (it cost one run: A saw 60 stone in its target).
- Brigadier's `word` argument **rejects the `:`** of `minecraft:stone`; the command takes the game's
  `item` argument instead (`CommandArgumentValue::Item`), and `clear` is a separate literal usage.
- The negative recipe grid must not collide with any carried recipe: the attractor pattern with lapis
  is the **filter's** recipe, so the control uses a diamond.

### Coverage

| family | status |
|---|---|
| `filter` item + attachment: craft, right-click/command placement, saved list, whitelist gating, blacklist gating, info readout, `/moderndynamics filter` | **tested** — R, P, P2, the relaunch (`filter east: dirt` on 44) |
| `inhibitor` item + attachment: craft, placement, endpoint demotion, info readout | **tested** — R, Q |
| the filter's inversion via the family SELFTEST | **tested** — run 50464468463's inverted leg |
| attachment screen (filter modes, oversending, max items, redstone mode), upgrade data | **not ported** — gap 2 (needs a menu/screen) |
| wrench (blacklist, removal, off-hand rules) | **tested** (slice 6) — W, W2, O, `SELFTEST=wrench` |
| fluid filter | **not ported** — upstream's `matchesFluid` is a stub that refuses everything (deviation recorded) |
| exact +1000 path weighting between two inhibited paths | **not ported** — deviation (demote-to-last)

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 2 frame(s), sha256 73a02e7de75d2e4ca08e20a36cf3d022b764240342d60969cb314d0c6633da99 (energy-rig.png: the two LV cables, the machine extender column with its brass cap and the machine cable), 5a519db528cc8033c561d1bfb2d3ff2731c182783b09dc9bdbf0575da598019f (fluid-rig.png: the fluid pipe's water-blue channel between two cauldrons, exactly one holding water), verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 6 — the wrench (package 0.2.6)

*Written 2026-12-19 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's next item: *"the wrench (connection blacklist, attachment removal, off-hand
rules)"*. Tier `machines` unchanged (a tool acting on the pipe's saved masks; no renderer, no screen,
no new block entity).

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` commit `e8e40f02966406acca712fbd36ee847f70bd528e` (no Java copied;
see `FINDINGS.md`, `## Slice 6 analysis: the wrench`):

- every pipe saves a six-bit `connectionBlacklist`; a blacklisted side is neither a pipe connection
  nor an inventory connection (`inventoryConnections = ALL - (pipeConnections | blacklist)`) and
  `NodeHost.canConnectTo` refuses the link when **either** pipe's bit is set;
- a wrench right-click on a side: an attachment there is removed (dropped outside creative), a
  blacklisted side is re-enabled, any other connected side is blacklisted **on both pipes** of the
  link (`updateConnectionBlacklist` mirrors the opposite side);
- placing an attachment on a side clears that side's bit; placing a pipe with the wrench in the off
  hand blacklists its sides and its neighbours' facing ones (sneak re-allows the clicked face);
  placing an attachment with the wrench in the off hand starts a filter as a whitelist;
- `isWrench` is item-tag membership (`c:tools/wrench`).

### What the port does now

- `src/runtime.rs` — `opposite(face)`, `Blacklist` (saved mask, `block`/`clear`/`toggle`,
  `mask_neighbours`), `WrenchAction` and `wrench_action` (attachment first, then toggle).
- `src/lib.rs` — the pipe saves `connection_blacklist`; `neighbour` honours it, so a blacklisted side
  is neither continued nor an endpoint and the walk, the endpoint list and the links all agree; the
  pipe's tick adopts a neighbour's facing bit (upstream copies it at placement; the pin has no
  post-placement hook, so the tick reconciles it and it survives a save). A wrench right-click on a
  pipe (`use_item_on`, recognised by its item id) removes the attachment there (the item goes back to
  the player outside creative) or toggles the side, mirroring the neighbour pipe both ways.
  Placing a pipe item while the off hand holds the wrench blacklists the clicked side of the clicked
  pipe, and the placed pipe adopts it in its tick. Placing a filter with the wrench in the off hand
  starts it as a whitelist. `/moderndynamics info` gained a `blacklist <sides>` field, and `attach`
  clears the side's bit (upstream re-enables a connection an attachment is added to).
- Content: `moderndynamics:wrench` item (`minecraft:iron_ingot` template, `max_stack_size` 1), its
  26.3 item definition and handheld model, a **drawn** texture (`tools/gen_textures.py`:
  `wrench_face()`, a brass open-end spanner), the jar's recipe rewritten from its semantics
  (`tools/assemble_content.py`: ` i `/`lii`/`il ` → 1), the `c:tools/wrench` tag as data, the lang key
  and the creative tab entry.

### Deliberate deviations (wrench)

| Upstream | Here | Why |
|---|---|---|
| the side comes from the click point on the connector | the clicked face | the pin's hook gives the face only (slice-1 deviation) |
| the off-hand wrench blacklists the new pipe's sides at placement | the clicked pipe's clicked side is blacklisted and the placed pipe adopts it in its tick | the pin has no post-placement hook on the new block |
| sneaking re-allows the clicked face; shift-click with the wrench dismantles the pipe | neither is ported | the first is a placement-hook detail, the second is a break path with drops |
| `isWrench` is membership of `c:tools/wrench` | the wrench is recognised by its id (the tag is carried as data) | the pin exposes no item-tag query to mod code |
| a removed attachment drops on the ground | it is given back through `PlayerRef::drop_stack` | the same observable item outside creative; creative gets nothing |

### Red → green

**RED**, hosted run **50489269556** on `test/github-actions-moderndynamics` (the rules as tests before
they existed): `27 passed; 3 failed` — exactly the three new tests, each `panicked … not yet
implemented`: `a_blacklisted_side_never_connects`, `a_saved_blacklist_keeps_only_the_six_sides`,
`the_wrench_takes_an_attachment_first_then_toggles_the_side`. The e2e job was skipped by the
`needs: ladder` gate (the red run's shape). The run before it, **50486764344**, failed only on
`cargo fmt --check` (two formatting diffs), which was fixed and re-pushed.

**GREEN**, hosted run **50502655862** (the final bytes, `selftest_name=wrench`): **30 passed**,
0 failed, clippy `EXIT:0` with 0 warnings, the package built twice (`BUILD_CMP=identical`),
`check`/`fits` `EXIT:0`, the default e2e `PASS` + `EXIT:0`, and the **family** inverted leg
`SELFTEST=wrench` failing with its marker
`FAIL: SELFTEST: the blacklisted side moved nothing, so the check is alive (selftest: must fail)` +
`EXIT:1`.

### Ladder and in-game leg for 0.2.6

Hosted: `test/github-actions-moderndynamics`, final run **50502655862** (`test-pipeline wrench`,
`workflow_dispatch` on GitHub-hosted `ubuntu-24.04`, `ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50502655862/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50502655862/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50489269556, `cargo test` | `27 passed; 3 failed` (that run's `unit.log`) |
| unit tests | `cargo test` | **30 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 91,222 B `c6754c03…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.6 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=wrench` (inverted W) | `FAIL: SELFTEST: …` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 91,222 B, sha256
`c6754c0390a14fc9f3d03fad5ca9d164d9c4d446d6f2d55a3343b34e9ffcb0b0`, 113 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.

### In-game transcript (from run 50502655862's `e2e-human.log`, the new phases)

```
== W: the wrench toggles a pipe connection ==
  Item Pipe at 31,100,8: extractors west; attractors none; inhibitors none; blacklist none; 4 items every 40 ticks
  Item Pipe at 31,100,8: links west,east
  Item Pipe at 31,100,8: extractors west; attractors none; inhibitors none; blacklist east; 4 items every 40 ticks
  Item Pipe at 31,100,8: links west
  after the wrench: source 36, target 0
  Item Pipe at 31,100,8: extractors west; attractors none; inhibitors none; blacklist none; 4 items every 40 ticks
  after the second wrench: target 4
== W2: the wrench takes an attachment off ==
  Item Pipe at 35,100,8: extractors none; attractors north; inhibitors none; blacklist none; 4 items every 40 ticks
  Item Pipe at 35,100,8: extractors none; attractors none; inhibitors none; blacklist none; 4 items every 40 ticks
== O: a wrench in the off hand blacklists the clicked side on placement ==
  off-hand wrench: 40 west, 41 none
  control: 44 west,east, 45 west
```

What the leg proves that a unit test cannot: the saved blacklist is what stops a real
`move_resources` (the east chest takes nothing while the wrench has the side disabled) and the
second click brings the transfer back; the wrench takes a real attachment off; and the off-hand rule
changes a real placement (`41 none` against the control's `45 west`). The family inversion
(`SELFTEST=wrench`) flips the "moved nothing" assertion and the run ends `EXIT:1`.

### Harness lessons (measured this slice)

- **`ctl give` lands on the next tick**: `select_item` right after a `give` may not find the item yet
  (run 50493939567: `no wrench in the player's hotbar`); wait a few ticks before selecting.
- **A family SELFTEST name runs the whole default scenario** and only inverts its own phase later, so
  per-phase cleanup must run for every SELFTEST that did not fail in that phase: the P2 block was
  inside `SELFTEST=0` and starved A in an earlier run (50491273012: `only 0 operation(s) in 7 s`).
- **The crafting table right-click can miss** after a teleport the server corrects back (run
  50496851410: `no menu is open: {'buttons': [], 'screen': 'playing'}`); `tools/recipe_check.py`
  now retries the interact and asserts the menu opened.

### Coverage

| family | status |
|---|---|
| `wrench` item + recipe (1) | **tested** — R (`PASS wrench: 1 … the 6 ingredients were consumed`) |
| connection blacklist: wrench click disables a side, second click re-enables it, info readout, transfer stops/restarts | **tested** — W |
| neighbour mirroring (both pipes of a link agree) | **tested** — W (second click clears both), O (the placed pipe adopts it) |
| attachment removal by the wrench (and the return to the player) | **tested** — W2 (the mask clears; the item is dropped outside creative) |
| off-hand wrench on pipe placement blacklists the clicked side; control connects | **tested** — O |
| the family inversion via `SELFTEST=wrench` | **tested** — run 50502655862's inverted leg |
| off-hand wrench inverts a new filter's mode | **ported, not asserted in game** — `/moderndynamics filter` always sets the mode, so no harness readout distinguishes the placement's starting mode |
| sneak exception on placement, shift-click dismantle | **not ported** — deviation (recorded above) |
| attachment screen (filter modes, oversending, max items, redstone mode), upgrade data | **not ported** — gap 2 |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 3 frame(s), sha256 133191f879f47e1c3c0634058cab2e70cec6b9fd42a33105872983903e17f78b (wrench-blacklisted.png: the pipe at 31 beside its chest with the chat readout `links west` / `blacklist east` and the wrench in the hotbar), c42a10772a1648fe83eb78bb1b683f6e51ebda4c86add8bf83cb8a1bf35fe8cf (energy-rig.png: two LV cables with their copper channel rings and the machine extender column with its brass cap over the machine cable), 3361e39ff56d6974173967993d5b3e3e8ba2e0f3b3e524429eb186f806f232a1 (fluid-rig.png: the fluid pipe's water-blue channel between two cauldrons, one holding water), verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried
## Slice 7 — the attachment screen (package 0.2.7)

*Written 2026-12-20 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's next item: *"the attachment screen (filters, oversending, max items, redstone
mode)"*. The screen is the pipe's one block menu (a content menu type: 18 container slots = six sides ×
upstream's three filter slots, six data slots = the sides' saved modes), opened by an empty-hand
right-click on a side carrying an attachment. The filter lists (whitelist/blacklist) are edited there;
oversending, max items, redstone mode and the upgrade data remain gaps. Tier `machines` unchanged: a
block entity container, a menu and a screen on the existing pipe block entity, no new block or item.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` commit `e8e40f02966406acca712fbd36ee847f70bd528e` (no Java copied;
see `FINDINGS.md`, `## Slice 7 analysis: the attachment screen`):

- an empty-hand right-click on a pipe side with an attachment opens that attachment's menu
  (`PipeBlockEntity.useWithoutItem` → `createMenu` → `player.openMenu`);
- the item menu holds `MAX_FILTER` = 3 config slots per attachment, the filter inversion mode, the
  redstone mode, routing mode, max items extracted / in the inventory and oversending, plus four
  upgrade slots;
- the config slots are phantom slots (a click writes a copy of the carried stack into the filter
  list; nothing moves), and every setting write ends in `pipe.setChanged()`.

### What the port does now

- Content: `data/moderndynamics/horizon/menu/attachment.json` (`{"slots": 18, "data_slots": 6}`),
  written from its semantics by `tools/assemble_content.py`.
- `src/lib.rs`:
  - `Registrar::block_container` declares the 18-slot container of both pipe blocks with the
    attachment menu, every slot an input (the menu engine asks `inputs` before a click places),
    no face reaching any slot (automation cannot reach them), and
    `block_container_keeps_contents` (the lists are configuration, not contents to scatter);
  - `Pipe::use_without_item` names the attachment's kind on the pipe (`set_name`, the menu title)
    and opens the menu (`PlayerRef::open_menu`);
  - `Pipe::screen` lays the screen out (a row per side with three filter slots, the inventory
    below), `Pipe::screen_draw` writes each side's name and mode from the menu's data slots;
  - `AttachmentMenu` (`MenuPart`) limits every filter slot to one item;
  - the tick resizes a fresh pipe's item slots to the rows, sets the six data slots from the saved
    modes, migrates an older save's `filter_<side>` list keys into the slots once
    (`filters_migrated`), and a side's list gates transfers only while an attachment sits there.
- `src/runtime.rs` — `side_slot`/`slot_side` (the menu's slot ↔ side mapping),
  `Filters::from_slots` (a side's list is what its three slots hold, by its saved mode) and
  `AttachmentKind::title` (the screen's title).

### Deliberate deviations (screen)

| Upstream | Here | Why |
|---|---|---|
| one menu per attachment side, bound to that attachment | one block menu for the pipe, six rows (one per side) | one block entity menu per block in the pin; the rows keep every side reachable without shared per-player state |
| phantom filter slots (a copy of the carried stack) | real container slots, one item each | the engine's menu moves real stacks; a click into a slot is the write, and `ctl menu` reads it |
| filter list per attachment | filter list per side (slice 5's model), gating only while the side carries an attachment | a detached side keeps its list for the screen but stops filtering, as upstream's filter leaves with its attachment |
| upgrade slots, oversending, max items, redstone, routing buttons | not ported (the mode is displayed and the list edited) | their behaviours (upgrades, redstone gating, routing modes) are not ported either |

### Red → green

**RED**, hosted run **50544854637** on `test/github-actions-moderndynamics`: `cargo fmt --check`
EXIT:0, then `cargo test` failed to compile the new rules, `EXIT:101`:

```
error[E0432]: unresolved imports `runtime::side_slot`, `runtime::slot_side`
error[E0599]: no associated function or constant named `from_slots` found for struct `Filters`
error[E0599]: no method named `title` found for enum `AttachmentKind`
error[E0425]: cannot find function `side_slot` in this scope
error: could not compile `moderndynamics` (lib test) due to 19 previous errors
EXIT:101
```

The e2e job was skipped by the `needs: ladder` gate, the red run's shape. (The two runs before it,
50543861162 and 50544408308, were formatting reds and are not the TDD red.)

**GREEN**, hosted run **50563775049** (the final bytes; an earlier green, 50560603833, proved the same code before the embedded `LICENSE-NOTICE.md` and the harness's empty-hand stash changed): **32 passed**, 0 failed, clippy `EXIT:0` with 0 warnings, the
package built twice (`BUILD_CMP=identical`), `check`/`fits` `EXIT:0`, the default e2e `PASS` +
`EXIT:0`, and the family inverted leg `SELFTEST=screen` failing with
`FAIL: SELFTEST: the screen's filter slot holds moderndynamics:filter, so the check is alive
(selftest: must fail)` + `EXIT:1`. The two new rules are
`the_attachment_screen_lays_three_filter_slots_out_per_side` and
`a_sides_filter_is_what_its_three_slots_hold_by_its_mode`; `a_side_carries_at_most_one_attachment_and_names_its_kind`
was extended with the titles.

### Ladder and in-game leg for 0.2.7

Hosted: `test/github-actions-moderndynamics`, final run **50563775049**, GitHub-hosted
`ubuntu-24.04` (`gh-slice.sh route moderndynamics --kind full` printed `ROUTE_BACKEND=github`,
`ROUTE_RUNNER_LABEL=ubuntu-24.04`; the run was dispatched with `gh workflow run … -f
selftest_name=screen`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50560603833/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50560603833/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50544854637, `cargo test` | EXIT:101, 19 errors on the new symbols |
| unit tests | `cargo test` | **32 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 97,324 B `e0d81a5f…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.7 (native-mod, … for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=screen` (inverted S) | `FAIL: SELFTEST: …` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 97,324 B, sha256
`e0d81a5fdd6b6a4ef4874a15bd5440f849b1b0fd863d3a6864d949e8146b9de5`, 114 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.

### In-game transcript (from run 50563775049's `e2e-human.log`, the screen phase)

```
== S: the attachment screen opens on an empty-hand right-click ==
  Item Pipe at 52,100,0: extractors south; attractors none; inhibitors none; filter south: none; blacklist none; 4 items every 40 ticks
  Item Pipe at 52,100,0: links none
  screen title: Extractor
  filter slot 309 holds: moderndynamics:filter
  shot: attachment-screen.png (the extractor's screen, a filter item in the south row)
  Item Pipe at 52,100,0: extractors south; attractors none; inhibitors none; filter south: moderndynamics:filter (blacklist); blacklist none; 4 items every 40 ticks
== A: an extractor moves 20 stone from the west chest to the east chest ==
  Item Pipe at 1,100,0: extractors west; attractors none; inhibitors none; filter west: none; filter east: stone (blacklist); blacklist none; 4 items every 40 ticks
  Item Pipe at 1,100,0: links west,east
  4 operations in 7 s: source 4, target 16
```

What the leg proves that a unit test cannot: the empty-hand right-click really opens the menu (the
title is the attachment's, the menu lists its slots), a real menu click carries the filter item into
the south row's slot, and `/moderndynamics info` reads that slot as the side's filter list (and the
detached east side's list no longer gates A's transfer). `SELFTEST=screen` inverts the slot assertion
and the run ends `EXIT:1`.

### Harness lessons (measured this slice)

- **The menu's slot ids are the display ids**: the player's 36 inventory slots are 0–35 and the
  container's are 300+ (`ctl menu`/`ctl screen`); clicking `9` hits a hotbar slot, not the fourth
  container slot (run 50549801129 read the filter in the hotbar and the pipe's slot stayed empty).
- **A fresh mod block entity starts with zero item slots.** The game's own open path grows them
  (`open_mod_menu`), but `PlayerRef::open_menu` on a handle does not: the menu opened with no
  container slots and the click landed in the inventory (run 50545667808). The pipe's tick now
  resizes them.
- **`ModContainer.inputs` is what lets a menu click place**: an empty `inputs` refuses every
  container slot whatever `menu_slot_rules` says. Empty `faces` is what keeps automation out.
- **A fill that spans chunks is refused whole unless every chunk is loaded** ("That position is not
  loaded", run 50547962486: no floor, the player fell away from the crafting table, its menu closed
  mid-recipe). The arena force-loads its region and retries the floor.
- **Do not clear the held stack to get an empty hand**: `item replace … weapon.mainhand with air`
  destroyed the extractor stack (run 50551316143). Select an empty hotbar slot instead.
- **A detached side's filter list must stop gating** (run 50559839686: A's east side kept a
  blacklist stone from the filter phase and moved nothing). Upstream's filter is the attachment, so
  only an attached side gates; the list stays for the screen.

### Coverage

| family | status |
|---|---|
| attachment screen: empty-hand open, title, 18 filter slots, click writes a slot, info reads the list, mode data slots | **tested** — S |
| the family inversion via `SELFTEST=screen` | **tested** — run 50563775049's inverted leg |
| filter list migration from the old `filter_<side>` keys | **ported, not asserted in game** — no harness path writes an old save's list keys |
| the one-item slot rule | **partly tested** — the click carried exactly one filter; the limit is not distinguished with a single-item stack |
| the container slots are not automation-reachable | **not asserted in game** — no face reaches them by declaration |
| oversending, max items, redstone mode, routing mode, upgrade slots, filter matching modes | **not ported** — gap 2 (their behaviours are not ported either) |
| attachment renderer on the pipe side | **not ported** — gap 4 (the item only; `info` reads the side) |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 4 frame(s), sha256 47cb19df333c4c26a1b905989f975ead588a38139db079c017f9147d77c878bd (attachment-screen.png: the Extractor screen, six labelled rows of three slots with blacklist labels and the filter in the south row), 9e61c3fecd4638dce42dd9a4abae0f18b9f216bd62ac3c0f2698abe927214a94 (energy-rig.png: two LV cables and the machine extender column with its brass cap over the machine cable), a9f7051cf0c0e07ee52bc7547c12fd30f0541ca5b95263d65a660df43dadbd3f (fluid-rig.png: the fluid pipe's water-blue channel between cauldrons, one holding water), 24122a9a74491fb41e746beb2cdd359a64581b95cc75ff0106ea69e4a474c5dc (wrench-blacklisted.png: the chat readout links west / blacklist east beside the pipe and its chest, the wrench held), verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 8 — the attachment redstone mode (package 0.2.8)

*Written 2026-12-20 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's next screen setting: *"oversending, max items, redstone mode"*. The
**redstone mode** (`IGNORED`/`HIGH`/`LOW`, upstream `RedstoneMode`) is a saved per-side setting
that stops an extractor or attractor from operating while the pipe's redstone signal disagrees
with it. It is written by `/moderndynamics mode <pos> <side> <mode>` (the harness path for what
the screen's mode buttons set, as `/moderndynamics filter` was in slice 5) and shown on the
attachment screen's data slots. Tier `machines` unchanged: a saved setting on the existing pipe
block entity, no new block, item or screen.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6;
no Java copied; see `FINDINGS.md`, `## Slice 8 analysis: the attachment redstone mode`):

- `RedstoneMode` is `IGNORED`, `REQUIRES_LOW`, `REQUIRES_HIGH`, saved per attachment in its config
  tag and defaulting to `IGNORED`.
- `AttachedIo.isEnabledViaRedstone(pipe)` is `true` for `IGNORED`; otherwise it reads
  `level.hasNeighborSignal(pipe.getBlockPos())` and answers `mode == REQUIRES_HIGH` when powered,
  `mode == REQUIRES_LOW` when not.
- `ItemHost.tickAttachments` checks it before an attachment's operation (and before the 40-tick
  delay bookkeeping), so a disabled extractor or attractor does nothing; the same check gates
  insertion at a destination attachment and both fluid directions.

### What the port does now

- `src/runtime.rs` — `RedstoneMode { Ignored, High, Low }` (`name()`, `named()`,
  `allows(powered)`, upstream's `isEnabledViaRedstone` rule; the default is `Ignored`).
- `src/lib.rs` — the pipe saves one mode per side as the string `redstone_<side>`; each tick reads
  them with the pipe's signal (`LevelRef::has_neighbor_signal`, the pin's `SignalGetter` read) and
  passes both to the item and fluid attachment operations, which skip a side whose mode
  disagrees with the signal. `/moderndynamics info` prints `redstone <side>: <mode>` for each
  attached side, and `/moderndynamics mode` writes it (operator level 2, no item cost: it is
  configuration).
- Content: the attachment menu's `data_slots` grows from 6 to 12 (`tools/assemble_content.py`):
  the six sides' filter modes, then their redstone modes (0 ignored, 1 high, 2 low), which
  `screen_draw` prints beside each row's filter mode.

### Deliberate deviations (redstone mode)

| Upstream | Here | Why |
|---|---|---|
| the mode is a field of each attachment instance | one saved mode per pipe side | the port's attachments are per-side masks (slice 1) |
| the mode gates the attachment's operation, destination insertion and fluid flow | it gates the moving attachment's own operation (item and fluid extractor/attractor) | the destination-side gate needs a per-endpoint attachment read; recorded gap |
| three mode buttons on the attachment screen | `/moderndynamics mode` writes it; the screen shows it in its data slots | the menu's data slots are server-written and the harness cannot click a data slot; the command is the same write path the filter uses |

### Red → green

**RED**, hosted run **50566197829** on `test/github-actions-moderndynamics` (the rule as a test
before the type existed), `unit.log` `EXIT:101`:

```
error[E0433]: cannot find type `RedstoneMode` in this scope
error: could not compile `moderndynamics` (lib test) due to 19 previous errors
```

`fmt.log` was `EXIT:0`; the e2e job was skipped by the `needs: ladder` gate, the red run's shape.

**GREEN**, hosted run **50572933365** (the final bytes, `selftest_name=redstone`): **33 passed**,
0 failed (was 32; the new rule is `a_redstone_mode_gates_an_attachment_by_the_pipe_signal`),
clippy `EXIT:0` with 0 warnings, the package built twice (`BUILD_CMP=identical`), `check`/`fits`
`EXIT:0`, the default e2e `PASS` + `EXIT:0`, and the **family** inverted leg `SELFTEST=redstone`
failing with its marker
`FAIL: SELFTEST: the unpowered extractor moved nothing, so the check is alive (selftest: must fail)`
+ `EXIT:1`.

### Brief conflict recorded (the artefact wins)

The brief's T-phase assertion said HIGH + a redstone block must move nothing and that removing the
block lets it run. That is inverted against the artefact: upstream `AttachedIo.isEnabledViaRedstone`
**enables** `REQUIRES_HIGH` while the pipe is powered (and `REQUIRES_LOW` while it is not), at 0.9.6
and at upstream HEAD. The port follows the artefact; the in-game phase proves the faithful
direction (HIGH runs powered, stops unpowered, IGNORED runs unpowered as the differential), and
`SELFTEST=redstone` inverts the "moved nothing" assertion. This is recorded rather than ported
backwards.

### Ladder and in-game leg for 0.2.8

Hosted: `test/github-actions-moderndynamics`, final run **50572933365** (`test-pipeline redstone`,
`workflow_dispatch` on GitHub-hosted `ubuntu-24.04`, `ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50572933365/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50572933365/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50566197829, `cargo test` | EXIT:101, 19 errors on `RedstoneMode` |
| unit tests | `cargo test` | **33 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 99,100 B `cf17b827…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.8 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=redstone` (inverted T) | `FAIL: SELFTEST: … (selftest: must fail)` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 99,100 B, sha256
`cf17b82717362561af3e9749ca0d2d7efe5fd6a28c30c31fa2b98647a8475a3d`, 114 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.
Gate state at dispatch: registry `main` head `60785c7d…` carrying 0.2.7 (PR #3150 merged), no open
PR, so 0.2.8 is the next unused version; nothing was published from this slice.

### In-game transcript (from run 50572933365's `e2e-human.log`, the T phase)

```
== T: an extractor's redstone mode follows the pipe signal ==
  Item Pipe at 21,100,4: extractors west; attractors none; inhibitors none; filter west: none; redstone west: high; blacklist none; 4 items every 40 ticks
  Item Pipe at 21,100,4: links west,east
  powered, mode high: source 0, target 4
  unpowered, mode high: source 4, target 4
  unpowered, mode ignored: target 8
```

What the leg proves that a unit test cannot: the saved mode gates a real `move_resources` both
ways — a HIGH extractor moves its 4 items while the redstone block powers the pipe, the same
extractor moves nothing once the block is gone (source keeps its 4), and the same unpowered rig
with IGNORED moves again. `SELFTEST=redstone` inverts the unpowered assertion and the run ends
`EXIT:1`.

### Harness lessons (measured this slice)

- **The hotbar fills up over the scenario.** A `give` then lands in the main inventory, where
  `ctl select ITEM` (hotbar only) cannot see it: run 50571696774 answered `Gave 1 [Wrench]` and
  then failed `no wrench in the player's hotbar`. The W phase now resets the inventory
  (`clear @s`, then one stack each of extractor, attractor, wrench and item pipe) before it
  starts; everything cleared was proved by an earlier phase.
- **A mode that "stops on high" is the easy mistake.** `REQUIRES_HIGH` runs while powered;
  the brief's assertion had it backwards, and the first faithful in-game run is what showed it
  (run 50569696054: `powered, mode high: source 0, target 4`).

### Coverage

| family | status |
|---|---|
| `RedstoneMode` rule (ignored/high/low against the signal), default and named round trip | **tested** by the unit test |
| saved per-side mode: command write, info readout, screen data slot | **tested** — T (`redstone west: high`), S's screen draws the redstone column |
| extractor gated by its side's mode (runs powered HIGH, stops unpowered HIGH) | **tested** — T |
| IGNORED differential on the same unpowered rig | **tested** — T |
| attractor gated by its side's mode | **ported, not asserted in game** — the same gate in `run_attractors`; T proves the extractor path |
| fluid extractor/attractor gated | **ported, not asserted in game** — the same gate in `run_fluid_attachments` |
| LOW mode in game | **not asserted in game** — covered by the unit test only |
| destination-side attachment gate (insertion refused by the endpoint's mode) | **not ported** — deviation (the pin needs a per-endpoint attachment read) |
| screen mode buttons (the click path) | **not ported** — the command is the write path; data slots are server-written |
| oversending, max items, routing mode, upgrade slots | **not ported** — gap 2 |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 4 frame(s), sha256 9a8d77c3591eda885c902bd37b345d14642817ac164cf0ac85e211b2cb05063e (attachment-screen.png: the Extractor screen, six labelled rows of three slots with the filter in the south row, each row reading `blacklist ign`), d5deb18e8db8dd2be1569d69c0d93f6426c156670fd4b7681dccfdec5427c740 (energy-rig.png: two LV cables with their copper channel rings and the machine extender column with its brass cap over the machine cable), c5802b95e4722598dc05a04197433bf642fa29a79eec59e29b9b32146f62b157 (fluid-rig.png: the fluid pipe's water-blue channel between two cauldrons, the right one holding water), 135670f5db76b9849e0ecb4c3d28c372e4683fb8e810d31f080d1cbed2290cc4 (wrench-blacklisted.png: pipe 31 beside chest 32, the chat readout `links west` / `blacklist east` / `redstone west: ignored`, the wrench held), verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 9 — LOW mode in game and the destination-side gate (package 0.2.9)

*Written 2026-12-20 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's remainder after slice 8, in two parts. (1) The **LOW** redstone mode was
covered by a unit test only; the T rig now proves it in game (unpowered moves, powered stops), with
`SELFTEST=redstone` untouched. (2) The **destination-side gate**: upstream consults the attachment at
an insertion's destination with the same `isEnabledViaRedstone` check, so a disabled destination
attachment refuses the network's batch. The port now reads each endpoint's saved mode before
inserting. Tier `machines` unchanged: a saved setting and one extra read per endpoint.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no
Java copied; see `FINDINGS.md`, `## Slice 8 analysis: the attachment redstone mode`, which already
recorded this path):

- `AttachedIo.isEnabledViaRedstone(pipe)` is `true` for `IGNORED`; otherwise it reads
  `level.hasNeighborSignal(pipe.getBlockPos())` and answers `mode == REQUIRES_HIGH` when powered,
  `mode == REQUIRES_LOW` when not. So `REQUIRES_HIGH` **runs while powered** and `REQUIRES_LOW`
  runs while unpowered.
- `ItemHost.tickAttachments` checks it before an attachment's operation, and the same check gates
  insertion at a destination attachment (`ItemHost` travel end, `ItemPath.getEndFilter`).

### What the port does now

- `src/runtime.rs` — `destination_allows(attached, mode, powered)`: a side with no attachment is
  always open, an attached side follows `RedstoneMode::allows` (upstream's travel-end check). Unit
  test `a_destination_attachment_mode_gates_an_insertion`.
- `src/lib.rs` — `redstone_at(host, level, pos)` reads a pipe's saved per-side modes (the same read
  the tick does for its own pipe). `run_extractors` resolves each destination's attachment mask and
  modes (its own passed in, a neighbour's read from its compound) and skips a destination whose
  attachment is disabled by the pipe's signal. The attractor's own side was already gated (slice 8).
- `tools/e2e.sh` — T extended with LOW (unpowered moves, powered stops); new U phase (destination
  attractor: HIGH runs while powered, LOW stops the insertion, IGNORED runs) and its
  `redstone-gate.png` frame.

### Brief inversion recorded (the artefact wins)

The brief's U assertion said the destination's attractor set `high` **while the pipe is powered**
must read 0. The artefact says `REQUIRES_HIGH` is enabled while powered (slice 8 already measured
`powered, mode high: source 0, target 4`), so that combination inserts. The gate's red case is
`low` while powered; U asserts `high`+powered moves, `low`+powered stops (source keeps its 4,
destination unchanged), and `ignored` moves again.

### Red → green

**RED**, hosted run **50575401952** on `test/github-actions-moderndynamics` (the rule as a test before
the function existed), `unit.log` `EXIT:101`:

```
error[E0425]: cannot find function `destination_allows` in this scope
```

nine times, all from the new test; `fmt.log` was `EXIT:0`; the e2e job was skipped by the
`needs: ladder` gate.

**GREEN**, hosted run **50578498828** (`selftest_name=redstone`): **34 passed**, 0 failed (was 33),
clippy `EXIT:0` with 0 warnings, the package built twice (`BUILD_CMP=identical`), `check`/`fits`
`EXIT:0`, the default e2e `PASS` + `EXIT:0`, and the inverted leg `SELFTEST=redstone` failing with
its marker + `EXIT:1`. An earlier green run **50576284698** carried the same code but a stale
`LICENSE-NOTICE.md` in the author repo; `verify-sdk-package` caught it, the file was pushed to the
test branch and the pipeline re-ran, so 50578498828 is the recorded run.

### Ladder and in-game leg for 0.2.9

Hosted: `test/github-actions-moderndynamics`, final run **50578498828**
(`test-pipeline redstone`, `workflow_dispatch` on GitHub-hosted `ubuntu-24.04`,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50578498828/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50578498828/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50575401952, `cargo test` | EXIT:101, nine `destination_allows` errors |
| unit tests | `cargo test` | **34 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 99,653 B `01ba1535…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.9 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=redstone` (inverted T) | `FAIL: SELFTEST: … (selftest: must fail)` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 99,653 B, sha256
`01ba15355786e3e937562c865f072d2d2b89a39095533527aa6b5ee16dbef1cd`, 114 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.
Gate state at dispatch: registry `main` carries up to 0.2.7, the open PR #3183 carries 0.2.8, so
0.2.9 is the next unused version; nothing was published from this slice.

### In-game transcript (from run 50578498828's `e2e-human.log`, the T and U phases)

```
== T: an extractor's redstone mode follows the pipe signal ==
  Item Pipe at 21,100,4: extractors west; ... redstone west: high; ... 4 items every 40 ticks
  powered, mode high: source 0, target 4
  unpowered, mode high: source 4, target 4
  unpowered, mode ignored: target 8
  Item Pipe at 21,100,4: extractors west; ... redstone west: low; ...
  unpowered, mode low: source 0, target 12
  powered, mode low: source 4, target 12
== U: a destination attachment's redstone mode gates insertion ==
  Item Pipe at 25,100,6: extractors west; attractors east; ... redstone west: ignored; redstone east: high; ...
  powered, destination attractor high: source 0, destination 4
  Item Pipe at 25,100,6: ... redstone east: low; ...
  powered, destination attractor low: source 4, destination 4
  powered, destination attractor ignored: source 0, destination 8
```

What the leg proves that a unit test cannot: the saved destination mode gates a real
`move_resources` both ways — with the destination attractor disabled (LOW while powered) the
IGNORED extractor's batch stays in the source, and the same rig takes it once the attractor is
IGNORED; LOW on the moving extractor runs unpowered and stops powered. `SELFTEST=redstone` still
inverts the unpowered HIGH assertion and the run ends `EXIT:1`.

### Coverage

| family | status |
|---|---|
| `RedstoneMode` rule (ignored/high/low against the signal), default and named round trip | **tested** by the unit test |
| `destination_allows` rule (no attachment open; attached side follows its mode) | **tested** by the unit test |
| saved per-side mode: command write, info readout, screen data slot | **tested** — T/U (`redstone west: low`, `redstone east: high`) |
| extractor gated by its side's mode (HIGH runs powered, stops unpowered) | **tested** — T |
| LOW mode in game (runs unpowered, stops powered) | **tested** — T |
| IGNORED differential on the same rigs | **tested** — T and U |
| destination-side attachment gate (insertion refused by the endpoint's mode) | **tested** — U |
| attractor gated by its side's mode | **tested** — U (the destination attractor is enabled/disabled in place) |
| fluid extractor/attractor gated | **ported, not asserted in game** — the same gate in `run_fluid_attachments` |
| fluid destination gate | **not ported** — the fluid host moves between its own tank and the side's container, so the attachment at the side is the moving one (already gated); no separate travel-end exists |
| screen mode buttons (the click path) | **not ported** — the command is the write path; data slots are server-written |
| oversending, max items, routing mode, upgrade slots | **not ported** — gap 2 |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 5 frame(s), sha256 06dc462b85c8c8eea3a8cefc481d4a0333bcd56fd7d488d02d412e9b13e9fc95 (redstone-gate.png), 2520bd2934ae2d754fdc5c9c9e6277f5097210e141deb43ba087d30ac8dff70e (attachment-screen.png), 91db3e43b0cfced6275b7232c95d913101579464ff1321511aa68bcf8394c56f (energy-rig.png), 36954a9f0d11fbc34e80a384fa43864817f546af340f69d5910575fcac7616c6 (fluid-rig.png), 345c2c6cd2ad889b4c3bd85666d17107d987f80ff57bc2194a8c35c6dc76b36e (wrench-blacklisted.png), verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 10 — the max-items setting (package 0.2.10)

*Written 2026-12-20 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's next screen setting: *"max items extracted / in the inventory"* (upstream
`AttachedIo.maxItemsExtracted`, the plus/minus pair the attachment screen draws). The port hardcoded
`ITEMS_PER_OPERATION = 4` as the only operation budget; now each pipe side saves its own setting
(`max_<side>`), `/moderndynamics max <pos> <side> <count>` writes it (the harness path for the screen's
buttons, as `/moderndynamics mode` was in slice 8) and the extractor's and attractor's operation reads it.
Tier `machines` unchanged: a saved setting on the existing pipe block entity, no new block, item or menu.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no Java
copied; see `FINDINGS.md`, `## Slice 7 analysis: the attachment screen`, which recorded the setting):

- `AttachedIo` saves `maxItemsExtracted` per attachment; `UpgradeContainer.getMaxItemsExtractedMaximum()`
  is `getItemsPerOperation()` (= 4 with no upgrades) and the default is that maximum, so the screen's
  buttons only lower it.
- The operation extracts up to that many items (`ItemHost`), and the same figure caps what an attractor
  inserts. The separate `max_items_in_inventory` setting ("Maximum Total Number of Items in Inventory",
  with an "Infinite" option) is a gate on the destination inventory, not this per-operation budget.

### What the port does now

- `src/runtime.rs` — `MaxItems` (`DEFAULT` = `ITEMS_PER_OPERATION`, `MAX`, `from_saved` clamping an
  absent/negative/oversized save to the default, `named` for the command's range, `count`); the budget
  stays `spend_budget`'s argument, so an operation spills its setting across destinations as before.
- `src/lib.rs` — the pipe saves `max_<side>` per side (an explicit maximum drops the key: unset and 4 are
  the same saved state) and reads it with the attachments; `run_extractors` spends the source side's
  setting and `run_attractors` the attractor side's; `/moderndynamics max` (operator level 2, no item
  cost: it is configuration) refuses a bare side by name and answers the readout; `info` prints
  `max <side>: N` for each attached side.

### Brief conflict recorded (the measurement wins)

The brief's in-game assertion expected **exactly 2 stone** in the target after `ctl wait 100` with the
max at 2. 100 ticks spans **two** 40-tick operations, so a faithful cap moves 2 per operation and the
target reads 4. The phase samples one operation at a time instead (`sample_expected`: every step must
equal the budget), which proves the same rule per operation and is race-free: unset → steps of 4,
`max 2` → steps of 2, `max 4` → steps of 4 again.

### Red → green

**RED**, hosted run **50582257116** (the push of the test-only bytes): `fmt.log` `EXIT:0`, `unit.log`
`EXIT:101` with exactly the new test's errors:

```
error[E0433]: cannot find type `MaxItems` in this scope   (10 times)
error: could not compile `moderndynamics` (lib test) due to 10 previous errors
EXIT:101
```

The e2e job was skipped by the `needs: ladder` gate, the red run's shape.

**GREEN**, hosted run **50585665386** (`selftest_name=max`): **35 passed**, 0 failed (was 34; the new
rule is `a_sides_max_items_setting_budgets_its_operation`), clippy `EXIT:0` with 0 warnings, the package
built twice byte-identically, `check`/`fits` `EXIT:0`, the default e2e `PASS` + `EXIT:0`, and the family
inverted leg `SELFTEST=max` failing with
`FAIL: SELFTEST: the max-2 operations moved only 2 each, so the check is alive (selftest: must fail)` +
`EXIT:1`. A first dispatch, run **50584486875**, was red on `cargo fmt --check` only (import order and a
`matches!` wrap); it was formatted and re-pushed, so it is not the TDD red.

### Ladder and in-game leg for 0.2.10

Hosted: `test/github-actions-moderndynamics`, final run **50585665386** (`test-pipeline max`,
`workflow_dispatch` with `-f selftest_name=max` on GitHub-hosted `ubuntu-24.04`; the manual template path,
because `gh-slice.sh dispatch` does not forward the `selftest_name` input; the route decision is
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50585665386/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50585665386/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50582257116, `cargo test` | EXIT:101, 10 `MaxItems` errors (that run's `unit.log`) |
| unit tests | `cargo test` | **35 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 101,096 B `ce2112bc…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.10 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`, `CHECK_EXIT=0`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`, `FITS_EXIT=0`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=max` (inverted M) | `FAIL: SELFTEST: … (selftest: must fail)` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 101,096 B, sha256
`ce2112bcca6dd3587b4e85d04ce619d52a0c333b81705e52e4635d85b1732434`, 114 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.
Gate state at dispatch: registry `main` head `839e99098e079e9075f6b1398d03efb3b47a5b35` carrying 0.2.9,
no open GitHub PR and no open GitLab MR for `moderndynamics`, so 0.2.10 is the next unused version;
nothing was published from this slice.

### In-game transcript (from run 50585665386's `e2e-human.log`, the M phase)

```
== M: an extractor's max-items setting budgets its operation ==
  max unset: 2 operation(s) of 4; source 0, target 8
  Item Pipe at 21,100,4: extractors west; attractors none; inhibitors none; filter west: none; redstone west: ignored; max west: 2; blacklist none; 4 items every 40 ticks
  Item Pipe at 21,100,4: links west,east
  max 2: 4 operation(s) of 2; source 0, target 8
  max 4: 1 operation(s) of 4; source 0, target 4
  shot: max-budget.png (the T rig with the max-items readout)
```

What the leg proves that a unit test cannot: the saved per-side setting is what a real
`move_resources` operation spends — the same rig and the same 8-item source move in steps of exactly
4 unset, exactly 2 with `max 2`, and 4 again after `max 4`, and the setting round-trips through the block
entity (the `info` readout between the legs). `SELFTEST=max` inverts the max-2 step assertion and the run
ends `EXIT:1`.

### Harness lessons (measured this slice)

- **A fixed wait cannot assert a per-operation cap.** 100 ticks hold two 40-tick operations, so the
  brief's "exactly 2 after wait 100" is impossible for a faithful cap; sample the target every half
  second and assert each step instead (`sample_expected`).
- **A rig must be emptied between sampled legs** (`air` then the block again): a leftover source stack
  is spent by the next leg's first operation and reads as a wrong step size.

### Coverage

| family | status |
|---|---|
| `MaxItems` rule (default unset, clamp of a damaged save, named range) | **tested** by the unit test |
| saved per-side setting: command write, info readout | **tested** — M (`max west: 2`) |
| extractor budget per side (4 unset, 2 capped, 4 restored) | **tested** — M |
| attractor budget per side | **ported, not asserted in game** — the same read in `run_attractors` |
| the family inversion via `SELFTEST=max` | **tested** — run 50585665386's inverted leg |
| `max items in inventory` (the destination-inventory total, "Infinite" option) | **not ported** — a separate destination gate, not this operation budget |
| screen max-items buttons (the click path) | **not ported** — the command is the write path; the menu's data slots are not extended |
| oversending, routing mode, upgrade slots | **not ported** — gap 2 |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 6 frame(s), sha256 ef7075c203523bc824b393d8248675311dfd9cc6495a59fdbc4e15992187f117 (attachment-screen.png: the Extractor screen, six rows of three slots, the filter in the south row, each row `blacklist ign`), 39e107d7982eaf87f7c432cd3986c9eb887ab8f6d847fedda7da3453f31645e5 (energy-rig.png: the two LV cables and the machine extender column with its brass cap over the machine cable), cef9a704f7c6a83ad4564a51279c7e2cd66cf2bc5a9c2a4f9aa820206d98c4c5 (fluid-rig.png: the fluid pipe's water-blue channel between cauldrons, the right one holding water), de1c9697630c2438a559079425d849ca465591eb29e4173eb52da9f2c8f53e4d (max-budget.png: the T rig at 21,100,4 with its chests and the chat readout `max west: 4`), 277ff068ac3cf879788684f7036cae1fa097c0fc6d9407f86b88219ffb9d0206 (redstone-gate.png: the U rig, the chat readout `redstone east: ignored`), 9292b42b3581f04a053a5311101d73b11f0c37a9c515c365006915b0a1ddd536 (wrench-blacklisted.png: pipe 31 beside chest 32, `links west` / `blacklist east`, the wrench held), verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 11 — the max-in-inventory setting (package 0.2.11)

*Written 2026-12-20 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's next screen setting: slice 10 ported `maxItemsExtracted`, the per-operation
budget; this one is its other half, `AttachedIo.maxItemsInInventory` ("Maximum Total Number of Items
in Inventory", with an "Infinite" option): a cap on the total items the inventory a side faces may
hold, across all slots. `/moderndynamics maxinv <pos> <side> <count>` writes it (0 = Infinite; the
harness path for the screen's buttons, as `/moderndynamics max` was in slice 10) and `info` prints
it. Tier `machines` unchanged: a saved setting on the existing pipe block entity, no new block, item
or menu.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6;
no Java copied; see `FINDINGS.md`, `## Slice 11 analysis: max items in inventory`):

- `ItemAttachedIo.maxItemsInInventory` is commented "Maximum number of items in the target
  inventory. Across all slots."; its default is 0, the screen prints "Infinite" for 0 or less, and
  it is saved only when positive.
- **0.9.6 never consults it**: no extractor, attractor, path or insertion helper reads it (the only
  references are the field, the menu's data slot and the screen). The port therefore enforces the
  setting's stated meaning at insertion and records the dead field as an upstream defect.

### What the port does now

- `src/runtime.rs` — `MaxInInventory` (`INFINITE` = 0 = the default, `from_saved` (absent, 0 or
  negative is infinite), `named` (0 is Infinite, up to the saved int's maximum), `allowance(total)`
  (what is left under the cap, `u32::MAX` when infinite), `readout` ("infinite" or the number)).
- `src/lib.rs` — the pipe saves `maxinv_<side>` per side (infinite drops the key: unset and the
  Infinite option are the same saved state); `item_total` sums a handler's slots; `run_extractors`
  caps each destination's move by the destination side's allowance, and `run_attractors` caps the
  move into the attractor's own side by its allowance; `/moderndynamics maxinv` (operator level 2,
  no item cost: it is configuration) refuses a bare side by name and answers the readout; `info`
  prints `maxinv <side>: <readout>` for each attached side.

### Upstream defects fixed

- **The max-in-inventory setting is dead at 0.9.6.** The field, its save/load, the menu data slot
  and the screen buttons exist, but no transfer code reads it (grep over `src/main/java`: the only
  references are `ItemAttachedIo`, `ItemAttachedIoMenu`, `ItemAttachedIoScreen` and `MdPackets`).
  A player setting it sees no effect. The port reads it where the field's own comment says it
  belongs: at insertion into the target inventory, capping the total across all slots. A user
  notices the chest stops at the configured number instead of filling.
- A second upstream inconsistency: the load path clamps to `getMaxItemsExtractedMaximum()` (4 with
  no upgrades) while the setter clamps to `Integer.MAX_VALUE`. The port accepts any positive saved
  int (the setting means the inventory total, not the operation budget).

### Deliberate deviations (max in inventory)

| Upstream | Here | Why |
|---|---|---|
| the setting is a field of each attachment | one saved value per pipe side | the port's attachments are per-side masks |
| the screen's plus/minus buttons | `/moderndynamics maxinv` writes it; `info` prints it | the menu's data slots are server-written and not extended this slice (as in slice 10) |
| no transfer code reads it at 0.9.6 | insertion into the destination inventory honours it | the field's comment and the tooltip state the behaviour; recorded above as a fixed defect |

### Red → green

**RED**, hosted run **50589032649** on `test/github-actions-moderndynamics` (the rule as a test
before the type existed): `fmt.log` `EXIT:0`, `unit.log` `EXIT:101` with 20 errors, all the new
test's:

```
error[E0433]: cannot find type `MaxInInventory` in this scope
error: could not compile `moderndynamics` (lib test) due to 20 previous errors
EXIT:101
```

The e2e job was skipped by the `needs: ladder` gate, the red run's shape. (The first push, run
50588424609, was a formatting red only and is not the TDD red.)

**GREEN**, hosted run **50591779155** (`selftest_name=maxinv`): **36 passed**, 0 failed (was 35;
the new rule is `a_sides_max_in_inventory_setting_caps_its_insertion`), clippy `EXIT:0` with 0
warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`, the default e2e
`PASS` + `EXIT:0`, and the family inverted leg `SELFTEST=maxinv` failing with
`FAIL: SELFTEST: the max-in-inventory cap held exactly 3, so the check is alive (selftest: must fail)`
+ `EXIT:1`.

### Ladder and in-game leg for 0.2.11

Hosted: `test/github-actions-moderndynamics`, final run **50591779155** (`test-pipeline maxinv
ubuntu-24.04`; dispatched with `gh workflow run … -f selftest_name=maxinv` because
`gh-slice.sh dispatch` does not forward that input; `gh-slice.sh route moderndynamics --kind full`
printed `ROUTE_BACKEND=github`, `ROUTE_RUNNER_LABEL=ubuntu-24.04`, GH active 13/20); logs mirrored
into [`../_shared/evidence/github-actions-probes/moderndynamics/run-50591779155/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50591779155/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50589032649, `cargo test` | EXIT:101, 20 `MaxInInventory` errors (that run's `unit.log`) |
| unit tests | `cargo test` | **36 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 102,866 B `5bf05a32…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.11 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=maxinv` (inverted N) | `FAIL: SELFTEST: …` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 102,866 B, sha256
`5bf05a32dddb6bd771f6f0c4fe32243bc5b935769125007989d087a0637bcf2f`, 114 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.
Gate state at dispatch: registry `main` head `b89d9525…` carrying 0.2.10, no open GitHub PR and no
open GitLab MR for `moderndynamics`, so 0.2.11 is the next unused version; nothing was published
from this slice.

### In-game transcript (from run 50591779155's `e2e-human.log`, the N phase)

```
== N: a side's max-in-inventory setting caps what it inserts ==
  Item Pipe at 21,100,4: extractors none; attractors east; … maxinv east: infinite; …
  maxinv unset: 2 operation(s) of 4; source 0, target 8
  Item Pipe at 21,100,4: … maxinv east: 3; …
  maxinv 3: source 17, target 3
  Item Pipe at 21,100,4: … maxinv east: infinite; …
  maxinv infinite: target 3 -> 7, source 13
  shot: maxinv.png (the T rig with the max-in-inventory readout)
```

What the leg proves that a unit test cannot: the saved cap is what a real `move_resources`
insertion respects: with the setting unset the attractor moves full batches (8 items in 2
operations), at 3 the east chest stops at exactly 3 and the west keeps 17, and after the Infinite
option one more operation moves a full batch of 4 (target 3 → 7, source 17 → 13). `SELFTEST=maxinv`
inverts the cap assertion and the run ends `EXIT:1`.

### Coverage

| family | status |
|---|---|
| `MaxInInventory` rule (infinite default, saved clamp, command range, allowance) | **tested** by the unit test |
| saved per-side setting: command write, info readout | **tested** — N (`maxinv east: 3`, then `infinite`) |
| attractor insertion capped by its own side's setting | **tested** — N |
| the Infinite option moves the full batch afterwards | **tested** — N |
| extractor destination capped by the destination side's setting | **ported, not asserted in game** — the same allowance in `run_extractors` |
| the family inversion via `SELFTEST=maxinv` | **tested** — run 50591779155's inverted leg |
| screen max-in-inventory buttons (the click path) | **not ported** — the command is the write path; the menu's data slots are not extended |
| fluid insertion | **not applicable** — the setting is an item attachment's (upstream declares it on `ItemAttachedIo`) |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 7 frame(s), sha256 d4c38b7d4a62d886904e5e59acda1763a7ecc3d362f0ce813723da6ac94a2690, 63f8ff52b16e9c4573e058a900b6de32bbe6b03e164cb88243c85eceea207b70, 31dbd018371a69725db676929e59d6b751eb76ce8b2176c27850db87ce76e94d, 32625f8d8a443a245df86bab5eda18360786e0fe19f9fc150a2bec6c92f5b0cc, 21a9f9146e8c79a1c781e2cea350f49f128bf7a94b336e8d4a77ef8b1c9008f5, 7d734c42fb3ff934d7a8737565a4fad5980915b7cad72002b96ea57b02e2e83f, 8ed0cea6187474bdce2505668815fb16648a76b8594b4d018992956f13afb4dd, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 12 — the routing modes (package 0.2.12)

*Written 2026-12-20 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 3's first family: *"Routing modes other than CLOSEST (FURTHEST, RANDOM,
ROUND_ROBIN), priorities, and the stuffed-item retry path"*. The four routing modes are now
ported as a saved per-side setting; priorities and the stuffed-item retry path remain gaps.
Tier `machines` unchanged (a saved setting read by the extractor's and attractor's order, no
new block, item or menu).

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6;
no Java copied; see `FINDINGS.md`):

- `RoutingMode` is `CLOSEST`, `FURTHEST`, `RANDOM`, `ROUND_ROBIN`; an attachment saves its mode
  (`routingMode`), defaulting to `CLOSEST`, and `getRoutingMode()` answers `CLOSEST` unless the
  advanced-behaviour upgrade is installed.
- `ItemHost.rearrangePaths`: `CLOSEST` keeps the nearest-first path order, `FURTHEST` reverses
  it, `RANDOM` shuffles it, and `ROUND_ROBIN` rotates it by `getRoundRobinIndex(path.size())`
  (the saved index modulo the path count). The extractor and the attractor both rearrange.
- `ItemAttachedIo.incrementRoundRobin` advances the saved index by the paths walked, only in
  `ROUND_ROBIN` mode and only after a successful move.

### What the port does now

- `src/runtime.rs` — `RoutingMode` (`ALL`, `name`, `named`, default `CLOSEST`), `route_order`
  (the nearest-first list reversed, shuffled or rotated by the cursor; a one-path list is left
  alone, as upstream returns early), `advance_cursor` (only `ROUND_ROBIN` moves it),
  `route_seed` (game time mixed with the pipe and the side) and `shuffled` (a deterministic
  Fisher-Yates over an xorshift stream, so the pure runtime's random mode is testable).
- `src/lib.rs` — the pipe saves one mode per side as `route_<side>` (default closest) and the
  round-robin cursor as `route_index_<side>` (dropped at 0, as upstream saves it only when not
  0); `run_extractors` and `run_attractors` apply the side's mode to their demoted nearest-first
  order and advance the cursor by the paths walked when the operation moved something;
  `/moderndynamics route <pos> <side> <mode>` writes it (operator level 2, no item cost: it is
  configuration, the harness path for what the screen's routing cycle button sets) and
  `/moderndynamics info` prints `route <side>: <mode>` for each attached side.
- Content: none. No new block, item, texture or data file; the screen's routing cycle button
  is a recorded gap.

### Deliberate deviations (routing)

| Upstream | Here | Why |
|---|---|---|
| the mode is a field of each attachment, and non-`CLOSEST` modes need the advanced-behaviour upgrade | one saved mode per pipe side, honoured as configured | the upgrade system is not ported; the mode is an explicit setting |
| `RANDOM` shuffles with an unseeded random | a deterministic shuffle seeded from game time, pipe position and side | the runtime is pure and unit-tested; the order is a shuffle either way |
| the `roundRobinIndex` lives in the attachment's config tag | saved per side as `route_index_<side>` in the pipe's compound | the port's attachments are per-side masks |
| the routing cycle button on the attachment screen | `/moderndynamics route` writes it; `info` prints it | the menu's data slots are not extended this slice |

### Upstream defects fixed

None: the routing at 0.9.6 is self-consistent, so the port reproduces it with the deviations above.

### Red → green

**RED**, hosted run **50596648647** on `test/github-actions-moderndynamics` (the delivered
sources plus only the new tests): `fmt.log` `EXIT:0`; `unit.log` `EXIT:101` with
`error[E0433]: cannot find type 'RoutingMode' in this scope` and
`error[E0425]: cannot find function 'route_order' in this scope` from exactly the new tests;
the e2e job was skipped by the `needs: ladder` gate, the red run's shape.

Two intermediate reds are recorded honestly and are **not** the TDD red: run **50597855790**
failed `cargo fmt --check` only (the import list's wrap and one if-else's width), and run
**50599993866** failed clippy only (`function 'saved_routing' is never used`, a helper the
implementation does not need).

**GREEN**, hosted run **50602929896** (`selftest_name=route`): **38 passed**, 0 failed (was 36;
the two new rules are `a_routing_mode_reorders_one_operations_destinations` and
`a_round_robin_cursor_advances_only_under_round_robin`), clippy `EXIT:0` with 0 warnings, the
package built twice byte-identically (`BUILD_CMP=identical`), `check`/`fits` `EXIT:0`, the
default e2e `PASS` + `EXIT:0`, and the family inverted leg `SELFTEST=route` failing with
`FAIL: SELFTEST: the furthest operation filled the far chest, so the check is alive (selftest: must fail)`
+ `EXIT:1`. An earlier green run **50600471210** carried the same code but a stale
`LICENSE-NOTICE.md` from the author repo's `main` (the `prepare` subset does not copy it):
`verify-sdk-package` flagged the mismatch, the port's current notice was committed to the test
branch (`22c71bc`, `[skip ci]`) and the pipeline re-ran, so **50602929896 is the recorded run**.

### Ladder and in-game leg for 0.2.12

Hosted: `test/github-actions-moderndynamics`, final run **50602929896**
(`test-pipeline route ubuntu-24.04`, `workflow_dispatch` with `-f selftest_name=route` on
GitHub-hosted `ubuntu-24.04`; `gh-slice.sh route moderndynamics --kind full` printed
`ROUTE_BACKEND=github`, `ROUTE_RUNNER_LABEL=ubuntu-24.04`, `GH_ACTIVE_JOBS=15`,
`GH_CONCURRENT_LIMIT=20`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50602929896/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50602929896/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50596648647, `cargo test` | EXIT:101, `RoutingMode`/`route_order` errors (that run's `unit.log`) |
| unit tests | `cargo test` | **38 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 106,030 B `4686933d…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.12 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=route` (inverted V) | `FAIL: SELFTEST: …` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 106,030 B, sha256
`4686933df2ef985cb0bfda73ac2d26d765e4f3be6ed067f67bde062c37ee9ac3`, 114 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.
Gate state at dispatch: registry `main` head `1ea30549…` carrying 0.2.11, no open GitHub PR for
`submit/moderndynamics-*`, so 0.2.12 is the next unused version; nothing was published from this slice.

### In-game transcript (from run 50602929896's `e2e-human.log`, the V phase)

```
== V: a side's routing mode reorders its destinations ==
  closest: source 0, near 4, far 0
  furthest: source 0, near 4, far 4
  round robin: near 8, far 8
  shot: routing.png (the T rig with the routing readout)
```

What the leg proves that a unit test cannot: the saved per-side mode is what a real
`move_resources` order follows. On one T rig (source chest 20, extractor west on pipe 21, a near
chest on pipe 21's north side, pipe 22, far chest 23), the default `CLOSEST` operation fills the
near chest and leaves the far one empty; after `/moderndynamics route … furthest` the next batch
fills the far chest while the near one keeps its 4; and after `round_robin` the saved cursor
makes two operations alternate, ending near 8 / far 8 (a cursor that never advanced would read
near 12 / far 4). `SELFTEST=route` inverts the furthest assertion and the run ends `EXIT:1`.

### Harness lessons (measured this slice)

- A per-operation order is asserted by draining an exact batch: 4 items in the source means one
  operation empties it, so the destination's count is that operation's order, not a race.
- The round-robin leg needs a count that is a multiple of the batch (8 → two operations) so the
  alternation is what the two destination totals show.

### Coverage

| family | status |
|---|---|
| `RoutingMode` rule (default, words round-trip, reverse/shuffle/rotate) | **tested** by the unit test |
| round-robin cursor rule (advances only in that mode) and the random seed | **tested** by the unit test |
| saved per-side mode: command write, info readout | **tested** — V (`route west: furthest`, `route west: round_robin`) |
| extractor destination order under CLOSEST and FURTHEST | **tested** — V (near 4/far 0, then near 4/far 4) |
| round-robin alternation through the saved cursor | **tested** — V (near 8, far 8) |
| the family inversion via `SELFTEST=route` | **tested** — run 50602929896's inverted leg |
| attractor source order under a routing mode | **ported, not asserted in game** — the same `route_order` call in `run_attractors` |
| RANDOM mode in game | **not asserted in game** — covered by the unit test only |
| priorities | **retracted** — no attachment priority exists upstream (measured 2026-12-20; `ports/_shared/evidence/moderndynamics-priority-audit/audit-priority.txt`) |
| stuffed-item retry path | **not ported** — gap 3 remainder (a refused batch is retried from the source) |
| screen routing cycle button | **not ported** — the command is the write path; the menu's data slots are not extended |
| fluid routing | **not applicable** — upstream's `RoutingMode` is an item attachment's |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 8 frame(s), sha256 c8159ef6dd519cd40168d3079e08e53a03b212500ec77a12e4543f8c72f1d9fe, 73453a7b77df3aa1a2e2211ef90afcb0db83379237daac4fdecd0801507e4211, 448ff86069ecd8d456049d4591be1f7982cc142b1742bd18fa72fa78e42e0c72, f619f61c6014d82be11e76eac07ffdfa6444f593cacb654848dfb4fe09b546e3, c4dc9c609b592e002269ca75200ce509b0b1f3db6222367438114237dae383cc, 2ab15885fec5942f52683add8679f9dd29424e88f670c2efbc1d34f0f11fb867, 3e33243a2e36d85bd9ced6f2e814add0abba44b5d32cd0566f22abcbd3f7b12d, 2327658de0a6cbc77bfaa2828663bc41374a9c4cf9e8ff198cf41463f0edfadc, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 13 — the stuffed-item retry path (package 0.2.13)

*Written 2026-12-20 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 3's remainder: *"… and the stuffed-item retry path"*. A saved per-side buffer on
the pipe block entity keeps what an operation pulled out but could not insert, and the next
operation retries it before taking anything new (upstream `ItemAttachedIo.stuffedItems` /
`moveStuffedToStorage`). Tier `machines` unchanged (a saved buffer on the existing pipe block
entity, retried by the extractor's and attractor's operation; no new block, item or menu). The
pin's `block_entity_tick` may change its own saved compound, which is what makes the buffer
persist.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `646d07b892351e313a3c2caa83bf6e4fecf1eb40` (one commit
past the 0.9.6 tag; no Java copied; see `FINDINGS.md`, `## Slice 13 analysis: the stuffed-item
retry path`):

- `stuffedItems` is a `LinkedHashMap<ItemResource, Integer>` on the IO attachment, saved in its
  config tag (`stuffed`, entries `{r, a}`) only while non-empty, merged with every refused
  insertion at the path end.
- The attachment's next operation first moves the buffer back into the network (extractor) or
  into its adjacent inventory (attractor), up to `maxItemsExtracted`, and starts nothing new
  while anything remains.
- The buffer drops with the attachment.

### What the port does now

- `src/runtime.rs` — `Stuffed` (ordered entries, `from_saved` with damaged-entry clamping and
  repeat merging, `merge`, `take`, `total`, `readout`).
- `src/lib.rs` — the pipe saves `stuffed_<side>` (ids) and `stuffed_<side>_counts` (counts);
  `read_stuffed`/`write_stuffed`; `extract_into_stuffed` (what left a source) and `flush_stuffed`
  (the retry under the same filter/redstone/max-inventory/round-robin targets). An operation
  retries a non-empty buffer only; otherwise it runs the batch move and, when the whole batch
  was refused while a destination would accept the item by its filter and has room under its
  cap, keeps the batch in the buffer instead of the source. `info` prints `stuffed <side>: …`
  while non-empty; a wrench removal or `/moderndynamics detach` hands the buffer back to the
  player.

### Deliberate deviations (stuffed)

| Upstream | Here | Why |
|---|---|---|
| the buffer lives on the attachment at the path end | one buffer per pipe side, on the operating attachment | the port's attachments are per-side masks; the retry is the same observable |
| a leftover is stuffed at any IO end, sent back with no attachment | the buffer takes a whole refused batch only when a destination accepts the item by filter and has room under its cap; a filter or cap refusal stays in the source | keeps slices 5/8/10/11's proven refusals (filter, redstone, max-in-inventory) unchanged |
| the stuffed resource keeps its components | id + count only | the saved lists are strings and ints; a retried item loses a component patch (recorded) |
| the buffer drops with the attachment / pipe | the player gets it on a wrench removal or detach; a broken pipe loses it | `getDrops` is a gap; recorded |

### Red → green

**RED**, hosted run **50607042848** on `test/github-actions-moderndynamics` (the delivered sources
plus only the new unit test and the harness phase): `fmt.log EXIT:0`; `unit.log` `EXIT:101` with
eight `error[E0433]: cannot find type Stuffed in this scope`; the e2e job skipped by the
`needs: ladder` gate, the red run's shape.

Intermediate reds, recorded honestly and **not** the TDD red: run **50608482970** failed
`cargo fmt --check` only (four diffs), and run **50609283386** failed the new unit test
(`left: Stuffed { entries: [("minecraft:sand", 2)] } right: … 1`, a test bug: `zip` stops at the
shorter list), both fixed and re-pushed.

**GREEN**, hosted run **50612214886** (`selftest_name=stuffed`): **39 passed**, 0 failed (was 38;
the new rule is `a_stuffed_buffer_waits_in_order_and_a_retry_empties_it`), clippy `EXIT:0` with 0
warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`, the default e2e
`PASS` + `EXIT:0`, and the family inverted leg `SELFTEST=stuffed` failing with
`FAIL: SELFTEST: the stuffed buffer emptied into the freed chest, so the check is alive (selftest: must fail)` + `EXIT:1`.
 An earlier green, **50610029318**, carried the same code but the branch's stale
`LICENSE-NOTICE.md`; `verify-sdk-package` flagged it, the port's current notice was pushed to
the branch (`7fabd3c`, `[skip ci]`) and the pipeline re-ran, so 50612214886 is the recorded
run.
### Ladder and in-game leg for 0.2.13

Hosted: `test/github-actions-moderndynamics`, final run **50612214886** (`test-pipeline stuffed
ubuntu-24.04`, `workflow_dispatch` with `-f selftest_name=stuffed` on GitHub-hosted
`ubuntu-24.04`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50612214886/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50612214886/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50607042848, `cargo test` | EXIT:101, eight `Stuffed` errors |
| unit tests | `cargo test` | **39 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 110,060 B `6f5d7c01…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.13 (native-mod, … for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=stuffed` (inverted D) | `FAIL: SELFTEST: …` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 110,060 B, sha256
`6f5d7c01ecaa0ffa2bd0d9ca78972dd2129e9421f755278a19d32a3665a6d4ff`, 114 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics`
1/1. Gate state at dispatch: registry `main` head `1235edc0e8eee48d2ae4dda6b65444d9278a9ec3`
carrying 0.2.12, no open PR/MR for `moderndynamics`, so 0.2.13 is the next unused version; nothing
was published from this slice.

### In-game transcript (from run 50612214886's `e2e-human.log`, the D phase)

```
== D: a refused batch waits in the pipe and retries into a freed slot ==
  Item Pipe at 25,100,0: extractors west; attractors none; inhibitors none; filter west: none; redstone west: ignored; max west: 4; maxinv west: infinite; route west: closest; stuffed west: 4 stone; blacklist none; 4 items every 40 ticks
  Item Pipe at 25,100,0: links west,east
  source: 0, target stone: 0, target dirt: 1728
  after freeing a slot: target stone 4
  Item Pipe at 25,100,0: extractors west; attractors none; inhibitors none; filter west: none; redstone west: ignored; max west: 4; maxinv west: infinite; route west: closest; blacklist none; 4 items every 40 ticks
  Item Pipe at 25,100,0: links west,east
```

What the leg proves that a unit test cannot: the saved buffer holds a real refused batch (the
source is empty, the target full chest took nothing, and `info` reads the four stone), and the
next operation after one slot is freed empties it into the chest (target stone 4) and drops the
readout line. `SELFTEST=stuffed` inverts the "buffer emptied" assertion and the run ends `EXIT:1`.

### Coverage

| family | status |
|---|---|
| `Stuffed` rule (merge order, take, readout, saved clamp) | **tested** by the unit test |
| saved per-side buffer: extractor keeps a refused batch, `info` readout, retry into a freed slot | **tested** — D |
| the family inversion via `SELFTEST=stuffed` | **tested** — run 50612214886's inverted leg |
| attractor stuffed retry | **ported, not asserted in game** — the same buffer in `run_attractors` |
| buffer refund on a wrench removal / detach | **ported, not asserted in game** |
| buffer drops on a broken pipe; components kept | **not ported** — recorded deviations |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 8 frame(s), sha256 190b776aa70bade12051171760226dba863381e7d3929043ba865cc056d76782, 4356a33f1a4ba937113ff86e03a2d6306961d2d9e5394702f654143416aad76f, 79b1a2e78b0892c2c5e6fe3286e298bd80c900054633d909c5c53c8736f1fbf8, bab319436899097aa6164056e168ab35bc55bf759ccbfb2e4d8f066e8f674105, 75c02c9fdf4264c985c348d12d678f64ffba0c00fd0ce86c44f0ef15ea5b7fef, 0bfe9ac427b116a691b93c3642973d3c0b53937fcfac2583650402a609854cd2, 31ed1f0a57088df1c73267f0dd9ed268a399fb750919fb10f41834c929c1ce58, 30ba3668029a47055c529dce841b7490f3ec9c03ba2eced071f1d6615bff9680, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 14 top-up audit (2026-12-20) — the "priorities" family re-derived: no attachment priority exists upstream, package 0.2.13 unchanged

*Written at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110. Audit only: no product
byte changed, so the delivered **0.2.13** stays (`moderndynamics.hmod` 110,060 B, sha256
`6f5d7c01ecaa0ffa2bd0d9ca78972dd2129e9421f755278a19d32a3665a6d4ff`).*

**The slice.** Slice 13's `## Next slice` named gap 3's last item, *"priorities"*, as a saved
per-side priority on the pipe block entity, written by a `/moderndynamics priority` command
("the screen's priority buttons' harness path") and "sorted by their attachment priority before
`rearrangePaths`'s mode" upstream. Re-derived from the artefact before any code was written:
**Modern Dynamics has no attachment priority setting**, so the family is retracted instead of
ported.

**Reproducible evidence:** `ports/_shared/evidence/moderndynamics-priority-audit/audit-priority.sh`
→ `audit-priority.txt` (read-only greps over the upstream source `Technici4n/Modern-Dynamics`,
pack version tag **0.9.6** `e8e40f02966406acca712fbd36ee847f70bd528e` and head **26.3.1**
`646d07b892351e313a3c2caa83bf6e4fecf1eb40`; the analysis clone is deleted after the findings,
per AGENTS.md). **`AUDIT_EXIT=0`**, with:

- every `priorit` hit at 0.9.6 (10) and at head (10) is event priority
  (`EventPriority`), narration priority, capability-registration order
  (`registerLowPriorityCapabilities`), or `ItemPathCache`'s distance-sorted `PriorityQueue`;
  **0 attachment-priority hits** after that noise is removed;
- `rearrangePaths` switches only on `io.getRoutingMode()` (`CLOSEST`, `FURTHEST`, `RANDOM`,
  `ROUND_ROBIN`) — the list it reorders is `computePaths`'s nearest-first distance order with
  +1000 per inhibitor edge, which the port already reproduces with `destination_order` and
  `demote`;
- an item attachment's complete saved settings are `filterDamage`, `filterNbt`, `filterMod`,
  `filterSimilar`, `routingMode`, `oversendingMode`, `maxItemsExtracted`, `maxItemsInInventory`,
  `stuffed` and `roundRobinIndex` — none is a priority;
- the attachment screen's cycle buttons are `FILTER_INVERSION`, `FILTER_NBT`, `ROUTING_MODE`
  and `OVERSENDING_MODE` — no priority button;
- the carried 0.9.6 jar has **0** lang keys naming priority and **0** priority item models.

**Verdict:** `blocked(no-attachment-priority-upstream)`. Adding a per-side priority number and a
`/moderndynamics priority` command would be a new mechanic the mod does not have, which the
campaign forbids (AGENTS.md, upstream-defect rule: no invented mechanics). No version was spent;
0.2.14 stays unused. The only priority-like mechanism upstream is the inhibitor's +1000 path
weight, already ported at endpoint level as `demote` (slice 5/9).

**Gate state (2026-12-20).** `licence-gate.py` exit 0 (`LGPL-3.0-only status=ported ->
dispatchable`); `dispatch-gate.py` exit 0 (`OURS on main … publish an Update, never an Add`).
Registry `main` head `fc2c6254c66dea5bf4a81b976a8fe22906894ce6`; `mods/moderndynamics.toml`
carries **0.2.13** (2026-12-20, sha `6f5d7c01…`), owners `["AdLf0208"]`; **no open PR** for
`submit/moderndynamics-*`. Nothing was published or PR'd from this slice.

**Package facts (unchanged).** 0.2.13, 114 entries, no `Cargo.lock`; `verify-sdk-package.py
moderndynamics` **1/1** from hosted run **50612214886** (deployed sha
`6f5d7c01ecaa…` matches the manifest, `CHECK_EXIT=0`, `FITS_EXIT=0`, 39 tests, 0 clippy
warnings). No new run was dispatched for a byte-identical audit.

### Coverage

| family | status |
|---|---|
| attachment priority setting | **not an upstream feature** — retracted 2026-12-20 (`audit-priority.txt`: 0 hits, no saved setting, no button, no lang key) |
| inhibitor path weighting (the only priority-like mechanism) | **tested** — slice 5/9's `demote` unit rule and in-game inhibitor leg |
| routing modes | **tested** — slice 12 (unit + V phase) |
| stuffed-item retry | **tested** — slice 13 (unit + D phase) |
| oversending mode | **not ported** — gap 2's remainder (upstream saves/shows it but never reads it in the transfer path, measured 2026-12-20) |
| upgrade data (speed, count, frequency) | **not ported** — gap 2 |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: headless (blocked(no-attachment-priority-upstream): no in-game leg ran, evidence-only audit with no product byte changed), no frames, no visual claim

CI: backend=none (no CI dispatch: evidence-only blocked slice, no code change, no hosted run; the standing run 50612214886 still covers 0.2.13); single backend: no other backend tried

## Slice 15 — waterlogging (package 0.2.14)

*Written 2026-12-20 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 4's item *"waterlogging"*: a pipe placed into water keeps the water inside it
and gives it back when broken, as upstream's `PipeBlock extends MdBlock implements EntityBlock,
SimpleWaterloggedBlock` does. Tier `machines` unchanged (a declared state property and one
placement/shape rule on the existing pipe blocks; no new block, item, menu or block entity).

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6;
no Java copied; see `FINDINGS.md`, `## Slice 1 mapping`, which recorded the waterlogged property):

- `PipeBlock` declares `WATERLOGGED = BlockStateProperties.WATERLOGGED`, default **false**, and
  every pipe is a `PipeBlock` (the item pipe, the fluid pipe and the five energy cables); the
  machine extender is not.
- `getStateForPlacement`: `defaultBlockState().setValue(WATERLOGGED, fluidState.getType() == Fluids.WATER)`
  - the fluid at the position the block would go in, compared by type.
- `getFluidState`: the water source when waterlogged, else `super.getFluidState(state)`.
- `updateShape`: when waterlogged, `level.scheduleTick(currentPos, Fluids.WATER,
  Fluids.WATER.getTickDelay(level))`, then `super.updateShape`.

### What the port does now

- Content: a `waterlogged` boolean declared in `state_properties` of the seven pipe blocks
  (`item_pipe`, `fluid_pipe`, the five cables); the machine extender keeps its `top` only.
  The blockstate multiparts are unchanged (they condition on the six connection properties).
- `src/runtime.rs` - `WATER_TICK_DELAY` (5, vanilla `Fluids.WATER.getTickDelay`),
  `PlacementFluid { None, Water, Other }`, `placement_waterlogged` (upstream's type comparison)
  and `water_tick` (the delay a waterlogged state schedules, none for a dry one).
- `src/lib.rs` - the `Pipe` and `Cable` `BlockPart`s implement `state_for_placement` (reads the
  fluid at the position; a block part is given no fluid keys, so the level's own water block
  state names the key compared with `Fluids.WATER`'s type) and `update_shape` (schedules the
  water tick for a waterlogged state and keeps the state).
- `getFluidState` needs no code: the engine reads a declared `waterlogged` property as a water
  source, which is also why the removal writes the water back.

### Deliberate deviations (waterlogging)

| Upstream | Here | Why |
|---|---|---|
| `fluidState.getType() == Fluids.WATER` | the fluid key compared with the level's `minecraft:water` block state's key | a `BlockPart` gets `LevelHost`, which exposes no fluid-key lookup; the comparison is the same one (flowing water is its own key) |
| bucket pickup of the water inside a `SimpleWaterloggedBlock` | not ported (bucket *placement* works through the declared property) | the engine's pickup path asks the block's `SimpleWaterloggedBlock` interface, which a content block of the stone template does not implement; recorded gap |
| the client copy shows the restored water | the server restores it; the client copy of the broken mod block kept air (measured) | not mod code; the vanilla slab differential in the same run shows water on the client, so it is an engine client-copy observation, recorded |

### Red → green

**RED**, hosted run **50618650855** on `test/github-actions-moderndynamics` (the delivered sources
plus only the new unit test): `fmt.log EXIT:0`; `unit.log` `EXIT:101` with exactly the new test's
missing symbols - `error[E0425]: cannot find value WATER_TICK_DELAY in this scope` (twice),
`error[E0433]: cannot find type PlacementFluid in this scope` (three times),
`error[E0425]: cannot find function placement_waterlogged in this scope` (three times) and
`error[E0425]: cannot find function water_tick in this scope` (twice), 10 errors:
`could not compile moderndynamics (lib test)`. The e2e job was skipped by the `needs: ladder`
gate, the red run's shape.

Intermediate runs, recorded honestly and **not** the TDD red: **50620156976** failed
`cargo fmt --check` only (three diffs), fixed and re-pushed; **50620890798** (ladder green,
package deployed) and **50625810643** failed the new Y phase's client-copy assertion (the server
had restored the water, the client copy read air - the fixation above); **50627204247** failed
the pre-existing N phase (`the target holds 11, not 7`), whose absolute counts assumed exactly
one operation between reads on a loaded runner - the deterministic step check stays and the
absolute counts are printed, not asserted.

**GREEN**, hosted run **50633890521** (`selftest_name=waterlogged`): **40 passed**, 0 failed
(was 39; the new rule is `a_pipe_placed_in_water_is_waterlogged_and_schedules_the_water_tick`),
clippy `EXIT:0` with 0 warnings, the package built twice byte-identically (`BUILD_CMP=identical`),
`check`/`fits` `EXIT:0`, the default e2e `PASS` + `EXIT:0`, and the family inverted leg
`SELFTEST=waterlogged` failing with
`FAIL: SELFTEST: the pipe placed into water is waterlogged, so the check is alive (selftest: must fail)`
+ `EXIT:1`.

### Ladder and in-game leg for 0.2.14

Hosted: `test/github-actions-moderndynamics`, final run **50633890521** on GitHub-hosted
`ubuntu-24.04` (the workflow was dispatched with `-f selftest_name=waterlogged`; the slice's
earlier `gh-slice.sh dispatch` runs printed `ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50633890521/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50633890521/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50618650855, `cargo test` | EXIT:101, 10 errors from the new test |
| unit tests | `cargo test` | **40 passed**, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 112,471 B `a18b8e6c…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.14 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=waterlogged` (inverted Y) | `FAIL: SELFTEST: … (selftest: must fail)` + `EXIT:1` (`e2e-selftest.log`) |

Delivered package: **`moderndynamics.hmod` 112,471 B, sha256
`a18b8e6ca5c00c5e9d97bd9c5b93ba2d5fab3535ddc3e2550b2c8545a8b11004`, 114 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`); `verify-sdk-package.py moderndynamics` 1/1.
The branch also carries the port's current `LICENSE-NOTICE.md` (one commit, `443cca3`, `[skip ci]`):
`prepare` does not copy it and the author repo's `main` had an older one, so the first green package
embeds the stale notice and `verify-sdk-package` refused it (`package matches the tree differs:
LICENSE-NOTICE.md`); the final run 50633890521 rebuilt it from the corrected branch.
Gate state at dispatch: the GitHub registry `main` head `0775d207eae48c822c8f47a46be36b5a69defc8b`
carries **0.2.13** (`owners ["AdLf0208"]`), no open PR for `submit/moderndynamics-*`; the GitLab
mirror (`project 89912220`, main `cdb26197`) still lists only 0.2.1/0.2.2, so the GitHub registry
was the one read. Nothing was published or PR'd from this slice; 0.2.14 is the next unused version.

### In-game transcript (from run 50633890521's `e2e-human.log`, the Y phases)

```
== Y: a pipe placed into water is waterlogged and keeps working ==
  pipe placed in water: moderndynamics:item_pipe[down=false,east=true,north=false,south=false,up=false,waterlogged=true,west=true]
  Item Pipe at 30,100,4: extractors west; attractors none; inhibitors none; filter west: none; redstone west: ignored; max west: 4; maxinv west: infinite; route west: closest; blacklist none; 4 items every 40 ticks
  Item Pipe at 30,100,4: links west,east
  waterlogged transfer: source 0, target 4
  shot: waterlogged-pipe.png (the pipe standing in water between its chests)
  before the break: moderndynamics:item_pipe[down=false,east=true,north=false,south=false,up=false,waterlogged=true,west=true]
  {"block":"minecraft:air","block_before":"moderndynamics:item_pipe[down=false,east=true,north=false,south=false,up=false,waterlogged=true,west=true]","drops":{}}
  at 30,100,4: minecraft:air
  server water: 1, client: minecraft:air; beside it: minecraft:air, minecraft:air, above: minecraft:air
== Y3: a vanilla waterlogged slab broken beside it (the differential) ==
  {"block":"minecraft:water[level=0]","block_before":"minecraft:oak_slab[type=bottom,waterlogged=true]"}
  slab after the break: server water 1, client minecraft:water
== Y2: the same placement on dry air is not waterlogged (differential) ==
  pipe placed on dry air: moderndynamics:item_pipe[down=false,east=false,north=false,south=false,up=false,waterlogged=false,west=false]
```

What the leg proves that a unit test cannot: a pipe placed into a real water source takes
`waterlogged=true` through vanilla's placement (the fluid is kept, not destroyed), it still
connects (`links west,east`) and still moves a batch (source 0, target 4), and the break restores
the water source on the server (`/execute if block 30 100 4 minecraft:water` answered), while the
same placement on dry air is `waterlogged=false`. The client copy of the broken mod block stayed
air while the vanilla slab's became water in the same run: that is the recorded deviation, and the
server predicate is the authoritative assertion. `SELFTEST=waterlogged` inverts the
`waterlogged=true` assertion and the run ends `EXIT:1`.

### Harness lessons (measured this slice)

- **`ctl place` places into a water source**: water is replaceable and the agent's block ray
  ignores fluids, so the tool clicks the solid floor below and the placement context's position is
  the water block - exactly vanilla's `getStateForPlacement` path.
- **A break's reply is read ~20 ticks after the removal**: the reply's `block` is a later read,
  not the removal's result. The server's `/execute if block` predicate is the authoritative check;
  the client copy is a separate observation.
- **The client copy of a broken waterlogged mod block keeps air** while the server has the water;
  a vanilla waterlogged slab broken the same way shows water on the client. Recorded, not
  asserted away (the block's `SimpleWaterloggedBlock` interface is the engine's for vanilla
  classes; a content block declares the property only).
- **Absolute inventory counts race the running machine**: the N phase assumed exactly one
  operation between two reads; on a loaded runner two had run. The first-step batch size is the
  deterministic assertion and stays; the absolute counts are printed now.

### Coverage

| family | status |
|---|---|
| `waterlogged` property: placement into water sets it, dry placement clears it | **tested** - Y, Y2 |
| `getFluidState`: a waterlogged state is a water source (the break restores it, server) | **tested** - Y (`server water: 1`) |
| `updateShape`'s water tick for a waterlogged state | **ported** - the part schedules it; no separate in-game observable |
| the pipe still connects and transfers while waterlogged | **tested** - Y (`links west,east`; source 0, target 4) |
| the family inversion via `SELFTEST=waterlogged` | **tested** - run 50633890521's inverted leg |
| client copy of the restored water | **deviation measured** - the client keeps air for the mod block; the vanilla slab differential shows water |
| bucket pickup of the pipe's water | **not ported** - the engine's pickup asks the `SimpleWaterloggedBlock` interface, which the stone-template content block does not implement |
| waterlogged cables (the same part rule on `Cable`) | **ported, not asserted in game** - Y proves the item pipe |
| per-type arm textures, item travel, pickup/clone (the rest of gap 4) | **not ported** - gap 4 |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 9 frame(s), sha256 7a29af7b5918e83f7d084a28074608cad06dbe63f6daf7fa67fc92d7e56c90c4, 150c9610f8dfb870f30c9628228488b3bb3573f3af2984cf17f2a8fcb76de33c, 421ff3d8de10d2a9963ec58e13cf475b0e80667fd45c6243b3f47c6608fdf5bb, 3a4692849a7bc7ea354d3875e9c9369a0bb2aa37c284b91ba707b5a94f66e7eb, 47729ad578ccfd0085ee19727e071dcfe1395aa7aaa348353c0d3016e74186e7, 6ba9d0844fb090ba4bfb6f942f57126ce65666a7595031b4a6611adda8c4b008, f3069fee0d8badebcf65fc15a44ef5a75a557cba8312306338599dd5c77895ee, 6976cc8f05952ef8992f6ef13d623a951f7aa11a490f9a5f695e2dcb9a2b7174, 47972ff1107b98bd773aa560b9e506f9e91b01dd5d82f81675cd7f3fd0b1ef73, verdict recorded, PNGs deleted

CI: backend=github (run 50633890521 on GitHub-hosted ubuntu-24.04, manually dispatched with -f selftest_name=waterlogged so the family inversion runs; the slice's gh-slice dispatches printed ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 16 — the attachment upgrade data (package 0.2.15)

*Written 2026-12-21 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's remainder, *"the attachment upgrade data (item/fluid speed, count,
frequency)"*: the four upgrade stacks an attachment holds per side, the data-driven upgrade types
(upstream `AttachmentUpgradesLoader` over `UpgradeType`) and the rates they set - the operation
delay (`OPERATION_TICK_DELAY`), the batch (`ITEMS_PER_OPERATION`) and the fluid rate
(`FLUID_PER_TICK`) - for the item and the fluid pipe. Tier `machines` unchanged: a saved per-side
list on the existing pipe block entity and the arithmetic the port already had.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6;
no Java copied, no jar decompiled): `attachment/upgrade/{AttachmentUpgradesLoader,UpgradeType,
UpgradeTypeBuilder,LoadedUpgrades}.java`, `attachment/attached/{AttachedIo,ItemAttachedIo,
FluidAttachedIo,UpgradeContainer}.java`, `network/item/ItemHost.java`, `network/fluid/{FluidHost,
FluidCache}.java`, `gui/menu/{AttachedIoMenu,UpgradeSlot,UpgradePanel,ConfigSlot}.java`,
`data/AttachmentUpgradesProvider.java` and `Constants.java`.

- `AttachedIo.UPGRADE_SLOTS = 4`; each slot is one item stack, an item appears in one slot only
  (`UpgradeContainer.mayPlaceUpgrade`), and only an item whose `UpgradeType.slotLimit > 0` may sit
  in one.
- The upgrade types are data: `data/moderndynamics/attachment_upgrades/**/*.json`, keyed by
  `item`, filtered by NeoForge `mod_loaded` conditions, with the fields `slotLimit` (default 1),
  `enableAdvancedBehavior`, `addFilterSlots`, `addItemCount`, `addItemSpeed`,
  `addItemTransferFrequency`, `addFluidTransfer` and `multiplyFluidTransfer` (all default 0).
- `UpgradeContainer.reduce` sums `stackCount × value` over the slots, and the rates are
  `itemsPerOperation = clamp(4 + addItemCount, 1, MAX)`,
  `itemOperationTickDelay = clamp(40 / (1 + addItemTransferFrequency), 1, 200)`,
  `itemSpeedupFactor = clamp(1 + addItemSpeed, 0.25, 20)`,
  `fluidMaxIo = clamp((1+add) × (1+multiply), 1, 1_000_000) × BASE_IO`,
  `filterSize = clamp(3 + addFilterSlots, 0, 15)`; the advanced flag gates the NBT filter,
  the routing mode and oversending, and `maxItemsExtracted` is capped by `getItemsPerOperation()`.

### What the port does now

- `src/runtime.rs` - `UPGRADE_SLOTS`, `MAX_FILTER`, `UpgradeType` (one upgrade's effects, the
  default being upstream's dummy: no effect and no slot), `Upgrades` (the saved slots with
  upstream's one-stack-per-item and slot-limit rules), `UpgradeTotals` (the rate formulas with
  upstream's clamps), `upgrade_resource_path` (the data file an item's type comes from),
  `is_operation_tick_with` (a side's own delay), `grant_credit_with` (a side's own fluid rate) and
  `MaxItems` with its ceiling parameter (`budget(ceiling)`: an unset setting follows the side's
  upgrades).
- `src/lib.rs` - each side's upgrade stacks are saved as `upgrade_<side>` +
  `upgrade_<side>_counts` (the `stuffed_<side>` shape); `upgrade_type` reads the item's JSON from
  the pack (`Host::resource(PackType::ServerData, …)` + `mod_api::serde_json`, so a pack can
  retune or add an upgrade); the extractor's and attractor's operation checks the side's own
  delay and spends the side's ceiling budget; the fluid credits bank the side's rate;
  `/moderndynamics info` prints every attached side's upgrades (and an upgraded side's rate);
  `/moderndynamics max` takes its ceiling from the side's upgrades; `/moderndynamics upgrade
  <pos> <side> <item> [count]` and `upgrade clear <pos> <side>` are the harness write path.
- Content: `data/moderndynamics/attachment_upgrades/` - the jar's 32 entries rewritten from
  their semantics by `tools/assemble_content.py` (the foreign entries' `neoforge:conditions`
  dropped: the port reads an entry only when its item exists, which is what the condition
  means). No new textures: every upgrade item is a vanilla item, so its art is the game's.

### Deliberate deviations (upgrades)

| Upstream | Here | Why |
|---|---|---|
| upgrade stacks live on each attachment (`UpgradeContainer`) | saved per pipe side in the pipe's compound (`upgrade_<side>`) | the port's attachments are per-side masks on one block entity |
| each attachment ticks on its own `lastOperationTick` | the side's delay is checked against the pipe-position phase | the pin reverts block-entity writes made from a tick; the delay itself is the side's |
| the screen's upgrade panel takes the stacks | `/moderndynamics upgrade` writes them | the screen's upgrade panel is not ported; the port has used the command path for every screen-backed setting |
| `neoforge:conditions` filter the data | ignored; an entry applies when its item exists | Horizon has no mod-loaded condition, and an item exists only with its mod |
| `filterSize` grows the filter list | computed in runtime, not applied | the screen's three slots per side are fixed; recorded gap |
| `itemSpeedupFactor` speeds item travel | computed, not read | the port moves a batch in one call (no travel); recorded gap |
| advanced behaviour gates routing/oversending/NBT filter | parsed, gates nothing yet | slicing; recorded gap |
| the fluid allowance is per attachment (`TransferLimits`) | per pipe and direction, shared by its sides | the port's existing banking shape; a side's rate is what it banks |

### Red → green

**RED**, hosted run **50721209754** on `test/github-actions-moderndynamics` (the delivered sources
plus only the new unit tests): `fmt.log` `EXIT:0`; `unit.log` `EXIT:101`, `could not compile
moderndynamics (lib test)` with 43 errors, every one the new tests' missing symbols - 20
`error[E0433]` (a type not in scope: `Upgrades`, `UpgradeType`), 16 `error[E0425]` (a value or
function not in scope: `UPGRADE_SLOTS`, `MAX_FILTER`, `is_operation_tick_with`,
`grant_credit_with`, `upgrade_resource_path`) and 7 `error[E0422]` (`UpgradeType` as a struct
literal). The e2e job was skipped by the `needs: ladder` gate - the red run's shape.

**GREEN**, hosted run **50728465119**: **45 passed**, 0 failed (was 40; the five new rules are
`an_upgrade_side_holds_four_stacks_one_of_each`,
`the_upgrades_set_an_attachments_rates_as_upstream_computes_them`,
`a_sides_upgrade_cadence_is_its_own_delay`,
`an_upgrades_credit_is_its_own_rate_banked_to_a_bucket` and
`an_upgrade_items_data_file_is_named_after_it`), clippy `EXIT:0` with 0 warnings, the package built
twice byte-identically (`BUILD_CMP=identical`), `check`/`fits` `EXIT:0`, the default e2e `PASS` +
`EXIT:0`, and the workflow's inverted leg `SELFTEST=1` failing at the energy phase with
`FAIL: SELFTEST: the machine gained 200 FE through the cable, so the check is alive (selftest, must
fail)` + `EXIT:1`. The family's own inversion ran in **50734388738** (`-f selftest_name=upgrade`):
`FAIL: SELFTEST: the repeater doubled the rate (16 -> 28 items), so the check is alive (selftest:
must fail)` + `EXIT:1`, with the default leg `PASS` + `EXIT:0` and the same package bytes.

Intermediate runs, recorded honestly and not the TDD red: **50719445813** stopped at a one-line
`cargo fmt --check` diff; **50724765367** stopped at ten `cargo fmt --check` diffs; **50726094950**
compiled but failed with one `error[E0308]` (the command's integer argument is `i32`, not `i64`).

### Ladder and in-game leg for 0.2.15

Hosted: `test/github-actions-moderndynamics`, final runs **50728465119** (default) and
**50734388738** (family inversion) on GitHub-hosted `ubuntu-24.04`; logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50728465119/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50728465119/)
and `…/run-50734388738/`.

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50721209754, `cargo test` | EXIT:101, the new tests' missing symbols |
| unit tests | `cargo test` | 45 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A | `cargo horizon-mod build` | 129,065 B `9c0de155…` (`package-build.log`) |
| package, build B | the same again | the same bytes; `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.15 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`, run 50728465119) |
| selftest, family | `SELFTEST=upgrade` | `FAIL: SELFTEST: the repeater doubled the rate (16 -> 28 items) …` + `EXIT:1` (run 50734388738) |

### In-game transcript (the J phases, from run 50728465119's `e2e-human.log`)

```
== J: a side's saved upgrades change its rates ==
  no upgrade: 16 item(s) in 7 s
  Item Pipe at 21,100,4: extractors west; attractors none; inhibitors none; filter west: none; redstone west: ignored; max west: 4; maxinv west: infinite; route west: closest; upgrade west: minecraft:repeater x1; rate west: 4 items every 20 ticks, 20 mB/tick; blacklist none; 4 items every 40 ticks
  Item Pipe at 21,100,4: links west,east
  repeater: 28 item(s) in 7 s (no upgrade: 16)
  Item Pipe at 21,100,4: extractors west; attractors none; inhibitors none; filter west: none; redstone west: ignored; max west: 4; maxinv west: infinite; route west: closest; upgrade west: minecraft:hopper x1; rate west: 9 items every 40 ticks, 20 mB/tick; blacklist none; 4 items every 40 ticks
  Item Pipe at 21,100,4: links west,east
  Item Pipe at 21,100,4: extractors west; attractors none; inhibitors none; filter west: none; redstone west: ignored; max west: 9; maxinv west: infinite; route west: closest; upgrade west: minecraft:hopper x1; rate west: 9 items every 40 ticks, 20 mB/tick; blacklist none; 4 items every 40 ticks
  Item Pipe at 21,100,4: links west,east
  hopper: 4 operation(s) of 9 in 7 s
  Item Pipe at 21,100,4: extractors west; attractors none; inhibitors none; filter west: none; redstone west: ignored; max west: 4; maxinv west: infinite; route west: closest; upgrade west: none; blacklist none; 4 items every 40 ticks
  Item Pipe at 21,100,4: links west,east
  shot: upgrade-rates.png (the T rig with the upgrade readout)
```

What the leg proves that a unit test cannot: the repeater's entry is read from the pack and halves
the real cadence (the same 7 s window moved 16 items, then 28), the hopper's raises the batch to 9
and the max-items ceiling with it (`max west: 9`, every sampled operation exactly 9), and the
readout saves and clears per side. `SELFTEST=upgrade` inverts the doubled-rate check and the run
ends `EXIT:1`.

### Harness lessons (measured this slice)

- **A faster cadence races an exact-step sampler**: at a 20-tick delay two operations can fall
  between two `ctl container` samples on a loaded runner, so the speed leg sums the observed
  deltas (`sample_moved`) instead of insisting every step is exactly 4 (`sample_expected` stays for
  the 40-tick legs).
- **A count upgrade raises the max-items ceiling**: the side's saved max is clamped to
  `itemsPerOperation()`, so a hopper's +5 is only spendable after `/moderndynamics max … 9`
  (the run shows the ceiling readout first).

### Coverage

| family | status |
|---|---|
| upgrade stacks per side: four slots, one stack per item, slot limit | **tested** - unit `an_upgrade_side_holds_four_stacks_one_of_each`; in game the readout (`upgrade west: minecraft:repeater x1`) |
| operation delay from `addItemTransferFrequency` | **tested** - unit (20/10 ticks) + J (16 → 28 items in the same window) |
| items per operation from `addItemCount` and the max-items ceiling | **tested** - unit (9) + J (every sampled step 9, `max west: 9`) |
| fluid rate from `addFluidTransfer`/`multiplyFluidTransfer` | **tested** - unit (40/80 mB); no in-game bucket leg |
| filter-slot growth from `addFilterSlots` | **not ported** - the screen's three slots per side are fixed; the value is computed in runtime |
| item travel speed from `addItemSpeed` | **not ported** - the port moves a batch in one call (no travel) |
| advanced behaviour flag | **not ported** - parsed, gates nothing yet |
| the upgrade data files (32 entries, read through `Host::resource`) | **tested in game** - a missing file refuses the item, so the repeater/hopper legs prove the read |
| the screen's upgrade panel (four slots drawn and clicked) | **not ported** - the command is the harness path |

### Gate state

`licence-gate.py` exit 0 (`LGPL-3.0-only status=ported -> dispatchable`); `dispatch-gate.py` exit 0
(`OURS on main … publish an Update, never an Add`). Registry `main` head
`8c6445957e0632da0963ebb82331846840ee5b24`; `mods/moderndynamics.toml` carries **0.2.13** at its
newest (owners `["AdLf0208"]`); **no open PR** for `submit/moderndynamics-*`. Nothing was published
or PR'd from this slice; **0.2.15** is the next unused version (0.2.14 is the previous slice's
delivered package).

### Package facts

**`moderndynamics.hmod` 129,065 B, sha256 `9c0de155837ba05f13749b1e77480fb915cb45399a76eed0d92c4d1268346f90`,
146 entries, no `Cargo.lock`**, deployed by `gh-slice.sh mirror` (`package-deployed.txt`);
`verify-sdk-package.py moderndynamics` 1/1.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 10 frame(s), sha256 5f257b7e6b44f73f58b67c9a957525836af1d83794cbdc1133ca23295b918e1a, ecbf067529c28b97abf79d8b6b84a433a7361d36b7e125ce2781d57c600898e5, 6d5a106c215d182b6070faa30cacc138113c990c012a87fd35becca4c41dd195, 05e96119a01b5d2c73b1b4e41878b4f3bf64ac97eaac3470ffb34abbc668c3de, faf80b65dfe459bf83919c546e849508c728d6648c55989c66ade50808498159, 6ba9d0844fb090ba4bfb6f942f57126ce65666a7595031b4a6611adda8c4b008, 16c1a68e620b73371992c5bee657566b9073987d85670bde77861f2f961c314a, 8c323e51c9f1ae88b662b9a35e65e86c2d1fd2b1069fe2c4e8ff3a9dde051332, 292f6574d3f9635f23e170c22b7974e27367f2edf2482f78a3c5e264d831e54f, ce0577d93242ec432854bb2b9b7aafba1b64837d49ac6a9fa848bb6ad1260b93, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; the green ladder+e2e is run 50728465119, the family inversion 50734388738, both on GitHub-hosted ubuntu-24.04); single backend: no other backend tried

## Slice 17 — the screen's upgrade panel and the filter-slot growth (package 0.2.16)

*Written 2026-12-21 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's remainder after slice 16: the screen's **upgrade panel** (`UpgradePanel`/
`UpgradeSlot` upstream) and the **filter-slot growth** (`filterSize = clamp(3 + addFilterSlots, 0,
15)`). The pipe's container now holds every side's four upgrade slots beside its filter slots, a
menu click writes them, and a side's filter list reads as many slots as its upgrades allow instead
of the fixed three. Tier `machines` unchanged.

### Upstream behaviour the slice implements

Read across the family's earlier slices from `Technici4n/Modern-Dynamics` commit
`e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no Java copied, no jar decompiled; the
files and what was extracted are in `FINDINGS.md`, `## Slice 17 analysis`): four upgrade slots per
attachment (`AttachedIo.UPGRADE_SLOTS`), one stack per item and only an item whose
`UpgradeType.slotLimit > 0` (`UpgradeContainer.mayPlaceUpgrade`), and
`UpgradeContainer.getFilterSize` = `3 + addFilterSlots` for a side's filter list.

### What the port does now

- `src/runtime.rs` - the row layout: `ROW_SLOTS` (15 filter slots + 4 upgrade slots),
  `SCREEN_SLOTS` (6 rows), `side_slot`/`upgrade_slot` and their inverses `slot_side`/`slot_upgrade`;
  `Filter` caps its list at `MAX_FILTER` (15); `Filters::from_slots` takes each side's size and
  ignores entries past it.
- `src/lib.rs` - the container is declared with all 114 slots; the tick grows a pipe's item list
  to the rows (remapping a save from the old 18-slot screen once), migrates the old
  `upgrade_<side>` NBT lists into the upgrade slots once, mirrors the slots back into the NBT
  lists every tick, derives each side's filter size and publishes it as data slots beside the
  modes; `menu_slot_rules` refuses filter slots past a side's size (one item each) and upgrade
  slots take one stack per item up to the type's slot limit; `/moderndynamics filter` writes the
  grown list, `/moderndynamics upgrade` and `upgrade clear` write the slots after the data, and
  `info` reads the grown list.
- Content: `menu/attachment.json` is 114 container slots and 18 data slots, rewritten by
  `tools/assemble_content.py`.
- `tools/e2e.sh` - the K phase.

**One defect found and fixed on the way (the data load replaces the block entity):**
`BlockEntityRef::replace_data` reloads the entity from the compound
(`load_block_entity_data` inserts a freshly decoded entity), so a slot write made *before* it
is lost. The upgrade command wrote the slots first and the next tick mirrored the emptied slots
back over the saved lists (run 50754882338: the `upgrade` readout showed the repeater, the next
`info` showed `none`). Both upgrade commands now write the data first and the slots last, the
order the filter command already used.

### Deliberate deviations (upgrade panel and filter growth)

| Upstream | Here | Why |
|---|---|---|
| one menu per attachment, its upgrade slots beside its config slots | one pipe menu with six side rows, each row fixed at 15 filter positions + 4 upgrade slots | the pin has one block menu per block, and the screen's geometry is static while a side's size is data |
| a side's filter list is exactly `filterSize` entries | the list reads `filter_size` slots; entries left past a shrunken size stay inert in their slots | shrinking never deletes a player's item |
| a non-upgrade item is refused by the upgrade slot | the server refuses nothing it cannot read; the tick ignores a stack whose type has no slot limit | the client prediction cannot read the pack's server data, so an unreadable type stays permissive and the server's answer stands |
| the screen's upgrade panel takes the stacks | the panel slots are real container slots; `/moderndynamics upgrade` remains the harness path | both write the same storage |

### Red → green

**RED**, hosted run **50791319195** on the scratch branch `test/github-actions-moderndynamics-red`
(the slice-17 tests on the previous package's implementation, `fmt` clean): `unit.log` `EXIT:101`,
`could not compile moderndynamics (lib test)` with 19 errors, every one a new test's missing
symbol (`ROW_SLOTS`, `SCREEN_SLOTS`, `upgrade_slot`, `slot_upgrade`, and `Filters::from_slots`'
new size argument). The e2e job was skipped by the `needs: ladder` gate, the red run's shape. (The
first red push, run 50743070755, stopped on formatting instead and is not the TDD red; the red
was reconstructed from the preserved commit and re-run.)

**GREEN**, hosted run **50825801525** (the final bytes): `45 passed, 0 failed`, clippy `EXIT:0`
with 0 warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`, the default
e2e `PASS` + `EXIT:0`, and the inverted `SELFTEST=1` leg
`FAIL: SELFTEST: the machine gained 200 FE through the cable, so the check is alive (selftest,
must fail)` + `EXIT:1`.

Intermediate runs, recorded honestly and not the TDD red: 50746780273 (a formatting red on the
import list and one assert), 50748295035 (one unit test failed: my own expected entry count in
`a_filter_passes_what_its_list_and_mode_allow` was off by one), 50754882338 (the ladder green; the
e2e failed at J because of the `replace_data` order above), 50770857438 (the e2e failed at K: no
extractor in the hotbar), 50790876086 (the `SELFTEST=panel` dispatch: its default leg flaked at U
with no extractor in the hotbar; the panel inversion itself was not re-run).

### Ladder and in-game leg for 0.2.16

Hosted: `test/github-actions-moderndynamics`, final run **50825801525**, GitHub-hosted
`ubuntu-24.04` (`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`); logs
mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50825801525/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50825801525/),
the screenshots under
[`../_shared/evidence/moderndynamics/shots-50825801525/`](../_shared/evidence/moderndynamics/shots-50825801525/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50791319195, `cargo test` | EXIT:101, the new tests' missing symbols |
| unit tests | `cargo test` | 45 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 131,952 B, `BUILD_CMP=identical` (`package-build.log`, `package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.16 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=11` (`shot-gate.txt`) |

Delivered package: **`moderndynamics.hmod` 131,952 B, sha256
`99bf924b47c1288fe1cea34f201507148826b250a891053e94193a56812b3df5`, 146 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`) and verified by
`verify-sdk-package.py moderndynamics` (1/1).

### In-game transcript (the K phase, from run 50825801525's `e2e-human.log`, abridged)

```
== K: the screen's upgrade panel and the grown filter row ==
  Item Pipe at 21,100,4: ... upgrade west: minecraft:repeater x1; rate west: 4 items every 20 ticks, 20 mB/tick ...
  Item Pipe at 21,100,4: ... filter west: stone,dirt,gravel,sand,oak_log (blacklist); ... upgrade west: minecraft:repeater x1, minecraft:hopper x1; rate west: 9 items every 20 ticks, 20 mB/tick ...
  shot: upgrade-panel.png (the west row with two upgrade stacks and five filter items)
```

What the leg proves that a unit test cannot: a real menu click carries a repeater
into the west row's upgrade slot and the next `info` reads it back with the halved
cadence (40 → 20 ticks), the same click on the fifth filter slot is refused before the
hopper and accepted after it (the row reads five items), and the hopper's own entry
raises the batch in the readout.

### Coverage (this slice's families)

| family | status |
|---|---|
| the screen's upgrade slots: four per side, a click writes a stack, `info` reads it, the rate follows | **tested** - K (`upgrade west: minecraft:repeater x1`, `rate west: ... 20 ticks`) |
| the filter list grown by `addFilterSlots`: the fifth slot refuses without the hopper and takes an item with it | **tested** - K (the refusal, then `filter west: stone,dirt,gravel,sand,oak_log`) |
| the saved upgrade lists mirrored from the slots | **tested** - K (the `info` lines above) |
| the one-stack-per-item and slot-limit rules | **unit tested** (`an_upgrade_side_holds_four_stacks_one_of_each`); the menu rule is not asserted in game with a full stack |
| the panel's filter positions past a side's size | **refused by the rule**, asserted only for the fifth slot of one side |
| upgrade stacks in the panel surviving a relaunch | **not asserted in game** (the lists persist in the pipe's compound like every saved setting) |
| the family inversion `SELFTEST=panel` | **not proved** - its dispatch's default leg flaked before the inverted leg ran |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 11 frame(s), sha256 990b6e7841678fd6a7a74ac0446537cf3d816e5548eed2aa913cf1ed91d2fdbd, d5483d19f617e8a17c65b35a6619a7105d3b2b7270fe7b07fff64ab2c4a78bc6, f0df6cf7593bd7436e474f17457a1be4d6f5c7eb6bafceced6bf7e3f3109ef74, 086f4b4095618c36be11ffe45348fbd8e04eef6e8b54e254c7050351f04d17e8, c262113fc2d479c84c2edfb587218cc1f4f62405b9d6d36d780d75f341df0a4d, d1dfd509f80fafe4d91c468678b138663aa57c03518480a86540a718794c53ae, b6390b5a9a3731e6398d972b85d9050b8c05ef052333d49bc7e9551747cca90f, 5a6564c90a366e8235da22c66ec46dbd941621d235a6437b6afc8afcea2e78ba, 706b533e118df2bf7daaefcd0cdeae2a5ba134e38693b054124cfa7713a8b74b, b8420c4a464bc4744efa621b24b1db2589ff03acda323d67c66bf03cd0cd94f5, 8b9435ebbaeb0b2b680854d4f6f32d4b320d3229fa2c9dfbfb139f9620153cc5, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; the recorded green ladder+e2e is run 50825801525 on GitHub-hosted ubuntu-24.04, the TDD red 50791319195 on the scratch red branch); single backend: no other backend tried

## Slice 18 — the advanced-behaviour flag and oversending (package 0.2.17)

*Written 2026-12-22 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's remainder: the screen's last setting, **oversending** (`OversendingMode`),
and the flag upstream gates the NBT filter, the routing modes and oversending on
(`UpgradeType.enableAdvancedBehavior`, the comparator upgrade's flag). Tier `machines` unchanged: a
saved per-side setting and a flag read from the existing upgrade slots, their gates in the existing
operation code, a data slot and a drawn button on the existing screen - no new block entity, block,
item or renderer.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no
Java copied; see `FINDINGS.md`, `## Slice 18 analysis: the advanced-behaviour flag and oversending`):

- `UpgradeType.enableAdvancedBehavior` is a data-file field; `UpgradeContainer.isAdvancedBehaviorAllowed`
  is true when any upgrade stack's type enables it.
- `ItemAttachedIo.getFilterNbt`, `getRoutingMode` and `getOversendingMode` answer their saved value
  only while it is allowed, else `RESPECT_NBT`, `CLOSEST` and `PREVENT_OVERSENDING`.
- `OversendingMode` is `PREVENT_OVERSENDING`/`ALLOW_OVERSENDING`, saved as `oversendingMode`, default
  prevent; the screen cycles it (inactive without the upgrade).
- **Oversending is a dead field at 0.9.6**: no transfer code reads `getOversendingMode` (only the
  field, its save/load, the menu data slot, the screen button and the packet).

### What the port does now

- `src/runtime.rs` - `Oversending` (`ALL`, `name`, `named`, default `Prevent`, `allowed(advanced)`),
  `RoutingMode::allowed(advanced)`, `UpgradeTotals::routing(saved)` / `oversending(saved)` (upstream's
  gated getters). Unit test `the_advanced_upgrade_unlocks_the_routing_modes_and_oversending`.
- `src/lib.rs` - the pipe saves `oversend_<side>` per side (the default drops the key); the extractor's
  and attractor's operation read the gated route mode and oversending (a saved mode without the
  advanced upgrade is inert); with oversending allowed, an extractor takes its whole operation batch
  into the stuffed buffer first and flushes what the destinations take, and an attractor may pull its
  whole batch into the buffer; `/moderndynamics route` refuses a non-closest mode without the
  advanced upgrade and `/moderndynamics oversend <pos> <side> <allow|prevent>` writes the setting
  (operator level 2, no item cost: configuration), both the harness paths for the screen's cycle
  buttons; the screen draws each row's oversending button from its data slots, its press returns a
  menu button id and the menu button cycles the side; the menu's data slots grow 18 -> 30 (six
  oversending, six advanced flags); `info` prints `oversend <side>: <mode>` and `advanced <side>:
  on|off`.
- Content: `menu/attachment.json` data slots 30 (rewritten by `tools/assemble_content.py`). No new
  texture, item or block.
- `tools/e2e.sh` - the Z phase (the flag's refusal and unlock, round-robin alternation, oversending
  prevent/allow, the stuffed remainder and its retry, the drawn button's shot).

### Upstream defects fixed

- **The oversending setting is dead at 0.9.6.** The field, its save/load, the menu data slot and the
  screen button exist, but a grep over `network/` finds no read of `getOversendingMode`. The port
  enforces the setting's stated meaning: with oversending allowed an operation takes its whole
  batch first and keeps what no destination takes in the stuffed buffer (retried later), instead of
  leaving it in the source. A user notices the batch leaving the source and waiting for room.
  Recorded here under the campaign's "fix, never reproduce" ruling; no upstream report was filed.

### Deliberate deviations (advanced flag and oversending)

| Upstream | Here | Why |
|---|---|---|
| the setting is a field of each attachment | one saved setting per pipe side | the port's attachments are per-side masks |
| the NBT filter mode is also gated | nothing to gate: the port's filter is item ids only (that mode is a gap) | recorded gap |
| the screen's cycle buttons | `/moderndynamics oversend` writes it; the screen draws a button whose press returns a menu button id | the harness cannot press a mod screen's own button; the command is the asserted write path |
| oversending never read in the transfer path | enforced at the operation (stuffed remainder) | the field's meaning; recorded as a fixed upstream defect |

### Red → green

**RED**, hosted run **50922466365** on the scratch branch `test/github-actions-moderndynamics-red`
(the delivered 0.2.16 sources plus only the new rule, reconstructed from the package and re-run):
`fmt.log` `EXIT:0`; `unit.log` `EXIT:101`, `could not compile moderndynamics (lib test) due to 9
previous errors`, every one the new test's missing symbols - `error[E0599]: no method named
'allowed' found for enum runtime::RoutingMode` (twice) and `error[E0433]: cannot find type
'Oversending' in this scope` (seven times). The e2e job was skipped by the `needs: ladder` gate, the
red run's shape.

**GREEN**, hosted run **50929582090** (`selftest_name=oversend`): **46 passed**, 0 failed (was 45;
the new rule is `the_advanced_upgrade_unlocks_the_routing_modes_and_oversending`), clippy `EXIT:0`
with 0 warnings, the package built twice byte-identically (`BUILD_CMP=identical`), `check`/`fits`
`EXIT:0`, the default e2e `PASS` + `EXIT:0`, and the inverted leg `SELFTEST=oversend` failing with
`FAIL: SELFTEST: the oversending operation buffered the rest, so the check is alive (selftest: must
fail)` + `EXIT:1`.

Intermediate runs, recorded honestly and **not** the TDD red: **50923294447** failed
`cargo fmt --check` only (two diffs); **50924281383** failed clippy only (`manual_range_contains` in
`screen_click`); **50926409693** had the ladder green and the package deployed but its e2e failed at
`tp_to 48 100 15` (the player stood at `[48,60,15]`: z=15 is outside the End arena floor, `z -8..8`)
- the screen rig moved to 48,100,4 with the player at 48,100,3.

### Ladder and in-game leg for 0.2.17

Hosted: `test/github-actions-moderndynamics`, final run **50929582090**, GitHub-hosted
`ubuntu-24.04` (dispatched with `-f selftest_name=oversend`; `gh-slice.sh route moderndynamics
--kind full` printed `ROUTE_BACKEND=github`, `ROUTE_RUNNER_LABEL=ubuntu-24.04`,
`ROUTE_RATIONALE=GH queued: active 30 >= limit 20; …`); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50929582090/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50929582090/),
the screenshots under
[`../_shared/evidence/moderndynamics/shots-50929582090/`](../_shared/evidence/moderndynamics/shots-50929582090/).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50922466365, `cargo test` | EXIT:101, the new rule's missing symbols |
| unit tests | `cargo test` | 46 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 135,135 B, `BUILD_CMP=identical` (`package-build.log`, `package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.17 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, family | `SELFTEST=oversend` (inverted Z) | `FAIL: SELFTEST: the oversending operation buffered the rest, so the check is alive (selftest: must fail)` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=12` (`shot-gate.txt`) |

Delivered package: **`moderndynamics.hmod` 135,135 B, sha256
`eaced80866bc3805a321dc19a17eda1c495d2e9ee3b41db44d26b40c5b5ff3c5`, 146 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` (`package-deployed.txt`) and verified by
`verify-sdk-package.py moderndynamics` (1/1). Gate state at dispatch: registry `main` head
`81120faef459740e88bdc707a095b856edf2b699` carrying up to **0.2.13**, and the open PR **#3481**
(`submit/moderndynamics-0.2.15`, title `Update moderndynamics 0.2.16`) carries 0.2.16, so **0.2.17**
is the next unused version; nothing was published or PR'd from this slice.

### In-game transcript (the Z phase, from run 50929582090's `e2e-human.log`, abridged)

```
== Z: the advanced-behaviour flag gates routing and oversending ==
  Item Pipe at 41,100,14: ... route west: closest; oversend west: prevent; advanced west: off; upgrade west: none ...
  Item Pipe at 41,100,14: ... route west: closest; oversend west: prevent; advanced west: off ...   (the route write was refused)
  Item Pipe at 41,100,14: ... route west: closest; oversend west: prevent; advanced west: off ...   (the oversend write was refused)
  Item Pipe at 41,100,14: ... route west: closest; oversend west: prevent; advanced west: on; upgrade west: minecraft:comparator x1; rate west: 4 items every 40 ticks ...
  Item Pipe at 41,100,14: ... route west: round_robin; oversend west: prevent; advanced west: on; upgrade west: minecraft:comparator x1 ...
  round robin: near 4, far 4
  Item Pipe at 45,100,16: ... maxinv east: 1 ... advanced west: on; upgrade west: minecraft:comparator x1 ...
  prevent: source 3, target 1
  Item Pipe at 45,100,16: ... oversend west: allow ... advanced west: on ...
  allow: source 0, target 1
  Item Pipe at 45,100,16: ... oversend west: allow; advanced west: on; ... stuffed west: 3 stone ...
  after the retry: target 4
  Item Pipe at 48,100,4: ... oversend north: allow; advanced north: on ...
  shot: oversend-button.png (the six rows' oversend buttons, the north row on)
EXIT:0
```

What the leg proves that a unit test cannot: the advanced flag is a real gate on a real
`move_resources` operation and on the write paths (the same side answers closest/prevent and refuses
the writes without it, then applies round_robin after the comparator), the round-robin cursor
alternates two real destinations (near 4 then far 4), and the oversending setting changes what an
operation does with a destination that has room for one: prevent moves one and leaves three in the
source, allow takes the whole batch and leaves three in the saved buffer, and the retry empties the
buffer once the cap is lifted (target 4). `SELFTEST=oversend` inverts the buffered-remainder
assertion and the run ends `EXIT:1`.

### Coverage

| family | status |
|---|---|
| `Oversending` rule (default, words, advanced gating) | **tested** by the unit test |
| `RoutingMode::allowed` / the gated getters | **tested** by the unit test |
| the advanced flag: `info` readout, route/oversend refusals, unlocked writes | **tested** - Z |
| round-robin alternation with the flag on | **tested** - Z (near 4, far 4) |
| oversending prevent vs allow, the stuffed remainder, the retry | **tested** - Z |
| the screen's oversending button (draw from the data slot) | **tested visually** - Z's `oversend-button.png` |
| the screen's oversending button press | **not asserted in game** - no ctl press path on a mod screen; `menu_button` is the server path |
| the NBT filter mode gated by the flag | **not ported** - the port's filter is item ids only |
| attractor oversending | **ported, not asserted in game** - the same branch in `run_attractors` |

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 12 frame(s), sha256 891378a8273213dfc40b408b0c4aa5da57a08e29ee96eb73a9ca54387d8de2d7, 00180b99ccb9a3397423471647f732d9c25dfe32b2af3ee29c81f5a8634a7c24, 3c2d12dc2f5a268ce0ae52a5ab8a81d268232c71656781ccc605129cba45cbf2, 95d59a427697da36b3a971e0a8bef05f7ab06ea7ce354819d99cf8b2dc1869db, 1faca62b92a04e3fe97074170b3f9998b3d2fdbec3b4960e78ff4db4b0fa27a7, a093265e6ff454ffa9cf5e3c7b1ce93b0c94ee9be2b76d4a0704961fad2e56ae, fe971173d9b11ec4d1fdd1c7ece07e4c139ce5fc32b367f88112ed72710db685, 7a210e46daf349208bc3ddb89371d4dd4ec856a444e7f38ee5e0461036ad512d, 491853aff8c17885f9cf57a1b8c41b67213d7050375ab7a582b3c0bd1e784783, 8045da0b6d4c79b9a3af7b783074345fe5167a4f32167e03997664922fefe244, 33222da34175c75a09f653d625f03fcca6d145a6991a03d3a260e563045c45ce, a0e66b8256118007c8a1fc9a98dae31dce99aba6f6693179a147ab70cff9856b, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 19 — the filter NBT matching mode (package 0.2.18)

*Written 2026-12-22 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's remainder after slice 18: the **NBT matching mode** (`FilterNbtMode`,
upstream `ItemAttachedIo.getFilterNbt`), the third behaviour `enableAdvancedBehavior` gates after
routing and oversending. A saved per-side mode beside the existing filter slots, read by the existing
`Gate` at the same insertion points. Tier `machines` unchanged: no new block entity, block, item or
renderer.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no
Java copied, no jar decompiled; the clone deleted after the findings): `attachment/attached/
ItemCachedFilter.java`, `attachment/attached/ItemAttachedIo.java`,
`attachment/settings/FilterNbtMode.java`, `util/ItemVariant.java`.

- A filter entry is an `ItemVariant` (item + optional NBT tag). `ItemCachedFilter.isItemListed`
  compares the whole listed variant in `RESPECT_NBT` and the item alone in `IGNORE_NBT`;
  `matchesItem` is `isItemListed == (filterInversion == WHITELIST)`.
- `FilterNbtMode` is `RESPECT_NBT`/`IGNORE_NBT`; `ItemAttachedIo` saves `filterNbt` and its
  `getFilterNbt` answers the saved value only while `isAdvancedBehaviorAllowed()` (an upgrade's
  `enableAdvancedBehavior`, the comparator here), else `RESPECT_NBT`.
- The mode is consulted wherever the cached filter is: the destination's `matchesItemFilter` when a
  travelling item arrives (`ItemHost`), the attractor's source filter, and the extractor's own filter.
- The screen cycles it with a `FILTER_NBT` button; a packet writes it back.

### What the port does now

- `src/runtime.rs` - `FilterNbt` (`Respect` default / `Ignore`, `name`, `named`, `allowed`);
  `FilterEntry` (an item id and the opaque identity of its component patch); `Filter` holds
  entries, `add_variant`/`accepts_variant`, and `Filters::from_slots` takes `(slot, id, nbt)`
  triples; `UpgradeTotals::filter_nbt(saved)` is upstream's gated getter.
- `src/lib.rs` - `nbt_signature` (a stack's component patch in its full saved form - `Tag` prints
  every field and a compound is a sorted map, so equal patches have equal forms); the per-side saved
  `filter_<side>_nbt` (the default drops the key); the `Gate` holds each listed entry as its item key
  plus signature and compares the whole stack or the item alone by the side's gated mode;
  `/moderndynamics nbt <pos> <side> <respect|ignore>` is the harness write path (refused by name for
  `ignore` without the advanced upgrade); `info` prints `nbt <side>: <mode>`; the screen has a data
  slot per side and a drawn NBT button whose press cycles the side; the `/moderndynamics filter`
  item argument now writes the whole stack it was given (components included) into the slot.
- Content: `data/moderndynamics/horizon/menu/attachment.json` data slots 30 -> 36
  (`tools/assemble_content.py`, `--check` clean).
- `tools/e2e.sh` - the NBT phase (below).

### Deliberate deviations (NBT mode)

| Upstream | Here | Why |
|---|---|---|
| `ItemVariant` equality on the 1.21.1 `tag` | the 26.3 component patch compared by its full saved form | the pin's `ItemResource::matches` is `is_stackable_with`; the form is the patch's complete structural print, equal exactly when the patches are |
| `filterNbt` is one attachment's field | saved per pipe side (`filter_<side>_nbt`) | the port's attachments are per-side masks on one block entity |
| the stuffed buffer keys by `ItemVariant`, so a renamed stack waits and retries as itself | a component-bearing stack is never pulled into the stuffed buffer: it stays in its source and is retried next operation | the stuffed buffer keys by item id (slice 13's shape); keeping the id alone would rewrite a renamed item as a plain one on retry, so it is excluded instead - nothing is lost or rewritten |
| damage/mod/similar modes beside NBT | not ported | the family's remaining modes; recorded gap |
| the screen's NBT cycle button | `/modern dynamics nbt` writes it; the screen draws a button whose press returns a menu button id | the harness cannot press a mod screen's own button; the command is the asserted write path |

### Red -> green

**RED**, hosted run **50952852892** on `test/github-actions-moderndynamics` (the delivered 0.2.17
package's sources plus only the two new rules, reconstructed from the preserved commit `0f8cf04`):
`fmt.log` `EXIT:0`; `unit.log` `EXIT:101`, `could not compile moderndynamics (lib test) due to 34
previous errors`, every one the new tests' missing symbols - 23 `error[E0433]` (`FilterNbt` not in
scope), 6 `error[E0599]` (`no method named accepts_variant`), 3 (`add_variant`) and 2 (`filter_nbt`).
The e2e job was skipped by the `needs: ladder` gate, the red run's shape.

**GREEN**, hosted run **50967589074**: **48 passed**, 0 failed (was 46; the two new rules are
`the_filter_nbt_mode_is_gated_by_the_advanced_upgrade` and
`a_filter_entry_matches_a_stack_by_its_components_only_in_respect_mode`), clippy `EXIT:0` with 0
warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`, the default e2e
`PASS` + `EXIT:0`, and the inverted generic leg `SELFTEST=1` failing at the energy phase with
`FAIL: SELFTEST: the machine gained 200 FE through the cable, so the check is alive (selftest, must
fail)` + `EXIT:1`.

**The final package run 50978616674** (GitHub Actions numbered run, executed on the Sengi managed
runner, `ROUTE_DECISION backend=sengi kind=full runner_label=sengi-basic-4-ubuntu-2404`) rebuilt the
delivered package from the branch head that carries the port's current `LICENSE-NOTICE.md` (a
`[skip ci]` commit on the test branch: `prepare` does not copy that file, the slice-15 trap) and is
the source of the delivered bytes below.

Intermediate runs, recorded honestly and **not** the TDD red: **50944709396** and **50948735211**
failed `cargo fmt --check` only (the test file's wrapping, then the import list, the button draw and
the info format - every diff applied); **50953493171** had the ladder green and the package deployed
but its e2e failed my own unescaped `[nbt]` grep pattern (the info readout was correct:
`filter east: stone[nbt]`), and **50961025800** failed because `ctl container` lists no component
data, so the named/plain counts saw every stack as plain (the phase now asserts exact total counts
plus a `data get` component corroboration).

### Ladder and in-game leg for 0.2.18

Hosted: `test/github-actions-moderndynamics`, e2e acceptance run **50967589074** (GitHub-hosted
`ubuntu-24.04`), final package run **50978616674**; logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-50967589074/`](../_shared/evidence/github-actions-probes/moderndynamics/run-50967589074/)
and `…/run-50978616674/`, the screenshots under
[`../_shared/evidence/moderndynamics/shots-50967589074/`](../_shared/evidence/moderndynamics/shots-50967589074/)
and `…/shots-50978616674/`.

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50952852892, `cargo test` | EXIT:101, the new tests' missing symbols |
| unit tests | `cargo test` | 48 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 138,263 B at run 50967589074 (138,371 B after the LICENSE-NOTICE rebuild in 50978616674), `BUILD_CMP=identical` (`package-build.log`, `package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.18 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=13` (`shot-gate.txt`) |

### In-game transcript (the NBT phase, from run 50967589074's `e2e-human.log`, abridged)

```
== NBT: a filter matches whole stacks by default and item ids when told ==
  Item Pipe at 71,100,12: ... filter east: stone[nbt]; ... advanced east: off; nbt east: respect; ...
  Item Pipe at 71,100,12: links west,east
  respect: target 4, source 4
  target slots: [{"count":4,"item":"minecraft:stone"}]
  target data: 72, 100, 12 has the following block data: {... Items: [{components: {"minecraft:custom_name": '"Named"'}, count: 4, Slot: 0b, id: "minecraft:stone"}], ...}
  source data: 70, 100, 12 has the following block data: {... Items: [{count: 4, Slot: 1b, id: "minecraft:stone"}], ...}
  Item Pipe at 71,100,12: ... advanced east: on; nbt east: ignore; upgrade east: minecraft:comparator x1; ...
  ignore: target 8, source 0
```

What the leg proves that a unit test cannot: with one renamed stone whitelisted, the operation moved
exactly four of the source's eight stone (the renamed ones - the target's saved data carries
`custom_name`, the source's remainder does not), so the mode respected components; the `ignore`
write was refused by name while the side had no comparator and nothing more moved; after the
comparator the saved mode applied and the remaining four plain stone passed by item id. The
`[nbt]` readout and the screen's NBT button (the `filter-nbt.png` frame: north row `nbt:ign` blue,
every other row `nbt:res`) are the visible half.

### Harness lessons (measured this slice)

- **`ctl container` does not list component data**: its slots carry `item` and `count` only, so a
  renamed stack and a plain one are indistinguishable there. The `data get block` reply is the
  component-bearing read (and the exact-count assertions are what prove the filter differential).
- **`grep` patterns from readouts need escaping**: `stone[nbt]` is a character class; use
  `stone\[nbt\]`.
- **The concurrency group cancels in-progress runs**: dispatching a second run on the same branch
  cancels the first (`cancel-in-progress: true`), so a family-selftest dispatch must wait for the
  slice's pipeline run to finish.
- **The workflow's `selftest_name` input is per head sha in the helper**: `gh-slice.sh dispatch`
  reuses an existing run for the same head sha (`resolve_run_id`), so a family dispatch needs a
  fresh no-op `[skip ci]` head.

### Coverage

| family | status |
|---|---|
| `FilterNbt` rule (default, names, advanced gating) | **tested** by the unit test |
| `FilterEntry` whole-stack vs item-only matching, inversion | **tested** by the unit test |
| renamed stone whitelisted under RESPECT_NBT: exactly the renamed four move, plain refused | **tested** - NBT (`target 4, source 4`; target `data get` carries `custom_name`, source does not) |
| `ignore` refused by name without the comparator, nothing moves | **tested** - NBT (`nbt east: respect` after the refusal) |
| comparator unlocks `ignore`; the plain four then move | **tested** - NBT (`ignore: target 8, source 0`) |
| the screen's NBT button (draw from the data slot) | **tested visually** - `filter-nbt.png` |
| the screen's NBT button press | **not asserted in game** - no ctl press path on a mod screen; `menu_button` is the server path |
| the family inversion `SELFTEST=nbt` | **tested** - run 50984274238's inverted leg `FAIL: SELFTEST: the NBT-respecting whitelist moved exactly the renamed stone, so the check is alive (selftest: must fail)` + `EXIT:1`, the default leg `PASS` + `EXIT:0` |
| stuffed retry of a component-bearing stack | **not ported** - the buffer keys by item id; the stack stays in its source (recorded deviation) |
| damage/mod/similar filter modes | **not ported** - the family's remaining modes |


The family inversion's history, recorded honestly: the first `SELFTEST=nbt` dispatch (**50976720497**)
was **cancelled** by the branch's concurrency group when the final package run was dispatched on the
same branch; the second (**50982891405**, Sengi) failed the **default** leg at the pre-existing
timing-sensitive M phase (`FAIL: the max-4 setting moved nothing`) before the inverted leg ran; the
third (**50984274238**, GitHub-hosted) ran both: the default leg `PASS` + `EXIT:0` and the inverted
`SELFTEST=nbt` leg the expected `FAIL` + `EXIT:1` (the workflow treats a passing inverted run as an
error, so the run's conclusion is success).

### Gate state

`licence-gate.py` exit 0 (`LGPL-3.0-only status=ported -> dispatchable`); `dispatch-gate.py` exit 0
(`OURS on main … publish an Update, never an Add`). Registry `main` head
`81120fae…` carrying up to **0.2.13** (owners `["AdLf0208"]`); the open PR **#3481**
(`submit/moderndynamics-0.2.15`, title `Update moderndynamics 0.2.16`) carries **0.2.16**, and
**0.2.17** is queued to be appended to it. This slice's **0.2.18** follows 0.2.17: a publisher must
append 0.2.17 first and then 0.2.18, newest first. Nothing was published or PR'd from this slice.

### Package facts

**`moderndynamics.hmod` 138,371 B, sha256
`8c526cde408482990f6e6f4f54f06c86da23670cfd52650717e5edd70e4d29af`, 146 entries, no
`Cargo.lock`**, deployed by `gh-slice.sh mirror` from run 50978616674 (`package-deployed.txt`);
`verify-sdk-package.py moderndynamics` **1/1**.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

The frames of the acceptance run 50967589074 were read-open (13); the final package run 50978616674's 13 frames and the family-inversion run 50984274238's 13 frames were read-open too (their verdicts in `shots-50978616674/visual-verdict.txt` and `shots-50984274238/visual-verdict.txt`).

Visual: screenshots read-open 13 frame(s), sha256 389c1240de88ad21bc5700aa8803f1b0a823e8c02d65933b1423124e2895c9ef, 879380a7692b67249811f662078fe92a0cc17faab07737299ef79eaeb818379f, 2e606d942a01b1ff97f9669ee579f5e609fe5b590541c5ff461220b5e564ad6e, a2fb33e422090208a9efedddec5b9b9906e2070df6490dce427158cd11c25dd0, 86efbdbddacd2332e6b630250a96bf5a2f044ac2f46abf80aa8692920e901935, abd47efbcfc8c13ec9746edcbd4533bb5d4df8aaee4a4816e9309f9aaf04b4c8, ced1bad55cb91fe29718b25fe6bc25d43c6a7f79645897e88494904c0a2971c3, 7a210e46daf349208bc3ddb89371d4dd4ec856a444e7f38ee5e0461036ad512d, 5fac8e47bd5bdf5b66eed7da2a8dfea3de0b532b6e59464bc6ce05f3637e825d, 01b4bd5723d27fed0333472a8ebcd6687a23e239048fc91170ccb4c8e73af9bc, eaba815c86b1528041956a1b4aaa83baa82d201c56d5a26d5f9d9f5c626c77e9, 17323fd03c49ae7479f3c9bc5a7695e80a3fed204d757642d7687d78b8fdf2b3, 22070a01af9ccc49c127fe16f95955693fe73d9c8c95257853916b5b180981eb, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; the e2e acceptance run 50967589074); single backend for the in-game evidence: no other backend tried (the final package rebuild and the family inversion were routed by availability-first routing to sengi, ROUTE_DECISION backend=sengi kind=full runner_label=sengi-basic-4-ubuntu-2404, runs 50978616674 and 50982891405, and to github again for 50984274238 - none is a second attempt at the same leg)

## Slice 20 — the filter damage matching mode (package 0.2.19)

*Written 2026-12-22 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's remainder after slice 19: the **damage matching mode** (`FilterDamageMode`,
upstream `ItemCachedFilter`'s damage branch beside the NBT one), the next of the filter's matching
modes. A saved per-side mode beside the existing filter slots, read by the existing `Gate` at the
same insertion points. Tier `machines` unchanged: no new block entity, block, item or renderer.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no
Java copied, no jar decompiled; the shallow clone was deleted after the findings; `FINDINGS.md` has
the file list under `## Slice 20 analysis: the filter damage matching mode`):

- `FilterDamageMode` is `RESPECT_DAMAGE`/`IGNORE_DAMAGE` (default respect); the sibling modes are
  `FilterModMode` (`IGNORE_MOD`/`INCLUDE_ALL_OF_MOD`), `FilterSimilarMode`
  (`IGNORE_SIMILAR`/`INCLUDE_SIMILAR`) and `FilterNbtMode` (`RESPECT_NBT`/`IGNORE_NBT`).
- `ItemAttachedIo` saves all four in its config tag. `getFilterDamage`, `getFilterMod` and
  `getFilterSimilar` answer them **without** the advanced-behaviour gate (only `getFilterNbt`,
  `getRoutingMode` and `getOversendingMode` are gated).
- `ItemCachedFilter.isItemListed` reads only the mod mode (`INCLUDE_ALL_OF_MOD` supersedes the
  item/NBT sets by the listed items' mod ids) and the NBT mode. The damage branch is an empty
  comment (`// Possibly handle matching damage too`) and the similar mode is not read at all, so
  **damage, mod and similar are dead settings at 0.9.6**, like oversending was in slice 18.
- The screen's damage/similar/mod cycle buttons exist in `CycleSettingButton` but are commented
  out in `ItemAttachedIoScreen`; only the inversion button is added there.

### What the port does now

- `src/runtime.rs` - `FilterDamage` (`Respect` default / `Ignore`, `name`, `named`, `allowed`);
  `FilterModes { nbt, damage }` (the two modes one comparison runs under, `allowed(advanced)`);
  `FilterEntry` gains the damage value, and `matches`/`accepts_variant` compare the item id
  always, the patch unless the NBT mode ignores it and the damage unless the damage mode ignores
  it; `UpgradeTotals::filter_damage(saved)` is the gated getter beside `filter_nbt`.
- `src/lib.rs` - `nbt_signature` now leaves the `minecraft:damage` component out of the component
  identity (the damage is its own comparison, as 1.21.1's separate stack damage field was);
  `damage_of(stack)` reads `ItemStack::damage_component`; the `Gate` carries each entry's damage
  and the side's two modes; the pipe saves `filter_<side>_damage` (the default drops the key);
  `/moderndynamics damage <pos> <side> <respect|ignore>` is the harness write path (refused by
  name for `ignore` without the advanced upgrade); `info` prints `damage <side>: <mode>`; the
  screen has a data slot per side and a drawn `dmg` button whose press cycles the side.
- Content: `data/moderndynamics/horizon/menu/attachment.json` data slots 36 -> 42
  (`tools/assemble_content.py`, `--check` clean).
- `tools/e2e.sh` - the DMG phase (below).

### Upstream defects fixed

- **The damage setting is dead at 0.9.6.** The field, its save/load and the screen button exist,
  but `ItemCachedFilter` never reads `filterDamage` (an empty comment marks the spot). The port
  enforces the setting's stated meaning: a whitelisted damaged stack matches the same damage by
  default and any damage when the mode is ignored. A user notices a damaged tool filter finally
  telling different wear apart. Recorded under the campaign's "fix, never reproduce" ruling; no
  upstream report was filed.

### Deliberate deviations (damage mode)

| Upstream | Here | Why |
|---|---|---|
| `filterDamage` is one attachment's field, not gated | one saved mode per pipe side, gated by the advanced behaviour | the port's attachments are per-side masks; it is a matching mode beside the gated NBT one |
| 1.21.1 compares the NBT tag and keeps damage on the stack | the damage component is excluded from the NBT identity and compared separately | the 26.3 patch carries damage inside the same components, but the two modes must stay independent comparisons |
| mod and similar matching modes beside NBT/damage | not ported | the family's remaining modes; recorded gap |
| the screen's damage cycle button | `/moderndynamics damage` writes it; the screen draws a button whose press returns a menu button id | the harness cannot press a mod screen's own button; the command is the asserted write path |

### Red -> green

**RED**, hosted run **50991544411** on `test/github-actions-moderndynamics` (the two new rules
before their API existed): `fmt.log` `EXIT:0`; `unit.log` `EXIT:101`, `could not compile
moderndynamics (lib test) due to 39 previous errors`, every one the new symbols' or the widened
signatures' - 18 `error[E0433]` (`FilterDamage` not in scope), 3 `error[E0433]` (`FilterModes`), 2
`error[E0422]` (`FilterModes`), 2 `error[E0599]` (`no method named filter_damage`), 10 `error[E0061]`
(a method takes 3 arguments but 4 were supplied) and 4 `error[E0061]` (takes 2, 3 supplied). The e2e
job was skipped by the `needs: ladder` gate, the red run's shape.

**GREEN**, hosted run **51002385833**: **50 passed**, 0 failed (was 48; the two new rules are
`the_filter_damage_mode_is_gated_by_the_advanced_upgrade` and
`a_filter_entry_matches_a_stack_by_its_damage_only_in_respect_mode`), clippy `EXIT:0` with 0
warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`, the default e2e
`PASS` + `EXIT:0`, the inverted generic leg `SELFTEST=1` failing at the energy phase with
`FAIL: SELFTEST: the machine gained 200 FE through the cable, so the check is alive (selftest, must fail)`
+ `EXIT:1`, and 14 frames captured.

**The final package run 51006000558** rebuilt the package from a branch head carrying the port's
current `LICENSE-NOTICE.md` (a `[skip ci]` commit: `prepare` does not copy that file, the slice-15
trap) and is the source of the delivered bytes below; its ladder and e2e are green too
(50 passed, `SHOT_GATE=PASS` frames=14, `SELFTEST=1` `EXIT:1`).

Intermediate runs, recorded honestly and **not** the TDD red: **50993162994** failed
`cargo fmt --check` only (seven rustfmt diffs, all applied); **50994431557** ran the ladder and the
package but its e2e failed at the DMG phase's fill because a diamond pickaxe stacks up to one and
`item replace ... 4` was refused (`minecraft:diamond_pickaxe can only stack up to 1`) - the fill is
now one slot per pickaxe; **50998807908** ran green to the same phase and failed
`IGNORE_DAMAGE did not pass the other damage` (`ignore: target 4, source 0`): the NBT phase's pipe
one block north of the new rig was part of the network, so its chest took the second batch - the
phase now removes that pipe and asserts `links west,east`. That failure is also the watched proof
that the new assertion can fail.

### Ladder and in-game leg for 0.2.19

Hosted: `test/github-actions-moderndynamics`, final run **51006000558**, GitHub-hosted
`ubuntu-24.04` (`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`); the green
acceptance run before the notice rebuild is **51002385833**; logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-51006000558/`](../_shared/evidence/github-actions-probes/moderndynamics/run-51006000558/)
(and `…/run-51002385833/`), the screenshots under
[`../_shared/evidence/moderndynamics/shots-51006000558/`](../_shared/evidence/moderndynamics/shots-51006000558/)
(and `…/shots-51002385833/`).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 50991544411, `cargo test` | EXIT:101, the new symbols' missing API |
| unit tests | `cargo test` | 50 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 140,597 B, `BUILD_CMP=identical` (`package-build.log`, `package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.19 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=14` (`shot-gate.txt`) |

### In-game transcript (the DMG phase, from run 51006000558's `e2e-human.log`, abridged)

```
== DMG: a filter matches damage by default and ignores it when told ==
  Item Pipe at 71,100,13: links west,east
  Item Pipe at 71,100,13: ... filter east: diamond_pickaxe[damage=1]; ... advanced east: off; nbt east: respect; damage east: respect; upgrade east: none ...
  respect: target 4, source 4
  target data: 72, 100, 13 has the following block data: {..., Items: [{components: {"minecraft:damage": 1}, count: 1, Slot: 0b, id: "minecraft:diamond_pickaxe"}, ... four}, ...}
  source data: 70, 100, 13 has the following block data: {..., Items: [{components: {"minecraft:damage": 2}, count: 1, Slot: 4b, id: "minecraft:diamond_pickaxe"}, ... four}, ...}
  Item Pipe at 71,100,13: ... advanced east: on; nbt east: respect; damage east: ignore; upgrade east: minecraft:comparator x1; ...
  ignore: target 8, source 0
  shot: filter-damage.png (the six rows' oversending, NBT and damage buttons, the north row ignoring both)
```

What the leg proves that a unit test cannot: with one damage-1 pickaxe whitelisted and four
damage-1 plus four damage-2 pickaxes in the source, the operation moved exactly the four whose
damage matches (the target's saved data carries only `minecraft:damage: 1`, the source's remainder
only `2`); the `ignore` write was refused by name while the side had no comparator and nothing
more moved; after the comparator the saved mode applied and the other four passed by item id
(target 8, source 0). The `[damage=1]` readout and the screen's `dmg` button (the
`filter-damage.png` frame: north row `dmg:ign` blue, every other row `dmg:res`) are the visible
half.

### Harness lessons (measured this slice)

- **A damageable item stacks up to one**: a pickaxe or any tool fills one slot each, so a
  multi-item source is several `item replace block … container.N` calls, never one with a count.
- **A pipe one block away joins the network**: the neighbouring phase's pipe (one block north)
  became a second destination and silently took the batch. Give a new rig a clear neighbourhood
  and assert its `links` before trusting a count.
- `ctl container` lists no component data (slice 19), so the damage assertions are exact item
  counts plus the `data get block` component line (`minecraft:damage`).

### Coverage

| family | status |
|---|---|
| `FilterDamage` rule (default, names, advanced gating) | **tested** by the unit test |
| `FilterEntry` matching by damage, and its independence from the NBT mode | **tested** by the unit test |
| a damage-1 pickaxe whitelisted: exactly the damage-1 four move, the damage-2 four stay | **tested** - DMG (`target 4, source 4`; target `data get` carries `damage: 1` only) |
| `ignore` refused by name without the comparator, nothing moves | **tested** - DMG (`damage east: respect` after the refusal, target still 4) |
| comparator unlocks `ignore`; the other four then move | **tested** - DMG (`ignore: target 8, source 0`) |
| the screen's damage button (draw from the data slot) | **tested visually** - `filter-damage.png` |
| the screen's damage button press | **not asserted in game** - no ctl press path on a mod screen; `menu_button` is the server path |
| the family inversion `SELFTEST=damage` | **not run** - the branch exists in the harness; the assertion's failability is proven by run 50998807908's `FAIL: IGNORE_DAMAGE did not pass the other damage`, and the generic `SELFTEST=1` leg is in the recorded run |
| mod and similar filter modes | **not ported** - the family's remaining modes |

### Gate state

`licence-gate.py` exit 0 (`LGPL-3.0-only status=ported -> dispatchable`); `dispatch-gate.py` exit 0
(`OURS on main … publish an Update, never an Add`). At the gate the manifest was **0.2.18**
(`moderndynamics.hmod` 138,371 B, sha256 `8c526cde…29af`). The registry `main` head carries
**0.2.17** (PR **#3481**, `submit/moderndynamics-0.2.15`, title `Update moderndynamics 0.2.16`,
merged), and **0.2.18** is already queued by the publish helper - its snapshot and changelog were
left untouched. **0.2.19** is the next unused version and is delivered here; nothing was published
or PR'd from this slice.

### Package facts

**`moderndynamics.hmod` 140,597 B, sha256
`620459993f57d5033b9c6cf533da324adf5a2fba7a66cd640b7c5d83c16cc47b`, 146 entries, no
`Cargo.lock`**, deployed by `gh-slice.sh mirror` from run 51006000558 (`package-deployed.txt`);
`verify-sdk-package.py moderndynamics` **1/1**.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 14 frame(s), sha256 bf83f62f628c9c037dcf073e6f0fa33ac32f83a8b71ac8c8e0794a3c4a1dccbc, 89ab04c2ede717782beb6fc1de931f1bab3ecf179de922cc5b033e1bbae38607, d68a44de947c44a2dc000f4f91772995f958c17106a8bbf0f4882f5f8d5fdff2, 1cf7d5e0cf93a801027cee8df1e733b377f11e53f17892893719af5d75b4dfd3, 2fb2ee4cc1488b6f41eb3bd24d87f697d0696b07a01a14fe61a95b6e7c4a7e68, 6a1ce0db8156271f644ca04dbe58d480f02abbde0972f9605ce16b80d03be274, 23c99f4c9075ecb9e5d901e10cc16a8045eb57a22846c9842e0e828800006e14, 86d23d41503c2f4c84bf012eedd2f5a716e5ce54be83b80cacedba97d019182c, e8d24461bfca9a041d824c414af160122574c1494a0bcbcab91ad49a663abbc1, 02de44ed75ee95b73f8d853b1cc45994c691d4ebb601c1cffc137b176824ffcc, 151f20504a6d2691b8996332be2d552e3687fd7a18f0f95e891d3d581b265429, f9c5b80cc13a7bcdbe957af33b1d8121885f2eee3ccfec36410b4a55b31d4e1a, 0d869b66c4b667227afcb848af20974d86b4f2c12ce136994fd5d09e91ea53da, b665db597385ac99515372c90730dfe9c023569174952928686b9537ad7d9c22, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; the final package run 51006000558 and the green acceptance run 51002385833); single backend: no other backend tried

## Slice 21 — the filter mod matching mode (package 0.2.20)

*Written 2026-12-22 at the campaign pin **Horizon `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`** + mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3, launcher 0.2.110.*

**The slice.** Gap 2's remainder after slice 20: the **mod matching mode** (`FilterModMode`, upstream
`ItemCachedFilter`'s mod branch), the next of the filter's matching modes. A saved per-side mode
beside the existing filter slots, read by the existing `Gate` at the same insertion points. Tier
`machines` unchanged: no new block entity, block, item or renderer.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no
Java copied, no jar decompiled; the shallow clone was deleted after the findings; `FINDINGS.md` has
the file list under `## Slice 20 analysis: the filter damage matching mode`):

- `FilterModMode` is `IGNORE_MOD`/`INCLUDE_ALL_OF_MOD`; `ItemAttachedIo` saves it in its config tag
  and `getFilterMod` answers it **without** the advanced-behaviour gate.
- `ItemCachedFilter.isItemListed` reads it: `INCLUDE_ALL_OF_MOD` supersedes the item/NBT sets by
  the listed items' mod ids (their namespaces), so every item of a listed mod matches whatever its
  own id, components or damage. Unlike the damage and similar modes, this one is live at 0.9.6.
- The screen's mod cycle button exists in `CycleSettingButton` but is commented out in
  `ItemAttachedIoScreen` (only the inversion button is added there).

### What the port does now

- `src/runtime.rs` - `FilterMod` (`Ignore` default / `IncludeAll`, `name`, `named`, `allowed`);
  `mod_id(id)` (the namespace, upstream's `getCreatorModId` key); `FilterModes { nbt, damage, mods }`
  (`allowed(advanced)` gates all three); `Filter::accepts_variant` matches by the listed items'
  mod ids when the mode includes them (it supersedes the per-entry comparison, as upstream);
  `UpgradeTotals::filter_mod(saved)` is the gated getter beside `filter_nbt`/`filter_damage`.
- `src/lib.rs` - `filter_mod_at`/`put_filter_mod`/`filter_modes_at`; `Gate` carries the listed
  mod ids and `lists_mod(host, resource)`, and `listed_mod_keys(host, from)` resolves the source's
  matching item keys before the one move path that may not borrow the host (`move_resources`'s
  filter closure); `extract_into_stuffed`'s predicate now receives the host. The pipe saves
  `filter_<side>_mod` (the default drops the key); `/moderndynamics mod <pos> <side>
  <ignore|include_all>` is the harness write path (refused by name for `include_all` without the
  advanced upgrade); `info` prints `mod <side>: <mode>`; the screen has a data slot per side and a
  drawn `mod` button whose press cycles the side.
- Content: `data/moderndynamics/horizon/menu/attachment.json` data slots 42 -> 48
  (`tools/assemble_content.py`, `--check` clean).
- `tools/e2e.sh` - the MOD phase (below).

### Deliberate deviations (mod mode)

| Upstream | Here | Why |
|---|---|---|
| `getFilterMod` is not gated | one saved mode per pipe side, gated by the advanced behaviour | the port's matching modes are one gated family beside the NBT mode (slice 20's damage ruling) |
| the screen's mod cycle button is commented out | `/moderndynamics mod` writes it; the screen draws a button whose press returns a menu button id | the harness cannot press a mod screen's own button; the command is the asserted write path |
| similar matching mode beside it | not ported | the family's remaining mode; recorded gap |

No upstream defect was found in this mode: it is live at 0.9.6 and the port implements its stated
meaning.

### Red -> green

**RED**, hosted run **51013476830** on `test/github-actions-moderndynamics` (the two new rules
before their API existed): `fmt.log` `EXIT:0`; `unit.log` `EXIT:101`, `could not compile
moderndynamics (lib test) due to 23 previous errors`, every one the new symbols' - 18 `error[E0433]`
(`FilterMod` not in scope), 2 `error[E0599]` (`no method named filter_mod`), 2 `error[E0425]`
(`cannot find function mod_id`) and 1 `error[E0560]` (`FilterModes` has no field `mods`). The e2e
job was skipped by the `needs: ladder` gate, the red run's shape.

**GREEN**, hosted run **51020839616**: **52 passed**, 0 failed (was 50; the two new rules are
`the_filter_mod_mode_is_gated_by_the_advanced_upgrade` and
`a_filter_entry_matches_a_stack_by_its_mod_only_in_include_mode`), clippy `EXIT:0` with 0
warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`, the default e2e
`PASS` + `EXIT:0`, the inverted generic leg `SELFTEST=1` failing at the energy phase with
`FAIL: SELFTEST: the machine gained 200 FE through the cable, so the check is alive (selftest, must fail)`
+ `EXIT:1`, and 15 frames captured.

**The final package run 51028825523** rebuilt the package from a branch head carrying the port's
current `LICENSE-NOTICE.md` (a `[skip ci]` commit: `prepare` does not copy that file, the slice-15
trap) and is the source of the delivered bytes below; its ladder and e2e are green too (52 passed,
`SHOT_GATE=PASS` frames=15).

**The family inversion**, hosted run **51023853238** with `selftest_name=mod`: the default leg
green, and the inverted leg fails exactly at the new assertion -
`FAIL: SELFTEST: the mod filter passed exactly the extractor of the listed mod, so the check is alive (selftest: must fail)`
+ `EXIT:1` - so the MOD phase's namespace assertion is fail-capable in game.

Intermediate runs, recorded honestly and **not** the TDD red: **51017663919** failed
`cargo fmt --check` only (three rustfmt diffs in `src/lib.rs`, all applied); **51019077304** failed
to compile with `error[E0277]: the trait bound ItemKey: Ord is not satisfied` (the resolved mod-key
set is a `HashSet`, as `ItemKey` derives `Hash` but not `Ord`).

### Ladder and in-game leg for 0.2.20

Hosted: `test/github-actions-moderndynamics`, acceptance run **51020839616**, Sengi-managed
GitHub runner `sengi-basic-4-ubuntu-2404` (`ROUTE_DECISION backend=sengi kind=full
runner_label=sengi-basic-4-ubuntu-2404`); the family inversion is **51023853238** and the final
package run (the current `LICENSE-NOTICE.md`) is **51028825523**, both on the same runner; logs
mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-51020839616/`](../_shared/evidence/github-actions-probes/moderndynamics/run-51020839616/)
(and `…/run-51023853238/`, `…/run-51028825523/`, `…/run-51013476830/`), the screenshots under
[`../_shared/evidence/moderndynamics/shots-51020839616/`](../_shared/evidence/moderndynamics/shots-51020839616/)
(and `…/shots-51023853238/`, `…/shots-51028825523/`; read-open, then deleted - the manifests and
verdicts stay).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 51013476830, `cargo test` | EXIT:101, the new symbols' missing API |
| unit tests | `cargo test` | 52 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 143,395 B, `BUILD_CMP=identical` (`package-build.log`, `package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.20 (native-mod, format native-1/7ec3f5b…/e59da90…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build 7ec3f5b…` | `7ec3f5b  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`) |
| selftest, family | `SELFTEST=mod` (run 51023853238) | `FAIL: SELFTEST: the mod filter passed exactly the extractor …` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=15` (`shot-gate.txt`) |

### In-game transcript (the MOD phase, from run 51020839616's `e2e-human.log`, abridged)

```
== MOD: a filter includes every item of the mods its list names when told ==
  Item Pipe at 71,100,14: links west,east
  ignore: target 0 extractor, 0 stone; source 1 extractor, 1 stone
  Item Pipe at 71,100,14: ... filter east: moderndynamics:item_pipe; ... advanced east: off; nbt east: respect; damage east: respect; mod east: ignore; upgrade east: none; ...
  Item Pipe at 71,100,14: ... advanced east: on; nbt east: respect; damage east: respect; mod east: include_all; upgrade east: minecraft:comparator x1; ...
  include_all: target 1 extractor, 0 stone; source 0 extractor, 1 stone
  Item Pipe at 48,100,4: ... advanced north: on; nbt north: ignore; damage north: ignore; mod north: include_all; upgrade north: minecraft:comparator x1; ...
  shot: filter-mod.png (the six rows' oversending, NBT, damage and mod buttons, the north row including its mod)
```

What the leg proves that a unit test cannot: the filter lists `moderndynamics:item_pipe` and the
source holds a **different** item of that mod (`moderndynamics:extractor`) plus another mod's item
(`minecraft:stone`); under the default mode nothing moves, the `include_all` write is refused by
name while the side has no comparator and still nothing moves, and after the comparator the
extractor alone passes by namespace (target 1, stone 0) while the stone stays in the source. The
`mod:all` button on the north row of `filter-mod.png` is the visible half.

### Harness lessons (measured this slice)

- **The mod-mode rig needs both sides**: an item of the listed mod that is *not* the listed item
  (so the default's refusal is not just the id's) and an item of another mod (so include_all is
  not "everything passes").
- A pipe one block away joins the network (slice 20's lesson): the DMG rig's pipe was removed
  before this rig's counts were trusted, and the rig asserts `links west,east` first.
- `ItemKey` derives `Hash` but not `Ord`: a resolved key set is a `HashSet`, not a `BTreeSet`.

### Coverage

| family | status |
|---|---|
| `FilterMod` rule (default, names, advanced gating) | **tested** by the unit test |
| `FilterEntry`/`Filter` matching by mod, superseding id/NBT/damage | **tested** by the unit test |
| whitelist one moderndynamics item, source extractor + stone: default moves nothing | **tested** - MOD (`ignore: target 0 extractor, 0 stone; source 1 extractor, 1 stone`) |
| `include_all` refused by name without the comparator, nothing moves | **tested** - MOD (`mod east: ignore` after the refusal) |
| comparator unlocks it; the extractor passes by namespace, the stone does not | **tested** - MOD (`include_all: target 1 extractor, 0 stone; source 0 extractor, 1 stone`) |
| the family inversion `SELFTEST=mod` | **run** - 51023853238 `EXIT:1` at the new assertion |
| the screen's mod button (draw from the data slot) | **tested visually** - `filter-mod.png` |
| the screen's mod button press | **not asserted in game** - no ctl press path on a mod screen; `menu_button` is the server path |
| similar filter mode | **not ported** - the family's remaining mode |

### Gate state

`licence-gate.py` exit 0 (`LGPL-3.0-only status=ported -> dispatchable`); `dispatch-gate.py` exit 0
(`OURS on main … publish an Update, never an Add`). At the gate the manifest was **0.2.19**
(`moderndynamics.hmod` 140,597 B, sha256 `62045999…c47b`), the registry `main` head carries
**0.2.17**, `gh pr list --state open` shows no open moderndynamics PR, and **0.2.18** and **0.2.19**
are already queued by the publish helper - their snapshots and changelogs were left untouched.
**0.2.20** is the next unused version and is delivered here; nothing was published or PR'd from
this slice.

### Package facts

**`moderndynamics.hmod` 143,395 B, sha256
`2a58708bfea58210e1c354a1a122750034cff8e24b34586d76f5ce33a8792e0f`, 146 entries, no
`Cargo.lock`**, deployed by `gh-slice.sh mirror` from run 51028825523 (`package-deployed.txt`);
`verify-sdk-package.py moderndynamics` **1/1**.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 45 frame(s) across runs 51020839616, 51023853238 and 51028825523, sha256 f8c3076ae258420153f2a9c20705c4624e656cf0abdbf427148643b48a6453dc, 29027042bab7fc73d2008ad9f9e690997e24e38423ea1fe27fbf0acd4a9888ba, 683cda6c43f9c8c1cbe104f05af7432adeebca69689c7aff9d9bc18c021b7dfb, bf704965f217ad69bffc2b9c8bb5fd82f93de5ded94719f7b1f6aa9a0c8f57c0, e1964fc11f2dba2105cd539a5900ca6231ed9f39c219648339ebc672a56569d4, 0804af78f1460b587aee034764831a0291fe292a7c64f71ef25e13fa30ab9a33, 5327b0b9284a3c70593a9f442c046ad790f00214b633b3f020dd60931c421d76, 40fdcdb2e59b52c8e1328aa2063fd07983dcaed6145dfae24f3da9078dc701fe, 0b11762b8ff539869fc11c45f87d75a7fc9214c12278fa344b0e720830855aa3, 7a210e46daf349208bc3ddb89371d4dd4ec856a444e7f38ee5e0461036ad512d, 0c6946de61ffe208f0730ab8ccb6b3def67b95f74207642aca92860fe4882f5e, fdaa8e724dcbdc9c5a31dbe7b8dd58db0f2378aab2b4531568aec8e2f846b077, 452b98064fcc830348ef0c37ae72efcd6a89b07556b01d2016e6452b47e9c425, 12921479a316d15095bb69ec35591a870ddd86f2feee6e5bea6073222ac8ea0e, a665019be3e3a74d6af99ccf14563ff0bdc300d00f7f6b59079c923b4d0d7223, 6159f69b3d2ed16a8ceeeefc04be5da2ec5047c286a333a300c5dc0419c52434, e11569fdae57f53356dc75948908cb80ef14f302320aefd0321a345350b2078a, a5245283f121d35aacfe4b976a4761db554f74cbe037126a4f6e093c3c0cabe3, b4d88639e3929f013a84df6b1c6e1f310ec7bedccf6d4bb98448743a50809074, 2edfbeccdd0e55746063fd17cf8d3e3ab1a31a45d5db25d4e334804b047751fd, ff13fe09577fda7ca574c6fa42a06ef1e4b9a933aea2cfcb1d50f0e5074a9671, 3a4692849a7bc7ea354d3875e9c9369a0bb2aa37c284b91ba707b5a94f66e7eb, 2fd039d0270a316a459353dda12b18df0bc29b6f7a589e660e7c79a087b101ac, 49cd0952f4e5767fbee655389459377c2f5da23a59f31bdd8879614a15a25e11, e5a99f19540f06b62c074bb6c75042678ffc0928106aaa07dedae77135d28749, 3ef9928a74a1bfc2d1281ee5c9b6b5c4ff86511ec9e660f0da8360e4b12f0c5a, 154c3947302a70193a71dc8f2d412f22913df754c821a06b32b8302db6486cff, e8992089c0dbb00aeed1bb84a39b3ff4a34f5d64270fad9023a76e051425cdad, 4bff0bb9c130650cdad9d124bea0d5c161c42623572b5a396755b72124c36447, 5ef7b01f856eb80126cbb31f1e4618dcc87c6139a55a92b36da7b23c447e10c0, db8a9fd500912a06c2295f86388f3258c247d8c6877aa332fa5ef9d974dd92d8, 11761966132b2d13c24cc50743fd1d3947684b167dedc9a5c8b0d1d4add44aba, 3b33c08ff4a866e333bf0a55be9aabb3fc6249b294b5117e9b80b7336bd21f9d, e9020c951abe5655465a1af664a0b66dd80864268e2476cb26bf5568215b035b, dc295e05f559ae666a2ae15aa1c71ec8a42c2c9a995a9843a2be45c1a31e97c2, 8a673e0f0fd696157f0ae37bfe7021c596996bfdb774dae22e9dad6c7652b08c, 636573eb23a598742ec0160560cd6f01b7fc44410399471d7d18de8762228ee6, 181ba6ecd4a028322c02bb846d0c788998e2ef8ef92e6ba529bbcaff185411ea, e213d15012aafd64f69b6248fe7e43d2982b8a5ffe219dc0f3b9db311c7f73c6, da9db68794e8880b0961b0a5d7302f5d4b4b39110014544de6e5c55374404dd4, 965be94367f24c86cbd4fd7315192d4afb455109e34166587f6bdb12a3b19ea5, 043d73459ffca9cb8b11a856d408df158ac749fb3c2f23d26eb902a9d69625f7, d3c4fda077973b100ff59a567e07e4447b187206f556ec91fad04bf5161f2ada, 95b1f5d854848fa8c5491346e0f642cf1887aba242709cc49ccdd8ebc2239f9e, 5c7ffbfbf7695c1ac49e1da6a2dd9e681ee64c6b11ae82110bc37de2e9565a13, verdict recorded, PNGs deleted

CI: backend=sengi (ROUTE_DECISION backend=sengi kind=full runner_label=sengi-basic-4-ubuntu-2404); single backend for the acceptance runs: no other backend tried

## Slice 22 — the filter similar matching mode (package 0.2.21)

*Written 2026-12-23 at the campaign pin **Horizon `c666da0ce8ba97d5542e9d321d40f9df10455e29`** + mixins
`4b21053b491513f3991272cca1898e39889de06c`, game 26.3, launcher 0.2.114.*

**The slice.** Gap 2's last remainder after slice 21: the **similar matching mode** (`FilterSimilarMode`,
upstream `ItemCachedFilter`'s unread similar branch), the last of the filter's matching modes. A saved
per-side mode beside the existing filter slots, read by the existing `Gate` at the same insertion points.
Tier `machines` unchanged: no new block entity, block, item or renderer.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no
Java copied, no jar decompiled; the clone was deleted after the findings; `FINDINGS.md` has the file
list under `## Slice 22 analysis`):

- `FilterSimilarMode` is `IGNORE_SIMILAR`/`INCLUDE_SIMILAR`; `ItemAttachedIo` saves it (`filterSimilar`)
  and `getFilterSimilar` answers it **without** the advanced-behaviour gate.
- `ItemCachedFilter.isItemListed` never reads it, the screen's cycle button is commented out, and
  `git log -S filterSimilar` over the full history finds no commit that ever read the field - the
  setting has been dead since it was added with the config UI. The only hint of an intent is an empty
  placeholder comment about an "ore dictionary" search by tags.
- The mode's labels are stack-level ("Include Similar Items" / "Don't Include Similar Items"), and the
  enum sits beside the NBT and damage modes that refine one stack's identity.

### What the port does now

- `src/runtime.rs` - `FilterSimilar` (`Ignore` default / `Include`, `name`, `named`, `allowed`);
  `FilterModes { nbt, damage, mods, similar }` (`allowed(advanced)` gates all four); `FilterEntry::matches`
  returns true by item id alone when the similar mode includes (it supersedes the patch and damage
  comparison); `UpgradeTotals::filter_similar(saved)` is the gated getter beside
  `filter_nbt`/`filter_damage`/`filter_mod`.
- `src/lib.rs` - `filter_similar_at`/`put_filter_similar`; `filter_modes_at` reads all four modes;
  `Gate::accepts` checks similar inside its per-entry loop; the pipe saves `filter_<side>_similar`
  (the default drops the key); `/moderndynamics similar <pos> <side> <ignore|include>` is the harness
  write path (refused by name for `include` without the advanced upgrade); `info` prints
  `similar <side>: <mode>`; the screen has a data slot per side and a drawn `sim` button
  (`SIMILAR_BUTTON` 500) whose press cycles the side.
- Content: `data/moderndynamics/horizon/menu/attachment.json` data slots 48 -> 54
  (`tools/assemble_content.py`, `--check` clean).
- `tools/e2e.sh` - the SIMILAR phase (below) and the `SELFTEST=similar` inversion.

### The c666da0 re-cut

The slice was written at the retired pin `7ec3f5b`, where run **51231545129** was already green
(54 tests, 16 frames, package 144,713 B sha `70cad0d4…`). The pin ruling moved the campaign to
`c666da0`; `ports/tools/repin-port.sh moderndynamics --apply` re-cut the manifest and staged the
c666da0 SDK (the version stayed **0.2.21**, no double bump), and `tools/e2e.sh` was re-pointed from
`horizon-7ec3f5b` to `horizon-c666da0` for its default `CTL`.

The new pin's breaking surface touched three APIs this port uses, all fixed in `src/lib.rs`:

- `ModEnergyBuffer` gained `facing: Option<String>` - the cable declares `None` (the block has no
  direction-valued property; its faces are fixed to the world).
- Screen slots became `ScreenSlot { position, no_item_icon }` - the attachment screen builds them with
  `no_item_icon: None`.
- `block_capability` providers take a six-argument closure ending in `&mut CapabilityOffer<T>` - the
  machine extender now decides presence from the read-only view (`extended_target`/`extends_a_block`;
  `ITEMS` exactly via `has_item_capability`, energy/fluids by "the column ends on a resident non-air
  block", because only items have a read-only presence query) and offers the forwarded handler lazily,
  built with the writable host. `ForwardedEnergy`/`ForwardedResource` hold `Option<Capability<…>>` and
  answer nothing when the column ends on a block without the capability.

`state_for_placement`'s `PlacementContext` also gained `source: PlacementSource`, but this port reads
only `event.state` and `event.fluid`, so it is unaffected.

### Deliberate deviations (similar mode)

| Upstream | Here | Why |
|---|---|---|
| `getFilterSimilar` is not gated | one saved mode per pipe side, gated by the advanced behaviour | the port's matching modes are one gated family beside the NBT mode (slice 20's damage ruling) |
| `ItemCachedFilter` never reads the mode | the port enforces its stated meaning: a listed stack stands for its whole item | AGENTS.md's upstream-defect rule: a port is judged by the behaviour the mod means, and the labels describe the stack |
| the screen's similar cycle button is commented out | `/moderndynamics similar` writes it; the screen draws a button whose press returns a menu button id | the harness cannot press a mod screen's own button; the command is the asserted write path |
| a tag-based reading (the placeholder mentions the "ore dictionary") | not implemented | the pin exposes no item-tag surface to a native mod, and the labels describe the stack, not the tag set (`FINDINGS.md`) |

### Upstream defects fixed

`FilterSimilarMode` is saved by `ItemAttachedIo` and never consulted by `ItemCachedFilter`, and no
commit in the full history ever read it - a dead setting (like oversending before slice 18). The port
implements the mode's documented meaning instead of reproducing the defect: with `include`, a filter
entry matches every stack of its item whatever the components or damage. A user notices that the
setting now does what its label says. It is worth an upstream report (the setting does nothing
upstream); none was filed from this slice.

### Red -> green

**RED** (old pin, the family's failing-first run): **51042219043** on
`test/github-actions-moderndynamics`: `fmt.log` `EXIT:0`; `unit.log` `EXIT:101`,
`could not compile moderndynamics (lib test) due to 21 previous errors`, all of the new symbols'
(E0433 `FilterSimilar` not in scope, 2 x E0599 `no method named filter_similar`, 1 x E0560
`FilterModes` has no field `similar`); the e2e job was skipped by the `needs: ladder` gate.

**GREEN** (the c666da0 acceptance run): **51347415688**: **54 passed**, 0 failed, clippy `EXIT:0`
with 0 warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`
(`c666da0  made for`), the default e2e `PASS` + `EXIT:0`, the inverted generic leg `SELFTEST=1`
failing at the energy phase with `FAIL: SELFTEST: the machine gained 200 FE through the cable, so the
check is alive (selftest, must fail)` + `EXIT:1`, and 16 frames captured.

**The family inversion**, run **51350983071** (`selftest_name=similar`): the default leg green, and
the inverted leg fails exactly at the new assertion -
`FAIL: SELFTEST: the similar filter passed the plain stone, so the check is alive (selftest: must fail)`
+ `EXIT:1`.

Intermediate runs, recorded honestly and **not** the TDD red: old pin - 51039870021, 51041072064 and
51230907980 failed `cargo fmt --check` only, and 51231545129 was green; new pin after the re-cut -
51341307578 failed to compile with the pin's five errors above, 51344221043 failed
`cargo fmt --check` only, and 51345158372 was cancelled by the next push.

### Ladder and in-game leg for 0.2.21

Hosted: `test/github-actions-moderndynamics`, acceptance run **51347415688** (GitHub-hosted
`ubuntu-24.04`; `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`), family inversion
**51350983071** (same runner); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-51347415688/`](../_shared/evidence/github-actions-probes/moderndynamics/run-51347415688/)
(and `…/run-51350983071/`), the screenshots under
[`../_shared/evidence/moderndynamics/shots-51347415688/`](../_shared/evidence/moderndynamics/shots-51347415688/)
(and `…/shots-51350983071/`; read-open, then deleted - the manifests and verdicts stay).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 51042219043, `cargo test` | EXIT:101, the new symbols' missing API |
| unit tests | `cargo test` | 54 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 145,920 B, `BUILD_CMP=identical` (`package-build.log`, `package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.21 (native-mod, format native-1/c666da0…/4b21053…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build c666da0…` | `c666da0  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`) |
| selftest, family | `SELFTEST=similar` (run 51350983071) | `FAIL: SELFTEST: the similar filter passed the plain stone …` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=16` (`shot-gate.txt`) |

### In-game transcript (the SIMILAR phase, from run 51347415688's `e2e-human.log`, abridged)

```
== SIMILAR: a filter treats a listed stack as its whole item when told ==
  Item Pipe at 71,100,15: links west,east
  ... filter east: stone[nbt]; ... advanced east: off; nbt east: respect; damage east: respect; mod east: ignore; similar east: ignore; upgrade east: none; ...
  ignore: target 1, source 1
  target data: ... {components: {"minecraft:custom_name": '"Named"'}, count: 1, Slot: 0b, id: "minecraft:stone"} ...
  source data: ... {count: 1, Slot: 1b, id: "minecraft:stone"} ...
  ... advanced east: on; ... similar east: include; upgrade east: minecraft:comparator x1; ...
  include: target 1, source 0
  target data: ... {count: 1, Slot: 0b, id: "minecraft:stone"} ...
  Item Pipe at 48,100,4: ... similar north: include; ...
  shot: filter-similar.png (the six rows' oversending, NBT, damage, mod and similar buttons, the north row including similar items)
```

What the leg proves that a unit test cannot: the filter whitelists one **renamed** stone and the source
holds a renamed and a plain stone; under the default mode only the renamed one moves (the target's
saved data carries `custom_name`, the source's remainder does not), the `include` write is refused by
name while the side has no comparator and nothing more moves, and after the comparator the plain stone
passes by item id alone (the target's data has no `custom_name`, the source is empty). The `sim:inc`
button on the north row of `filter-similar.png` is the visible half.

### Harness lessons (measured this slice)

- The similar rig needs a listed stack whose component patch differs from the other stack's (a renamed
  vs a plain stone), so the default's refusal is the patch's and the include leg's pass is the id's.
- A pipe one block away joins the network (slice 20's lesson): the MOD phase's pipe at 71,100,14 was
  removed before this rig's counts were trusted, and the rig asserts `links west,east` first.

### Coverage

| family | status |
|---|---|
| `FilterSimilar` rule (default, names, advanced gating) | **tested** by the unit test |
| `FilterEntry`/`Filter` matching by item id alone in include mode | **tested** by the unit test |
| whitelist one renamed stone, source renamed + plain: default moves the renamed one only | **tested** - SIMILAR (`ignore: target 1, source 1`; target `custom_name`, source without) |
| `include` refused by name without the comparator, nothing moves | **tested** - SIMILAR (`similar east: ignore` after the refusal) |
| comparator unlocks it; the plain stone passes by item id | **tested** - SIMILAR (`include: target 1, source 0`; target without `custom_name`) |
| the family inversion `SELFTEST=similar` | **run** - 51350983071 `EXIT:1` at the new assertion |
| the screen's similar button (draw from the data slot) | **tested visually** - `filter-similar.png` |
| the screen's similar button press | **not asserted in game** - no ctl press path on a mod screen; `menu_button` is the server path |

### Gate state

`licence-gate.py` exit 0 (`LGPL-3.0-only status=ported -> dispatchable`); `dispatch-gate.py` exit 0
(`OURS on main … publish an Update, never an Add`). At the gate the manifest was **0.2.21**
(`moderndynamics.hmod` 144,713 B, sha256 `70cad0d4…`, built at the retired pin). The registry `main`
head carries **0.2.20** (0.2.18-0.2.20 merged since slice 21), `gh pr list --state open` shows no open
moderndynamics PR, and no snapshot or changelog was touched. **0.2.21** is the next unused version and
is delivered here; nothing was published or PR'd from this slice.

### Package facts

**`moderndynamics.hmod` 145,920 B, sha256
`3384aec4f08004773e42435758ab5b04cca04236517277d4f66b9832f87524fe`, 146 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` from run 51347415688 (and byte-identically from 51350983071;
`package-deployed.txt`); `verify-sdk-package.py moderndynamics` **1/1**.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 32 frame(s), sha256 757fb53fa0dc9ee2675a73ea6082988fd3670260bfc797b9cb62d200ce187791, 18a7d0644b975903fe77dc11c8fd0b513621c36192e9591a94825ca80145b8f2, 75eaf06230e01bf3194738ebd2206607507a5845ca19defdf502ffccc99c1b15, c7df58aff19adf7a97623595faf82d42f8571f38c5b9a545576918b033bc1730, 92f60f0088634deceaa49d85abcc13d9920ce64f87d94e77bc314a63235cc3f1, 5181c0c73120add0502f68373d42999fdbf35e2822a80a92ebf380e1e567984d, f30dadc620a860eb3d4cfcb01ac1b3a63a942fc2a8bf173380e7bf895f66685b, ace0c790625081d745f33a81e076f14450f75a94b8a680f5b52ff24bba80e710, 41d057cb70fa7b1dac9a345fd6617314742ced1cad78a2c9b26bdc60b5e8f1ea, 66db62d460b02722b962dadbf8925cf10f660742801505702c5b909c0d3ab114, 33aab964ab0a09fdbb126eb4588ba6503bcff6eb02e03d30974c89643e8bc1cd, 8e7b3efec28ae6db50d0922cdaeb89cd28cf62777938147922a462f09b48ee38, f09dfda4740a2ee7e949f8784a95b8ecf262f6459ce242ac6d8debb183c73714, 7df0e64b56e0d9056319924a45fa1585c407df077c36d5000bd310b09401820b, 5ef9d3bea82847e3942d74060b0320a2f28d4de1c46f547860811d2775b8ef3b, fbd792c860dd1a2fbbc04c39c68bcb8fada4ad5def562fe29cab602bec589445, e34ae43f6bffca6402dfa176729a36a8d718335410d05626c1a0299255ba97e3, 9f9935af9bc53c4e17002e7c5efb4eaf5c58c66b94d8afad88e802810d8bf641, 3dd00c03cb441b6532f625070c8b2fa71ce40e5f12e7218ab09011e38edd2e4a, f758b9fa028c899f8257864553e9b8d11a6a4122afd530b07d9ab05676a23cc3, 03de7fb314c5b74a5ea665c87fb945b10a69ec165ae1d3b661f739263578769e, 1a3542a96a2365c44b47646ffc01e14a506a507916cc8050f9cbffb08ae8acb2, e110003d3ba46cf1f48e19801e27b78382859a452c0cce460a40cd5dececae34, 020eb908f1c5ce1274722fbf4f10cdd75cfdc083bf1a21d460f67dbaa2b4e074, 2e7ca3a1fb42c018994e70634fcdf3094e0799e167b1949483a760e9b71b6cdb, db6c9dee0dbe3f05540aa2cd244d111595c036c48402cbfd416e6801b3001618, bdabf02488b0d2fa675025c23cc95955b397b9a22bdad78ee729db0dcc0f527f, 080fbe3956a00692698df8e70d318983d8d617c8d3dc148643ab2e42aba749c7, 1ec8fd00b4e2b463d725af0a6e5476d8cca4f26b7ebd7ffee76386289f1b8a3b, fb1576a32cdd18b3dc7ae97038a0da0704316c14d6e2695c6a030799dbe3d9e7, 740796a2664a26014c6b2cbd514c884e1a7a3ce484195178b45fa25558dd9f45, 2b1275faf83ec73b4398a99e6e12bcfd930b2ec80f00b62bbc9630a8bb64e4f2, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 23 — the debug tool (package 0.2.22)

*Written 2026-12-23 at the campaign pin **Horizon `c666da0ce8ba97d5542e9d321d40f9df10455e29`** + mixins
`4b21053b491513f3991272cca1898e39889de06c`, game 26.3, launcher 0.2.114.*

**The slice.** Gap 5's debug tool: *"the JEI/EMI/REI/Jade plugins, the debug tool and the config"*. The
**debug tool** is ported; the viewer plugins and the config stay gaps. Tier `machines` unchanged: one
item, one readout on the pipe's existing use path, no new block entity, block or renderer.

### Upstream behaviour the slice implements

Read from `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6; no
Java copied, no jar decompiled; the clone was deleted after the findings). Files read:
`debug/DebugToolItem.java`, `network/NetworkCache.java`, `network/energy/EnergyCache.java`,
`network/fluid/FluidCache.java`, `init/MdItems.java`, `util/MdItemGroup.java`,
`data/ModelsProvider.java`; recorded in `FINDINGS.md` under `## Slice 23 analysis: the debug tool`.

- `DebugToolItem.useOn`: only on a `PipeBlockEntity` with a player. The server half builds one chat
  message from every host's network node at the pipe: each node's cache debug info, or
  `No node found.` when none resolves, then `displayClientMessage(…, false)` and `CONSUME`.
- `NetworkCache.appendDebugInfo` prints the cache's class name, `Combined` and `Number of nodes`;
  the energy cache adds its stored/max energy, the fluid cache its variant/amount/capacity (its
  `no item storage` line for an empty fluid cache is an upstream copy-paste message, recorded and not
  reproduced).
- The tool is a plain item (stack 64), **excluded from the creative tab** by `MdItemGroup`, with
  **no recipe**.

### What the port does now

- `src/runtime.rs` - `debug_readout(title, origin, pipes, endpoints)`: the `Debug: <title> at x,y,z`
  header, then `node x,y,z` per pipe of the network and `endpoint x,y,z face` per inventory endpoint,
  or `no node` when the pipe is alone in its network (an endpoint beside it is still listed). Pure,
  and unit-tested.
- `src/lib.rs` - `DEBUG_TOOL` and `debug_lines_at(host, level, pos, medium)`: it reads the pipe's
  saved attachments and blacklist, walks the network with the same `network_of` an operation uses,
  resolves its `endpoints`, and returns the runtime's lines. The debug tool is handled in the pipe's
  `use_item_on` beside the wrench (`tell` to the clicking player, `InteractionResult::Success`), and
  `/moderndynamics debug <pos>` prints the same lines for a named pipe (the harness path, level 0
  like `info`: it only reads).
- Content: `moderndynamics:debug_tool` item declaration, its 26.3 item definition and model, a
  **drawn** texture (`tools/gen_textures.py`, `debug_face()`: a brass magnifying glass on the steel
  field), and the lang key. **No creative-tab entry and no recipe**, as upstream.

### Deliberate deviations (debug tool)

| Upstream | Here | Why |
|---|---|---|
| prints the cache's class name, `Combined` and `Number of nodes` | prints the network's pipe positions and inventory endpoints | the port has no cached network object; its network is a bounded walk, and the positions are what a debugger wants from it |
| `No node found.` only when no host resolves a node | `no node` whenever the pipe is alone in its network | the brief's contract; a lone pipe's cache is itself, so the honest reading of "no node" is "nothing beside it" |
| works on every pipe host, energy cables included | the item and fluid pipes (the pipe block's `use_item_on` part) | the cable block entity has no use part yet; a cable readout is a recorded gap |
| the chat message is the only readout | plus `/moderndynamics debug <pos>` | the harness path for what the click gives (the port's attach/detach precedent) |

### Upstream defects fixed

None in this family: the debug tool's behaviour at 0.9.6 is self-consistent. The fluid cache's
`no item storage` message for an empty fluid cache is an upstream copy-paste line, recorded in
`FINDINGS.md` and not reproduced (the port prints no cache object at all).

### Red -> green

**RED**, hosted run **51382498386** on `test/github-actions-moderndynamics` (the two new rules before
their API existed): `fmt.log` `EXIT:0`; `unit.log` `EXIT:101`, `could not compile moderndynamics
(lib test) due to 3 previous errors`, all `error[E0425]: cannot find function debug_readout in this
scope`. The e2e job was skipped by the `needs: ladder` gate, the red run's shape.

**GREEN**, hosted run **51392800675**: **56 passed**, 0 failed (was 54; the two new rules are
`a_debug_readout_names_every_node_and_endpoint` and `a_lone_pipe_names_no_node`), clippy `EXIT:0`
with 0 warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`, the default e2e
`PASS` + `EXIT:0`, the inverted generic leg `SELFTEST=1` failing at the energy phase with
`FAIL: SELFTEST: the machine gained 200 FE through the cable, so the check is alive (selftest, must fail)`
+ `EXIT:1`, and 16 frames captured.

**The family inversion**, run **51400267608** (`selftest_name=debug`, dispatched as
`workflow_dispatch` because the helper reuses a push twin on the same sha): the default leg green,
and the inverted leg fails exactly at the new assertion -
`FAIL: SELFTEST: the debug readout listed the endpoint endpoint 52,100,-6 east, so the check is alive (selftest: must fail)`
+ `EXIT:1`.

Intermediate runs, recorded honestly and **not** the TDD red: **51384924267** failed
`cargo fmt --check` only (one rustfmt diff in the new test, applied); **51386022231** ran the whole
ladder green (56 tests, the package built and deployed) but its e2e failed at the new phase's
cleanup loop - `tools/e2e.sh: line 227: $4: unbound variable` - because `set_block` takes
`X Y Z BLOCK` and the loop passed `X Z` tuples; the loop now passes all four.

### Ladder and in-game leg for 0.2.22

Hosted: `test/github-actions-moderndynamics`, acceptance run **51392800675** (GitHub-hosted
`ubuntu-24.04`; `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`), family
inversion **51400267608** (same runner); logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-51392800675/`](../_shared/evidence/github-actions-probes/moderndynamics/run-51392800675/)
(and `…/run-51400267608/`, `…/run-51386022231/`, `…/run-51382498386/`), the screenshots under
[`../_shared/evidence/moderndynamics/shots-51392800675/`](../_shared/evidence/moderndynamics/shots-51392800675/)
(and `…/shots-51400267608/`; read-open, then deleted - the manifests and verdicts stay).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 51382498386, `cargo test` | EXIT:101, `cannot find function debug_readout` (`unit.log`) |
| unit tests | `cargo test` | 56 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 148,500 B, `BUILD_CMP=identical` (`package-build.log`, `package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.22 (native-mod, format native-1/c666da0…/4b21053…, for 26.3)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build c666da0…` | `c666da0  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`) |
| selftest, family | `SELFTEST=debug` (run 51400267608) | `FAIL: SELFTEST: the debug readout listed the endpoint endpoint 52,100,-6 east …` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=16` (`shot-gate.txt`) |

### In-game transcript (the DBG phase, from run 51392800675's `e2e-human.log`, abridged)

```
== DBG: the debug tool prints the network it belongs to, and no node on a lone pipe ==
  Item Pipe at 51,100,-6: links west,east
  Item Pipe at 52,100,-6: links west,east
  debug readout:
    node 51,100,-6
    node 52,100,-6
    endpoint 52,100,-6 east
  command readout:
    node 51,100,-6
    node 52,100,-6
    endpoint 52,100,-6 east
  lone pipe readout:
    no node
```

What the leg proves that a unit test cannot: a right-click with the tool in hand reaches the pipe's
`use_item_on` and answers on the player's chat with the live network - both pipe positions of a
two-pipe network and the one inventory endpoint (52's east chest; 51's west side is the extractor's
and is never an endpoint) - while the same tool on a pipe with nothing beside it says `no node`. The
command prints the same lines for a named pipe. `SELFTEST=debug` inverts the endpoint check and the
run fails, so the assertion is fail-capable in game.

### Harness lessons (measured this slice)

- **`set_block` takes `X Y Z BLOCK`**: a cleanup loop over `"X Z"` pairs hit `$4: unbound variable`
  (run 51386022231). Pass all four, or use `block_at X Z BLOCK`.
- **The debug readout is one multi-line chat message**: `readout_after` anchors on its header line and
  stops at the next message, because `ctl messages` lists chat newest first and an older readout's
  node lines would otherwise join the window.
- **A pipe's south face is clickable when no chest stands there**: the rig keeps the clicked side
  clear and stands the player south of it.

### Coverage

| family | status |
|---|---|
| `debug_tool` item: declaration, model, drawn texture, lang | **tested in game** - give + select (`select_given`), then the readouts below |
| right-click a two-pipe network with an extractor: both pipe positions + the endpoint | **tested** - DBG (`node 51,100,-6`, `node 52,100,-6`, `endpoint 52,100,-6 east`) |
| lone pipe: no node | **tested** - DBG (`no node`, zero node lines) |
| `/moderndynamics debug <pos>`: the same lines for a named pipe | **tested** - DBG (command readout) |
| the family inversion `SELFTEST=debug` | **run** - 51400267608 `EXIT:1` at the endpoint assertion |
| creative tab entry, recipe | **not ported deliberately** - upstream excludes the tool from the tab and ships no recipe |
| a readout on the energy cables | **not ported** - the cable block entity has no use part yet |
| JEI/EMI/REI/Jade plugins, config | **not ported** - gap 5's remainder |

### Gate state

`licence-gate.py` exit 0 (`LGPL-3.0-only status=ported -> dispatchable`); `dispatch-gate.py` exit 0
(`OURS on main … publish an Update, never an Add`). The registry `main` head carries **0.2.21**,
`gh pr list --state open` shows no moderndynamics PR, and no snapshot or changelog was touched.
**0.2.22** is the next unused version and is delivered here; nothing was published or PR'd from this
slice.

### Package facts

**`moderndynamics.hmod` 148,500 B, sha256
`0b3dd40e02473e1a701006933523b9239544dea803c7fcea526a81717148d099`, 150 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` from run 51392800675 (and byte-identically from 51400267608 and
51386022231; `package-deployed.txt`); `verify-sdk-package.py moderndynamics` **1/1**;
`check_provenance.py --check` = **150 packaged files; 0 identical to a jar entry**.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 32 frame(s) across runs 51392800675 and 51400267608, sha256 6d6b668e7da2623129affb5cf41b6b8c5530e4647a3aa4e984838bd6a9313c49, 8023b1595fd1b6bd4b12af4940be0548264b823051a68e62380126c9e76e99e5, 4d62adc7015d39a653e4e908c7449e66443dedeb8d97f1685609891c40466ad3, 4ea9689f402222974e299d040c0949868cac370592ee55aa75e4e3d6444c0d5a, 3115adc0554c78f75c5a396547f828062371925afee9d3fa8691ec5035f42e48, 16c6db3142364362c2f8fd7288820a1af01597990c7874691bdfc01b4a00e844, b44df4233792e4a049c6ded89c69912417640edc96424f52452fb3401335ab52, 3c81422c4b8ed8c709948a4a68fa504fe89d5cd6f00d9b7fe6c3b95d72c32d78, ade0e2dad06da808f62361a6941c35a14b6f3ddbce045ec99af84057e8dfcec9, 6ead804fe6134e0356a497771b0c31c8151d7c50871e70906b4365ec683451e9, bdabf02488b0d2fa675025c23cc95955b397b9a22bdad78ee729db0dcc0f527f, da02c65d56dbe39fa341707926f042f84d9c20b185864df5609ac046a61af1ce, 28deb7bbb1a90aa321ae02555f23cf838e8168e7b283fcb0f110ec0ac898b6b0, dede48c43f87c109b7c625af3e69253da1513503fd3411d19d15cbd7912cd643, a82b2ac42d5b77e441ffed498883b403857796b00d27aa053203d6ae89e16543, 55fe6d62e531e588daaee80e831bd083fe7523c2356491f1b215c040009c7412 (51392800675); 895b7c88d1813e510cac2d01aba7634aa7636c5b5ccbc11e95034a4746207957, fced8977d016677d185458c699807b93d6e60dec4a65578a536b340967ae5f80, c1617f296db6cceec85f3a9d9e74300f87a52b1e1d5f4b11b1b673117c21f62c, 280f12449e49aa34e719b8b1a93ad9ad9cb39e7af3d756444b0e23a78ee404bc, 65f604c04ba4a9d91bd16863900b3380489b6376ca3c8d524137875cad0414d8, 0c099eda26a92f2cf6b0869cdcd91f0f13e0db7ab851d18ca3da8e4e20733d78, 35d1a40e913a17e4ff239f8c65ca141b86feea5968fff3962bb67a3fa352b118, 3c81422c4b8ed8c709948a4a68fa504fe89d5cd6f00d9b7fe6c3b95d72c32d78, 367133e9d78381e5884178b61a043578e1c9b388be762dfc8aed386321d88033, c5005788d205362a0f68b20bcd9d1ccc7024ec6996feb9f3cb9bb44d63040387, 96ab034ce41b5d6c0652945a99c2cb811826099a7714267e35cecaf2a373523c, 26245e604987f92fd8065171be1f156150385477853db4daa0dd5a5d34431942, 189381efa7b98dc18b7ba13ef4be21a90f22c0a3d9d48b99d2f109c5184f960e, 41396afa274b0f73a9a186852f7a1a513e147c8ead62ae2da27346c145eda98f, f954e7a467f72423430370ee87f3bdf3ffceeb6ef8b2bb3afc1e5c6a5830b385, 7d6df7f2a6a0ab1020cb07bfc32b0969688064d0f3f520337ce55c8d15d8fe27 (51400267608), verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 24 — the debug tool on energy cables (package 0.2.23)

*Written 2026-12-23 at the campaign pin **Horizon `c666da0ce8ba97d5542e9d321d40f9df10455e29`** + mixins
`4b21053b491513f3991272cca1898e39889de06c`, game 26.3, launcher 0.2.114.*

**The slice.** Slice 23's `## Next slice`: the cable readout its coverage table recorded as *"a
readout on the energy cables | not ported - the cable block entity has no use part yet"*. The
**debug tool** now reads the five energy cables as it reads the pipes. Tier `machines` unchanged:
one use part on the existing cable block entity, no new block, item or renderer.

### Upstream behaviour the slice implements

From `Technici4n/Modern-Dynamics` at `e8e40f02966406acca712fbd36ee847f70bd528e` (tag 0.9.6), read in
slice 23 (no Java copied, no jar decompiled): `DebugToolItem.useOn` acts on every
`PipeBlockEntity` with a player, and the energy cables are `PipeBlockEntity` hosts upstream; the
server half prints each host's network node cache info, and `EnergyCache.appendDebugInfo` adds its
stored and maximum energy. This slice needed no new upstream read; the file list is in
`FINDINGS.md` under `## Slice 23 analysis: the debug tool` and the clone stays deleted.

### What the port does now

- `src/runtime.rs` - `cable_debug_readout(tier, origin, network, machines)`: `debug_readout`
  with the `Energy Cable (<tier>)` header and every machine side (the cable position and the face
  that reaches the machine) as an `Endpoint`. Two new unit tests:
  `a_cable_debug_readout_names_every_cable_and_machine_side`, `a_lone_cable_names_no_node`.
- `src/lib.rs` - `cable_machine_sides` (the machine sides, split out of `cable_endpoints`, which
  now maps them to their handlers), `cable_debug_lines_at` (the tier from the block id, then the
  same `cable_network` walk and machine-side scan an energy operation uses), the debug-tool branch
  in `Cable`'s `use_item_on`, and `/moderndynamics debug <pos>` now reads a cable as well as a pipe.
- Version **0.2.23** (`horizon-mod.toml` + `Cargo.toml`); the manifest description and `README.md`
  name the cable readout. No content file changed.

### Deliberate deviations (cable debug)

| Upstream | Here | Why |
|---|---|---|
| the cache's class name, `Combined`, `Number of nodes` and the energy cache's stored/max energy | the network's cable positions and machine sides | the port has no cache object; slice 23's deviation, extended to the cables |
| `No node found.` only when no host resolves | `no node` whenever the cable is alone in its network | slice 23's reading: a lone cable's cache is itself |

### Red -> green

**RED**, hosted run **51428415687** on `test/github-actions-moderndynamics`: `fmt.log` `EXIT:0`;
`unit.log` `EXIT:101`, `could not compile moderndynamics (lib test) due to 2 previous errors`, both
`error[E0425]: cannot find function cable_debug_readout in this scope`. The e2e job was skipped by
the `needs: ladder` gate, the red run's shape.

**GREEN**, hosted run **51434190057**: **58 passed**, 0 failed (was 56; the two new rules above),
clippy `EXIT:0` with 0 warnings, the package built twice byte-identically, `check`/`fits` `EXIT:0`
(`c666da0  made for`), the default e2e `PASS` + `EXIT:0`, the inverted generic leg `SELFTEST=1`
failing at the energy phase with `FAIL: SELFTEST: the machine gained 200 FE through the cable, so
the check is alive (selftest, must fail)` + `EXIT:1`, and 16 frames captured (`SHOT_GATE=PASS`).

Intermediate run, recorded honestly and **not** the TDD red: **51430510298** had the ladder green
(58 tests, package built and deployed) but its e2e failed at the cable command assertion (`FAIL:
the cable debug command did not name both cables of the network`): the item readout and the
command readout were both on cable 60, and `readout_after` re-enters on a second identical header,
so the command's window held both readouts; the command now runs on 61.

**The family inversion** (`SELFTEST=debug`): FAMILY-INVERSION-PENDING

### Ladder and in-game leg for 0.2.23

Hosted: `test/github-actions-moderndynamics`, acceptance run **51434190057** (GitHub-hosted
`ubuntu-24.04`; `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`), family
inversion FAMILY-INVERSION-RUN-PENDING; logs mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-51434190057/`](../_shared/evidence/github-actions-probes/moderndynamics/run-51434190057/)
(and `…/run-51428415687/`, `…/run-51430510298/`), the screenshots under
[`../_shared/evidence/moderndynamics/shots-51434190057/`](../_shared/evidence/moderndynamics/shots-51434190057/)
(read-open, then deleted - the manifest and the verdict stay).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| runtime RED | run 51428415687, `cargo test` | EXIT:101, `cannot find function cable_debug_readout` |
| unit tests | `cargo test` | 58 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 149,238 B, `BUILD_CMP=identical` |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.23 (native-mod, format native-1/c666da0…/4b21053…, for 26.3)`, EXIT 0 |
| fits | `cargo horizon-mod fits --build c666da0…` | `c666da0  made for`, EXIT 0 |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=16` (`shot-gate.txt`) |

### In-game transcript (the DBGC phase, from run 51434190057's `e2e-human.log`)

```
== DBGC: the debug tool prints a cable network, and no node on a lone cable ==
  cable debug readout:
    node 60,100,-6
    node 61,100,-6
    endpoint 61,100,-6 east
  cable command readout:
    node 60,100,-6
    node 61,100,-6
    endpoint 61,100,-6 east
  lone cable readout:
    no node
```

What the leg proves that a unit test cannot: a right-click with the tool in hand reaches a
**cable** block entity's use part and answers on the player's chat with the live LV network - both
cable positions and the one machine side (the MV cable at 62 is an energy handler, so 61's east face
is the endpoint) - while the same tool on a lone cable says `no node`; the command prints the same
lines for a named cable. `SELFTEST=debug` inverts the cable endpoint check and the run fails, so the
assertion is fail-capable in game.

### Harness lessons (measured this slice)

- **`readout_after` re-enters on a second identical header**: two readouts of the same block join
  one window (measured in 51430510298); run the second readout on another member of the network.
- The pipe DBG inversion now uses `SELFTEST=pipe`; the family's newest assertion (the cable) owns
  `SELFTEST=debug`, because one marker inverts one phase and the harness exits at the first
  inverted failure.

### Coverage

| family | status |
|---|---|
| debug tool on an energy cable, right-click: both cables of a two-cable network + the machine endpoint | **tested** - DBGC |
| lone cable: no node | **tested** - DBGC |
| `/moderndynamics debug <pos>` on a cable | **tested** - DBGC |
| the family inversion `SELFTEST=debug` | FAMILY-INVERSION-COVERAGE-PENDING |
| the cable readout's energy (upstream's cache stored/max) | **not ported** - deviation: the port prints positions and machine sides |
| JEI/EMI/REI/Jade plugins, config | **not ported** - gap 5's remainder |

### Gate state

`licence-gate.py` exit 0 (`LGPL-3.0-only status=ported -> dispatchable`); `dispatch-gate.py` exit 0
(`OURS on main … publish an Update, never an Add`). Registry `main` carried **0.2.22**
(`moderndynamics.hmod` 148,500 B, sha256 `0b3dd40e…`), `gh pr list --state open` showed no
moderndynamics PR, and no snapshot or changelog was touched. **0.2.23** is the next unused version
and is delivered here; nothing was published or PR'd from this slice.

### Package facts

**`moderndynamics.hmod` 149,238 B, sha256
`edb74590dbb50d08e70486ba8ca977b11217c43454438b75374f1b884189930f`, 150 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` from run 51434190057 (`package-deployed.txt`); the ladder built it
twice (`BUILD1_SHA256` = `BUILD2_SHA256` = `PACKAGE_SHA256`); `verify-sdk-package.py moderndynamics`
**1/1**.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 16 frame(s), sha256 9a32babc81529ca9176e1230453ab8215317760bb080dfa576c0177321971926, 7bc7468044788b4a45b3cca2bbc11811f0f58f9ce59700867f75ad018060dc57, 2b0d3a5d2a15baed848858d49c0e87c99935f1cd414f4d3e9ff0a1681f0e2df3, 9afd2a61ca91c380ec73725b259c74b5bd3920c3bf0fc4331fa77a9151a91a25, 5c94f0171c1a8c5d95a49b3e02a77254ea2a776cad18d001c936ccc35c5f68b6, b30ca974a79cc369a4452fe758b7daaf1c3c902396150796e755d534a03e1171, 877e8bd66df8bc8474b97eb5175b75d03a0e20d2706f855806f325ad05e93a6f, 3c81422c4b8ed8c709948a4a68fa504fe89d5cd6f00d9b7fe6c3b95d72c32d78, 486b8bc3c8f74211c6235a03a5229d646867402fe558911d0a4fc6830e567a2e, 26304aea09d14423664b5877187ce1a9c7b1665cce8010e4ad89273bd27fa43e, 32d0f090c486c3475d124f24804e003ad892a052b8f2388691203f0dc1ec9975, fb8ea35f12993451ef54bd73bb08d083a84f3b2384c4591a5f726cc47ea1f6cc, a0838d989debc49f5f62bbbbcd4c2ff86fc38b3ab1ff9f7ce29dda28517796ee, f0078dc193cedd7efd363375223afc81c9225e27df66fa8157133820807645a0, 4a001a5030b52b8337b7c8a6f78d6d768ef029a2ab86e59296f970b789f02e9e, 6ca91a6e0bfbdc1ea5be080e36bbf19bc85959d422ae5d27e5faebc17fe68de9, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

## Slice 25 — the pin re-cut to ee172b7 (game 26.4.1) and the cable debug readout re-proved (package 0.2.24)

*Written 2026-12-24 at the campaign pin **Horizon `ee172b7b26ebc080a62d0914363e5e3c4de68c84`** + mixins
`4b21053b491513f3991272cca1898e39889de06c`, launcher 0.2.123, game 26.4.1.*

**The slice.** The pin moved mid-flight (owner ruling 2026-12-24, `var/migration/brief-repin-ee172b7-adoption.md`):
`c666da0` + game 26.3 is retired. This slice re-cut the port to `ee172b7` / mixins `4b21053b` / game 26.4.1
(`ports/tools/repin-port.sh moderndynamics --bump patch --apply` → 0.2.24), ported the SDK's breaking
surface, re-proved the cable debug readout (the brief's contract: right-click an LV cable of a two-cable
network beside an MV machine cable lists both cable positions and the machine endpoint; a lone cable prints
`no node`; `SELFTEST=debug` inverts the endpoint line), and fixed one 26.4 engine regression the re-cut exposed.

### What changed (0.2.24)

- **Re-cut:** `horizon-mod.toml` `[native]` → `game = "26.4.1"`, `horizon = "ee172b7b26ebc080a62d0914363e5e3c4de68c84"`,
  `mixins = "4b21053b491513f3991272cca1898e39889de06c"`, `version = "0.2.24"`; `Cargo.toml` 0.2.24; `.horizon/sdk/`
  staged from `ports/_shared/sdk/ee172b7/`; `README.md` pin line; `tools/e2e.sh` `CTL` default
  `ports/_shared/bin/horizon-ee172b7/horizon-ctl`, `RES` default `.../horizon-client/26.4.1`.
- **SDK `ee172b7` breaking surface (3 fixes):**
  - `mod_api::ScreenSlot` is removed (26.4 `Screen.slots` is `Vec<Option<[f32; 2]>>`; icons moved to
    `ScreenExtras`): the attachment screen now pushes `Some([x, y])` positions (no empty-slot icons, as before).
  - `ModEnergyBuffer.facing` is removed: the cable battery no longer sets it (its faces were already fixed).
  - `Registrar::block_capability` is back to the 4-argument provider `(host, side, state, entity)`; the
    discoverable form is `block_capability_offer` with the 6-argument `(level, pos, side, state, entity, offer)`.
    The three machine-extender providers (energy, items, fluids) now use `block_capability_offer`, so
    `has_item_capability` still sees the extender's forwarded item handler.
- **26.4 use-part contract (pipe/cable right-click):** at `ee172b7` the engine auto-opens a content block's
  declared mod menu when a block right-click passes (`use_hand.rs` 26.4: `result == Pass && empty_template_ran
  && WithoutItem && mod_menu_at().is_some()` → `open_block_effect_menu`). `Pipe::use_item_on` now returns
  `Some(InteractionResult::Pass)` for non-attachment items (a pipe item, a wrench, a debug tool, an unknown
  item) instead of `None`, and `Pipe::use_without_item` returns `Pass` for a bare side / non-attachment, so
  vanilla item placement and the off-hand-wrench placement run, while an attached side still opens the
  attachment screen.
- **26.4 waterlogged removal (upstream defect, engine side):** at 26.4 `block_rules::water_fluid_ordinal()`
  patches a content block's `waterlogged=true` state row with `FluidKind::ALL` index 2 (`Water`), but
  `exported_fluid` now reads that column through `FluidKind::from_registry_id` where 2 is `Lava` — so
  removing a waterlogged content block left `minecraft:lava[level=0]` (seen in run 51627000845:
  `block: minecraft:lava[level=0]`). The port's own `remove_block` hook (`BlockPart::remove_block`, SDK
  `RemoveBlockEvent`) now answers `level.block_state_id("minecraft:water")` for a waterlogged pipe or cable
  and `None` otherwise; run 51653702103 shows `block: minecraft:water[level=0]` and `WATER_SERVER`, the
  vanilla waterlogged slab differential (`SLAB_WATER_SERVER`) unchanged. Unit rule
  `a_waterlogged_pipe_removed_leaves_its_water_behind` (`runtime::holds_water`).
- **Harness:** `tools/e2e.sh` DBGC captures `cable-debug.png`; the K phase clears the main hand before the
  second empty-hand open (the refused filter-slot click can return its stack to the selected slot, which the
  26.4 empty-hand rule would then treat as a held item); the lone-cable click waits 10 ticks after `tp_to`
  into the next chunk (x=65) so the client has the chunk before the right-click.

### Red -> green (hosted, ee172b7)

- **RED 1** (pre-re-cut port bytes at `ee172b7`, run **51603008657**): `fmt.log EXIT:0`; `unit.log EXIT:101`,
  `could not compile moderndynamics (lib test) due to 5 previous errors` (`E0432 ScreenSlot`, `E0560
  ModEnergyBuffer.facing`, 3 × `E0593` block_capability closure arity); e2e skipped by `needs: ladder`.
- **RED 2** (after the SDK fixes, run **51605748515**): `fmt.log EXIT:1` (one rustfmt import-wrap diff only).
- **Intermediate runs, not the TDD red:** **51606812678** ladder green (58 tests) + package deployed, e2e
  failed at phase O (`FAIL: the placed pipe did not adopt the neighbour's blacklist` — the 26.4
  auto-open-menu pass); **51613212441** ladder green, e2e failed at phase K (`FAIL: the upgrade slot did
  not take the hopper` — the selected slot held the leftover stone, so the "empty-hand" open was a held-item
  click); **51623889775** ladder green, e2e failed at the lone cable (`FAIL: the debug tool did not answer
  'no node' on a lone cable` — chunk not yet at the client); **51627000845** ladder green, e2e failed at
  phase Y (`FAIL: the broken waterlogged pipe did not give the water back on the server (seen:
  minecraft:lava[level=0])` — the 26.4 engine water-ordinal regression); **51653106611** `fmt.log EXIT:1`
  (two rustfmt diffs in the new code).
- **GREEN**, run **51653702103** (`test/github-actions-moderndynamics` @ `383a3de4`, GitHub-hosted
  `ubuntu-24.04`, `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`):
  `cargo fmt --check` `EXIT:0`; `cargo test` **59 passed, 0 failed, `EXIT:0`** (was 58; +1
  `a_waterlogged_pipe_removed_leaves_its_water_behind`); clippy `EXIT:0`, 0 warnings; package built twice
  **byte-identically** (`BUILD_CMP=identical`); `cargo horizon-mod check` = `moderndynamics 0.2.24
  (native-mod, format native-1/ee172b7…/4b21053…, for 26.4.1)`, `CHECK_EXIT=0`; `fits` = `ee172b7  made
  for`, `FITS_EXIT=0`; default e2e `PASS` + `EXIT:0`; inverted generic `SELFTEST=1`
  `FAIL: SELFTEST: the machine gained 200 FE through the cable, so the check is alive (selftest, must fail)`
  + `EXIT:1`; 17 frames captured (`SHOT_GATE=PASS`).
- **Family inversion** (`SELFTEST=debug`, run **51656754224**, `workflow_dispatch` `selftest_name=debug`):
  default leg `PASS` + `EXIT:0`; inverted leg fails exactly at the new assertion —
  `FAIL: SELFTEST: the cable debug readout listed the endpoint endpoint 61,100,-6 east, so the check is
  alive (selftest: must fail)` + `EXIT:1`.

### Ladder and in-game leg for 0.2.24

Hosted: `test/github-actions-moderndynamics`, acceptance run **51653702103**, family inversion **51656754224**;
logs mirrored into `ports/_shared/evidence/github-actions-probes/moderndynamics/run-51653702103/` (and
`…/run-51656754224/`, `…/run-51653106611/`, `…/run-51627000845/`, `…/run-51623889775/`,
`…/run-51613212441/`, `…/run-51606812678/`, `…/run-51605748515/`, `…/run-51603008657/`), the screenshots
under `ports/_shared/evidence/moderndynamics/shots-51653702103/` (and `…/shots-51656754224/`; read-open,
then deleted — manifests and `visual-verdict-51653702103.txt` stay).

| Step | Command (in the workflow) | Result |
|---|---|---|
| formatting | `cargo fmt --check` | EXIT:0 (`fmt.log`) |
| unit tests | `cargo test` | 59 passed, 0 failed, EXIT:0 (`unit.log`) |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings (`clippy.log`) |
| package, build A/B | `cargo horizon-mod build` twice | 150,192 B, `BUILD_CMP=identical` (`package-manifest.txt`) |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.24 (native-mod, format native-1/ee172b7…/4b21053…, for 26.4.1)`, EXIT 0 (`package-check.log`) |
| fits | `cargo horizon-mod fits --build ee172b7…` | `ee172b7  made for`, EXIT 0 (`package-fits.log`) |
| in-game | `tools/e2e.sh` (default) | **PASS** + `EXIT:0` (`e2e-human.log`) |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` (`e2e-selftest.log`) |
| selftest, family | `SELFTEST=debug` (run 51656754224) | `FAIL: SELFTEST: the cable debug readout listed the endpoint endpoint 61,100,-6 east …` + `EXIT:1` (`e2e-selftest.log`) |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=17` (`shot-gate.txt`) |

### In-game transcript (the DBGC phase, from run 51653702103's `e2e-human.log`)

```
== DBGC: the debug tool prints a cable network, and no node on a lone cable ==
  cable debug readout:
    node 60,100,-6
    node 61,100,-6
    endpoint 61,100,-6 east
  shot: cable-debug.png (the LV-MV cable network with the debug readout)
  cable command readout:
    node 60,100,-6
    node 61,100,-6
    endpoint 61,100,-6 east
  lone cable readout:
    no node
```

What the leg proves in game: a right-click with the debug tool in hand on the LV cable at 60,100,-6 lists
both LV cables (60 and 61) and the MV machine endpoint (`61,100,-6 east`); `/moderndynamics debug 61 100 -6`
prints the same lines; the lone LV cable at 65,100,-6 prints `no node`. The waterlogged removal differential
(`Y` / `Y3`) reads `{"block":"minecraft:water[level=0]", …}` and `server water: 1` for the pipe and the
vanilla slab alike.

### Harness lessons (measured this slice)

- **26.4 opens a content block's declared menu on an empty-hand Pass** (`use_hand.rs`): a `use_item_on` /
  `use_without_item` that returns `None` on a block with `ModContainer.menu` opens the menu, so item
  placement fails. Return explicit `Some(InteractionResult::Pass)` where vanilla placement should run.
- **The selected hotbar slot must be empty before an empty-hand open**: a refused slot click returns the
  carried stack to its slot (in `menu_click`, the source slot is the selected one), so clear the main hand
  first.
- **A block in the next chunk (x=65) needs a settle wait after `tp_to`** before `ctl interact`.
- **`waterlogged=true` rows of content blocks at 26.4 read as `Water` ordinal 2 in `exported_fluid` (=
  `Lava`)** unless the port's `remove_block` hook answers `minecraft:water`.

### Coverage

| family | status |
|---|---|
| debug tool on an energy cable, right-click: both cables of a two-cable network + the machine endpoint | **tested** - DBGC (`node 60,100,-6`, `node 61,100,-6`, `endpoint 61,100,-6 east`) |
| lone cable: no node | **tested** - DBGC (`no node`) |
| `/moderndynamics debug <pos>` on a cable | **tested** - DBGC (command readout) |
| the family inversion `SELFTEST=debug` | **run** - 51656754224 `EXIT:1` at the endpoint assertion |
| waterlogged pipe removed gives its water back (26.4 engine water ordinal) | **tested** - Y (`minecraft:water[level=0]`, `WATER_SERVER`), Y3 differential; unit `a_waterlogged_pipe_removed_leaves_its_water_behind` |
| the cable readout's energy (upstream's cache stored/max) | **not ported** - deviation: the port prints positions and machine sides |
| JEI/EMI/REI/Jade plugins, config | **not ported** - gap 5's remainder |

### Gate state

`licence-gate.py` exit 0 (`LGPL-3.0-only status=ported -> dispatchable`); `dispatch-gate.py` exit 0
(`OURS on main … publish an Update, never an Add`). Registry `main` carries **0.2.22** (0.2.23 not merged),
no open moderndynamics PR; no snapshot or changelog was touched. **0.2.24** is delivered here; nothing was
published or PR'd from this slice.

### Package facts

**`moderndynamics.hmod` 150,192 B, sha256
`772a2ba5a5e11cbe5ba25af7ff3e3822f6e6525af4433645a317402c2f087d5c`, 150 entries, no `Cargo.lock`**,
deployed by `gh-slice.sh mirror` from run 51653702103 (`package-deployed.txt`); the ladder built it twice
(`BUILD1_SHA256` = `BUILD2_SHA256` = `PACKAGE_SHA256`); `verify-sdk-package.py moderndynamics` **1/1**;
`check_provenance.py --check` = **150 packaged files; 0 identical to a jar entry**.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

Visual: screenshots read-open 17 frame(s), sha256 9c8cc51b7f784ef719dc4497c2ec32221e30cbd7ef622cdf625ee8b9f076d1b9, 42d83b02ccb2e0ba4251877e9336bc51045fe155ad6e8e7b78153ad02fb8c748, f09a0ec654b2bb1563d3a3d576273fa5e54a1452e9139bcfe41b0e056fcb05fa, 9bcb42d0abad85ee1ed1ed9325133d7f22bd88b52e6c7c98481addd7844345ce, 55981bdd2df1c62e33afa3f7fe8bf18377c2713d6279a26999a18ef62bbd66d7, df9a4ff2d511336393f7ba7cea4b4d47fbd0b5dc6466fdc033094a6d4efb5f23, 77b94c2fa51cd7a567711bf92922dc51f5a56ce123065b60d799a2459c672389, bdce9a3e539a98a16f479b4aee6779b5e897d5647cabc3101efd3f4bc2693c7c, f63f02f2a13432afa44f51dc0e7d9d4773faa8064f70a60fa09d2c52a86e68bc, 510b9adaed7a80e7b2856f66004c26d49c71944c1982b81fc0d3ce59375fddca, 6480de01528d393e45cfcf0a1364f81427991334bcd6b54f9be0e659d4125a46, e23e8bd5aa4b656ed32ee271f805fefac03cf22e9329b3d5a3d4b23652776dd6, c8d1975aeeb3098374e7d82532bef3cbd246944a25042e79229d20e659deb707, caf322c4802b2d411577fc0d9f7088f8162592db71790745bd2c7b3589168a3e, ccba4fffceeb59882e1af9951efca239cbf7c28adeb9927bde64129bb588f0ea, 26f2b22a256763907dd9c1dcbb959c236af83acddaa3f63a36b1d7442ba1a543, 6920584b97b2208ee706a60cfeafaa641410461c4f8e65d35d6433a9b6057d3f, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried
