# Current Organism and Biological-Asset Catalog

**Status:** Source-tree inventory; implementation claims are not runtime-validated by this document.  
**Inspection date:** 2026-11-12.

## 1. Confirmed organism scripts in the inspected source tree

| Organism | Script | Current observed behavior | Implementation status |
|---|---|---|---|
| Bloomfields grazer | scripts/creatures/grazer.gd | Forage-like wandering around a home point; alerts and flees from nearby player | IMPLEMENTED-UNVERIFIED |
| Lumen moth | scripts/creatures/lumen_moth.gd | Orbits a configured center (default FieldBeacon); wing phase and procedural emissive details | IMPLEMENTED-UNVERIFIED |
| Rift Stalker | scripts/creatures/predator.gd | Patrol/investigate/hunt/attack/retreat state machine; detects player movement/noise; attacks player non-lethally through take_damage | IMPLEMENTED-UNVERIFIED |

These are the only dedicated creature scripts in the inspected creature directory. Do not infer that every registry fauna label has a runtime species.

## 2. Dynamic ecosystem behavior observed in source

scripts/systems/ecosystem.gd:
- population_cap defaults to 14;
- spawn_interval defaults to 6 seconds;
- candidate spawn distance is 16–30 world units from the player;
- despawn_distance defaults to 55;
- tier bands default to 7, 13, and 19 units from the nearest beacon;
- Rift Stalker may be selected at tier 2+ on a random roll below 0.35;
- grazer is selected on a roll below 0.75;
- the remaining branch selects a moth only at night and outside storms; otherwise it falls back to a grazer;
- dynamic creatures receive a ScanTarget StaticBody3D on collision layer 4;
- the spawned moth is a Node3D and orbits the FieldBeacon rather than using a CharacterBody3D locomotion controller.

These are code defaults, not balanced ecological parameters. The script uses random runtime selection and does not yet establish deterministic regional population ecology. The despawn distance uses ordinary Vector3 distance in the inspected code, while nearest-beacon tier calculation can use the world's wrapped-distance helper. Verify seam behavior before describing this as fully seam-aware population management.

## 3. Registry-only fauna labels

The biome registry lists these additional fauna concepts:
- Sporeback grazer
- Signal scavenger
- Relay mite
- Ridge grazer
- Thermal moth
- Canopy grazer
- Ember grazer
- Cinder moth
- Dune crawler
- Saltwing moth
- Frost grazer
- Aurora moth
- Tide grazer
- Glow skimmer
- Shelf crawler
- Pressure ray
- Root grazer
- Cave moth
- Crystal crawler
- Prism moth

No dedicated creature script for these labels was found in the inspected creature script inventory. Treat them as metadata/concept roster entries, not implemented species.

## 4. Flora and fungal registry labels

The registry lists:
- Bloomfields: veil reeds, seedgrass.
- Fungal Wetland: giant fungi, glow reeds.
- Relay Scar: iron lichen, wire vine.
- Twilight Ridge: wind roots, ridge crystal.
- Crystal Canopy: lumen crystal, root arches.
- Ember Mire: thermal fungus, ash reeds.
- Saltwind Dunes: salt crystal, drought reed.
- Aurora Tundra: frost reed, charged crystal.
- Tidewater Expanse: tidal reeds, luminous algae.
- Deepsea Shelf: deep kelp, blue crystal.
- Hollowroot Caverns: hollow roots, spore caps.
- Crystal Grotto: prism crystal, cave fungus.

The asset catalog includes a Veil Reed image asset and several fauna/structure/resource concept images. Environment props are procedurally assembled. These labels/assets do not establish complete plant or fungal physiology, reproductive cycles, or population models.

## 5. Resource/discovery identifiers observed
Dynamic ecosystem code assigns:
- Bloomfields grazer → discovery ID bloomfields_grazer; sample item organic_unit.
- Rift Stalker → discovery ID rift_stalker; sample item predator_core.
- Lumen moth → discovery ID lumen_moth; sample item lumen_dust.

Level content also documents spore_cluster and signal_shard resources. Confirm active scene wiring and current sample analysis before claiming every source is collectable in all contexts.

## 6. Catalog policy
Maintain separate columns for concept, registry metadata, visual asset, data definition, runtime entity, scan/sample flow, save/persistence, ecology interaction, and test coverage. A species is not “implemented” simply because it appears in a biome roster.
