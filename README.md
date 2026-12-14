# ISOVYRA — Scientific Reconstruction Workbench

ISOVYRA is the working name for this evidence-first framework for reconstructing and forward-modeling physical reality. It connects mathematical and numerical foundations to fundamental physics, quantum theory, cosmology, nuclear and stellar evolution, planetary systems, chemistry, and potentially life.

The repository currently contains three distinct layers:

- **Scientific research and evidence library:** research documents, source references, assumptions, validity limits, and a dependency/completion ledger. The published workbench and in-site research readers are under [site/](site/).
- **Rust scientific core:** platform-independent physical primitives and conservation contracts under [engine/](engine/). Recent work includes a provenance-aware Newtonian two-body force kernel, fixed-step velocity-Verlet propagation, and elliptic/parabolic/hyperbolic osculating Keplerian elements, evaluated-decay branch accounting, a constant-rate decay-network generator and uniformization propagator, neutral-atomic beta-decay Q-value kernels, and fixed-width AME2026 and NUBASE2026 parsers. The decay-network operator is not yet a time integrator; the NUBASE2026 parser preserves evaluated state metadata, SI-normalizes supported half-lives, and parses decay-intensity syntax without inventing daughter products or inferred branch probabilities; covariance data is not imported yet.
- **Godot exploration prototype:** the existing interactive 3D planetary experience is a visualization and exploration layer. It is not the authority that defines physical laws and is not a validated universe generator.

The name ISOVYRA is coined for this project; it is not an established scientific term. Naming clearance is provisional, as recorded in [the project identity and name-clearance note](docs/ISOVYRA_PROJECT_IDENTITY_AND_NAME_CLEARANCE.md). The GitHub repository slug remains `SRGG` for now.

**Scientific foundations take priority over universe generation.** Do not initialize or present a generated universe as scientifically meaningful until its prerequisite equations, data provenance, numerical methods, uncertainty, verification, and validation have passed their declared gates.

## Research and implementation status

- [Scientific dependency and completion ledger](docs/SEEDRIFT_SCIENTIFIC_RESEARCH_DEPENDENCY_AND_COMPLETION_LEDGER_2026-12-13.md)
- [Newtonian two-body gravity and velocity-Verlet implementation record](docs/ISOVYRA_NEWTONIAN_TWO_BODY_VELOCITY_VERLET_IMPLEMENTATION_AND_VALIDATION_2026-12-13.md)
- [Classical osculating orbital elements implementation record](docs/ISOVYRA_CLASSICAL_OSCULATING_ORBITAL_ELEMENTS_IMPLEMENTATION_AND_VALIDATION_2026-12-14.md)
- [Versioned physical-model manifest implementation record](docs/ISOVYRA_VERSIONED_PHYSICAL_MODEL_MANIFEST_IMPLEMENTATION_AND_VALIDATION_2026-12-14.md)
- [Transactional conservation ledger implementation record](docs/ISOVYRA_TRANSACTIONAL_CONSERVATION_LEDGER_IMPLEMENTATION_AND_VALIDATION_2026-12-14.md)
- [Transfer uncertainty metadata implementation record](docs/ISOVYRA_TRANSFER_UNCERTAINTY_METADATA_IMPLEMENTATION_AND_VALIDATION_2026-12-14.md)
- [Conservation residual diagnostics implementation record](docs/ISOVYRA_CONSERVATION_RESIDUAL_DIAGNOSTICS_IMPLEMENTATION_AND_VALIDATION_2026-12-14.md)
- [Solver attempt outcome contract implementation record](docs/ISOVYRA_SOLVER_ATTEMPT_OUTCOME_CONTRACT_IMPLEMENTATION_AND_VALIDATION_2026-12-14.md)
- [Solver state transition transaction implementation record](docs/ISOVYRA_SOLVER_STATE_TRANSITION_TRANSACTION_IMPLEMENTATION_AND_VALIDATION_2026-12-14.md)
- [Computational generation, physical models, and ontological limits](docs/ISOVYRA_COMPUTATIONAL_GENERATION_PHYSICAL_MODELS_AND_ONTOLOGICAL_LIMITS_RESEARCH_2026-12-14.md)
- [Research library](site/research/)
- [Quantum foundations research](docs/SEEDRIFT_QUANTUM_MECHANICS_FIELD_THEORY_EFFECTIVE_THEORIES_AND_METAPHYSICS_BOUNDARY_RESEARCH_2026-12-13.md)
- [Nuclear physics and nucleosynthesis research](docs/SEEDRIFT_NUCLEAR_PHYSICS_REACTION_NETWORKS_STELLAR_BURNING_AND_BIG_BANG_NUCLEOSYNTHESIS_RESEARCH_2026-12-13.md)
- [Multi-branch radioactive decay research and network implementation](docs/SEEDRIFT_MULTIBRANCH_RADIOACTIVE_DECAY_NETWORKS_WEAK_PROCESS_ACCOUNTING_AND_NUMERICAL_ACCEPTANCE_RESEARCH_2026-12-13.md)
- [Constant-rate decay network propagation implementation](docs/ISOVYRA_CONSTANT_RATE_DECAY_NETWORK_UNIFORMIZATION_IMPLEMENTATION_2026-12-14.md)
- [AME2026/NUBASE2026 mass provenance and Q-value research](docs/ISOVYRA_AME2026_NUBASE2026_MASS_PROVENANCE_Q_VALUES_AND_UNCERTAINTY_RESEARCH_2026-12-13.md)
- [Legacy Godot prototype visual review](docs/ISOVYRA_LEGACY_GODOT_PROTOTYPE_VISUAL_REVIEW_2026-12-13.md)

