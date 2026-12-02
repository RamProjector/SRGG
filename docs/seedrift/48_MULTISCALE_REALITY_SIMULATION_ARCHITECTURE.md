# 48. Multiscale Reality Simulation Architecture

**Status:** Research synthesis and proposed architecture; not implemented runtime functionality.  
**Engine baseline:** Godot 4.3, Compatibility renderer.  
**World constraints:** Kharon is a sunless rogue planet. Do not introduce a nearby Sun, ordinary solar day/night, an assumed moon, or an explanation for the four-minute pulse.  
**Relationship to existing specifications:** Extends documents 12–13, 23–27, 36–38, 40, and 43–47. It does not supersede their source-of-truth rules.

## 1. Executive conclusion

Seedrift can plausibly deliver a persistent world that behaves *as if* its planetary and biological systems continue to exist beyond the player's view. It cannot literally simulate every atom, molecule, cell, organism, fluid, and geological process across an entire planet in real time on consumer hardware.

The viable target is **causal, multiscale realism**:

- use the most detailed model only where the player can observe or affect the result;
- use coarser physical, chemical, demographic, and statistical models at larger distances and slower timescales;
- preserve the quantities and consequences that connect those models;
- make promotion from a coarse representation to a detailed one deterministic and loss-aware;
- validate the approximations against reference cases and conservation rules.

This is not simply a graphics LOD system. It is a **simulation LOD system** with authoritative state, explicit model boundaries, and cross-scale contracts. Terrain rendering detail, collision detail, creature behavior, ecosystem state, and environmental field resolution must be independently selectable. One universal distance threshold would be too crude.

The central design rule is:

> Change the resolution of the model, not the history of the world.

When the player leaves a region, the game may stop advancing every individual actor. It must not silently reset the population, replenish consumed resources, duplicate an organism when it becomes visible again, or discard a consequential event.

**Feasibility boundary:** a bounded, coupled approximation of geology, environment, resource flows, populations, and nearby organisms is a realistic game-engine goal. Fully predictive planetary science, atomistic simulation, and unrestricted planet-wide real-time physics are not.

## 2. Evidence classes and what they establish

This document separates four kinds of claims:

| Evidence class | Meaning | Seedrift treatment |
|---|---|---|
| Established scientific method | A model class or mechanism is used in scientific research | Borrow its equations and validation approach where its assumptions fit |
| Demonstrated engineering technique | An engine, open-source project, or mod implements a specific production technique | Reproduce the architecture pattern, then benchmark it in Godot |
| Plausible Kharon extrapolation | A scenario is compatible with some known science but is not observed on Kharon | Keep it parameterized and visibly uncertain |
| Gameplay abstraction | A deliberately reduced model preserves selected outcomes, not all underlying physics | Document its limits and test the consequences that matter |

An important example is coupled landscape/ecology research. AdaScape 1.0 couples a landscape-evolution model with an ecological-evolutionary model to investigate causal links between tectonics, climate, and biodiversity. This demonstrates that selected Earth-system processes can be coupled computationally; it does not establish that a single game simulation should reproduce a full planetary climate or biosphere. Similarly, individual-based and digital-evolution research provides ways to investigate selected ecological mechanisms, not proof that a game has recreated biological life.

## 3. The proposed architecture: authoritative state plus representations

The architecture has six conceptual layers. These are data ownership boundaries, not a requirement to create six Godot autoloads.

| Layer | Authoritative contents | Typical resolution |
|---|---|---|
| 0. Planet definition | Seed, generator/schema versions, physical constants, global boundary conditions | Persistent, mostly immutable |
| 1. Planetary fields | Topography, internal heat boundary conditions, atmosphere/climate regime, broad geology and major reservoirs | Coarse spatial, slow temporal |
| 2. Habitat patches | Local temperature/pressure/moisture, substrate, chemical gradients, water state, resource pools, suitability | Regional/local, scheduled |
| 3. Populations and cohorts | Abundance by lineage and life stage, trait distributions, migration, birth/death and interaction flows | Patch or region, aggregate |
| 4. Individuals | Stable identity, physiology, goals, movement, perception, collision and unique persistent history | High fidelity near player or when important |
| 5. Presentation | Meshes, materials, animation, particles, audio, visual proxies and UI | Camera/visibility/quality dependent |

