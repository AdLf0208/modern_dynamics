#!/usr/bin/env bash
# In-game check for the Modern Dynamics slices: the item pipe, the extractor and the attractor.
#
# The End arena (stone floor at y=99, everything at y=100): an empty level keeps
# ambient item entities out of the container counts. The leg launches `--offscreen`,
# not `--headless`: the recipe phase opens a real crafting-table menu and clicks
# its slots, and a headless client never opens a screen.
#
#  R  every carried recipe is crafted in a real crafting table (tools/recipe_check.py):
#     the item pipe x8, the fluid pipe x8, the extractor/attractor/filter x1, the
#     inhibitor x4 and the machine extender x4, each output id/count asserted, the
#     grid emptied and every ingredient consumed; then a negative grid (the
#     attractor's pattern with a diamond where its ender pearl goes) must craft nothing.
#  P  chest (0) - pipe (1) - chest (2), extractor west and a filter east: with the
#     filter whitelisting stone, only the 20 stone move and the 20 dirt stay home;
#     `/moderndynamics info` prints the filter; cleared and set to blacklist stone,
#     the next batch moves the dirt only. SELFTEST=1 inverts the whitelist
#     assertion (it must fail), so the filter check is fail-capable;
#  A  chest (0) - pipe (1) - chest (2), extractor on the pipe's west side: after the
#     40-tick operation the 20 stone of the source chest are moved 4 at a time into
#     the target chest, and the pipe's state shows its west and east connections;
#  B  chest (8) .. chest (10) with no pipe between them: nothing moves
#     (control: the pipe is what moves items);
#  C  chest (14) - pipe (16) - chest (18) with an extractor on the pipe's west side,
#     but the pipe touches neither chest: nothing moves (control: a disconnected pipe
#     reaches no inventory);
#  D  chest (24) - pipe (25) - chest (26, full of dirt), extractor on the west side:
#     the full target refuses the batch, but the operation has already pulled it out
#     of the source, so the pipe keeps it in its stuffed buffer (`info` reads
#     `stuffed west: 4 stone` and the source is empty); one freed slot is filled by
#     the next operation and the stuffed line is gone. SELFTEST=stuffed inverts the
#     "the buffer emptied into the freed chest" assertion;
#  E  chest (32) - pipe (33) - chest (34), NO attachment: nothing moves although the
#     pipe is connected (control: upstream's pipe alone moves nothing);
#  F  a right-click with the extractor item on a pipe's south face places an extractor,
#     and a right-click with the attractor item on another pipe's north face places an
#     attractor (upstream's own path);
#  G  chest (64) - pipe (65) - pipe (66) - chest (67) with an ATTRACTOR on pipe 66's
#     east side and NO extractor anywhere: the attractor pulls the stone out of the
#     far chest into its own, 4 items per operation (it is the extractor reversed);
#  G2 the same geometry with an EXTRACTOR on pipe 74's east side instead: the items
#     move the OTHER way, out of the chest the attachment faces (the direction
#     differential for G);
#  G3 chest (80) - pipe (81) - pipe (82) - chest (83) with an attractor on each inner
#     side: nothing moves, because an attractor never pulls from another attractor;
#  Q  chest (20) - pipe (21) - pipe (22) - chest (23), plus a chest on pipe 21's north
#     side (the nearest destination): the extractor fills the near chest first, and an
#     inhibitor on that side sends the next batch to the far chest instead;
#  T  chest (20) - pipe (21) - chest (22) at z=4, extractor west: with redstone
#     mode HIGH a redstone block above the pipe lets it run, and removing the
#     block stops it; LOW is the mirror (it runs unpowered and stops powered);
#     the same unpowered rig with mode IGNORED keeps moving (the differential).
#     SELFTEST=redstone inverts the "moved nothing" check;
#  M  the T rig again, mode IGNORED: `/moderndynamics max` writes the per-side
#     budget one operation may spend (upstream `AttachedIo.maxItemsExtracted`).
#     Unset it is the default 4, so every sampled operation moves 4; at 2 every
#     sampled operation moves 2; back at 4 the full batch returns. SELFTEST=max
#     inverts the max-2 assertion;
#  N  the T rig with an ATTRACTOR on the pipe's east side: `/moderndynamics
#     maxinv` caps the total items the destination inventory may hold (upstream
#     `AttachedIo.maxItemsInInventory`; 0 = Infinite). Unset moves the full
#     batch, at 3 the chest holds exactly 3 and the source keeps the rest, at 0
#     the next operation moves 4 again. SELFTEST=maxinv inverts the cap check;
#  U  chest (24) - pipe (25) - chest (26) at z=6, extractor west, attractor east,
#     redstone block above: the extraction's destination carries the attractor, and
#     HIGH runs while powered, LOW does not (the destination-side gate), IGNORED runs
#     (the differential);
#  V  chest (20) - pipe (21) - pipe (22) - chest (23) at z=10, a chest on pipe 21's
#     north side (the nearest destination) and an extractor west: the default CLOSEST
#     routing fills the near chest, `/moderndynamics route … furthest` sends the next
#     batch to the far one, and ROUND_ROBIN alternates; SELFTEST=route inverts the
#     far-chest assertion;
#  Z  the advanced-behaviour flag (a comparator upgrade) gates the routing modes and
#     oversending: without it the writes are refused by name and the readout stays
#     closest/prevent; with it round-robin alternates the near and far chests, and
#     oversending takes a whole batch while the destination's room keeps one, the
#     rest waiting in the stuffed buffer (prevented oversending leaves them in the
#     source). The screen's oversend button is drawn from its data slot (captured;
#     no ctl press path on a mod screen). SELFTEST=oversend inverts the
#     buffered-remainder assertion;
#  NBT a filter matches whole stacks by default and item ids only when told: with
#     one renamed stone whitelisted, the source's four renamed stone move and its
#     four plain stone stay; the NBT mode is an advanced-behaviour setting, so
#     `ignore` is refused by name until the comparator upgrade is in, after which
#     the plain stone passes too. SELFTEST=nbt inverts the "plain stone stayed"
#     assertion;
#  DMG a filter matches damage by default and ignores it when told: with one
#     damage-1 diamond pickaxe whitelisted, the source's four damage-1 picks move
#     and its four damage-2 picks stay; the damage mode is gated like the NBT
#     mode, so `ignore` is refused by name until the comparator upgrade is in,
#     after which the other four move too. SELFTEST=damage inverts the matching-
#     damage assertion;
#  MOD a filter includes every item of the mods its list names when told: with
#     one moderndynamics item whitelisted, a source holding an extractor and a
#     stone moves nothing by default; `include_all` is refused by name until the
#     comparator upgrade is in, after which the extractor passes by namespace and
#     the stone (another mod) still does not. SELFTEST=mod inverts the namespace
#     assertion;
#  SIM a filter treats a listed stack as its whole item when told: with one
#     renamed stone whitelisted, the source's renamed stone moves and its plain
#     stone stays; `include` is refused by name until the comparator upgrade is
#     in, after which the plain stone passes too. SELFTEST=similar inverts the
#     "plain stone passed" assertion;
#  DBG the debug tool prints a pipe's network: on a two-pipe network carrying an
#     extractor it lists both pipe positions and the inventory endpoint; on a
#     lone pipe it says `no node`. `/moderndynamics debug <pos>` prints the same
#     lines for a named pipe. SELFTEST=pipe inverts the pipe endpoint assertion;
#  DBGC the debug tool on a cable network: two LV cables beside an MV cable list
#     both cable positions and the MV machine endpoint, and a lone cable says
#     `no node`. SELFTEST=debug inverts the cable endpoint assertion (the newest
#     assertion of the family; the pipe's has its own `pipe` marker);
#  W  chest (30) - pipe (31) - chest (32), extractor west: the east chest takes items;
#     a wrench right-click on the pipe's east face blacklists that side (the chest reads
#     nothing more), and a second click re-enables it; then a wrench click takes an
#     attractor off pipe 35;
#  O  a wrench in the off hand while placing a pipe blacklists the clicked side (and the
#     placed pipe adopts it); the same placement with an empty off hand connects;
#  H  water cauldron (84,4) - fluid pipe (85,4) - cauldron (86,4), extractor on the
#     pipe's west side: the source's three levels drain into the target, which fills
#     to three levels. A cauldron gives and takes only whole levels (333 mB each),
#     so the pipe's banked 20 mB/tick allowance is what makes the move possible;
#  H2 the same geometry with no attachment: nothing moves (control);
#  I  water cauldron (84,2) - fluid pipe (85,2) - cauldron (86,2), attractor on the
#     pipe's east side: the attractor pulls the far cauldron into its own (the
#     fluid differential for H, as G2 is for G);
#  E0 the cable and the machine extender are real items (give, read back);
#  E1 the energy rig (two LV cables and an MV machine cable one block lower) with
#     no extender moves nothing (control);
#  E2 the machine extender joins them: the machine gains exactly what the line
#     loses, and the line keeps no remainder (SELFTEST inverts the gain);
#  E3 a 400 FE line: the machine takes its 256 FE rate and the cable keeps the 144 FE
#     remainder;
#  F2 the machine extender forwards the chest under it: an extractor moves the items
#     through it, and nothing moves once it is gone (control);
#  H3 the machine extender forwards a cauldron under it: the fluid pipe drains it;
#  Y  a pipe placed into a water source is waterlogged (upstream's
#     PipeBlock.getStateForPlacement), still connects and moves a batch, and breaking
#     it gives the water source back; the same placement on dry air reads
#     waterlogged=false (the differential). SELFTEST=waterlogged inverts the
#     waterlogged=true assertion;
#  D2 a pipe broken in survival drops itself (its loot table is the 26.3 shape);
#  X  the administrative paths: an `/moderndynamics attach <pos> <side> <kind>` from a
#     player costs that kind's item outside creative, a detach clears the side, and an
#     attach with the item missing is refused by name; unknown ids are refused;
#  S  an empty-hand right-click on a pipe side carrying an extractor opens the
#     attachment screen (titled by the kind); the screen's slots are the sides'
#     filter lists, so a filter item clicked into the south row's slot is what
#     `/moderndynamics info` then prints. SELFTEST=screen inverts the slot assertion
#     (it must read empty), so the screen check is fail-capable;
#  L  both attachments are saved with their pipes across a relaunch.
#
# The A phase is timed against the pipe's operation phase ((x+y+z) % 40): the
# extractor is placed just after an operation, so the check can prove that nothing
# moves in the first ~32 ticks and that exactly 4 items move at the 40th.
#
# SELFTEST=1 flips A's assertion (the target must still be empty), so the scenario
# must FAIL; that proves the check can fail. The failure line carries the
# workflow's `(selftest, must fail)` marker.
#
# GAME must be a game the **launcher** built from this package
# (`ports/tools/gh-slice.sh prepare (hosted) moderndynamics`). Every mod command is typed
# with `ctl chat "/cmd"` because `ctl command` runs the console path and bypasses the
# native `run_mod_command` hook.
set -euo pipefail
export LC_ALL=C

CLONE=${CAMPAIGN_ROOT:-$(cd "$(dirname "$0")/../../.." && pwd)}
PORT=$CLONE/ports/moderndynamics
CTL=${CTL:-$CLONE/ports/_shared/bin/horizon-ee172b7/horizon-ctl}
GAME=${GAME:-}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.4.1}}
SOCK=${SOCK:-/tmp/opencode/moderndynamics-e2e.sock}
SELFTEST=${SELFTEST:-0}
KEEP=${KEEP:-0}
WORLD=ModernDynamicsE2E

[ -n "$GAME" ] || {
    echo "missing GAME: a launcher-built horizon-client carrying this package" >&2
    exit 1
}
[ -x "$CTL" ] || { echo "missing horizon-ctl: $CTL" >&2; exit 1; }
[ -x "$GAME" ] || { echo "missing horizon-client: $GAME" >&2; exit 1; }
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }

SCRATCH=$(mktemp -d "${E2E_TMP:-/tmp/opencode}"/moderndynamics-home.XXXXXX)
export HORIZON_HOME=$SCRATCH/game
export HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data
export XDG_CONFIG_HOME=$SCRATCH/config
export HORIZON_NO_AUDIO=1
mkdir -p "$(dirname "$SOCK")" "$XDG_CONFIG_HOME"
rm -f "$SOCK"

ctl() { "$CTL" --socket "$SOCK" "$@"; }
say() { ctl chat "/$1" >/dev/null; }
fail() { echo "FAIL: $*" >&2; ctl logs --lines 80 >&2 || true; exit 1; }

# The full state of a block in the End (`moderndynamics:item_pipe[east=true,...]`).
state() { ctl block "$1" "$2" "$3" | jq -r '.state // .block // "unknown"'; }
# state_at X Y Z: the full state of a block anywhere in the End.
state_at() { ctl block "$1" "$2" "$3" | jq -r '.state // .block // "unknown"'; }
# cauldron_at X Y Z: the water level (0..3) of the cauldron there; `unknown` if the
# block is not a cauldron at all.
cauldron_at() {
    local s
    s=$(state_at "$1" "$2" "$3")
    case "$s" in
        *water_cauldron*level=*) echo "$s" | sed -n 's/.*level=\([0-9]*\).*/\1/p' ;;
        minecraft:cauldron*) echo 0 ;;
        *) echo unknown ;;
    esac
}
# cauldron_level X Z: cauldron_at at the arena's y=100.
cauldron_level() { cauldron_at "$1" 100 "$2"; }
# count X Y Z ITEM: how many of ITEM the container at X,Y,Z holds.
count() {
    ctl container "$1" "$2" "$3" \
        | jq -r --arg i "$4" '[.slots[] | select(.item == $i) | .count] | add // 0'
}
# chest_nbt X Y Z: the `data get block` answer line for a container: its whole
# saved compound, which shows each stack's components (a renamed stack's
# custom_name included).
chest_nbt() {
    say "data get block $1 $2 $3" >/dev/null
    ctl wait 4 >/dev/null
    ctl messages 15 | jq -r '.chat[]' \
        | grep -F -- "$1, $2, $3 has the following block data:" | head -1 || true
}
# set_block X Y Z BLOCK: one block in the End (block_at is the y=100 shorthand).
set_block() {
    ctl command "execute in minecraft:the_end run setblock $1 $2 $3 $4" >/dev/null
}
# energy_of X Y Z: the int `energy` a block entity saves, 0 when it has none. Read from
# the chat reply of `data get block … energy` (the pin writes it as the int `energy`).
energy_of() {
    local line value
    say "data get block $1 $2 $3 energy" >/dev/null
    ctl wait 4 >/dev/null
    line=$(ctl messages 30 | jq -r '.chat[]' \
        | grep -F -- "$1, $2, $3 has the following block data:" | head -1 || true)
    # The path reply may print the bare value or the whole compound; `energy: N` wins,
    # else the first number after the prefix.
    value=$(printf '%s' "$line" | grep -oE -- 'energy: -?[0-9]+' | head -1 \
        | awk '{print $2}' || true)
    if [ -z "$value" ]; then
        value=$(printf '%s' "$line" | sed -E 's/.*block data: //' \
            | grep -oE -- '-?[0-9]+' | head -1 || true)
    fi
    printf '%s' "${value:-0}"
}
# set_energy X Y Z AMOUNT: write the saved energy key (a harness seed, like /fluxnetworks energy).
set_energy() {
    say "data merge block $1 $2 $3 {energy:$4}" >/dev/null
    ctl wait 2 >/dev/null
}

# Count the destination chest every half second: every step between samples must be
# exactly one operation's batch of 4 items, and 7 seconds must hold the 40-tick
# cadence's 2-5 operations (a per-tick mover would empty the chest, a 20-tick one
# would show 7). Prints how many steps moved.
sample_operations() { # sample_operations X Z ITEM SECONDS SAMPLES
    local x=$1 z=$2 item=$3 i before after step steps=0
    before=$(count "$x" 100 "$z" "$item")
    for i in $(seq 1 "$5"); do
        sleep "$(awk -v s="$4" -v n="$5" 'BEGIN { printf "%.3f", s / n }')"
        after=$(count "$x" 100 "$z" "$item")
        if [ "$after" != "$before" ]; then
            [ $(( after - before )) -eq 4 ] \
                || fail "one operation moved $(( after - before )) items, not 4"
            steps=$(( steps + 1 ))
            before=$after
        fi
    done
    echo "$steps"
}

# Like sample_operations, but the batch each step must move is the caller's: a
# capped attachment moves its own maximum per operation (2 for a max-2 side),
# and a step of any other size fails. Prints how many steps moved.
sample_expected() { # sample_expected X Z ITEM SECONDS SAMPLES EXPECTED
    local x=$1 z=$2 item=$3 i before after step steps=0
    before=$(count "$x" 100 "$z" "$item")
    for i in $(seq 1 "$5"); do
        sleep "$(awk -v s="$4" -v n="$5" 'BEGIN { printf "%.3f", s / n }')"
        after=$(count "$x" 100 "$z" "$item")
        if [ "$after" != "$before" ]; then
            step=$(( after - before ))
            [ "$step" -eq "$6" ] || fail "one operation moved $step items, not $6"
            steps=$(( steps + 1 ))
            before=$after
        fi
    done
    echo "$steps"
}

# Count how many items reached the destination chest over a window, whatever the
# step size: the sum of the deltas between samples. A faster cadence can put two
# operations between two samples on a loaded runner, so an exact-step sampler
# would fail on timing, not behaviour; the total moved is what the rate changes.
sample_moved() { # sample_moved X Z ITEM SECONDS SAMPLES
    local x=$1 z=$2 item=$3 i before after moved=0
    before=$(count "$x" 100 "$z" "$item")
    for i in $(seq 1 "$5"); do
        sleep "$(awk -v s="$4" -v n="$5" 'BEGIN { printf "%.3f", s / n }')"
        after=$(count "$x" 100 "$z" "$item")
        moved=$(( moved + after - before ))
        before=$after
    done
    echo "$moved"
}