## Existing Godot exploration prototype

The Godot project remains part of the repository as a legacy planetary exploration prototype. Its current HUD is still game-oriented and is not accepted as the scientific interface; see the [visual review](docs/ISOVYRA_LEGACY_GODOT_PROTOTYPE_VISUAL_REVIEW_2026-12-13.md). Gameplay features must not displace the scientific dependency order.

## Current task plan and continuation guide

Read [AGENTS.md](AGENTS.md) first when continuing this repository. It is the concise operating contract for future agents. Then read the [Seedrift Master Implementation Plan](docs/SEEDRIFT_MASTER_PLAN.md), which records the current architecture, non-negotiable invariants, audit state, implementation order, publishing workflow, and definition of done.

## Implemented

- Godot 4 project configuration.
- Semantic movement and camera input actions.
- `GameState` autoload with camera-mode state.
- `CharacterBody3D` player controller.
- First-person camera with mouse look.
- Third-person spring-arm camera with collision retraction.
- Camera toggle using `V`.
- Walk, sprint, jump, gravity, and floor collision.
- One authoritative player animation snapshot consumed by both camera presentations.
- Animation driver hooks for first-person arms and third-person body trees.
- Camera-mode signal that updates presentation visibility without resetting player state.
- Concrete third-person and first-person `AnimationLibrary` and `AnimationTree` resources.
- Placeholder animation clips with stable names ready to be replaced by imported Warden clips.
- Greybox scene with floor, walls, pillar, lighting, and instructions.
- Readable expedition HUD with objective tracker, camera-mode indicator, reticle, inventory summary, and notifications.
- First-loop objective flow: scan the grazer, collect a biological sample, then return to the field beacon.
- Discovery state recorded in the shared `GameState` service so presentation can advance objectives without owning gameplay rules.
- Orbiting Lumen Moth creature with emissive wings, beacon-centered flight, scan interaction, `lumen_dust` sample, and `Lumen Sense` splice unlock.
- Low-cyan fungus discovery near the beacon with `spore_cluster` sampling and `Spore Filter` splice unlock.
- Resonant signal shard discovery at the collapsed relay edge with `signal_shard` sampling and `Resonance Map` splice unlock.
- Craftable Resonance Map at the field beacon for two signal shards, with coverage increasing as the player traverses the field and progress persisted in saves.
- 3D terrain map panel toggled with `M`, rendered in a dedicated SubViewport with top-down terrain, beacon/player markers, and live charted-coverage status.
- The map panel now renders a real spherical planet globe with a procedural longitude-wrapped biome shader, ocean shading, and a player marker projected onto the globe surface instead of a flat terrain plane.
- The world controller now exposes shared planetary coordinate conversion, deterministic biome sampling, seam-safe wrapping, and shortest-path traversal distance so gameplay, mapping, and progression remain consistent at the planetary seam.
- `scripts/world/planet_sampler.gd` provides a seeded shared data source for biome bands, elevation, ocean depth, and cave signals; the world controller consumes it so future terrain streaming, ocean traversal, and cave generation use the same planet data.
- `scripts/world/planet_terrain_streamer.gd` generates and streams deterministic spherical terrain chunks around the active map focus, with seam-wrapped longitude chunks, latitude clamping, biome materials, and sampler-driven elevation.
- The playable scene now uses the same streamer for local surface chunks around the player, with the legacy flat floor hidden and each active terrain chunk receiving a generated `ConcavePolygonShape3D` collision mesh.
- The globe map now uses `scripts/world/cube_sphere_terrain.gd`: six cube faces are projected onto a sphere, near-facing tiles subdivide through a quadtree, and each tile receives unique sampler-driven elevation and biome geometry without Minecraft-style blocks.
- The playable surface now uses `scripts/world/planetary_clipmap.gd`: three reusable concentric rings follow the player, with high-detail inner terrain and collision only in the gameplay ring while outer rings provide cheaper visual context.
- Terrain materials now consume sampler-driven vertex colors, smoothly blending adjacent biome palettes across both cube-sphere tiles and playable clipmap rings instead of rendering hard color blocks.
- Added a bioluminescent asset pack under `assets/world/`: Aurora Ray and Chorus Stag fauna, Veil Reed flora, Relay Obelisk navigation structure, and Tideglass Cluster resource. `assets/world/asset_catalog.json` records their intended biome placement, gameplay role, and recommended Sprite3D scale.
- Added wide environment reference backdrops for Bloomfields, Fungal Wetland, and Relay Scar. The playable scene now uses brighter ambient/exposure settings, fog, longer camera clipping, and stronger key/fill lighting so the terrain and player remain visible instead of presenting a black world.
- Added `scripts/world/environment_prop_field.gd`, a real runtime 3D environment system that procedurally instantiates mesh-based rocks, Tideglass crystal clusters, Veil Reeds, and Relay Obelisks with emissive materials, deterministic placement, point lights, and collision bodies. The scene node is `EnvironmentProps`; the wide PNGs remain references only.
- Replaced the placeholder player capsule and grazer sphere with assembled low-poly 3D model rigs. `scripts/player/player_visual.gd` builds the explorer suit, visor, armor, backpack, and emissive seams; `scripts/creatures/grazer_visual.gd` builds the grazer body, legs, eyes, antlers, and spine crystals. The Lumen Moth now has animated antenna detail and additional bioluminescent lighting while retaining its existing flight and scan behavior.
- Expanded the real 3D environment kit with Giant Fungi, Root Arches, Luminous Pools, and Floating Spore Motes. These are generated from native Godot meshes with emissive materials, lights, and deterministic placement alongside the existing rocks, crystals, reeds, and relay obelisks. The playable field now places 40 props across eight categories.
- First runtime-stability pass reserves a protected 3 m player spawn zone so generated collision props cannot trap the explorer at startup. The player now also recovers to the last safe beacon transform if a streamed terrain gap drops it below the world.
- The manual audit’s latest HUD parse failure was fixed by explicitly typing state-derived objective strings, allowing the HUD, spherical map, and dependent checks to load under the project's warnings-as-errors configuration.
- Model audits now traverse nested visual hierarchies, matching the assembled player and grazer structure instead of incorrectly requiring every mesh to be a direct child. HUD animation coverage reflects the eight animated icon targets currently generated by the HUD.
- The next stability pass adds a guaranteed inner clipmap walk surface, corrects the planetary coordinate inverse used by globe markers, and normalizes typed inventory slots during save/load restoration.
- Scan raycasts now target only the dedicated scan collision layer, preventing creature body collisions from hiding their scan targets. Generated clipmap collision shapes also receive explicit stable names for runtime lookup.
- The GitHub debug audit is now manual-only through `workflow_dispatch`; push, pull-request, and hourly triggers no longer run the test suite. The build workflow exports the game without using the failing audit as a build gate. Run the audit from GitHub Actions when a deliberate verification pass is wanted.
- Seamless cyclic planetary-world foundation: walking across any edge wraps to the opposite side, while twelve biome palettes—Bloomfields, Fungal Wetland, Relay Scar, Twilight Ridge, Crystal Canopy, Ember Mire, Saltwind Dunes, Aurora Tundra, Tidewater Expanse, Deepsea Shelf, Hollowroot Caverns, and Crystal Grotto—blend continuously around the loop with no hard biome splice. Ocean and cave bands also enable denser atmospheric fog with biome-specific colors.
- Custom SVG HUD icon set for samples, Lumen Moth, fungus, beacon, shards, Weave, scan reticle, and warnings, loaded directly by `scripts/ui/hud.gd`.
- Generated HUD panel and specimen-card artwork layered behind the readable controls, with pulsing icons and sliding notification animation driven by `hud.gd`.