**Authoritative state is not the same as a Node.** A visible MeshInstance3D, a creature scene, or a particle effect must not become the only record that an organism or resource exists. Store simulation facts in compact data records; create scene objects as representations of those facts.

### 3.1 Coupling graph

A practical first-pass dependency graph is:

```text
Planet seed + version + physical parameters
                  |
                  v
         Planetary boundary fields
       (topography, heat, atmosphere)
                  |
                  v
   Regional environment and geochemistry
     (water, substrate, redox, nutrients)
                  |
                  v
       Habitat suitability + resources
                  |
                  v
       Microbial / primary production
                  |
                  v
     Population cohorts and food webs
                  |
                  v
       Selected individual organisms
                  |
                  v
     Player actions and local physics
                  |
                  +----> resource / damage / disturbance deltas
                                  |
                                  +----> upstream patch and region state
```

The graph is intentionally not a promise to solve every feedback loop continuously. Each link needs an explicit input, output, units, update cadence, and validity range. Some feedback can be one-way or delayed at coarse scales. A local mining event, for example, can immediately change a patch's mineral stock and then feed its effects into the next scheduled regional chemistry update.

### 3.2 Avoid a monolithic "planet simulation" manager

Use small model modules with clear ownership, such as:
- a planetary-parameter and deterministic-generation interface;
- environmental field/patch state;
- resource and energy ledgers;
- population transition models;
- individual actor controllers;
- a scheduler and persistence boundary.

These modules may become plain GDScript classes or data-oriented services before any decision is made about Nodes or autoloads. Do not create a duplicate coordinate authority, world streamer, ECS, or generic framework merely because this diagram has layers.

## 4. How to approximate each scale

| Desired realism | Practical model | What it preserves | What it does not claim |
|---|---|---|---|
| Atoms and molecules | Selected elemental inventories, stoichiometric transfers, concentrations, redox/chemical-potential fields, reduced reaction rates | Material availability and chemical constraints | Atom-by-atom trajectories or quantum chemistry |
| Cells and microbes | Biomass, cell-density or functional-guild cohorts, metabolic guilds and resource-limited growth | Primary production, competition, decomposition and nutrient cycling | Every cell division or molecular reaction |
| Tissues and organs | Reduced-order physiology: energy/reserve, hydration/ion balance, temperature stress, damage and recovery | Organism-level limits and trade-offs | Full cell/tissue mechanics everywhere |
| Individual organisms | Nearby AI actors with perception, locomotion, needs and collision | Observable behavior and immediate interaction | Planet-wide full AI |
| Distant populations | Stage-structured cohorts, trait distributions, birth/death/migration flows | Population persistence and change | Exact individual biographies for all organisms |
| Terrain/geology | Deterministic procedural base plus selected slow events and localized modifications | Stable landforms and meaningful change | Planet-wide real-time mantle convection and erosion |
| Climate/weather | Coarse boundary fields, regional regimes, scheduled weather transitions and selected transport approximations | Habitat constraints and visible local weather | A validated global atmospheric circulation model |
| Hydrology | Reservoir balances, runoff/flow networks, infiltration, freeze/thaw and local fluid simulation where visible | Watershed direction, water availability and flooding consequences | Full Navier–Stokes ocean/atmosphere simulation across Kharon |
| Light/media | Local lights, material response, bounded fog/particle effects, baked or precomputed contributions where appropriate | Convincing visibility, color, scattering cues and biological signals | Per-photon global transport |

A reduced model is not automatically a good model. Each approximation needs an observable target: for example, whether water moves downhill, whether a chemical producer stops growing when its electron donor is exhausted, or whether a population declines after its food resource is depleted.

For cellular and molecular abstractions, see document 24. For the detailed eco-evolutionary population model, see document 43. Document 40 owns the Kharon-specific energy/habitability discussion.

## 5. Spatial and temporal simulation LOD

### 5.1 Keep separate resolution controls

