# Seedrift regional atmosphere — implementation contract

## Scope

The regional atmosphere is a deterministic, compact gameplay simulation for the current Godot 4.3 GL Compatibility project. It is not a full computational-fluid-dynamics solver and does not claim planet-wide weather prediction.

The autoload `AtmosphereController` owns atmospheric state. It uses the existing planetary sampler and regional simulation rather than creating a second planet-generation authority.

## State model

Each lazily initialized region stores:
- Gas mixing ratios for nitrogen, oxygen, carbon dioxide, methane, ammonia, hydrogen sulfide, sulfur dioxide, water vapor, and spores in a surface layer plus two coarser boundary/upper layers.
- A deterministic horizontal wind vector.
- Temperature, reference pressure, biome identity, and last update time.
- Relative humidity, cloud fraction, cloud-water storage, and pending precipitation awaiting regional hydrology consumption.

Initial gas composition is seeded by the planetary world definition and region key. The sampler contributes biome, temperature, and tectonic-volcanism signals. Biome profiles provide bounded compositional offsets. The existing weather controller strengthens regional wind during storms. Surface pressure is initialized from sampled terrain elevation using a bounded scale-height approximation. Neighboring pressure differences and a small thermal-gradient term influence horizontal wind; a bounded four-sample terrain gradient then biases flow toward contour-following motion while retaining a reduced cross-slope component. Terrain samples use the world's wrap function so the wind field does not acquire a false discontinuity at the planetary seam.

The transport step applies bounded neighbor diffusion and first-order upwind advection along the dominant wind axis. A temperature/pressure saturation estimate condenses excess water vapor into regional cloud water and evaporates it when humidity falls; rain, storm, and spore-fog states release a bounded share as precipitation. Precipitation is accumulated per region until the round-robin hydrology scheduler next advances that region, then converted over the region's elapsed simulation interval and applied through the existing soil, snow, surface-water, groundwater, and runoff ledger. If a region's pending amount exceeds the hydrology rate ceiling for that step, the unconsumed remainder stays pending for its next update instead of being discarded. This prevents short cloud-rain events from being lost between atmospheric and ecological update cadences. The regional ecology aggregate contributes small biomass-linked oxygen/carbon fluxes and fungal-spore fluxes. Simplified oxidation and deposition terms prevent methane and sulfur compounds from accumulating without limit. These are authored gameplay rates, not measured atmospheric reaction constants.

## Sampling and gameplay

`sample_at(position)` selects/interpolates the surface, boundary, and upper gas profiles by altitude, then returns gas ratios, oxygen fraction, oxygen partial pressure, pressure adjusted by a simple altitude scale height, lapse-rate-adjusted temperature, layer identity, wind, relative humidity, cloud fraction, cloud-water storage, toxicity index, breathability, and a hazard level.

The player samples the atmosphere at a one-second cadence and receives a warning when crossing between breathable and hazardous atmospheric states. The environmental hazard field also samples atmospheric exposure at up to 2 Hz (or after the player moves 2 m) and adds a bounded rate to the existing non-lethal hazard meter. A beacon suppresses both biome and atmospheric accumulation. Equipment counters are hazard-specific: the spore filter reduces spore-dominant exposure, the toxin scrubber reduces non-spore toxic gases, and the pressure shell reduces low-partial-pressure exposure. The thermal weave is available for the separate biome heat/cold hazard tier. None of these counters neutralizes unrelated hazard channels. Finite oxygen-canister consumption and a toxin scrubber for non-spore gases are implemented; direct hypoxia damage, broad-spectrum filtration beyond the defined hazard channels, and medical treatment are not implemented. The query API remains available to creature, plant, cave, and other environment systems.

Local emitters can be registered through `set_local_source` and removed through `remove_local_source`. Each emitter has a stable caller-provided ID, position, radius, per-species emission rates, and optional lifetime. The bounded registry supports vents, fires, organism colonies, and leaks. Fungal-colony nodes now publish short-leased local spore and carbon-dioxide emissions from their live biomass and position, refresh the lease while active, and remove the source on tree exit. Active sources inject bounded flux into their containing regional gas field; the resulting concentration is then transported by the normal wind-advection and neighbor-diffusion step, while near-field sampling preserves a local plume gradient. Volcanic regions receive seeded background sulfur-dioxide/carbon-dioxide offsets and localized, persistent tectonic-vent emitters derived from the sampler's volcanism field. These vents publish sulfur dioxide, carbon dioxide, and water vapor through the same bounded local-source registry, so near-field exposure and regional wind transport both apply. Vent sources are synchronized with retained regional state and removed when their region is pruned. Dedicated authored vent scene nodes and fire/leak owners are not yet connected.

## Persistence

