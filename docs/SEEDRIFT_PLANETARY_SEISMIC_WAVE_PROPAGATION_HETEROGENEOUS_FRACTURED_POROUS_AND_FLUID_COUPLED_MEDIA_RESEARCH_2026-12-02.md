# Planetary Seismic Wave Propagation in Heterogeneous, Fractured, Porous and Fluid-Coupled Media
## Seedrift research and systems-design study — 2026-12-02

**Status:** Research and architecture guidance only. This document does not claim runtime implementation, test execution, validation, or mission-grade predictive capability.

## Executive synthesis

A planetary seismic wavefield is the response of a coupled material system, not simply a ray travelling through a velocity field. Elastic stiffness, density, attenuation, pore geometry, fracture compliance, fluid mobility, temperature, pressure, stress, grain contacts, layering, rough interfaces, topography and boundary conditions jointly determine wave speed, polarization, dispersion, reflection, transmission, conversion, scattering and decay. At some scales these structures can be homogenized into effective constitutive properties; at others they must be represented as explicit interfaces or discrete objects. Choosing the wrong scale can erase the very physics that a sensor is intended to constrain.

Seedrift should therefore distinguish: (1) the physical medium and its evolving state; (2) a forward wave-propagation calculation; (3) the instrument/platform/site observation process; (4) inversion and interpretation. The propagation model must never silently become the seismic observation or the inferred geological truth. A result should retain frequency band, source representation, material-model version, numerical method, boundary treatment, resolution, uncertainty and approximation flags.

The recommended strategy is hierarchical. Use analytic layered solutions and effective-medium approximations for broad screening; regional finite-difference or spectral-element solvers for calibrated waveforms; explicit fracture/poroelastic/discrete-contact models only in regions where their added parameters are observable; and reduced-order or precomputed response libraries for interactive simulation. Global, high-frequency, fully coupled poro-viscoelastic wave simulation is not a reasonable per-frame gameplay workload.

## 1. Scope, terminology and physical separation

This study covers propagation through heterogeneous solid interiors, fractured rock, porous media, granular regolith, fluid-saturated formations, ice, oceans and atmospheres. It includes seismic-acoustic coupling, scattering, surface/interface waves, anisotropy, viscoelasticity and numerical methods.

Keep these layers distinct:
- **Source physics:** impact, tectonic slip, volcanic cracking, thermal cracking, cryovolcanic activity, tidal fracture, machinery or controlled experiment.
- **Medium state:** geometry, density, constitutive tensors, porosity, permeability, saturation, temperature, pressure, stress, damage and interfaces.
- **Propagation:** solution of acoustic, elastic, poroelastic, viscoelastic or coupled field equations.
- **Observation:** sensor response, coupling, lander/platform motion, local environment, timing, noise and data gaps.
- **Inference:** source location, material-property estimation, tomography, attenuation, fracture interpretation and uncertainty.
- **Presentation:** filtered waveform, arrival picks, wavefield visualization and scientific interpretation.

A P-wave, S-wave or surface-wave label describes a wave mode in a specified regime; it does not guarantee that a complicated heterogeneous wavefield contains clean, separable phases. In porous media additional compressional modes and relative fluid-solid motion may exist. In strongly scattering media, energy may lose a simple ray-path identity while retaining statistical structure.

## 2. Governing continuum equations

For a linear elastic solid, momentum balance can be expressed as:
\[
\rho\,\ddot{u}_i = \partial_j\sigma_{ij} + f_i,
\qquad
\sigma_{ij}=C_{ijkl}\,\epsilon_{kl},
\qquad
\epsilon_{kl}=\tfrac12(\partial_k u_l+\partial_l u_k).
\]
Here density \(\rho\), stiffness tensor \(C_{ijkl}\), displacement \(u\), stress \(\sigma\) and body force \(f\) may vary spatially. In an isotropic homogeneous medium, P- and S-wave speeds reduce to familiar combinations of Lamé parameters and density. In anisotropic media, phase velocity, group velocity and polarization depend on direction and need not be parallel.

The acoustic approximation retains compressional pressure motion and is suitable for fluids or selected approximations, but it cannot represent shear propagation in solids. Elastic propagation is necessary where S waves, conversions, surface waves or solid shear response matter. Viscoelastic constitutive laws add memory or internal variables and produce frequency-dependent attenuation and dispersion. Poroelasticity adds fluid pressure and relative fluid-solid motion. Each added degree of freedom increases calibration requirements and numerical stiffness.

The model should expose its constitutive regime explicitly: acoustic fluid, isotropic elastic solid, anisotropic elastic solid, viscoelastic solid, poroelastic continuum, thin-interface fracture law, or coupled fluid-solid boundary. Do not infer a more complex regime merely because it is physically possible.

## 3. Heterogeneity, scale and effective medium theory

Heterogeneity spans grain contacts, pores, microcracks, joints, faults, layers, volcanic intrusions, impact breccias, crater ejecta, basins, crustal provinces and global interfaces. Its seismic effect depends on the ratio between heterogeneity scale and wavelength, as well as contrast, spatial correlation and geometry.