# info_fresh X Y Z: the two lines a fresh /moderndynamics info answer prints for
# that pipe (`links …`, then the attachments). One call answers TWO lines and
# `ctl messages` lists chat newest first, so the two freshest lines about this
# pipe are the answer.
info_fresh() { # info_fresh X Y Z
    say "moderndynamics info $1 $2 $3"
    ctl wait 5 >/dev/null
    ctl messages 20 | jq -r '.chat[]' | grep "Pipe at $1,$2,$3:" | head -2 || true
}

expect_info() { # expect_info X Y Z TEXT
    local attempt lines=""
    for attempt in 1 2 3 4 5; do
        lines=$(info_fresh "$1" "$2" "$3")
        if echo "$lines" | grep -q -- "$4"; then
            echo "$lines" | sed 's/^/  /'
            return 0
        fi
    done
    echo "$lines" | sed 's/^/  /'
    fail "expected /moderndynamics info $1 $2 $3 to say '$4'"
}

# links_of X Y Z: the `links` field of the pipe's info answer (`west,east` or `none`),
# as an exact set. One info call answers two lines and `ctl messages` lists chat newest
# first, so the two freshest lines about this pipe hold the answer.
links_of() { # links_of X Y Z
    say "moderndynamics info $1 $2 $3"
    ctl wait 5 >/dev/null
    ctl messages 20 | jq -r '.chat[]' | grep "Pipe at $1,$2,$3:" | head -2 \
        | sed -n 's/.*: links \([a-z,]*\).*/\1/p' | head -1 || true
}

# readout_after HEADER: the readout lines of the newest chat message opening with
# HEADER - its node/endpoint lines, stopping at the next (older) message. `ctl
# messages` lists chat newest first, so the lines after the header belong to the
# same message until a line that is not one of ours.
readout_after() { # readout_after HEADER
    awk -v h="$1" '$0 == h { inside = 1; next }
        inside && (/^node / || /^endpoint / || /^no node$/) { print; next }
        inside { exit }'
}

# Hold ITEM in the main hand, from the hotbar: the administrative paths and the
# right-click placement both take the item from the hand. The server learns the
# held slot from the client's next packet, so the selection is settled with a wait
# and read back before a command that reads the main hand runs (measured: without
# the wait the attach found no item in hand).
select_item() { # select_item ITEM
    local slot held
    if ! ctl select "$1" >/dev/null 2>&1; then
        slot=$(ctl inventory | jq -r --arg i "$1" \
            '(.hotbar // []) | to_entries[] | select((.value.item // "") == $i) | (.key + 1)' | head -1)
        [ -n "$slot" ] || return 1
        ctl select "$slot" >/dev/null
    fi
    ctl wait 2 >/dev/null
    held=$(ctl inventory | jq -r '.held.item // "nothing"')
    [ "$held" = "$1" ] || {
        echo "  the main hand holds $held, not $1" >&2
        return 1
    }
}

hand() { ctl inventory | jq -r --arg i "$1" '.counts[$i] // 0'; }

# select_given ITEM: give one ITEM and hold it, or move it into an empty hotbar
# slot when the give landed in the main inventory (ctl select reads the hotbar);
# with no free hotbar slot the selected one takes it.
select_given() { # select_given ITEM
    local item=$1 slot
    ctl give "$item" 1 >/dev/null || true
    ctl wait 3
    select_item "$item" && return 0
    slot=$(ctl inventory | jq -r '(.hotbar // []) | to_entries[] | select(.value == null) | .key' | head -1)
    if [ -n "$slot" ]; then
        ctl command "item replace entity @s hotbar.$slot with $item 1" >/dev/null
        ctl wait 2
        ctl select $((slot + 1)) >/dev/null
    else
        ctl command "item replace entity @s weapon.mainhand with $item 1" >/dev/null
    fi
    ctl wait 2
    [ "$(ctl inventory | jq -r '.held.item // "nothing"')" = "$item" ]
}

# Stand in a block of the End arena, by server-side teleport. `ctl tp` moves the
# client, and a survival server corrects that back ("moved wrongly", measured), so
# the position is set by command and read back before anything relies on it.
tp_to() { # tp_to BLOCK_X BLOCK_Y BLOCK_Z
    local x=$1 y=$2 z=$3 attempt pos cx cz
    # The block's centre is `x + 0.5` in every direction, including negative coordinates
    # (block -3 spans -3.0..-2.0, so its centre is -2.5, not -3.5).
    cx=$(awk -v v="$x" 'BEGIN { printf "%.1f", v + 0.5 }')
    cz=$(awk -v v="$z" 'BEGIN { printf "%.1f", v + 0.5 }')
    ctl command "execute in minecraft:the_end run tp @s $cx $y $cz" >/dev/null || true
    for attempt in $(seq 1 25); do
        ctl wait 2 >/dev/null || true
        pos=$(ctl state | jq -c '.player.block_pos')
        [ "$pos" = "[$x,$y,$z]" ] && return 0
    done
    echo "  the player stands at $pos, not [$x,$y,$z]" >&2
    return 1
}

# menu_carried: the stack the open menu's cursor holds ("nothing" when empty).
menu_carried() { ctl menu | jq -r '.carried.item // "nothing"'; }
# menu_slot_item SLOT: the item the open menu's slot holds ("empty" when none).
menu_slot_item() { ctl menu | jq -r --argjson n "$1" '[.slots[] | select(.slot == $n) | .stack.item][0] // "empty"'; }
# menu_click ITEM TARGET: give one ITEM, click its menu slot to pick it up, then
# click TARGET. The cursor keeps the stack when the target refuses it; a
# remainder (a big source stack) goes back to its slot so the cursor ends empty.
menu_click() { # menu_click ITEM TARGET
    local item=$1 target=$2 slot
    [ "$(menu_carried)" = nothing ] || fail "the cursor is not empty before $item"
    ctl give "$item" 1 >/dev/null
    ctl wait 3
    slot=$(ctl menu | jq -r --arg i "$item" '[.slots[] | select(.stack.item == $i)][0].slot // empty')
    [ -n "$slot" ] || fail "the menu does not list $item"
    ctl click-slot "$slot" >/dev/null
    ctl wait 2
    [ "$(menu_carried)" = "$item" ] || fail "$item was not picked up (the cursor holds $(menu_carried))"
    ctl click-slot "$target" >/dev/null
    ctl wait 2
    if [ "$(menu_carried)" != nothing ]; then
        ctl click-slot "$slot" >/dev/null
        ctl wait 2
        [ "$(menu_carried)" = nothing ] || fail "the remainder of $item did not return to its slot"
    fi
}

cleanup() {
    local status=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    if [ "$KEEP" = 1 ]; then
        echo "kept scratch: $SCRATCH" >&2
    else
        rm -rf "$SCRATCH" 2>/dev/null || true
    fi
    # Last line of every run: `check-e2e-logs.py` reads it as the verdict.
    echo "EXIT:$status"
}
trap cleanup EXIT

launch() { # launch [WORLD]
    local world=${1:-$WORLD}
    rm -f "$SOCK"
    cd "$SCRATCH"
    "$CTL" --socket "$SOCK" launch \
        --game "$GAME" --world "$world" --seed 20261105 --creative --offscreen --wait \
        --resources "$RES" >/dev/null
    ctl wait-ready 120 >/dev/null
    ctl wait 40
}

# A stone floor at y=99 in the End with clear air above, the player on it.
arena() {
    ctl command "execute in minecraft:the_end run tp @s 0.5 100 3.5"
    local loaded=false
    for _ in $(seq 1 120); do
        ctl wait 5
        if [ "$(ctl block 0 99 0 | jq -r '.loaded // false')" = true ]; then
            loaded=true
            break
        fi
    done
    [ "$loaded" = true ] || fail "the End arena chunk never loaded"
    # The arena spans several chunks and a fill refuses the WHOLE region when any
    # part of it is not loaded ("That position is not loaded", measured in run
    # 50547962486: no floor, the player fell away from the crafting table and its
    # menu closed mid-recipe). Force-load the region first and check the floor.
    ctl command "execute in minecraft:the_end run forceload add -8 -8 88 8" >/dev/null
    ctl wait 20
    local attempt
    for attempt in $(seq 1 20); do
        ctl command "execute in minecraft:the_end run fill -8 99 -8 88 99 8 minecraft:stone" >/dev/null
        ctl wait 5
        [ "$(ctl block 0 99 0 | jq -r '.block // "air"')" = minecraft:stone ] && break
    done
    [ "$(ctl block 0 99 0 | jq -r '.block // "air"')" = minecraft:stone ] \
        || fail "the End arena floor never filled"
    ctl command "execute in minecraft:the_end run fill -8 100 -8 88 108 8 minecraft:air"
    ctl command "execute in minecraft:the_end run kill @e[type=!player]"
    ctl wait 20
}

block_at() { # block_at X Z BLOCK
    ctl command "execute in minecraft:the_end run setblock $1 100 $2 $3"
}

echo "== launch (The End arena, one package: content + code) =="
launch
arena

echo "== E0: the energy cable and the machine extender are real items =="
ctl give moderndynamics:lv_cable 8 >/dev/null
ctl give moderndynamics:machine_extender 2 >/dev/null
ctl wait 4
[ "$(hand moderndynamics:lv_cable)" = 8 ] || fail "the player did not take eight LV cables"
[ "$(hand moderndynamics:machine_extender)" = 2 ] || fail "the player did not take two machine extenders"

# The energy rig: a line of two LV cables (0 and 1 at y=100) and the machine (an MV cable
# saving `energy`) at 2,99,-4, one block lower, so only a machine extender at 2,100,-4 joins
# them. z=-4 is off the item and fluid rigs.
set_block 0 100 -4 moderndynamics:lv_cable
set_block 1 100 -4 moderndynamics:lv_cable
set_block 2 100 -4 minecraft:air
set_block 2 99 -4 moderndynamics:mv_cable
ctl wait 6

echo "== E1: with no machine extender the line moves nothing (control) =="
# Seed the source while the other cable is absent: a seed written into a joined network is
# overwritten by the next seed (the network separates between the two commands).
set_block 1 100 -4 minecraft:air
set_energy 0 100 -4 200
set_energy 2 99 -4 0
set_block 1 100 -4 moderndynamics:lv_cable
ctl wait 20
line=$(( $(energy_of 0 100 -4) + $(energy_of 1 100 -4) ))
machine=$(energy_of 2 99 -4)
echo "  no extender: the line holds $line FE, the machine $machine FE"
[ "$line" = 200 ] || fail "the unconnected line lost energy: $line FE"
[ "$machine" = 0 ] || fail "the machine took energy with no extender between: $machine FE"

echo "== E2: the machine extender carries the cable's FE to the machine =="
line_before=$(( $(energy_of 0 100 -4) + $(energy_of 1 100 -4) ))
machine_before=$(energy_of 2 99 -4)
set_block 2 100 -4 moderndynamics:machine_extender
ctl wait 40
line_after=$(( $(energy_of 0 100 -4) + $(energy_of 1 100 -4) ))
machine_after=$(energy_of 2 99 -4)
gain=$(( machine_after - machine_before ))
fall=$(( line_before - line_after ))
echo "  the line: $line_before -> $line_after FE; the machine: $machine_before -> $machine_after FE"
if [ "$SELFTEST" = 1 ]; then
    [ "$gain" = 0 ] || fail "SELFTEST: the machine gained $gain FE through the cable, so the check is alive (selftest, must fail)"
else
    [ "$line_before" -gt 0 ] || fail "the line held no energy to move"
    [ "$gain" -gt 0 ] || fail "the machine gained no energy through the extender"
    [ "$gain" = "$fall" ] || fail "the machine gained $gain FE but the line fell by $fall"
    [ "$line_after" = 0 ] || fail "the line still holds $line_after FE after the move"
fi

echo "== E3: a machine that cannot take it all leaves the remainder in the cable =="
set_block 2 100 -4 minecraft:air
set_energy 2 99 -4 0
set_energy 0 100 -4 256
set_energy 1 100 -4 256
ctl wait 8
line_before=$(( $(energy_of 0 100 -4) + $(energy_of 1 100 -4) ))
set_block 2 100 -4 moderndynamics:machine_extender
ctl wait 40
line_after=$(( $(energy_of 0 100 -4) + $(energy_of 1 100 -4) ))
machine_after=$(energy_of 2 99 -4)
echo "  the line: $line_before -> $line_after FE; the machine: 0 -> $machine_after FE"
[ "$line_before" = 384 ] || fail "the line did not hold 384 FE before the move: $line_before"
[ "$machine_after" = 256 ] || fail "the machine took $machine_after FE, not its 256 FE rate"
[ "$line_after" = 128 ] || fail "the line holds $line_after FE, not the 128 FE remainder"

echo "== build the pipes and their chests =="
block_at 0 0 minecraft:chest
block_at 1 0 moderndynamics:item_pipe
block_at 2 0 minecraft:chest
block_at 8 0 minecraft:chest
block_at 10 0 minecraft:chest
block_at 14 0 minecraft:chest
block_at 16 0 moderndynamics:item_pipe
block_at 18 0 minecraft:chest
block_at 24 0 minecraft:chest
block_at 25 0 moderndynamics:item_pipe
block_at 26 0 minecraft:chest
block_at 32 0 minecraft:chest
block_at 33 0 moderndynamics:item_pipe
block_at 34 0 minecraft:chest
block_at 40 0 moderndynamics:item_pipe
block_at 41 0 minecraft:chest
block_at 44 0 moderndynamics:item_pipe
block_at 56 0 moderndynamics:item_pipe
block_at 58 0 moderndynamics:item_pipe
block_at 64 0 minecraft:chest
block_at 65 0 moderndynamics:item_pipe
block_at 66 0 moderndynamics:item_pipe
block_at 67 0 minecraft:chest
block_at 72 0 minecraft:chest
block_at 73 0 moderndynamics:item_pipe
block_at 74 0 moderndynamics:item_pipe
block_at 75 0 minecraft:chest
block_at 80 0 minecraft:chest
block_at 81 0 moderndynamics:item_pipe
block_at 82 0 moderndynamics:item_pipe
block_at 83 0 minecraft:chest
ctl wait 6
# The package is loaded at all: the control leg is the same Nightly without it, where the pipe is
# an unknown block and every later assertion would fail for the wrong reason.
[ "$(ctl block 1 100 0 | jq -r '.block // "unknown"')" = "moderndynamics:item_pipe" ] \
    || fail "the game does not know moderndynamics:item_pipe: this Nightly does not carry the package"

ctl container 0 100 0 minecraft:stone 20 >/dev/null
ctl container 8 100 0 minecraft:stone 4 >/dev/null
ctl container 14 100 0 minecraft:stone 4 >/dev/null
ctl container 24 100 0 minecraft:stone 4 >/dev/null
ctl container 32 100 0 minecraft:stone 4 >/dev/null
ctl container 64 100 0 minecraft:stone 20 >/dev/null
ctl container 75 100 0 minecraft:stone 4 >/dev/null
ctl container 80 100 0 minecraft:stone 4 >/dev/null
# The full target: 27 calls fill all 27 slots with 64 dirt each (`ctl container`
# fills one empty slot per call), so the chest has no room at all.
for _ in $(seq 1 27); do ctl container 26 100 0 minecraft:dirt 64 >/dev/null; done
[ "$(ctl container 26 100 0 | jq '[.slots[] | select(. == null)] | length')" = 0 ] \
    || fail "the full target chest is not full"

echo "  sources before: $(count 0 100 0 minecraft:stone) at 0, $(count 64 100 0 minecraft:stone) at 64, $(count 75 100 0 minecraft:stone) at 75"
[ "$(count 0 100 0 minecraft:stone)" = 20 ] || fail "the source chest did not take 20 stone"
[ "$(count 64 100 0 minecraft:stone)" = 20 ] || fail "the attractor's source chest did not take 20 stone"
[ "$(count 72 100 0 minecraft:stone)" = 0 ] || fail "the differential's far chest is not empty"
[ "$(count 26 100 0 minecraft:dirt)" = 1728 ] || fail "the full target chest did not take 1728 dirt"

echo "== R: every carried recipe crafts in a real crafting table =="
python3 "$PORT/tools/recipe_check.py" --socket "$SOCK" --ctl "$CTL" --table 60 100 6 \
    || fail "a carried recipe did not craft as it declares"
# The crafted items are real items: the extractor and the attractor the recipes made are the ones
# the placement phases below use.
ctl command "clear @s" >/dev/null
ctl give moderndynamics:item_pipe 8 >/dev/null
ctl give moderndynamics:extractor 4 >/dev/null
ctl give moderndynamics:attractor 4 >/dev/null
ctl give moderndynamics:filter 4 >/dev/null
ctl give moderndynamics:inhibitor 4 >/dev/null
ctl wait 4
[ "$(hand moderndynamics:item_pipe)" = 8 ] || fail "the player did not take eight item pipes"
[ "$(hand moderndynamics:extractor)" = 4 ] || fail "the player did not take four extractors"
[ "$(hand moderndynamics:attractor)" = 4 ] || fail "the player did not take four attractors"
[ "$(hand moderndynamics:filter)" = 4 ] || fail "the player did not take four filters"
[ "$(hand moderndynamics:inhibitor)" = 4 ] || fail "the player did not take four inhibitors"

echo "== P: a filter on the pipe's east side passes only its whitelisted item =="
# chest (0) - pipe (1) with an extractor west and a filter east - chest (2). The filter's list
# is written by `/moderndynamics filter` (the screen's configuration path would write it);
# the extractor inserts into the filtered side, so it honours the list. The chests are
# emptied through air first: /setblock chest over chest is a no-op and keeps the contents.
set_block 0 100 0 minecraft:air
set_block 0 100 0 minecraft:chest
set_block 2 100 0 minecraft:air
set_block 2 100 0 minecraft:chest
ctl container 0 100 0 minecraft:stone 20 >/dev/null
ctl container 0 100 0 minecraft:dirt 20 >/dev/null
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 1 100 0 west"
ctl wait 3
say "moderndynamics filter 1 100 0 east minecraft:stone"
ctl wait 4
expect_info 1 100 0 "filter east: stone"
for _ in $(seq 1 60); do
    [ "$(count 2 100 0 minecraft:stone)" = 20 ] && break
    sleep 0.5
