# Planetary Observation, Geology, Geochemistry, and Multisensor Reconstruction

**Document state:** RESEARCH SYNTHESIS / PROPOSED ENGINEERING SPECIFICATION  
**Research date:** 2026-12-02  
**Target:** Seedrift / Kharon, Godot 4.3 Compatibility renderer, low-end PC, adaptive frame rate, balanced fidelity  
**Scope:** spectroscopy and chemical sensing; radar and microwave sensing; laser altimetry and lidar; photogrammetry, stereo, and structure-from-motion; planetary geology, tectonics, volcanism, and geological evolution; cross-sensor fusion and multiscale world representation.

> This document consolidates research findings and engineering proposals from the current research sequence. It does not claim that these systems are implemented, scientifically validated for Kharon, benchmarked on target hardware, or approved as canon. Existing Kharon canon and measured repository state remain authoritative.

## 1. Executive synthesis

A credible planetary simulator should not treat the world as a single mesh, a collection of decorative rocks, or a database of perfectly known material labels. It should maintain distinct but connected layers:

1. **Physical state:** terrain, geological structure, material composition, temperature, fluids, atmosphere, biological matter, and evolving processes.
2. **Observable state:** what a particular instrument can physically interact with at a given position, orientation, wavelength, bandwidth, footprint, and time.
3. **Measurement state:** the instrument's transfer function, detector response, noise, calibration, missing data, and measurement uncertainty.
4. **Reconstructed knowledge:** estimates inferred from observations, with confidence, resolution, provenance, and ambiguity.
5. **Presentation state:** the geometry, textures, effects, and labels currently needed to render the player's view.

These layers must not be collapsed. A material's true chemistry is not the same thing as a spectrometer's signal; a radar reflector is not a unique underground material; a lidar point cloud is not the terrain itself; a photogrammetric reconstruction is not ground truth; and a rendered rock is not necessarily the authoritative editable geological object.

The strongest overall direction is a **hybrid, hierarchical, field-first world model**. Use compact planetary-scale fields and geological history, regional tiled fields and feature graphs, local editable implicit or boundary representations where needed, and separate derived render/collision representations. Use instrument-specific forward models and uncertainty-aware retrieval. Run expensive reconstruction and geological evolution asynchronously or at coarse/event-driven rates, not every frame.

## 2. Evidence and canon policy

### 2.1 Evidence categories

Every statement and implementation ticket should be marked as one of:

- **Published evidence:** measured or derived results in a traceable scientific or technical source.
- **Repository fact:** directly verified in current source, tests, configuration, or CI artifacts.
- **Kharon canon:** explicitly established by the project's world bible.
- **Engineering proposal:** a candidate architecture or simplification that needs implementation and validation.
- **Unverified hypothesis:** a plausible explanation or target requiring a discriminating test.

Do not convert a research result from Earth, Mars, Europa, Titan, Venus, or the Moon into a Kharon fact without checking environmental compatibility. In particular, Kharon's established sunless rogue-planet setting and internal-energy constraints must not be overwritten by Earth-like solar seasons or assumed solar illumination. Any use of familiar planetary examples is comparative science, not a claim that Kharon shares their conditions.

### 2.2 No false precision

Numerical ranges in this document are instrument examples, simplified physical relationships, or preliminary engineering envelopes. They are not Kharon constants or measured Seedrift performance. Performance budgets are hypotheses until tested on representative low-end hardware. Do not present a proposed service list as an implemented architecture.

## 3. Unified observation model

All sensing systems should share a common conceptual pipeline:

`world state → instrument pose/configuration → target interaction → propagation → instrument transfer → detector response → noise/quantization → calibration → processing → retrieval → uncertainty/provenance`

A sensor observation should retain at least:

- sensor/instrument identifier and model version;
- acquisition time and world-state version;
- sensor pose, orientation, footprint, and coordinate reference;
- wavelength/frequency or spectral band, bandwidth, pulse duration, and sampling configuration;
- raw or minimally processed measurement where storage permits;
- calibration state and calibration reference;
- processing pipeline/version and parameters;
- retrieved values, units, spatial support, resolution, and uncertainty;
- quality flags, saturation, missing-data reasons, and known artifacts;
- links to the underlying physical target and prior observations, without asserting that inferred labels are ground truth.