Atmosphere state is included in the existing world save snapshot and validated before restore. Region wind vectors and emitter positions are converted to JSON-safe numeric arrays. The atmosphere snapshot has its own schema version and bounded region/source counts. Older saves without an atmosphere field remain valid and regenerate the atmosphere deterministically.

## Performance controls

- Fixed two-second simulation steps with at most two catch-up steps per frame.
- Lazy region creation around the player's current region.
- A hard cap of 96 retained regional states and 128 local emitters.
- Compact scalar gas dictionaries; no gas particles or full 3D voxel volume.
- Deterministic baseline regeneration; only evolved regional deviations and explicit local emitters need persistence.

## Known boundaries — not represented as complete

This implementation is a regional 2D transport approximation. Its cloud process is a simplified humidity-threshold condensation/evaporation and precipitation reservoir, not cloud-droplet microphysics. Its three altitude bands and local pressure/thermal wind forcing are coarse gameplay approximations, not resolved vertical columns or global circulation. It does not yet resolve Coriolis forces, valley and ridge fluid dynamics, cloud-droplet microphysics, spatially resolved precipitation fronts, full photochemistry, combustion chemistry, or a physically calibrated equation of state. The altitude pressure curve is a simple scale-height approximation. Fungal colonies are wired as local emitters. Authored atmospheric emitter owners now lease vent, leak, and combustion emissions into the local and regional gas fields; the expedition scene includes sulfur-vent, methane-leak, and combustion-flare examples. The player receives warnings, canisters provide a finite oxygen reserve against hypoxia, low oxygen directly reduces movement speed when no canister supply is active, and independent toxicity/hypoxia channels contribute to the hazard meter. Hazard collapse now returns the player to the last registered beacon and removes carried biological/geological samples while preserving oxygen canisters and progression. Field-beacon crafting and a finite, regrowing field oxygen cache are implemented; the cache only loses a charge after inventory accepts the sample. The HUD exposes a click- and number-key-operated splice loadout, and save restoration filters unknown/duplicate splices and enforces capacity. Direct health damage, broader suit-pressure simulation, medical treatment, and authored source-specific fire suppression/repair interactions remain unimplemented.

Do not describe this as a complete planetary climate model. Expand these boundaries only when the corresponding gameplay systems and validation evidence exist.


## Acoustic stimuli and fauna response

The creature simulation manager now accepts normalized world-space sound events from player movement and processes them against its event-driven creature cache with a strict per-frame check budget and a bounded pending-event queue. Sound strength attenuates quadratically with wrapped-world distance; the acoustic path is intentionally separate from AudioDirector playback and does not require a raycast per creature. Grazers react to sufficiently strong nearby movement noise by entering alert or flee behavior. This is a gameplay stimulus approximation, not full wave propagation: material absorption, diffraction, wind-dependent propagation, reverberation-to-AI coupling, and occlusion-aware hearing are not yet modeled. Scheduler diagnostics expose pending events, per-frame checks, and delivered stimuli.


### Acoustic obstruction-aware fauna hearing

Fauna sound stimuli now pass through a separate bounded hearing queue after distance attenuation. The scheduler performs a capped number of physics obstruction probes per frame, uses the wrapped-world source image, excludes the hearing creature from its own query, and attenuates blocked stimuli before delivering them. Pending hearing candidates are capped and stale/freed creature references are discarded. Scheduler diagnostics expose pending candidates, per-frame obstruction rays, blocked deliveries, and successful deliveries. This is a coarse line-of-sight obstruction model: material-specific absorption, diffraction, frequency bands, wind refraction, and reverberant propagation remain future work. No runtime validation is implied by this source change.


Fauna vocalizations now enter the same ecological sound-stimulus pipeline as player movement and impacts. Grazer alert calls create a moderate-radius stimulus; flee calls create a stronger, longer-range stimulus. The emitting grazer is excluded from its own event, while nearby listeners receive distance- and obstruction-attenuated stimuli through the bounded hearing queue. This establishes basic call-and-response propagation between fauna, but does not yet model species-specific vocabularies, frequency bands, call masking, or group coordination.


Acoustic obstruction now supports per-collider material absorption. Collision owners may set `acoustic_absorption` metadata to a finite value from 0 (transparent) to 1 (fully absorbing); the hearing pipeline converts this to sound transmission for the first obstructing surface. Geometry without authored metadata uses a conservative generic absorption default. Predator growls now also enter the ecological hearing queue as high-intensity, long-range stimuli, allowing grazers and other compatible listeners to react to predator presence even without direct line of sight. This remains a single-probe, first-surface approximation rather than frequency-resolved multi-bounce acoustics.


Lumen moths now participate in acoustic stimuli as listeners. Sufficiently strong nearby sounds temporarily displace their normal beacon orbit along a wrapped-world avoidance vector, and the remaining avoidance time/direction are included in moth persistence so save/load does not abruptly reset the response. This is a short-lived flight displacement rather than a full sensory/flight-state machine.