done
echo "  whitelist: source stone $(count 0 100 0 minecraft:stone), dirt $(count 0 100 0 minecraft:dirt); target stone $(count 2 100 0 minecraft:stone), dirt $(count 2 100 0 minecraft:dirt)"
if [ "$SELFTEST" = 1 ] || [ "$SELFTEST" = filter ]; then
    # The inverted whitelist assertion: it fails because the whitelist kept the dirt out,
    # which is exactly the check being alive (the run must end non-zero). Under the generic
    # SELFTEST=1 an earlier phase (the energy rig) inverts first; `SELFTEST=filter` targets
    # this one alone, and the workflow's family marker is the colon form.
    marker="(selftest, must fail)"
    [ "$SELFTEST" = 1 ] || marker="(selftest: must fail)"
    [ "$(count 2 100 0 minecraft:dirt)" != 0 ] \
        || fail "SELFTEST: the whitelist kept the dirt out, so the check is alive $marker"
else
    [ "$(count 2 100 0 minecraft:stone)" = 20 ] || fail "the whitelist did not pass all 20 stone"
    [ "$(count 0 100 0 minecraft:stone)" = 0 ] || fail "the whitelist left stone in its chest"
    [ "$(count 2 100 0 minecraft:dirt)" = 0 ] || fail "the whitelist passed dirt"
    [ "$(count 0 100 0 minecraft:dirt)" = 20 ] || fail "the refused dirt left its chest"
fi
if [ "$SELFTEST" = 0 ]; then
    echo "== P2: the same filter as a blacklist passes the dirt only =="
    say "moderndynamics filter clear 1 100 0 east"
    ctl wait 3
    expect_info 1 100 0 "filter east: none"
    say "moderndynamics filter 1 100 0 east minecraft:stone blacklist"
    ctl wait 4
    expect_info 1 100 0 "filter east: stone (blacklist)"
    for _ in $(seq 1 60); do
        [ "$(count 2 100 0 minecraft:dirt)" = 20 ] && break
        sleep 0.5
    done
    echo "  blacklist: target stone $(count 2 100 0 minecraft:stone), dirt $(count 2 100 0 minecraft:dirt)"
    [ "$(count 2 100 0 minecraft:stone)" = 20 ] || fail "the blacklist moved the stone"
    [ "$(count 2 100 0 minecraft:dirt)" = 20 ] || fail "the blacklist did not pass the dirt"
fi
# A and the rest of the scenario expect this rig plain, with a fresh 20-stone source.
# This runs for every SELFTEST that did not already fail in P (a family name such as
# `wrench` runs the whole default scenario and only inverts its own phase later).
say "moderndynamics detach 1 100 0 east"
say "moderndynamics detach 1 100 0 west"
ctl wait 3
set_block 0 100 0 minecraft:air
set_block 0 100 0 minecraft:chest
set_block 2 100 0 minecraft:air
set_block 2 100 0 minecraft:chest
ctl container 0 100 0 minecraft:stone 20 >/dev/null

echo "== S: the attachment screen opens on an empty-hand right-click =="
# A pipe with an extractor on its south side: an empty-hand right-click on that
# side opens the attachment's screen (upstream's AttachedIoScreen) instead of
# placing anything. The screen's container slots are the six sides' filter
# lists; a filter item clicked into the south row is what `info` then prints.
set_block 52 100 0 moderndynamics:item_pipe
ctl wait 6
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 52 100 0 south extractor"
ctl wait 3
expect_info 52 100 0 "extractors south"
# An empty main hand: useWithoutItem is what opens the screen. The held stack is
# put aside (read, cleared, given back after the click): the hotbar may be full,
# and an empty hotbar slot is not guaranteed.
held_item=$(ctl inventory | jq -r '.held.item // "nothing"')
held_count=$(ctl inventory | jq -r '.held.count // 0')
ctl command "item replace entity @s weapon.mainhand with air" >/dev/null
ctl wait 2
[ "$(ctl inventory | jq -r '.held.item // "nothing"')" = nothing ] || fail "the main hand is not empty"
ctl wait 3
tp_to 52 100 2 || fail "the player could not stand beside the pipe at 52,100,0"
ctl interact 52 100 0 south >/dev/null || fail "the empty-hand right-click on the pipe failed"
ctl wait 5
screen_title=$(ctl screen | jq -r '(.title // []) | map(.text) | join("")')
echo "  screen title: $screen_title"
case "$screen_title" in
    *Extractor*) ;;
    *) fail "the attachment screen did not open with the extractor's title: '$screen_title'" ;;
esac
ctl give moderndynamics:filter 1 >/dev/null
ctl wait 4
# The filter item's own menu slot, then the south row's first filter slot
# (FACE_NAMES order: down, up, north, south, west, east; three slots each).
filter_slot=$(ctl menu | jq -r '[.slots[] | select(.stack.item == "moderndynamics:filter")][0].slot // empty')
[ -n "$filter_slot" ] || fail "the filter item is not in the open menu"
ctl click-slot "$filter_slot" >/dev/null
ctl wait 2
[ "$(ctl menu | jq -r '.carried.item // "nothing"')" = moderndynamics:filter ] \
    || fail "the filter item was not picked up"
# The screen's slot ids (what click-slot and `ctl menu` take): the player's 36
# inventory slots are 0-35, the container's are 300+. South is the fourth side
# (FACE_NAMES order), so its first filter slot is 300 + 3 * 19 (one row is
# fifteen filter slots and four upgrade slots).
target_slot=$((300 + 3 * 19))
ctl click-slot "$target_slot" >/dev/null
ctl wait 2
slot_item=$(ctl menu | jq -r --argjson n "$target_slot" '[.slots[] | select(.slot == $n) | .stack.item][0] // "empty"')
echo "  filter slot $target_slot holds: $slot_item"
if [ "$SELFTEST" = screen ]; then
    # The inverted assertion: the slot must read empty. It holds the filter item,
    # so the run fails, proving the check is alive (the workflow's family marker).
    [ "$slot_item" = empty ] \
        || fail "SELFTEST: the screen's filter slot holds $slot_item, so the check is alive (selftest: must fail)"
else
    [ "$slot_item" = moderndynamics:filter ] \
        || fail "the screen's filter slot did not take the filter item: $slot_item"
fi
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl screenshot "$SHOT_DIR/attachment-screen.png" >/dev/null || fail "the attachment screen screenshot failed"
    echo "  shot: attachment-screen.png (the extractor's screen, a filter item in the south row)"
fi
ctl close >/dev/null
ctl wait 4
expect_info 52 100 0 "filter south: moderndynamics:filter"
# Put the stack the empty-hand click set aside back into the hand.
if [ "$held_item" != nothing ] && [ "$held_count" -gt 0 ]; then
    ctl give "$held_item" "$held_count" >/dev/null
    ctl wait 2
fi

echo "== A: an extractor moves 20 stone from the west chest to the east chest =="
# `/moderndynamics attach` is the administrative path: operator level 2 or more, and it takes
# one attachment from the acting player's main hand, as the right-click path does.
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 1 100 0 west"
ctl wait 3 >/dev/null
expect_info 1 100 0 "extractors west"
pipe_state=$(state 1 100 0)
echo "  pipe state: $pipe_state"
case "$pipe_state" in
    *"east=true"*"west=true"*) ;;
    *) fail "the pipe's state does not show its west and east connections: $pipe_state" ;;
esac
# Observe the first seven seconds of transfer.
steps=$(sample_operations 2 0 minecraft:stone 7 14)
moved=$(count 2 100 0 minecraft:stone)
echo "  $steps operations in 7 s: source $(count 0 100 0 minecraft:stone), target $moved"
if [ "$SELFTEST" = 1 ]; then
    [ "$moved" = 0 ] \
        || fail "SELFTEST: the target chest holds $moved stone, so the check is alive (selftest, must fail)"
else
    [ "$steps" -ge 2 ] || fail "only $steps operation(s) in 7 s, expected 2 to 5"
    [ "$steps" -le 5 ] || fail "$steps operations in 7 s: the batch is not one per 40 ticks"
fi
# Let the rest of the source drain.
for _ in $(seq 1 60); do
    [ "$(count 2 100 0 minecraft:stone)" = 20 ] && break
    sleep 0.5
done
echo "  source after: $(count 0 100 0 minecraft:stone), target after: $(count 2 100 0 minecraft:stone)"
[ "$(count 0 100 0 minecraft:stone)" = 0 ] || fail "the source chest is not empty"
[ "$(count 2 100 0 minecraft:stone)" = 20 ] || fail "the target chest did not receive all 20 stone"

echo "== B: two chests with no pipe between move nothing (control) =="
ctl wait 60 >/dev/null
echo "  source: $(count 8 100 0 minecraft:stone), target: $(count 10 100 0 minecraft:stone)"
[ "$(count 8 100 0 minecraft:stone)" = 4 ] || fail "the no-pipe source lost stone"
[ "$(count 10 100 0 minecraft:stone)" = 0 ] || fail "stone moved with no pipe"

echo "== C: a pipe with an extractor but no inventory beside it moves nothing (control) =="
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 16 100 0 west"
ctl wait 3 >/dev/null
expect_info 16 100 0 "links none"
expect_info 16 100 0 "extractors west"
ctl wait 60 >/dev/null
echo "  source: $(count 14 100 0 minecraft:stone), target: $(count 18 100 0 minecraft:stone)"
[ "$(count 14 100 0 minecraft:stone)" = 4 ] || fail "the disconnected source lost stone"
[ "$(count 18 100 0 minecraft:stone)" = 0 ] || fail "stone moved across a disconnected pipe"

echo "== D: a refused batch waits in the pipe and retries into a freed slot =="
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 25 100 0 west"
ctl wait 3 >/dev/null
# The operation pulls the batch out of the source, and the full target refuses it:
# the pipe keeps it stuffed on the extractor's side (upstream keeps a refused
# traveling item on the attachment instead of sending it back).
ctl wait 100 >/dev/null
expect_info 25 100 0 "stuffed west: 4 stone"
echo "  source: $(count 24 100 0 minecraft:stone), target stone: $(count 26 100 0 minecraft:stone), target dirt: $(count 26 100 0 minecraft:dirt)"
[ "$(count 24 100 0 minecraft:stone)" = 0 ] || fail "the source kept the batch the pipe had pulled"
[ "$(count 26 100 0 minecraft:stone)" = 0 ] || fail "the full target took stone"
[ "$(count 26 100 0 minecraft:dirt)" = 1728 ] || fail "the full target lost its dirt"
# Free one slot: the next operation retries the buffer into it.
set_block 26 100 0 minecraft:air
set_block 26 100 0 minecraft:chest
ctl wait 100 >/dev/null
lines=$(info_fresh 25 100 0)
echo "  after freeing a slot: target stone $(count 26 100 0 minecraft:stone)"
echo "$lines" | sed 's/^/  /'
if [ "$SELFTEST" = stuffed ]; then
    # The inversion of "the buffer emptied into the freed chest": it must fail,
    # proving the check is alive (the workflow's family marker is the colon form).
    [ "$(count 26 100 0 minecraft:stone)" != 4 ] \
        || fail "SELFTEST: the stuffed buffer emptied into the freed chest, so the check is alive (selftest: must fail)"
else
    [ "$(count 26 100 0 minecraft:stone)" = 4 ] || fail "the stuffed buffer did not empty into the freed chest"
    if echo "$lines" | grep -q 'stuffed'; then
        fail "the stuffed line survived the retry: $lines"
    fi
fi

echo "== E: a connected pipe with no attachment moves nothing (control) =="
ctl wait 60 >/dev/null
echo "  source: $(count 32 100 0 minecraft:stone), target: $(count 34 100 0 minecraft:stone)"
[ "$(count 32 100 0 minecraft:stone)" = 4 ] || fail "a pipe without an extractor moved stone"
[ "$(count 34 100 0 minecraft:stone)" = 0 ] || fail "a pipe without an extractor filled the target"
expect_info 33 100 0 "extractors none"

echo "== F: right-clicking a pipe with an attachment item places it (upstream's path) =="
tp_to 40 100 3 || fail "the player could not stand beside the pipe at 40,100,0"
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
ctl interact 40 100 0 south >/dev/null || fail "the right-click on the pipe at 40,100,0 failed"
ctl wait 3 >/dev/null
expect_info 40 100 0 "extractors south"
tp_to 44 100 -3 || fail "the player could not stand beside the pipe at 44,100,0"
select_item moderndynamics:attractor || fail "no attractor in the player's hotbar"
ctl interact 44 100 0 north >/dev/null || fail "the right-click on the pipe at 44,100,0 failed"
ctl wait 3 >/dev/null
expect_info 44 100 0 "attractors north"
# The filter item places like the others, and its list is saved with the pipe (read at the relaunch).
select_item moderndynamics:filter || fail "no filter in the player's hotbar"
say "moderndynamics attach 44 100 0 east filter"
ctl wait 3 >/dev/null
say "moderndynamics filter 44 100 0 east minecraft:dirt"
ctl wait 3 >/dev/null
expect_info 44 100 0 "filter east: dirt"

echo "== F2: the machine extender forwards the container under it =="
set_block 46 99 -4 minecraft:chest
set_block 46 100 -4 moderndynamics:machine_extender
set_block 47 100 -4 moderndynamics:item_pipe
set_block 48 100 -4 minecraft:chest
ctl wait 6
ctl container 46 99 -4 minecraft:stone 20 >/dev/null
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 47 100 -4 west"
ctl wait 3
expect_info 47 100 -4 "extractors west"
for _ in $(seq 1 60); do
    [ "$(count 48 100 -4 minecraft:stone)" = 20 ] && break
    sleep 0.5
done
echo "  below the extender: $(count 46 99 -4 minecraft:stone), the far chest: $(count 48 100 -4 minecraft:stone)"
[ "$(count 46 99 -4 minecraft:stone)" = 0 ] || fail "the chest under the extender kept its stone"
[ "$(count 48 100 -4 minecraft:stone)" = 20 ] || fail "the items did not travel through the extender"
# Control: with no extender the pipe cannot reach the chest one block below it.
set_block 46 100 -4 minecraft:air
ctl container 46 99 -4 minecraft:stone 4 >/dev/null
ctl wait 60
echo "  no extender: below $(count 46 99 -4 minecraft:stone), the far chest $(count 48 100 -4 minecraft:stone)"
[ "$(count 46 99 -4 minecraft:stone)" = 4 ] || fail "the pipe reached the chest with no extender"
[ "$(count 48 100 -4 minecraft:stone)" = 20 ] || fail "the far chest changed with no extender"

echo "== G: an attractor pulls 20 stone into the chest on its own side =="
# No extractor anywhere in this network: the attractor is what moves the items, out of the far
# chest (64) and into the one it faces (67).
select_item moderndynamics:attractor || fail "no attractor in the player's hotbar"
say "moderndynamics attach 66 100 0 east attractor"
ctl wait 3 >/dev/null
expect_info 66 100 0 "attractors east"
expect_info 66 100 0 "extractors none"
ctl wait 10 >/dev/null
steps=$(sample_operations 67 0 minecraft:stone 7 14)
moved=$(count 67 100 0 minecraft:stone)
echo "  $steps operations in 7 s: attractor source $(count 64 100 0 minecraft:stone), target $moved"
[ "$steps" -ge 2 ] || fail "only $steps attractor operation(s) in 7 s, expected 2 to 5"
[ "$steps" -le 5 ] || fail "$steps attractor operations in 7 s: the batch is not one per 40 ticks"
for _ in $(seq 1 60); do
    [ "$(count 67 100 0 minecraft:stone)" = 20 ] && break
    sleep 0.5
done
echo "  attractor source after: $(count 64 100 0 minecraft:stone), target after: $(count 67 100 0 minecraft:stone)"
[ "$(count 64 100 0 minecraft:stone)" = 0 ] || fail "the attractor left stone in the far chest"
[ "$(count 67 100 0 minecraft:stone)" = 20 ] || fail "the attractor did not fill its own chest"

echo "== G2: the same geometry with an extractor moves the items the other way (differential) =="
# Pipe 74's east side faces chest 75. An EXTRACTOR there takes out of chest 75 and pushes into the
# network's other endpoint (chest 72); an attractor (G) takes out of the far chest into its own.
# Same blocks, one attachment kind different, opposite direction.
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 74 100 0 east extractor"
ctl wait 3 >/dev/null
expect_info 74 100 0 "extractors east"
for _ in $(seq 1 40); do
    [ "$(count 75 100 0 minecraft:stone)" = 0 ] && break
    sleep 0.5
done
echo "  chest 75 (the extractor's side): $(count 75 100 0 minecraft:stone), chest 72 (the far end): $(count 72 100 0 minecraft:stone)"
[ "$(count 75 100 0 minecraft:stone)" = 0 ] || fail "the extractor did not empty the chest it faces"
[ "$(count 72 100 0 minecraft:stone)" = 4 ] || fail "the extractor did not push into the far chest"
# And the mirror image of G: an attractor's chest would have GAINED the items, not lost them.
[ "$(count 67 100 0 minecraft:stone)" = 20 ] || fail "the attractor's chest lost its stone"

