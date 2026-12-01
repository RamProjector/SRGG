# Seedrift regional atmosphere — implementation contract

## Scope

The regional atmosphere is a deterministic, compact gameplay simulation for the current Godot 4.3 GL Compatibility project. It is not a full computational-fluid-dynamics solver and does not claim planet-wide weather prediction.

The autoload `AtmosphereController` owns atmospheric state. It uses the existing planetary sampler and regional simulation rather than creating a second planet-generation authority.

## State model

Each lazily initialized region stores:
- Gas mixing ratios for nitrogen, oxygen, carbon dioxide, methane, ammonia, hydrogen sulfide, sulfur dioxide, water vapor, and spores.
- A deterministic horizontal wind vector.
- Temperature, reference pressure, biome identity, and last update time.

Initial gas composition is seeded by the planetary world definition and region key. The sampler contributes biome, temperature, and tectonic-volcanism signals. Biome profiles provide bounded compositional offsets. The existing weather controller strengthens regional wind during storms.

The transport step applies bounded neighbor diffusion and first-order upwind advection along the dominant wind axis. The regional ecology aggregate contributes small biomass-linked oxygen/carbon fluxes and fungal-spore fluxes. Simplified oxidation and deposition terms prevent methane and sulfur compounds from accumulating without limit. These are authored gameplay rates, not measured atmospheric reaction constants.

## Sampling and gameplay

`sample_at(position)` returns local gas ratios, oxygen fraction, oxygen partial pressure, pressure adjusted by a simple altitude scale height, temperature, wind, toxicity index, breathability, and a hazard level.

The player samples the atmosphere at a one-second cadence and receives a warning when crossing between breathable and hazardous atmospheric states. The query API is also available to future equipment, creature, plant, cave, and hazard systems. This first integration does not invent a player health or oxygen-tank subsystem.

Local emitters can be registered through `set_local_source` and removed through `remove_local_source`. Each emitter has a stable caller-provided ID, position, radius, per-species emission rates, and optional lifetime. The bounded registry is suitable for vents, fires, organism colonies, and leaks; source owners must explicitly register and remove their emitters.

## Persistence

Atmosphere state is included in the existing world save snapshot and validated before restore. Region wind vectors and emitter positions are converted to JSON-safe numeric arrays. The atmosphere snapshot has its own schema version and bounded region/source counts. Older saves without an atmosphere field remain valid and regenerate the atmosphere deterministically.

## Performance controls

- Fixed two-second simulation steps with at most two catch-up steps per frame.
- Lazy region creation around the player's current region.
- A hard cap of 96 retained regional states and 128 local emitters.
- Compact scalar gas dictionaries; no gas particles or full 3D voxel volume.
- Deterministic baseline regeneration; only evolved regional deviations and explicit local emitters need persistence.

## Known boundaries — not represented as complete

This implementation is a regional 2D transport approximation. It does not yet resolve multiple vertical atmospheric layers, pressure-gradient-driven circulation, Coriolis forces, terrain-channelled flow, cloud microphysics, rainout/deposition coupling to soil, full photochemistry, combustion chemistry, or a physically calibrated equation of state. The altitude pressure curve is a simple scale-height approximation. Local emitters provide the integration contract, but existing vent/fire/organism scene systems are not yet automatically wired as source owners. The player currently receives warnings rather than simulated hypoxia damage, suit consumption, or medical treatment.

Do not describe this as a complete planetary climate model. Expand these boundaries only when the corresponding gameplay systems and validation evidence exist.
