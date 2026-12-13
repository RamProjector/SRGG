# Seedrift Research: Planetary Interior Seismology, Core–Mantle Boundary Dynamics, Inner-Core Evolution and Deep Interior Coupling

**Date:** 2026-12-02  
**Scope:** Comprehensive research and architecture guidance only  
**Target:** Seedrift planetary interiors, seismic observatories, deep-time evolution and coupled geophysical inference  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

A planetary interior is not a stack of static concentric layers. It is a thermochemical, mechanical, gravitational, electromagnetic and rotational system whose boundaries migrate and whose observable signatures are indirect. Core formation records accretion and giant impacts; core cooling and crystallization alter buoyancy and available dynamo power; mantle heat extraction changes core boundary conditions; rotation and magnetic fields exchange angular momentum; and tides redistribute energy in strongly forced bodies. Seismic waves, normal modes, gravity, magnetic induction, tides, libration, heat flow and geochemistry constrain different aspects of this system, but none uniquely determines the complete interior.

Seedrift should model authoritative interior state separately from observation and inference. The physical model owns mass, composition, phase, temperature, pressure, density, elastic moduli, viscosity, conductivity, fluid velocity, rotation, magnetic state and boundary geometry. Forward solvers derive wave propagation, normal modes, heat transport, buoyancy, gravitational and electromagnetic coupling. Instruments generate imperfect observations with geometry, timing, calibration, noise and detection limits. Inversion produces versioned candidate models with covariance, resolution and alternative hypotheses; it must never silently overwrite physical state.

The key architectural principle is **coupled budgets with modular solvers**. Energy, mass, chemical species and angular momentum cross boundaries through explicit fluxes and torques. A solver may approximate a process, but it must expose assumptions, units, time scale, conservation residual and uncertainty. High-cost magnetohydrodynamics, mineral physics, 3D mantle convection and full-waveform seismic calculations belong in regional, episodic or offline tiers, not unconditional per-frame work.

## 1. Research questions and boundaries

This research covers:
- Accretion, giant impacts, metal segregation, magma-ocean evolution and inherited structure.
- Core composition, equations of state, phase diagrams and mineral physics.
- Inner-core nucleation, growth, crystallization, latent heat and compositional buoyancy.
- Core–mantle boundary heat flux, topography, chemical exchange and basal mantle structures.
- Mantle convection, plumes, large low-shear-velocity provinces and basal magma oceans.
- Body waves, normal modes, free oscillations, attenuation, anisotropy and scattering.
- Electromagnetic, gravitational, topographic, viscous and tidal coupling.
- Dynamo energy/entropy budgets and deep-time magnetic records.
- Comparative interiors of rocky planets, giant planets, icy moons and small bodies.
- Sparse seismic networks, multi-instrument constraints and honest uncertainty.
- Seedrift architecture, persistence, observability and simulation scheduling.

This complements prior Seedrift research on seismic catalogues, tomography, heterogeneous propagation, source–medium interaction, ambient-noise interferometry, observatory operations, geophysical fields, remote sensing, tectonics, mantle convection, cryospheres and ocean worlds.

## 2. Formation: accretion, differentiation and inherited structure

Planetary cores form through accretion and differentiation. Dust and planetesimals assemble into larger bodies; collisions merge, disrupt, heat and sometimes partially vaporize material. Metal-rich phases may segregate from silicate material through sinking diapirs, emulsification, percolation or magma-ocean processes. The degree of metal–silicate equilibration during each impact depends on impact energy, geometry, pressure, temperature, oxidation state and mixing. It is unsafe to initialize all bodies with one universal differentiation event or identical core fraction.

A formation model should retain accreted mass/composition by episode; impactor and target differentiation state; metal/silicate equilibration fraction and pressure; melt fraction and magma-ocean depth; metal droplet distribution and segregation efficiency; oxidation state and volatile inventory; isotopic partitioning assumptions; and residual heterogeneity with uncertainty.

Giant impacts may produce partial mantle mixing, core merging, erosion, volatile loss and nonuniform thermal states. A reduced Seedrift tier can represent these as bounded mass/energy/species transfer events. A higher-fidelity tier can couple impact hydrodynamics, metal segregation and thermochemical evolution. A collision should not merely change a core-radius scalar: it can change angular momentum, composition, mantle stratification and subsequent cooling.

## 3. Core composition, equations of state and mineral physics

Core composition is not synonymous with pure iron. Fe-Ni is a useful baseline for many terrestrial bodies, but sulfur, silicon, oxygen, carbon and hydrogen can affect density, melting relations, viscosity, electrical and thermal conductivity, partitioning and buoyancy. The admissible mixture differs by planet and formation pathway. Pressure and temperature vary strongly with depth; phase boundaries and equations of state must be evaluated within calibrated domains.