At minimum, define separate policies for:
1. **Render LOD:** geometry, materials, vegetation instances, shadows, transparency and particles.
2. **Collision/interaction LOD:** exact collision only for reachable, relevant objects; coarse or absent collision for distant scenery.
3. **Behavior LOD:** per-frame or frequent decisions for nearby actors; scheduled goals or proxy motion for distant individuals.
4. **Ecological LOD:** individual actors near the player; cohorts and patch equations farther away.
5. **Environmental LOD:** local detailed fields where interactive; coarser regional reservoirs and boundary conditions elsewhere.
6. **Persistence LOD:** save canonical changes and unique histories, not every transient animation or render instance.

A creature can be visually represented at a distance without receiving full AI updates. Conversely, a quest-critical organism can remain authoritative even when outside the camera frustum.

### 5.2 Candidate temporal classes

These are scheduling categories, not final Kharon time rates:

| Process | Candidate update policy |
|---|---|
| Player movement, contact and active collision | Physics tick |
| Nearby locomotion and short-range behavior | Frequent bounded updates |
| Perception and goal selection | Staggered, relevance-aware updates |
| Local physiology and resource consumption | Fixed or scheduled simulation steps |
| Patch population transitions | Coarse intervals and meaningful events |
| Regional migration/resource redistribution | Scheduled interval or event |
| Slow geological/ecological change | Long intervals or explicit event |
| Dormant region | No scene objects; bounded elapsed-time transition on demand |

Never allow an unloaded region to trigger an unlimited replay of every missed substep when it is loaded again. Use analytical transitions only where the underlying assumptions hold, or divide the elapsed interval into a bounded number of event/aggregate segments. Split intervals around regime-changing events such as resource exhaustion or disturbance; a single average rate across incompatible regimes can produce false results.

### 5.3 Relevance is more than distance

Promotion to high fidelity can depend on:
- proximity and visibility;
- player observation or tracking;
- active interaction, combat or quest state;
- causal connection to a recent player action;
- a significant event that needs a visible outcome;
- whether a detailed representation is required to prevent a discontinuity.

Distance alone should not determine truth. A far-away unique organism may remain a persistent individual record, while a nearby background population may remain aggregate if no individual interaction is possible.

## 6. Energy and matter accounting: the credibility layer

This is the most important safeguard against a world that looks realistic but behaves arbitrarily.

### 6.1 Track stocks and flows, not every microscopic interaction

For an energy store (E) over an interval:

[
E_{t+Delta t} = E_t + E_{mathrm{in}} - E_{mathrm{out}} - E_{mathrm{dissipated}}
]

For a resource or selected elemental pool (M):

[
M_{t+Delta t} = M_t + sum mathrm{inflows} - sum mathrm{outflows}
]

These equations describe a modeled usable-energy or material pool, not a claim that total physical energy disappears: energy leaving the usable pool must be assigned to heat or another explicitly modeled destination. Internal transfers between pools must cancel at the enclosing system boundary. A reaction may move carbon from dissolved inorganic carbon to biomass; it must not create carbon. A consumer may convert food energy into new biomass, maintenance, movement and waste/heat; its energy budget must close within the chosen model's tolerance.

Use canonical units and explicit conversion factors. For example, a heat source expressed as a flux per area cannot be added directly to an energy pool without multiplying by area and elapsed time. Chemical energy should have a declared basis (for example, joules per mole of a modeled reaction) and the reaction must also consume/produce the corresponding material inventories.

### 6.2 Use energy sources as boundary conditions

The source of energy must exist before the ecosystem can use it. A regional producer cannot grow simply because its biome definition says "lush." It needs a modeled source flux, usable reactants, limiting nutrients, tolerable conditions, and a bounded conversion efficiency.

For Kharon:
- no nearby star or ordinary solar day/night is assumed;
- internal heat and rock-water chemical disequilibria are scientifically motivated candidate drivers, but Kharon's actual fluxes and chemistry remain unspecified until its planetary parameter dossier closes the budget;
- radioactivity may contribute to internal heat and radiolytic chemistry, but it is not a limitless instantly harvestable biological battery;
- tidal heating is conditional on an established moon/orbital model and must not be assumed;
- bioluminescence is a conversion/display of stored energy, not a net primary energy source;
- the four-minute pulse remains an unexplained phenomenon and must not be retrofitted into a geothermal, magnetic, tidal or solar explanation by this architecture.

