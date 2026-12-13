# Seedrift Research: Planetary Geophysical Field Modeling, Gravity, Magnetic Anomalies, Electromagnetic Induction and Interior Constraints

**Date:** 2026-12-02  
**Scope:** Comprehensive research and architecture guidance only  
**Target:** Seedrift's persistent planetary interiors, geophysical observatories, exploration and scientific inference  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

Planetary gravity and magnetic fields are integrated expressions of mass distribution, rotation, material properties, internal dynamics, external forcing and geological history. They are scientifically powerful because they sense structures inaccessible to direct observation. They are also fundamentally ambiguous: a gravity anomaly can arise from topography, crustal thickness, density, porosity, mantle structure or compensation; a magnetic anomaly can arise from remanent crustal magnetization, an active dynamo, induced currents, ionospheric currents, magnetospheric forcing or spacecraft contamination.

Seedrift should implement these fields as **physical forward models plus observation and inference layers**. The authoritative planetary model owns mass, density, temperature, composition, conductivity, magnetization, fluid motion, rotation and geometry. Field solvers derive potential, acceleration, magnetic field and induction response. Instruments sample those fields with their own geometry, noise, timing, calibration and environmental context. Inversion products estimate interior properties but never overwrite physical truth.

The architecture should be tiered. Global low-degree gravity and magnetic fields can be evaluated with spherical harmonics; regional high-resolution structures can use local multipole, prism, voxel or equivalent-source approximations; detailed dynamo, magnetohydrodynamic and electromagnetic diffusion solvers belong in selected regions or offline research tiers. Conservation, dimensional consistency, coordinate conventions, uncertainty and provenance are first-class requirements.

## 1. Scope and scientific questions

This domain covers:
- Gravity potential, acceleration, gradients, spherical harmonics and reference fields.
- Rotation, centrifugal potential, figure, hydrostatic equilibrium, moments of inertia and tidal response.
- Gravity observations from radio tracking, laser ranging, accelerometry, gradiometry and surface gravimetry.
- Topography–gravity admittance, Bouguer/free-air anomalies, isostasy, flexure, crustal thickness and density inversion.
- Mascons, impact basins, volcanic loads, buried structures, porosity and mass redistribution.
- Magnetic field sources: core dynamos, crustal remanence, induced fields, ionosphere, magnetosphere and plasma currents.
- Paleomagnetism, remanence acquisition, thermal/chemical/viscous resetting and crustal magnetic anomalies.
- Electromagnetic induction, skin depth, conductivity profiles, ocean detection and frequency-dependent response.
- Interior structure constraints from Love numbers, tides, libration, gravity harmonics, magnetic response and seismic observations.
- Planetary differences across rocky planets, gas/ice giants, ocean worlds and small bodies.
- Coupled field modeling, data assimilation, inversion, uncertainty, archives, performance and Seedrift architecture.

It does not prescribe a single solver or assume all planets have Earth-like plate tectonics, an active dynamo, a conductive ocean or a spherical hydrostatic figure.

## 2. Physical truth, fields, measurements and inference

Keep five layers separate:

1. **Planetary material state:** geometry, mass, density, composition, porosity, temperature, phase, stress, conductivity, permeability, remanent magnetization, fluid velocity and layer interfaces.
2. **Field state:** gravitational potential/acceleration/gradient; magnetic and electric fields; induced current density; tidal displacement and rotation response.
3. **Instrument observation:** tracking Doppler/range, accelerometer, magnetometer, electric-field probe, gravimeter, gradiometer, seismometer or surface station measurement.
4. **Derived data product:** gravity harmonics, anomaly map, magnetic model, induction response, Love number, admittance, crustal thickness candidate or conductivity profile.
5. **Scientific interpretation:** candidate density structures, dynamo history, ocean presence, crustal architecture, core state or geological process.

A gravity harmonic is a model coefficient inferred from tracking, not a directly measured local mass. A magnetic field vector is an observation at a point and time, not an automatic identification of its source. An inversion is a hypothesis conditioned on data, priors and model assumptions.

## 3. Gravity fundamentals and conventions

Newtonian gravitational potential for density distribution rho is defined by the volume integral of mass contributions. Gravitational acceleration is the negative spatial gradient of potential. The potential convention, sign, reference radius, coordinate frame, units and normalization must be fixed centrally.

For planetary-scale exterior fields, represent the potential with spherical harmonics around a declared reference body and reference radius. The degree controls characteristic spatial scale; the order describes longitudinal structure. Fully normalized, Schmidt semi-normalized and unnormalized coefficients are not interchangeable. Coefficient normalization, phase convention, reference GM, radius, tide system and coordinate frame travel with every model.

The monopole GM controls the dominant field. Degree-one terms depend on center-of-mass origin and should be handled through the frame definition. Degree two contains flattening and large-scale mass asymmetry; higher degrees resolve progressively smaller structure, but signal amplitude decays with altitude and high-degree coefficients become increasingly sensitive to orbit altitude, noise, regularization and coverage.

A spherical-harmonic model is efficient for near-spherical bodies and orbital applications. It becomes poorly conditioned near irregular small bodies, close to or inside the reference surface, or where high-degree truncation produces artifacts. Use polyhedral gravity, mascon, tetrahedral/voxel integration or local expansion for irregular bodies and near-field work.

## 4. Effective potential, rotation and planetary figure

