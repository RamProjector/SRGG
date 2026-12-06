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