Three broad regimes are useful:
1. **Long wavelength relative to heterogeneity:** effective-medium or homogenized properties may approximate bulk response.
2. **Comparable wavelength and heterogeneity scale:** scattering, dispersion, mode conversion and coherent interference become important.
3. **Short wavelength relative to structures:** explicit interfaces, ray-like propagation or geometrical models may become useful, provided the medium is not too disordered.

These are not universal sharp thresholds. Strong impedance contrast, aligned structures and long-range correlations can invalidate simple averaging even when individual features are smaller than wavelength. Effective properties should include the averaging assumptions and frequency range for which they were derived.

Use hierarchical parameterization: regional background properties; subregional fabric and layering; explicit large fractures and interfaces; stochastic small-scale heterogeneity represented statistically. Do not resolve every pore in a planetary-scale mesh. Conversely, do not smear a kilometre-scale fault into a scalar attenuation value if its directional transmission is the target.

## 4. Fracture networks and compliant interfaces

Fractures influence waves through normal and tangential compliance, aperture, roughness, fill material, fluid pressure, connectivity, orientation, spacing and stress state. An open fracture can strongly reduce normal stiffness; a closed or mineralized fracture may transmit stress more effectively. A fluid-filled fracture can support pressure-mediated coupling and frequency-dependent effects. Fracture response changes with effective normal stress as contacts close or open.

Represent fracture populations with distributions rather than a single global fracture-density scalar:
- orientation and dip distributions;
- length, aperture and spacing distributions;
- connectivity and intersection topology;
- normal/tangential compliance;
- filling material and saturation;
- roughness/contact fraction;
- effective stress and pressure;
- persistence and damage history.

At continuum scale, crack-density and effective anisotropy models can represent aligned microcracks. At resolved interface scale, linear-slip or displacement-discontinuity conditions can express finite normal and tangential compliance. At larger scale, explicit fracture surfaces may be needed for wave guiding, strong scattering or fluid exchange. Discrete-element/contact models are relevant to granular or blocky regimes but should not be conflated with a continuum solver.

Fracture orientation produces directional velocity and attenuation, and may generate converted or scattered energy. Inversion cannot generally recover a unique fracture network from a limited set of waveforms. Preserve posterior or ensemble descriptions and distinguish directly observed anisotropy from geological interpretations of its cause.

## 5. Stress-dependent elasticity and nonlinear contacts

Granular contacts and rough fracture surfaces can produce stress-dependent stiffness. Increasing confining pressure may close compliant cracks and contacts, increasing effective wave speed; unloading can reopen them. Weakly cemented contacts may exhibit nonlinear elastic, hysteretic or inelastic responses. At sufficiently large strain, damage and new cracking invalidate a fixed linear constitutive model.

Use a bounded hierarchy:
- small-signal linear elasticity around a stated reference stress for ordinary passive wave propagation;
- stress-dependent effective stiffness for changing overburden, tidal loading or slowly evolving stress;
- nonlinear contact or damage mechanics for high-amplitude impacts, near-source zones or granular compaction;
- explicit fracture growth only in specialized event simulations.

Do not update stiffness arbitrarily from wave amplitude. Tie changes to a constitutive law, state variables and energy accounting. A propagation solver using frozen material properties should record the snapshot time and reference stress.

## 6. Porous media and Biot-type poroelasticity

A porous solid saturated by a mobile fluid supports coupled motion of the solid frame and pore fluid. Biot theory formalizes this coupling and predicts fast and slow compressional modes as well as shear motion. The relative motion of fluid and frame depends on porosity, permeability, tortuosity, fluid viscosity and density, frame moduli and frequency. The slow compressional mode is often strongly attenuated at seismic frequencies, but its importance is regime-dependent.

A minimally useful poroelastic material record includes:
- porosity and its spatial scale/definition;
- permeability tensor, not just scalar permeability when fabric is directional;
- tortuosity and pore-fluid density/viscosity/bulk modulus;
- solid-frame bulk and shear moduli;
- grain density and effective stress;
- saturation fractions and fluid connectivity;
- characteristic pore or patch scales;
- frequency/temperature domain of calibrated constitutive coefficients.

Biot's homogeneous single-fluid framework is foundational but may not capture mesoscopic fluid-pressure gradients, patchy saturation, squirt flow or discrete fractures. These can cause additional dispersion and attenuation. A model should state whether it represents global Biot flow, local squirt flow, mesoscopic wave-induced fluid flow, fracture flow, or an effective combination. Avoid adding several loss terms that describe the same dissipation twice.

For mixed fluid and porous regions, interface conditions matter. Open-pore and sealed-pore boundaries produce different pressure and flux behavior. Numerical coupling should conserve traction and satisfy appropriate fluid-pressure/normal-flux conditions. A water body over porous sediment is not equivalent to a single averaged elastic layer.

## 7. Fluid saturation, permeability and multiphase effects

Partial saturation can produce strong local pressure gradients between fluid patches, changing velocity and attenuation with frequency. Gas, liquid water, brine, melt and supercritical fluids have different compressibility, viscosity and density. Fluid substitution changes bulk modulus and sometimes the effective stress state; saturation is not merely a visual material label.