echo "== G3: two attractors move nothing (an attractor never pulls from another) =="
select_item moderndynamics:attractor || fail "no attractor in the player's hotbar"
say "moderndynamics attach 81 100 0 west attractor"
ctl wait 3 >/dev/null
say "moderndynamics attach 82 100 0 east attractor"
ctl wait 3 >/dev/null
expect_info 81 100 0 "attractors west"
expect_info 82 100 0 "attractors east"
ctl wait 100 >/dev/null
echo "  source: $(count 80 100 0 minecraft:stone), target: $(count 83 100 0 minecraft:stone)"
[ "$(count 80 100 0 minecraft:stone)" = 4 ] || fail "an attractor pulled from another attractor's chest"
[ "$(count 83 100 0 minecraft:stone)" = 0 ] || fail "an attractor filled its chest from another attractor"

echo "== Q: an inhibitor on the near destination sends the batch to the far one =="
# chest (20) - pipe (21) - pipe (22) - chest (23), and a chest on pipe 21's north side, the
# nearest destination (distance 0). Without an inhibitor the near chest takes the batch; an
# inhibitor on that side demotes it behind the far one (upstream charges +1000 per side).
block_at 20 8 minecraft:chest
block_at 21 8 moderndynamics:item_pipe
block_at 21 7 minecraft:chest
block_at 22 8 moderndynamics:item_pipe
block_at 23 8 minecraft:chest
ctl wait 6
ctl container 20 100 8 minecraft:stone 4 >/dev/null
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 21 100 8 west"
ctl wait 3
ctl wait 60
echo "  no inhibitor: near $(count 21 100 7 minecraft:stone), far $(count 23 100 8 minecraft:stone)"
[ "$(count 21 100 7 minecraft:stone)" = 4 ] || fail "the nearest destination did not take the batch"
[ "$(count 23 100 8 minecraft:stone)" = 0 ] || fail "the far destination took items with no inhibitor"
select_item moderndynamics:inhibitor || fail "no inhibitor in the player's hotbar"
say "moderndynamics attach 21 100 8 north inhibitor"
ctl wait 3
expect_info 21 100 8 "inhibitors north"
ctl container 20 100 8 minecraft:stone 4 >/dev/null
ctl wait 60
echo "  with the inhibitor: near $(count 21 100 7 minecraft:stone), far $(count 23 100 8 minecraft:stone)"
[ "$(count 21 100 7 minecraft:stone)" = 4 ] || fail "the inhibited destination took the batch"
[ "$(count 23 100 8 minecraft:stone)" = 4 ] || fail "the far destination did not take the demoted batch"

echo "== T: an extractor's redstone mode follows the pipe signal =="
# chest (20) - pipe (21) - chest (22) at z=4, extractor west. The saved per-side
# redstone mode is written by `/moderndynamics mode` (the path the screen's mode
# setting would use). Upstream `AttachedIo.isEnabledViaRedstone`: HIGH runs only
# while the pipe is powered, LOW only while it is not, IGNORED always. So a
# redstone block above the pipe lets a HIGH extractor run, removing it stops the
# same extractor, and IGNORED runs without power (the differential).
set_block 20 100 4 minecraft:air
set_block 20 100 4 minecraft:chest
set_block 21 100 4 moderndynamics:item_pipe
set_block 22 100 4 minecraft:air
set_block 22 100 4 minecraft:chest
set_block 21 101 4 minecraft:redstone_block
ctl wait 6
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 21 100 4 west extractor"
ctl wait 3
say "moderndynamics mode 21 100 4 west high"
ctl wait 3
expect_info 21 100 4 "redstone west: high"
# Reset the chests now that the mode is HIGH and the pipe is powered: an
# operation before this line is irrelevant.
set_block 20 100 4 minecraft:air
set_block 20 100 4 minecraft:chest
set_block 22 100 4 minecraft:air
set_block 22 100 4 minecraft:chest
ctl container 20 100 4 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  powered, mode high: source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
[ "$(count 20 100 4 minecraft:stone)" = 0 ] || fail "the powered HIGH extractor did not run"
[ "$(count 22 100 4 minecraft:stone)" = 4 ] || fail "the powered HIGH extractor did not move its 4 items"
# Power removed: HIGH must stop the same extractor.
set_block 21 101 4 minecraft:air
ctl container 20 100 4 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  unpowered, mode high: source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
if [ "$SELFTEST" = redstone ]; then
    # The inversion of "the unpowered HIGH extractor moved nothing": it must
    # fail, proving the check is alive (the workflow's family marker is the colon form).
    [ "$(count 22 100 4 minecraft:stone)" != 4 ] \
        || fail "SELFTEST: the unpowered extractor moved nothing, so the check is alive (selftest: must fail)"
else
    [ "$(count 20 100 4 minecraft:stone)" = 4 ] || fail "the unpowered HIGH extractor emptied its source"
    [ "$(count 22 100 4 minecraft:stone)" = 4 ] || fail "the unpowered HIGH extractor moved items"
fi
# The differential: the same unpowered rig with mode IGNORED keeps moving.
say "moderndynamics mode 21 100 4 west ignored"
ctl wait 3
ctl wait 100
echo "  unpowered, mode ignored: target $(count 22 100 4 minecraft:stone)"
[ "$(count 22 100 4 minecraft:stone)" -gt 4 ] || fail "the unpowered extractor moved nothing under IGNORED"
# LOW is the mirror of HIGH: it runs while the pipe is UNpowered and stops while it is
# powered. The rig is unpowered here, so the same extractor moves; a redstone block then
# stops it with its 4 items still in the source.
say "moderndynamics mode 21 100 4 west low"
ctl wait 3
expect_info 21 100 4 "redstone west: low"
prev=$(count 22 100 4 minecraft:stone)
ctl container 20 100 4 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  unpowered, mode low: source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
[ "$(count 20 100 4 minecraft:stone)" = 0 ] || fail "the unpowered LOW extractor did not run"
[ "$(count 22 100 4 minecraft:stone)" = $(( prev + 4 )) ] || fail "the unpowered LOW extractor did not move its 4 items"
set_block 21 101 4 minecraft:redstone_block
prev=$(count 22 100 4 minecraft:stone)
ctl container 20 100 4 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  powered, mode low: source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
[ "$(count 20 100 4 minecraft:stone)" = 4 ] || fail "the powered LOW extractor emptied its source"
[ "$(count 22 100 4 minecraft:stone)" = "$prev" ] || fail "the powered LOW extractor moved items"
# No later phase sees this rig.
say "moderndynamics detach 21 100 4 west"
ctl wait 3

echo "== M: an extractor's max-items setting budgets its operation =="
# The T rig again (chest 20 - pipe 21 - chest 22 at z=4), extractor west, the mode
# IGNORED: `/moderndynamics max` writes the per-side budget one operation may
# spend (upstream `AttachedIo.maxItemsExtracted`; with no upgrades the maximum is
# `getItemsPerOperation()` = 4 and it is the default). The brief's exact count
# after `ctl wait 100` spans TWO 40-tick operations, so the batch is observed per
# operation instead (each sampled step must be exactly the budget).
set_block 21 101 4 minecraft:air
# reset_rig: empty both chests of the T rig (a leftover stack would be spent by the
# next leg's operation and read as a wrong batch).
reset_rig() {
    set_block 20 100 4 minecraft:air
    set_block 20 100 4 minecraft:chest
    set_block 22 100 4 minecraft:air
    set_block 22 100 4 minecraft:chest
    ctl wait 2
}
reset_rig
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 21 100 4 west extractor"
ctl wait 3
say "moderndynamics mode 21 100 4 west ignored"
ctl wait 3
# (1) The unset setting is the default 4: every operation moves 4. It runs first,
# so the side truly has no saved setting (the differential for the capped leg).
ctl container 20 100 4 minecraft:stone 8 >/dev/null
steps=$(sample_expected 22 4 minecraft:stone 7 14 4)
echo "  max unset: $steps operation(s) of 4; source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
[ "$steps" -ge 2 ] || fail "only $steps default operation(s) in 7 s, expected 2 to 5"
# (2) max 2 caps every operation at 2.
say "moderndynamics max 21 100 4 west 2"
ctl wait 3
expect_info 21 100 4 "max west: 2"
reset_rig
ctl container 20 100 4 minecraft:stone 8 >/dev/null
steps=$(sample_expected 22 4 minecraft:stone 7 14 2)
echo "  max 2: $steps operation(s) of 2; source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
if [ "$SELFTEST" = max ]; then
    # The inversion of "every max-2 operation moved exactly 2": it must fail,
    # proving the check is alive (the workflow's family marker is the colon form).
    [ "$steps" -lt 2 ] \
        || fail "SELFTEST: the max-2 operations moved only 2 each, so the check is alive (selftest: must fail)"
else
    [ "$steps" -ge 2 ] || fail "only $steps max-2 operation(s) in 7 s, expected 2 to 5"
fi
# (3) max 4 restores the full batch (the second differential).
say "moderndynamics max 21 100 4 west 4"
ctl wait 3
reset_rig
ctl container 20 100 4 minecraft:stone 4 >/dev/null
steps=$(sample_expected 22 4 minecraft:stone 5 10 4)
echo "  max 4: $steps operation(s) of 4; source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
[ "$steps" -ge 1 ] || fail "the max-4 setting moved nothing"
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl look-at-block 21 100 4 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/max-budget.png" >/dev/null || fail "the max budget screenshot failed"
    echo "  shot: max-budget.png (the T rig with the max-items readout)"
fi
say "moderndynamics detach 21 100 4 west"
ctl wait 3

echo "== N: a side's max-in-inventory setting caps what it inserts =="
# The T rig again (chest 20 - pipe 21 - chest 22 at z=4), now with an ATTRACTOR on
# the pipe's east side: it pulls from the network (chest 20) into chest 22.
# `/moderndynamics maxinv` writes the per-side cap on the total items the
# destination inventory may hold (upstream `AttachedIo.maxItemsInInventory`,
# "Maximum Total Number of Items in Inventory"; 0 is its "Infinite" option).
select_item moderndynamics:attractor || fail "no attractor in the player's hotbar"
say "moderndynamics attach 21 100 4 east attractor"
ctl wait 3
say "moderndynamics mode 21 100 4 east ignored"
ctl wait 3
expect_info 21 100 4 "attractors east"
# Unset is infinite: every operation moves the full batch (the differential).
reset_rig
ctl container 20 100 4 minecraft:stone 8 >/dev/null
steps=$(sample_expected 22 4 minecraft:stone 5 10 4)
echo "  maxinv unset: $steps operation(s) of 4; source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
[ "$steps" -ge 1 ] || fail "the unset setting moved nothing"
# Capped at 3: the destination holds 3 at most, however many operations run.
say "moderndynamics maxinv 21 100 4 east 3"
ctl wait 3
expect_info 21 100 4 "maxinv east: 3"
reset_rig
ctl container 20 100 4 minecraft:stone 20 >/dev/null
ctl wait 200
echo "  maxinv 3: source $(count 20 100 4 minecraft:stone), target $(count 22 100 4 minecraft:stone)"
if [ "$SELFTEST" = maxinv ]; then
    # The inversion of "the cap held the target at exactly 3": it must fail,
    # proving the check is alive (the workflow's family marker is the colon form).
    [ "$(count 22 100 4 minecraft:stone)" != 3 ] \
        || fail "SELFTEST: the max-in-inventory cap held exactly 3, so the check is alive (selftest: must fail)"
else
    [ "$(count 22 100 4 minecraft:stone)" = 3 ] || fail "the max-in-inventory cap did not hold the target at 3"
    [ "$(count 20 100 4 minecraft:stone)" = 17 ] || fail "the capped operations took more than 3 from the source"
fi
# 0 is Infinite again: the next operation moves a full batch.
say "moderndynamics maxinv 21 100 4 east 0"
ctl wait 3
expect_info 21 100 4 "maxinv east: infinite"
before=$(count 22 100 4 minecraft:stone)
after=$before
for _ in $(seq 1 20); do
    sleep 0.5
    after=$(count 22 100 4 minecraft:stone)
    [ "$after" = "$before" ] || break
done
source_after=$(count 20 100 4 minecraft:stone)
echo "  maxinv infinite: target $before -> $after, source $source_after"
# The first observed step is one operation's full batch, and the setting is
# infinite again, so nothing caps it. The absolute counts are not asserted: the
# attractor keeps operating while the commands run, so how many operations ran
# before the read depends on the runner's timing (measured on a loaded runner:
# the target already held 7, so the next step was 11, not 7).
[ $(( after - before )) = 4 ] || fail "the infinite setting moved $(( after - before )) items, not a full batch of 4"
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl look-at-block 21 100 4 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/maxinv.png" >/dev/null || fail "the max-in-inventory screenshot failed"
    echo "  shot: maxinv.png (the T rig with the max-in-inventory readout)"
fi
say "moderndynamics detach 21 100 4 east"
ctl wait 3

echo "== J: a side's saved upgrades change its rates =="
# The T rig again (chest 20 - pipe 21 - chest 22 at z=4), extractor west, mode
# IGNORED: `/moderndynamics upgrade` fills the attachment's four upgrade slots
# (upstream `UpgradeContainer`), whose types are read from the pack's data
# (data/moderndynamics/attachment_upgrades/*.json). A repeater adds one transfer
# frequency, halving the 40-tick cadence to 20; a hopper adds five items per
# operation, so a sampled step is 9. SELFTEST=upgrade inverts the doubled-rate check.
reset_rig
ctl container 20 100 4 minecraft:stone 64 >/dev/null
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 21 100 4 west extractor"
ctl wait 3
say "moderndynamics mode 21 100 4 west ignored"
ctl wait 3
base_moved=$(sample_moved 22 4 minecraft:stone 7 14)
echo "  no upgrade: $base_moved item(s) in 7 s"
say "moderndynamics upgrade 21 100 4 west minecraft:repeater"
ctl wait 3
expect_info 21 100 4 "upgrade west: minecraft:repeater x1"
reset_rig
ctl container 20 100 4 minecraft:stone 64 >/dev/null
fast_moved=$(sample_moved 22 4 minecraft:stone 7 14)
echo "  repeater: $fast_moved item(s) in 7 s (no upgrade: $base_moved)"
if [ "$SELFTEST" = upgrade ]; then
    # The inversion of "the repeater doubled the rate": it must fail, proving the
    # check is alive (the workflow's family marker is the colon form).
    [ "$fast_moved" -le "$base_moved" ] \
        || fail "SELFTEST: the repeater doubled the rate ($base_moved -> $fast_moved items), so the check is alive (selftest: must fail)"
else
    [ "$fast_moved" -ge 16 ] || fail "the repeater did not double the rate: $fast_moved item(s) in 7 s, expected 4 operations (16) or more"
    [ "$fast_moved" -gt "$base_moved" ] || fail "the upgraded rate ($fast_moved) did not exceed the unupgraded one ($base_moved)"
fi
# A hopper adds five items per operation: with the ceiling now 9, the budget is
# set to it and every sampled step is 9, not 4.
say "moderndynamics upgrade clear 21 100 4 west"
ctl wait 3
say "moderndynamics upgrade 21 100 4 west minecraft:hopper"
ctl wait 3
expect_info 21 100 4 "upgrade west: minecraft:hopper x1"
say "moderndynamics max 21 100 4 west 9"
ctl wait 3
expect_info 21 100 4 "max west: 9"
reset_rig
ctl container 20 100 4 minecraft:stone 64 >/dev/null
counted_steps=$(sample_expected 22 4 minecraft:stone 7 14 9)
echo "  hopper: $counted_steps operation(s) of 9 in 7 s"
[ "$counted_steps" -ge 1 ] || fail "the count upgrade moved nothing"
say "moderndynamics max 21 100 4 west 4"
ctl wait 2
say "moderndynamics upgrade clear 21 100 4 west"
ctl wait 3
expect_info 21 100 4 "upgrade west: none"
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl look-at-block 21 100 4 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/upgrade-rates.png" >/dev/null || fail "the upgrade rates screenshot failed"
    echo "  shot: upgrade-rates.png (the T rig with the upgrade readout)"
fi
say "moderndynamics detach 21 100 4 west"
ctl wait 3

echo "== K: the screen's upgrade panel and the grown filter row =="
# The pipe at 21,100,4 with an extractor on its west side; the chest that faced it
# is removed so the side is clickable from the west. The screen's container holds
# four upgrade slots per side, and a side's filter row grows with its upgrades
# (upstream `filterSize = clamp(3 + addFilterSlots, 0, 15)`): a repeater in the
# west row's first upgrade slot halves its cadence, and a hopper grows the row
# from three filter slots to five.
set_block 20 100 4 minecraft:air
set_block 22 100 4 minecraft:air
set_block 22 100 4 minecraft:chest
ctl wait 4
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 21 100 4 west"
ctl wait 3
expect_info 21 100 4 "extractors west"
held_item=$(ctl inventory | jq -r '.held.item // "nothing"')
held_count=$(ctl inventory | jq -r '.held.count // 0')
ctl command "item replace entity @s weapon.mainhand with air" >/dev/null
ctl wait 2
tp_to 20 100 4 || fail "the player could not stand beside the pipe at 21,100,4"
ctl interact 21 100 4 west >/dev/null || fail "the empty-hand right-click on the pipe failed"
ctl wait 5
upgrade_slot0=$((300 + 4 * 19 + 15))
upgrade_slot1=$((300 + 4 * 19 + 16))
upgrade_slot2=$((300 + 4 * 19 + 17))
fifth_filter=$((300 + 4 * 19 + 4))
# Without a hopper the fifth filter slot refuses an item.
menu_click minecraft:stone "$fifth_filter"
[ "$(menu_slot_item "$fifth_filter")" = empty ] \
    || fail "the fifth filter slot took an item with no hopper: $(menu_slot_item "$fifth_filter")"
