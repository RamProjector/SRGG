# Seedrift Planet Generation Research and Environment Architecture

**Date:** 2026-11-05  
**Scope:** Connected biome generation, randomized formations on a finite globe, and optimization patterns used by other procedural-world games.

## The central answer

Seedrift should not choose a biome independently for each terrain cell. That creates the “random puzzle” feeling: arbitrary patches, hard boundaries, and no believable relationship between temperature, moisture, altitude, and geography.

The better model is:

> **Continuous sphere-space climate and terrain fields define geography. Deterministic hierarchical randomness decorates that geography. A bounded streaming scheduler makes only the nearby part active.**

This is the most useful common pattern visible in the researched games. Minecraft publicly documents gradient noise and biome inputs including height, temperature, humidity, erosion, and weirdness. No Man’s Sky publicly describes a pipeline from voxel generation through polygonization, texturing, population, and simulation. Astroneer documents layered noise, on-demand terrain/decorator generation, and nearby-only simulation/collision. Elite Dangerous documents cube-face quadtrees, distance-based subdivision, on-demand physics patches, GPU noise, and prioritized streaming. [1] [2] [3] [4]

The exact commercial biome classifiers, hash functions, chunk caches, and LOD thresholds are not publicly documented. Those private details should not be invented or copied as fact.

## What the reference games teach

### No Man’s Sky

Hello Games describes seamless real-time world generation as a pipeline that covers voxels, polygonization, texturing, population, and simulation. Public technical analysis reports terrain, plants, wildlife, atmospheric variation, on-the-fly generation, pop-in, and CPU pressure in some procedural scenarios. A numerical seed and cascading deterministic generation are publicly discussed, but the exact current biome formula and cache schema are not disclosed. [1] [2]

**Seedrift lesson:** use one root planet seed and derive stable sub-seeds from canonical spherical cell IDs. Generate terrain, materials, props, and creatures from shared fields and bounded local work. Do not independently reroll a biome at each tile.

### Minecraft

Minecraft is the clearest public example of climate-driven biome selection. Official material describes seed-based generation, smooth gradient noise, and biome inputs including height, temperature, humidity, erosion, and weirdness. Official development notes also describe smoothing biome placement, reducing fragmented microbiomes, making biomes larger, and aligning mountain biomes with terrain and climate. Chunks are generated around players and unloaded chunks are not continuously processed. [5] [6] [7] [8]

**Seedrift lesson:** use continuous climate variables and explicit region-scale controls. Do not copy flat 16x16 chunk assumptions; use the same concept over a cube-sphere and evaluate fields from a normalized sphere direction.

### Astroneer

Astroneer exposes a planet-wide seed for reproducible generation. System Era describes its 1.0 generator as layered noise that generates terrain and places objects on the fly instead of generating the entire planet at load time. Its multiplayer discussion states that only nearby objects are simulated and collision surfaces are generated for nearby terrain. [3]

**Seedrift lesson:** keep the planet deterministic and stateless at the base layer, generate dense decoration and collision only in a player-centered neighborhood, and save edits separately from the generated base.

### Starbound

Starbound uses planet coordinates as deterministic generation inputs. Public references describe primary, secondary, and minor biome relationships, together with procedural terrain, vertical layers, weather, gravity, flora, fauna, and structures. Its save model separates generated worlds from persisted per-planet modifications. The exact RNG, noise, and streaming internals are not authoritative in the available public material. [9] [10] [11]

**Seedrift lesson:** give every formation a stable identity and let secondary regions inherit constraints from a primary climate region. Persist sparse edits and exceptions rather than serializing an entire regenerated planet.

### Elite Dangerous

Elite Dangerous is the strongest public reference for planetary-scale terrain optimization. Frontier material describes hierarchical parent-to-child generation, cube-face quadtrees, distance-based patch subdivision, on-demand physics patches, GPU spherification/noise, distant simplified representations, precision handling, and prioritized resource streaming. It does not publicly establish a generic cache or instancing implementation. [4]

**Seedrift lesson:** keep the cube-sphere quadtree for map-scale terrain, add error/distance-based LOD, and generate physics only for the active gameplay radius. Stable hierarchical IDs are more important than storing every surface detail.

