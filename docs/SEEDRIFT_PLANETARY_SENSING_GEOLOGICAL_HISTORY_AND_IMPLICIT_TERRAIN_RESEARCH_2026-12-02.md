# Seedrift Research: Planetary Sensing, Geological Reconstruction and Voxelless Editable Terrain

**Date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Engine target:** Godot 4.3, Compatibility renderer  
**Branch:** `feature/biome-ground-cover-instancing`  
**Status:** Research and architecture proposal. This document does not claim runtime implementation, tests, profiling, or scientific validation.

## Executive decisions

This research consolidates the sensing and planetary reconstruction work that followed the molecular-spectroscopy study, plus the low-end terrain representation decision.

1. **Separate world truth from observations.** Terrain, material, climate, geology and chemistry remain authoritative simulated state. Radar, lidar, cameras and spectrometers produce instrument-dependent observations; retrieval produces uncertain inferences and must not silently overwrite truth.
2. **Treat radar echoes as ambiguous physical returns, not object labels.** A return depends on dielectric contrast, conductivity/loss, roughness, incidence angle, polarization, layering, propagation and geometry. Multiple subsurface structures can produce similar traces.
3. **Use lidar for geometric range constraints, not material certainty.** Point clouds require calibration, pose, beam divergence, reflectance/intensity response, occlusion and uncertainty. Surface reconstruction must preserve confidence and sampling gaps.
4. **Use photogrammetry as a confidence-aware reconstruction pipeline.** Stereo/SfM/MVS should retain camera calibration, pose uncertainty, feature tracks, reprojection residuals, occlusion and scale ambiguity. Fuse with lidar/radar only through explicit uncertainty-aware registration.
5. **Prefer geological history as the causal source of terrain.** Present-day relief should emerge from tectonics, volcanism, impacts, erosion, sedimentation, hydrology, glaciation/cryovolcanism and mass wasting, with event chronology and cross-cutting relationships.
6. **Reject triangle-primary and dense-voxel-primary editable terrain.** The preferred direction is a sparse hierarchical implicit terrain authority: analytic signed-distance fields (SDFs) for baseline forms, sparse localized editable distance-field patches, a spatial hierarchy for empty-space rejection, and adaptive derived surface/collision caches. Triangles may remain disposable render/collision proxies; they are not the authoritative editable representation.
7. **Make all fidelity tiers measurable.** The current low-end target is a provisional 4-core x86-64 PC, 8 GB RAM, integrated GPU, 720p, adaptive 30–60 FPS, balanced CPU/GPU/storage priorities. Proposed budgets below are engineering targets, not measured results.

## 1. Observation architecture: truth, signal, measurement and inference

Use a strict pipeline:

`latent world state -> physical interaction -> propagation -> sensor/instrument response -> raw observation -> calibration -> retrieval -> inferred result`

A radar, lidar, camera or spectrometer must never read the world and directly emit a perfect semantic answer. Each observation records:
- target/time/position and coordinate frame;
- sensor configuration, wavelength/frequency, pulse/illumination, aperture and pointing;
- propagation medium and environmental state;
- calibration version, detector state and acquisition settings;
- raw or minimally processed samples;
- noise, saturation, missing returns and detection limits;
- processing/retrieval version, uncertainty and alternate hypotheses;
- provenance links to source observations and world-generation version.

Keep raw observations immutable. Derived products are reproducible caches keyed by source observation IDs and model versions. A retrieval may update a separate knowledge/evidence layer; any assimilation into world state must be an explicit, auditable transaction.

## 2. Radar and subsurface sounding

### 2.1 Physical interpretation

Radar transmits electromagnetic energy and records returned energy as a function of time/frequency, antenna geometry and polarization. Echoes arise from dielectric contrasts and boundaries, not uniquely from named objects. Relevant controls include:
- complex permittivity and dielectric loss/conductivity;
- frequency-dependent attenuation and dispersion;
- interface orientation, roughness and reflectivity;
- incidence angle, polarization and antenna pattern;
- layer thickness, buried geometry and multiple reflections;
- surface clutter, volume scattering and coherent speckle;
- instrument bandwidth, pulse shape, timing jitter and receiver noise.

