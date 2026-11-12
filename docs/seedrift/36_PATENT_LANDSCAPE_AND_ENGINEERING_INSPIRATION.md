# 36. Patent Landscape, Prior Art and Engineering Inspiration for Seedrift

**Status:** Research and design guidance only. No patent claim chart, legal opinion, freedom-to-operate (FTO) opinion, or implementation has been completed.

**Purpose:** Identify patent disclosures that describe useful engineering patterns for a large-scale living world: procedural terrain, rule-driven population, multiscale rendering, particle/grid simulation, ecosystem populations, and indirect lighting. Translate those disclosures into independent, testable Seedrift design options without copying protected claim language, source code, figures, or implementation details.

## 1. How to read this document

A patent is not a peer-reviewed validation of an algorithm. It is a legal disclosure whose claims define the claimed invention, subject to prosecution history, jurisdiction, status, ownership and interpretation. An abstract or description is not the same as an enforceable claim. Google Patents' legal-status labels are expressly estimates, not legal conclusions.

This document uses patents as:
- **Prior-art and landscape signals:** what approaches have been disclosed and when.
- **Architecture prompts:** patterns worth evaluating independently.
- **Search leads:** patent families and cited references for further investigation.

It does **not** treat a patent as proof that a method is fast, correct, commercially safe, or suitable for Godot 4.3 Compatibility. It does not assert that an idea is free to use because a particular publication appears expired, ceased, pending, or granted. Legal status must be checked in the relevant national registers and patent-family members by qualified counsel before commercialization.

## 2. Patent landscape at a glance

| Patent publication / grant | Disclosed subject | Seedrift relevance | Initial engineering takeaway |
|---|---|---|---|
| US20050264567A1 / US8115765B2 | Rule-based procedural terrain | Very high | Region-scoped rules, filters, affectors, layered blending, lazy generation |
| US20240249472A1 | Terrain generation and population using segmentation and placement rules | High | Separate biome/terrain masks from population constraints; validate generated result against source constraints |
| US10115240B2 | Virtual area generation and manipulation | High | Rule-based terrain and object placement with authoring controls |
| US20230132642A1 / US11941747B2 | Dynamic per-object LOD for virtual environments | Very high | Importance-aware asset quality and adaptive delivery |
| US11966999B2 | GPU real-time Material Point Method simulation | High | Particle-to-grid mapping, spatial sorting, amortized rebuilds |
| WO2024028252A1 | Digital-twin and virtual-population ecosystem simulation | Very high | Graph infrastructure plus multi-agent population; investigate family status |
| WO2024148928A1 | Voxel-lighting rendering | Medium-high | Probe-guided direct/indirect lighting accumulation |
| US20250218111A1 | Virtual-scene light updates / indirect illumination | Medium | Dynamic per-pixel or scene-dependent indirect-light update concepts |
| US20250216581A1 | Voxelized rock/fluid/interface reactive-transport simulation | High (geology/chemistry) | Localize mineral-fluid reactions to interface regions; update geometry only when material thresholds are crossed; chunk spatial work |
| US20260331232A1 | Chemistry-informed ML with physics-based discrepancy correction for reactive transport | High (future acceleration) | Treat learned predictions as proposals; audit against a physical/chemical reference and correct or reject when discrepancy is too high |

## 3. Patent dossiers and engineering interpretation

### 3.1 Rule-based procedural terrain — US20050264567A1 / US8115765B2

Google Patents record: https://patents.google.com/patent/US20050264567A1/en

The disclosure describes virtual terrain generated from procedural rules rather than storing all geometry. Rules can have spatial boundaries, filters such as slope, height, shader, direction or fractal conditions, and affect terrain properties including height, color, shaders and flora. It also discusses overlapping hierarchical rules, influence/blend regions, and runtime generation. The US grant is listed as US8115765B2; Google Patents reports it active with an adjusted expiration date in 2028, but this is not an authoritative legal opinion.

**Seedrift design inspiration (not a claim interpretation):**
- Represent authored world generation as immutable rule data plus deterministic evaluators.
- Make every rule declare its coordinate domain, bounds, preconditions, outputs, priority and blend behavior.
- Resolve overlaps explicitly through normalized weights or ordered composition, never accidental last-writer-wins.
- Separate rule evaluation from mesh/scene-node creation.
- Cache generated results by stable region ID and rule-version hash.
- Invalidate only affected regions when an authoring parameter changes.
- Profile expensive rules in the editor and show their execution cost.