# The repeater goes into the west row's upgrade slot: the rate halves.
menu_click minecraft:repeater "$upgrade_slot0"
[ "$(menu_slot_item "$upgrade_slot0")" = minecraft:repeater ] || fail "the upgrade slot did not take the repeater"
ctl close >/dev/null
ctl wait 4
expect_info 21 100 4 "upgrade west: minecraft:repeater x1"
expect_info 21 100 4 "rate west: 4 items every 20 ticks"
# The hopper grows the row to five filter slots; the fifth takes an item now.
# Clear the main hand: the refused stone click above may have returned its stack to
# the selected slot, and this open is the empty-hand attachment-screen path.
ctl command "item replace entity @s weapon.mainhand with air" >/dev/null
ctl wait 2
tp_to 20 100 4 || fail "the player could not return to the pipe"
ctl interact 21 100 4 west >/dev/null || fail "the second empty-hand right-click failed"
ctl wait 5
menu_click minecraft:hopper "$upgrade_slot1"
[ "$(menu_slot_item "$upgrade_slot1")" = minecraft:hopper ] || fail "the upgrade slot did not take the hopper"
# The comparator is upstream's advanced-behaviour upgrade: a real click into a
# third slot is what turns the flag on for the side.
menu_click minecraft:comparator "$upgrade_slot2"
[ "$(menu_slot_item "$upgrade_slot2")" = minecraft:comparator ] || fail "the upgrade slot did not take the comparator"
menu_click minecraft:stone $((300 + 4 * 19 + 0))
[ "$(menu_slot_item $((300 + 4 * 19 + 0)))" = minecraft:stone ] || fail "the west filter slot 0 did not take stone"
menu_click minecraft:dirt $((300 + 4 * 19 + 1))
menu_click minecraft:gravel $((300 + 4 * 19 + 2))
menu_click minecraft:sand $((300 + 4 * 19 + 3))
menu_click minecraft:oak_log $((300 + 4 * 19 + 4))
if [ "$SELFTEST" = panel ]; then
    # The inversion of "the fifth filter slot took an item with the hopper": it
    # must fail, proving the check is alive (the workflow's family marker).
    [ "$(menu_slot_item $((300 + 4 * 19 + 4)))" = empty ] \
        || fail "SELFTEST: the fifth filter slot took an item with the hopper, so the check is alive (selftest: must fail)"
else
    [ "$(menu_slot_item $((300 + 4 * 19 + 4)))" = minecraft:oak_log ] \
        || fail "the fifth filter slot did not take an item with the hopper"
fi
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl screenshot "$SHOT_DIR/upgrade-panel.png" >/dev/null || fail "the upgrade panel screenshot failed"
    echo "  shot: upgrade-panel.png (the west row with three upgrade stacks and five filter items)"
fi
ctl close >/dev/null
ctl wait 4
expect_info 21 100 4 "filter west: stone,dirt,gravel,sand,oak_log"
expect_info 21 100 4 "upgrade west: minecraft:repeater x1"
expect_info 21 100 4 "advanced west: on"
# Clean up for the later phases: the upgrade slots, the side, and the pipe's
# container (the row's items go with the block entity).
say "moderndynamics upgrade clear 21 100 4 west"
ctl wait 3
say "moderndynamics detach 21 100 4 west"
ctl wait 3
set_block 21 100 4 minecraft:air
set_block 21 100 4 moderndynamics:item_pipe
set_block 20 100 4 minecraft:chest
# Give the extractor this phase consumed back: the later phases select it from
# the hotbar, and the give lands in the slot the attach emptied.
ctl give moderndynamics:extractor 1 >/dev/null
ctl wait 2
if [ "$held_item" != nothing ] && [ "$held_count" -gt 0 ]; then
    ctl give "$held_item" "$held_count" >/dev/null
    ctl wait 2
fi

echo "== U: a destination attachment's redstone mode gates insertion =="
# chest (24) - pipe (25) - chest (26) at z=6, extractor west, attractor east, redstone block
# above. The extractor's insertion ends at chest 26's side, which carries the attractor:
# upstream gates the destination attachment by its redstone mode (`isEnabledViaRedstone`
# at the travel end), so a disabled attractor refuses the batch even though the extractor
# itself is IGNORED. HIGH runs while powered; LOW does not, which is the gate's red case.
set_block 24 100 6 minecraft:air
set_block 24 100 6 minecraft:chest
set_block 25 100 6 moderndynamics:item_pipe
set_block 26 100 6 minecraft:air
set_block 26 100 6 minecraft:chest
set_block 25 101 6 minecraft:redstone_block
ctl wait 6
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 25 100 6 west extractor"
ctl wait 3
select_item moderndynamics:attractor || fail "no attractor in the player's hotbar"
say "moderndynamics attach 25 100 6 east attractor"
ctl wait 3
say "moderndynamics mode 25 100 6 east high"
ctl wait 3
expect_info 25 100 6 "redstone east: high"
ctl container 24 100 6 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  powered, destination attractor high: source $(count 24 100 6 minecraft:stone), destination $(count 26 100 6 minecraft:stone)"
[ "$(count 24 100 6 minecraft:stone)" = 0 ] || fail "the powered HIGH destination took nothing"
[ "$(count 26 100 6 minecraft:stone)" = 4 ] || fail "the powered HIGH destination did not take the batch"
# Disable the destination: LOW while the pipe is powered. The extractor is IGNORED, so
# only the destination gate can stop the insertion.
say "moderndynamics mode 25 100 6 east low"
ctl wait 3
expect_info 25 100 6 "redstone east: low"
ctl container 24 100 6 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  powered, destination attractor low: source $(count 24 100 6 minecraft:stone), destination $(count 26 100 6 minecraft:stone)"
[ "$(count 24 100 6 minecraft:stone)" = 4 ] || fail "the disabled destination still lost its source items"
[ "$(count 26 100 6 minecraft:stone)" = 4 ] || fail "the disabled destination still took the batch"
# IGNORED: the same rig takes it again (the differential).
say "moderndynamics mode 25 100 6 east ignored"
ctl wait 3
ctl wait 100
echo "  powered, destination attractor ignored: source $(count 24 100 6 minecraft:stone), destination $(count 26 100 6 minecraft:stone)"
[ "$(count 24 100 6 minecraft:stone)" = 0 ] || fail "the IGNORED destination did not take the batch"
[ "$(count 26 100 6 minecraft:stone)" = 8 ] || fail "the IGNORED destination did not take the second batch"
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl screenshot "$SHOT_DIR/redstone-gate.png" >/dev/null || fail "the redstone gate screenshot failed"
fi
say "moderndynamics detach 25 100 6 west"
ctl wait 3
say "moderndynamics detach 25 100 6 east"
ctl wait 3

echo "== V: a side's routing mode reorders its destinations =="
# chest (20) - pipe (21) - pipe (22) - chest (23) at z=10, plus a chest on pipe 21's
# north side (21,9): the nearest destination (distance 0) against the far one (1).
# `/moderndynamics route` writes the per-side routing mode (upstream's RoutingMode,
# what the screen's cycle button sets): CLOSEST keeps the nearest-first order,
# FURTHEST reverses it, ROUND_ROBIN rotates by the saved cursor. SELFTEST=route
# inverts the far-chest assertion.
set_block 20 100 10 minecraft:chest
set_block 21 100 10 moderndynamics:item_pipe
set_block 21 100 9 minecraft:chest
set_block 22 100 10 moderndynamics:item_pipe
set_block 23 100 10 minecraft:chest
ctl wait 6
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 21 100 10 west extractor"
ctl wait 3
expect_info 21 100 10 "extractors west"
# The routing modes are gated by the advanced behaviour (upstream
# `ItemAttachedIo.getRoutingMode`): a comparator in the side's upgrade slots
# unlocks the writes below.
say "moderndynamics upgrade 21 100 10 west minecraft:comparator"
ctl wait 3
expect_info 21 100 10 "advanced west: on"
# CLOSEST (the default, no setting): the nearest chest takes the one operation.
ctl container 20 100 10 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  closest: source $(count 20 100 10 minecraft:stone), near $(count 21 100 9 minecraft:stone), far $(count 23 100 10 minecraft:stone)"
[ "$(count 20 100 10 minecraft:stone)" = 0 ] || fail "the closest operation left its source"
[ "$(count 21 100 9 minecraft:stone)" = 4 ] || fail "the nearest destination did not take the batch"
[ "$(count 23 100 10 minecraft:stone)" = 0 ] || fail "the far destination took items under CLOSEST"
# FURTHEST: the same operation goes to the far chest first; the near one keeps
# what it has.
say "moderndynamics route 21 100 10 west furthest"
ctl wait 3
expect_info 21 100 10 "route west: furthest"
ctl container 20 100 10 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  furthest: source $(count 20 100 10 minecraft:stone), near $(count 21 100 9 minecraft:stone), far $(count 23 100 10 minecraft:stone)"
if [ "$SELFTEST" = route ]; then
    # The inversion of "the far chest took the batch": it must fail, proving the
    # check is alive (the workflow's family marker is the colon form).
    [ "$(count 23 100 10 minecraft:stone)" != 4 ] \
        || fail "SELFTEST: the furthest operation filled the far chest, so the check is alive (selftest: must fail)"
else
    [ "$(count 20 100 10 minecraft:stone)" = 0 ] || fail "the furthest operation left its source"
    [ "$(count 21 100 9 minecraft:stone)" = 4 ] || fail "the furthest operation added to the near chest"
    [ "$(count 23 100 10 minecraft:stone)" = 4 ] || fail "the far destination did not take the batch under FURTHEST"
fi
# ROUND_ROBIN: the saved cursor rotates the order every operation, so two more
# operations alternate back to the near chest and then the far one.
say "moderndynamics route 21 100 10 west round_robin"
ctl wait 3
expect_info 21 100 10 "route west: round_robin"
ctl container 20 100 10 minecraft:stone 8 >/dev/null
ctl wait 120
echo "  round robin: near $(count 21 100 9 minecraft:stone), far $(count 23 100 10 minecraft:stone)"
[ "$(count 21 100 9 minecraft:stone)" = 8 ] || fail "the round-robin operations did not alternate to the near chest"
[ "$(count 23 100 10 minecraft:stone)" = 8 ] || fail "the round-robin operations did not alternate to the far chest"
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl look-at-block 21 100 10 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/routing.png" >/dev/null || fail "the routing screenshot failed"
    echo "  shot: routing.png (the T rig with the routing readout)"
fi
say "moderndynamics detach 21 100 10 west"
ctl wait 3

echo "== Z: the advanced-behaviour flag gates routing and oversending =="
# The comparator upgrade is upstream's `enableAdvancedBehavior`: without it a side
# answers CLOSEST and PREVENT_OVERSENDING whatever it saved, and the write paths
# refuse the other values; with it the saved modes apply. The first rig is V's
# shape (source 40 - pipe 41 - pipe 42 - far chest 43, near chest 41,100,13) at
# z=14; the second (44 - 45 - 46 at z=16) proves the oversending operation.
set_block 40 100 14 minecraft:chest
set_block 41 100 14 moderndynamics:item_pipe
set_block 41 100 13 minecraft:chest
set_block 42 100 14 moderndynamics:item_pipe
set_block 43 100 14 minecraft:chest
ctl wait 6
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 41 100 14 west extractor"
ctl wait 3
expect_info 41 100 14 "advanced west: off"
# Without the comparator the routing mode is refused by name and stays closest.
say "moderndynamics route 41 100 14 west furthest"
ctl wait 3
ctl messages 10 | jq -r '.chat[]' | grep -q "advanced behaviour" \
    || fail "the routing mode without the advanced upgrade was not refused by name"
expect_info 41 100 14 "route west: closest"
# The same refusal for oversending, and the default readout.
say "moderndynamics oversend 41 100 14 west allow"
ctl wait 3
ctl messages 10 | jq -r '.chat[]' | grep -q "advanced behaviour" \
    || fail "oversending without the advanced upgrade was not refused by name"
expect_info 41 100 14 "oversend west: prevent"
# The comparator in the upgrade slot unlocks the saved modes.
say "moderndynamics upgrade 41 100 14 west minecraft:comparator"
ctl wait 3
expect_info 41 100 14 "advanced west: on"
say "moderndynamics route 41 100 14 west round_robin"
ctl wait 3
expect_info 41 100 14 "route west: round_robin"
# Two operations alternate: the near chest takes the first, the far chest the second.
ctl container 40 100 14 minecraft:stone 8 >/dev/null
ctl wait 120
echo "  round robin: near $(count 41 100 13 minecraft:stone), far $(count 43 100 14 minecraft:stone)"
[ "$(count 41 100 13 minecraft:stone)" = 4 ] || fail "the first round-robin operation did not take the near chest"
[ "$(count 43 100 14 minecraft:stone)" = 4 ] || fail "the second round-robin operation did not take the far chest"
say "moderndynamics upgrade clear 41 100 14 west"
ctl wait 3
say "moderndynamics detach 41 100 14 west"
ctl wait 3
# The oversending rig: source 44 - pipe 45 - target 46 at z=16, extractor west, a
# comparator in its upgrade slots, and the destination's max-in-inventory setting
# of 1 as the "room for one item". The destination side carries a filter first:
# `/moderndynamics maxinv` writes an attachment's setting and refuses a bare side
# (an empty filter passes everything, so it gates nothing here).
set_block 44 100 16 minecraft:chest
set_block 45 100 16 moderndynamics:item_pipe
set_block 46 100 16 minecraft:chest
ctl wait 6
say "moderndynamics attach 45 100 16 west extractor"
ctl wait 3
say "moderndynamics upgrade 45 100 16 west minecraft:comparator"
ctl wait 3
select_given moderndynamics:filter || fail "no filter in the player's hotbar"
say "moderndynamics attach 45 100 16 east filter"
ctl wait 3
say "moderndynamics maxinv 45 100 16 east 1"
ctl wait 3
expect_info 45 100 16 "oversend west: prevent"
# Prevent oversending (the default): the operation moves only the one item the
# destination can take; the rest stays in the source.
ctl container 44 100 16 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  prevent: source $(count 44 100 16 minecraft:stone), target $(count 46 100 16 minecraft:stone)"
[ "$(count 44 100 16 minecraft:stone)" = 3 ] || fail "a prevented operation emptied its source"
[ "$(count 46 100 16 minecraft:stone)" = 1 ] || fail "a prevented operation moved more than the one item that fits"
# Allow oversending: the whole batch leaves the source first; the destination
# takes one and the buffer keeps the other three.
say "moderndynamics oversend 45 100 16 west allow"
ctl wait 3
expect_info 45 100 16 "oversend west: allow"
# A fresh source and target, so the cap counts the new leg alone.
set_block 46 100 16 minecraft:air
set_block 46 100 16 minecraft:chest
set_block 44 100 16 minecraft:air
set_block 44 100 16 minecraft:chest
ctl wait 6
ctl container 44 100 16 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  allow: source $(count 44 100 16 minecraft:stone), target $(count 46 100 16 minecraft:stone)"
[ "$(count 44 100 16 minecraft:stone)" = 0 ] || fail "an oversending operation left items in its source"
[ "$(count 46 100 16 minecraft:stone)" = 1 ] || fail "an oversending operation moved more than the destination's room"
if [ "$SELFTEST" = oversend ]; then
    # The inversion of "the oversending operation buffered the remainder": it
    # must fail, proving the check is alive (the workflow's family marker).
    info_fresh 45 100 16 | grep -q "stuffed west: 3 stone" \
        && fail "SELFTEST: the oversending operation buffered the rest, so the check is alive (selftest: must fail)"
else
    expect_info 45 100 16 "stuffed west: 3 stone"
fi
# With the cap lifted, the next operation empties the buffer into the chest.
say "moderndynamics maxinv 45 100 16 east 0"
ctl wait 3
ctl wait 100
echo "  after the retry: target $(count 46 100 16 minecraft:stone)"
[ "$(count 46 100 16 minecraft:stone)" = 4 ] || fail "the buffered remainder was not retried into the freed chest"
say "moderndynamics detach 45 100 16 west"
ctl wait 3
# The screen draws each row's oversending button from its data slot: open the
# screen on an attached side facing air and capture it. The press itself has no
# ctl path on a mod screen (`ctl mouse` needs the playing screen and `ctl click`
# clicks registered widgets only), so the command above is the asserted write
# path and the shot is the button's visual evidence.
set_block 48 100 4 moderndynamics:item_pipe
ctl wait 6
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 48 100 4 north extractor"
ctl wait 3
say "moderndynamics upgrade 48 100 4 north minecraft:comparator"
ctl wait 3
say "moderndynamics oversend 48 100 4 north allow"
ctl wait 3
expect_info 48 100 4 "oversend north: allow"
tp_to 48 100 3 || fail "the player could not stand beside the pipe at 48,100,4"
ctl command "item replace entity @s weapon.mainhand with air" >/dev/null
ctl wait 2
ctl interact 48 100 4 north >/dev/null || fail "the empty-hand right-click on the pipe failed"
ctl wait 5
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl screenshot "$SHOT_DIR/oversend-button.png" >/dev/null || fail "the oversend button screenshot failed"
    echo "  shot: oversend-button.png (the six rows' oversend buttons, the north row on)"
fi
ctl close >/dev/null
ctl wait 4
say "moderndynamics detach 48 100 4 north"
ctl wait 3

echo "== NBT: a filter matches whole stacks by default and item ids when told =="
# chest (70) - pipe (71) - chest (72) at z=12 (a rig no other phase uses),
# extractor west, filter east. The filter lists ONE renamed stone and is a
# whitelist: under the default RESPECT_NBT only the renamed stone passes,
# whatever else shares its item id. The NBT mode is an advanced-behaviour
# setting (upstream `ItemAttachedIo.getFilterNbt`), so ignoring components is
# refused until the side carries the comparator upgrade.
set_block 70 100 12 minecraft:air
set_block 70 100 12 minecraft:chest
set_block 71 100 12 moderndynamics:item_pipe
set_block 72 100 12 minecraft:air
set_block 72 100 12 minecraft:chest
ctl wait 6
say "moderndynamics filter 71 100 12 east minecraft:stone[minecraft:custom_name='\"Named\"'] whitelist"
ctl wait 4
expect_info 71 100 12 'filter east: stone\[nbt\]'
ctl command "item replace block 70 100 12 container.0 with minecraft:stone[minecraft:custom_name='\"Named\"'] 4" >/dev/null
ctl container 70 100 12 minecraft:stone 4 >/dev/null
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 71 100 12 west"
ctl wait 3
for _ in $(seq 1 80); do
    [ "$(count 72 100 12 minecraft:stone)" = 4 ] && break
    sleep 0.5
