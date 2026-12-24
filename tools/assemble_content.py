#!/usr/bin/env python3
"""Write this port's own copies of the content files, and prove they are the port's.

Modern Dynamics' code is LGPL-3.0-only, but its repository's README applies CC-BY-NC-SA-4.0 to the
**art**, and these content files were the jar's own bytes in the 0.2.0 package (found by
`tools/check_provenance.py`: it compares every packaged file's sha256 against every jar entry). The
textures are drawn by `tools/gen_textures.py`; the files below are **rewritten from what they
express** — the same recipes, the same loot, the same item models, written in this port's own key
order, indentation and trailing newline, which is the twilightforest precedent's
"rewritten-from-semantics" category (ARCHITECTURE.md §8).

What each file *means* (read from the jar's data, kept exactly):

* the item pipe is crafted shaped, one row `igi` — glass, iron ingot, glass — and gives eight;
* the extractor is shaped ` h ` / `mrm` / ` p ` — hopper over iron/redstone/iron over paper — and
  gives one;
* the attractor is shaped ` e ` / `mrm` / ` p ` — ender pearl over iron/redstone/iron over paper —
  and gives one;
* the filter is shaped ` l ` / `mrm` / ` p ` — lapis over iron/redstone/iron over paper — and
  gives one; the inhibitor is one row `mnm` — iron, nugget, iron — and gives four;
* the wrench is shaped ` i ` / `lii` / `il ` — iron over lapis/iron/iron over iron/lapis — and
  gives one; its model is `minecraft:item/handheld`, and it joins `c:tools/wrench`;
* the pipe drops itself, gated on `minecraft:survives_explosion`, one roll, its own random sequence;
* each attachment's item model is `minecraft:item/generated` with `moderndynamics:item/<name>` as
  layer 0;
* the attachment upgrade data: one entry per upgrade item (a repeater adds a transfer
  frequency, a hopper five items per operation and two filter slots, a bucket fluid
  transfer, a cauldron a fluid multiplier, a sticky piston item speed and a comparator
  the advanced behaviour; the foreign entries are the same shape for their mods' items).

The loot table is in **26.3's** shape, not 1.21.1's: one typed `"condition"` per pool (vanilla
26.3's own `loot_table/blocks/hopper.json` writes exactly this), an integral `"rolls"` and no
`"bonus_rolls"`. The 1.21.1 array form (`"conditions": [ … ]`) is one of the three
game-confirmed-fatal data shapes (`ports/tools/check_261_dialect.py`) and made the pipe drop
nothing, so a broken pipe was lost.

    python3 tools/assemble_content.py            # write the files
    python3 tools/assemble_content.py --check    # exit 1 if any differs from what it would write
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

PORT = Path(__file__).resolve().parent.parent

MODEL = "assets/moderndynamics/models/item/extractor.json"
MODEL_ATTRACTOR = "assets/moderndynamics/models/item/attractor.json"
MODEL_FILTER = "assets/moderndynamics/models/item/filter.json"
MODEL_INHIBITOR = "assets/moderndynamics/models/item/inhibitor.json"
MODEL_WRENCH = "assets/moderndynamics/models/item/wrench.json"
TAG_WRENCH = "data/c/tags/item/tools/wrench.json"
LOOT = "data/moderndynamics/loot_table/blocks/item_pipe.json"
LOOT_FLUID = "data/moderndynamics/loot_table/blocks/fluid_pipe.json"
RECIPE_EXTRACTOR = "data/moderndynamics/recipe/extractor.json"
RECIPE_ATTRACTOR = "data/moderndynamics/recipe/attractor.json"
RECIPE_FILTER = "data/moderndynamics/recipe/filter.json"
RECIPE_INHIBITOR = "data/moderndynamics/recipe/inhibitor.json"
RECIPE_WRENCH = "data/moderndynamics/recipe/wrench.json"
RECIPE_PIPE = "data/moderndynamics/recipe/item_pipe.json"
RECIPE_FLUID_PIPE = "data/moderndynamics/recipe/fluid_pipe.json"
RECIPE_MACHINE_EXTENDER = "data/moderndynamics/recipe/machine_extender.json"
# The attachment screen's menu type: the pipe block's container (six sides ×
# fifteen filter slots and four upgrade slots) and one data slot per side's saved
# filter mode, redstone mode and filter size.
MENU_ATTACHMENT = "data/moderndynamics/horizon/menu/attachment.json"

# Upstream's attachment_upgrades data: one entry per upgrade item, its file named
# after the item under data/moderndynamics/attachment_upgrades/ (a foreign item in
# its mod's folder). The values are the 0.9.6 jar's; a foreign entry's
# `neoforge:conditions` is dropped because the port reads an entry only when its
# item exists in the game, which is what the condition means.
UPGRADES: list[tuple[str, dict]] = [
    ("ae2/capacity_card.json", {"item": "ae2:capacity_card", "slotLimit": 6, "addFilterSlots": 2, "addItemCount": 10, "addFluidTransfer": 1}),
    ("ae2/fuzzy_card.json", {"item": "ae2:fuzzy_card", "slotLimit": 1, "enableAdvancedBehavior": True}),
    ("ae2/speed_card.json", {"item": "ae2:speed_card", "slotLimit": 3, "addItemSpeed": 1, "addItemTransferFrequency": 1, "multiplyFluidTransfer": 1}),
    ("bucket.json", {"item": "minecraft:bucket", "slotLimit": 3, "addFluidTransfer": 1}),
    ("cauldron.json", {"item": "minecraft:cauldron", "slotLimit": 1, "multiplyFluidTransfer": 1}),
    ("comparator.json", {"item": "minecraft:comparator", "slotLimit": 1, "enableAdvancedBehavior": True}),
    ("hopper.json", {"item": "minecraft:hopper", "slotLimit": 6, "addFilterSlots": 2, "addItemCount": 5}),
    ("immersiveengineering/component_electronic.json", {"item": "immersiveengineering:component_electronic", "slotLimit": 6, "addFilterSlots": 2, "enableAdvancedBehavior": True}),
    ("immersiveengineering/conveyor_basic.json", {"item": "immersiveengineering:conveyor_basic", "slotLimit": 32, "addItemCount": 4}),
    ("immersiveengineering/conveyor_extract.json", {"item": "immersiveengineering:conveyor_extract", "slotLimit": 3, "addItemSpeed": 1, "addItemTransferFrequency": 1}),
    ("immersiveengineering/fluid_pipe.json", {"item": "immersiveengineering:fluid_pipe", "slotLimit": 3, "addFluidTransfer": 1}),
    ("indrev/circuit_mk1.json", {"item": "indrev:circuit_mk1", "slotLimit": 6, "addFilterSlots": 2, "addItemCount": 10}),
    ("indrev/circuit_mk2.json", {"item": "indrev:circuit_mk2", "slotLimit": 6, "addFilterSlots": 2, "addItemCount": 20, "addFluidTransfer": 1}),
    ("indrev/circuit_mk3.json", {"item": "indrev:circuit_mk3", "slotLimit": 1, "enableAdvancedBehavior": True}),
    ("indrev/speed_enhancer.json", {"item": "indrev:speed_enhancer", "slotLimit": 3, "addItemSpeed": 1, "addItemTransferFrequency": 1, "multiplyFluidTransfer": 1}),
    ("mekanism/advanced_control_circuit.json", {"item": "mekanism:advanced_control_circuit", "slotLimit": 6, "addFilterSlots": 2, "addItemCount": 20, "addFluidTransfer": 1}),
    ("mekanism/basic_control_circuit.json", {"item": "mekanism:basic_control_circuit", "slotLimit": 6, "addFilterSlots": 2, "addItemCount": 10}),
    ("mekanism/elite_control_circuit.json", {"item": "mekanism:elite_control_circuit", "slotLimit": 1, "enableAdvancedBehavior": True}),
    ("mekanism/upgrade_speed.json", {"item": "mekanism:upgrade_speed", "slotLimit": 3, "addItemSpeed": 1, "addItemTransferFrequency": 1, "multiplyFluidTransfer": 1}),
    ("modern_industrialization/analog_circuit.json", {"item": "modern_industrialization:analog_circuit", "slotLimit": 6, "addFilterSlots": 2, "enableAdvancedBehavior": True}),
    ("modern_industrialization/motor.json", {"item": "modern_industrialization:motor", "slotLimit": 5, "addItemSpeed": 1, "addItemTransferFrequency": 1}),
    ("modern_industrialization/pump.json", {"item": "modern_industrialization:pump", "slotLimit": 9, "addFluidTransfer": 1, "multiplyFluidTransfer": 1}),
    ("modern_industrialization/robot_arm.json", {"item": "modern_industrialization:robot_arm", "slotLimit": 10, "addItemCount": 16}),
    ("refinedstorage/regulator_upgrade.json", {"item": "refinedstorage:regulator_upgrade", "slotLimit": 1, "enableAdvancedBehavior": True}),
    ("refinedstorage/speed_upgrade.json", {"item": "refinedstorage:speed_upgrade", "slotLimit": 3, "addItemSpeed": 1, "addItemTransferFrequency": 1, "multiplyFluidTransfer": 1}),
    ("refinedstorage/stack_upgrade.json", {"item": "refinedstorage:stack_upgrade", "slotLimit": 4, "addItemCount": 16, "addFluidTransfer": 2}),
    ("refinedstorage/upgrade.json", {"item": "refinedstorage:upgrade", "slotLimit": 6, "addFilterSlots": 2}),
    ("repeater.json", {"item": "minecraft:repeater", "slotLimit": 3, "addItemTransferFrequency": 1}),
    ("sticky_piston.json", {"item": "minecraft:sticky_piston", "slotLimit": 1, "addItemSpeed": 1}),
    ("techreborn/advanced_circuit.json", {"item": "techreborn:advanced_circuit", "slotLimit": 6, "addFilterSlots": 2, "addItemCount": 10, "addFluidTransfer": 1, "enableAdvancedBehavior": True}),
    ("techreborn/electronic_circuit.json", {"item": "techreborn:electronic_circuit", "slotLimit": 6, "addFilterSlots": 2, "addItemCount": 10}),
    ("techreborn/overclocker_upgrade.json", {"item": "techreborn:overclocker_upgrade", "slotLimit": 3, "addItemSpeed": 1, "addItemTransferFrequency": 1, "multiplyFluidTransfer": 1}),
]

# The energy cable family and the machine extender: their loot tables are the same
# self-drop, and the extender's recipe is the jar's (iron bars around an item and a fluid pipe).
ENERGY_BLOCKS = ["lv_cable", "mv_cable", "hv_cable", "ev_cable", "superconductor_cable"]
EXTENDER = "machine_extender"


def loot_table(block: str) -> dict:
    """One block's self-drop, in 26.3's shape: one typed condition, integral rolls."""
    return {
        "type": "minecraft:block",
        "random_sequence": f"moderndynamics:blocks/{block}",
        "pools": [
            {
                "rolls": 1,
                "condition": {"type": "minecraft:survives_explosion"},
                "entries": [{"type": "minecraft:item", "name": f"moderndynamics:{block}"}],
            }
        ],
    }


def shaped(pattern: list[str], key: dict[str, str], item: str, count: int) -> dict:
    """One shaped crafting recipe in this port's shape: sorted keys, `id` before `count`.

    An ingredient is the 26.3 **string** form: `"minecraft:glass"`, or `"#c:ingots/iron"` for a tag.
    The 1.21.1 object form (`{"item": ...}` / `{"tag": ...}`) has no type key at 26.3, so the engine's
    ingredient walk refuses it ("recipes: invalid ingredient (unresolved tag or malformed input)")
    and the recipe never loads — see `notes.md`, `## Upstream defects fixed`.
    """
    return {
        "type": "minecraft:crafting_shaped",
        "category": "misc",
        "key": dict(sorted(key.items())),
        "pattern": pattern,
        "result": {"id": item, "count": count},
    }


def build() -> dict[str, bytes]:
    """The content files, keyed by their path inside the package, each with a trailing newline."""
    files: dict[str, object] = {
        MODEL: {
            "parent": "minecraft:item/generated",
            "textures": {"layer0": "moderndynamics:item/extractor"},
        },
        MODEL_ATTRACTOR: {
            "parent": "minecraft:item/generated",
            "textures": {"layer0": "moderndynamics:item/attractor"},
        },
        MODEL_FILTER: {
            "parent": "minecraft:item/generated",
            "textures": {"layer0": "moderndynamics:item/filter"},
        },
        MODEL_INHIBITOR: {
            "parent": "minecraft:item/generated",
            "textures": {"layer0": "moderndynamics:item/inhibitor"},
        },
        MODEL_WRENCH: {
            "parent": "minecraft:item/handheld",
            "textures": {"layer0": "moderndynamics:item/wrench"},
        },
        TAG_WRENCH: {"values": ["moderndynamics:wrench"]},
        LOOT: {
            "type": "minecraft:block",
            "random_sequence": "moderndynamics:blocks/item_pipe",
            "pools": [
                {
                    "rolls": 1,
                    "condition": {"type": "minecraft:survives_explosion"},
                    "entries": [{"type": "minecraft:item", "name": "moderndynamics:item_pipe"}],
                }
            ],
        },
        LOOT_FLUID: {
            "type": "minecraft:block",
            "random_sequence": "moderndynamics:blocks/fluid_pipe",
            "pools": [
                {
                    "rolls": 1,
                    "condition": {"type": "minecraft:survives_explosion"},
                    "entries": [{"type": "minecraft:item", "name": "moderndynamics:fluid_pipe"}],
                }
            ],
        },
        RECIPE_PIPE: shaped(
            ["igi"],
            {"g": "minecraft:glass", "i": "minecraft:iron_ingot"},
            "moderndynamics:item_pipe",
            8,
        ),
        RECIPE_FLUID_PIPE: shaped(
            ["igi"],
            {"g": "minecraft:glass", "i": "minecraft:copper_ingot"},
            "moderndynamics:fluid_pipe",
            8,
        ),
        RECIPE_EXTRACTOR: shaped(
            [" h ", "mrm", " p "],
            {
                "h": "minecraft:hopper",
                "m": "minecraft:iron_ingot",
                "p": "minecraft:paper",
                "r": "minecraft:redstone",
            },
            "moderndynamics:extractor",
            1,
        ),
        RECIPE_ATTRACTOR: shaped(
            [" e ", "mrm", " p "],
            {
                "e": "minecraft:ender_pearl",
                "m": "minecraft:iron_ingot",
                "p": "minecraft:paper",
                "r": "minecraft:redstone",
            },
            "moderndynamics:attractor",
            1,
        ),
        RECIPE_FILTER: shaped(
            [" l ", "mrm", " p "],
            {
                "l": "minecraft:lapis_lazuli",
                "m": "minecraft:iron_ingot",
                "p": "minecraft:paper",
                "r": "minecraft:redstone",
            },
            "moderndynamics:filter",
            1,
        ),
        RECIPE_INHIBITOR: shaped(
            ["mnm"],
            {"m": "minecraft:iron_ingot", "n": "minecraft:iron_nugget"},
            "moderndynamics:inhibitor",
            4,
        ),
        RECIPE_WRENCH: shaped(
            [" i ", "lii", "il "],
            {"i": "minecraft:iron_ingot", "l": "minecraft:lapis_lazuli"},
            "moderndynamics:wrench",
            1,
        ),
        RECIPE_MACHINE_EXTENDER: shaped(
            ["bbb", "ibf", "bbb"],
            {
                "b": "minecraft:iron_bars",
                "i": "moderndynamics:item_pipe",
                "f": "moderndynamics:fluid_pipe",
            },
            "moderndynamics:machine_extender",
            4,
        ),
        # Six sides of fifteen filter slots (upstream's MAX_FILTER) and four
        # upgrade slots each, and the six sides' filter and redstone modes,
        # filter sizes, oversending settings, advanced flags and NBT, damage,
        # mod and similar matching modes, which the menu syncs as data slots.
        MENU_ATTACHMENT: {"slots": 114, "data_slots": 54},
    }
    for block in [*ENERGY_BLOCKS, EXTENDER]:
        files[f"data/moderndynamics/loot_table/blocks/{block}.json"] = loot_table(block)
    for path, body in UPGRADES:
        files[f"data/moderndynamics/attachment_upgrades/{path}"] = body
    return {
        name: (json.dumps(body, indent=2, sort_keys=True) + "\n").encode()
        for name, body in files.items()
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", type=Path, default=PORT)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    files = build()
    if args.check:
        differences = [
            name
            for name, body in files.items()
            if not (args.out / name).is_file() or (args.out / name).read_bytes() != body
        ]
        print(f"{len(files)} content files written from their semantics; {len(differences)} differ")
        for name in differences:
            print(f"  differs: {name}")
        return 1 if differences else 0
    for name, body in files.items():
        target = args.out / name
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(body)
        print(f"wrote {name} ({len(body)} B)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