A retrieval should be able to return **unknown**, **ambiguous**, or a set of candidate materials/structures. Do not force a single material label where the measurement is non-unique.

## 4. Spectroscopy, chemical sensing, and laboratory measurement

### 4.1 The forward model is the foundation

Chemical sensing must model the difference between latent composition and measured signal. The general chain is:

`sample composition and structure → excitation/illumination → interaction and propagation → instrument optics/electronics → detector response → noise → calibration → signal processing → chemical retrieval`

The signal depends on more than concentration: phase, crystal structure, grain size, temperature, pressure, hydration, mixtures, surface roughness, geometry, contamination, optical path, instrument response, and calibration all matter.

### 4.2 Complementary measurement families

- **Raman spectroscopy:** inelastic scattering provides vibrational fingerprints; fluorescence background, weak scattering, laser heating, grain/phase effects, and mixtures can complicate identification.
- **Laser-induced breakdown spectroscopy (LIBS):** laser ablation creates plasma and emission lines; results depend on matrix effects, plasma conditions, atmospheric environment, surface preparation, and calibration.
- **Infrared spectroscopy:** molecular vibrational absorption/emission can reveal bonds and mineral/volatile signatures; temperature, grain size, viewing geometry, and spectral mixing matter.
- **UV-visible spectroscopy:** electronic transitions, color centers, and optical properties; useful for some minerals and compounds but not a universal composition detector.
- **X-ray diffraction (XRD):** crystal structure and phase identification; amorphous materials, mixed phases, preferred orientation, and small sample sizes affect results.
- **X-ray fluorescence (XRF):** elemental composition near the sampled surface; matrix effects and detection limits must be retained.
- **Fluorescence/luminescence:** emission after excitation; distinguish biological emission from mineral fluorescence and instrument artifacts.
- **Mass spectrometry and gas chromatography:** molecular/elemental mass-to-charge or separated volatile composition; sample handling, fragmentation, adsorption, contamination, and calibration are central.
- **Evolved-gas analysis:** controlled heating or reaction releases gases for analysis; thermal history and reaction pathways affect interpretation.
- **Electrochemical sensing:** potential, current, conductivity, and redox response depend on electrodes, electrolyte, temperature, and reference calibration.

No single modality should be treated as a universal chemical truth source. Cross-validation between independent methods is more valuable than inventing a single omniscient scanner.

### 4.3 Sampling and contamination

Model sampling as an operation with provenance: sampled location and depth, tool contact, sample mass/volume, time, environmental conditions, container history, handling steps, and contamination risk. A collected sample should preserve a link to the in-world material and the measurement history. Laboratory measurements can differ from in-situ measurements because preparation changes hydration, temperature, pressure, grain structure, or volatile content.

### 4.4 Retrieval and uncertainty

Use calibrated libraries and candidate matching, not exact string lookup. Retrieval should expose candidate phases/elements, confidence or posterior probabilities, detection limits, spectral fit residuals, and unresolved alternatives. Library coverage gaps must produce uncertainty, not fabricated certainty. Instrument calibration drift, dark/background correction, detector saturation, wavelength registration, and reference standards should be explicit.

## 5. Radar, microwave sensing, and subsurface characterization

### 5.1 What radar measures

Radar measures returned electromagnetic energy after transmission and interaction with surfaces, interfaces, volumes, or objects. Echo strength and timing depend on dielectric contrast, conductivity, frequency, bandwidth, polarization, roughness, layering, scattering, geometry, antenna pattern, and propagation loss.

A bright echo does not uniquely identify a material or structure. Clutter and multiple reflections can resemble subsurface interfaces. Radar should therefore produce observations and candidate interpretations, not direct truth labels.

### 5.2 Physical quantities and simplified relations

For a low-loss, nonmagnetic medium, an approximate phase velocity is:

`v ≈ c / √ε′`

For a simple normal-incidence, two-way path through a uniform medium:

`d ≈ v t / 2`

These are first-order relations only. Real inversion must account for variable permittivity, conductivity, attenuation, refraction, roughness, finite bandwidth, antenna response, and multiple interfaces.

Complex permittivity and conductivity are frequency-dependent. A dielectric model should support dispersion and loss rather than storing a single universal constant. Temperature, porosity, density, salinity, ice fraction, grain size, and composition can all influence the response.

