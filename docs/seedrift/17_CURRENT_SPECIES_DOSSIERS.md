# Current Species Dossiers — Runtime Script Evidence

**Status:** Preliminary source-grounded dossiers; physiology and ecosystem integration remain incomplete.

## 1. Bloomfields Grazer

### Identity
- Discovery ID: bloomfields_grazer.
- Display name: Bloomfields grazer.
- Script: scripts/creatures/grazer.gd.
- Base type: CharacterBody3D.
- Spawn metadata: habitat “Open flats”; risk “Peaceful unless crowded”; sample item organic_unit.

### Verified source behavior
- Starts in forage state.
- Stores a home position and current target.
- Moves at configured walk_speed (default 1.2).
- Changes to alert inside alert_range (default 6.0) and flee inside flee_range (default 3.0).
- Flee speed defaults to 4.2.
- Chooses random horizontal targets within roughly four units of its home point after reaching a target or timing out.
- Exposes deter() to force flee state.

### Missing biological specification
No diet, actual forage-resource consumption, digestion, metabolism, respiration, reproduction, life stages, sensory anatomy, disease, social behavior, population growth, or predator interaction is established by this script. “Forage” is currently a movement state, not proof of feeding.

### Design requirements
Define its primary food source, grazing selectivity, energy allocation, daily activity relative to the Kharon pulse, habitat envelope, anti-predator response, reproduction, juvenile stage, and impact on producer biomass. The player-facing Glide Weave relationship is in the world bible and must be preserved.

### Status
AI movement behavior: IMPLEMENTED-UNVERIFIED. Full biological dossier: PARTIAL/PROPOSED.

## 2. Lumen Moth

### Identity
- Discovery ID: lumen_moth.
- Script: scripts/creatures/lumen_moth.gd.
- Base type: Node3D, not CharacterBody3D.
- Spawn metadata: habitat “Night air”; risk “Harmless, skittish pollinator”; sample item lumen_dust.
- World-bible role: nocturnal; light-sensing association with Lumen Sense.

### Verified source behavior
- Orbits a configured center path, defaulting to ../FieldBeacon.
- Uses orbit radius 2.2, orbit height 1.8, orbit speed 0.8 by default.
- Updates position and wing scale in _process.
- Builds procedural antennae, wings, and emissive materials/lights.
- The ecosystem script gates moth selection on night and non-storm conditions.

### Important limitation
The current script implements a beacon orbit, not free navigation, flower selection, pollination transfer, mating, or population ecology. “Pollinator” is a design label in comments/scan metadata; the ecological mechanism is not implemented by this script. The dynamic spawn path attaches a scannable child but no CharacterBody3D movement body.

### Design requirements
Specify what it pollinates, how pollen/propagules are transported, whether it consumes nectar/chemical exudates, what sensory cues it follows, why it is nocturnal relative to the four-minute pulse, and how light signaling affects predation risk.

### Status
Orbit and visual animation: IMPLEMENTED-UNVERIFIED. Pollination ecology and full organism dossier: PARTIAL/PROPOSED.

## 3. Rift Stalker

### Identity
- Discovery ID: rift_stalker.
- Display name: Rift Stalker.
- Script: scripts/creatures/predator.gd.
- Base type: CharacterBody3D.
- Spawn metadata: habitat “Relay Scar edge”; risk “Predatory — keeps its distance”; sample item predator_core.

### Verified source behavior
- State machine: patrol → investigate → hunt → attack → retreat.
- Patrol speed defaults to 1.7; hunt speed 5.6.
- Detection range defaults to 15.0; attack range 2.1.
- Player movement speed changes the effective detection radius.
- WeatherController can reduce the noise multiplier.
- Attack cooldown defaults to 1.4 seconds; damage defaults to 12.
- deter() sends it into retreat.
- Script comments and implementation describe non-lethal pressure: the player faints at zero health rather than being killed.

### Important limitation
The inspected script targets the player, not the Grazer or another fauna species. It does not establish a functioning predator-prey food-web interaction. Its “predator” role currently serves player-threat gameplay.

### Design requirements
Define natural prey, hunting strategy, energy needs, territory, sensory systems, hunting success/failure, carcass/decomposition pathway, reproduction, and how it avoids exhausting prey populations. Preserve the non-lethal player pressure design unless explicitly changed.

### Status
Player-directed threat AI: IMPLEMENTED-UNVERIFIED. Natural predation and ecological integration: PARTIAL/PROPOSED.

## 4. Cross-species consistency gaps
- No full anatomy or physiology dossiers are present for these three organisms.
- The grazer's “forage” state does not consume a resource.
- The moth's pollinator label has no implemented pollen-transfer system in its script.
- The Rift Stalker does not hunt the grazer in the inspected script.
- The ecosystem director's random spawn/despawn is not a persistent population model.
- Species responses to Kharon's pulse need explicit design; do not import solar day/night assumptions.

## 5. Required next validation
Inspect active scene/autoload wiring, run the current Godot 4.3 test workflows, verify scan/sample IDs and save behavior, and test behavior across the world seam. This dossier is source-grounded, not a passing runtime test report.