The scientific case for life on rogue planets is strongest for protected subsurface microbial scenarios with low energy flux. That supports cautious microbial foundations, not an automatic assumption that Kharon can sustain a dense, globally distributed surface megafauna ecosystem. Large visible ecosystems require an explicit energy and nutrient supply appropriate to their biomass and activity.

### 6.3 Do not hard-code a universal trophic percentage

A fixed "10% rule" is not a universal transfer constant. Transfer depends on the organisms, food quality, assimilation, maintenance, temperature, growth stage and modeled trophic pathway. Seedrift should parameterize and test the conversion efficiencies for each designed pathway. In a chemosynthetic system, model the producer's limiting chemical reaction and yield instead of pretending that it is ordinary sunlight-driven plant biomass.

### 6.4 Conservation tests

Every implemented resource pathway should provide:
- named source and sink pools;
- canonical units;
- conversion/stoichiometric coefficients;
- per-interval fluxes;
- bounds and failure behavior;
- tolerance for numerical error;
- a test proving that the enclosing ledger closes.

A useful first test is simple: set the primary energy source to zero and verify that the modeled producer cannot increase net biomass indefinitely. Then restore a finite source and verify that production is bounded by energy and material availability.

## 7. Persistent identity, promotion, and demotion

Use the existing world-coordinate authority. Do not invent a second globe projection or derive stable IDs from raw floating-point positions.

Generated base state should be a function of:
- planet seed;
- generator and schema version;
- canonical region/habitat-cell identity;
- feature category and stable local index.

Randomness should be separated by domain and keyed to stable identity and event sequence. A single global random stream causes load order, unrelated random calls, and worker scheduling to change remote-world outcomes.

### 7.1 Representation transition as a transaction

When an aggregate population promotes individuals:
1. Read a versioned population snapshot.
2. Select stable individual identities and deterministic valid spawn states.
3. Create the detailed records.
4. Subtract the promoted members from the aggregate exactly once.
5. Commit the new state only if the source snapshot is still current.
6. Publish their scene representation.

When individuals demote:
1. Commit their biological/resource/event outcomes.
2. Return eligible individuals to the correct cohort or retain unique actors as persistent individual records.
3. Update resource/population ledgers exactly once.
4. Release temporary scene, physics, navigation and visual resources.

The same organism must never exist simultaneously as a live aggregate member and a full actor. A transition needs an event/transaction identity so save/load or retry cannot apply it twice.

### 7.2 Seed plus deltas, not seed alone

A seed reproduces the generated foundation only for a given generator version. Player-caused changes and important world events require persistence. Save:
- generator/schema version and seed;
- canonical spatial and entity IDs;
- simulation clock and last-processed interval;
- resource/population deltas;
- unique births/deaths/discoveries and mission-critical actor state;
- event/transaction IDs and migration metadata.

Do not save unchanged procedural terrain or every frame transform. Do not assume old saves can be regenerated under a new model without migration. Derived caches are not authoritative state.

### 7.3 Re-entry consistency

For the same seed, model version, saved deltas and event history, loading a region through a different order should yield the same authoritative result. Where a coarse model is an approximation of a detailed model, quantify the permitted difference instead of claiming exact equivalence.

## 8. Runtime and rendering constraints in Godot 4.3

The project is pinned to Godot 4.3 and the Compatibility renderer. Design around the actual documented capabilities of that baseline, not features from Forward+ or a future engine version.

### 8.1 Work scheduling and threads

- Keep worker jobs data-oriented: immutable input snapshots in, plain result buffers out.
- Attach region identity, model/input version, request token and cancellation state to every job.
- Reject stale results after the player moves or the authoritative source changes.
- Bound worker count, queued work, completed-result backlog and main-thread publication time.
- Keep SceneTree mutation on the main thread. Use only server APIs that Godot 4.3 documents as thread-safe under the required project settings; "thread-safe APIs" is not a blanket guarantee that arbitrary Nodes or Resources may be manipulated on any thread.
- Profile whether moving computation off-thread actually helps. Worker time can merely shift the bottleneck to resource creation, GPU upload or main-thread attachment.

### 8.2 Rendering is a separate budget

Use MultiMesh for suitable repeated visual instances, partitioned into spatially bounded groups. Godot documents that MultiMesh instances are culled as a group, not individually; one giant planet-sized batch can remain visible because a single instance intersects the view. Keep independent clusters small enough for useful culling. Keep unique and interactive objects out of inappropriate bulk batches.