### 5.3 Radar families

- **Synthetic-aperture radar (SAR):** maps surface backscatter and geometry using platform motion and coherent processing.
- **Subsurface radar sounding:** uses lower frequencies and longer wavelengths to probe dielectric boundaries below the surface, subject to attenuation and clutter.
- **Bistatic radar:** separates transmitter and receiver geometry; useful for different scattering/reflectivity configurations.
- **Passive microwave radiometry:** observes thermal microwave emission and complements active radar by constraining dielectric/thermal properties.

Polarimetry can provide additional constraints on scattering geometry and material/surface structure, but it does not remove ambiguity by itself.

### 5.4 Processing and failure modes

The pipeline may include waveform acquisition, pulse compression, range calibration, antenna correction, clutter simulation/subtraction, SAR focusing, polarimetric decomposition, migration, radargram construction, and uncertainty estimation. Preserve raw and intermediate products when feasible.

Failure modes include surface clutter, sidelobes, multipath, volume scattering, low signal-to-noise ratio, attenuation, incorrect velocity assumptions, navigation error, and false layer picks. A detected reflector should carry depth uncertainty and alternative explanations.

### 5.5 Published planetary examples

Europa Clipper's REASON instrument provides a useful example of dual-frequency ice-penetrating radar: 9 MHz HF and 60 MHz VHF channels, with frequency-dependent tradeoffs in penetration and resolution. Published instrument descriptions report nominal vertical resolutions on the order of hundreds of metres for the lower-frequency channel and tens of metres for the higher-frequency channel under stated assumptions. These are mission/instrument examples, not proposed Seedrift sensor specifications.

Mars SHARAD/MARSIS studies demonstrate that surface clutter can mimic subsurface reflectors. Magellan radar work on Venus shows how radar backscatter and dielectric inference can constrain surface properties while remaining dependent on roughness and measurement geometry. Cassini RADAR observations of Titan illustrate the value and ambiguity of radar mapping through an optically opaque atmosphere.

## 6. Laser altimetry, lidar, and surface reconstruction

### 6.1 Measurement model

For a pulsed time-of-flight laser altimeter, the idealized range relation is:

`R = c Δt / 2`

Georeferenced surface position additionally requires instrument position, pointing, spacecraft/platform attitude, timing calibration, coordinate frame, and reference datum. Real returns are affected by pulse shape, footprint, surface slope, roughness, reflectance, atmospheric transmission, detector response, and background light.

A return is a measurement with finite footprint and uncertainty, not an exact point on a perfect surface.

### 6.2 Instrument examples and lessons

- **MOLA:** Mars Orbiter Laser Altimeter demonstrates global laser-altimetry mapping and the importance of orbit/pointing calibration.
- **LOLA:** the Lunar Orbiter Laser Altimeter uses a multi-beam arrangement; return energy and pulse spreading provide information beyond a single elevation value.
- **ICESat-2 ATLAS:** photon-counting lidar requires background-photon rejection and careful classification of signal photons.

These systems show that point density, footprint, pulse shape, photon statistics, and geolocation quality determine what can be reconstructed.

### 6.3 Distinct terrain concepts

Keep separate:

- planetary reference shape/datum;
- elevation and slope fields;
- geological surfaces and boundaries;
- material/roughness fields;
- observed point clouds or waveforms;
- reconstructed surface estimates;
- render geometry and collision geometry.

A height field is efficient for single-valued terrain but cannot represent caves, overhangs, tunnels, or multiple surfaces at one horizontal coordinate. A triangle mesh is a derived approximation, not the only possible world representation.

### 6.4 Recommended hybrid representation

Use a hierarchy:

1. compact planetary reference model and coarse global elevation;
2. regional multiresolution elevation/material tiles;
3. local editable surface representation;
4. sparse volumetric or implicit structures only where topology requires them, such as caves, overhangs, fractures, and tunnels;
5. separately derived render, collision, and sensor-intersection representations.

This is a proposal, not a claim that a particular non-triangle representation has already been selected or implemented. The authoritative editable representation should preserve topology and material semantics; triangle meshes can still be generated as a rendering/collision output where appropriate.

### 6.5 Geomorphometry and change