A layer's minimum thermodynamic state includes pressure, temperature, density, composition, phase fraction and material-model identifier. Derived properties include bulk and shear moduli, sound speeds, thermal expansivity, heat capacity, viscosity and electrical/thermal conductivity. Store ranges and validity conditions, not one context-free constant.

Recommended hierarchy:
1. Analytic reference profiles for rapid initialization.
2. Tabulated equations of state and phase diagrams with interpolation bounds.
3. Composition-dependent mineral-physics models for selected regions and epochs.
4. Experimental/ab initio-informed parameter ensembles for research runs.

Out-of-domain extrapolation must be explicit and flagged. A solver must not quietly extrapolate laboratory relations beyond their pressure/temperature calibration and present the result as measured truth.

## 4. Inner-core nucleation, growth and crystallization

For a differentiated rocky planet with a liquid metallic outer core, a solid inner core may form when the core adiabat intersects the composition-dependent liquidus and nucleation becomes possible. Growth releases latent heat and partitions light elements into remaining liquid. Thermal and compositional buoyancy can contribute to convection and dynamo power. History depends on composition, thermal conductivity, mantle heat extraction, initial temperature, nucleation barriers, phase relations and possible early stratification.

Wilson et al. (2025) review supercooling and the possibility of distinct rapid and slower growth regimes; smooth equilibrium growth is not a universally sufficient assumption. Seedrift should allow competing nucleation histories rather than hard-code one age or monotonic growth law.

State variables include inner-core radius/shape, solid fraction, crystallization rate, latent heat, light-element partition coefficients, residual liquid composition/density, thermal and compositional buoyancy, crystal texture and anisotropy, and nucleation regime confidence.

A growth update must reconcile solid mass gained with liquid mass lost, species partitioning and latent heat. It must not create or destroy iron or light elements. Inner-core convection, translation, deformation and anisotropic growth are hypotheses with different rheological requirements and should remain separate model alternatives.

## 5. Outer-core convection and dynamo energy sources

A dynamo requires electrically conducting fluid motion capable of sustaining magnetic induction against diffusion. Convection can be driven by secular cooling, latent heat, compositional buoyancy from inner-core growth, thermal or compositional gradients, and sometimes tidal or precessional forcing. Available power is not identical to magnetic-field strength; geometry, flow scales, rotation, diffusivity and boundary conditions matter.

A planetary energy ledger should separate secular cooling; latent heat; gravitational energy from compositional segregation; chemical/thermal buoyancy work; radiogenic heating where relevant; tidal/mechanical forcing; conductive heat loss; and viscous/ohmic dissipation.

Entropy production imposes a further constraint: not all thermal energy is available to drive a dynamo. Thermal conduction along an adiabat can consume entropy production capacity without supplying convective power. Do not use an arbitrary magnetic-activity meter as a substitute for energy and entropy accounting.

Use tiers: low-cost parameterized dynamo viability from core heat flux/composition; reduced-order flow and magnetic evolution for long spans; 3D rotating magnetoconvection/MHD in selected research episodes. A dynamo can weaken, become multipolar, reverse or cease depending on evolving regime. Avoid deterministic reversal schedules unless deliberately authored as fiction.

## 6. Core–mantle boundary structure and exchange

The CMB is a major thermal and chemical boundary. Heat flux can be heterogeneous due to mantle convection, basal structures, plumes, slabs, topography and lateral thermal conductivity. Chemical reactions and exchange may alter the top of the core or basal mantle. A thermally stable layer can suppress vertical mixing even when deeper core regions convect. CMB topography affects pressure, flow and coupling.

Represent mean radius and resolved topography; local heat-flux field and uncertainty; thermal/compositional boundary-layer thickness; conductive and convective flux; chemical exchange rates and species inventory; stratified zones; and boundary roughness/coupling coefficients.

Hydrous magma-ocean crystallization has been proposed as one mechanism influencing early Earth's CMB mineralogy and structure (Hu, 2024). This illustrates why the CMB should retain formation history and chemical context, not be an eternally inert sphere.

Do not assume the CMB is isothermal, chemically impermeable or perfectly spherical. Support heterogeneous heat flow, episodic exchange and alternative boundary-layer hypotheses.

## 7. Mantle basal structures, plumes and large low-shear-velocity provinces