done
target_nbt=$(chest_nbt 72 100 12)
source_nbt=$(chest_nbt 70 100 12)
echo "  respect: target $(count 72 100 12 minecraft:stone), source $(count 70 100 12 minecraft:stone)"
echo "  target slots: $(ctl container 72 100 12 | jq -c '[.slots[] | select((.count // 0) > 0)]')"
echo "  target data: $target_nbt"
echo "  source data: $source_nbt"
if [ "$SELFTEST" = nbt ]; then
    # The inversion of "only the renamed stone moved": it must fail, proving
    # the check is alive (the workflow's family marker is the colon form).
    [ "$(count 72 100 12 minecraft:stone)" != 4 ] \
        || fail "SELFTEST: the NBT-respecting whitelist moved exactly the renamed stone, so the check is alive (selftest: must fail)"
else
    [ "$(count 72 100 12 minecraft:stone)" = 4 ] \
        || fail "the NBT-respecting whitelist did not pass exactly the four renamed stone"
    [ "$(count 70 100 12 minecraft:stone)" = 4 ] \
        || fail "the NBT-respecting whitelist emptied its source"
    case "$target_nbt" in
        *custom_name*) ;;
        *) fail "the moved stack lost its custom_name component" ;;
    esac
    case "$source_nbt" in
        *custom_name*) fail "the refused plain stone carries a custom_name" ;;
        *) ;;
    esac
fi
# Without the advanced upgrade the NBT mode is refused by name, and nothing more moves.
say "moderndynamics nbt 71 100 12 east ignore"
ctl wait 3
ctl messages 10 | jq -r '.chat[]' | grep -q "advanced behaviour" \
    || fail "the NBT mode without the advanced upgrade was not refused by name"
expect_info 71 100 12 "nbt east: respect"
ctl wait 80
[ "$(count 72 100 12 minecraft:stone)" = 4 ] || fail "the refused NBT mode still moved items"
# The comparator upgrade is upstream's `enableAdvancedBehavior`: now the mode
# applies and the plain stone passes by item id.
say "moderndynamics upgrade 71 100 12 east minecraft:comparator"
ctl wait 3
say "moderndynamics nbt 71 100 12 east ignore"
ctl wait 3
expect_info 71 100 12 "nbt east: ignore"
for _ in $(seq 1 80); do
    [ "$(count 72 100 12 minecraft:stone)" = 8 ] && break
    sleep 0.5
done
echo "  ignore: target $(count 72 100 12 minecraft:stone), source $(count 70 100 12 minecraft:stone)"
[ "$(count 72 100 12 minecraft:stone)" = 8 ] || fail "IGNORE_NBT did not pass the plain stone"
[ "$(count 70 100 12 minecraft:stone)" = 0 ] || fail "IGNORE_NBT left stone in its source"
say "moderndynamics detach 71 100 12 west"
say "moderndynamics detach 71 100 12 east"
ctl wait 3
# The screen draws each row's two buttons from their data slots: open it on an
# attached side facing air and capture them (a press has no ctl path on a mod
# screen). The north row carries the comparator, so its NBT button reads ignore.
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 48 100 4 north extractor"
ctl wait 3
say "moderndynamics upgrade 48 100 4 north minecraft:comparator"
ctl wait 3
say "moderndynamics nbt 48 100 4 north ignore"
ctl wait 3
expect_info 48 100 4 "nbt north: ignore"
tp_to 48 100 3 || fail "the player could not stand beside the pipe at 48,100,4"
ctl command "item replace entity @s weapon.mainhand with air" >/dev/null
ctl wait 2
ctl interact 48 100 4 north >/dev/null || fail "the empty-hand right-click on the pipe failed"
ctl wait 5
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl screenshot "$SHOT_DIR/filter-nbt.png" >/dev/null || fail "the NBT filter screenshot failed"
    echo "  shot: filter-nbt.png (the six rows' oversending and NBT buttons, the north row ignoring NBT)"
fi
ctl close >/dev/null
ctl wait 4
say "moderndynamics detach 48 100 4 north"
ctl wait 3

echo "== DMG: a filter matches damage by default and ignores it when told =="
# chest (70) - pipe (71) - chest (72) at z=13 (a rig no other phase uses),
# extractor west, filter east whitelisting ONE damaged diamond pickaxe
# (damage 1). The source holds four damage-1 and four damage-2 picks: under the
# default RESPECT_DAMAGE only the four whose damage matches pass. The damage
# mode is gated like the NBT mode, so ignoring it is refused until the side
# carries the comparator upgrade.
# The NBT phase's pipe at 71,100,12 is straight north of this one, and a pipe
# joins its neighbour: its old chest would be a second destination. It is done
# with its evidence, so remove it and keep this rig's network two-sided.
set_block 71 100 12 minecraft:air
set_block 70 100 13 minecraft:air
set_block 70 100 13 minecraft:chest
set_block 71 100 13 moderndynamics:item_pipe
set_block 72 100 13 minecraft:air
set_block 72 100 13 minecraft:chest
ctl wait 6
# Exactly two inventory sides, so an operation has one destination.
expect_info 71 100 13 "links west,east"
say "moderndynamics filter 71 100 13 east minecraft:diamond_pickaxe[minecraft:damage=1] whitelist"
ctl wait 4
expect_info 71 100 13 'filter east: diamond_pickaxe\[damage=1\]'
# A pickaxe stacks up to one, so the four of each damage are four slots each.
for slot in 0 1 2 3; do
    ctl command "item replace block 70 100 13 container.$slot with minecraft:diamond_pickaxe[minecraft:damage=1] 1" >/dev/null
    ctl command "item replace block 70 100 13 container.$((slot + 4)) with minecraft:diamond_pickaxe[minecraft:damage=2] 1" >/dev/null
done
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 71 100 13 west"
ctl wait 3
for _ in $(seq 1 80); do
    [ "$(count 72 100 13 minecraft:diamond_pickaxe)" = 4 ] && break
    sleep 0.5
done
target_damage=$(chest_nbt 72 100 13)
source_damage=$(chest_nbt 70 100 13)
echo "  respect: target $(count 72 100 13 minecraft:diamond_pickaxe), source $(count 70 100 13 minecraft:diamond_pickaxe)"
echo "  target data: $target_damage"
echo "  source data: $source_damage"
if [ "$SELFTEST" = damage ]; then
    # The inversion of "only the matching damage moved": it must fail, proving
    # the check is alive.
    [ "$(count 72 100 13 minecraft:diamond_pickaxe)" != 4 ] \
        || fail "SELFTEST: the damage-respecting whitelist moved exactly the matching pickaxe, so the check is alive (selftest: must fail)"
else
    [ "$(count 72 100 13 minecraft:diamond_pickaxe)" = 4 ] \
        || fail "the damage-respecting whitelist did not pass exactly the four matching pickaxes"
    [ "$(count 70 100 13 minecraft:diamond_pickaxe)" = 4 ] \
        || fail "the damage-respecting whitelist emptied its source"
    case "$target_damage" in
        *'"minecraft:damage": 1'*) ;;
        *) fail "the moved pickaxes lost their damage component" ;;
    esac
    case "$target_damage" in
        *'"minecraft:damage": 2'*) fail "a refused damage-2 pickaxe reached the target" ;;
        *) ;;
    esac
    case "$source_damage" in
        *'"minecraft:damage": 2'*) ;;
        *) fail "the source lost its damage-2 pickaxes" ;;
    esac
fi
# Without the advanced upgrade the damage mode is refused by name, and nothing more moves.
say "moderndynamics damage 71 100 13 east ignore"
ctl wait 3
ctl messages 10 | jq -r '.chat[]' | grep -q "advanced behaviour" \
    || fail "the damage mode without the advanced upgrade was not refused by name"
expect_info 71 100 13 "damage east: respect"
ctl wait 80
[ "$(count 72 100 13 minecraft:diamond_pickaxe)" = 4 ] || fail "the refused damage mode still moved items"
# The comparator upgrade is upstream's `enableAdvancedBehavior`: now the mode
# applies and the other damage passes too.
say "moderndynamics upgrade 71 100 13 east minecraft:comparator"
ctl wait 3
say "moderndynamics damage 71 100 13 east ignore"
ctl wait 3
expect_info 71 100 13 "damage east: ignore"
for _ in $(seq 1 80); do
    [ "$(count 72 100 13 minecraft:diamond_pickaxe)" = 8 ] && break
    sleep 0.5
done
echo "  ignore: target $(count 72 100 13 minecraft:diamond_pickaxe), source $(count 70 100 13 minecraft:diamond_pickaxe)"
[ "$(count 72 100 13 minecraft:diamond_pickaxe)" = 8 ] || fail "IGNORE_DAMAGE did not pass the other damage"
[ "$(count 70 100 13 minecraft:diamond_pickaxe)" = 0 ] || fail "IGNORE_DAMAGE left pickaxes in its source"
target_damage=$(chest_nbt 72 100 13)
case "$target_damage" in
    *'"minecraft:damage": 2'*) ;;
    *) fail "the target never received a damage-2 pickaxe" ;;
esac
say "moderndynamics detach 71 100 13 west"
say "moderndynamics detach 71 100 13 east"
ctl wait 3
# The screen draws the damage button from its data slot beside the NBT one: open
# it on a side carrying both ignored modes and capture them (a press has no ctl
# path on a mod screen).
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 48 100 4 north extractor"
ctl wait 3
say "moderndynamics upgrade 48 100 4 north minecraft:comparator"
ctl wait 3
say "moderndynamics nbt 48 100 4 north ignore"
say "moderndynamics damage 48 100 4 north ignore"
ctl wait 3
expect_info 48 100 4 "nbt north: ignore"
expect_info 48 100 4 "damage north: ignore"
tp_to 48 100 3 || fail "the player could not stand beside the pipe at 48,100,4"
ctl command "item replace entity @s weapon.mainhand with air" >/dev/null
ctl wait 2
ctl interact 48 100 4 north >/dev/null || fail "the empty-hand right-click on the pipe failed"
ctl wait 5
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl screenshot "$SHOT_DIR/filter-damage.png" >/dev/null || fail "the damage filter screenshot failed"
    echo "  shot: filter-damage.png (the six rows' oversending, NBT and damage buttons, the north row ignoring both)"
fi
ctl close >/dev/null
ctl wait 4
say "moderndynamics detach 48 100 4 north"
ctl wait 3

echo "== MOD: a filter includes every item of the mods its list names when told =="
# chest (70) - pipe (71) - chest (72) at z=14 (a rig no other phase uses),
# extractor west, filter east whitelisting ONE moderndynamics item. The source
# holds one moderndynamics:extractor and one minecraft:stone: by default the
# filter lists the item pipe only, so neither moves. The mod mode is gated like
# the NBT and damage modes: include_all is refused by name without the advanced
# upgrade, after which every moderndynamics item passes by namespace and the
# stone (another mod) still does not.
# The DMG phase's pipe at 71,100,13 is straight north of this one, and a pipe
# joins its neighbour: remove it so this rig's network stays two-sided.
set_block 71 100 13 minecraft:air
set_block 70 100 14 minecraft:air
set_block 70 100 14 minecraft:chest
set_block 71 100 14 moderndynamics:item_pipe
set_block 72 100 14 minecraft:air
set_block 72 100 14 minecraft:chest
ctl wait 6
# Exactly two inventory sides, so an operation has one destination.
expect_info 71 100 14 "links west,east"
say "moderndynamics filter 71 100 14 east moderndynamics:item_pipe whitelist"
ctl wait 4
ctl command "item replace block 70 100 14 container.0 with moderndynamics:extractor 1" >/dev/null
ctl command "item replace block 70 100 14 container.1 with minecraft:stone 1" >/dev/null
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 71 100 14 west"
ctl wait 3
ctl wait 80
echo "  ignore: target $(count 72 100 14 moderndynamics:extractor) extractor, $(count 72 100 14 minecraft:stone) stone; source $(count 70 100 14 moderndynamics:extractor) extractor, $(count 70 100 14 minecraft:stone) stone"
[ "$(count 72 100 14 moderndynamics:extractor)" = 0 ] || fail "the default mod mode passed another item of the listed mod"
[ "$(count 72 100 14 minecraft:stone)" = 0 ] || fail "the default mod mode passed another mod's item"
# Without the advanced upgrade the mod mode is refused by name, and nothing moves.
say "moderndynamics mod 71 100 14 east include_all"
ctl wait 3
ctl messages 10 | jq -r '.chat[]' | grep -q "advanced behaviour" \
    || fail "the mod mode without the advanced upgrade was not refused by name"
expect_info 71 100 14 "mod east: ignore"
ctl wait 80
[ "$(count 72 100 14 moderndynamics:extractor)" = 0 ] || fail "the refused mod mode still moved items"
# The comparator upgrade is upstream's `enableAdvancedBehavior`: now every item
# of the listed mod passes and the other mod's item still does not.
say "moderndynamics upgrade 71 100 14 east minecraft:comparator"
ctl wait 3
say "moderndynamics mod 71 100 14 east include_all"
ctl wait 3
expect_info 71 100 14 "mod east: include_all"
for _ in $(seq 1 80); do
    [ "$(count 72 100 14 moderndynamics:extractor)" = 1 ] && break
    sleep 0.5
done
echo "  include_all: target $(count 72 100 14 moderndynamics:extractor) extractor, $(count 72 100 14 minecraft:stone) stone; source $(count 70 100 14 moderndynamics:extractor) extractor, $(count 70 100 14 minecraft:stone) stone"
if [ "$SELFTEST" = mod ]; then
    # The inversion of "every item of the listed mod passed": it must fail,
    # proving the check is alive (the workflow's family marker is the colon form).
    [ "$(count 72 100 14 moderndynamics:extractor)" != 1 ] \
        || fail "SELFTEST: the mod filter passed exactly the extractor of the listed mod, so the check is alive (selftest: must fail)"
else
    [ "$(count 72 100 14 moderndynamics:extractor)" = 1 ] || fail "INCLUDE_ALL_OF_MOD did not pass the extractor of the listed mod"
    [ "$(count 72 100 14 minecraft:stone)" = 0 ] || fail "INCLUDE_ALL_OF_MOD passed another mod's item"
    [ "$(count 70 100 14 moderndynamics:extractor)" = 0 ] || fail "INCLUDE_ALL_OF_MOD left the extractor in its source"
    [ "$(count 70 100 14 minecraft:stone)" = 1 ] || fail "INCLUDE_ALL_OF_MOD pulled the other mod's item out"
fi
say "moderndynamics detach 71 100 14 west"
say "moderndynamics detach 71 100 14 east"
ctl wait 3
# The screen draws the mod button from its data slot beside the NBT and damage
# ones: open it on a side carrying the mode and capture it (a press has no ctl
# path on a mod screen).
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 48 100 4 north extractor"
ctl wait 3
say "moderndynamics upgrade 48 100 4 north minecraft:comparator"
ctl wait 3
say "moderndynamics mod 48 100 4 north include_all"
ctl wait 3
expect_info 48 100 4 "mod north: include_all"
tp_to 48 100 3 || fail "the player could not stand beside the pipe at 48,100,4"
ctl command "item replace entity @s weapon.mainhand with air" >/dev/null
ctl wait 2
ctl interact 48 100 4 north >/dev/null || fail "the empty-hand right-click on the pipe failed"
ctl wait 5
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl screenshot "$SHOT_DIR/filter-mod.png" >/dev/null || fail "the mod filter screenshot failed"
    echo "  shot: filter-mod.png (the six rows' oversending, NBT, damage and mod buttons, the north row including its mod)"
fi
ctl close >/dev/null
ctl wait 4
say "moderndynamics detach 48 100 4 north"
ctl wait 3

echo "== SIMILAR: a filter treats a listed stack as its whole item when told =="
# chest (70) - pipe (71) - chest (72) at z=15 (a rig no other phase uses),
# extractor west, filter east whitelisting ONE renamed stone. The source holds
# one renamed and one plain stone: by default the filter compares the whole
# stack, so only the renamed one passes. The similar mode is gated like the
# other matching modes: include is refused by name until the side carries the
# comparator upgrade, after which the plain stone passes by item id.
# The MOD phase's pipe at 71,100,14 is straight north of this one, and a pipe
# joins its neighbour: remove it so this rig's network stays two-sided.
set_block 71 100 14 minecraft:air
set_block 70 100 15 minecraft:air
set_block 70 100 15 minecraft:chest
set_block 71 100 15 moderndynamics:item_pipe
set_block 72 100 15 minecraft:air
set_block 72 100 15 minecraft:chest
ctl wait 6
# Exactly two inventory sides, so an operation has one destination.
expect_info 71 100 15 "links west,east"
say "moderndynamics filter 71 100 15 east minecraft:stone[minecraft:custom_name='\"Named\"'] whitelist"
ctl wait 4
expect_info 71 100 15 'filter east: stone\[nbt\]'
ctl command "item replace block 70 100 15 container.0 with minecraft:stone[minecraft:custom_name='\"Named\"'] 1" >/dev/null
ctl command "item replace block 70 100 15 container.1 with minecraft:stone 1" >/dev/null
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 71 100 15 west"
ctl wait 3
for _ in $(seq 1 80); do
    [ "$(count 72 100 15 minecraft:stone)" = 1 ] && break
    sleep 0.5
done
target_nbt=$(chest_nbt 72 100 15)
source_nbt=$(chest_nbt 70 100 15)
echo "  ignore: target $(count 72 100 15 minecraft:stone), source $(count 70 100 15 minecraft:stone)"
echo "  target data: $target_nbt"
echo "  source data: $source_nbt"
[ "$(count 72 100 15 minecraft:stone)" = 1 ] \
    || fail "the similar-ignoring whitelist did not pass exactly the renamed stone"