Derive slope, curvature, roughness, drainage, crater morphology, ridge/valley structure, and landform boundaries from scale-appropriate fields. Keep the spatial support and resolution of each derivative explicit. Geological change should update source fields and then invalidate only affected regional products, rather than rebuilding the entire planet.

## 7. Photogrammetry, stereo, structure-from-motion, and visual odometry

### 7.1 Stereo geometry

For rectified stereo under a simplified pinhole model:

`Z = f B / d`

where `f` is focal length in pixel units, `B` is baseline, and `d` is disparity. A simplified depth uncertainty relation is:

`σ_Z ≈ (Z² / (f B)) σ_d`

This shows why depth uncertainty grows rapidly with range and why baseline, image resolution, calibration, and correspondence quality matter.

### 7.2 Structure-from-motion and multiview reconstruction

A typical pipeline includes camera calibration, feature extraction, correspondence matching, relative pose estimation, sparse reconstruction, bundle adjustment, dense reconstruction, georeferencing, and quality assessment.

Bundle adjustment jointly refines camera poses and 3D points by minimizing reprojection error, normally with robust loss functions to reduce the effect of outliers. A monocular reconstruction has global scale/coordinate ambiguity unless constrained by known baselines, control points, ranging, inertial data, or other measurements.

### 7.3 Rover visual odometry and sensor fusion

Visual odometry estimates motion from image sequences. On a planetary rover, wheel odometry can be corrupted by slip; visual landmarks can detect or correct drift. Fuse camera, stereo, lidar, inertial, wheel, radar, and altimetry data only after respecting their distinct measurement semantics, coordinate frames, timestamps, and uncertainty.

Do not turn a radar subsurface reflector into an optical surface point. Do not fuse a camera-derived material label as if it were a direct chemical assay. A fused estimate should retain source observations and provenance.

### 7.4 Failure modes

Important failure cases include low-texture or repetitive surfaces, shadows, occlusion, moving objects, changing illumination, poor baseline, rolling shutter, lens distortion, pose drift, scale ambiguity, false matches, and incomplete reconstruction. Dynamic scene elements should be separated from static terrain before they contaminate a persistent map.

## 8. Planetary geology and long-term geological evolution

### 8.1 Geological regimes are conditional

Do not assume every world has Earth-like plate tectonics. Candidate regimes include mobile-lid, stagnant-lid, episodic-lid, plutonic-squishy-lid, and localized mobile-block behavior. The regime depends on planetary size/gravity, interior temperature, composition, radiogenic heat, water, surface conditions, lithosphere strength, crustal buoyancy, and mantle viscosity.

### 8.2 Interior thermal evolution

A reduced-order thermal model is more suitable for low-end runtime than a full three-dimensional mantle-convection solver. A useful reference relation is the Rayleigh number:

`Ra = (ρ g α ΔT D³) / (κ η)`

It expresses the competition between buoyancy-driven convection and viscous/thermal diffusion. It is not, by itself, a complete tectonic-regime predictor.

A simplified heat equation is:

`ρ cₚ ∂T/∂t = ∇·(k∇T) + H`

where density, heat capacity, conductivity, and internal heat production influence thermal evolution. Use coarse global or regional thermal state variables, calibrated scaling relations, and event-driven updates rather than per-frame volumetric simulation.

### 8.3 Lithosphere, crust, and tectonic structures

Where mobile-lid behavior is plausible, plate motion can be represented by angular velocity:

`v(r) = ω × r`

Boundaries should be spatial zones, not infinitely thin decorative lines. Divergent, convergent, and transform zones can produce ridges, trenches, arcs, basins, fault belts, and distributed deformation. Other tectonic regimes require different structural logic.

Fault activation can be approximated with a Mohr-Coulomb-style criterion:

`τ ≥ c + μ(σₙ − P_f)`

where shear stress, cohesion, friction, normal stress, and fluid pressure influence failure. This is a simplified criterion; real rock failure also depends on temperature, strain rate, mineralogy, pore structure, and fracture history.

### 8.4 Magmatism and volcanism

Volcanism should emerge from plausible melting and transport conditions: mantle upwelling, decompression melting, volatile-assisted melting, lithospheric extension, magma storage, and pathways through crustal weaknesses. Intrusive magmatism is important even when there is no surface eruption. Dikes, sills, plutons, altered aureoles, and hydrothermal systems can influence topography and chemistry.