Mantle convection controls long-term heat extraction from the core. Basal thermal and chemical heterogeneity can create large low-shear-velocity provinces, ultra-low velocity zones, plume roots and dense accumulations. Seismic anomalies can reflect temperature, composition, partial melt, anisotropy or combinations. Low shear velocity is not a unique thermometer or direct map of one material.

A coupled model should expose mantle-to-core heat-flux maps, basal temperature/composition and time-dependent plume/slab interactions. If full mantle convection is too expensive, use a reduced-order model preserving spatial heterogeneity and aggregate heat budget. Uniform CMB heat flux is acceptable only as a documented low-fidelity baseline.

Plumes can change surface volcanism, crustal production and atmosphere through delayed causal chains. Do not teleport a plume to a surface volcano: preserve ascent delay, melt generation, lithospheric filtering and uncertain pathways.

## 8. Seismic body-wave observables and deep phases

Seismic body waves sample interior structure through travel times, amplitudes, polarization and waveform shape. P and S waves respond differently to compressional and shear properties; liquid regions do not support ordinary shear propagation. Core-transiting phases, reflections and conversions constrain boundaries and velocity contrasts. Shadow zones arise from refraction and geometry, not arbitrary invisible map regions.

A seismic model should represent source origin time/location/mechanism/source-time function; P/S and converted/reflected phases; travel-time curves and ray geometry; frequency-dependent attenuation and scattering; anisotropic velocity and polarization; boundary reflection/transmission; instrument response and site coupling; phase-pick uncertainty and association confidence.

Ray theory is efficient when wavelengths are small relative to structural scales. Finite-frequency and full-wave methods are needed when diffraction, strong heterogeneity or waveform detail matters. Use the simplest solver whose assumptions remain valid; record solver and frequency band in each product.

## 9. Normal modes and free oscillations

Large earthquakes and impacts can excite global free oscillations. Spheroidal modes involve coupled radial/tangential displacement; toroidal modes are primarily shear/rotational. Frequencies, quality factors, eigenfunctions and splitting depend on density, elastic structure, rotation, ellipticity, anisotropy and attenuation. Normal modes integrate information across a body and complement local travel-time constraints.

Store mode family and order; predicted eigenfrequency/uncertainty; observed spectral peak and detection confidence; mode splitting/coupling; quality factor and band; model version; windowing, source excitation and instrument response. Mode identification is difficult in sparse/noisy data. Do not treat every spectral peak as a uniquely identified mode. Retain competing assignments and non-detections.

## 10. Attenuation, scattering and anisotropy

Amplitude loss combines intrinsic anelastic attenuation, scattering, geometrical spreading, focusing/defocusing, source radiation and instrument/site response. These mechanisms must not be collapsed into one arbitrary damping coefficient. Quality factor varies with frequency, temperature, composition, melt, grain size, pressure, fluids and rheology. Anisotropy can arise from crystal preferred orientation, aligned cracks, flow fabrics, layering or stress.

Use separate parameter fields and observation operators for intrinsic attenuation, scattering strength/correlation length, elastic anisotropy/symmetry class, frequency-dependent dispersion, and source/path/site terms.

Inner-core anisotropy illustrates how seismic observations, texture, growth and deformation interact. Its interpretation remains debated; retain alternative mechanisms and spatial patterns rather than label one explanation as truth.

## 11. Rotation, differential rotation and torsional oscillations

A rotating planet's interior can have distinct angular velocities in mantle, liquid core, solid inner core, oceans and atmosphere. Differential rotation varies over time. Torsional oscillations are geostrophic motions in liquid core that exchange angular momentum with the mantle and correlate with geomagnetic secular variation.

Represent angular momentum by component and track torque exchanges. If the core speeds up, another component or external reservoir must experience the balancing torque unless the system explicitly exchanges angular momentum with an orbit or external body. Use subcycling or reduced-order exchange for separated timescales rather than one global timestep.

## 12. Core–mantle coupling mechanisms

Torque mechanisms include electromagnetic coupling through magnetic fields and conducting boundary layers; topographic pressure forces on non-spherical boundaries; gravitational coupling between density anomalies; viscous boundary-layer coupling; tidal coupling; and mechanical coupling through solid inner-core interactions.

Each mechanism should expose torque vector, reference frame, equal-and-opposite reaction, uncertainty and applicability. Avoid adding multiple empirical torque terms calibrated to the same length-of-day variation without checking double counting.

Coupling can influence length-of-day variation, polar motion, libration and geomagnetic secular variation. The same observation may be explained by multiple torque combinations. Inversion products should show trade-offs and preserve candidate mechanisms.

## 13. Planetary heat flow and deep energy budgets