A rotating body's effective potential combines gravitational potential with centrifugal potential in the rotating frame. Equipotential surfaces define the reference figure only under stated assumptions. The reference ellipsoid, geoid-like equipotential, mean radius, topographic datum and local vertical are distinct objects.

Hydrostatic equilibrium is an approximation that may hold at large scales for sufficiently relaxed bodies. Fossil bulges, elastic lithospheres, rapid rotation, tidal locking, impacts, convection, thermal anomalies and non-hydrostatic support can preserve departures from equilibrium. Do not force all topography into a hydrostatic shape model.

The planetary moment of inertia constrains radial mass concentration but is not a unique layer map. Combined with mass, radius, gravity harmonics, tidal Love numbers, libration and seismic data it can distinguish broad differentiation scenarios. Density layering, core size, core state and mantle composition remain trade-offs.

## 5. Gravity harmonics and field products

A gravity model should contain:
- GM and reference radius.
- Harmonic coefficients and normalization.
- Maximum degree/order and coefficient uncertainties/covariance.
- Reference frame, epoch, rotation model and tide convention.
- Data arcs, spacecraft, tracking observables and processing version.
- Regularization, a priori constraints and constraints from other instruments.
- Valid spatial/altitude domain and expected resolution.
- Model covariance, commission/omission error estimates and quality flags.

Derived quantities include potential, radial/tangential acceleration, gravity anomaly, disturbing potential, geoid/topographic equipotential height, gravity gradient tensor and orbit perturbation. These products have different definitions; do not call every gravity-derived quantity a "gravity map".

Gravity gradients are spatial derivatives of acceleration and can be sensitive to shallow/local density structure, but are difficult to measure and interpret in moving platforms. A gravimeter measures local acceleration relative to its instrument frame; a gradiometer measures differential acceleration; orbit tracking senses integrated perturbations over an arc.

## 6. Spacecraft tracking and orbit determination

Radio science measures changes in coherent carrier frequency and range as spacecraft motion responds to gravity and other forces. Doppler residuals are not raw gravity values: they are interpreted through an orbit-determination model. The solution jointly depends on spacecraft state, planetary GM/harmonics, tracking station coordinates and clocks, antenna/media delays, solar radiation pressure, thermal recoil, drag, attitude, maneuvers and other perturbations.

Low altitude improves sensitivity to shorter-wavelength gravity structure, but increases atmospheric drag risk for bodies with atmospheres, orbit-maintenance demand, topographic hazards and coverage constraints. Inclination, eccentricity, tracking geometry, mission duration and ground-station coverage determine observability. Altitude and harmonic degree must be designed together.

Non-gravitational acceleration must be modeled, estimated or measured. Solar radiation pressure, thermal emission, atmospheric drag, outgassing, charged-particle forces and attitude-dependent forces can masquerade as weak gravity signals. Small bodies are especially sensitive to solar radiation pressure and irregular rotation.

The orbit solution and gravity field are coupled estimates. Iterative estimation and covariance propagation are required. Never treat the recovered orbit as exact while estimating gravity, nor gravity as exact while evaluating orbit uncertainty.

## 7. Gravity anomalies and terrain corrections

Free-air anomalies retain the effect of topographic mass without applying a simple slab correction. Bouguer anomalies remove an assumed topographic contribution under a density model. Terrain corrections account for finite-amplitude and non-planar relief. These are model-dependent transforms, not uniquely physical reservoirs.

On a spherical planet, terrain correction should account for curvature and finite-amplitude relief. A flat infinite-slab approximation can fail near steep relief, large volcanoes, deep basins, thick ice or small irregular bodies. Density assumptions matter: porous regolith, basalt, ice, sediment, hydrated crust and mantle have different densities.

A gravity anomaly is the residual between observed and reference/model fields. Its meaning depends on the reference field and corrections. Preserve the uncorrected observations, correction components, assumptions and residual product. Avoid destructive filtering that removes genuine short-wavelength density signals.

## 8. Gravity–topography admittance and isostasy

Admittance describes the wavelength-dependent relationship between gravity and topography. It can constrain whether loads are locally compensated, elastically supported, dynamically supported or associated with subsurface density anomalies. The coherence between gravity and topography helps evaluate the reliability of spectral relationships.

Isostatic models include Airy compensation (variable crustal thickness), Pratt compensation (lateral density variation), flexural support by an elastic lithosphere, and dynamic support from mantle flow. Real planets may combine mechanisms and preserve inherited structure. Elastic thickness is an effective mechanical parameter, not necessarily a literal layer boundary.

Gravity–topography inversions require assumptions about crustal density, mantle density, mean crustal thickness, interface geometry, elastic support and lateral density variations. Different combinations can explain similar observations. Use geological context, seismic constraints, spectral coherence, heat flow, tectonic history and petrology to reject implausible solutions, but retain model alternatives.

## 9. Crustal thickness and density structure

Crustal thickness is often inferred by subtracting modeled topographic gravity and attributing residuals to relief on a crust–mantle interface. This is non-unique because gravity cannot independently distinguish interface relief from density variation in crust or mantle. Uneven gravity resolution and high-degree noise can produce spatially varying uncertainty.

Avoid blindly applying a Bouguer filter that removes short wavelengths; these may reflect crustal density variations or real structure. Jointly estimate density and thickness where feasible. Use independent constraints from seismic travel times, receiver functions, mineral physics, gravity gradients, topography, volcanic/tectonic geology and crustal composition.