### 8.5 Geological chronology and landform causality

Store geological events as a history with relative/absolute age estimates, spatial footprint, process type, affected units, and confidence. Cross-cutting relationships and superposition constrain relative chronology. Terrain should be derived from geological structures and subsequent processes, not generated as unrelated random mountains.

A causal chain is:

`planetary composition and heat → interior evolution → tectonic regime → crustal domains and deformation → faults/intrusions/volcanic systems → landforms → weathering, erosion, deposition, and alteration`

### 8.6 Surface processes and mineralogical evolution

A complete geological world also needs weathering and alteration pathways: dissolution/precipitation, oxidation-reduction, hydration/dehydration, thermal alteration, impact gardening, sediment transport, freeze-thaw where applicable, and fluid-rock interaction. These processes should be conditional on Kharon's actual temperature, pressure, fluid availability, atmosphere, and energy budget. Do not assume liquid water or Earth-like weathering everywhere.

## 9. Multisensor fusion and the knowledge model

### 9.1 Four linked but distinct states

Maintain four linked data domains:

- **World state:** what exists in the simulation.
- **Observation state:** what a sensor actually measured.
- **Knowledge state:** what the player or research system has inferred.
- **Visual state:** what is currently rendered.

A newly discovered geological feature should not instantly become fully identified. A player may observe a radar reflector, later acquire stereo imagery, then collect a sample and run spectroscopy. Each observation updates confidence without deleting contradictory evidence.

### 9.2 Fusion principles

- Normalize coordinate frames and timestamps before fusion.
- Preserve native sensor resolution and footprint.
- Model correlated errors; do not treat repeated measurements from the same source as independent evidence.
- Use uncertainty-aware data association and robust estimation.
- Keep conflicting observations and alternative hypotheses.
- Allow knowledge to become stale when the physical world changes.
- Distinguish missing data from a measured zero.
- Track calibration and processing provenance.

### 9.3 Suggested shared contracts

A generic observation record should include: observation ID, sensor ID/type, acquisition time, pose/frame, footprint/geometry, band/frequency, raw measurement reference, calibration ID, processing version, quality flags, retrieved values, units, covariance/uncertainty, and target association.

A reconstructed feature should include: stable feature ID, geometry/field reference, feature class candidates, spatial and temporal support, contributing observation IDs, uncertainty, provenance, confidence, and revision history.

## 10. Proposed Seedrift service boundaries

These are logical responsibilities, not a demand to create dozens of autoloads or runtime nodes.

### Physical and geological state
- Planetary material/composition registry.
- Dielectric and spectral property models.
- Geological unit and stratigraphic relation registry.
- Thermal evolution and tectonic-regime model.
- Plate/boundary/fault and deformation history.
- Magma, intrusion, and volcanic event model.
- Weathering, alteration, erosion, deposition, and fluid-rock interaction.

### Terrain and geometry
- Planetary reference frame and datum.
- Hierarchical terrain/field registry.
- Regional tile cache and invalidation scheduler.
- Sparse implicit/volumetric feature store for non-height-field topology.
- Surface/material field and geological feature registry.
- Derived render/collision geometry builders.
- Terrain change journal and persistence.

### Observation and reconstruction
- Instrument configuration/calibration registry.
- Sensor pose and footprint solver.
- Spectral forward model and retrieval.
- Radar propagation, scattering, clutter, and reconstruction.
- Lidar waveform/return and georeferencing.
- Camera calibration, stereo, SfM, and visual odometry.
- Cross-sensor data association and uncertainty-aware fusion.
- Knowledge/provenance ledger and research-analysis interface.

Prefer a small number of cohesive managers with data-oriented records over one node/service per scientific concept. Introduce a subsystem only when a real integration boundary or test requirement justifies it.

## 11. Low-end performance and storage strategy

### 11.1 Operating principles

- Precompute geological history and planetary-scale classifications during world generation or loading.
- Keep global data compact and regional data sparse.
- Update geology at geological/event timescales, not frame timescales.
- Schedule reconstruction asynchronously with bounded queues and cancellation.
- Use incremental tile invalidation and bounded working sets.
- Separate persistent facts from disposable derived geometry.
- Avoid retaining raw high-resolution sensor data indefinitely; store compressed observations or selected products with provenance.
- Never claim heap-byte savings from record counts alone.

