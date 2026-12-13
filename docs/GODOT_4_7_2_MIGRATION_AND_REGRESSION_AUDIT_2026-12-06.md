# Godot 4.7.2 engine migration and ecology regression audit — 2026-12-06

## Decision and version policy

The Seedrift project baseline is Godot **4.7.2-stable**, the latest stable maintenance release in the 4.7 series available on 2026-12-06. The project feature declaration is `4.7`; all CI jobs that install Godot and the standalone art-pipeline validator must use the same exact patch, `4.7.2`.

The project remains on the **GL Compatibility** renderer. This migration does not opt into Mobile or Forward+, HDR, new rendering features, Jolt, or any platform-specific capability. The low-end hardware target and adaptive frame-rate policy remain unchanged.

Official references:
- Godot 4.7.2 release: https://godotengine.org/article/maintenance-release-godot-4-7-2/
- Godot 4.7 migration guide: https://docs.godotengine.org/en/4.7/tutorials/migrating/upgrading_to_godot_4.7.html
- Godot release archive: https://godotengine.org/download/archive/

## Changes made on the existing PR #97 branch

- `project.godot` now declares `PackedStringArray("4.7", "GL Compatibility")`.
- GitHub Actions setup steps use `chickensoft-games/setup-godot@v2` with `version: 4.7.2`.
- The art-pipeline validator downloads and invokes the official `4.7.2-stable` Linux binary.
- The project setup guide, agent instructions, workflow guide, README and master plan now name the same baseline.
- The art-pipeline pull-request path filter includes the project configuration and its own workflow file so engine/configuration changes do not silently skip that validation.
- No save schema, gameplay simulation, world-generation version, renderer setting, input mapping, physics setting or asset resource was intentionally changed by the engine-version bump.

## Godot 4.7 compatibility review gates

The 4.7 migration guide identifies several areas worth checking when moving an established 4.x project. These are review targets, not claims that Seedrift currently uses every affected API.

| Area | 4.7 consideration | Seedrift validation |
|---|---|---|
| Animation blend spaces | BlendSpace1D/2D use explicit sync modes rather than the former boolean sync behavior | Inspect any blend-space resources and rendered animation transitions; preserve timing/transition semantics |
| RichTextLabel images | Image update width/height unit enums replace older percentage enum/parameter forms | Search for custom image insertion/update calls and compile any affected UI |
| Input devices | Keyboard and mouse device IDs use dedicated constants instead of assuming device 0 | Preserve semantic InputMap behavior; inspect code that filters raw InputEvent.device |
| GDScript overrides | Inherited methods with typed return values require compatible explicit returns | Treat parser/warnings-as-errors output as a hard gate |
| Audio area overrides | AudioStreamPlayer default area mask changes; explicit masks may be needed for Area bus overrides | Verify only if area-based audio bus overrides are used |
| Rendering | LinearToSRGB behavior changes are documented for Mobile/Forward+ | Keep GL Compatibility selected; capture the actual renderer output |
| Jolt/soft bodies | Some physics behavior changes are specific to Jolt and SoftBody3D | Do not enable Jolt or add SoftBody3D as part of this migration |

The project should not opportunistically adopt new 4.7 features during this migration. Keep any compatibility repair isolated and regression-tested.

## Ecology regression coverage added

A focused `tests/resource_pollination_test.gd` now exercises the existing implementation:

- Active authored resource registration in regional flora counts.
- Bounded nectar withdrawal, empty-reserve behavior and no negative local stock.
- Finite grazing charges, depletion and rejection of subsequent grazing.
- Depletion removes one regional flora registration.
- Repeated restoration does not duplicate active registration.
- Regrowth restores the configured charge/nectar stores and re-registers the same resource once.
- A first same-species flower visit loads pollen; a subsequent same-species visit deposits the current seed-bank abstraction.
- Pollination cooldown prevents an immediate duplicate deposit.
- Switching species loads a new pollen identity before a later visit deposits that species' seed-bank amount.
- Pollen species and cooldown survive moth persistence restoration.

The regression is wired into the PR-triggered terrain/ecology workflow. This improves coverage of local resource state and the current moth pollen abstraction, but it does **not** prove physical pollination, flower-level fertilization, seed viability/age, cross-scale nectar reconciliation, or event-ID replay safety. Those remain explicit architecture gaps from the plant-resource audit.

## Validation status

The migration is **in progress**, not yet certified.