Interior thermal evolution spans accretion through present cooling. Initial heat, radiogenic sources, latent heat, tidal dissipation, differentiation and secular cooling compete with conduction, convection, volcanism and surface radiation. Core heat flow depends on mantle dynamics and boundary conditions; mantle heat flow depends on crust, lithosphere, water, composition and tectonic regime.

A layer budget can be expressed as dE/dt = Q_in - Q_out + Q_internal + W_mechanical. This is a bookkeeping pattern, not a universal constitutive law. Track sensible heat, latent heat, chemical/gravitational energy and mechanical work separately where resolved.

Every inter-layer heat flux must appear as an equal-and-opposite transfer. Do not count latent heat as both independent source and part of sensible heat. Track radiogenic inventory and decay products where deep-time fidelity requires it. Conservation residuals should be visible diagnostics, not silently corrected by arbitrary temperature nudges.

## 14. Inversion and interior model families

Interior reconstruction is underdetermined. Seismic travel times constrain path-integrated velocities; normal modes constrain global combinations; gravity constrains mass distribution; magnetic observations constrain conductivity and field sources; tides constrain rigidity/dissipation; heat flow and geochemistry add other constraints. Strong inferences combine independent data types with shared forward models and explicit correlated errors.

Workflow: define parameterization and priors; identify observation operators and instrument metadata; estimate sensitivity/resolution; run consistent forward models; perform ensemble/Bayesian/adjoint inversion; preserve covariance, multimodality and trade-offs; compare against independent observations; publish model, data, processing graph and reproducibility context.

Do not interpret a smooth regularized image as evidence the interior is smooth. Resolution kernels, posterior samples, null spaces and sensitivity maps are necessary. Model complexity must not exceed observational support.

## 15. Seismic observability and network design

Deep-interior inference depends on event distribution, station geometry, bandwidth, timing, coupling, noise and body size. A single station may detect events but provide poor location and azimuthal coverage. Multiple stations over different longitudes/latitudes improve phase association and path coverage. For small bodies, global modes and impact sources may be more informative than dense terrestrial-style networks.

Network design should optimize information for core radius/boundary depth; liquid/solid layer state; velocity/density contrasts; attenuation/anisotropy; CMB heat-flux heterogeneity through joint constraints; rotational/tidal coupling; and time-variable core dynamics.

Use observability/sensitivity scores but expose assumptions. Deployment is constrained by landing safety, power, communications, thermal environment and mobility. Link to existing observatory operations through shared contracts.

## 16. Comparative planetary regimes

**Earth:** differentiated iron-rich core, liquid outer core and solid inner core sustain a strong geodynamo. Dense seismic networks, normal modes, geomagnetic data, geodesy and mineral physics provide unusually rich constraints. Earth-specific growth and CMB structure are not universal.

**Moon:** small differentiated metallic core and complex thermal history. Sparse seismic observations are affected by scattering and regolith/site response. Core size/state/partial melt require seismic, gravity, rotation and ranging constraints.

**Mars:** differentiated metallic core; InSight and geophysical constraints demonstrate sparse-network inference. No present global intrinsic dynamo does not imply no fluid motion or simple ancient history.

**Mercury:** large metallic core relative to body size and global magnetic field. Light-element chemistry, possible solid inner region, mantle insulation and unusual thermal evolution require body-specific models.

**Venus:** no confirmed present global intrinsic dipole comparable to Earth's; core state poorly constrained directly. Lack of Earth-like field does not uniquely determine liquid state or convection. Surface heat loss and tectonic regime matter.

**Jupiter and Saturn:** compressible hydrogen/helium-rich interiors, pressure-driven phase separation and composition gradients. Helium rain and heavy-element distribution affect density, thermal evolution and magnetic-field generation. An Earth-like iron/silicate layering is inappropriate.

**Uranus and Neptune:** water/ammonia/methane mixtures, high-pressure ionic or superionic phases, possible compositionally stratified interiors and unusual dynamo geometries. Do not assume Earth-like dipoles or sharply layered rocky mantle/iron core.

**Io:** strong tidal heating, silicate melting and volcanism; couple orbital forcing, mantle flow and heat loss.

**Europa:** ice shell, conductive saline ocean and rocky interior. Direct ocean-rock contact depends on high-pressure phase structure and thermal state; tidal heating and ice-ocean exchange link surface and deep interior.

**Ganymede:** differentiated body with intrinsic field and induced response. Deep water layer may include high-pressure ice separating ocean and rock, changing chemical exchange.

**Callisto:** may be partially differentiated and preserve primordial heterogeneity; full differentiation is a hypothesis, not default certainty.

**Titan:** deep water layer, high-pressure ice, silicate interior and uncertain metallic core state. Ocean-rock separation changes exchange pathways.