### 11.2 Preliminary engineering envelopes

These are starting hypotheses for profiling, not measured Seedrift results:

| Area | Initial envelope | Qualification |
|---|---:|---|
| Global geological metadata | 8–32 MB | IDs, compact history, coarse fields; profile serialization |
| Active regional terrain/observation cache | 128–256 MB | Shared bounded cache, not an additive guaranteed allocation |
| Local editable geometry cache | 64–128 MB | Only active regions and changed features |
| Background workers | 1–2 | Prevent contention with gameplay/render thread |
| Regional geological update | Event-driven; nominal 0.1–1 Hz when active | No per-frame mantle solve |
| Perception/reconstruction | Nominal 5–10 Hz for lightweight local updates | Dense reconstruction is separately queued |
| Stereo input | 320×240 to 640×480 initial tier | Adapt to device and scene complexity |
| Dense reconstruction | One concurrent job initially | Bounded memory and cancellation |
| Regional terrain refresh | Incremental and camera/event driven | Avoid full-planet rebuilds |

The previous lidar/terrain research also considered a 16–64 MB global metadata range and 128–256 MB active regional cache; the lower and upper estimates differ by what is counted as metadata versus active cache. Treat the table as a consolidated profiling envelope, not a finalized budget. Measure resident memory, peak allocations, serialization size, update time, queue latency, and frame-time impact on target hardware.

### 11.3 Adaptive fidelity

Adapt by distance, visibility, player activity, sensor task, and available budget. Far-field geology can be represented by coarse unit boundaries and summary properties; near-field interaction can promote a region to detailed geometry and chemistry. Promotion/demotion must preserve stable identity and conserve quantities. Never let LOD silently change the underlying material or geological history.

## 12. Validation matrix

| Test family | Required checks |
|---|---|
| Spectroscopy | Forward-model monotonicity where physically expected; calibration drift; noise; mixture ambiguity; detection limits; contamination flags |
| Radar | Range/depth reconstruction in controlled dielectric layers; attenuation; clutter false positives; polarization and geometry sensitivity |
| Lidar | Time-of-flight conversion; pose/pointing propagation; footprint effects; missing/false returns; datum consistency |
| Stereo/SfM | Known-baseline synthetic scenes; reprojection error; scale recovery; degeneracy; dynamic-object rejection; uncertainty growth |
| Geology | Regime boundary tests; heat-budget conservation; fault threshold behavior; event chronology; cross-cutting relations; terrain causality |
| Fusion | Coordinate/time alignment; correlated errors; conflicting evidence; provenance; stale knowledge after world change |
| Performance | Representative low-end hardware; peak memory; streaming latency; frame-time percentiles; queue backpressure; save/load time |
| Persistence | Stable IDs; schema migration; partial/corrupt record rejection; deterministic reconstruction from persisted source state |

A passing unit test validates the implemented model contract, not the scientific realism of every parameter. Synthetic fixtures must be labelled synthetic. Use published benchmark datasets or documented instrument examples where licensing and data access permit.

## 13. Recommended implementation sequence

1. **Evidence/data contracts:** define coordinate, time, uncertainty, provenance, and observation schemas before adding sensor-specific logic.
2. **World/knowledge separation:** make it impossible for a retrieval result to overwrite physical material state.
3. **Geological base fields:** establish units, event history, coarse thermal state, and causal landform inputs.
4. **Terrain hierarchy:** support multiresolution fields and local editable topology; keep render/collision as derived products.
5. **One instrument end-to-end:** implement one constrained observation pipeline with calibration, noise, retrieval, and uncertainty.
6. **Additional modalities:** add radar, lidar, stereo, and chemistry as independent forward models sharing the observation contract.
7. **Fusion:** only after individual modalities have validated measurement semantics and uncertainty.
8. **Performance and persistence:** profile representative low-end hardware and verify deterministic save/load and bounded storage.

Do not implement every proposed subsystem at once. Select a narrow vertical slice, validate it, then expand.

## 14. Research references and technical starting points

The following are traceable starting points for deeper source review. Mission pages and technical documentation are primary engineering references; peer-reviewed papers should be read in full before adopting numerical assumptions.