## Recommended finite-globe architecture for Seedrift

### 1. Planet parameters

Derive stable parameters from the seed once per planet:

- Axial tilt and climate-axis orientation.
- Baseline temperature.
- Sea level and ocean fraction.
- Moisture-source strength.
- Prevailing-wind bias.
- Mountain/roughness tendency.
- Erosion strength.
- Cave and anomaly tendency.

These are global controls, not per-cell random values.

### 2. Canonical sphere-space fields

Evaluate fields from the normalized 3D direction `d` on the sphere, not independent flat tile coordinates. The minimum useful set is:

- Continental/elevation potential.
- Mountain and ridge potential.
- Temperature.
- Moisture.
- Erosion.
- Ocean depth.
- Cave/anomaly signal.

Use low-frequency fields for macro geography. Add bounded domain warping for irregularity. Use higher-frequency fields only for local detail. The same sampler must feed terrain height, biome identity, material blending, props, resources, creatures, and map visualization.

### 3. Temperature and moisture relationships

Biome identity should be a score derived from climate and terrain, not a random label. A practical Seedrift model is:

- Temperature = latitude/axis influence + elevation lapse + low-frequency temperature field.
- Moisture = spherical source belts + smooth humidity field + elevation/precipitation shadow approximation + ocean proximity.
- Elevation = continental field + mountain field + bounded detail.
- Biome scores = weighted suitability functions over temperature, moisture, elevation, ocean depth, and cave signal.

Examples:

- Warm + moist + low elevation → Bloomfields or fungal wetland.
- Warm + dry + low moisture → Saltwind Dunes or ember mire.
- Cool + moist + high elevation → Aurora Tundra or crystal canopy.
- High cave signal + low light → Hollowroot Caverns or Crystal Grotto.
- High ocean depth → Tidewater Expanse or Deepsea Shelf.

The game can still have surprising formations because the fields can be domain-warped and decorated with deterministic formations. The surprise comes from geography and composition, not arbitrary biome switching.

### 4. Connected biome regions

Select a dominant biome from normalized suitability scores, but add three protections:

1. **Minimum region scale:** suppress tiny isolated regions unless they are intentionally classified as sub-biomes.
2. **Boundary hysteresis:** do not flip biome identity because of a tiny one-cell score difference.
3. **Blend band:** render materials and ambient presentation from neighboring scores across a boundary.

Use discrete biome identity for rules such as creature tables and traversal modifiers. Use blended scores for terrain color, vegetation density, fog, and material transitions.

### 5. Deterministic formations

Use hierarchical randomness with a documented input contract:

```text
feature_seed = hash(planet_seed, generator_version, stable_cell_id, feature_class, index)
```

Never use frame number, traversal order, thread scheduling, or a mutable global RNG. Generate formations in layers:

- Macro fields define continents, ridges, basins, rivers, and broad climate.
- Region cells choose candidate formations using density masks, minimum spacing, exclusion radii, and stable ownership.
- Local detail chooses mesh variant, rotation, scale, and scatter using the feature sub-seed.

Generate a one-cell neighbor halo and assign every feature to exactly one owner. This prevents duplicates and missing formations at cell boundaries. Long formations such as ridges, river paths, and canyon chains should come from a parent spline/flow feature rather than unrelated per-cell starts.

### 6. Streaming and optimization

Use three radii around the player:

- **Simulation/collision radius:** smallest; active physics, scan targets, navigation, and dense gameplay objects.
- **Render radius:** larger; visual terrain and selected decorations.
- **Prefetch radius:** directionally biased by velocity and camera; data may be prepared without active scene nodes or collision.

Use explicit cell states:

```text
Unrequested → Queued → Generating → CPU-ready → Uploading → Resident → Demoting → Evicted
```

Generation and decoration selection can run on worker threads. Scene-tree attachment, resource ownership changes, GPU uploads, and collision activation must be committed on the main thread in bounded batches. Use cancellation tokens so a stale cell cannot upload after a teleport or generator-version change.