**Enceladus:** small, tidally active, porous/hydrated rocky interior interacting with ocean and ice shell. Preserve porosity and uncertain hydrothermal exchange.

**Small bodies/asteroids:** partial differentiation, rubble piles, fractures and impact reassembly may require polyhedral gravity, heterogeneous porosity and local melt migration rather than spherical layers.

## 17. Ocean-world interiors and high-pressure ice

Water ice phases depend on pressure, temperature and composition; high-pressure ice can separate liquid ocean from silicate rock. Salts and ammonia modify density, freezing point, conductivity and phase stability. High-pressure ice may convect, melt, deform or transport volatiles. Its presence changes heat transfer and limits direct ocean-rock exchange.

Represent ice shell/ocean thickness; salinity and equation of state; high-pressure ice phases and boundaries; rock hydration, porosity and permeability; ocean-rock contact/separation; tidal heating; conductive/convective/advective heat flux; and chemical transport/redox pathways.

Comparative studies emphasize that Europa/Enceladus and Titan/Ganymede can have fundamentally different water-rock connectivity. This must be a body-specific phase/structure outcome, not a universal ocean-world template.

## 18. Tidal and orbital forcing

Tidal forcing dissipates energy in ice shells, oceans, silicate mantles and cores according to rheology, frequency, geometry and coupling. Response changes as resonances, eccentricity, obliquity and internal structure evolve. Ocean dynamics can alter response relative to static-ocean approximations.

A tidal solver consumes orbital forcing and rotation, returns deformation and dissipation by layer, and provides reaction torques to orbital/rotational systems. Do not inject tidal heat without accounting for mechanical energy loss. Distinguish elastic response, viscoelastic dissipation, ocean drag and fluid resonance.

## 19. Paleomagnetism and deep-time dynamo records

Magnetic minerals can record field direction and intensity during cooling or chemical alteration. Records are filtered by mineralogy, blocking temperature, alteration, orientation, remagnetization and later geology. A magnetic absence in a sample is not necessarily global dynamo absence. A present-day field cannot be projected backward as constant.

Model paleomagnetic observations as samples with age intervals, material context, remanence mechanism, demagnetization history and uncertainty. A dynamo history is an inferred time series with gaps and competing models. Preserve reversals, excursions, intensity changes and cessation/restart as physical/stochastic outcomes, not scripted calendar events.

## 20. Coupling to surface geology, atmosphere and habitability

Deep processes influence the surface through mantle melting, volcanism, crustal recycling, degassing, magnetic shielding and heat flow. The causal chain is delayed and filtered. Core cooling may affect dynamo power; mantle convection affects CMB heat extraction; volcanism changes atmospheric composition; tectonics changes weathering and nutrient delivery.

Use explicit pathways: deep heat/melt generation to mantle transport to intrusion/eruption; CMB/mantle evolution to dynamo viability to magnetic field; degassing to atmosphere/ocean chemistry; tidal dissipation to interior heating and cryovolcanism; crustal alteration to paleomagnetic recording/resetting.

Existing Seedrift atmosphere, hydrology, ecology and biosphere systems should consume explicit outputs, not a vague planet-activity flag.

## 21. Forward solvers and numerical hierarchy

**Tier 0:** static layered profiles, analytical gravity, hydrostatic pressure and simple thermal gradients.  
**Tier 1:** reduced-order thermal evolution, phase transitions, parameterized convection, seismic travel-time tables and simplified normal modes.  
**Tier 2:** regional 2D/3D thermal/mechanical and seismic models, heterogeneous boundary conditions and frequency-dependent attenuation.  
**Tier 3:** selected full-waveform, rotating convection, MHD, multiphase and high-pressure material research runs.  
**Tier 4:** offline ensembles, adjoint inversions and long-duration parameter sweeps.

Solver handoffs carry initial conditions, units, reference frame, model version, timestep, spatial support, conserved quantities, uncertainty and boundary conditions. Do not mix 1D radial models with 3D observations without an explicit projection/averaging operator.

## 22. Seedrift architecture proposal