Potential planetary settings include:
- groundwater or brines in fractured crust;
- hydrothermal fluids around intrusions;
- magma and volatile-bearing melt;
- subsurface oceans beneath ice shells;
- brine pockets and saline ice;
- fluid-filled sediments on ocean floors;
- transient impact melt and vapor-bearing deposits.

A full multiphase reactive flow model is rarely necessary for the wave solver. Instead, a slower hydrology/thermal/cryosphere model can publish a versioned local saturation and fluid-property state. The seismic forward model consumes that snapshot. If fluid redistribution occurs during the wave event, couple the solvers only where timescale analysis justifies it.

## 8. Regolith, granular media and impact-gardened surfaces

Regolith is a mechanically unusual layer: loose particles, angular fragments, fines, voids, breccia, glass and compacted horizons may coexist. Wave transmission depends on contact stiffness, packing fraction, grain-size distribution, particle shape, friction, cohesion, overburden and impact gardening. Near-surface velocity can increase with depth as contacts strengthen under pressure, but local layering and ejecta deposits can complicate the trend.

Granular media may be modeled with:
- depth-dependent effective elastic properties for regional wave propagation;
- nonlinear contact models for local compaction and high-amplitude transients;
- discrete-element simulations for selected calibration experiments;
- stochastic scattering layers for unresolved fragment populations.

Do not model each grain globally. Preserve layer thickness, compaction state, grain-size statistics and contact-law family where they materially affect predicted observations. Lunar regolith, Martian soil, icy regolith and asteroid rubble piles should not share one universal parameter set.

Small bodies require special caution: low gravity and weak confinement can yield very low contact forces, unusual packing and large void fractions. A continuum elastic approximation may fail at scales where the medium is a sparse block-and-grain assembly. For those cases, use a discrete or hybrid model locally and report the scale where continuum behavior is assumed.

## 9. Scattering, coda and energy transport

Scattering redistributes wave energy through heterogeneity. Weak scattering may preserve identifiable direct arrivals while adding scattered phases. Strong multiple scattering can produce diffuse-like wavefields and long codas. Intermediate regimes are common and should not be forced into a binary ballistic-versus-diffuse classification.

Separate:
- **intrinsic attenuation:** conversion of organized mechanical energy into heat or internal degrees of freedom;
- **scattering loss from a coherent beam:** energy redirected away from the direct wave, not necessarily destroyed;
- **geometrical spreading:** amplitude reduction as energy spreads;
- **site/platform loss:** local coupling and instrument installation effects;
- **numerical damping:** artificial loss introduced by discretization or stabilization.

The coherent amplitude may decay due to both intrinsic and scattering effects, while total energy can remain within the modeled domain. A coda can contain useful information about heterogeneity and changing material state. Radiative-transfer or diffusion approximations can describe energy transport after appropriate conditions are met, but they do not preserve all phase information.

Store separate parameters for intrinsic Q, scattering mean free path or equivalent scattering descriptors, and numerical damping. Avoid fitting a single Q to a waveform whose decay also contains scattering, geometric spreading and site response.

## 10. Attenuation, dispersion and rheological memory

Anelastic media attenuate waves and exhibit dispersion: phase velocity depends on frequency. A constant-Q approximation can be convenient over a limited band, but is not a universal physical law across all frequencies and temperatures. Viscoelastic models such as generalized standard linear solids or relaxation spectra can approximate frequency-dependent behavior in time-domain solvers.

Temperature, pressure, grain size, crystal fabric, impurities, melt fraction and deformation mechanisms influence attenuation. For ice, dislocation motion, grain-boundary processes and proton reorientation can contribute, with strong temperature dependence. Extrapolation from laboratory conditions to planetary conditions requires explicit uncertainty.

The solver should track:
- frequency band and reference frequency;
- constitutive model and relaxation spectrum;
- Q or attenuation tensor where anisotropic;
- temperature/pressure calibration range;
- phase/group velocity dispersion;
- numerical implementation and stability limits.

Do not interpret a fitted effective Q as a unique microphysical diagnosis. Distinct combinations of intrinsic loss and scattering can yield similar observed amplitude decay.

## 11. Anisotropy and directional propagation

Anisotropy can arise from aligned cracks, mineral lattice-preferred orientation, sedimentary layering, stress-aligned features, foliated metamorphic fabrics and ice crystal orientation. The stiffness tensor determines directional wave speeds and polarizations. In anisotropic media, ray direction and energy propagation direction can differ.

Model options include isotropic, transversely isotropic, orthorhombic and fully anisotropic stiffness. Use the simplest symmetry supported by evidence. A transversely isotropic approximation may represent a dominant aligned fabric; orthorhombic or more general tensors require more observations and careful positive-definiteness checks.

For icy shells, crystal fabric, grain size, temperature and tidal stress may create directional propagation. For fractured crust, aligned cracks can produce azimuthal anisotropy. These mechanisms can be observationally similar, so preserve competing geological explanations.

## 12. Layering, interfaces and wave modes

At interfaces, waves reflect, transmit, refract and convert modes according to impedance, incidence angle, constitutive properties and boundary conditions. Layered media can support guided and trapped energy, including surface waves, interface waves and guided modes in low-velocity layers. Strong contrasts at crust-mantle, ice-ocean, sediment-water or regolith-bedrock boundaries can dominate the observed wavefield.