**Potential data model:**
`Rule = {id, domain, bounds, predicates, priority, outputs, blend, seed, version}`

**Risk:** Rule systems can become opaque and order-dependent. Require deterministic seeds, explainable rule traces, conflict diagnostics and golden test regions.

### 3.2 Terrain generation and population — US20240249472A1

Google Patents record: https://patents.google.com/patent/US20240249472A1/en

The disclosure describes deriving terrain categories from top-view imagery and height data, applying masks, then using terrain-population rules to place 3D objects. Rules include spacing, size/shape, elevation-dependent characteristics and neighbor-category effects. It describes comparing a generated top view with an input view and using a threshold as a feedback step.

**Seedrift design inspiration:**
- Build biome and habitat masks from authoritative planetary fields, not from the rendered camera image.
- Apply ecological suitability masks before species placement.
- Make placement depend on elevation, substrate, moisture/thermal gradients, salinity/chemistry, exposure and neighboring habitat classes where canon supports those variables.
- Use a validation pass to detect density discontinuities, implausible biome edges and forbidden placements.
- Keep generated populations reproducible from region seed + species rule version.

**Important difference:** Seedrift's planet is fictional and canonically sunless. Do not use Earth satellite imagery as a direct ecological truth source, and do not make solar-derived vegetation assumptions. This patent is a workflow reference, not a scientific model.

### 3.3 Virtual area generation and manipulation — US10115240B2

Google Patents record: https://patents.google.com/patent/US10115240B2/en

This patent describes rule sets for generating, distributing and manipulating terrain and virtual objects, including rivers, lakes, forests, flora, animals and other content. Google Patents currently labels the US record "Expired - Fee Related"; that label is not a legal determination and does not resolve foreign family members or related claims.

**Seedrift design inspiration:**
- Use a unified authoring vocabulary for terrain features and population features, while keeping their runtime systems separate.
- Support constraints such as allowed region, exclusion region, density, spacing, adjacency and environmental suitability.
- Expose deterministic previews and a "why was this object placed here?" explanation.
- Store rules and their versions as source data; generated placements should be rebuildable.

### 3.4 Dynamic per-object level of detail — US20230132642A1 / US11941747B2

Google Patents record: https://patents.google.com/patent/US20230132642A1/en

The patent describes selecting asset detail dynamically for objects in a virtual environment, using importance-related values and client/device context. Google Patents lists the US grant US11941747B2 as active. The patent is associated with immersive environment delivery; its specific claims need separate legal review.

**Seedrift design inspiration:**
- Compute a view importance score using projected screen size, distance, visibility, interaction relevance, simulation relevance and transition stability.
- Use separate quality tiers for simulation state and visual representation. An organism can remain ecologically represented while its mesh is simplified or absent.
- Add hysteresis to prevent LOD thrashing.
- Budget visible geometry, animation, material complexity, shadow casting and update frequency independently.
- Keep high detail near the player and in microscope/scan focus; use impostors, aggregates or statistical fields at distance.

**Proposed importance score (Seedrift proposal, not copied patent formula):**
[
I = w_s S + w_v V + w_i R_i + w_g R_g + w_p P
]
where (S) is projected screen contribution, (V) visibility, (R_i) interaction relevance, (R_g) gameplay/ecological relevance, and (P) player focus. Normalize terms and calibrate weights with profiling; never use this illustrative equation as a benchmark result.

### 3.5 GPU Material Point Method — US11966999B2

Google Patents record: https://patents.google.com/patent/US11966999B2

The disclosure describes a GPU time-step pattern for Material Point Method (MPM): map particles to background grid blocks, sort at a chosen granularity, transfer mass/momentum to grid nodes, compute forces, update velocities/collisions, and transfer results back to particles. It describes reducing the frequency of mapping/sorting relative to other per-step work. Google Patents lists the US grant as active.

**Peer-reviewed research companion:** Gao et al., *GPU Optimization of Material Point Methods*, ACM Transactions on Graphics 37(6), 2018. https://doi.org/10.1145/3272127.3275044