Proposed logical services (not claims of existing implementation):
1. InteriorStateRegistry — authoritative layers, composition and phase.
2. PlanetaryEquationOfStateService — pressure/temperature/composition properties.
3. DifferentiationHistoryService — accretion, impact mixing and metal segregation.
4. CoreThermalEvolutionService — core energy and heat flow.
5. InnerCoreEvolutionService — nucleation, growth and partitioning.
6. CoreConvectionParameterizationService — reduced-order buoyancy and flow.
7. DynamoEnergyBudgetService — available power and entropy constraints.
8. MagnetohydrodynamicFieldService — optional high-fidelity dynamo solver.
9. CoreMantleBoundaryService — geometry, heat flux and chemical exchange.
10. MantleBasalStructureService — basal heterogeneity and plume conditions.
11. PlanetarySeismicReferenceModelService — velocity, density, attenuation and anisotropy.
12. SeismicForwardModelService — rays, phases, modes and selected waveforms.
13. SeismicObservationOperator — station sampling, response and noise.
14. InteriorInversionService — candidate models, sensitivity and posterior uncertainty.
15. RotationalDynamicsService — component angular momentum and rotation.
16. CoreMantleTorqueService — EM, topographic, gravitational and viscous torques.
17. TidalInteriorResponseService — frequency-dependent response and dissipation.
18. PlanetaryPaleomagneticArchiveService — remanence samples and inferred field history.
19. InteriorBudgetLedger — mass, energy, species and angular momentum transfers.
20. InteriorScenarioScheduler — bounded episodic solver scheduling.
21. InteriorProvenanceService — model, parameter, observation and processing lineage.
22. InteriorVisualizationAdapter — sections, wavefields, mode spectra and uncertainty.
23. PlanetaryRegimeProfileService — body-specific solver applicability.
24. InteriorModelComparisonService — competing hypotheses and evidence.

These are logical ownership boundaries. Do not create 24 heavyweight autoloads/nodes. Prefer cohesive services behind a small number of managers and data resources.

## 23. Data contracts

**Interior layer snapshot:** body_id, epoch, reference_frame, coordinate_system, layer_id, inner/outer radius, geometry_model, mass, density/pressure/temperature profiles, composition, phase/fraction, equation_of_state_id, bulk/shear moduli, viscosity, thermal/electrical conductivity, uncertainty, validity_domain, model_version and provenance_id.

**Boundary flux/torque record:** source_layer, target_layer, boundary_id, epoch, interval, heat_flux, mass_flux, species_flux, angular_momentum_flux, torque_vector, reference_frame, units, sign_convention, mechanism, solver_id, uncertainty, budget_residual and provenance_id.

**Seismic observation:** event_id, station_id, sensor_id, time_standard, sample_rate, phase_or_mode, observed_value, uncertainty, frequency_band, instrument_response_id, site_coupling, noise_context, quality_flags, processing_level, detection_limit and provenance_id.

**Inferred interior model:** model_id, parameterization, prior_id, observation_set_id, posterior/ensemble, covariance, resolution, null_space_notes, alternative_models, misfit_definition, regularization, solver_version, processing_graph, validation_context and provenance_id.

Use SI internally. Store explicit units and time standards at boundaries. Avoid ambiguous depth signs, radius conventions and unlabelled tensor frames.

## 24. Persistence and deep-time state

Interior evolution spans timescales far beyond frame simulation. Persist checkpointed epochs and event summaries rather than every solver microstep. Each checkpoint includes state, parameter/model versions, budget totals, event lineage and unresolved uncertainty. High-fidelity research runs can retain detailed outputs in scientific archives; gameplay saves retain reduced-order state and references to immutable products.

A geological event may change the initial condition of later epochs. Preserve pre-event and post-event states, transfer ledger and model assumptions. Replaying an epoch should reproduce the same output for identical deterministic inputs and solver version, or record why it cannot.

## 25. Observability, inference and scientific visualization

Show cross-sections, radial profiles, phase boundaries, seismic ray paths, mode spectra, heat-flux maps, torque exchanges and ensemble ranges. Distinguish authoritative physical state, synthetic instrument observation, processed measurement, inferred model and interpretive hypothesis.

Use visual styles and labels that cannot be mistaken for one another. A sharp boundary in a cutaway does not imply the real boundary is known sharply. Show spatial resolution and uncertainty; do not imply full 3D knowledge from sparse station coverage. Scientific LOD remains independent of rendering LOD.

## 26. Performance and deterministic scheduling

Do not run global 3D mantle convection or MHD each frame. Schedule expensive calculations by physical timescale and scientific need. Use deterministic fixed-step integration for state-changing reduced models, bounded catch-up, explicit time debt and resumable jobs. Separate static material tables from evolving state. Cache radial profiles and travel-time tables. Regional refinement is demand-driven and bounded.

Suggested cadence: per-frame read cached products and update presentation; seconds/minutes for observation generation and station health; days/years for reduced-order thermal/rotational advancement; geological epochs for differentiation and deep evolution; research jobs for ensembles, full-wave and MHD outside normal gameplay loop. Simulated clock scaling must not sacrifice solver stability or causality.

