# Modern Dynamics for Horizon

A native Horizon port of **Modern Dynamics 0.9.6** (`Technici4n/Modern-Dynamics`,
**LGPL-3.0-only**): the **item pipe** and the **fluid pipe** with their
**extractor**, **attractor**, **filter**, **inhibitor** and **wrench** tools, the five
**energy cables** (LV/MV/HV/EV/superconductor) and the **machine extender**. An
extractor pulls the resource out of the container on its side; an attractor
pulls it out of the network into the container on its side; a filter on a side
gates what enters that side's inventory by its saved list (whitelist or
blacklist), an inhibitor demotes the paths through its side, and the wrench
toggles a side's connection or takes an attachment off (a wrench in the off
hand changes a placement). The item pipe
moves 4 items per operation, every 40 ticks; the fluid pipe moves up to 20 mB
per tick, banking an unused allowance so a cauldron's whole level can be taken;
an energy cable keeps a buffer per cable and its network feeds the machines
beside it; the machine extender answers the capability of the block under its
column on its own sides.

**LOCAL-ONLY** until the maintainer approves publishing (ARCHITECTURE.md §8);
a published port travels under LGPL-3.0 with its complete corresponding source
(this repository).

- Format: one flat **SDK package** (`horizon-mod.toml` + `Cargo.toml` + `src/` +
  `assets/` + `data/`), mod API **0.2**, built by `cargo horizon-mod`.
- Pin: SDK nightly `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`, mixins
  `e59da9094f0c2fdda6c627fe9eff22dec6a906f0`, game 26.3.
- Class/tier: `content` / `machines`; approach per `horizon/docs/modpacks.md`
  (block entity + its own tick + resource transfer, not a data-only carry).
- Behaviour, gaps and verification: [notes.md](notes.md); upstream analysis:
  [FINDINGS.md](FINDINGS.md); **art provenance: [PROVENANCE.md](PROVENANCE.md)**
  (the upstream art is CC-BY-NC-SA-4.0 and is *not* carried: the textures are
  drawn, the data files are rewritten, and the checker asserts 0 jar matches).

## Layout

```text
horizon-mod.toml                   The only manifest and the only identity
Cargo.toml                         One crate; horizon-mod-api from .horizon/sdk/
src/lib.rs                         The one impl Hooks: each pipe's/cable's parts and the extender's
src/runtime.rs                     Pure pipe and energy logic and its tests (no game access)
assets/moderndynamics/             The port's own art (drawn) and its blockstates, models, lang, items
data/moderndynamics/               The port's own data: blocks, creative tab, recipes, loot tables
tools/gen_textures.py              Draws every texture (deterministic, `--check`)
tools/assemble_content.py          Writes the models, the loot tables and the recipes (own bytes)
tools/check_provenance.py          Proves 0 packaged files match a jar entry; writes PROVENANCE.md
tools/recipe_check.py              Crafts every carried recipe in game, with a wrong-grid control
tools/e2e.sh                       Fail-capable in-game pipe scenario (needs a launcher-built game)
moderndynamics.hmod                The delivered package (port root, never target/)
LICENSE, LICENSE-NOTICE.md         Inside the package
```

## Build and verify

The slice pipeline is GitHub-hosted (Tier G primary): the workflow on
`test/github-actions-moderndynamics` runs fmt, tests, clippy, the package build
twice (byte-identical), `cargo horizon-mod check`/`fits` and the in-game e2e,
and `ports/tools/gh-slice.sh mirror` deploys the verified package. The host runs
no cargo (a hosted-only rule); see `ports/_shared/github-actions-pipeline.md`.