Relevant boundary classes:
- welded solid-solid interface;
- imperfectly bonded or fractured interface;
- fluid-solid interface;
- porous-fluid interface with open or sealed pores;
- free surface;
- ice-ocean boundary;
- rough or topographic surface;
- absorbing artificial computational boundary.

A ray approximation can miss finite-frequency diffraction, mode conversion and interference. A 1D layered model is useful for rapid sensitivity and interpretation, but cannot reproduce lateral basin edges, crater topography or fracture corridors. Use a hierarchy rather than assuming one method covers every scale.

## 13. Topography, craters, basins and rough boundaries

Planetary topography changes free-surface geometry, local incidence, surface-wave paths and scattering. Craters and basins contain fractured rims, breccia, ejecta, melt sheets, sediment fill and possible buried interfaces. Their effects can be much larger than a simple elevation correction.

The medium representation should distinguish:
- geometric surface elevation and slope;
- material layering and crater fill;
- fractured damage zones;
- ejecta thickness and compaction;
- melt-sheet thickness and properties;
- basin-scale sediment or ice deposits;
- roughness statistics below resolved mesh scale.

Use conforming meshes, cut-cell/immersed-boundary approaches or mapped grids where appropriate. Stair-step topography can generate artificial scattering. Numerical boundary reflections must not be mistaken for geological arrivals.

## 14. Fluid-solid and ocean-world coupling

A fluid layer supports acoustic pressure waves but not shear waves. At a fluid-solid boundary, pressure and normal velocity/traction conditions couple acoustic and elastic fields; shear motion remains in the solid. Ocean floors can generate converted phases and guided energy. A porous sediment layer beneath a fluid adds poroelastic coupling.

For icy moons, possible propagation paths include ice-shell body waves, surface waves, guided waves, basal ice modes, ocean acoustics and scattering from fractures, ridges, diapirs, brine pockets or thickness variations. A laterally variable 3D shell can substantially alter amplitude and phase. Tidal heating and temperature-dependent attenuation can make the shell heterogeneous in both space and time.

Enceladus and Europa should not be modeled as a generic uniform ice sphere. Shell thickness, temperature, porosity, fracture density, ocean depth, basal boundary and local geology remain uncertain. Build ensembles of plausible structures and predict observability rather than claiming a single deterministic waveform.

## 15. Seismo-acoustic coupling and atmospheric waveguides

Atmospheric pressure disturbances can couple into ground motion; ground motion can also radiate acoustic energy into an atmosphere. Coupling depends on surface impedance, wind, atmospheric stratification, frequency, source geometry and local topography. Mars InSight observations demonstrate that impact-generated infrasound can produce dispersive seismic signals after atmospheric propagation and ground coupling. Atmospheric winds and boundary-layer structure can also inject noise into seismometer records.

Treat the atmosphere as a separate propagation domain with a coupled boundary condition, not as a correction factor added after seismic propagation. Inputs include atmospheric density, temperature, sound speed, wind profile and stability. Outputs include incident pressure, ground traction/velocity and coupling transfer functions.

Other possible environments include Venus's dense atmosphere, Titan's thick nitrogen atmosphere, volcanic infrasound and impact-generated acoustic waves. Their coupling strengths and frequency bands differ. Do not generalize Mars observations directly to every world.

## 16. Rotational, strain and six-component wavefield observations

Conventional three-component translational seismometers measure ground acceleration/velocity/displacement along sensor axes. Rotational sensors measure angular motion; strainmeters and distributed acoustic sensing (DAS) observe spatial gradients or axial strain along a sensing path. These observables can add sensitivity to wavefield gradients, scattering and near-field effects.

The propagation model should produce a sufficiently rich field to derive the observation requested: displacement, velocity, acceleration, rotation, strain or pressure. A scalar waveform cannot later be promoted into a physically consistent six-component observation without additional field information. Rotational and array-derived estimates have distinct bandwidth, geometry, coupling and noise assumptions.

## 17. Planetary material regimes

| Environment | Dominant propagation concerns | Modeling caution |
|---|---|---|
| Moon | fractured crust, impact breccia, regolith, strong scattering, low attenuation at some depths | sparse array geometry and uncertain source/near-surface structure |
| Mars | regolith layering, crustal heterogeneity, atmosphere-ground coupling, impact infrasound | lander installation and atmospheric noise can dominate weak signals |
| Venus | high temperature, dense atmosphere, possible strong surface weathering and unknown crustal properties | terrestrial analogues require temperature/pressure qualification |
| Europa | cold ice, fracture networks, possible ocean coupling, tidal stress | ice rheology and shell geometry are uncertain |
| Enceladus | warm active south-polar region, cold shell, fractures, ocean and plume-related structure | strong lateral and thermal contrasts; 3D effects |
| Titan | water-ice crust, organic-rich surface deposits, dense atmosphere and possible internal ocean | surface materials and atmospheric coupling differ from Earth/Mars |
| Asteroids/small bodies | rubble piles, weak confinement, voids, boulders, granular contacts | continuum elasticity may fail at relevant scales |

These are research hypotheses and parameterization targets, not claims that each world has a measured full seismic model.