Do not equate high instance count with low total rendering cost. Track geometry, draw calls, materials, transparent overdraw, shadow casters, texture residency, upload time and GPU frame time. Compatibility renderer visual quality should come from authored materials, controlled lights, geometry/texture budgets, precomputed contributions and selective local effects—not an assumption of hardware ray tracing or Forward+-only volumetrics.

### 8.3 Measure the real bottleneck

Use the frame-time arithmetic and measurement model in document 23. Record p50/p95/p99/max frame time, CPU time by simulation tier, physics, main-thread commits, render/GPU time, job backlog, allocations, memory, save size and streaming latency. Benchmark repeatable seeds and release builds on declared low/mid-range target devices.

Do not turn illustrative costs or proposed hardware targets into performance claims. A 60 FPS target means a 16.67 ms frame interval; it does not mean the simulation owns all 16.67 ms.

## 9. Fit to the repository today

The following are source-inspection facts recorded in document 38, not assumptions about future wiring:

| Existing project element | Current role | Architecture implication |
|---|---|---|
| `PlanetSampler` | Shared seeded environmental sampler | Keep as the current sampling authority; profile repeated sample work before caching |
| `PlanetaryWorld` | Existing coordinate conversion and horizontal wrap semantics | Reuse it for canonical spatial identity and seam-safe queries |
| `PlanetaryClipmap` | Active player-following terrain path | Preserve its lifecycle while measuring synchronous ring-build cost |
| `CubeSphereTerrain` | HUD/map terrain representation | Keep its presentation/LOD purpose distinct from playable terrain |
| `PlanetTerrainStreamer` | Alternate path not referenced by the inspected main scene | Do not introduce it as a second active world authority without parity tests |
| `Ecosystem` / `WeatherController` scripts | Present in source but not wired in inspected main scene/autoload setup | Do not mistake scripts for active simulation or activate them as part of this documentation change |
| `SaveManager` and `GameState` | Existing autoload responsibilities | Inspect before adding persistence or global time ownership |

The active clipmap's one-ring-per-frame replacement is frame-sliced synchronous work, not evidence of a bounded millisecond worker pipeline. The current ecosystem director is not a planet-scale population model. The architecture therefore recommends **no immediate wholesale scheduler/ECS rewrite**.