## 27. Safeguards

1. Never assume every body has an Earth-like iron core.
2. Never assume full equilibration during accretion.
3. Preserve impact history and inherited heterogeneity.
4. Enforce mass conservation during segregation/crystallization.
5. Enforce species partitioning across phase transitions.
6. Track latent heat exactly once.
7. Separate thermal, chemical and gravitational energy.
8. Keep heat flux equal-and-opposite across boundaries.
9. Keep torque exchanges equal-and-opposite in a shared frame.
10. Do not infer a solid inner core from one ambiguous observation.
11. Do not equate magnetic-field absence with a uniquely known core state.
12. Do not equate seismic velocity anomalies directly with temperature.
13. Separate intrinsic attenuation, scattering, spreading and instrument effects.
14. Preserve normal-mode assignment uncertainty and non-detections.
15. Do not infer fine structure below observation resolution.
16. Keep inversion products separate from authoritative physical state.
17. Preserve alternative models and correlated uncertainty.
18. Do not extrapolate material tables silently outside validity.
19. Represent high-pressure ice phases where applicable.
20. Do not assume ocean-rock contact on all ocean worlds.
21. Include body-specific tidal forcing and rheology.
22. Avoid unbounded full-wave, convection or MHD computation.
23. Make solver time steps and handoffs explicit and deterministic.
24. Preserve coordinate frames, units and time standards.
25. Do not double-count overlapping core–mantle torque parameterizations.
26. Do not double-count tidal dissipation across layers.
27. Preserve paleomagnetic remagnetization and sampling limitations.
28. Separate present-day observations from deep-time dynamo reconstruction.
29. Do not make sparse arrays appear globally resolving.
30. Keep surface/atmosphere/biosphere coupling delayed and flux-based.
31. Preserve raw observation lineage and instrument response.
32. Keep numerical stability and conservation residuals visible.
33. Record model family, solver version and parameter provenance.
34. Treat unmodeled processes as explicit limitations.
35. Avoid one heavyweight engine node per proposed logical service.

## 28. Integrated scenarios

1. **Early differentiation:** successive impacts add metal and silicate; equilibration is partial; core and mantle retain heterogeneity.
2. **Magma-ocean crystallization:** mineral phases redistribute water and iron-bearing components near the CMB.
3. **Inner-core nucleation:** supercooling assumptions create alternative growth histories; latent heat/species are budgeted.
4. **Core cooling transition:** mantle heat extraction increases; core convection and dynamo viability change.
5. **Stable outer-core layer:** compositional stratification suppresses mixing near CMB while deeper flow persists.
6. **CMB plume interaction:** basal anomaly changes local heat flux, with delayed core response.
7. **Seismic core shadow:** station geometry constrains a liquid layer, but multiple velocity models remain admissible.
8. **Normal-mode detection:** impact excites free oscillations; noisy peaks require probabilistic identification.
9. **Inner-core anisotropy:** directional travel-time differences retain competing texture/growth hypotheses.
10. **Torsional oscillation:** core flow exchanges angular momentum with mantle through explicit torque ledger.
11. **Magnetic reversal:** dynamo morphology changes with flow regime; paleomagnetic archives remain incomplete.
12. **Mars-like dynamo cessation:** declining heat extraction changes convection; ancient crust retains remanence.
13. **Mercury-like large core:** body-specific composition and mantle insulation yield unusual dynamo regime.
14. **Venus-like weak/no dipole:** multiple interior states remain possible.
15. **Ocean-world high-pressure ice:** phase transitions separate ocean and rock, changing chemical exchange.
16. **Europa-like tidal heating:** orbital forcing dissipates energy in ice/ocean/rock.
17. **Enceladus-like porous core:** hydration and fluid circulation affect heat/chemical exchange.
18. **Ganymede-like induction and dynamo:** intrinsic/induced signals separate; deep ice alters connectivity.
19. **Giant-planet composition gradient:** helium phase separation and heavy-element gradients alter thermal evolution.
20. **Small-body partial differentiation:** impact fragments and porosity defeat simple spherical models.

## 29. Proposed evaluation strategy (future work, not performed)

When implementation is authorized, evaluate conservation residuals for mass, energy, species and angular momentum; hydrostatic consistency; equation-of-state interpolation and validity; phase-transition mass/energy closure; synthetic travel times and normal modes; recovery under sparse/noisy networks; inversion resolution and posterior calibration; torque sign/reaction/frame invariance; tidal energy/torque closure; deterministic repeated runs; fidelity-tier performance; and cross-domain event lineage.

No tests, audits, benchmarks or runtime validations are claimed here.