## 18. Numerical method selection

No single solver is best for all regimes.

**Finite difference (FD):** efficient on structured grids, mature for wave propagation and suitable for large regular domains. Stair-step geometry, anisotropy, complex interfaces and heterogeneous material assignment need careful treatment. Staggered-grid schemes can improve stability and variable-density handling.

**Finite element (FE):** flexible geometry and material coupling; suitable for complex boundaries, poroelasticity and coupled acoustic-elastic systems. Mesh quality, dispersion, conditioning and memory cost matter.

**Spectral element (SEM):** high-order accuracy on hexahedral elements and useful for complex 3D wavefields; mesh construction and high-frequency resolution remain costly.

**Discontinuous Galerkin (DG):** local element coupling, flexible meshes and interface treatment; useful for discontinuous material properties and anisotropic fractures, but computational and implementation complexity can be high.

**Boundary element methods:** efficient for selected homogeneous or layered domains with boundary-focused unknowns, but less convenient for strongly heterogeneous volumetric interiors.

**Discrete element/contact methods:** represent granular particles and contact networks directly; suitable for local regolith/rubble calibration and nonlinear compaction, not planetary-scale wave simulation.

**Hybrid methods:** combine continuum far-field propagation with explicit fracture, granular or fluid subdomains. Coupling must conserve flux and avoid artificial reflections.

The choice should be tied to target observable, wavelength, geometry, constitutive complexity, available calibration and computational budget. Method selection is part of the scientific provenance, not an invisible implementation detail.

## 19. Numerical resolution, stability and absorbing boundaries

Spatial and temporal discretization must resolve the shortest relevant wavelength and highest modeled frequency for the chosen numerical order. A mesh that is adequate for low-frequency global modes may be inadequate for high-frequency regolith scattering. Stability limits depend on wave speed, element size and solver formulation. High-contrast materials can impose stricter time steps.

Use absorbing layers, perfectly matched layers (PML) or validated nonreflecting boundaries where the physical domain is truncated. Check PML performance for anisotropic, attenuating and grazing-incidence waves. Poorly configured absorbing boundaries can generate artificial late arrivals or amplitude decay.

Track:
- mesh and polynomial order;
- minimum wavelength and points-per-wavelength criterion;
- time step and stability bound;
- numerical dispersion estimate;
- PML thickness and parameterization;
- conservation/energy diagnostics;
- numerical damping and solver tolerance;
- convergence study and benchmark identifiers.

Do not claim a waveform is physically meaningful solely because the solver completed. Numerical verification is a separate future task.

## 20. Multiscale and reduced-order execution strategy

A practical planetary simulator needs tiers:
1. **Interactive tier:** precomputed transfer functions, analytic layered approximations, coarse travel-time/energy models and event-triggered visualizations.
2. **Regional tier:** selected 2D/3D finite-difference or spectral-element simulations for local observatories, crater basins or active fracture regions.
3. **Research tier:** high-order 3D elastic/poroelastic/viscoelastic solvers, stochastic heterogeneity ensembles and inversion.
4. **Microphysics tier:** discrete contacts, pore-scale flow, fracture-fluid interaction and laboratory-scale calibration.

The interactive simulation should not run full-waveform 3D propagation every frame. It can schedule bounded event jobs, query cached Green's functions or response libraries, and degrade gracefully to approximate propagation with explicit fidelity labels. Cache keys must include medium snapshot, source mechanism, frequency band, solver version, boundary configuration and receiver geometry.

## 21. Coupling to existing Seedrift systems

The existing Seedrift research corpus already separates planetary interiors, tectonics, impact mechanics, hydrology, cryosphere, atmosphere, geodesy, seismic sources, observatory networks, noise, ambient-noise interferometry, tomography and inversion. Wave propagation should consume their versioned state rather than take ownership of their physics.

Proposed dependencies:
- Planetary geodesy supplies coordinate frames, local tangent frames and elevation/topography.
- Interior/tectonic systems supply crustal layering, thermal state, stress and long-term material evolution.
- Fracture and impact systems supply damage zones, fracture geometry, breccia, melt and compaction state.
- Hydrology and hydrothermal systems supply saturation, fluid properties and pore pressure snapshots.
- Cryosphere supplies ice temperature, fabric, grain size, shell geometry and ocean boundaries.
- Atmosphere supplies density, temperature, wind and acoustic source/receiver conditions.
- Source models supply event origin, force/moment representation and source-time function.
- Observatory systems supply station geometry, sensor type, coupling and deployment state.
- Noise and observation systems add environmental interference, instrument self-noise and platform motion.
- Tomography/inversion consumes simulated or observed waveforms but does not mutate the forward medium as if its estimates were truth.

## 22. Proposed Seedrift architecture

These are proposed boundaries, not verified existing runtime classes.