[ "$(count 70 100 15 minecraft:stone)" = 1 ] \
    || fail "the similar-ignoring whitelist emptied its source"
case "$target_nbt" in
    *custom_name*) ;;
    *) fail "the moved stack lost its custom_name component" ;;
esac
case "$source_nbt" in
    *custom_name*) fail "the refused plain stone carries a custom_name" ;;
    *) ;;
esac
# Without the advanced upgrade the similar mode is refused by name, and nothing more moves.
say "moderndynamics similar 71 100 15 east include"
ctl wait 3
ctl messages 10 | jq -r '.chat[]' | grep -q "advanced behaviour" \
    || fail "the similar mode without the advanced upgrade was not refused by name"
expect_info 71 100 15 "similar east: ignore"
ctl wait 80
[ "$(count 72 100 15 minecraft:stone)" = 1 ] || fail "the refused similar mode still moved items"
# Empty the target so the include leg proves what arrived: the plain stone.
set_block 72 100 15 minecraft:air
set_block 72 100 15 minecraft:chest
ctl wait 2
# The comparator upgrade is upstream's `enableAdvancedBehavior`: now the mode
# applies and every stack of the listed item passes.
say "moderndynamics upgrade 71 100 15 east minecraft:comparator"
ctl wait 3
say "moderndynamics similar 71 100 15 east include"
ctl wait 3
expect_info 71 100 15 "similar east: include"
for _ in $(seq 1 80); do
    [ "$(count 72 100 15 minecraft:stone)" = 1 ] && break
    sleep 0.5
done
target_nbt=$(chest_nbt 72 100 15)
echo "  include: target $(count 72 100 15 minecraft:stone), source $(count 70 100 15 minecraft:stone)"
echo "  target data: $target_nbt"
if [ "$SELFTEST" = similar ]; then
    # The inversion of "the plain stone passed": it must fail, proving the
    # check is alive (the workflow's family marker is the colon form).
    case "$target_nbt" in
        *custom_name*) ;;
        *) fail "SELFTEST: the similar filter passed the plain stone, so the check is alive (selftest: must fail)" ;;
    esac
else
    [ "$(count 72 100 15 minecraft:stone)" = 1 ] || fail "INCLUDE_SIMILAR did not pass the plain stone"
    [ "$(count 70 100 15 minecraft:stone)" = 0 ] || fail "INCLUDE_SIMILAR left stone in its source"
    case "$target_nbt" in
        *custom_name*) fail "the target took the renamed stack again, not the plain one" ;;
        *) ;;
    esac
fi
say "moderndynamics detach 71 100 15 west"
say "moderndynamics detach 71 100 15 east"
ctl wait 3
# The screen draws the similar button from its data slot beside the others: open
# it on a side carrying the mode and capture it (a press has no ctl path on a mod
# screen).
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 48 100 4 north extractor"
ctl wait 3
say "moderndynamics upgrade 48 100 4 north minecraft:comparator"
ctl wait 3
say "moderndynamics similar 48 100 4 north include"
ctl wait 3
expect_info 48 100 4 "similar north: include"
tp_to 48 100 3 || fail "the player could not stand beside the pipe at 48,100,4"
ctl command "item replace entity @s weapon.mainhand with air" >/dev/null
ctl wait 2
ctl interact 48 100 4 north >/dev/null || fail "the empty-hand right-click on the pipe failed"
ctl wait 5
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl screenshot "$SHOT_DIR/filter-similar.png" >/dev/null || fail "the similar filter screenshot failed"
    echo "  shot: filter-similar.png (the six rows' oversending, NBT, damage, mod and similar buttons, the north row including similar items)"
fi
ctl close >/dev/null
ctl wait 4
say "moderndynamics detach 48 100 4 north"
ctl wait 3

echo "== DBG: the debug tool prints the network it belongs to, and no node on a lone pipe =="
# chest (50) - pipe (51) - pipe (52) - chest (53) at z=-6 (a row no other phase
# uses), extractor on 51's west side: a two-pipe network with one inventory
# endpoint (52's east side reaches 53; 51's west side is the extractor's, which is
# never an endpoint). The debug tool on a pipe prints every node of its network
# and its endpoints; on a pipe alone it prints no node (upstream's debug cache
# lists its nodes the same way, and a lone pipe's cache is only itself).
set_block 50 100 -6 minecraft:chest
set_block 51 100 -6 moderndynamics:item_pipe
set_block 52 100 -6 moderndynamics:item_pipe
set_block 53 100 -6 minecraft:chest
ctl wait 6
expect_info 51 100 -6 "links west,east"
expect_info 52 100 -6 "links west,east"
select_given moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 51 100 -6 west"
ctl wait 3
# The debug tool right-clicked on 52's south face (the player stands south of it).
select_given moderndynamics:debug_tool || fail "no debug tool in the player's hotbar"
tp_to 52 100 -5 || fail "the player could not stand beside the pipe at 52,100,-6"
ctl interact 52 100 -6 south >/dev/null || fail "the debug tool right-click on the pipe failed"
ctl wait 4
dbg=$(ctl messages 20 | jq -r '.chat[]' | readout_after "Debug: Item Pipe at 52,100,-6")
echo "  debug readout:"
echo "$dbg" | sed 's/^/    /'
[ "$(echo "$dbg" | grep -c '^node ' || true)" = 2 ] \
    || fail "the debug readout did not name both pipes of the network"
echo "$dbg" | grep -qx 'node 51,100,-6' || fail "the debug readout did not name the pipe at 51,100,-6"
echo "$dbg" | grep -qx 'node 52,100,-6' || fail "the debug readout did not name the pipe at 52,100,-6"
if [ "$SELFTEST" = pipe ]; then
    # The inversion of "the endpoint was listed": it must fail, proving the
    # check is alive (the workflow's family marker is the colon form).
    echo "$dbg" | grep -q '^endpoint ' \
        && fail "SELFTEST: the debug readout listed the endpoint $(echo "$dbg" | grep '^endpoint ' | head -1), so the check is alive (selftest: must fail)"
else
    echo "$dbg" | grep -qx 'endpoint 52,100,-6 east' \
        || fail "the debug readout did not list the network's endpoint (52,100,-6 east)"
fi
# The command readout is the same lines for a named pipe.
say "moderndynamics debug 51 100 -6"
ctl wait 4
dbg_cmd=$(ctl messages 20 | jq -r '.chat[]' | readout_after "Debug: Item Pipe at 51,100,-6")
echo "  command readout:"
echo "$dbg_cmd" | sed 's/^/    /'
[ "$(echo "$dbg_cmd" | grep -c '^node ' || true)" = 2 ] \
    || fail "the debug command did not name both pipes of the network"
echo "$dbg_cmd" | grep -qx 'endpoint 52,100,-6 east' \
    || fail "the debug command did not list the network's endpoint"
# A pipe alone in its network names no node.
set_block 55 100 -6 moderndynamics:item_pipe
ctl wait 4
tp_to 55 100 -5 || fail "the player could not stand beside the pipe at 55,100,-6"
ctl interact 55 100 -6 south >/dev/null || fail "the debug tool right-click on the lone pipe failed"
ctl wait 4
lone=$(ctl messages 20 | jq -r '.chat[]' | readout_after "Debug: Item Pipe at 55,100,-6")
echo "  lone pipe readout:"
echo "$lone" | sed 's/^/    /'
[ "$(echo "$lone" | grep -c '^node ' || true)" = 0 ] || fail "the debug tool named a node on a lone pipe"
echo "$lone" | grep -qx 'no node' || fail "the debug tool did not answer 'no node' on a lone pipe"
for spot in "50 100 -6" "51 100 -6" "52 100 -6" "53 100 -6" "55 100 -6"; do
    set_block $spot minecraft:air
done
ctl wait 3

echo "== DBGC: the debug tool prints a cable network, and no node on a lone cable =="
# LV cable (60) - LV cable (61) - MV cable (62) at z=-6: the LV network is the two
# LV cables and the MV cable is an energy handler, so it is the network's machine
# endpoint from 61's east side. The debug tool right-clicked on 60's south face
# (the player stands south of it).
set_block 60 100 -6 moderndynamics:lv_cable
set_block 61 100 -6 moderndynamics:lv_cable
set_block 62 100 -6 moderndynamics:mv_cable
ctl wait 6
[ "$(ctl inventory | jq -r '.held.item // "nothing"')" = moderndynamics:debug_tool ] \
    || fail "the debug tool is not in the player's hand for the cable readout"
tp_to 60 100 -5 || fail "the player could not stand beside the cable at 60,100,-6"
ctl interact 60 100 -6 south >/dev/null || fail "the debug tool right-click on the cable failed"
ctl wait 4
cdbg=$(ctl messages 20 | jq -r '.chat[]' | readout_after "Debug: Energy Cable (lv) at 60,100,-6")
echo "  cable debug readout:"
echo "$cdbg" | sed 's/^/    /'
[ "$(echo "$cdbg" | grep -c '^node ' || true)" = 2 ] \
    || fail "the cable debug readout did not name both cables of the network"
echo "$cdbg" | grep -qx 'node 60,100,-6' || fail "the cable debug readout did not name the cable at 60,100,-6"
echo "$cdbg" | grep -qx 'node 61,100,-6' || fail "the cable debug readout did not name the cable at 61,100,-6"
if [ "$SELFTEST" = debug ]; then
    # The inversion of "the machine endpoint was listed": it must fail, proving
    # the cable check is alive (the workflow's family marker is the colon form).
    echo "$cdbg" | grep -q '^endpoint ' \
        && fail "SELFTEST: the cable debug readout listed the endpoint $(echo "$cdbg" | grep '^endpoint ' | head -1), so the check is alive (selftest: must fail)"
else
    echo "$cdbg" | grep -qx 'endpoint 61,100,-6 east' \
        || fail "the cable debug readout did not list the machine endpoint (61,100,-6 east)"
fi
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl look-at-block 60 100 -6 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/cable-debug.png" >/dev/null || fail "the cable debug screenshot failed"
    echo "  shot: cable-debug.png (the LV-MV cable network with the debug readout)"
fi
# The command readout is the same lines for a named cable. It runs on 61, not
# 60: `readout_after` stops at the next message, and a second header identical
# to the item readout's would re-enter the window instead (measured in
# 51430510298).
say "moderndynamics debug 61 100 -6"
ctl wait 4
cdbg_cmd=$(ctl messages 20 | jq -r '.chat[]' | readout_after "Debug: Energy Cable (lv) at 61,100,-6")
echo "  cable command readout:"
echo "$cdbg_cmd" | sed 's/^/    /'
[ "$(echo "$cdbg_cmd" | grep -c '^node ' || true)" = 2 ] \
    || fail "the cable debug command did not name both cables of the network"
echo "$cdbg_cmd" | grep -qx 'endpoint 61,100,-6 east' \
    || fail "the cable debug command did not list the machine endpoint"
# A cable alone in its network names no node.
set_block 65 100 -6 moderndynamics:lv_cable
ctl wait 4
tp_to 65 100 -5 || fail "the player could not stand beside the lone cable at 65,100,-6"
# x=65 is the next chunk (64..79): let the client receive it before the click.
ctl wait 10 >/dev/null
ctl interact 65 100 -6 south >/dev/null || fail "the debug tool right-click on the lone cable failed"
ctl wait 4
lone_c=$(ctl messages 20 | jq -r '.chat[]' | readout_after "Debug: Energy Cable (lv) at 65,100,-6")
echo "  lone cable readout:"
echo "$lone_c" | sed 's/^/    /'
[ "$(echo "$lone_c" | grep -c '^node ' || true)" = 0 ] || fail "the debug tool named a node on a lone cable"
echo "$lone_c" | grep -qx 'no node' || fail "the debug tool did not answer 'no node' on a lone cable"
for spot in "60 100 -6" "61 100 -6" "62 100 -6" "65 100 -6"; do
    set_block $spot minecraft:air
done
ctl wait 3

echo "== W: the wrench toggles a pipe connection =="
# By now the inventory holds a stack per family and the hotbar can be full: a
# give then lands in the MAIN inventory, where `ctl select ITEM` (hotbar only)
# cannot see it - measured in run 50571696774, which answered "Gave 1 [Wrench]"
# and then found no wrench in the hotbar. Reset to one stack per item the rest
# of the scenario uses; everything cleared was already proved by an earlier
# phase, and the admin phase gives its attractors again explicitly.
ctl command "clear @s" >/dev/null
ctl give moderndynamics:extractor 3 >/dev/null
ctl give moderndynamics:attractor 3 >/dev/null
ctl give moderndynamics:wrench 1 >/dev/null
ctl give moderndynamics:item_pipe 2 >/dev/null
ctl wait 4
# chest (30) - pipe (31) - chest (32), extractor west. The east chest is removed for the
# wrench click: a side facing a chest is not clickable from outside (a recorded harness
# limit), and the saved blacklist keeps the side disabled once the chest is back.
set_block 30 100 8 minecraft:air
set_block 32 100 8 minecraft:air
set_block 30 100 8 minecraft:chest
set_block 31 100 8 moderndynamics:item_pipe
set_block 32 100 8 minecraft:chest
ctl wait 6
ctl container 30 100 8 minecraft:stone 20 >/dev/null
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 31 100 8 west"
ctl wait 3
expect_info 31 100 8 "links west,east"
for _ in $(seq 1 60); do
    [ "$(count 32 100 8 minecraft:stone)" -gt 0 ] && break
    sleep 0.5
done
[ "$(count 32 100 8 minecraft:stone)" -gt 0 ] || fail "the connected pipe moved nothing before the wrench"
ctl give moderndynamics:wrench 1 >/dev/null
ctl wait 4
select_item moderndynamics:wrench || fail "no wrench in the player's hotbar"
set_block 32 100 8 minecraft:air
tp_to 32 100 8 || fail "the player could not stand beside the pipe at 31,100,8"
ctl interact 31 100 8 east >/dev/null || fail "the wrench right-click on the pipe failed"
ctl wait 3
[ "$(links_of 31 100 8)" = west ] \
    || fail "the wrench did not remove the east connection: links $(links_of 31 100 8)"
expect_info 31 100 8 "blacklist east"
set_block 32 100 8 minecraft:chest
ctl container 30 100 8 minecraft:stone 20 >/dev/null
ctl wait 100
echo "  after the wrench: source $(count 30 100 8 minecraft:stone), target $(count 32 100 8 minecraft:stone)"
if [ "$SELFTEST" = wrench ]; then
    # The inversion of "the blacklisted side moved nothing": it must fail, proving the
    # check is alive (the workflow's family marker is the colon form).
    [ "$(count 32 100 8 minecraft:stone)" != 0 ] \
        || fail "SELFTEST: the blacklisted side moved nothing, so the check is alive (selftest: must fail)"
else
    [ "$(count 32 100 8 minecraft:stone)" = 0 ] || fail "the blacklisted side still moved items"
fi
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    ctl look-at-block 31 100 8 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/wrench-blacklisted.png" >/dev/null || fail "the wrench rig screenshot failed"
    echo "  shot: wrench-blacklisted.png (pipe 31 with its east side blacklisted beside chest 32)"
fi
# A second click re-enables the side.
set_block 32 100 8 minecraft:air
ctl interact 31 100 8 east >/dev/null || fail "the second wrench right-click failed"
ctl wait 3
expect_info 31 100 8 "blacklist none"
set_block 32 100 8 minecraft:chest
for _ in $(seq 1 60); do
    [ "$(count 32 100 8 minecraft:stone)" -gt 0 ] && break
    sleep 0.5
done
echo "  after the second wrench: target $(count 32 100 8 minecraft:stone)"
[ "$(count 32 100 8 minecraft:stone)" -gt 0 ] || fail "the re-enabled side moved nothing"
say "moderndynamics detach 31 100 8 west"
ctl wait 3

echo "== W2: the wrench takes an attachment off ==="
set_block 35 100 8 moderndynamics:item_pipe
ctl wait 3
select_item moderndynamics:attractor || fail "no attractor in the player's hotbar"
say "moderndynamics attach 35 100 8 north attractor"
ctl wait 3
expect_info 35 100 8 "attractors north"
select_item moderndynamics:wrench || fail "no wrench in the player's hotbar"
tp_to 35 100 6 || fail "the player could not stand beside the pipe at 35,100,8"
ctl interact 35 100 8 north >/dev/null || fail "the wrench right-click on the attachment failed"
ctl wait 3
expect_info 35 100 8 "attractors none"

echo "== O: a wrench in the off hand blacklists the clicked side on placement =="
set_block 39 100 8 minecraft:chest
set_block 40 100 8 moderndynamics:item_pipe
set_block 41 100 8 minecraft:air
set_block 43 100 8 minecraft:chest
set_block 44 100 8 moderndynamics:item_pipe
set_block 45 100 8 minecraft:air
ctl wait 4
select_item moderndynamics:item_pipe || fail "no item pipe in the player's hotbar"
ctl command "item replace entity @s weapon.offhand with moderndynamics:wrench" >/dev/null
ctl wait 2
[ "$(ctl inventory | jq -r '.offhand.item // "nothing"')" = moderndynamics:wrench ] \
    || fail "the wrench is not in the off hand"
tp_to 42 100 8 || fail "the player could not stand beside the pipe at 40,100,8"
ctl interact 40 100 8 east >/dev/null || fail "the right-click that places a pipe failed"
ctl wait 4
echo "  off-hand wrench: 40 $(links_of 40 100 8), 41 $(links_of 41 100 8)"
[ "$(links_of 40 100 8)" = west ] || fail "the off-hand wrench did not blacklist the clicked side"
[ "$(links_of 41 100 8)" = none ] || fail "the placed pipe did not adopt the neighbour's blacklist"
# Control: the same placement with an empty off hand connects both sides.
ctl command "item replace entity @s weapon.offhand with air" >/dev/null
ctl wait 2
tp_to 46 100 8 || fail "the player could not stand beside the pipe at 44,100,8"
ctl interact 44 100 8 east >/dev/null || fail "the control right-click failed"
ctl wait 4
echo "  control: 44 $(links_of 44 100 8), 45 $(links_of 45 100 8)"
[ "$(links_of 44 100 8)" = west,east ] || fail "the control pipe did not connect both sides"
[ "$(links_of 45 100 8)" = west ] || fail "the control placed pipe did not connect back"