## 30. Dependency order and implementation guidance

1. Define canonical interior coordinates, units, time and body identity.
2. Establish material/equation-of-state tables and validity metadata.
3. Define layer snapshots and conservation ledgers.
4. Implement static reference profiles and hydrostatic pressure.
5. Add reduced-order thermal evolution and boundary fluxes.
6. Add differentiation and phase-transition events.
7. Add core/inner-core growth with mass, species and latent-heat closure.
8. Add parameterized convection and dynamo viability.
9. Connect gravity/magnetic forward models to authoritative interior state.
10. Add seismic reference models and observation operators.
11. Add normal modes and selected body-wave phases.
12. Add rotation and explicit torque coupling.
13. Add tidal response and ocean-world phase structure.
14. Add inversion and uncertainty/provenance products.
15. Add regional/high-fidelity solvers only where justified.
16. Connect surface geology, atmosphere and biosphere through delayed fluxes.

First establish trustworthy state, budgets and contracts; then add observations and inference. The current Seedrift runtime is not a full planetary interior simulator. Existing atmosphere/weather and regional ecological systems are simplified, and these proposed services are research architecture, not verified existing code.

## 31. Open research questions

- Which bodies and interior regimes are gameplay priorities?
- What minimum fidelity is needed for the first interior state model?
- Which material tables and equations of state can be redistributed/versioned?
- How should uncertainty be initialized when observations are sparse?
- Which observables should players collect and which require mission-grade instruments?
- How should true absence be distinguished from instrument non-detection?
- Which reduced-order core/mantle models preserve dominant causal behavior?
- What timescale separation and deterministic scheduling best fit Seedrift?
- How should research outputs be archived without bloating gameplay saves?
- Which cross-domain couplings are essential for meaningful surface consequences?

## 32. Selected scientific references

1. Wilson, A. J., Davies, C. J., Walker, A. M., Pozzo, M., Alfè, D., et al. (2025). **The formation and evolution of the Earth’s inner core.** *Nature Reviews Earth & Environment*, 6, 140–154. https://doi.org/10.1038/s43017-024-00639-6
2. Wilson, A. J., Davies, C. J., Walker, A. M., et al. (2025). **Constraining Earth’s core composition from inner core nucleation.** *Nature Communications*, 16, 7685. https://doi.org/10.1038/s41467-025-62841-4
3. Tkalčić, H., Belonoshko, A. B., Muir, J. B., Mattesini, M., Moresi, L., et al. (2024). **Imaging the top of the Earth’s inner core: a present-day flow model.** *Scientific Reports*, 14, 8999. https://doi.org/10.1038/s41598-024-59520-7
4. Hu, Q. (2024). **Earth’s core–mantle boundary shaped by the crystallization of a hydrous terrestrial magma ocean.** *National Science Review*, 11(7), nwae169. https://doi.org/10.1093/nsr/nwae169
5. Nimmo, F. (2022). **Formation, Composition, and Evolution of the Earth’s Core.** *Oxford Research Encyclopedia of Planetary Science*. https://doi.org/10.1093/acrefore/9780190647926.013.204
6. Vance, S. D., et al. (2018). **Geophysical Investigations of Habitability in Ice-Covered Ocean Worlds.** *Journal of Geophysical Research: Planets*. https://doi.org/10.1002/2017JE005341
7. Nimmo, F., & Pappalardo, R. T. (2016). **Ocean worlds in the outer solar system.** *Journal of Geophysical Research: Planets*. https://doi.org/10.1002/2016JE005081
8. **High-frequency tidal response of ocean worlds: Application to Europa and Ganymede.** *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2021JE007064
9. **Ice-ocean interactions on ocean worlds influence ice shell topography.** *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2023JE008036
10. **Melting in high-pressure ice layers of large ocean worlds—Implications for volatiles transport.** *Geophysical Research Letters*. https://doi.org/10.1029/2018GL078889

## Final recommendation

Treat deep planetary interiors as a **multi-timescale coupled system with explicit budgets and observation operators**. Build a deterministic reduced-order foundation first: canonical layers/material models, thermochemical evolution, boundary fluxes, phase transitions, and torque/energy ledgers. Add seismic, magnetic, gravity and tidal observations as separate forward/inference layers. Preserve body-specific structure, uncertainty, alternative hypotheses and provenance. Reserve full MHD, 3D mantle convection and full-wave inversion for bounded research tiers.

**Research-only status:** This document proposes scientific models, architecture, data contracts and future evaluation. It does not claim these systems have been implemented in Seedrift. No runtime code was changed and no tests, audits, benchmarks or validations were performed.