Recent comparative work emphasizes that nominal crustal thickness models for the Moon, Mars, Mercury and Venus remain sensitive to resolution, density assumptions, mantle heterogeneity and geological interpretation. The model should expose these dependencies rather than presenting one deterministic crust map. [Source: Broquet et al., 2025](https://doi.org/10.1029/2025JE009139).

## 10. Mascons, impact basins and mass redistribution

Lunar mascons illustrate strong positive gravity anomalies associated with large impact basins, dense mare basalts, crustal thinning, mantle uplift and lithospheric response. The anomaly is not simply "a dense crater"; basin formation, excavation, rebound, infill and compensation produce a coupled mass distribution.

Other planetary mass anomalies include volcanic edifices and loads, buried basins, sedimentary deposits, ice sheets, subsurface oceans, mantle plumes, porosity contrasts, crustal roots and tectonic structures. Their gravity signatures overlap in spatial scale and may have different temporal evolution.

For Seedrift, represent the physical mass distribution and its evolution, then derive gravity. Event systems (impact, volcanism, sedimentation, ice accumulation, erosion, fluid migration) update mass and geometry through explicit conserved transfers. The field model must not invent mass to fit an anomaly.

## 11. Small-body gravity

Small bodies are often irregular, rotating rapidly, porous, bilobed or rubble-pile aggregates. Spherical harmonics may converge poorly close to the surface and may not represent local acceleration safely. Polyhedral gravity computes attraction from a triangulated shape under assumed homogeneous density; heterogeneous bodies require facets, tetrahedra, voxels or mascon elements.

Rotation introduces centrifugal acceleration and can cause local effective gravity to vary strongly in direction and magnitude. In some regions, surface material may be near escape conditions or move downslope despite small gravitational attraction. Contact mechanics and granular stability require local effective gravity, not a spherical constant-g approximation.

Shape uncertainty, center-of-mass offset, density heterogeneity, porosity, rotation state and mass shedding all affect navigation and field reconstruction. Keep shape model and gravity model versioned together.

## 12. Time-variable gravity

Mass movement changes gravity: tides, atmosphere, oceans, ice, groundwater, magma migration, sediment transport, landslides and impacts. On Earth, satellite gravimetry observes time-variable water and ice mass; planetary cases may emphasize tides, volatile cycles, plume activity, cryovolcanism or orbital forcing.

Seedrift should not update global gravity coefficients for every local event. Use a baseline field plus bounded regional mass-change contributions and update harmonic products at scheduled epochs. Distinguish instantaneous physical field from a published, smoothed or time-averaged gravity model.

Temporal gravity observations require consistent orbit, attitude, tracking, reference frame, tide model, mass-conservation and instrument calibration. A time series may mix true mass change with orbit/model changes if processing lineage is not controlled.

## 13. Tides, Love numbers and interior rheology

External gravitational forcing deforms a planet and changes its gravity field. Love numbers describe response at different degrees and types: potential Love number k, displacement h and horizontal displacement l. Complex, frequency-dependent Love numbers can represent anelastic dissipation and phase lag. The response depends on density layering, elastic moduli, viscosity, ocean decoupling, shell thickness, core state and forcing frequency.

Tidal dissipation converts mechanical energy into heat and can influence orbital evolution, internal temperatures, cryovolcanism and habitability. Tidal response is frequency-dependent and may be non-linear for large deformation or complex rheology. Do not use one constant Love number across all frequencies and epochs unless explicitly justified.

Libration and forced physical libration constrain moment of inertia and mechanical decoupling. A liquid layer or subsurface ocean can decouple outer shell from deeper interior, changing libration and tidal response. These signals complement magnetic induction and gravity but are not unique proof alone.

## 14. Magnetic field sources and decomposition

Observed magnetic field is a superposition of sources:
- Internal core dynamo field.
- Crustal remanent magnetization.
- Induced field from conductive interior under time-varying external forcing.
- Ionospheric currents and atmospheric dynamo.
- Magnetospheric and solar-wind interaction currents.
- Plasma boundary currents and transient events.
- Spacecraft-generated fields, sensor offsets and platform contamination.

A measurement is vector-valued and frame-dependent. Convert instrument-frame readings using calibrated attitude and sensor alignment. Separate internal/external contributions using geometry, temporal behavior, altitude dependence, upstream solar-wind/plasma context and field models. The decomposition is often underdetermined.

A planet may lack an active global dynamo but retain strong crustal remanence. Mars is a major example: no present global dipole, but strong localized crustal magnetic anomalies record ancient magnetization. The Moon also preserves crustal magnetic anomalies and may have had a dynamo. Mercury has a present intrinsic field; Venus lacks a detected present global intrinsic dipole; giant planets have complex active dynamos.

## 15. Core dynamos and thermal evolution

Planetary dynamos generally require electrically conducting fluid motion, sufficient convective power, rotation and magnetic induction. In rocky bodies, liquid metallic cores are key candidates. Thermal and compositional convection can be driven by secular cooling, latent heat and light-element release during inner-core growth. Stable stratification, insufficient heat flux, compositional layering or crystallization regime can suppress convection.

Dynamo existence, geometry, intensity and longevity constrain core thermal history, mantle heat extraction, core composition, inner-core formation and mechanical forcing. Impacts, tides and precession may influence core flows in selected regimes, but should not be treated as universal dynamo drivers.

A dynamo model must couple core energy and entropy budgets, phase evolution, composition, rotation and magnetic induction. Avoid a binary "magnetic field on/off" toggle as the sole representation of planetary magnetic history. Use a reduced-order field state or precomputed dynamo regime for routine simulation, with high-fidelity magnetohydrodynamics reserved for specialized research.

## 16. Crustal remanent magnetization and paleomagnetic memory

Rocks acquire remanent magnetization through thermal, chemical, depositional or viscous processes. Thermal remanence is acquired as magnetic minerals cool through blocking temperatures; chemical remanence forms during mineral alteration; depositional remanence may align grains during settling. Later heating, shock, alteration, oxidation, fluid circulation or prolonged time can reset or weaken the signal.

Crustal magnetization records ancient fields but is not a simple timestamp. The measured anomaly depends on magnetization vector, susceptibility, mineralogy, geometry, depth, source volume, remanence coherence and observation altitude. Inversion is non-unique; magnetic inversion is particularly sensitive to source orientation and equivalent-source ambiguity.

Seedrift should store magnetization as a material property with origin and alteration history. Impacts may demagnetize, shock-magnetize or alter crust; volcanism can acquire new remanence during cooling; hydrothermal alteration can change magnetic mineralogy. Preserve old and new geological records where physically plausible.

## 17. Magnetic field representation and numerical methods

For current-free regions, magnetic scalar potential and spherical harmonics can represent internal and external source fields separately under declared conventions. In current-carrying plasma or conducting regions, vector field/current models are required. Harmonic coefficients need epoch, reference radius, frame, normalization, source separation and uncertainty.

Regional crustal fields can use equivalent dipoles, magnetic prisms, voxel magnetization or multipole expansions. A dipole approximation is suitable only when source distance is large relative to source extent. Near-surface anomalies require geometry and distributed magnetization.

Magnetic field solvers must preserve vector orientation, coordinate frame and unit conventions (Tesla, nanotesla, A/m, susceptibility). Do not confuse magnetic induction B with magnetic field strength H or magnetization M. Permeability assumptions should be explicit.

## 18. Electromagnetic induction and conductivity structure

A time-varying external magnetic field induces electric currents in conductive planetary interiors. The induced magnetic response depends on forcing frequency, conductivity, geometry, layer thickness and external source environment. The governing physics follows Maxwell–Faraday and Ampère relations with an appropriate constitutive law.

For a uniform conductor in the quasi-static regime, magnetic diffusion has characteristic skin depth approximately:

\[
\delta = \sqrt{\frac{2}{\mu \sigma \omega}}
\]

where μ is magnetic permeability, σ conductivity and ω angular frequency. Equivalent forms use resistivity and period. Longer periods generally probe deeper; higher conductivity reduces penetration. This is a scale estimate, not a sharp depth boundary.

The response is complex-valued: amplitude and phase contain information about conductivity and layer structure. A conductive ocean can generate a strong induced response to a time-varying magnetospheric field. Multiple forcing frequencies are more informative than one frequency, but source-field variability and incomplete sampling complicate separation.

## 19. Ocean worlds and induction sounding

Europa's magnetic induction signature measured during Galileo flybys is strong evidence for a global conductive layer consistent with a subsurface ocean. However, inferred ocean properties depend on external Jovian field, plasma interaction, ionospheric contributions, conductivity, thickness, depth and assumed interior layering.

Callisto's induction interpretation is more ambiguous because a conductive ionosphere can contribute to the response, competing with a subsurface ocean explanation. Recent multifrequency analysis explicitly tests ionospheric and ocean contributions. This is a valuable design lesson: external current systems are part of the forward model, not nuisance noise to ignore.

Ganymede combines a present intrinsic dynamo with induced responses and plasma interaction, creating a more complex decomposition. Titan's magnetic environment and possible ocean response depend on Saturn's time-varying field and plasma context. Enceladus and other icy bodies may be investigated through combined magnetic, gravity, tidal, thermal and plume evidence, but sparse flyby data limit resolution.

A magnetic induction observation alone cannot uniquely determine ocean depth, salinity, thickness, or habitability. Preserve posterior ranges and alternative models.

## 20. Conductivity and mineral physics

Electrical conductivity depends on temperature, pressure, composition, phase, melt fraction, porosity, grain boundaries, water/volatile content, salinity, oxidation state and connectivity of conductive phases. A small connected melt fraction can alter bulk conductivity disproportionately. Brines and saline oceans may be much more conductive than pure ice or water.

Conductivity profiles inferred from induction must be translated into material interpretations through laboratory constraints and mineral-physics models. A conductivity increase is not uniquely a liquid ocean; it may reflect melt, hydrated minerals, metallic phases, brines or compositional changes.

Seedrift should separate conductivity as a physical field/property from geological labels such as "ocean" or "magma". Material phase and connectivity determine effective conductivity; the inverse system infers candidate causes.

## 21. Magnetic and gravity coupling with external space environment

Magnetospheres and solar wind create time-varying forcing, currents and field perturbations. For unmagnetized bodies, solar-wind interaction may induce currents in ionospheres or conducting interiors. For magnetized bodies, magnetopause, plasma sheet, auroral and radiation-belt currents alter measured fields. The external forcing can itself be variable on timescales that overlap interior induction.

Magnetometer data require simultaneous plasma/solar-wind context where possible, spacecraft position, attitude, instrument calibration and contamination model. A quiet upstream reference or multi-spacecraft context may be unavailable. Model external-field uncertainty explicitly.

The existing Seedrift magnetosphere/space-weather research owns solar-wind, plasma and external interaction physics. The interior field subsystem should consume forcing and return the body's induced response through a defined coupling contract, not duplicate the magnetosphere.

## 22. Joint geophysical inversion

Different observations constrain different combinations of interior parameters:
- Gravity and topography: density contrasts, crustal thickness, compensation and elastic support.
- Seismology: elastic velocities, interfaces, attenuation and source/receiver structure.
- Tides and libration: rigidity, viscosity, decoupling, ocean and core state.
- Magnetic induction: conductivity and conductive-layer geometry.
- Crustal magnetism: remanence, mineralogy and ancient dynamo history.
- Heat flow/thermal evolution: temperature, rheology, phase and energy budget.
- Geochemistry: composition, differentiation and volatile inventory.

Joint inversion can reduce non-uniqueness but only if data are correctly registered, epochs and supports are aligned, model errors and covariance are represented, and each dataset's sensitivity is respected. A combined fit can still be wrong if all forward models share biased assumptions.

Use Bayesian or ensemble methods where computationally feasible. Report posterior distributions, parameter correlations, resolution kernels, trade-off curves and alternative model families. Avoid one scalar "interior confidence" score that hides which parameters are actually constrained.

## 23. Data assimilation and geological memory

Physical state evolves through domain-owned processes: impacts, volcanism, mantle convection, tectonics, erosion, sedimentation, ice movement, ocean tides, core evolution and alteration. Field models are derived from this state. Observations can update estimated state or model parameters, but should not rewrite simulated truth unless the simulation is explicitly operating in a data-assimilating reconstruction mode.

Maintain separate:
- Truth state: model's authoritative physical state.
- Observation state: measured data and quality.
- Analysis state: best-estimate state conditioned on observations.
- Ensemble state: plausible alternatives and uncertainty.
- Published state: versioned scientific product.

Assimilation updates must be transactional, versioned and reversible. Preserve prior snapshots, observation lineage, assimilation algorithm and residuals. A model revision is not a geological event.

## 24. Planetary regimes

### Moon
The Moon has no current global intrinsic dipole, but crustal magnetic anomalies and remanence preserve ancient field history. GRAIL greatly improved gravity and crustal structure constraints; mascons, basin structure, crustal thickness and mantle uplift are important. Lunar induction and ancient dynamo constraints depend on sparse and mission-specific magnetic data.

### Mars
Mars lacks a present global dynamo but exhibits strong crustal magnetization. MGS and MAVEN provide orbital magnetic constraints; InSight and Zhurong provide surface context. Gravity/topography and seismic data constrain crust and interior. The magnetic field model should account for remanence and source depth, not generate a fictitious current global dipole.

### Mercury
MESSENGER identified a weak present intrinsic magnetic field and provided gravity/topography constraints. Mercury's large metallic core, mantle/crust architecture and ancient magnetic history require joint gravity, magnetic, topographic and geochemical constraints.

### Venus
Venus lacks a detected present global intrinsic dynamo field, but induced magnetic fields and ionospheric interactions are important. Magellan gravity and radar topography constrain crustal structure, but orbit geometry and resolution matter. Dense atmosphere and slow rotation affect both observational design and dynamo interpretation.

### Earth
Earth is a useful calibration and process reference, with a strong dynamo, secular variation, crustal remanence, ocean/ionosphere induction and high-quality geodetic datasets. It must not become the default template for other planets.

### Jupiter and Saturn
Giant-planet magnetic fields are generated by deep conducting fluid dynamos, with complex non-dipolar geometry and possible strong conductivity transitions. Gravity harmonics constrain interior density and differential rotation. Juno gravity and magnetic observations illustrate coupled interior/atmospheric interpretation; Cassini gravity provides constraints for Saturn.

### Europa, Ganymede, Callisto and Titan
These bodies require joint gravity, tides, induction and geology. Ganymede's intrinsic field complicates separation of induced response. Callisto's ionosphere can mimic some ocean induction signatures. Titan's tidal response and magnetic environment provide constraints, but uncertainties remain substantial.

### Enceladus and small icy bodies
Gravity, libration, plume chemistry, thermal activity and induction can constrain ocean and shell structure, but sparse coverage and small body shape/rotation require careful modeling. Small bodies also need polyhedral gravity and non-hydrostatic structural models.

## 25. Coupled solver hierarchy

Use a fidelity ladder:

**Tier 0 — gameplay field approximation:** planetary GM, low-degree harmonics, analytic local gravity, simple static dipole/remanent anomaly catalogues and coarse conductivity layers. Stable and deterministic.

**Tier 1 — regional geophysics:** local density volumes, mascon/prism gravity, regional magnetic source models, time-variable tidal response and bounded induction transfer functions.

**Tier 2 — mission science:** orbit determination, gravity harmonic estimation, joint gravity/topography inversion, magnetic source separation, multi-frequency induction and ensemble interior inversion.

**Tier 3 — offline/high fidelity:** 3D magnetohydrodynamic dynamo, coupled mantle/core evolution, finite-element viscoelastic tides, full electromagnetic diffusion in heterogeneous media, high-order gravity and multiphysics inversion.

Do not run a full global MHD or electromagnetic solver every frame. Choose model fidelity based on the scientific question and available observations.

## 26. Proposed Seedrift architecture

Logical boundaries, not a mandate for one autoload per service:

1. PlanetaryMassDistribution — authoritative mass, density and layer geometry.
2. PlanetaryReferenceFigure — radius, shape, rotation and reference surfaces.
3. GravityFieldModel — GM, harmonics, local and regional field representations.
4. GravityGradientService — acceleration gradients and tidal tensor.
5. SmallBodyGravitySolver — polyhedral and local irregular-body gravity.
6. GravityObservationModel — tracking, gravimeter, accelerometer and gradiometer observables.
7. OrbitDeterminationService — spacecraft trajectory and coupled force estimation.
8. GravityInversionService — density, crustal thickness and compensation hypotheses.
9. TopographyGravityCoupler — terrain attraction, admittance and isostatic response.
10. TidalResponseModel — Love numbers, deformation, dissipation and libration coupling.
11. PlanetaryMagneticSourceRegistry — internal, crustal, induced and external source terms.
12. CoreDynamoReducedModel — thermal/compositional dynamo regime and field history.
13. CrustalMagnetizationRegistry — material remanence and alteration history.
14. MagneticFieldSolver — vector field from distributed and harmonic sources.
15. MagneticObservationModel — magnetometer and magnetic gradient observations.
16. ExternalFieldCoupling — magnetosphere/ionosphere forcing interface.
17. ElectromagneticInductionSolver — frequency/time-domain response and induced currents.
18. ConductivityStructureModel — temperature/composition/phase-dependent conductivity.
19. InteriorInferenceService — joint gravity, magnetic, tidal, seismic and thermal inference.
20. GeophysicalAssimilationService — versioned state-estimation updates, not truth mutation.
21. GeophysicalArchive — model epochs, observation products, covariance and provenance.
22. GeophysicalVisualizationAdapter — field lines, anomaly maps, gravity vectors, cross-sections and uncertainty.

Promote a logical service into a separate runtime system only when ownership, scheduling or performance justify it. Keep physical property ownership with geology, interiors, cryosphere, ocean, atmosphere and magnetosphere domains.

## 27. Core data contracts

**Gravity model:** model ID, body ID, epoch, GM, reference radius, reference frame, harmonic normalization, degree/order, coefficients, covariance, source data IDs, force model, regularization, validity domain and processing version.

**Gravity observation:** instrument/platform, acquisition interval, position/velocity/attitude, observable type, raw value, units, calibration, tracking/force context, uncertainty, quality flags and provenance.

**Magnetic field model:** model ID, body/epoch, reference frame, internal/external decomposition, coefficient or source representation, reference radius, source assumptions, covariance and valid domain.

**Magnetic observation:** vector components, frame, timestamp, spacecraft position, attitude, instrument calibration, range, noise covariance, plasma context, spacecraft contamination and source separation metadata.

**Conductivity model:** layer/volume geometry, conductivity tensor or scalar, temperature/pressure/composition/phase dependence, anisotropy, frequency validity, uncertainty and source model.

**Induction response:** forcing spectrum, external field model, complex amplitude/phase, induced response, conductivity model ID, geometry, solver version, uncertainty and competing explanations.

**Interior hypothesis:** parameterization, priors, posterior/ensemble, resolution, covariance, model discrepancy, data IDs, algorithm and alternative model families.

## 28. Conservation and numerical safeguards

Gravity derives from mass; do not create or destroy mass in a field solver. Geological processes own mass transfers and update density/geometry. Energy and angular momentum changes from tides, impacts and core evolution must be accounted for in their owning domains. Induced currents dissipate energy as Joule heating where modeled; do not count the same energy in both electromagnetic and thermal systems.

Use stable summation, adequate precision, deterministic coefficient ordering and documented truncation. Near-field singularities need analytic treatment or softened finite-volume representations justified by cell geometry—not arbitrary clamping. Harmonic truncation, interpolation and tile boundaries must be tested for continuity and physical error in a future implementation phase.

## 29. Thirty safeguards

1. Never confuse gravitational potential with acceleration.
2. Never mix fully normalized and unnormalized harmonics.
3. Never omit GM, reference radius or frame metadata from a gravity model.
4. Never assume hydrostatic equilibrium for fossil or rapidly evolving bodies.
5. Never interpret a gravity anomaly as a unique density structure.
6. Never apply flat-slab terrain corrections to large planetary relief without justification.
7. Never discard short-wavelength gravity data without documenting the lost signal.
8. Never infer absolute crustal thickness from gravity/topography without a mean-interface or independent constraint.
9. Never ignore spatially variable gravity resolution.
10. Never solve orbit and gravity as independent exact quantities.
11. Never ignore non-gravitational spacecraft acceleration.
12. Never use spherical harmonics near an irregular small-body surface without convergence/domain analysis.
13. Never confuse B, H and magnetization M.
14. Never assume a measured magnetic field is internally generated.
15. Never treat absence of a global dipole as absence of crustal magnetism.
16. Never equate a crustal magnetic anomaly with a direct ancient dynamo timestamp.
17. Never ignore thermal/chemical remanence resetting.
18. Never infer an ocean from one induction frequency without external-source separation.
19. Never ignore ionosphere and magnetosphere contributions.
20. Never convert skin depth into a sharp interface depth.
21. Never assume conductivity uniquely identifies liquid water.
22. Never use one Love number for all forcing frequencies and epochs without justification.
23. Never collapse posterior uncertainty into one unsupported interior model.
24. Never fuse datasets without frame, epoch, support and covariance metadata.
25. Never allow assimilation to overwrite authoritative truth silently.
26. Never double-count tidal or Joule heating.
27. Never run high-fidelity global solvers in the interactive frame loop.
28. Never extrapolate field models outside their validated domain without flags.
29. Never publish a model without source data, processing and version lineage.
30. Never present a visualization as more resolved than its underlying field model.

## 30. Integrated scenarios

1. Lunar basin reconstruction: GRAIL-like harmonics, topography, crustal density alternatives and impact-basin geology constrain mascon origin.
2. Mars crustal architecture: gravity/topography and seismic constraints compare crustal thickness and lateral density hypotheses.
3. Mars ancient dynamo: remanent crustal field, alteration history and paleomagnetic constraints reconstruct plausible magnetic epochs.
4. Mercury core evolution: present field geometry, gravity, rotation and thermal evolution constrain core state.
5. Venus interior uncertainty: gravity, radar topography and non-detection of intrinsic dynamo constrain alternative interior regimes.
6. Europa ocean inference: time-varying Jovian forcing, induced field amplitude/phase, gravity and tidal response constrain ocean conductivity and shell geometry.
7. Callisto ambiguity: ionospheric currents and possible ocean induction are jointly modeled rather than assigning every signal to an ocean.
8. Ganymede source separation: intrinsic dynamo, induced response and plasma interaction are disentangled.
9. Titan tidal structure: gravity harmonics, Love response and libration constrain decoupling and interior layering.
10. Enceladus ocean model: gravity, libration, plume and magnetic constraints produce competing ocean/shell models.
11. Small rubble-pile asteroid: polyhedral gravity and rotation determine local slope stability and spacecraft navigation.
12. Volcanic loading: mass addition changes topography and gravity while lithospheric flexure develops.
13. Ice-sheet accumulation: cryosphere mass ledger drives time-variable gravity and geoid response.
14. Magma migration: density and geometry changes produce gravity transients; seismic and thermal observations constrain alternatives.
15. Impact demagnetization: shock/thermal history modifies remanence and creates a new magnetic anomaly field.
16. Hydrothermal alteration: mineralogical and conductivity changes alter crustal magnetic/electromagnetic properties.
17. Tidal heating: frequency-dependent rheology and Love response generate heat with explicit energy accounting.
18. Autonomous orbiter: tracking residuals trigger a new low-altitude arc where predicted information gain justifies fuel and risk.
19. Multi-mission archive: model versions are reconciled across reference frames and epochs without erasing old solutions.
20. Long-term planetary evolution: core cooling, mantle heat flux, dynamo cessation and crustal remanence create persistent magnetic history.

## 31. Resource budgets and scheduling

Global gravity and magnetic fields can be cached by model epoch and evaluated with bounded harmonic degree. Regional anomaly tiles should be computed only when source state changes or a mission requests them. Local gravity for navigation can use cached acceleration plus a small number of nearby mass elements. Field line tracing is a visualization task and should be bounded separately from physics.

Time-variable tide/induction solvers should use scheduled updates tied to forcing frequencies and mission sampling needs. Avoid recomputing global harmonic transforms on every frame. Archive products by immutable input hashes and model versions. For distant regions, retain coarse fields and metadata; refine only near active missions or scientific targets.

## 32. Evaluation strategy proposed, not performed

Future implementation should evaluate:
- Analytic point-mass, spherical harmonic and polyhedral gravity against independent reference solutions.
- Harmonic normalization, coordinate-frame and truncation correctness.
- Gravity continuity across region/tile boundaries.
- Terrain correction and density sensitivity.
- Orbit determination with synthetic non-gravitational perturbations.
- Recovery of known mass anomalies and resolution kernels.
- Magnetic dipole, multipole and distributed-source field accuracy.
- Source separation under changing external fields and spacecraft contamination.
- Induction amplitude/phase across known conductivity layers and frequencies.
- Recovery of layered conductivity and ambiguity under sparse sampling.
- Love number and tidal deformation response across rheologies.
- Joint inversion uncertainty coverage and sensitivity to priors.
- Deterministic replay, archive lineage and compute budgets.

Report physical error, bias, covariance calibration, resolution, false-positive rate, runtime, memory, and reproducibility. Tests must use independent solutions or manufactured analytic cases, not only the same solver's forward model.

## 33. Implementation dependency order

1. Define units, sign conventions, frames, reference figure and stable body IDs.
2. Define authoritative mass/density/geometry interfaces and conserved mass-transfer contracts.
3. Implement baseline GM and analytic point-mass gravity.
4. Add low-degree spherical harmonics with normalization/covariance metadata.
5. Add regional mass elements and small-body polyhedral solver.
6. Connect rotation, effective potential and geodetic reference surfaces.
7. Add observation operators and orbit/force estimation interfaces.
8. Add topography corrections and gravity–topography admittance.
9. Add gravity inversion products with explicit non-uniqueness.
10. Define magnetic source decomposition and vector conventions.
11. Add static dipole and crustal equivalent-source models.
12. Connect external magnetosphere forcing through a contract.
13. Add conductivity material properties and frequency-dependent induction.
14. Add tidal response/Love-number reduced models.
15. Add multi-observable interior inference and uncertainty.
16. Add versioned assimilation and geophysical archive.
17. Add visualization and mission planning after field/provenance contracts are stable.
18. Introduce higher-fidelity solvers only for demonstrated scientific questions.

## 34. Dependencies on existing Seedrift research

This research connects directly to:
- Planetary magnetism, dynamos, magnetospheres, plasma and space weather.
- Planetary tectonics, mantle convection, geodynamics and long-term evolution.
- Planetary timekeeping, ephemerides, orbital cycles and chronometry.
- Planetary geodesy, navigation and spatial reference systems.
- Planetary radiative transfer and thermal environments.
- Cryosphere physics, ocean worlds and water–rock–life systems.
- Planetary seismic arrays, source localization, tomography, ambient-noise imaging and heterogeneous propagation.
- Planetary remote sensing and sensor fusion.
- Planetary scientific archives, provenance and reproducible simulation.
- Impacts, near-source damage, crustal alteration and geological memory.

The key cross-domain rule: mass and material properties are owned by planetary physical domains; gravity and magnetic fields are derived; sensors observe them; inversion estimates hidden structure; archives preserve all stages.

## 35. Open research questions

- What reduced-order dynamo model best captures magnetic reversals, secular variation and cessation without expensive MHD?
- How should remanence acquisition and resetting vary across planetary mineralogies and thermal histories?
- Which gravity representation provides stable near-field behavior on highly irregular bodies?
- How should density heterogeneity and crustal thickness be jointly regularized without erasing real short-wavelength structure?
- How can orbit, attitude, spacecraft thermal recoil and gravity harmonics be estimated robustly in sparse missions?
- Which external-field models are adequate for induction sounding at Europa, Ganymede, Callisto and Titan?
- How should conductivity anisotropy, porosity, brines and partial melt be parameterized?
- What observations best distinguish conductive oceans from ionospheres or other conductive layers?
- How should frequency-dependent viscoelastic tides couple to long-term thermal evolution?
- What is the appropriate data model for time-varying gravity/magnetic fields over deep geological time?
- How can uncertainty and alternative interior models remain usable in exploration gameplay?
- Which field calculations are necessary for player navigation and hazards, and which belong only to science missions?

## 36. Final recommendations

Build planetary geophysical fields from explicit mass and material state, not from hand-authored anomaly textures. Use harmonics for global smooth fields, regional mass/source elements for local anomalies and polyhedral methods for irregular small bodies. Treat spacecraft tracking as a coupled orbit-and-force estimation problem. Model magnetic observations as mixtures of internal, crustal, induced and external sources. Use frequency-dependent induction and tidal response to constrain conductive layers and mechanical decoupling, while retaining ambiguity.

The highest-value Seedrift capability is a persistent, versioned geophysical history: impacts alter density and remanence; volcanism changes mass and magnetic mineralogy; mantle/core evolution changes gravity and dynamo state; tides redistribute energy and deformation; observations progressively constrain—but never perfectly reveal—the hidden interior.

---

## Selected references and technical resources

1. Broquet et al. (2025), On the Crustal Architecture of the Terrestrial Planets, Journal of Geophysical Research: Planets: https://doi.org/10.1029/2025JE009139
2. Mittelholz (2025/2026), A Review of Electromagnetic Induction on Planetary Bodies, Surveys in Geophysics 47, 619–675: https://doi.org/10.1007/s10712-025-09896-6
3. Tikoo & coauthors, Dynamos in the Inner Solar System, Annual Review of Earth and Planetary Sciences: https://doi.org/10.1146/annurev-earth-032320-102418
4. PDS Geosciences Node, Planetary Gravity Models: https://pds-geosciences.wustl.edu/dataserv/gravity_models.htm
5. NASA, Gravity and Topography to Map Mars' Crustal Thickness: https://science.nasa.gov/resource/using-gravity-and-topography-to-map-mars-crustal-thickness/
6. NASA, Spacecraft Radio Tracking and Gravity Science: https://science.nasa.gov/learn/basics-of-space-flight/chapter16-2/
7. AGU (2025), Stronger Evidence of a Subsurface Ocean Within Callisto From a Multifrequency Investigation of Its Induced Magnetic Field: https://doi.org/10.1029/2024AV001237
8. AGU (2025), Scales of Martian Crustal Magnetization Constrained by MAVEN, InSight, and Zhurong: https://doi.org/10.1029/2025JE008986
9. AGU (2025), Modeling the Crustal Magnetic Field of Mars With Physics-Informed Neural Networks: https://doi.org/10.1029/2025JE009297
10. Grayver (2024), Unravelling the Electrical Conductivity of Earth and Planets, Surveys in Geophysics: https://doi.org/10.1007/s10712-023-09813-9
11. NASA PDS Geosciences Node, Gravity and geophysical data archives: https://pds-geosciences.wustl.edu/
12. NASA SPICE documentation, spacecraft geometry and ephemerides: https://naif.jpl.nasa.gov/naif/documentation.html
13. NASA GRAIL mission archive and science context: https://science.nasa.gov/mission/grail/
14. NASA MESSENGER mission science and data: https://science.nasa.gov/mission/messenger/
15. NASA MAVEN mission science and data: https://science.nasa.gov/mission/maven/

---

**Status:** Research/design guidance only. No Seedrift runtime implementation, tests, audits or validation are claimed by this document.