**Seedrift design inspiration:**
- Use MPM only for bounded hero simulations where continuum deformation matters (e.g., selected soft sediment, slush, deformable biological matter), not as the universal world simulator.
- Use compact spatial bins and locality-aware ordering for particle-like workloads.
- Rebuild particle-cell mappings only when a correctness/error threshold requires it; measure the cost of stale mappings.
- Keep a cheaper grid/field model for broad environmental processes and use MPM in a small active region.
- Benchmark transfer, sorting, grid update, collision and memory bandwidth separately.

**Risk:** The patent's reported method and the academic paper's benchmark environment do not establish performance on Seedrift, Godot, Vulkan Compatibility, or low-end integrated GPUs. An MPM implementation likely requires a compute-capable path and careful renderer/API integration.

### 3.6 Digital-twin and virtual-population ecosystem — WO2024028252A1

WIPO publication record mirrored by Google Patents: https://patents.google.com/patent/WO2024028252A1/en

The disclosure describes ecosystem simulation using a directed graph representation of infrastructure with low connectivity and a virtual population represented as a multi-agent system. Google Patents lists the PCT publication as "Ceased"; that does not settle whether national or regional applications exist, nor does it establish freedom to operate.

**Seedrift design inspiration:**
- Represent habitat/resource infrastructure as a sparse graph: habitat patches, nutrient/energy sources, migration corridors, vents, caves and water/chemical exchange links.
- Represent selected organisms as agents, while large populations use cohorts or aggregate state.
- Let agents interact with graph nodes/edges and local environmental fields.
- Use this graph as an ecological connectivity layer, not as a replacement for the planetary spatial coordinate system.
- Maintain a clear distinction between physical geography, ecological connectivity and social interaction.

**Scientific companion:** DeAngelis & Yurek (2017), *Spatially explicit modeling in ecology: A review*, Ecosystems 20, 284–300. https://doi.org/10.1007/s10021-016-0066-z. The review discusses when spatially explicit models capture local heterogeneity and emergent feedbacks, while simpler spatially implicit models can remain useful for broader questions.

Also relevant: *Spatial simulation: A spatial perspective on individual-based ecology—a review*, Ecological Modelling 350 (2017), 30–41. https://doi.org/10.1016/j.ecolmodel.2017.01.017.

### 3.7 Voxel lighting and probe accumulation — WO2024148928A1

Google Patents record: https://patents.google.com/patent/WO2024148928A1/en

The disclosure describes obtaining lighting probes, selecting surface elements based on probe distance, accumulating direct and indirect lighting information, and using that information for voxel-lighting rendering.

**Seedrift design inspiration:**
- Explore sparse lighting probes or radiance caches as a possible indirect-light representation for large regions.
- Keep direct emission, reflected/indirect light and camera bloom as separate quantities.
- Update probes selectively based on changed emitters/occluders and the player's active region.
- Compare against the already documented froxel and screen-space options; no one technique should be selected from a patent abstract alone.

### 3.8 Virtual-scene light updates — US20250218111A1

Google Patents record: https://patents.google.com/patent/US20250218111A1/en

This recent application describes calculating indirect-light results for pixels from scene object/light placement and parameters. It is a research lead, not a validated drop-in technique. Read the full claims and family record before drawing legal or implementation conclusions.

**Seedrift design inspiration:** dynamic light updates should be driven by changed scene inputs, spatially bounded and amortized. Do not recompute all global illumination every frame simply because a glowing organism moved.

### 3.9 Voxelized solid/fluid/interface reactive transport — US20250216581A1

Google Patents record: https://patents.google.com/patent/US20250216581A1/en

Public application details in the record:
- Publication: **US20250216581A1**, published 3 July 2025.
- US application: **19/002,290**; priority date shown as 28 December 2023; filing date shown as 26 December 2024.
- Listed original/current assignee: BP Corporation North America Inc.
- Google Patents displays legal status as **Pending**, but explicitly says its status is an assumption, not a legal conclusion. This document has not independently verified current prosecution status in Patent Center.

**What the published claims disclose:** independent claim 1 describes receiving a digital rock image, defining a chemical system, segmenting solid, fluid and interface voxels, simulating mineral concentration change at interface voxels due to chemical activity, and updating those concentrations. Dependent claims add transitions between interface/solid/fluid voxels as mineral concentrations reach full density or zero, local geochemical calculations using stoichiometric relationships, and reaction-associated temperature changes. Other disclosed embodiments describe lumped elemental concentrations, spatial chunking, MPI ranks, parallel advection–diffusion/geochemistry solvers and halo exchange between chunks.

