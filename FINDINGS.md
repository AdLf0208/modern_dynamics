# Modern Dynamics — upstream behaviour (analysis aid)

Read for behaviour only; the port is a clean-room Rust rewrite. No Java was
copied or translated, and no jar was decompiled.

## Repository

| | |
|---|---|
| Repo | <https://github.com/Technici4n/Modern-Dynamics> |
| Commit read | `e8e40f02966406acca712fbd36ee847f70bd528e` (2025-07-19, `main`, shallow clone in `ports/_shared/upstream/moderndynamics`) |
| Pack jar | `Modern-Dynamics-0.9.6.jar` (the repo HEAD is one commit past the 0.9.6 release; nothing read below differs from the jar's content files) |
| Licence | LGPL-3.0-only (`license_header.java`; the jar's `META-INF/neoforge.mods.toml`) |

Files read:

- `pipe/PipeBlockEntity.java` — the block entity, `connectionBlacklist`,
  `pipeConnections`/`inventoryConnections` masks, attachment placement and
  removal, saved/client tags.
- `pipe/PipeBlock.java` — the block: `waterlogged` state, no connection
  blockstates (connections are block-entity data and a client model), drops.
- `pipe/PipeBoundingBoxes.java` — core 6 px cube, 6 px arms 5 px deep,
  8 px/4 px inventory connectors, shape selection.
- `pipe/ItemPipeBlockEntity.java` — one `ItemHost` per item pipe.
- `network/NodeHost.java`, `network/NetworkNode.java` — pipe-to-pipe
  connections, the per-side attachment array, node/network updates.
- `network/item/ItemHost.java` — extraction, insertion, path order, travel.
- `attachment/AttachmentItem.java`, `IoAttachmentItem.java`,
  `attached/AttachedIo.java`, `attached/ItemAttachedIo.java`,
  `attached/UpgradeContainer.java`, `attachment/Setting.java`,
  `attachment/settings/RoutingMode.java` — the extractor/attractor/filter
  attachments, their defaults and upgrade arithmetic.
- `init/MdBlocks.java`, `init/MdItems.java`, `init/MdAttachments.java`,
  `pipe/PipeItem.java`, `Constants.java` — registrations and names.

## Behaviour extracted

### The block and its connections

- One block, `moderndynamics:item_pipe`, no facing: properties
  `mapColor METAL`, `noOcclusion`, `isRedstoneConductor == false`,
  `destroyTime 0.2`, **`waterlogged`** as its only block state. The shape is a
  6 px core, a 6 px arm 5 px deep to every connected side, and an 8 px/4 px
  connector on every side that reaches an inventory.
- Two independent connection masks live in the block entity:
  - `pipeConnections`: the neighbour is another pipe whose host accepts the
    connection (the `connectionBlacklist` bit of either side blocks it);
  - `inventoryConnections`: the neighbour is not a pipe and exposes an item
    handler on the touching side.
- Both masks are saved and sent to the client; the shape and the model follow
  them. Placing/removing a chest or a pipe schedules a host update, so the
  masks follow the world within a tick.
- A wrench in the off hand blacklists sides on placement, and a wrench
  right-click toggles a connection or removes an attachment. **The wrench is
  not in this slice.**

### Attachments are the mechanism (the pipe alone moves nothing)

An item pipe has no transfer of its own. Items move only when an **IO
attachment** is placed on one of its six sides:

- `moderndynamics:extractor` pulls from the inventory on its side into the
  pipe network (an extractor is what the pack calls a servo);
- `moderndynamics:attractor` pulls from the network into the inventory on its
  side;
- `moderndynamics:filter` filters what passes; `moderndynamics:inhibitor`
  blocks a side.
- At most one attachment per side. Placement is a right-click with the
  attachment item on the pipe (the hit side is derived from the click point;
  the core answers the clicked face), and it is consumed outside creative.

### The extractor, default numbers

`UpgradeContainer` with no upgrades is the default:

| Setting | Default | Where |
|---|---|---|
| items per operation | **4** | `getItemsPerOperation = 4 + upgrades` |
| operation delay | **40 ticks** | `getItemOperationTickDelay = 40 / (1 + upgrades)` |
| speed-up factor | 1 | `getItemSpeedupFactor` |
| routing mode | **CLOSEST** | `ItemAttachedIo` default; ROUND_ROBIN needs the advanced-behaviour upgrade |
| filter inversion | BLACKLIST (empty filter passes all) | `AttachedIo` |
| redstone mode | IGNORED | `AttachedIo` |
| filter size | 3 | `UpgradeContainer` |
| extract amount | max = 4 | `maxItemsExtracted` defaults to the maximum |

An extractor ticks when `currentTick - lastOperationTick[side] >= 40`; it
extracts up to `maxItemsExtracted` from the slots of the adjacent inventory,
inserts them into the network, and the items travel along the paths (visually,
as `TravelingItem`s) to be inserted into the inventories at the network's
other endpoints.

### Paths and insertion

- Paths are computed from the extracting pipe with the extractor's own side
  excluded (`pathCache.getPaths(node, side.getOpposite())`), so an extractor
  never sends back into the inventory it took from.
- `CLOSEST` keeps the path order (shortest first); `FURTHEST` reverses it;
  `RANDOM` shuffles; `ROUND_ROBIN` rotates by a per-attachment cursor that
  advances by the number of paths walked.
- At a path's end the item is inserted with `ItemHandlerHelper.insertItemStacked`
  (equal stacks topped up first, then empty slots). The endpoint's attachment
  filter and redstone mode are checked first.
- An item the target refuses is kept as **stuffed** in the attachment and
  retried (or dropped if the attachment is gone and the strategy is DROP).
  Removal of a pipe drops traveling and stuffed items.
- Weighing: the 4-item budget is the **maximum per operation**, not a
  per-destination quota.

### Registered content (0.9.6)

Blocks: `item_pipe`, `fluid_pipe`, `lv_cable`, `mv_cable`, `hv_cable`,
`ev_cable`, `superconductor_cable`, `machine_extender`. Items: the pipe block
items plus `attractor`, `extractor`, `filter`, `inhibitor`, `wrench`,
`debug_tool`, `machine_extender`. Recipes for `item_pipe` (glass + iron ingot,
8) and `extractor` (hopper, iron, paper, redstone). Creative tab
`itemGroup.moderndynamics.moderndynamics`.

## Slice 1 mapping (this port)

| Upstream | Port |
|---|---|
| `waterlogged` + no connection states; connections in the BE, drawn by a custom model loader | six boolean block states (`down`…`east`, as in `docs/mods.md`'s pipe example) driven by the port each level tick; a `multipart` blockstate with a core and one arm per connected side |
| `pipeConnections` + `inventoryConnections` | the same two masks, recomputed from `native_block` / `native_container_slots` each level tick; the states show their union (one arm style, so a chest arm and a pipe arm look alike) |
| attachment array in the node | a six-bit `attachments` mask in the block entity's saved compound; only the extractor is placed |
| extractor ticks on `currentTick - lastOperationTick >= 40` | an operation every 40 ticks, offset by the pipe's position (the pin reverts block-entity writes made from a tick, so a saved per-side cursor would not stick — same reason `enderio` derives its cycle from game time) |
| 4 items per operation | `ITEMS_PER_OPERATION = 4` |
| paths, CLOSEST ordering | endpoints ordered by graph distance from the extracting pipe, then face order |
| items travel as entities, then insert one by one | `native_move_items` moves them between the two inventories in one call (the item-travel renderer and the stuffed buffer are out of scope) |
| filter, redstone, upgrades, GUI, wrench | out of scope (gaps) |

## Slice 3 analysis: the fluid pipe (read 2026-12-18)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag `0.9.6`). Files read:
`pipe/FluidPipeBlockEntity.java`, `network/fluid/FluidHost.java`,
`network/fluid/FluidCache.java`, `network/NetworkCache.java`,
`network/shared/TransferLimits.java`, `attachment/attached/UpgradeContainer.java`,
`attachment/attached/FluidAttachedIo.java`, `Constants.java`.

Behaviour extracted:

- A fluid pipe is the same `PipeBlock` with a `FluidHost` instead of an `ItemHost`; it connects to
  another pipe only when both hosts hold a compatible variant (one blank, or equal), and a
  rejected side is written into the pipe's `connectionBlacklist`.
- The network behaves as one shared tank: every pipe node saves `variant` + `amount`, the cache
  **combines** them (one variant, summed amount), capacity is `nodes × Constants.Fluids.CAPACITY`
  (1000 mB per pipe), and it **separates** the remainder back, each node up to 1000 mB.
- Every tick the cache: finds a variant when blank (from an extractor's adjacent tank, else an
  attractor's), extracts into the tank from extractor sides and from all tanks for attractors,
  then distributes; attractor sides are filled first, then the others.
- Rates: an extractor side moves at most `FluidAttachedIo.getFluidMaxIo()` =
  `1 × 1 × BASE_IO` = 1000/50 = **20 mB per tick** unupgraded; attractors add 20 mB per tick each
  up to a 1000 mB buffer. `TransferLimits` **banks unused allowance** (up to one bucket), which is
  what lets a whole cauldron level (333 mB for water's first level) be taken at all.
- Redstone mode, filters, upgrades, the attachment screen, the fluid renderer and the network
  handler exposed to machines are separate classes (gaps here).

Where the rewrite differs: the port keeps a tank **on each pipe** (up to 1000 mB) instead of one
combined cache, moves through the pin's `horizon:fluids` capability with transaction-guarded
extract/insert, and banks one allowance per pipe and kind (not per side); the rate, the one-variant
rule, the capacity per pipe and the attractor-first distribution are upstream's. The port does not
expose the pipe tank to adjacent machines as a capability yet (a recorded gap), and it does not
reproduce the connection blacklist (an incompatible neighbour simply refuses the fluid).

## Slice 4 analysis: the energy cables and the machine extender (read 2026-12-19)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag `0.9.6`). Files read:
`network/energy/EnergyHost.java`, `EnergyCache.java`, `EnergyPipeTier.java`, `SimpleEnergyStorage.java`,
`pipe/EnergyPipeBlockEntity.java`, `network/mienergy/MICableTier.java`, `MIEnergyHost.java`,
`MIEnergyCache.java`, `pipe/MIEnergyCableBlockEntity.java`, `extender/MachineExtenderBlock.java`,
`extender/MachineExtenderBlockEntity.java`, `init/MdBlocks.java`, `init/MdItems.java`,
`init/MdBlockEntities.java`.

Behaviour extracted:

- The five cables (`lv_cable` … `superconductor_cable`) are `PipeBlock`s whose host is an
  MI energy host: one saved energy value per cable, a capacity per tier and a per-side transfer
  limit. `MICableTier.getMax()` = base EU × 8 is both: LV 256, MV 1,024, HV 8,192, EV 65,536,
  superconductor 1,024,000,000; `getMaxConnectionTransfer()` is the same number.
- `EnergyCache` combines all nodes of a network into one `SimpleEnergyStorage` (capacity = the
  nodes' sum). Every tick it gathers the adjacent machine storages, **extracts** from them into
  the network while it has room, then **inserts** the network's energy back into them, spreading
  the amount evenly over the targets (`transferForTargets`: shuffle, simulate, sort, each gets
  the remaining amount divided by the remaining targets). Afterwards `doSeparate` splits the
  stored energy across the nodes, lowest capacity first: `min(cap, stored / nodes left)`.
- An energy host accepts **no attachments** (`acceptsAttachment` false); the cable is just the
  network's storage and its six machine faces.
- `MachineExtenderBlockEntity` forwards **every proxyable block capability** from
  `getBlockPos().below()` with the direction it was asked about, caching per API+direction and
  guarding against re-entry (`inApiQuery`). `MachineExtenderBlock` has one property, `top`,
  kept true when no extender stands above it (`updateShape` on vertical updates,
  `getStateForPlacement`).

Where the rewrite differs: the pin's `horizon:energy` capability (u32 FE) replaces MI's
long EU storage, so the tier numbers are the same but in FE; each cable exposes its own buffer
instead of the whole network storage on every side (the network still shares through its one
tick); one tick per network is run by its lowest cable instead of a `NetworkCache` object; and
the extender forwards the three capabilities this mod can answer (`horizon:energy`,
`horizon:items`, `horizon:fluids`) instead of every capability NeoForge knows.

## Slice 6 analysis: the wrench (read 2026-12-19)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag `0.9.6`). Files read:
`util/WrenchHelper.java`, `pipe/PipeBlockEntity.java` (the wrench branch of `useItemOn` and
`updateConnectionBlacklist`/`updateConnection`), `pipe/PipeItem.java` (`placeBlock`), `network/NodeHost.java`
(`canConnectTo`), `network/item/ItemHost.java` (`inventoryConnections`), `attachment/attached/AttachedIo.java`
(`onPlaced`), `init/MdItems.java`, `init/MdTags.java`.

Behaviour extracted:

- `connectionBlacklist` is one int (six bits) on every pipe, saved and synced. A side in it is
  neither a pipe connection nor an inventory connection, and `NodeHost.canConnectTo` refuses a link
  if **either** pipe's bit for that side is set.
- A wrench right-click on a pipe side (`PipeBlockEntity.useItemOn` with `WrenchHelper.isWrench`):
  - on a side carrying an attachment it removes it (dropping the attachment's drops outside
    creative) and clears nothing else;
  - on the core of a blacklisted side it re-enables it;
  - on a connected side (pipe or inventory) it blacklists it, and the neighbour pipe's opposite
    side too (`updateConnectionBlacklist`).
- Placing an attachment on a side clears that side's bit ("Re-enable connection when an
  attachment is added to it if it was previously disabled").
- Placing a pipe with a wrench in the off hand (`PipeItem.placeBlock`) blacklists every side of the
  new pipe and the facing sides of adjacent pipes; sneaking re-allows the clicked face.
- Placing an attachment with a wrench in the off hand (`AttachedIo.onPlaced`) sets the attachment's
  filter inversion to WHITELIST.
- Shift-right-click with a wrench dismantles the pipe (`WrenchHelper.handleEvent`).
- `isWrench` is membership of the item tag `c:tools/wrench`; the wrench itself is a plain item with
  `stacksTo(1)`.

Where the rewrite differs: the side is the clicked face (the pin gives no click point), the
off-hand pipe rule blocks the clicked side of the clicked pipe only (the new pipe adopts it in its
tick, because the pin has no post-placement hook), the sneak exception and the shift-click
dismantle are not ported, and the wrench is recognised by its id (the pin exposes no item-tag
query). The blacklist is saved as `connection_blacklist` in the pipe's compound.

## Slice 7 analysis: the attachment screen (read 2026-12-19)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag `0.9.6`). Files read:
`pipe/PipeBlockEntity.java` (the `useWithoutItem` branch that opens the menu), `gui/menu/`
(`AttachedIoMenu`, `ItemAttachedIoMenu`, `AttachmentMenuType`, `ItemConfigSlot`, `UpgradeSlot`,
`UpgradePanel`), `client/screen/` (`AttachedIoScreen`, `ItemAttachedIoScreen`,
`CycleSettingButton`, `PlusMinusButton`, `RedstoneModeButton`), `attachment/Setting.java`,
`attachment/attached/{AttachedIo,ItemAttachedIo,UpgradeContainer}.java` and
`attachment/settings/*.java`.

Behaviour extracted:

- An empty-hand right-click on a pipe side that carries an attachment opens that attachment's
  menu (`PipeBlockEntity.useWithoutItem` → `attachment.createMenu(this, hitSide)` →
  `player.openMenu`). The side is the click point on the connector; the menu is bound to the
  pipe, the side and the attachment instance, and `stillValid` keeps it open only while the
  same attachment is still there within 8 blocks.
- The menu holds the player's 36 inventory slots, four upgrade slots and data slots
  (`ContainerData`): filter inversion, redstone mode, routing mode, max items extracted and
  max items in the inventory (the item menu adds oversending). Each data slot reads the
  attachment on the server and writes it back from the client through packets.
- The item menu adds `Constants.Upgrades.MAX_FILTER` = **3** config slots. They are phantom
  slots: clicking one writes a copy of the carried stack into the attachment's filter list and
  moves nothing (`ItemAttachedIoMenu.clicked`).
- Settings: filter inversion is the whitelist/blacklist switch (`BLACKLIST` default), the
  redstone mode is `IGNORED` by default, the max-items buttons change the per-operation
  budget, and oversending/routing are cycle buttons. Upgrades (speed, count, frequency, extra
  filter slots, advanced behaviour) gate many of them.
- Every setting write ends in `pipe.setChanged()`; the filter slots and the modes are saved in
  the attachment's config tag.

Where the rewrite differs: the screen is the pipe's one block menu (18 real container
slots, three per side, filtered by `menu_slot_rules`), not one menu per attachment side; the
filter slots hold real items (the engine's menu moves them) instead of phantom copies; the
filter list is the side's, not each attachment's; and the upgrade slots, the oversending,
max-items and redstone settings are not ported (gaps, see `notes.md`).

## Slice 8 analysis: the attachment redstone mode (read 2026-12-20)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag `0.9.6`). Files read:
`attachment/settings/RedstoneMode.java`, `attachment/attached/AttachedIo.java`
(`isEnabledViaRedstone`, the saved `redstoneMode` config key), `network/item/ItemHost.java`
(`tickAttachments`, the insertion path), `network/item/ItemPath.java` (`getEndFilter`),
`network/fluid/FluidHost.java` (`canMoveNetworkToOutside`/`canMoveOutsideToNetwork`) and
`gui/menu/AttachedIoMenu.java` (the mode data slot).

Behaviour extracted:

- `RedstoneMode` is `IGNORED`, `REQUIRES_LOW`, `REQUIRES_HIGH`; an attachment saves its mode in its
  config tag (`redstoneMode`, a byte ordinal) and defaults to `IGNORED`.
- `AttachedIo.isEnabledViaRedstone(pipe)`: `IGNORED` is always enabled; otherwise it reads
  `pipe.getLevel().hasNeighborSignal(pipe.getBlockPos())` and is enabled when powered and the mode
  is `REQUIRES_HIGH`, or when unpowered and the mode is `REQUIRES_LOW`.
- `ItemHost.tickAttachments` checks it before an attachment's operation (and before the 40-tick
  delay bookkeeping), so a disabled extractor or attractor does nothing at all.
- The same check gates insertion at a destination attachment (`ItemHost` travel end,
  `ItemPath.getEndFilter`) and both fluid directions (`FluidHost.canMove*`).
- The menu exposes the mode as a data slot and the screen has three mode buttons.

Where the rewrite differs: the port keeps the mode per pipe **side** (its attachments are saved
per-side masks), saved as the string `redstone_<side>` in the pipe's compound, and the gating is
applied to the moving attachment's own operation (extractor's source side, attractor's target
side, item and fluid). The destination-attachment gate and the screen's mode *buttons* are not
ported: the mode is written by `/moderndynamics mode` (the harness path for what the screen sets)
and shown in the screen's data slots and `/moderndynamics info`.

## Slice 11 analysis: max items in inventory (read 2026-12-20)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag `0.9.6`). Files read:
`attachment/attached/ItemAttachedIo.java` (the field, its load and save, the getter and setter),
`gui/menu/ItemAttachedIoMenu.java` (the synced data slot and its packet), `client/screen/ItemAttachedIoScreen.java`
(the "Infinite" label and the plus/minus buttons), and `network/item/ItemHost.java` /
`network/item/ItemPathCache.java` searched for a consumer.

Behaviour extracted:

- `ItemAttachedIo` declares `private int maxItemsInInventory`, commented "Maximum number of items
  ín the target inventory. Across all slots." The default is 0, it is read from the config tag
  `maxItemsInInventory`, clamped on load to `0..getMaxItemsExtractedMaximum()` (the setter clamps to
  `0..Integer.MAX_VALUE` instead, an inconsistency), saved only when greater than 0, and the screen
  prints "Infinite" for 0 or less and the number otherwise.
- **No code consults it in 0.9.6.** A grep over `src/main/java` finds `maxItemsInInventory` only in
  `ItemAttachedIo` itself, `ItemAttachedIoMenu` (the data slot) and `ItemAttachedIoScreen` (the buttons
  and the label), plus the packet registration in `MdPackets`; the item host's extractor, attractor,
  path cache and insertion helpers never read it.

Where the rewrite differs: the port **enforces** the setting at insertion, which is what the field's
own comment and the screen's tooltip ("Maximum Total Number of Items in Inventory") state, and
records the dead field as an upstream defect instead of reproducing it. It is saved per pipe side as
`maxinv_<side>` (the port's attachments are per-side), 0 is the Infinite option, and any positive
saved int is accepted (the load clamp to the per-operation maximum contradicts the setter and the
setting's meaning). `/moderndynamics maxinv` is the write path (the screen's buttons are not ported)
and `/moderndynamics info` prints it.

## Slice 13 analysis: the stuffed-item retry path (read 2026-12-20)

Same repository, now at its `main` head `646d07b892351e313a3c2caa83bf6e4fecf1eb40` (2026-11-12; one
commit past the 0.9.6 tag per the earlier read, nothing below differs from the jar's behaviour).
Files read: `network/item/ItemHost.java` (`tickExtractor`, `tickAttractor`, `finishTravel`),
`attachment/attached/ItemAttachedIo.java` (the `stuffedItems` map, its load/save, `getDrops`,
`tryClearContents`, `moveStuffedToStorage`), `network/item/TravelingItem.java`,
`network/item/FailedInsertStrategy.java`, `network/item/ItemPath.java`.

Behaviour extracted:

- `ItemAttachedIo.stuffedItems` is a `LinkedHashMap<ItemResource, Integer>`: what an insertion
  refused waits on the attachment, saved in its config tag as a `stuffed` list of `{r, a}`
  entries (only an item and a positive amount load; written only while non-empty).
- A traveling item that reaches a path end and cannot be inserted is merged into that end
  attachment's map (`finishTravel`), unless the end attachment is a FILTER; with no IO
  attachment there, the `SEND_BACK_TO_SOURCE` strategy (the default a path creates) sends it
  back along the reversed path, else it is dropped.
- At the attachment's next operation: if stuffed, the extractor moves the map back into the
  network (`buildExtractorNetworkInjectStorage`) and the attractor into its adjacent storage,
  up to `maxItemsExtracted`, and does **not** start a new extraction while any remains; the
  buffer drops with the attachment (`getDrops`, `tryClearContents`).

Where the rewrite differs: the port keeps the buffer per pipe **side** in the pipe's saved
compound (`stuffed_<side>` ids + `stuffed_<side>_counts`, retried by that side's operation)
instead of on the path-end attachment; it stuffs a whole refused batch only when a destination
would accept the item by its filter and has room under its own cap (a filter or cap refusal
still leaves the batch in its source, as before); the buffer keeps the item id and count, not
the full item resource, so a retried item loses any component patch; and a broken pipe loses
its buffer where upstream drops it.

## Slice 17 analysis: the screen's upgrade panel and the filter-slot growth (read 2026-12-20/21)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag `0.9.6`). Files read
across the family's earlier slices (this slice adds no new upstream read; it completes what they
recorded): `gui/menu/{AttachedIoMenu,UpgradeSlot,UpgradePanel,ItemAttachedIoMenu}.java`,
`attachment/attached/{AttachedIo,ItemAttachedIo,UpgradeContainer}.java` and
`attachment/upgrade/{UpgradeType,LoadedUpgrades}.java`.

Behaviour extracted:

- the menu draws four upgrade slots per attachment beside the config slots
  (`AttachedIo.UPGRADE_SLOTS = 4`, one slot per stack, `UpgradeContainer.mayPlaceUpgrade` keeps one
  stack per item and only an item whose `UpgradeType.slotLimit > 0`);
- a side's filter list holds `UpgradeContainer.getFilterSize` = `3 + addFilterSlots` entries
  (the port clamps to `Constants.Upgrades.MAX_FILTER` = 15, as the list's own maximum);
- the upgrade slots are real inventory slots of the menu, so a click writes them like any other
  slot, and every rate is recomputed from them (`reduce`).

Where the rewrite differs: the port's menu is the pipe's one block menu with six side rows (not one
menu per attachment), so the upgrade slots live per side in the same container as the filter slots;
the filter slots past a side's size refuse placement (`menu_slot_rules`) instead of being absent,
because the screen's geometry is static while the size is per-side data; and the client prediction
cannot read the pack's upgrade data, so an unreadable upgrade slot is permissive there and the
server's answer stands.

## Slice 18 analysis: the advanced-behaviour flag and oversending (read 2026-12-21)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag 0.9.6). Files read:
`attachment/attached/{AttachedIo,ItemAttachedIo,UpgradeContainer}.java`,
`attachment/upgrade/{UpgradeType,LoadedUpgrades}.java`,
`attachment/settings/OversendingMode.java`, `gui/menu/ItemAttachedIoMenu.java`,
`client/screen/ItemAttachedIoScreen.java`, `packets/MdPackets.java`, and a grep over
`network/item/` and `network/fluid/` for a consumer.

Behaviour extracted:

- `UpgradeType.enableAdvancedBehavior` is a data-file field (default false);
  `UpgradeContainer.isAdvancedBehaviorAllowed` is true when any upgrade stack's type
  enables it.
- `ItemAttachedIo` saves `filterNbt`, `routingMode` and `oversendingMode` in its config
  tag; the three getters (`getFilterNbt`, `getRoutingMode`, `getOversendingMode`) answer
  the saved value only while the advanced behaviour is allowed, else `RESPECT_NBT`,
  `CLOSEST` and `PREVENT_OVERSENDING`.
- `OversendingMode` is `PREVENT_OVERSENDING`/`ALLOW_OVERSENDING`; the screen cycles it
  (the button is inactive without the upgrade) and a packet writes it back.
- **Oversending is a dead field at 0.9.6**: a grep over `network/` finds no read of
  `getOversendingMode`; the only references are the field, its save/load, the menu data
  slot, the screen button and the packet. The port enforces its stated meaning (an
  operation takes its whole batch and what the destinations refuse waits in the
  stuffed buffer), as it did for `maxItemsInInventory`, and records the dead field as
  an upstream defect.
- `filterNbt` is a filter matching mode; this port's filter is item ids only (that
  mode is a recorded gap), so only the routing and oversending gates exist here.

Where the rewrite differs: the settings are saved per pipe side
(`oversend_<side>`, the port's per-side attachments) instead of on each attachment;
the oversending leftovers use the slice-13 per-side stuffed buffer; and the screen's
oversending button is drawn from a data slot with its press returning a menu button
id, while the harness's asserted write path is `/moderndynamics oversend` (ctl cannot
press a mod screen's own button).

## Slice 20 analysis: the filter damage matching mode (read 2026-12-22)

Repo `Technici4n/Modern-Dynamics`, commit `e8e40f02966406acca712fbd36ee847f70bd528e` (tag
0.9.6), shallow clone in `ports/_shared/upstream/moderndynamics` (deleted after these
findings). Files read: `attachment/attached/ItemCachedFilter.java`,
`attachment/attached/ItemAttachedIo.java`, `attachment/settings/FilterDamageMode.java`,
`attachment/settings/FilterModMode.java`, `attachment/settings/FilterSimilarMode.java`,
`attachment/settings/FilterNbtMode.java`, `client/screen/CycleSettingButton.java`,
`client/screen/ItemAttachedIoScreen.java`.

- `FilterDamageMode` is `RESPECT_DAMAGE`/`IGNORE_DAMAGE` (default respect);
  `FilterModMode` is `IGNORE_MOD`/`INCLUDE_ALL_OF_MOD`; `FilterSimilarMode` is
  `IGNORE_SIMILAR`/`INCLUDE_SIMILAR`.
- `ItemAttachedIo` saves all four modes (`filterDamage`, `filterNbt`, `filterMod`,
  `filterSimilar`) and `getFilterDamage`/`getFilterMod`/`getFilterSimilar` answer them
  **without** the advanced-behaviour gate (only `getFilterNbt`, `getRoutingMode` and
  `getOversendingMode` are gated).
- `ItemCachedFilter.isItemListed` reads only the mod mode (`INCLUDE_ALL_OF_MOD`
  supersedes the item/NBT sets by the listed items' mod ids) and the NBT mode; the
  damage branch is an empty comment (`// Possibly handle matching damage too`) and the
  similar mode is not read at all. So **damage, mod and similar are saved settings that
  matching never consults** at 0.9.6 - dead fields, like oversending (slice 18).
- The screen's damage/similar/mod cycle buttons exist in `CycleSettingButton` but are
  commented out in `ItemAttachedIoScreen`; only the inversion button is added there.

Where the rewrite differs: the port enforces the damage setting's stated meaning
(a whitelisted damaged pickaxe matches the same damage by default and any damage when
ignored) and, because it is an advanced-behaviour matching mode beside the NBT one,
gates it on the same comparator upgrade; upstream's dead field has no observable
behaviour to reproduce. The damage value is kept out of the component signature, so
the NBT mode and the damage mode are independent comparisons, as 1.21.1's separate
`Damage` field and tag made them. Mod and similar matching stay recorded gaps.

## Slice 22 analysis: the filter similar matching mode (read 2026-12-22)

Repo `Technici4n/Modern-Dynamics`, commit `e8e40f02966406acca712fbd36ee847f70bd528e` (tag
0.9.6), checked out in `ports/_shared/upstream/moderndynamics` (deleted after these
findings; the full history was fetched once to look for an older implementation).
Files read: `attachment/attached/ItemCachedFilter.java`,
`attachment/attached/ItemAttachedIo.java`, `attachment/settings/FilterSimilarMode.java`,
`client/screen/CycleSettingButton.java`, `client/screen/ItemAttachedIoScreen.java`,
`resources/assets/moderndynamics/lang/en_us.json`.

- `FilterSimilarMode` is `IGNORE_SIMILAR`/`INCLUDE_SIMILAR`; `ItemAttachedIo` saves it
  (`filterSimilar`) and `getFilterSimilar` answers it without the advanced-behaviour gate.
- `ItemCachedFilter.isItemListed` never reads it, the screen's cycle button is commented
  out, and `git log -S filterSimilar` over the full history finds no commit that ever
  read the field - the setting has been dead since it was added with the config UI.
  The only hint of an intent is an empty placeholder comment in `isItemListed`:
  "The 'ore dictionary' search could treat an otherwise unlisted item as listed based
  on its tags".
- The mode's own labels are stack-level: "Include Similar Items" / "Don't Include
  Similar Items" (zh_cn: fuzzy mode), and the enum sits beside the NBT and damage modes
  that refine one stack's identity.

Where the rewrite differs: the port enforces the mode's stated meaning - with
`INCLUDE_SIMILAR`, a listed stack stands for its whole item, so another stack of the
same item id matches whatever its component patch or damage. It is the third superseding
mode beside include-all-of-mod (namespace) and the exact comparison, and it is gated on
the same comparator upgrade as the other matching modes. A tag-based reading was
considered from the placeholder, but the pin exposes no item-tag surface to a native mod
and the labels describe the stack, not the tag set; the choice is recorded in `notes.md`.

## Deliberate deviations

- **One arm style for pipes and inventories**: the connector's 8 px/4 px
  profile is not modelled; the state only says "connected".
- **Outline is the 6 px core only**, as in every pipe port on this pin; the
  arms do not extend the targeting box (upstream's does).
- **No stuffed buffer**: an item the target refuses stays in the source
  inventory and is retried next operation. Nothing is lost.
- **No item travel animation**: items arrive at the destination in the same
  tick as the extraction.
- **Operation cadence from the pipe's position phase** rather than a
  per-attachment last-operation tick (pin limitation above); the rate and the
  batch size are upstream's.
- **Attachments are placed by right-click with the item** (upstream's path),
  but they cannot be removed or configured yet (no wrench, no screen).
- No waterlogging, no attachment screen, no upgrades, no config, no JEI/EMI/Jade.

## Slice 23 analysis: the debug tool (read 2026-12-23)

Same repository and commit (`e8e40f02966406acca712fbd36ee847f70bd528e`, tag `0.9.6`). Files read:
`debug/DebugToolItem.java`, `network/NetworkCache.java` (`appendDebugInfo`),
`network/energy/EnergyCache.java`, `network/fluid/FluidCache.java`,
`init/MdItems.java` (the registration), `util/MdItemGroup.java` (the creative tab) and
`data/ModelsProvider.java`.

Behaviour extracted:

- `DebugToolItem.useOn` acts only when the clicked block entity is a `PipeBlockEntity` and a
  player is present. The client half answers `SUCCESS`; the server half builds one message:
  for every host of the pipe it resolves the network node at the pipe's position and appends
  that node's cache debug info; when no host resolves a node it appends `No node found.`.
  The message goes to the player with `displayClientMessage(…, false)` (chat, not the action
  bar) and the interaction is `CONSUME`.
- `NetworkCache.appendDebugInfo` prints `==== Cache: <simple class name> ====`, then
  `Combined = <bool>` and `Number of nodes = <n>`. `EnergyCache` adds the stored and maximum
  energy (or `no energy storage`); `FluidCache` adds variant, amount and capacity (or
  `no item storage` - an upstream copy-paste message in the fluid cache, recorded, not
  reproduced).
- `MdItems` registers `debug_tool` as a plain item with default properties (stack size 64),
  `MdItemGroup` explicitly excludes it from the creative tab, and the jar ships no recipe
  for it: it is a developer's tool, not a survival item.

Where the rewrite differs: the port has no cached network object - its network is a bounded
breadth-first walk over pipe links - so the readout prints the walk's pipe positions
(`node x,y,z`) and the inventory endpoints (`endpoint x,y,z face`) instead of cache
internals, and a pipe alone in its network prints `no node` (upstream prints a cache of one
node; `No node found.` happens only when no host resolves). The tool is carried by the
pipe's `use_item_on` part, so it reads the item and fluid pipes; the energy cable has its
own block entity without a use part yet, so a cable readout is a recorded gap. The
`/moderndynamics debug <pos>` command is the port's harness path for the same lines.