For a simplified low-loss medium, propagation speed is approximately (v approx c/sqrt{epsilon_r'}), and a two-way travel-time estimate gives depth (d approx vt/2). This is only a first-order conversion: dispersive/lossy media, uncertain permittivity, oblique paths, rough interfaces and multiple scattering broaden or bias the estimate. Report depth as a distribution/range when dielectric properties are uncertain.

### 2.2 Proposed model layers

- **RadarMaterialResponse:** complex permittivity, conductivity/loss, dispersion domain, temperature/pressure validity and provenance.
- **RadarPropagation:** path attenuation, phase delay, dispersion and medium transitions.
- **RadarSceneResponse:** interface reflection, roughness scattering, volume scattering and geometric visibility.
- **RadarInstrument:** waveform, centre frequency/bandwidth, antenna pattern, polarization, sampling and receiver noise.
- **RadarObservation:** immutable raw trace/IQ data plus acquisition metadata.
- **RadarRetrieval:** candidate interfaces/layers, depth intervals, confidence, ambiguity and residuals.

Do not represent radar as a universal underground scanner. Surface radar, ground-penetrating radar and orbital sounding have different frequencies, geometries, footprints and resolution limits. Use body- and mission-specific configurations. Avoid inventing a buried cavity, water table or ore body from a single echo.

### 2.3 Validation cases

Synthetic homogeneous half-space; single dielectric interface; multiple horizontal layers; dipping interface; rough boundary; lossy wet regolith; conductive saline/briny layer; ice-rock interface; surface clutter; two different subsurface models with similar returns; calibration drift; missing/attenuated deep return; and deterministic replay. Validate travel-time, attenuation, resolution and uncertainty against analytic or higher-fidelity reference cases.

## 3. Lidar and terrain observation

Lidar estimates range from emitted and returned light. It provides geometric samples, not a complete surface and not an unambiguous material identity.

A return depends on range, beam divergence, incidence angle, target reflectance, wavelength, atmospheric attenuation, footprint, pulse shape, detector threshold and occlusion. Multi-return systems can detect canopy/overhang structure but may miss low-reflectance or occluded surfaces. Intensity must be calibrated before using it as a material cue.

### 3.1 Data flow

1. Generate rays/scan pattern from calibrated sensor pose.
2. Intersect the current scene/terrain representation.
3. Apply atmosphere and target reflectance/return probability.
4. Simulate range timing, beam footprint, noise, dropout and intensity response.
5. Store raw returns with sensor pose and calibration.
6. Register scans using known pose or uncertainty-aware alignment.
7. Produce point clouds, occupancy/confidence samples and derived surface patches.
8. Keep holes and low-confidence regions explicit rather than filling them as fact.

### 3.2 Terrain authority boundary

The existing `PlanetSampler` remains the deterministic source of baseline planetary signals and the `PlanetaryWorld` remains the shared cyclic-coordinate authority. Lidar must observe that world through an observation operator; it must not become a second terrain generator. A later terrain reconstruction or edit can be proposed from observations only through a versioned, provenance-tracked edit transaction.

## 4. Photogrammetry and multi-sensor reconstruction

Photogrammetry reconstructs geometry from overlapping images. For rectified stereo, the first-order depth relation is (Z=fB/d), where (f) is focal length, (B) is baseline and (d) is disparity. Depth uncertainty grows rapidly as disparity becomes small; calibration and pose errors propagate into the result.

A defensible pipeline includes:
- intrinsic calibration and lens distortion;
- exposure, rolling-shutter and timestamp metadata;
- feature detection/matching and outlier rejection;
- camera pose estimation and bundle adjustment;
- stereo correspondence or multi-view stereo;
- triangulation, confidence and reprojection residuals;
- occlusion and textureless-region handling;
- scale recovery from a known baseline/control point;
- surface reconstruction and texture projection as derived products.

Do not treat a dense mesh as truth. Preserve the source images, camera poses, feature tracks and uncertainty. A mesh/point cloud is a derived reconstruction that can be regenerated.

### 4.1 Fusion with lidar and radar

Fuse only after coordinate-frame registration and uncertainty characterization. Lidar can constrain visible surface geometry; photogrammetry can densify textured visible surfaces; radar can constrain selected subsurface interfaces. These modalities do not measure the same physical quantity. Use a probabilistic factor/constraint graph or weighted local estimator with covariance, robust outlier handling and explicit modality provenance. Do not average incompatible values or use radar depth as a surface point.

## 5. Geological-history-driven planetary terrain

The terrain should be the accumulated result of causal geological processes, not a collection of unrelated noise layers. The existing seeded spherical plate model in the branch is a useful deterministic baseline for plate-boundary signals and relief. The research extension below is a time-evolving geological-history layer, not a claim that the current runtime already solves mantle convection or reconstructs geological epochs.

### 5.1 Causal hierarchy

- **Planetary initial conditions:** mass, radius, gravity, bulk composition, water/volatile inventory, heat sources, formation age and rotation.
- **Interior state:** mantle/core thermal state, density structure, rheology, melt fraction and heat transport.
- **Lithosphere/crust:** thickness, strength, buoyancy, composition, hydration and thermal age.
- **Tectonic regime:** mobile-lid, stagnant-lid, episodic-lid, squishy/plutonic lid or localized block tectonics, selected from body properties rather than a universal Earth-like assumption.
- **Plate and boundary geometry:** spherical plates with angular velocities; divergent, convergent and transform boundary zones; subduction, rifting, collision, shear and distributed deformation.
- **Fault network:** sparse persistent graph of fault segments with orientation, slip sense, activity, age and mechanical properties.
- **Magmatism/volcanism:** melting, melt extraction, dikes/sills, magma storage, eruption, lava/tephra emplacement and volcanic gases.
- **Surface evolution:** impact modification, uplift/subsidence, erosion, sediment transport/deposition, weathering, hydrology, glaciation, mass wasting and cryovolcanic processes where applicable.
- **Chronology and archive:** ordered events with causal parents, affected regions, material provenance and cross-cutting constraints.

### 5.2 Reduced-order interior model

Do not start with a full 3D mantle fluid solver. Begin with coarse regional thermal state and bounded fluxes. A reference heat equation is:

```
rho * cp * dT/dt = div(k * grad(T)) + H
```

where density, heat capacity, conductivity and internal heating must be body/material dependent. The runtime model can approximate this using a small regional graph with conductive exchange, parameterized convective/upwelling/downwelling tendencies and heat-flux boundaries. Detailed thermochemical convection is an offline/reference tier.

Candidate regional state fields:
- mantle temperature and thermal anomaly;
- upwelling/downwelling tendency;
- surface/basal heat flux;
- melt fraction and melt production potential;
- crustal/lithosphere thickness and strength;
- tectonic regime and boundary activity;
- volcanic/tectonic event rates and last-event epochs.

These are state estimates with explicit units, bounds, provenance and calibration domain, not arbitrary sliders. Couple energy and mass transfers through ledgers.

### 5.3 Spherical kinematics and boundaries

Represent a plate by a spherical polygon/region and angular velocity vector (omega). At position vector (r), the local velocity is (v=omega	imes r). Relative velocity between adjacent plates resolves into normal and tangential components at the boundary to classify divergence, convergence and transform motion. Boundary classification should include uncertainty and transition width; a nearest-plate label alone creates artificial hard seams.

Fault activation may use a simplified frictional criterion such as:

```
tau >= cohesion + friction_coefficient * (normal_stress - pore_pressure)
```

This is a threshold model, not a full stress solver. Track stress regime, effective normal stress, pore pressure, orientation and slip history; do not spawn earthquakes from arbitrary random timers.

### 5.4 Event-sourced surface history

Geological events should be deterministic and chronologically ordered. An event records type, epoch, source process, spatial footprint, material/energy/mass deltas, parent events, confidence and generation version. Cross-cutting relationships constrain relative age: a dike cuts older units; a fault offsets prior layers; an impact crater truncates older deposits; later sediment buries earlier surfaces.

Use the event history to derive current fields and material layers. Store sparse deviations and event records rather than a dense history per terrain sample. Preserve old generation versions so old saves can regenerate the same baseline.

## 6. Voxelless editable terrain: sparse hierarchical implicit fields

### 6.1 Decision

The preferred editable representation is **not triangle-primary and not a dense voxel grid**. Use a hybrid multiresolution model whose authoritative local solid boundary is an implicit signed-distance field (SDF).

- Planet-scale baseline: analytic spherical/ellipsoidal form plus deterministic low-frequency regional fields.
- Regional scale: tiled hierarchical fields for elevation, material, geology, hydrology and deformation.
- Local editable scale: sparse SDF patches for caves, tunnels, arches, overhangs, cliffs, excavations and constructed terrain.
- Independent small objects: retain ordinary meshes/instances where they are genuinely separate props.
- Derived geometry: generate adaptive surface patches (for example dual contouring or another bounded extraction method) only near the camera/active region.
- Collision: maintain a separate small near-player collision representation, updated only for dirty local patches.

SDF value is signed distance (or a documented conservative distance bound) to the nearest surface. Composition operations can represent union, intersection and subtraction; smooth blends must be bounded and must not silently erase thin structures. Analytic primitives and domain-deformed fields cover broad forms; sparse edit records override only affected regions.

### 6.2 Why this is preferable

- Triangles are excellent render primitives but poor authoritative edit history: repeated cuts/booleans and remeshing create topology churn, cracks, and expensive global rebuilds.
- Dense voxels make arbitrary topology easy but spend memory on empty space and create a large persistent grid even when edits are sparse.
- SDFs represent caves and overhangs without a height-field restriction, support composable edits and can be regenerated deterministically.
- A hierarchy allows empty-space rejection and local work; an adaptive surface cache avoids ray marching every screen pixel and avoids rebuilding the entire planet.
- The SDF is the editable truth; extracted triangles are disposable render/collision caches and can be rebuilt at the required detail.

This is a hybrid architecture, not a claim that triangles disappear from the GPU. Rasterization and physics may still consume derived meshes or simplified collision proxies.

### 6.3 Runtime algorithm

1. Query the spatial hierarchy for candidate field nodes.
2. Reject empty or unchanged nodes using conservative bounds.
3. Evaluate analytic baseline plus sparse local edit operations.
4. Mark only intersected surface-cache tiles dirty.
5. Schedule cancellable, bounded extraction jobs on 1–2 workers.
6. Publish completed cache tiles only if their world/edit version is still current.
7. Update local collision independently at a lower resolution and only inside the player collision bubble.
8. Retire old cache resources safely after they are no longer referenced.

Avoid full-screen ray marching, dense planet-wide voxels, a mandatory compute-shader path, and synchronous large-region remeshing. Compatibility/Mobile rendering must have a supported fallback. The cache must never become the only copy of an edit.

### 6.4 Persistence

Persist:
- planet seed and generation version;
- sparse edit operations/patches with stable IDs, coordinates, parameters and operation order;
- optional compressed snapshots for heavily edited regions;
- per-patch schema/version and material/geology references.

Regenerate untouched baseline deterministically. Use a sparse journal with periodic region snapshots; do not serialize every derived triangle or every empty field cell. Validate finite values, operation bounds, patch ownership and version compatibility before applying edits. A corrupt edit must not poison the entire planet load.

## 7. Provisional low-end technical budgets

Target profile: 4-core x86-64, 8 GB RAM, integrated GPU, 1280x720 reference resolution, adaptive 30–60 FPS. These are proposed budgets to instrument and revise on representative hardware.

| Area | Initial target |
|---|---:|
| Frame time | 33.33 ms at 30 FPS; 16.67 ms at 60 FPS |
| Main-thread terrain work | <= 2 ms average; investigate any > 4 ms spike |
| Terrain working set total | 320–544 MB |
| Terrain field/metadata cache | 16–64 MB global metadata; 128–256 MB active regional cache |
| Local editable-field cache | 64–128 MB |
| Surface extraction cache | 96–160 MB |
| Collision cache | 32–64 MB |
| Temporary build buffers | 32–64 MB |
| Terrain worker count | 1–2 |
| Active-region update cadence | 5–10 Hz, with dirty/event-driven work preferred |
| Simulation/render distances | independent, adaptive tiers |
| Persistent world | deterministic baseline + sparse compressed edit journal |

The category ranges overlap in some proposed breakdowns and must be reconciled by measured peak allocation before becoming hard limits. The 320–544 MB total is an initial planning envelope, not a measured allocation. The broader project budget remains 2.5 GB steady RAM / 3 GB peak, with 384 MB reserved for active/streaming caches as a provisional system-level target. Do not add the terrain envelope blindly on top of the same cache allocation.

Track p50/p95/p99 frame and physics times, main-thread terrain time, worker queue age/depth, stale-job cancellation, active hierarchy nodes, SDF evaluations, dirty surface tiles, collision rebuild time, peak temporary bytes, cache hit rate, save size, load/reconstruction time and edit-journal growth. Software-renderer/headless timings are not representative integrated-GPU verdicts.

## 8. Integration with existing Seedrift architecture

- `PlanetSampler` remains the deterministic baseline for terrain/biome signals.
- `PlanetaryWorld` remains authoritative for spherical/cyclic coordinates and wraparound.
- `PlanetaryGeology` remains the current seeded tectonic boundary/relief model; a time-evolving interior and event-history layer must be introduced as a compatible extension, not a second unrelated geology authority.
- `PlanetaryClipmap` remains the playable local surface/collision owner until an implicit-field prototype proves the same collision and spawn invariants.
- Regional simulation remains responsible for bounded ecological/hydrological updates; scalar planetary fields must not become per-particle simulations.
- Observation services read world state but do not mutate it.
- SaveManager owns versioned persistence and must preflight new observation/edit/geology records before applying them.
- Rendering and collision consume derived caches; neither becomes the authoritative terrain source.

## 9. Implementation order and gates

1. **Schema and determinism:** typed units, coordinate frames, versioned field/observation contracts, deterministic seeds and replay.
2. **Radar observation prototype:** one calibrated pulse/trace path over analytic dielectric layers; uncertainty and ambiguity tests.
3. **Lidar observation prototype:** ray/return model over existing terrain and props; dropout, intensity and pose metadata.
4. **Photogrammetry prototype:** calibrated stereo pair and synthetic known geometry; reprojection/depth error envelope.
5. **Sensor fusion:** coordinate registration and covariance-aware combination, with incompatible observations kept separate.
6. **Geological event archive:** immutable event records and derived present-day regional fields; no full mantle solver yet.
7. **Reduced-order mantle/thermal graph:** conservative energy exchange and deterministic regional update.
8. **Implicit terrain vertical slice:** baseline SDF + one sparse subtractive cave patch + one additive deformation patch; compare output with current sampler and preserve spawn/collision.
9. **Adaptive surface/collision caches:** dirty-tile extraction, cancellation, version checks, near-player collision only.
10. **Persistence and migration:** sparse edit journal, deterministic reconstruction, malformed-record rejection and backward-compatible saves.
11. **Representative hardware profiling:** compare 720p integrated GPU and low-end CPU against the budgets before expanding scope.

Each stage needs analytic fixtures, deterministic replay, malformed-input tests, memory/queue instrumentation and a rendered compatibility capture. Do not mark research proposals as implemented. Do not claim low-end performance until measured on representative hardware.

## 10. Known limitations and explicit non-claims

- Radar depth is non-unique without dielectric/geometry constraints.
- Lidar cannot see through opaque material and has occlusion/dropout.
- Photogrammetry fails or degrades on textureless, repetitive, reflective or moving surfaces and depends on calibration/pose.
- Multi-sensor fusion can be confidently wrong if coordinate frames or correlated errors are ignored.
- A reduced-order tectonic/thermal model is not a mantle-convection solver or a calibrated planetary evolution model.
- SDFs do not remove all costs: field evaluation, extraction, collision, thin-feature preservation and cache invalidation need profiling.
- The proposed budgets are not measured results.
- This research does not implement sensors, a new terrain backend, geological event evolution, or new save schemas.

## 11. Related research already present on the branch

The molecular spectroscopy/chemical-sensing study is already committed and indexed separately:
- Research document: `docs/SEEDRIFT_PLANETARY_MOLECULAR_SPECTROSCOPY_CHEMICAL_SENSING_LABORATORY_MEASUREMENT_PHYSICS_AND_OBSERVATION_MODELS_RESEARCH_2026-12-02.md`
- Prior commit: `602af433874270a70a4d8f16ddce718041a06cd3` (document content), followed by master-plan index commit `6c211be69a6577aa39dcf6f0051c8806a0216788`.

That study already establishes Raman/LIBS/IR/XRD/XRF/mass-spectrometry complementarity, calibration, sample history, contamination, forward measurement models, retrieval uncertainty and evidence provenance. This document extends the observation architecture to radar, lidar and photogrammetry rather than duplicating that work.

The branch's existing `PlanetaryGeology` implementation already provides deterministic seeded spherical plates, boundary-motion signals and a restrained tectonic-relief contribution. The proposed mantle/thermal evolution, fault/event chronology and geology-driven terrain archive are research extensions, not claims about the current code.

---

**Status:** consolidated research and architecture guidance only. No runtime implementation, tests, audits, benchmarks, representative hardware measurements or scientific validation are claimed.