Google Patents claims and description: https://patents.google.com/patent/US20250216581A1/en

**Seedrift engineering relevance (independent design inspiration, not claim interpretation):**
- For a rare, highly detailed geological interaction, represent only the local reactive boundary between mineral/substrate and fluid, rather than maintaining expensive high-detail reaction state in every distant terrain cell.
- Keep mineral amount, fluid composition, interface state and geometry as separate but linked data.
- Accumulate material changes and update geometry/topology only when defined thresholds are crossed; avoid rebuilding meshes for every tiny chemical change.
- If spatial work is partitioned, specify ownership, boundary/halo data and deterministic reconciliation so chunk boundaries do not create or destroy matter.
- Treat the disclosed MPI/voxel implementation as a research reference, not a recommendation for a per-voxel Godot simulation.

**Important differences:** the application concerns imaging and reactive transport in subterranean rock formations. Seedrift's planet-scale procedural world, patch-level ecological abstraction and gameplay systems are not the same thing as that application. This observation is not a legal conclusion about claim scope or infringement. Do not copy the applicant's claim language, figures, code or implementation. A qualified patent professional must assess any commercial FTO question.

### 3.10 Physics-audited machine-learning prediction for reactive transport — US20260331232A1

Public application listing: https://patents.justia.com/patent/20260331232

Public application details shown by the listing:
- Publication: **US20260331232A1**, published **22 October 2026**.
- US application number: **19/640,010**; the listing shows a filing date of 6 April 2026.
- Listed inventor: Soham Sheth.
- The retrieved publication identifies an application, not a granted patent. A current official prosecution/status check in USPTO Patent Center has not been completed.

The published claim 1 describes feeding geochemical-process parameters to a neural network, taking its predicted process state, passing that state through a physics-based model, measuring the discrepancy, and updating the neural network based on that discrepancy. Dependent claims include examples where the physics-based model uses Gibbs-free-energy minimization or the law of mass action as a loss function. Other claims place the method in an oil-and-gas/downhole equipment context.

Claims text: https://patents.justia.com/patent/20260331232

**Seedrift engineering relevance (independent design inspiration):**
- A learned model should not be trusted merely because it is fast. Treat its result as a proposed state, then validate it against conserved quantities, stoichiometric constraints and (when available) a higher-fidelity thermodynamic/reference calculation.
- Define a discrepancy metric with explicit units and tolerance. If error exceeds tolerance, reject the prediction or fall back to the reference/reduced-order solver.
- Record model version, training-data domain, parameter range, uncertainty and the state where the surrogate was validated.
- If a neural surrogate is ever adopted, test error accumulation across long deterministic replays, not just one-step prediction accuracy.
- Do not require neural-network retraining at runtime. An offline training/validation loop with a deterministic in-game fallback is the more appropriate future option for a game targeting ordinary consumer hardware.

**Scope caution:** the disclosed application is directed to subsurface geochemical simulations and associated oil/gas equipment. This summary is based on the published claims and description, not a claim chart, legal analysis, or FTO opinion. Publication does not itself establish that every claim will be granted or what its final scope will be.

## 4. Cross-cutting architecture proposal for Seedrift

The patent landscape and peer-reviewed literature suggest a common pattern: **separate authoritative world state, simulation state, derived spatial representations and visual representations.**

```mermaid
flowchart TD
  A[Canon and authored parameters] --> B[Authoritative planetary fields]
  B --> C[Habitat and ecological suitability]
  C --> D[Population rules and sparse connectivity graph]
  D --> E[Agent / cohort / aggregate simulation]
  E --> F[Persistent regional state]
  B --> G[Procedural terrain rules]
  G --> H[Chunk / clipmap geometry]
  E --> I[Visual representation selection]
  H --> I
  I --> J[Per-object LOD and instancing]
  B --> K[Lighting and media fields]
  E --> K
  K --> L[Probe / voxel / bounded volume rendering]
  J --> M[Godot scene presentation]
  L --> M
```

This is a proposal to test against existing Seedrift architecture, not an instruction to create parallel managers. Before implementation, inspect the current PlanetSampler, PlanetaryWorld, PlanetaryClipmap, ecosystem director, save normalization, coordinate authority and renderer path.