### Material and geometry
- **SeismicMaterialRegistry:** versioned density, elastic tensor, attenuation law and regime metadata.
- **PlanetaryHeterogeneityField:** multiscale stochastic and deterministic heterogeneity descriptors.
- **FractureNetworkField:** fracture orientation, aperture, compliance, connectivity, fill and stress dependence.
- **PorousMediaPropertyField:** porosity, permeability, tortuosity, saturation and frame/fluid properties.
- **GranularRegolithModel:** compaction, contact stiffness, grain statistics and depth dependence.
- **PlanetaryInterfaceRegistry:** surface, layer, fluid-solid, ice-ocean and imperfect-contact boundaries.
- **SeismicConstitutiveStateService:** temperature/stress/saturation-dependent material snapshots.
- **SeismicMediumSnapshotArchive:** immutable medium versions used by each simulation.

### Propagation and coupling
- **SeismicPropagationCoordinator:** selects a solver tier and schedules bounded jobs.
- **ElasticWaveSolverAdapter:** elastic and anisotropic solid propagation.
- **PoroelasticWaveSolverAdapter:** coupled frame-fluid propagation.
- **ViscoelasticAttenuationAdapter:** frequency-dependent loss and dispersion.
- **FractureInterfaceSolver:** compliant interface and fracture-scattering treatment.
- **GranularWaveResponseAdapter:** reduced or discrete-contact regolith response.
- **FluidSolidCouplingService:** acoustic-fluid/elastic-solid boundary coupling.
- **SeismoAcousticCouplingService:** atmospheric pressure-ground interaction.
- **WavefieldScatteringEstimator:** coherent/incoherent energy and coda descriptors.
- **WavefieldObservationSampler:** derives translational, rotational, strain and pressure observables.
- **WavePropagationCache:** deterministic response-library storage and invalidation.
- **WavePropagationProvenanceArchive:** solver inputs, outputs, approximation and uncertainty metadata.

## 23. Data contracts and provenance

A medium snapshot should contain:
- body/region identifier and spatial reference frame;
- geometry/mesh or effective-medium scale;
- density and constitutive tensor;
- acoustic/elastic/viscoelastic/poroelastic regime;
- fracture and heterogeneity descriptors;
- porosity, permeability and saturation where relevant;
- temperature, pressure and effective stress;
- frequency validity range and calibration provenance;
- uncertainty and competing model variants;
- source-system versions and snapshot timestamp.

A propagation request should include:
- source event and source-time function;
- source mechanism and coordinate frame;
- receiver geometry and requested observable;
- frequency band and time window;
- medium snapshot identifier;
- solver/method/order and mesh policy;
- boundary conditions and absorbing layer settings;
- fidelity tier and resource budget;
- deterministic seed for stochastic heterogeneity;
- requested uncertainty ensemble size.

A result should include:
- waveform or field representation;
- receiver/component coordinate convention;
- time base and units;
- solver and constitutive versions;
- numerical quality indicators;
- energy/flux diagnostics;
- approximation and omitted-physics flags;
- uncertainty ensemble or sensitivity metadata;
- cache key and reproducibility fingerprint.

Never store only a waveform with no record of the medium, source, solver and receiver configuration that produced it.

## 24. Conservation, causality and deterministic execution

For linear elastic propagation in a closed, lossless domain, energy should be exchanged between kinetic and strain energy subject to source work and boundary flux. With attenuation, energy is dissipated through a specified constitutive mechanism. With scattering, energy is redistributed, not automatically destroyed. Fluid-solid coupling transfers energy between phases; it must not create or remove energy numerically without an accounted boundary/source term.

Use event causality:
1. source event is finalized or assigned a revision;
2. medium snapshot is selected;
3. propagation job is created with immutable inputs;
4. solver produces a versioned result;
5. observation model applies receiver/platform/instrument response;
6. inference services consume the observation;
7. later medium revisions create new jobs rather than rewriting prior results.

The same seed, snapshot, source, solver version and request should produce reproducible results within documented numerical tolerances. Job scheduling should be bounded by simulation time and compute budget. A long time jump should not trigger unbounded backfill of every possible high-frequency waveform.

## 25. Failure safeguards

1. Do not confuse coherent amplitude loss with intrinsic energy dissipation.
2. Do not apply a single Q value to all frequencies and materials without a stated approximation.
3. Do not assume fractures are isotropic or uniformly distributed.
4. Do not treat all porous media as fully saturated or single-fluid Biot media.
5. Do not double-count Biot flow, squirt flow, patchy saturation and empirical attenuation.
6. Do not use continuum elasticity unquestioningly for weakly confined rubble piles.
7. Do not homogenize interfaces whose geometry is the target of the experiment.
8. Do not infer unique fracture geometry from one directional data set.
9. Do not interpret numerical boundary reflections as geological phases.
10. Do not claim a solver is validated because it produces visually plausible wavefronts.
11. Do not mix atmospheric pressure signals with ground-generated seismic sources without coupling metadata.
12. Do not use a medium snapshot after its material state has changed without recording the stale snapshot.
13. Do not silently replace missing physical parameters with precise-looking defaults.
14. Do not extrapolate laboratory ice or rock rheology outside calibrated temperature/pressure/frequency ranges without uncertainty.
15. Do not run global high-frequency poroelastic simulations in interactive frame loops.
16. Do not overwrite prior waveforms when a source, medium or solver revision changes.
17. Do not allow inversion products to mutate the authoritative physical medium.
18. Do not interpret a non-detection as proof that a source or interface does not exist.

## 26. Integrated scenarios

