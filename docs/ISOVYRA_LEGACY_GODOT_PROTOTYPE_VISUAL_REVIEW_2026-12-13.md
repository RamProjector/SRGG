# ISOVYRA — Legacy Godot Prototype Visual Review

**Review date:** 2026-12-13  
**Scope:** Existing Godot planetary-exploration prototype only. This is not a review of the scientific website or Rust physics core.

## Capture result

The ISOVYRA visual-review workflow completed and saved three 1280×720 captures:
- startup;
- planetary wrap;
- movement.

The report identifies the project as ISOVYRA. The project title and top-left HUD label were updated from the former Seedrift branding.

## Findings — not accepted as the scientific interface

The screenshots still show a game-oriented HUD:
- a “FIELD STUDY” task to scan a Bloomfields grazer;
- a “WEAVE LOADOUT” with locked abilities and numbered toggles;
- rank, biome-count and charted-progress indicators;
- a specimen/creature card;
- crowded top-edge controls and a right-side mode/clear-control collision.

These elements are legacy prototype mechanics, not measured physical observables. The scene is a stylized exploration environment, not a physically validated planet or an emergent biosphere. The visual capture workflow passing only proves that the scene can be rendered and photographed; it does **not** establish scientific validity or UI acceptance.

The compatibility-renderer log still reports that V-Sync cannot be changed under the CI graphics driver. The latest visual-review run (`49096197967`) no longer reports the prior ObjectDB leak warning after the runner explicitly removes and frees the main scene and waits two frames.

## Required direction

Keep the Godot prototype clearly separated from the scientific workbench until it is rebuilt around real model outputs. A scientific inspection interface should prioritize:
- selected physical system and state identity;
- coordinate frame and simulation time;
- model/equation version and parameter provenance;
- solver and numerical tolerances;
- conservation residuals and error estimates;
- uncertainty intervals and validity-domain warnings;
- measured or derived observables with source references.

Do not replace game progression labels with fabricated scientific values. If a quantity is not computed by a validated model, label it unavailable or omit it.

## Acceptance status

- Visual capture: passed.
- Project branding: updated.
- Scientific-interface acceptance: **not passed**.
- Physical simulation validation: **not applicable; the prototype is not a validated universe simulator**.
- ObjectDB cleanup: latest visual-review run clean; monitor future runs.