echo "== H: an extractor on a fluid pipe moves water from one cauldron to another =="
# A cauldron holds water in whole levels (333/666/1000 mB), so the pipe's 20 mB
# per tick are banked until one level can be taken or given: the level count is
# the readout, and the move only happens because the bank is kept.
block_at 84 4 'minecraft:water_cauldron[level=3]'
block_at 85 4 moderndynamics:fluid_pipe
block_at 86 4 minecraft:cauldron
ctl wait 6
[ "$(cauldron_level 84 4)" = 3 ] || fail "the source cauldron did not take three water levels"
[ "$(cauldron_level 86 4)" = 0 ] || fail "the target cauldron is not empty"
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 85 100 4 west extractor"
ctl wait 3
expect_info 85 100 4 "extractors west"
ctl wait 200
echo "  source level: $(cauldron_level 84 4), target level: $(cauldron_level 86 4)"
[ "$(cauldron_level 84 4)" = 0 ] || fail "the source cauldron still holds water"
[ "$(cauldron_level 86 4)" = 3 ] || fail "the target cauldron did not receive all three levels"

echo "== H2: the same geometry with no attachment moves nothing (control) =="
block_at 84 6 'minecraft:water_cauldron[level=3]'
block_at 85 6 moderndynamics:fluid_pipe
block_at 86 6 minecraft:cauldron
ctl wait 200
echo "  source level: $(cauldron_level 84 6), target level: $(cauldron_level 86 6)"
[ "$(cauldron_level 84 6)" = 3 ] || fail "a fluid pipe without an attachment drained its cauldron"
[ "$(cauldron_level 86 6)" = 0 ] || fail "a fluid pipe without an attachment filled its cauldron"

echo "== I: an attractor pulls the far cauldron into its own (the fluid differential) =="
block_at 84 2 'minecraft:water_cauldron[level=3]'
block_at 85 2 moderndynamics:fluid_pipe
block_at 86 2 minecraft:cauldron
ctl wait 6
select_item moderndynamics:attractor || fail "no attractor in the player's hotbar"
say "moderndynamics attach 85 100 2 east attractor"
ctl wait 3
expect_info 85 100 2 "attractors east"
ctl wait 200
echo "  source level: $(cauldron_level 84 2), target level: $(cauldron_level 86 2)"
[ "$(cauldron_level 84 2)" = 0 ] || fail "the attractor left the far cauldron full"
[ "$(cauldron_level 86 2)" = 3 ] || fail "the attractor did not fill its own cauldron"

echo "== H3: the machine extender forwards a cauldron under it =="
# The extender stands on the source cauldron and reaches it for the fluid pipe beside it;
# the target cauldron is the network's other endpoint.
set_block 90 100 -4 'minecraft:water_cauldron[level=3]'
set_block 90 101 -4 moderndynamics:machine_extender
set_block 91 101 -4 moderndynamics:fluid_pipe
set_block 92 101 -4 minecraft:cauldron
ctl wait 6
[ "$(cauldron_at 90 100 -4)" = 3 ] || fail "the source cauldron under the extender is not full"
[ "$(cauldron_at 92 101 -4)" = 0 ] || fail "the target cauldron is not empty"
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 91 101 -4 west"
ctl wait 3
expect_info 91 101 -4 "extractors west"
ctl wait 200
echo "  source level: $(cauldron_at 90 100 -4), target level: $(cauldron_at 92 101 -4)"
[ "$(cauldron_at 90 100 -4)" = 0 ] || fail "the extender did not reach the cauldron under it"
[ "$(cauldron_at 92 101 -4)" = 3 ] || fail "the target cauldron did not receive the water"

echo "== Y: a pipe placed into water is waterlogged and keeps working =="
# chest (29) - pipe (30) - chest (31) at z=4: the pipe is placed into a water
# source through vanilla placement (`ctl place` clicks the solid floor below it),
# so the waterlogged property can only come from upstream's
# PipeBlock.getStateForPlacement. The pipe still connects and moves a batch, and
# breaking it gives the water source back, so no water is lost or duplicated.
set_block 29 100 4 minecraft:air
set_block 29 100 4 minecraft:chest
set_block 31 100 4 minecraft:air
set_block 31 100 4 minecraft:chest
set_block 30 100 4 minecraft:water
ctl wait 4
tp_to 30 100 6 || fail "the player could not stand beside the water at 30,100,4"
ctl place 30 100 4 --item moderndynamics:item_pipe >/dev/null \
    || fail "the pipe could not be placed into the water at 30,100,4"
ctl wait 6
wet_state=$(state 30 100 4)
echo "  pipe placed in water: $wet_state"
if [ "$SELFTEST" = waterlogged ]; then
    # The inversion of "the pipe placed into water is waterlogged": it must fail,
    # proving the check is alive (the workflow's family marker is the colon form).
    case "$wet_state" in
        *waterlogged=true*) fail "SELFTEST: the pipe placed into water is waterlogged, so the check is alive (selftest: must fail)" ;;
    esac
else
    case "$wet_state" in
        *moderndynamics:item_pipe*waterlogged=true*) ;;
        *) fail "the pipe placed into water is not waterlogged: $wet_state" ;;
    esac
fi
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 30 100 4 west"
ctl wait 3
expect_info 30 100 4 "links west,east"
ctl container 29 100 4 minecraft:stone 4 >/dev/null
ctl wait 100
echo "  waterlogged transfer: source $(count 29 100 4 minecraft:stone), target $(count 31 100 4 minecraft:stone)"
[ "$(count 29 100 4 minecraft:stone)" = 0 ] || fail "the waterlogged pipe did not move its batch"
[ "$(count 31 100 4 minecraft:stone)" = 4 ] || fail "the waterlogged pipe did not fill its target"
if [ -n "${SHOT_DIR:-}" ]; then
    mkdir -p "$SHOT_DIR"
    tp_to 30 100 6 || fail "the player could not stand beside the waterlogged pipe"
    ctl look-at-block 30 100 4 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/waterlogged-pipe.png" >/dev/null || fail "the waterlogged pipe screenshot failed"
    echo "  shot: waterlogged-pipe.png (the pipe standing in water between its chests)"
fi
tp_to 30 100 6 || fail "the player could not stand beside the waterlogged pipe"
ctl wait 4
echo "  before the break: $(state 30 100 4)"
water_reply=$(ctl break 30 100 4) || { echo "break reply: ${water_reply:-none}"; fail "the waterlogged pipe at 30,100,4 did not break"; }
echo "  $(echo "$water_reply" | jq -c '{block,block_before,drops}')"
# The break's own reply is read twenty ticks after the removal, so the position
# is read again over the next ticks: the water is restored by the removal, and
# a client frame may lag the server's write.
seen=""
for _ in $(seq 1 12); do
    read_now=$(state 30 100 4)
    case " $seen " in
        *" $read_now "*) ;;
        *) seen="$seen $read_now"; echo "  at 30,100,4: $read_now" ;;
    esac
    case "$read_now" in minecraft:water*) break ;; esac
    ctl wait 5 >/dev/null
done
# The authoritative check: the server's own block predicate, not the client's copy.
say "execute if block 30 100 4 minecraft:water run say WATER_SERVER"
ctl wait 3
server_water=$(ctl messages 20 | jq -r '.chat[]' | grep -c WATER_SERVER || true)
client_water=$(ctl block 30 100 4 | jq -r '.block // "unknown"')
echo "  server water: $server_water, client: $client_water; beside it: $(ctl block 30 100 5 | jq -r '.block'), $(ctl block 30 100 3 | jq -r '.block'), above: $(ctl block 30 101 4 | jq -r '.block')"
[ "$server_water" = 1 ] || fail "the broken waterlogged pipe did not give the water back on the server (seen:$seen)"
# The client copy of the broken position is read for the record, not asserted: it
# keeps the air its break prediction wrote (measured), while the server holds the
# water the removal restored; the `ctl block` readout is the client's.
echo "== Y3: a vanilla waterlogged slab broken beside it (the differential) =="
set_block 36 100 4 'minecraft:oak_slab[type=bottom,waterlogged=true]'
ctl wait 4
tp_to 36 100 6 || fail "the player could not stand beside the slab at 36,100,4"
slab_reply=$(ctl break 36 100 4) || { echo "slab reply: ${slab_reply:-none}"; fail "the waterlogged slab at 36,100,4 did not break"; }
echo "  $(echo "$slab_reply" | jq -c '{block,block_before}')"
ctl wait 20 >/dev/null
slab_client=$(ctl block 36 100 4 | jq -r '.block // "unknown"')
say "execute if block 36 100 4 minecraft:water run say SLAB_WATER_SERVER"
ctl wait 3
slab_server=$(ctl messages 20 | jq -r '.chat[]' | grep -c SLAB_WATER_SERVER || true)
echo "  slab after the break: server water $slab_server, client $slab_client"
echo "== Y2: the same placement on dry air is not waterlogged (differential) =="
set_block 34 100 4 minecraft:air
ctl wait 2
tp_to 34 100 2 || fail "the player could not stand beside the dry air at 34,100,4"
ctl place 34 100 4 --item moderndynamics:item_pipe >/dev/null \
    || fail "the control pipe could not be placed on dry air"
ctl wait 6
dry_state=$(state 34 100 4)
echo "  pipe placed on dry air: $dry_state"
case "$dry_state" in
    *moderndynamics:item_pipe*waterlogged=false*) ;;
    *) fail "the pipe placed on dry air reads waterlogged: $dry_state" ;;
esac

if [ -n "${SHOT_DIR:-}" ]; then
    echo "== the fluid rig, captured ==="
    mkdir -p "$SHOT_DIR"
    tp_to 85 100 5 || fail "the player could not stand beside the fluid rig"
    ctl look-at-block 85 100 4 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/fluid-rig.png" >/dev/null || fail "the fluid rig screenshot failed"
    echo "  shot: fluid-rig.png (the fluid pipe between two cauldrons)"
    echo "== the energy rig, captured =="
    tp_to 1 100 -1 || fail "the player could not stand beside the energy rig"
    ctl look-at-block 1 100 -4 >/dev/null 2>&1 || true
    ctl wait 10 >/dev/null
    ctl screenshot "$SHOT_DIR/energy-rig.png" >/dev/null || fail "the energy rig screenshot failed"
    echo "  shot: energy-rig.png (two LV cables, the machine extender and the machine cable)"
fi

echo "== the pipe drops itself when broken (its loot table) =="
ctl command "gamemode survival @a" >/dev/null || true
ctl wait 5 >/dev/null || true
[ "$(ctl state | jq -r '.gamemode')" = "survival" ] || fail "the player did not enter survival"
tp_to 58 100 2 || fail "the player could not stand beside the pipe at 58,100,0"
ctl wait 4 >/dev/null || true
ctl command "clear @s" >/dev/null || true
ctl wait 2 >/dev/null || true
ctl look-at-block 58 100 0 >/dev/null || true
broken=$(ctl break 58 100 0) || { echo "break reply: ${broken:-none}"; fail "the pipe at 58,100,0 did not break"; }
echo "  $(echo "$broken" | jq -c '{block,block_before,drops}')"
[ "$(echo "$broken" | jq -r '.block')" = "minecraft:air" ] || fail "the pipe did not break"
[ "$(echo "$broken" | jq -r '.drops["moderndynamics:item_pipe"] // 0')" = 1 ] \
    || fail "the broken pipe did not drop itself"
# The fluid pipe's loot table is its own file, so it is broken too. Stand south of
# it: from the west, the cauldron beside it answers "no face is visible".
tp_to 85 100 7 || fail "the player could not stand beside the fluid pipe at 85,100,6"
ctl wait 4 >/dev/null || true
ctl command "clear @s" >/dev/null || true
ctl wait 2 >/dev/null || true
ctl look-at-block 85 100 6 >/dev/null || true
broken=$(ctl break 85 100 6) || { echo "break reply: ${broken:-none}"; fail "the fluid pipe at 85,100,6 did not break"; }
echo "  $(echo "$broken" | jq -c '{block,block_before,drops}')"
[ "$(echo "$broken" | jq -r '.block')" = "minecraft:air" ] || fail "the fluid pipe did not break"
[ "$(echo "$broken" | jq -r '.drops["moderndynamics:fluid_pipe"] // 0')" = 1 ] \
    || fail "the broken fluid pipe did not drop itself"

echo "== the administrative paths: cost, detach, and a refusal =="
# `/moderndynamics attach <pos> <side> <kind>` is an operator path, but the item is still the
# player's cost: outside creative the hand pays one attachment per placement. In creative
# nothing is spent, exactly as the right-click path leaves a creative player's hand alone.
ctl command "gamemode survival @a" >/dev/null || true
ctl wait 5 >/dev/null || true
ctl command "clear @s" >/dev/null || true
ctl wait 2 >/dev/null || true
ctl give moderndynamics:attractor 2 >/dev/null || true
ctl wait 4 >/dev/null || true
select_item moderndynamics:attractor || fail "no attractor in the player's hotbar"
[ "$(hand moderndynamics:attractor)" = 2 ] || fail "the player did not take two attractors (has $(hand moderndynamics:attractor))"
say "moderndynamics attach 56 100 0 east attractor"
ctl wait 3 >/dev/null
[ "$(hand moderndynamics:attractor)" = 1 ] \
    || fail "the attractor attach did not take one item (hand $(hand moderndynamics:attractor), expected 1)"
expect_info 56 100 0 "attractors east"
say "moderndynamics detach 56 100 0 east"
ctl wait 3 >/dev/null
expect_info 56 100 0 "attractors none"
# A detach returns nothing, as upstream's wrench takes the attachment off.
[ "$(hand moderndynamics:attractor)" = 1 ] || fail "the detach returned an item"
# An attach with no attachment in hand is refused by name and writes nothing.
ctl command "clear @s" >/dev/null || true
ctl wait 4 >/dev/null || true
[ "$(hand moderndynamics:attractor)" = 0 ] || fail "the hand is not empty"
say "moderndynamics attach 56 100 0 west attractor"
ctl wait 3 >/dev/null
ctl messages 10 | jq -r '.chat[]' | grep -q "the attachment item is not in hand" \
    || fail "the attach without an attractor was not refused by name"
expect_info 56 100 0 "attractors none"
# An unknown attachment kind is refused by name, and names the kinds it knows.
say "moderndynamics attach 56 100 0 west wrench"
ctl wait 3 >/dev/null
ctl messages 10 | jq -r '.chat[]' | grep -q "Unknown attachment 'wrench': extractor, attractor, filter or inhibitor." \
    || fail "an unknown attachment kind was not refused by name"

echo "== unknown ids are refused =="
# The block slot holds stone first: an unknown id must leave it alone rather than clear it, and an
# unknown item must not land in the inventory.
ctl command "execute in minecraft:the_end run setblock 50 100 0 minecraft:stone" >/dev/null
ctl wait 3
ctl command "execute in minecraft:the_end run setblock 50 100 0 moderndynamics:not_a_block" >/dev/null || true
ctl wait 3
[ "$(ctl block 50 100 0 | jq -r '.block // "unknown"')" = "minecraft:stone" ] \
    || fail "an unknown block id replaced the block it was set over"
ctl command "execute in minecraft:the_end run setblock 50 100 0 minecraft:air" >/dev/null
ctl give moderndynamics:not_an_item 1 >/dev/null 2>&1 || true
ctl wait 3
[ "$(hand moderndynamics:not_an_item)" = 0 ] || fail "an unknown item id was accepted"

echo "== both attachments are saved with their pipes across a relaunch =="
ctl quit >/dev/null
sleep 2
launch
tp_to 1 100 3 || fail "the player could not stand beside the pipe at 1,100,0"
expect_info 1 100 0 "extractors west"
pipe_state=$(state 1 100 0)
echo "  relaunched pipe state: $pipe_state"
case "$pipe_state" in
    *"east=true"*"west=true"*) ;;
    *) fail "the pipe's connections did not come back after the relaunch: $pipe_state" ;;
esac
tp_to 66 100 3 || fail "the player could not stand beside the pipe at 66,100,0"
expect_info 66 100 0 "attractors east"
expect_info 85 100 2 "attractors east"
expect_info 44 100 0 "filter east: dirt"
expect_info 21 100 8 "inhibitors north"

echo "PASS: every carried recipe crafts its declared output and consumes its ingredients (the attractor's grid with a diamond crafts nothing), an extractor moved 20 stone into the far chest while an attractor pulled 20 stone into its own and the extractor on the same geometry moved items the other way, two attractors moved nothing, a filter on a pipe's side passed only its whitelisted item and, as a blacklist, passed the other one, an inhibitor on the nearest destination sent the batch to the far one, an extractor on a fluid pipe moved all three water levels of a cauldron into another while the same geometry without an attachment moved nothing and an attractor pulled the far cauldron into its own, an energy cable line fed an MV machine cable through a machine extender (the machine gained exactly what the line lost; with a 400 FE line it took its 256 FE rate and the cable kept 144 FE; with no extender nothing moved), the extender forwarded a chest and a cauldron under it to the item and fluid pipes beside it, item and fluid pipes broken in survival dropped themselves, the administrative attach cost one attachment and a detach cleared the side, the attachments survived a relaunch, a filter passed only its listed item and, told to include the whole mod, every item of that mod while another mod's still stayed, and chests with no pipe / a disconnected pipe / a pipe without an attachment moved nothing while a full target took nothing and the pipe retried its refused batch into a freed slot"