- Static configuration and workflow updates are committed on PR #97.
- The art-pipeline validation workflow completed successfully on an earlier migration head; it must be rechecked after the final workflow/test changes.
- The Godot import/parser check, full playable-slice suite, dedicated ecology suites, rendered Compatibility captures and Linux export must pass on the final migration head.
- No local Godot 4.7.2 executable was run in this chat.
- No representative low-end hardware benchmark was run. CI headless timing is not a hardware performance verdict.

A green import alone is insufficient. The migration is complete only after the exact final commit passes the automated, visual, art-pipeline and export gates.

## Compatibility issues found and repaired during the 4.7.2 regression pass

The first 4.7.2 import exposed strict GDScript typing and indentation issues in regional simulation and creature-scheduler code. The regression run then surfaced integration defects that were not caused by the engine release itself but became visible under the updated validation path:

- Collision RIDs are now requested only from CollisionObject3D actors; non-collision creature nodes no longer receive an invalid RID call.
- Regional snapshot probes tolerate detached test instances. Planetary-world and autoload lookup now checks scene-tree membership before querying the root.
- Grazer and moth resource searches fall back to live resource nodes when the spatial query has not yet returned a candidate.
- Atmospheric spore coupling now sums the per-species fungal-biomass dictionary instead of attempting to cast the dictionary itself to a scalar.
- World-definition validation accepts an exactly integral, safely representable JSON-decoded floating-point seed. This preserves valid save round trips without accepting fractional or unsafe seed values.
- Dynamic actors from a previous restore are removed synchronously before a repeated snapshot restore respawns them, avoiding stale collision occupancy.
- Audio occlusion checks validate pooled player references before casting, preventing stale freed voice references from causing script errors.
- Offspring placement now enforces species-specific minimum distance from both parents, rather than only checking other nearby actors.
- Persistence restoration for detached creature test instances uses local position as a safe fallback; creature region lookups avoid absolute-root access when outside the scene tree.
- Grazer facing updates now skip zero-horizontal-direction look-at calls.

Regression fixtures were corrected to use valid coordinate region keys and to model tracked versus aggregate dormant overflow explicitly. The fungal germination fixture was moved away from the adjacent region used by the spore-dispersal test, so its stock assertion is independent of the preceding dispersal event. These fixture changes preserve the runtime validation rules rather than weakening snapshot validation.

## Validation checkpoint before final cleanup

Complete 4.7.2 validation passed on commit aa9090bde6d0ad283ac467cbbc0c38f886051bca:

- Godot 4.7.2 project import and global class cache.
- Full playable-slice regression suite.
- Organism genome and inheritance regression.
- Organism life-history regression.
- Finite resource and pollination regression.
- Regional fungal ecology regression.
- Terrain grounding and environment-prop surface alignment regression.
- Rendered GL Compatibility captures for startup, planetary wrap and movement, with artifact upload.
- Art-pipeline shader/VFX/LOD validation.
- Linux export and build artifact upload.

## Final validation on the latest PR head

Final full regression and rendered review passed on commit fd0b8427791dda7447a72fb5b879c26569f2aa52 (PR #97):

- Godot 4.7.2 installation, version verification, project import and global class-cache generation passed.
- Full playable-slice regression passed.
- Organism genome/inheritance, organism life-history, resource/pollination and regional fungal ecology suites passed.
- Terrain grounding and environment-prop surface alignment passed.
- GL Compatibility startup, planetary-wrap and movement captures completed; visual-review artifacts uploaded successfully.
- No GDScript SCRIPT ERROR or Parse Error was found by the workflow's log gate.

The Linux export/build workflow and art-pipeline validation also passed on commit 06eca334b5d359123c1943852cab6d37a38cb43b, which contains the same runtime source as the final head; subsequent commits changed only regression fixtures, cleanup and documentation.

Remaining diagnostics are explicitly not treated as clean: the final full suite reported 31 ObjectDB instances and three resources still in use at exit; the standalone genome, life-history, resource/pollination and fungal test processes each reported 34 ObjectDB instances; terrain review reported 45. Save-recovery tests intentionally emit JSON parse errors while testing corrupt-file fallback, and the Xvfb driver warns that V-Sync mode cannot be changed. These do not fail the current validation gates, but the leak counts remain diagnostic debt and should not be suppressed or represented as resolved.

No representative low-end hardware benchmark has been run. A successful headless export or llvmpipe capture does not establish the adaptive FPS or physics budgets on target hardware.