For repeated vegetation, rocks, and motes, use `MultiMesh` or `MultiMeshInstance3D` rather than one `Node3D` per object. Keep collision simplified and limited to the active gameplay radius. Reuse materials and mesh resources. Evict using distance plus priority with hysteresis, and never evict an active physics cell or a cell with unsaved edits.

## Seedrift implementation phases

1. **Contract and golden seeds:** freeze sphere coordinates, face orientation, generator version, stable cell IDs, seed hashing, and field ranges. Add seam, face-corner, revisit, and load-order determinism tests.
2. **Canonical climate fields:** extend `PlanetSampler` with explicit elevation, temperature, moisture, erosion, and anomaly outputs. Add debug visualization modes for each field.
3. **Connected biome classifier:** replace direct biome selection with suitability scores, minimum region scale, hysteresis, and blend outputs.
4. **Formation ownership:** add stable cell-owned formation seeds, neighbor halos, exclusion rules, parent IDs, and deterministic placement.
5. **Terrain LOD:** evolve the existing cube-sphere and clipmap toward error/distance-driven LOD with crack prevention and a shared render/physics height source.
6. **Streaming scheduler:** add worker generation, priority queues, cancellation, upload budgets, active collision radius, and bounded cache eviction.
7. **Population:** add MultiMesh vegetation and stable-ID resources, fauna, and landmarks. Simulate only nearby content.
8. **Persistence:** store sparse edits, stable feature exceptions, generator version, and migration information.

## Audit metrics to add

The environment system should be judged with metrics beyond “it loaded”:

- Same seed and cell produce identical base output after unload/reload.
- Face-edge and face-corner height/normal discontinuity.
- Biome boundary flip count while moving one cell.
- Minimum connected biome region size.
- Duplicate and missing formation count across neighbor halos.
- Generation p50/p95/p99 latency.
- Main-thread upload milliseconds per frame.
- Worker queue depth and cancellation count.
- Active cells, collision bodies, nodes, and memory by residency tier.
- Cache hit rate and eviction/reload churn.
- Physics spike during fast travel and teleport.
- Edit save/reload success.

## Recommended next environment milestone

Do not start with more random props. Start with **Climate Field Visualization and Connected Biome Scores**. It is the smallest milestone that changes the world from “random-looking terrain with biome labels” into a coherent planet model and gives the team a visual/debug instrument for every later environment feature.

That milestone should:

1. Extend the shared sampler with temperature, moisture, and elevation bands.
2. Display a debug overlay or map mode for each field.
3. Select biomes from blended suitability scores.
4. Add a minimum region-size and boundary-hysteresis pass.
5. Preserve the current deterministic seed and existing gameplay slice.
6. Add golden-seed tests for seam continuity and stable biome classification.

This is the right first environment update because it improves the entire planet at once: terrain color, atmosphere, map presentation, props, caves, oceans, creatures, and future landmarks can all consume the same coherent climate model.

## References

[1]: https://www.gdcvault.com/play/1024265/Continuous_World_Generation_in__No_Man_s_Sky_ "Continuous World Generation in No Man's Sky"
[2]: https://www.digitalfoundry.net/articles/digitalfoundry-2016-no-mans-sky-tech-analysis "Digital Foundry No Man's Sky technology analysis"
[3]: https://www.unrealengine.com/spotlights/how-system-era-softworks-leveraged-ue4-to-create-astroneer-s-wonderful-universe "How System Era used Unreal Engine to create Astroneer"
[4]: https://80.lv/articles/generating-the-universe-in-elite-dangerous "Generating the Universe in Elite Dangerous"
[5]: https://learn.microsoft.com/en-us/minecraft/creator/documents/world-generation?view=minecraft-bedrock-stable "Minecraft Bedrock world generation"
[6]: https://www.minecraft.net/en-us/article/new-world-generation-java-available-testing "Minecraft Java world generation testing notes"
[7]: https://minecraft.wiki/w/World_generation "Minecraft world generation reference"
[8]: https://minecraft.wiki/w/Chunk "Minecraft chunk reference"
[9]: https://starbounder.org/Planets "Starbound planets reference"
[10]: https://starbounder.org/Procedural_Generation "Starbound procedural generation reference"
[11]: https://starbounder.org/Modding:Save "Starbound save and world persistence reference"