### Radar and microwave
- Europa Clipper REASON instrument overview, NASA: https://science.nasa.gov/mission/europa-clipper/spacecraft-instruments/reason/
- REASON instrument paper, *Space Science Reviews* (2024), DOI: https://doi.org/10.1007/s11214-024-01072-3
- “Passive Microwave Radiometry and Active Radar Sounding as Complementary Tools for Geophysical Investigations of Icy Ocean Worlds” (2026), DOI: https://doi.org/10.1029/2025JE009301
- “Radar Characterization of Salt Layers in Europa's Ice Shell as a Window Into Critical Ice-Ocean Exchange Processes” (2024), DOI: https://doi.org/10.1029/2024GL109144
- Rocky and icy crust simulant radar characterization (2025), DOI: https://doi.org/10.1029/2025JE008942
- Cassini RADAR review of Titan subsurface/landform observations (2024), DOI: https://doi.org/10.1016/j.newar.2024.101710

### Laser altimetry and lidar
- NASA Mars Orbiter Laser Altimeter (MOLA) instrument and data documentation: https://pds-geosciences.wustl.edu/missions/mgs/mola.html
- NASA Lunar Orbiter Laser Altimeter (LOLA): https://lunar.gsfc.nasa.gov/
- NASA ICESat-2 / ATLAS mission and data documentation: https://icesat-2.gsfc.nasa.gov/

### Photogrammetry and stereo
- NASA Ames Stereo Pipeline documentation: https://stereopipeline.readthedocs.io/
- HiRISE stereo/DTM data and documentation: https://hirise.lpl.arizona.edu/
- MIT, *Multiple View Geometry in Computer Vision*, Hartley and Zisserman: https://www.robots.ox.ac.uk/~vgg/hzbook/

### Geology and tectonics
- Cortial et al. (2019), *Procedural Tectonic Planets*.
- Weller & Kiefer (2020), research on tectonic regime changes.
- Thiriet et al. (2019), scaling laws for convection in cooling stagnant-lid planets.
- Orlov et al. (2022), structural mapping and deformation history of Tempe Terra.
- Research literature on stagnant-lid convection with buoyant crust, Venus tectonics, plume-lithosphere interaction, and planetary volcanic evolution should be incorporated into the research library with full bibliographic metadata before implementation decisions.

### Spectroscopy and chemical sensing
- NASA/JPL instrument literature for Raman, LIBS, XRD/XRF, infrared, mass spectrometry, and evolved-gas analysis should be indexed by instrument and target material.
- Maintain a separate source audit for detector physics, calibration, spectral libraries, matrix effects, sample handling, and uncertainty retrieval. Do not cite a generic instrument overview as evidence for a specific mineral-identification accuracy.

## 15. Open questions before implementation

- Which Kharon geological materials and phases are established by canon versus candidate design?
- What actual internal heat flux, thermal gradient, pressure, and fluid availability are supported by the world bible?
- Which geological regime is consistent with the planet's mass, radius, composition, age, and thermal history?
- What local editable geometry representation best supports caves, overhangs, fractures, and low-end rendering without making triangle meshes authoritative?
- Which one sensor interaction provides the strongest gameplay value for the first end-to-end vertical slice?
- What data retention policy balances scientific provenance with storage constraints?
- Which uncertainties are visible to players, and which remain internal simulation metadata?
- What benchmark hardware and acceptance thresholds define “low-end PC” for this project?

## 16. Decision summary

**Recommended direction:** build a hierarchical, field-first planetary model with geological causality, sparse local editable topology, and independent render/collision products. Treat all sensing as a forward measurement process followed by uncertainty-aware retrieval. Preserve raw observation provenance and separate physical truth from player knowledge. Use coarse/event-driven geological evolution, bounded asynchronous reconstruction, and adaptive fidelity for low-end hardware.

**Not approved by this document:** a specific novel geometry algorithm, a full physical mantle solver, universal material identification, exact Kharon chemical constants, measured frame/memory guarantees, or automatic integration of all proposed services.

**Definition of done for this research package:** sources are traceable; claims are separated from hypotheses; Kharon canon is preserved; observation and knowledge contracts are explicit; performance estimates are labelled as hypotheses; validation scenarios are actionable; and no runtime implementation is implied by documentation alone.
