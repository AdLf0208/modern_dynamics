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
#     nothing moves because the target has no room (control: a refused item stays);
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
#  D2 a pipe broken in survival drops itself (its loot table is the 26.3 shape);
#  X  the administrative paths: an `/moderndynamics attach <pos> <side> <kind>` from a
#     player costs that kind's item outside creative, a detach clears the side, and an
#     attach with the item missing is refused by name; unknown ids are refused;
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

CLONE=${CLONE:-$(cd "$(dirname "$0")/.." && pwd)}
PORT=${PORT:-$CLONE}
CTL=${CTL:-$CLONE/ports/_shared/bin/horizon-7ec3f5b/horizon-ctl}
GAME=${GAME:-}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.3}}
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

# The `/moderndynamics info` lines for a pipe, echoed and matched by TEXT. One call
# answers TWO lines (`links …` then `extractors …; attractors …`), and `ctl messages`
# lists chat newest first, so the first two lines about this pipe are the freshest
# answer: a phase that changes a pipe's attachments re-reads it rather than matching
# an earlier phase's lines.
expect_info() { # expect_info X Y Z TEXT
    local attempt lines=""
    for attempt in 1 2 3 4 5; do
        say "moderndynamics info $1 $2 $3"
        ctl wait 5 >/dev/null
        lines=$(ctl messages 20 | jq -r '.chat[]' | grep "Pipe at $1,$2,$3:" | head -2 || true)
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
    ctl command "execute in minecraft:the_end run fill -8 99 -8 88 99 8 minecraft:stone"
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

echo "== D: a full target refuses the items (control) =="
select_item moderndynamics:extractor || fail "no extractor in the player's hotbar"
say "moderndynamics attach 25 100 0 west"
ctl wait 3 >/dev/null
ctl wait 60 >/dev/null
echo "  source: $(count 24 100 0 minecraft:stone), target stone: $(count 26 100 0 minecraft:stone), target dirt: $(count 26 100 0 minecraft:dirt)"
[ "$(count 24 100 0 minecraft:stone)" = 4 ] || fail "the source lost stone into a full target"
[ "$(count 26 100 0 minecraft:stone)" = 0 ] || fail "the full target took stone"
[ "$(count 26 100 0 minecraft:dirt)" = 1728 ] || fail "the full target lost its dirt"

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

echo "== W: the wrench toggles a pipe connection =="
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

echo "PASS: every carried recipe crafts its declared output and consumes its ingredients (the attractor's grid with a diamond crafts nothing), an extractor moved 20 stone into the far chest while an attractor pulled 20 stone into its own and the extractor on the same geometry moved items the other way, two attractors moved nothing, a filter on a pipe's side passed only its whitelisted item and, as a blacklist, passed the other one, an inhibitor on the nearest destination sent the batch to the far one, an extractor on a fluid pipe moved all three water levels of a cauldron into another while the same geometry without an attachment moved nothing and an attractor pulled the far cauldron into its own, an energy cable line fed an MV machine cable through a machine extender (the machine gained exactly what the line lost; with a 400 FE line it took its 256 FE rate and the cable kept 144 FE; with no extender nothing moved), the extender forwarded a chest and a cauldron under it to the item and fluid pipes beside it, item and fluid pipes broken in survival dropped themselves, the administrative attach cost one attachment and a detach cleared the side, the attachments survived a relaunch, and chests with no pipe / a disconnected pipe / a full target / a pipe without an attachment moved nothing"