1. **Lunar impact through regolith:** impact source launches body and surface waves; layered regolith and fractured ejecta scatter energy; sensor coupling and instrument noise produce an observation distinct from the true field.
2. **Martian impact infrasound:** atmospheric waveguide transports infrasound; pressure couples into the ground; a layered near-surface structure shapes dispersive seismic records.
3. **Fractured basalt under tidal stress:** effective normal stress changes compliant fracture response; anisotropic transmission and attenuation vary with tidal phase.
4. **Hydrothermal intrusion:** fluid saturation and temperature modify poroelastic properties; waveforms change as pressure diffuses between fractures and matrix.
5. **Partially saturated regolith:** gas-liquid patch distribution produces frequency-dependent attenuation not represented by a single saturated-medium model.
6. **Lunar basin:** rough topography, breccia, melt sheet and basin fill create mode conversions, guided energy and complex coda.
7. **Europa ice shell:** cold ice fabric and fracture zones influence body/surface waves; a basal ocean imposes a fluid-solid boundary.
8. **Enceladus south polar terrain:** warm, tidal and fractured ice contrasts with colder shell; a 3D model predicts strongly receiver-dependent amplitudes.
9. **Titan seismo-acoustics:** atmospheric propagation and surface coupling differ from Mars due to atmospheric composition and structure.
10. **Asteroid rubble pile:** weak confinement and sparse contacts produce a granular response; continuum approximation is compared against local discrete-element calibration.
11. **Volcanic conduit:** melt and gas pockets create strong impedance contrasts and fluid-solid conversion; source and propagation uncertainties remain separate.
12. **Fracture-zone observatory:** direct translational and rotational sensors sample gradients and scattering; the observation model accounts for installation coupling.
13. **Ocean-floor station:** acoustic water column, porous sediment and elastic crust are coupled; interface conditions determine converted arrivals.
14. **Thermal cracking episode:** damage state evolves after an event; a new medium snapshot changes subsequent propagation but does not rewrite earlier records.
15. **Regional response cache:** common source-medium-receiver configurations reuse deterministic response libraries; cache invalidates on medium or solver version change.
16. **Model disagreement:** elastic, poroelastic and stochastic-scattering models predict different waveforms; the archive retains alternatives and reports discriminating observables.

## 27. Resource and fidelity policy

The expensive dimension is not simply planet size. Cost grows with domain volume, maximum frequency, material contrast, number of constitutive fields, number of receivers, ensemble size and simulation duration. Higher frequencies require finer spatial and temporal resolution. Poroelastic and viscoelastic models add state variables and memory. Explicit fracture surfaces and complex topography increase mesh cost.

Recommended policy:
- interactive: low-frequency, low-order or precomputed response approximation;
- local event: bounded regional solve with selected heterogeneity;
- research: offline high-order solver and ensembles;
- microphysics: isolated calibration experiments, not continuous planetary simulation.

Every approximation should have a declared use envelope. If the requested frequency or geometry exceeds that envelope, either schedule a more capable tier or return an explicit lower-fidelity result. Do not silently fabricate missing waveform detail.

## 28. Relationship to prior seismic research

This domain depends on and extends:
- planetary seismic noise and instrument self-noise research;
- ambient-noise interferometry and passive seismic imaging;
- seismic array geometry and rotational/six-component sensing;
- source localization, moment tensors and event catalogues;
- tomography, full-waveform inversion, anisotropy and attenuation;
- impact-induced seismicity and acoustic phenomena.

The propagation model provides the forward physical bridge among source, medium and receiver. Tomography and inversion attempt to infer medium properties from observations; they are not substitutes for the forward model. Ambient-noise interferometry uses recorded wavefields and correlations under assumptions about source illumination and station response. Network design chooses observations that discriminate between competing propagation and interior models.

## 29. Research and implementation dependency order

1. Define shared units, coordinate conventions, medium snapshot schema and provenance.
2. Establish analytic homogeneous and layered acoustic/elastic reference cases.
3. Add variable-density elastic propagation with verified free-surface and absorbing boundaries.
4. Add anisotropic constitutive tensors and directional fracture-effective-medium approximations.
5. Add compliant fracture interfaces and scattering statistics.
6. Add viscoelastic attenuation/dispersion with calibrated frequency ranges.
7. Add poroelastic media and explicit fluid-solid boundary coupling.
8. Add granular-regolith effective properties and local discrete-contact calibration.
9. Add atmosphere-ground and ocean-floor coupling.
10. Integrate rotational/strain observation sampling and instrument/platform response.
11. Build deterministic response caching and resource-tier scheduling.
12. Connect versioned waveforms to event catalogues, ambient-noise processing and inversion.
13. Only then consider selective 3D high-order solvers for mission-relevant regions.

This is a proposed dependency order, not an implementation status report. Validation should eventually include analytic solutions, manufactured solutions, energy/flux balance, mesh/time convergence, cross-solver benchmarks, laboratory analogues and blind synthetic recovery. Those activities were not performed as part of this research document.

## 30. Open questions and next research pipeline