The nearby implementation work remains independently scoped:
- [PR #86 — research encyclopedia](https://github.com/RamProjector/SRGG/pull/86): documentation branch; this document is an addition.
- [PR #87 — seam-aware ecosystem distance](https://github.com/RamProjector/SRGG/pull/87): targeted correctness change; runtime execution remains a separate gate.
- [PR #88 — biome ranking and blend](https://github.com/RamProjector/SRGG/pull/88): sampler correction; runtime execution and visual comparison remain separate gates.

This document does not change or claim completion of any of those runtime tasks.

## 10. Prototype roadmap and acceptance gates

Build a small reference model before wiring a planet-wide system into the Godot scene. Every stage must be measurable and independently revertible.

### Prototype A — one chemically powered habitat patch

**Scope:** one habitat patch, one modeled primary-production guild, one consumer or detritivore, a finite chemical resource, selected nutrient/element pools, and no visual actors.

**Tests:**
- No usable energy/reactant means no indefinite net production.
- Growth is bounded by the limiting energy or material pool.
- Consumption, waste/decomposition and recycling close the modeled ledger.
- Population cannot become negative or exceed explicitly available resources.
- Identical state, version and event sequence reproduce identical outcomes.

### Prototype B — patch graph and cohort transitions

**Scope:** a small network of habitat patches with different suitability and connectivity; stage-structured populations; migration and local extinction/recolonization.

**Tests:**
- Migration subtracts from the source and adds to the destination exactly once.
- Isolated and connected patches produce different, explainable outcomes.
- Cohort counts reconcile across patch boundaries.
- Species cannot colonize a patch that violates a required tolerance unless a modeled dormant/propagule pathway exists.
- Stochastic runs report a distribution across replicates rather than one favorable seed.

### Prototype C — individual promotion and demotion

**Scope:** promote a small subset of one population to nearby creature actors; demote them after they leave relevance range.

**Tests:**
- No duplicate actor/aggregate identity.
- Population and resource ledgers do not drift during repeated transitions.
- Unique/quest-critical organisms retain individual identity.
- Different chunk/region load order does not change stable IDs or random outcomes.

### Prototype D — save, unload, elapsed-time update, reload

**Tests:**
- Player-caused resource removal, organism death/birth and unique events survive reload.
- Re-entering a region does not replay an event twice.
- Bounded elapsed-time advancement produces plausible results and never executes an unbounded historical tick loop.
- Compare many fine steps with a coarse interval; document error and only claim equivalence within a tested domain.

### Prototype E — Godot presentation and profiling

Only after the data-only reference models pass:
- publish generated terrain/organism/vegetation representations through existing scene ownership;
- keep physics collision to interactions that need it;
- partition MultiMesh batches spatially;
- add worker generation only for measured main-thread bottlenecks;
- measure GPU and CPU independently on declared target hardware.

### Required cross-scale invariants

| Invariant | Failure example |
|---|---|
| Energy closure | Bioluminescent output or biomass appears without an input energy source |
| Material closure | Consumed mineral/nutrient reappears with no recycling or inflow |
| Population closure | Cohort-to-actor promotion duplicates an organism |
| Identity stability | Loading a region changes its generated creature IDs |
| Temporal consistency | An unloaded region gets millions of unbounded catch-up ticks |
| Causal persistence | A mined resource or unique death disappears after re-entry |
| Representation separation | Render culling changes authoritative population counts |
| Bounded workload | More distant regions create proportional SceneTree/physics objects |
| Version safety | A generator/model change silently corrupts older saves |

Thresholds for numerical drift, runtime update counts, memory, p95/p99 frame time and target hardware must be set by the corresponding model and benchmark; this document does not invent measured pass results.

## 11. Main risks and mitigations

| Risk | Why it matters | Mitigation |
|---|---|---|
| Over-coupling every subsystem | A small change propagates into an unstable global model | Define interfaces and update order; begin with a few conserved quantities |
| False scientific precision | Unmeasured Kharon parameters can make fabricated outputs look authoritative | Keep parameter provenance, uncertainty bands and canon decisions explicit |
| Energy-source inflation | Large visible fauna may exceed plausible primary productivity | Calculate biomass/activity demand before expanding populations |
| LOD transition exploits | Promotion/demotion can duplicate entities or resources | Transaction IDs and ledger invariants |
| Nondeterministic parallelism | Load order and worker timing can change the world | Stable event keys, immutable inputs, versioned outputs |
| Catch-up spikes | Long-unloaded areas cause stalls | Bounded interval/analytical updates and work queues |
| Excessive abstraction | The world becomes a set of unrelated counters | Validate observable causal outcomes and retain detailed local interactions |
| Premature engine rewrite | Maintenance cost without proven benefit | Keep Godot as host; consider native kernels only after profiling a stable pure-data algorithm |
| Misuse of rendering instancing | A huge batch harms culling or memory | Spatial clusters and measured bounds |
| Patent overinterpretation | A patent abstract/claim is not proof of performance or freedom to operate | Use doc 36 as a prior-art map, review claim scope, jurisdiction, status and licenses separately |

## 12. Prioritized repository implementation order

1. **Preserve and reconcile current authorities.** Keep the PlanetSampler/PlanetaryWorld/clipmap and SaveManager contracts. Reconcile conflicting implementation inventories before introducing new owners.
2. **Instrument the active path.** Add or use per-ring build timings, sampler-call counts, rebuild latency, memory and render measurements. Do not add speculative caching until hit rate, key quantization, seed/version invalidation and memory bounds are known.
3. **Build the data-only habitat reference model.** Prove energy/material closure and population transitions without SceneTree or physics.
4. **Add stable patch IDs and persistence contracts.** Reuse canonical world spatial rules; version schemas and model transitions.
5. **Add cohort/individual promotion tests.** Only then consider wiring a population service into the playable scene.
6. **Add multiregion scheduling and workers only when measurements demand them.** Keep jobs bounded and stale-result-safe.
7. **Tune rendering independently.** Treat AAA visual quality as a visual target with platform-specific fidelity controls, not evidence that the simulation can exceed its budget.

Do not bundle this architecture document with activation of dormant ecology/weather, a save-format rewrite, changes to the four-minute pulse, new planetary energy assumptions, or a renderer/engine migration.

## 13. Research and engineering references

### Peer-reviewed scientific foundations

1. Campforts, B. et al. (2023). *AdaScape 1.0: a coupled modelling tool to investigate the links between tectonics, climate, and biodiversity*. Geoscientific Model Development 16, 6921–6942. https://doi.org/10.5194/gmd-16-6921-2023
2. DeAngelis, D.L. & Mooij, W.M. (2005). *Individual-based modeling of ecological and evolutionary processes*. Annual Review of Ecology, Evolution, and Systematics 36, 147–168. https://doi.org/10.1146/annurev.ecolsys.36.102003.152644
3. Chevy, E.T. et al. (2025). *Population Genetics Meets Ecology: A Guide to Individual-Based Simulations in Continuous Landscapes*. Ecology and Evolution 15(4):e71098. https://doi.org/10.1002/ece3.71098
4. *Digital Evolution for Ecology Research: A Review* (2021). Frontiers in Ecology and Evolution 9:750779. https://doi.org/10.3389/fevo.2021.750779
5. Hoehler, T.M. & Jørgensen, B.B. (2013). *Microbial life under extreme energy limitation*. Nature Reviews Microbiology 11, 83–94. https://doi.org/10.1038/nrmicro2939
6. *Evaluating the Microbial Habitability of Rogue Planets and Proposing Speculative Scenarios on How They Might Act as Vectors for Panspermia* (2021). Life 11(8):833. https://doi.org/10.3390/life11080833

### Godot 4.3 engineering documentation

- [CPU optimization and profiling](https://docs.godotengine.org/en/4.3/tutorials/performance/cpu_optimization.html)
- [Thread-safe APIs](https://docs.godotengine.org/en/4.3/tutorials/performance/thread_safe_apis.html)
- [Using multiple threads](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multiple_threads.html)
- [Optimization using Servers](https://docs.godotengine.org/en/4.3/tutorials/performance/using_servers.html)
- [Optimization using MultiMeshes](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multimesh.html)

### Open-source/modder engineering references

- [Sodium](https://github.com/CaffeineMC/sodium): asynchronous chunk-building and renderer organization patterns.
- [Distant Horizons](https://gitlab.com/distant-horizons-team/distant-horizons): separate distant terrain representation from active simulation; validate the implementation and license before reuse.
- [OpenMW](https://github.com/OpenMW/openmw) and [terrain paging settings](https://openmw.readthedocs.io/en/latest/reference/modding/settings/terrain.html): terrain paging, quadtree detail and chunking.
- [Folia](https://github.com/PaperMC/Folia): region ownership and concurrency boundaries; its server-specific implementation is not a drop-in Godot system.
- [Lithium](https://github.com/CaffeineMC/lithium): remove repeated work through cached stable facts and cheaper spatial queries.

These are design references, not Seedrift benchmarks. Review each project's license and provenance before copying code. Document 37 contains the existing case-study analysis and compatibility cautions.

### Patent context

See [document 36 — Patent Landscape and Engineering Inspiration](36_PATENT_LANDSCAPE_AND_ENGINEERING_INSPIRATION.md). Patent publications are prior-art leads, not scientific validation, performance evidence, or a freedom-to-operate opinion. Do not copy patent claims or code from unrelated projects; assess legal scope and licenses separately.

## 14. Final decision

Adopt **multiscale causal simulation** as Seedrift's guiding architecture, subject to prototype evidence. The first proof should be one bounded, non-visual, chemically powered habitat patch with closed energy/material accounting, followed by population cohorts and safe promotion to individual actors.

This sequence answers the feasibility question with evidence. If the small reference model cannot preserve its ledgers, deterministic identity and bounded workload, adding a whole planet of features will only multiply the defects. If it passes, Seedrift can expand one validated scale at a time while keeping Kharon's scientific uncertainty and narrative canon intact.

**Implementation status after this document:** research and architecture proposal only. No runtime simulation, new autoload, scene wiring, save schema, benchmark, or engine modification is implemented by this document.
