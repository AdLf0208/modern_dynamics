# Modern Dynamics for Horizon — content inventory (package 0.2.21)

What the package registers and ships, as the tree at 0.2.21 holds it.

## Blocks and items (native, declared in `data/moderndynamics/horizon/`)

| id | declaration | notes |
|---|---|---|
| `moderndynamics:item_pipe` | `block/item_pipe.json` (template `minecraft:stone`, six boolean connection properties and `waterlogged`) | the item pipe block; its block entity moves items |
| `moderndynamics:fluid_pipe` | `block/fluid_pipe.json` (same template and properties) | the fluid pipe block; its block entity carries a 1000 mB tank |
| `moderndynamics:lv_cable` … `superconductor_cable` | `block/<tier>_cable.json` (same template and properties) | the five energy cables; each block entity saves `energy` and shares its tier's network |
| `moderndynamics:machine_extender` | `block/machine_extender.json` (template `minecraft:stone`, one `top` boolean) | forwards the block under its column's capability on its own sides |
| `moderndynamics:extractor` | `item/extractor.json` | attachment item, placed on a pipe side |
| `moderndynamics:attractor` | `item/attractor.json` | attachment item, placed on a pipe side |
| `moderndynamics:filter` | `item/filter.json` | attachment item: gates what enters its side by its saved list |
| `moderndynamics:inhibitor` | `item/inhibitor.json` | attachment item: demotes the paths through its side |
| `moderndynamics:wrench` | `item/wrench.json` | tool item: toggles a pipe side's connection, takes an attachment off; in the off hand it changes a placement |

## Assets (`assets/moderndynamics/`)

- `blockstates/` `item_pipe.json`, `fluid_pipe.json`, one multipart core + arm per cable, and
  `machine_extender.json` (`top=false`/`top=true`).
- `models/block/` `item_pipe_{core,arm}.json`, `fluid_pipe_{core,arm}.json`, `<tier>_cable_{core,arm}.json`
  for the five cables and `machine_extender_{normal,top}.json`; `models/item/` one per item.
- `items/` the thirteen 26.3 item definitions.
- `textures/` drawn by `tools/gen_textures.py`: `pipe/item_pipe/{base,straight}.png`,
  `pipe/fluid_pipe/{base,straight}.png`, `pipe/<tier>_cable/{base,straight}.png` for the five
  cables, `item/{extractor,attractor,filter,inhibitor,wrench}.png` and `block/machine_extender_{column,side,side_top,end}.png`.
- `lang/en_us.json` the fourteen keys.

## Data (`data/moderndynamics/`)

- `horizon/` the block and item declarations, the creative tab (thirteen items) and
  `menu/attachment.json` (the attachment screen: 114 container slots, fifty-four data
  slots — the six sides' filter modes, their redstone modes, their filter sizes, their
  oversending settings, their advanced-behaviour flags, their NBT matching modes,
  their damage matching modes, their mod matching modes and their similar matching modes).
- `recipe/` `item_pipe.json` (8), `fluid_pipe.json` (8), `extractor.json` (1), `attractor.json` (1), `filter.json` (1),
  `inhibitor.json` (4), `wrench.json` (1), `machine_extender.json` (4). The five cables have no standalone recipe upstream: their only
  recipes are Modern Industrialization conversions, and MI is not in this game.
- `loot_table/blocks/` self drops for the two pipes, the five cables and the extender.
- `attachment_upgrades/` the 32 upgrade types the attachment slots read, one JSON per item
  (a repeater adds a transfer frequency, a hopper five items per operation and two filter
  slots, a bucket fluid transfer, a cauldron a fluid multiplier, a sticky piston item speed,
  a comparator the advanced behaviour, and the foreign entries the same for their mods'
  items). The port reads them at runtime through the pack's own resource stack, so a pack
  may retune or add one.

## Code

- `src/runtime.rs` the pure rules and their 52 unit tests.
- `src/lib.rs` the `impl Hooks`, the pipes' and cables' parts, the machine extender's block
  part, the attachment menu's part and the pipes' screens.