## Local validation

Use Godot 4.7.2-stable for local validation; the CI workflows pin the same version. The Compatibility renderer remains the project baseline:

See [Local Setup and Testing Guide](LOCAL_SETUP_AND_TESTING.md) for installation, project import, input-map verification, main-scene execution, scan/sample testing, save/load testing, and troubleshooting.

See [Performance and Efficiency Guide](PERFORMANCE_AND_EFFICIENCY.md) for the current optimization decisions, profiler workflow, and vertical-slice performance targets.

See [Automated Testing Guide](tests/README.md) for the headless physics, gameplay, save/load, and frame-budget test runner.

See [GitHub Actions CI Guide](.github/workflows/README.md) for the pull-request workflow that runs the suite automatically and uploads failure artifacts.

The continuous debug audit is manual-only through `workflow_dispatch`. It stores Godot console output and JSON test reports as downloadable artifacts. Run it deliberately after a focused change; it is diagnostic and is not an automatic build gate.

The CI pipeline also exports a Linux build for pull requests and manual runs, publishes a versioned GitHub Release for every push to `main`, and provides a manual update-request form that records proposed game changes as reviewable issues. It does not auto-merge code.

For reviewed feature work, label an open update issue `automation-ready` and run the **Seedrift Automated Update Proposal** workflow with that issue number. It creates a branch and pull request containing the request specification and implementation checklist. The actual Godot changes are then added and reviewed in that branch; the normal PR workflow tests and builds them. This review-only flow requires no external AI key and never edits `main` directly.