### 4.1 Three representation tiers

| Tier | State representation | Update policy | Example |
|---|---|---|---|
| Active individual | Agent with behavior and local state | Frequent, bounded by active region | Organism near player |
| Cohort / patch | Population count, size distribution, average needs, local interactions | Periodic or event-driven | Colony in a nearby habitat |
| Aggregate field | Density, biomass, nutrient, moisture/thermal/chemical values | Coarse grid, region update or solver | Distant ecosystem and broad nutrient field |

Promotion and demotion must preserve mass, energy, population counts and relevant distributions within defined tolerances. Visual LOD must not silently change ecological truth.

### 4.2 Event-driven recomputation

Use dirty-region tracking for derived data:
- Terrain rule changes invalidate only intersecting chunks.
- A population change invalidates only the relevant patch, neighborhood and connected graph edges.
- A light-emitter change invalidates nearby probes/lighting cells, with bounded propagation.
- A player focus change adjusts representation quality without rebuilding authoritative ecology.
- Save only authoritative state and required deterministic seeds; derived meshes, caches and probe data should be rebuildable unless profiling proves persistence is necessary.

### 4.3 Compatibility renderer constraint

The current project renderer is Godot 4.3 Compatibility. Patent disclosures involving compute-heavy GPU pipelines, voxel GI, MPM or advanced probe updates are not evidence that the existing renderer supports them. Any such option requires a separate technical spike, renderer/API feasibility check and device benchmark. Prefer a CPU/Compatibility-safe fallback for essential gameplay and visuals.

## 5. Patent-inspired implementation candidates, ranked

| Candidate | Expected value | Complexity | Recommendation |
|---|---:|---:|---|
| Deterministic rule evaluator + region cache | Very high | Medium | Prototype first |
| Habitat suitability masks + rule-based population placement | Very high | Medium | Prototype after inspecting current biome data |
| Individual/cohort/aggregate simulation tiers | Very high | High | Architecture study and bounded prototype |
| Importance-based visual LOD with hysteresis | Very high | Medium | Prototype in a representative scene |
| Sparse ecological connectivity graph | High | Medium | Validate against current ecosystem model |
| Spatially binned particle/field updates | High | Medium-high | Profile current simulation first |
| MPM for bounded hero materials | Medium-high | Very high | Optional research spike only |
| Sparse radiance probes / voxel GI | High visual value | Very high | Compare alternatives; not current default |
| Dynamic indirect-light dirty regions | Medium-high | High | Prototype only after lighting baseline |

## 6. Experiments and acceptance criteria

No patent-inspired technique should be adopted on the strength of a patent document alone.

1. **Rule terrain experiment:** generate identical seeded regions repeatedly; compare hashes, seam continuity, rule trace and generation time.
2. **Population placement experiment:** check suitability violations, minimum spacing, density gradients, boundary artifacts and deterministic reproducibility.
3. **LOD experiment:** compare frame time, draw calls, memory, visible quality and transition stability across camera movement and hardware tiers.
4. **Ecology hierarchy experiment:** compare individual-agent baseline against cohort/aggregate model for population, biomass, nutrient and energy conservation.
5. **Particle locality experiment:** profile spatial sorting, mapping, update and memory bandwidth independently; test mapping-rebuild frequency against error.
6. **Lighting cache experiment:** measure probe update cost, cache memory, temporal lag, light leakage and response to moving emitters.
7. **Renderer compatibility experiment:** test every proposed GPU path on the project's actual Compatibility renderer and fallback hardware.

Report p50/p95 frame time, CPU/GPU time, peak memory, entity/particle counts, active chunk count, cache hit rate, simulation error, and deterministic replay result. Record hardware, driver, renderer, resolution, build mode and scene seed.

## 7. Patent and licensing due diligence checklist

Before a patent-inspired feature is shipped commercially:
- Identify the complete patent family, continuations, divisionals, PCT national-phase applications and relevant jurisdictions.
- Read the **claims**, not only the abstract or description.
- Check current legal events and maintenance/renewal status in official national registers (for example USPTO Patent Center, WIPO PATENTSCOPE, EPO Register and relevant national offices).
- Review prosecution history, cited prior art, assignments, licenses and litigation where relevant.
- Map each potentially relevant claim element to the proposed implementation; document differences and independent design choices.
- Keep implementation provenance: original design notes, code authorship, dependency licenses, research citations and test history.
- Obtain qualified patent counsel's FTO advice before commercial distribution if a plausible claim overlap is identified.

