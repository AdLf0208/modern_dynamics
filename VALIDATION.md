# Modern Dynamics for Horizon — validation (package 0.2.21)

The ladder as run for 0.2.21, with the evidence file each step wrote. The slice
pipeline is **GitHub-hosted** (Tier G primary), routed by availability: the
acceptance run is **51347415688** and the family inversion **51350983071**, both on
`test/github-actions-moderndynamics` on GitHub-hosted `ubuntu-24.04`
(`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`). The logs
were mirrored into
[`../_shared/evidence/github-actions-probes/moderndynamics/run-51347415688/`](../_shared/evidence/github-actions-probes/moderndynamics/run-51347415688/)
(and `…/run-51350983071/`).

Pin: **Horizon `c666da0ce8ba97d5542e9d321d40f9df10455e29`** + mixins
`4b21053b491513f3991272cca1898e39889de06c`, game 26.3. Delivered artifact:
**`moderndynamics.hmod` — 145,920 B, sha256
`3384aec4f08004773e42435758ab5b04cca04236517277d4f66b9832f87524fe`, 146 entries, no `Cargo.lock`.**

| Step | Command | Result | Evidence |
|---|---|---|---|
| runtime RED | `cargo test` (run 51042219043) | EXIT:101, 21 errors, the new rules' missing symbols | that run's `unit.log` |
| formatting | `cargo fmt --check` | EXIT:0 | `fmt.log` |
| unit tests | `cargo test` | 54 passed, 0 failed, EXIT:0 | `unit.log` |
| lints | `cargo clippy --all-targets -- -D warnings` | EXIT:0, 0 warnings | `clippy.log` |
| package, build A/B | `cargo horizon-mod build` twice | 145,920 B, `BUILD_CMP=identical` | `package-build.log`, `package-manifest.txt` |
| registry check | `cargo horizon-mod check` | `moderndynamics 0.2.21 (native-mod, format native-1/c666da0…/4b21053…, for 26.3)`, EXIT 0 | `package-check.log` |
| fits | `cargo horizon-mod fits --build c666da0…` | `c666da0  made for`, EXIT 0 | `package-fits.log` |
| in-game | `tools/e2e.sh` (default) | `PASS` + `EXIT:0` | `e2e-human.log` |
| selftest, generic | `SELFTEST=1` | `FAIL: SELFTEST: the machine gained 200 FE …` + `EXIT:1` | `e2e-selftest.log` |
| selftest, family | `SELFTEST=similar` (run 51350983071) | `FAIL: SELFTEST: the similar filter passed the plain stone …` + `EXIT:1` | that run's `e2e-selftest-1.log` |
| screenshots | `Require screenshots for in-game e2e (default leg)` | `SHOT_GATE=PASS … frames=16` | `shot-gate.txt` |

Intermediate runs, recorded honestly and not the TDD red: at the retired pin 51039870021,
51041072064 and 51230907980 failed `cargo fmt --check` only, and 51231545129 was green; after
the c666da0 re-cut 51341307578 failed to compile on the pin's breaking surface (five errors:
`ModEnergyBuffer.facing`, `ScreenSlot`, the six-argument `block_capability` provider closure),
51344221043 failed `cargo fmt --check` only, and 51345158372 was cancelled by the next push.
Final gates: `check-slice.py moderndynamics --strict --shots`,
`check-e2e-logs.py moderndynamics --strict --shots`,
`check-skills.py --notes ports/moderndynamics --strict`, `check-skills.py --vision`,
`check-skills.py --ci` and `verify-sdk-package.py moderndynamics` all exit 0.