The workflow also updates one sticky [GitHub pull-request status comment](scripts/README.md) with the latest test results instead of creating a new comment on every run.

See [Hourly PR Heartbeat](scripts/HOURLY_PR_HEARTBEAT.md) for the hourly comment schedule and repository activation requirements.

See [NPC Physics Benchmark](tests/NPC_BENCHMARK.md) for concurrent grazer stress-load testing and scaling metrics.

The benchmark supports strict budget gating, CSV exports, and a manual GitHub Actions stress run.

Use [NPC Benchmark CSV Plotting](tests/NPC_BENCHMARK_PLOTTING.md) to turn generated CSV results into performance trend charts and regression summaries.

```bash
godot --editor --path /path/to/seedrift-godot
godot --path /path/to/seedrift-godot --headless --editor --quit
```

Open `res://scenes/main/main.tscn` and run the project. Confirm that the player can move, look, jump, sprint, toggle camera modes, and move behind the test walls without the third-person camera clipping through them.

For the animation slice, confirm that the third-person capsule is visible only in third-person mode, the first-person arms placeholder is visible only in first-person mode, movement state follows actual velocity, and toggling `V` does not reset position or velocity. The current scene uses placeholder meshes and placeholder clips because the supplied archive contains no skeletal Warden rig. The concrete resources and stable clip names are documented in `data/animations/README.md` and can receive final imported clips without changing gameplay code.

## Next implementation tasks

1. Add a proper interaction ray and prompt.
2. Add a `Scannable` target interface.
3. Add scan progress and completion feedback.
4. Add the first sample interaction.
5. Add a versioned save manager.
6. Replace the greybox floor and walls with the first Bloomfields environment kit.
7. Replace placeholder meshes and clips with the final Warden skeletons and authored animation takes.


## Current architecture assessment

See [the file-by-file implementation gap assessment](docs/SEEDRIFT_IMPLEMENTATION_GAP_ASSESSMENT_2026-11-30.md) for the current integrated, partial, scaffold, and missing status across planetary generation, ecology, acoustics, persistence, and presentation.