Patent expiry/status is territorial. A US status does not settle Philippine, European, Japanese, Chinese or other national rights. A PCT publication is not itself a single worldwide enforceable patent.

## 8. Research limitations and next work

This is a targeted landscape review, not an exhaustive search. It is weighted toward English-language patent records discoverable through Google Patents and public scholarly records. It does not include a complete classification search, all family members, official file-wrapper review, legal claim construction, or FTO opinion.

Next research passes should search:
- Procedural planet/cube-sphere terrain and clipmap streaming.
- Large-scale agent-based ecological simulation, population aggregation and conservation-preserving LOD.
- GPU cellular automata, sparse voxel fields, particle-grid coupling and asynchronous simulation.
- Real-time ocean/underwater rendering, light transport and bio-inspired optical materials.
- Event-driven simulation scheduling and deterministic rollback/replay.
- Memory streaming, world partitioning, hierarchical spatial indexes and cache invalidation.

## 9. References

### Patent records
1. Sommers, A. *Rule-based procedural terrain generation*. US20050264567A1; grant US8115765B2. https://patents.google.com/patent/US20050264567A1/en
2. *Terrain generation and population system*. US20240249472A1. https://patents.google.com/patent/US20240249472A1/en
3. *Virtual area generation and manipulation*. US10115240B2. https://patents.google.com/patent/US10115240B2/en
4. Sun, Q. et al. *Delivering a virtual environment with dynamic level of detail per object*. US20230132642A1; grant US11941747B2. https://patents.google.com/patent/US20230132642A1/en
5. Fei, Y. & Gao, M. *Real-time simulation using material point method on graphics processing units*. US11966999B2. https://patents.google.com/patent/US11966999B2/en
6. Ceva, M. et al. *Method for simulating a digital twin- and virtual population-based ecosystem*. WO2024028252A1. https://patents.google.com/patent/WO2024028252A1/en
7. *Voxel-lighting rendering method and apparatus*. WO2024148928A1. https://patents.google.com/patent/WO2024148928A1/en
8. *Light update method and apparatus for virtual scene*. US20250218111A1. https://patents.google.com/patent/US20250218111A1/en
9. *Systems and methods for modeling and simulating reactive transport in porous media*. US20250216581A1, application 19/002,290. https://patents.google.com/patent/US20250216581A1/en
10. *Chemistry informed machine learning for reactive transport simulations of subsurface systems*. US20260331232A1, application 19/640,010. https://patents.justia.com/patent/20260331232

### Peer-reviewed and scientific literature
11. Gao, M. et al. (2018). *GPU Optimization of Material Point Methods*. ACM Transactions on Graphics 37(6). https://doi.org/10.1145/3272127.3275044
12. Buckland, E., Nguyen, V.P. & de Vaucorbeil, A. (2024). *Easily porting material point methods codes to GPU*. Computational Particle Mechanics 11, 2127–2142. https://doi.org/10.1007/s40571-024-00768-1
13. DeAngelis, D.L. & Yurek, S. (2017). *Spatially explicit modeling in ecology: A review*. Ecosystems 20, 284–300. https://doi.org/10.1007/s10021-016-0066-z
14. *Spatial simulation: A spatial perspective on individual-based ecology—a review* (2017). Ecological Modelling 350, 30–41. https://doi.org/10.1016/j.ecolmodel.2017.01.017

### Patent search resources
- Google Patents: https://patents.google.com/
- WIPO PATENTSCOPE: https://patentscope.wipo.int/
- USPTO Patent Center: https://patentcenter.uspto.gov/
- USPTO Patent Center status guidance: https://www.uspto.gov/patents/apply/checking-application-status/check-filing-status-your-patent-application
- EPO Espacenet: https://worldwide.espacenet.com/
- Google Scholar query — GPU MPM: https://scholar.google.com/scholar?q=GPU+material+point+method+simulation
- Google Scholar query — spatial ecology and individual-based simulation: https://scholar.google.com/scholar?q=spatially+explicit+individual+based+ecological+simulation