- How should Seedrift represent spatially correlated heterogeneity without storing enormous explicit voxel fields?
- Which fracture statistics can be inferred from realistic planetary array geometries?
- What constitutive models best span low-temperature ice, warm tidal ice and partially molten zones?
- How can pore-scale and fracture-scale fluid flow be reduced into frequency-dependent effective laws without double counting?
- When do small-body contact networks invalidate continuum seismic propagation at mission-relevant wavelengths?
- How should uncertainty in source mechanism, near-source damage and receiver coupling be propagated into wavefield predictions?
- What is the minimum wavefield representation needed to support translational, rotational and strain observations consistently?
- How should seismic propagation couple to planetary atmospheric acoustics and ocean acoustics in one energy-consistent framework?
- Can reduced-order models preserve phase and coda information sufficiently for event detection and inversion?
- Which planetary targets have enough plausible sources and receiver geometry to justify complex coupled simulations?

The next research areas should broaden beyond propagation mechanics: seismic source-medium interaction and near-source damage; planetary seismo-acoustic observatory systems; laboratory-to-planetary constitutive scaling; and integrated multi-physics observability/mission design. Each should be treated as a complete research domain before moving on.

## 31. Selected scientific references

1. Kimura, M. (2024). *Introduction to Biot's theory of poroelastic wave propagation*. Acoustical Science and Technology 45(1), 9–15. https://doi.org/10.1250/ast.e23.39
2. *Seismic wave modeling of fluid-saturated fractured porous rock: including fluid pressure diffusion effects of discretely distributed large-scale fractures* (2024). Solid Earth 15, 535. https://se.copernicus.org/articles/15/535/2024/
3. *Seismic wave propagation in coupled fluid and porous media: A finite element approach* (2024). Near Surface Geophysics. https://doi.org/10.1111/1365-2478.13562
4. *Three-dimensional wave propagation and earthquake dynamic rupture simulations in complex poroelastic media* (2025). Geophysical Journal International 242(2). https://doi.org/10.1093/gji/ggaf184
5. *Research progress and current status of dynamic wave propagation characteristics in rock mass: A review* (2026). https://doi.org/10.1002/dug2.70080
6. *A unified model for characterizing wave propagation in a microcracked porous background with intersecting fractures* (2026). Geophysical Journal International. https://academic.oup.com/gji/article/247/3/ggag395/8853768
7. *Unified Theory of Elastic Nonlinearity for Stress-Dependent Wave Propagation in Porous and Fractured Rocks With Weakly Cemented Contacts* (2025). Journal of Geophysical Research: Solid Earth. https://doi.org/10.1029/2025JB031745
8. *Time-domain modelling of anisotropic poro-viscoelasticity: a unified framework for Biot and squirt flow mechanisms* (2026). Geophysical Journal International. https://doi.org/10.1093/gji/ggag241
9. *Exact Riemann solver of the discontinuous Galerkin method for seismic wave propagation in an anisotropic background with anisotropic fractures* (2025). Geophysics 90(4), T127–T139. https://doi.org/10.1190/geo2024-0155.1
10. *DG-TSEM: A discontinuous Galerkin tetrahedral spectral element method for elastic wave propagation in complex geological models* (2026). Journal of Applied Geophysics 244. https://doi.org/10.1016/j.jappgeo.2025.106006
11. *Seismic scattering regimes from multiscale entropy and frequency correlations* (2024). Geophysical Journal International 237(2), 1109–1128. https://doi.org/10.1093/gji/ggae098
12. *Simulation of multiple scattering of seismic waves: energy, displacement and their gradients* (2026). Geophysical Journal International 244(2). https://doi.org/10.1093/gji/ggaf504
13. *A Physics-Based Frequency-Temperature Seismic Anelastic Attenuation Model for Planetary Ice Shells* (2026). Earth and Space Science. https://doi.org/10.1029/2026EA005178
14. *Seismic Wavefield Modeling of Enceladus: Challenges and Opportunities Presented by a 3D Ice Shell* (2024). Journal of Geophysical Research: Planets. https://doi.org/10.1029/2024JE008644
15. Xu, Z. et al. (2022). *Modeling Seismic Recordings of High-Frequency Guided Infrasound on Mars*. Journal of Geophysical Research: Planets. https://doi.org/10.1029/2022JE007483
16. *Inferring the Speed of Sound and Wind in the Nighttime Martian Boundary Layer From Impact-Generated Infrasound* (2024). Geophysical Research Letters. https://doi.org/10.1029/2024GL109726
17. *A Comodulation Analysis of Atmospheric Energy Injection Into the Ground Motion at InSight, Mars* (2021). Journal of Geophysical Research: Planets. https://doi.org/10.1029/2020JE006538

## Conclusion

Planetary seismic propagation should be modeled as a hierarchy of coupled wave physics and evolving material state. Fractures, pores, granular contacts, fluids, ice fabric, topography and atmosphere-ocean boundaries are not decorative modifiers: they control the signals that observatories can detect. Seedrift should make these mechanisms explicit, versioned and uncertainty-aware while using solver tiers appropriate to the target frequency and computational budget. The most important architectural boundary is to keep physical medium state, forward propagation, instrument observation and scientific inference separate.

**Implementation status:** No runtime code changed. No tests, audits or validation were run. This document records research and proposed architecture only.
