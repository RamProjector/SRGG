# Seedrift Research: Planetary Impact Physics, Cratering, Shock Metamorphism, Ejecta Transport, Impact Hydrothermal Systems and Long-Term Impact Ecology

**Date:** 2026-12-02  
**Scope:** Comprehensive scientific research and proposed architecture only  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

An impact is not merely a crater-shaped terrain edit. It is a coupled, multiscale event that transfers momentum and energy into a target, launches shock waves, compresses and heats materials, excavates and redistributes mass, creates melt and vapor, fractures the subsurface, perturbs atmospheres and oceans, and may initiate long-lived hydrothermal circulation and ecological change.

The correct conceptual chain is:

**Impactor population and trajectory → atmospheric entry (if present) → contact and shock compression → excavation and modification → ejecta emplacement and secondary impacts → thermal, hydrological and chemical relaxation → ecological disturbance and recovery → geological preservation and observational interpretation.**

Different phases demand different equations and numerical methods. Hypervelocity contact is a shock-physics problem; crater excavation is a strength/gravity scaling and continuum-material problem; granular ejecta emplacement is a multiphase flow problem; hydrothermal evolution is a porous/fractured reactive-flow problem; biosphere recovery is an ecological and evolutionary problem. One solver or one timestep cannot credibly cover all of them.

The most important architectural recommendations are:
- Separate impactor population statistics from an individual impact event.
- Preserve momentum, mass and energy budgets through every model handoff.
- Use material-specific equations of state, strength, porosity and damage laws.
- Distinguish transient crater geometry from final crater geometry.
- Track ejecta provenance, ballistic range, deposition, mixing and secondary impacts.
- Treat impact melt, vapor, atmosphere, ocean and subsurface fluids as distinct reservoirs.
- Couple hydrothermal circulation to shock-derived initial temperature, permeability and fracture networks.
- Keep ecological destruction, refugia, dispersal, succession and evolutionary recovery separate.
- Preserve uncertainty in impact chronology, scaling laws and geological interpretation.

No complete hydrocode, crater solver, global impact flux model, hydrothermal impact solver or post-impact ecosystem succession solver is established as existing Seedrift runtime functionality by this research document. These are research/design proposals, not claims of implementation.

## 1. Impact populations and planetary chronology

Impact histories arise from populations of asteroids, comets, planetesimals, debris and micrometeoroids. Their size-frequency distributions, velocities, compositions, orbital distributions and time dependence vary among planetary systems and epochs.

A population model should distinguish:
- Primary impactors arriving from heliocentric or interplanetary orbits.
- Secondary projectiles ejected from an earlier impact.
- Micrometeoroid and dust populations.
- Captured or tidally disrupted objects.
- Artificial or endogenous impact-like events, if the fictional setting explicitly supports them.

Crater chronology is not a universal clock. Production functions and chronology functions are calibrated to particular planetary surfaces and assumptions. A crater count is an observation interpreted through a model, not a direct age measurement.

## 2. Impactor physical properties

Each impactor requires mass, shape, bulk density, porosity, composition, strength, velocity vector, spin, thermal state and uncertainty. Diameter alone is insufficient because equal-sized bodies with different density and porosity carry different momentum and kinetic energy.

The initial kinetic energy and momentum are:

\[
E_k=\frac{1}{2}mv^2, \qquad \mathbf p=m\mathbf v
\]

These are initial conditions, not the energy or momentum necessarily coupled to the target. Fragmentation, atmospheric deceleration, ablation, plume expansion, ejecta escape and radiative losses partition the initial budgets.

## 3. Impact velocity and incidence geometry

Impact velocity depends on orbital dynamics and gravitational focusing. Incidence angle changes crater asymmetry, ejecta distribution, downrange/up-range excavation, melt distribution and atmospheric/ocean coupling.

A simulation should preserve the incoming velocity vector and target surface normal. Replacing all impacts with vertical impacts may be a useful controlled approximation but cannot reproduce asymmetric craters or directional ejecta.

## 4. Atmospheric entry and airbursts

For bodies with atmospheres, the impactor may fragment, ablate, decelerate, deposit energy along a path and produce an airburst before reaching the ground. Outcomes depend on entry angle, strength, density, porosity, shape, atmospheric density profile and velocity.

The transition between airburst, fragmentation cascade and surface impact is not governed by size alone. A strong compact body may penetrate deeper than a weak porous aggregate of comparable mass.

Atmospheric entry models should track mass loss, momentum exchange, thermal ablation, fragmentation, wake/plume deposition and the residual ground-impactor population. A surface impact event must not silently include energy already deposited in the atmosphere.

## 5. Contact, shock compression and release

At hypervelocity, material response is dominated initially by shock compression. Pressure, density and internal energy change rapidly; materials may undergo phase transitions, melting, vaporization, dissociation or chemical reactions.

Shock states are commonly related through conservation jump conditions (Rankine–Hugoniot relations). The equation of state (EOS) connects pressure, density and internal energy across relevant regimes.

The EOS must cover the physical range encountered. A low-pressure elastic material model is not valid at extreme compression or vaporization. Distinct material phases and mixtures may require multiphase EOS treatments.

## 6. Equations of state and material models

Relevant EOS families include ideal-gas, Mie–Grüneisen, Tillotson, ANEOS and tabular multiphase equations of state. Each has a validity domain and calibration limitations.

Material models need:
- Density and porosity.
- Compressibility and thermal properties.
- Elastic moduli and strength.
- Yield and failure surfaces.
- Damage and fragmentation laws.
- Melting and vaporization relations.
- Phase transition and latent heat.
- Composition and temperature dependence.

Do not treat EOS names as interchangeable. A model that is adequate for a broad parameter survey may not resolve phase boundaries or chemical equilibrium accurately.

## 7. Porosity compaction and pore collapse

Porous regolith, breccia, sediment and rubble-pile impactors dissipate energy through pore collapse and compaction. Porosity changes shock propagation, peak pressure, heating and ejecta production.

A porous target may absorb substantial energy in irreversible compaction. A rubble pile may disrupt differently from competent rock even at the same bulk density.

Track initial porosity, crush curve, compaction work and residual porosity. Do not add a generic "porous damage multiplier" without an energy-consistent constitutive model.

## 8. Strength, damage and fragmentation

Crater formation transitions between strength-dominated and gravity-dominated regimes. Material strength, cohesion, friction, tensile failure, strain rate, temperature and damage influence crater dimensions and morphology.

Fracture and fragmentation create a damaged zone beyond the final crater rim. The damaged region can affect permeability, seismic properties, slope stability and hydrothermal flow.

Damage is not equivalent to complete removal. Preserve a distinction between fractured-but-present material, excavated ejecta, melt, vapor and displaced blocks.

## 9. Crater scaling laws

Crater scaling relates impactor properties and target conditions to transient crater size, depth, volume and ejecta characteristics. Common scaling frameworks include pi-group dimensional analysis and strength/gravity regime transitions.

Scaling laws are empirical or semi-empirical and must be applied within calibrated ranges. Extrapolation across planetary gravity, target composition, porosity, impact velocity and crater size introduces uncertainty.

A scaling model should report its regime, calibration domain and uncertainty rather than returning a false-precision crater diameter.

## 10. Transient crater formation

The transient crater is the excavation-stage cavity before gravitational collapse and modification. Excavation flow transports material outward and upward; a substantial portion is ejected while some remains in the collapsing structure.

The transient cavity is not the final crater. Its dimensions and geometry are intermediate outputs passed to the modification stage.

## 11. Simple and complex crater morphology

Small craters are often bowl-shaped and relatively simple. Larger craters may collapse, develop terraces, central peaks, peak rings or multi-ring structures depending on gravity, target rheology and scale.

The transition diameter between simple and complex craters varies with planetary gravity and target properties. Do not hardcode an Earth-derived threshold for every world.

## 12. Final crater modification

Modification includes wall collapse, slumping, terrace formation, central uplift, floor rebound, melt redistribution, breccia deposition and subsequent mass wasting.

The final crater geometry reflects both the initial excavation and the target's response during collapse. A final crater should preserve material provenance and structural history, not simply flatten a circular depression.

## 13. Ejecta excavation and provenance

Ejecta includes material excavated from different depths and locations. Its composition can reveal subsurface stratigraphy and impactor contamination. The ejecta blanket may be asymmetric and spatially heterogeneous.

Track source depth, original location, material class, shock state, melt fraction, fragment size and emplacement time. This provenance enables later interpretation of crater rays, deposits and sampled materials.

## 14. Ballistic ejecta transport

Ejecta trajectories depend on launch velocity, angle, gravity, planetary rotation, atmosphere and topography. On airless bodies, ballistic transport dominates; in atmospheres, drag, plume interaction and particle settling become important.

A reduced model can use ballistic range distributions by ejecta mass/velocity bins. High-fidelity models may resolve granular trajectories and plume dynamics.

Mass leaving the body must be separated from mass that escapes the crater but remains gravitationally bound and later reimpacts.

## 15. Ejecta emplacement, granular flows and distal deposits

Ejecta blankets form through ballistic deposition, granular avalanches, debris flows, melt flows and atmospheric plume settling. Deposits may be layered, sorted, block-rich or fine-grained.

Do not represent ejecta as a uniform radial thickness field in every setting. Incidence angle, topography, target layering, atmosphere and secondary flow produce spatially variable deposits.

## 16. Secondary cratering and crater chains

Primary ejecta can strike the surface to form secondary craters. Secondary craters may occur in clusters, chains and rays, and can dominate near-surface regolith mixing in some regimes.

Secondary impactors differ in velocity and trajectory from the primary. Their effects must be tied to ejecta source and launch conditions rather than counted as an independent random primary population.

## 17. Impact gardening and regolith evolution

Repeated impacts overturn, excavate, bury and mix regolith. The relative rates of excavation and burial vary with impact size, secondary flux, material and depth. Lunar models show that secondary impacts can dominate upper-regolith mixing, and excavation can outpace burial in the shallow polar regolith under studied scenarios. [Lucey et al., 2021](https://doi.org/10.1029/2021JE006933).

A 2025 study of Chang'e-5 soils modeled local excavation and distal ejecta mixing over geological time, showing how local material can dominate the upper regolith despite continued delivery of foreign ejecta. [Zhu et al., 2025](https://doi.org/10.1029/2024JE008501).

Represent gardening as stochastic, size-dependent vertical and lateral transport, not simple diffusion alone. It can affect exposure ages, cosmogenic nuclides, volatile stability, space weathering and sample provenance.

## 18. Impact-generated seismicity

Impacts generate elastic waves, surface waves, acoustic waves in atmospheres and water, and inelastic deformation near the source. Seismic coupling depends on impact energy, angle, target porosity, impact duration, source depth and attenuation.

A source model should generate physically interpretable moment/force histories and couple them to the seismic propagation subsystem. Do not convert all impact kinetic energy directly into seismic energy.

## 19. Shock metamorphism and diagnostic mineral features

Shock metamorphism produces diagnostic features such as planar deformation features, shatter cones, high-pressure mineral polymorphs, diaplectic glass and impact melt. These features help distinguish impact structures from volcanic or tectonic alternatives.

A geological inference layer should treat such indicators probabilistically, considering preservation, alteration, sampling bias and competing origins.

## 20. Melt production, melt sheets and impact glass

Shock heating and decompression can melt target materials and the impactor. Melt can be injected into fractures, pond on crater floors, mix with breccia, form sheets and quench as glass.

Melt volume and composition depend on pressure-temperature history, target lithology, impact velocity and energy partition. Track melt source and mixing; do not assume all melt is homogeneous.

## 21. Vapor plumes and volatile release

At sufficiently energetic conditions, material vaporizes and expands. Vapor plumes can transport volatile species, droplets and fine condensates, while escaping some mass to space or redistributing it globally.

Volatile release depends on target hydration, carbonate/sulfate content, ice, organics, temperature and shock chemistry. Track vapor species and condensates through atmospheric and surface reservoirs.

## 22. Impact-induced atmospheric effects

Large impacts can inject dust, aerosols, vapor, gases and condensates into atmospheres. Depending on composition and size, they may cause transient heating, cooling, chemical perturbation, cloud formation, ozone loss or greenhouse forcing.

The sign and duration of climate response are not universal. Dust/aerosol optical properties, sulfur chemistry, water vapor, soot/organics, atmospheric mass and stellar illumination matter.

Separate local blast effects from globally distributed climate forcing. A regional impact plume should not instantly alter the entire planet's climate state.

## 23. Ocean impacts and tsunami generation

Impacts into oceans generate cavities, shock waves, water displacement, ejecta, steam and potentially tsunamis. Wave generation and propagation depend on water depth, impactor size/velocity, bathymetry, shoreline geometry, stratification and ocean basin dimensions.

Tsunami scaling from terrestrial examples cannot be transferred without accounting for gravity, ocean depth, basin geometry and planetary radius. Distinguish near-field impact waves, long-wave tsunami propagation, coastal run-up and sediment transport.

## 24. Ice impacts and cryosphere response

Impacts into ice shells and glaciers can fracture ice, create melt pockets, mobilize brines, alter shell thickness and trigger local hydrothermal or cryovolcanic responses. Impact melt may refreeze and form heterogeneous lenses and breccias.

On ocean worlds, impact-generated fractures may temporarily connect surface and subsurface reservoirs, but the duration and depth of connection depend on ice rheology, thermal state, pressure, salts and subsequent freezing.

## 25. Impact-generated hydrothermal systems

Impacts can heat target rocks and fluids, create fractures and permeability, and initiate hydrothermal circulation as the crater cools. Such systems may persist long after the initial event.

A 2024 study coupled impact and fluid-flow modeling for basaltic targets and compared Earth and Mars implications. [Evolution of impact-generated hydrothermal systems](https://doi.org/10.1016/j.icarus.2024.116140).

A 2025 study integrated the iSALE impact hydrocode with HYDROTHERM to model post-impact hydrothermal evolution at Martian crater settings, demonstrating the importance of passing impact-derived initial conditions into a separate fluid-flow model. [Trowbridge et al., 2025](https://doi.org/10.1029/2024JE008896).

## 26. Hydrothermal permeability evolution

Impact damage can raise permeability through fractures, while compaction, mineral precipitation, alteration and healing can reduce it. Fluid flow may be strongly channelized and time dependent.

Permeability is not a fixed crater property. It depends on stress, fracture aperture, mineral alteration, pressure, temperature and fluid chemistry.

Couple fracture networks to Darcy-scale flow or discrete fracture models at selected scales. Preserve uncertainty in fracture connectivity.

## 27. Impact hydrothermal chemistry and mineral alteration

Hot fluids react with target rocks, producing secondary minerals and changing pH, redox state, porosity and permeability. Reactions may include hydration, carbonation, sulfide/sulfate transformations, silica redistribution and clay formation.

Chemical reactions can either open or seal flow paths. Alteration mineralogy provides a geological record of fluid temperature, composition and water-rock ratio.

## 28. Hydrothermal habitats and astrobiological interpretation

Impact-generated hydrothermal systems are potential habitats because they combine water, heat, chemical gradients and mineral surfaces. Their actual habitability depends on duration, fluid chemistry, temperature, energy supply, nutrient availability and ecological access.

A potentially habitable setting is not evidence of life. Biosignature inference must account for abiotic synthesis, later alteration, contamination and preservation bias.

## 29. Impact effects on biospheres

Impact effects vary by scale and context: local destruction, fires, blast, seismic disturbance, tsunami, atmospheric dust loading, temperature changes, ocean chemistry shifts and loss of habitat. The most severe global effects require large impacts and particular target/atmospheric conditions.

Avoid a single extinction-radius function. Model impact energy coupling, target composition, atmosphere, ocean, geography, ecosystem sensitivity and pre-existing climate state.

## 30. Ecological refugia and differential survival

Survival may be concentrated in subsurface habitats, deep water, caves, sediments, hydrothermal systems, sheltered basins or dormant propagules. Refugia depend on local thermal, chemical, hydrological and radiation conditions.

The existence of refugia does not imply that all taxa survive equally. Traits, dispersal, habitat connectivity and trophic dependencies influence post-impact persistence.

## 31. Succession and ecosystem recovery

Recovery involves recolonization, succession, nutrient cycling, soil formation, primary production, food-web rebuilding and evolutionary adaptation. Recovery is not a uniform return to the previous state.

Different processes operate at different rates. Microbial activity may resume before complex vegetation; pioneer organisms may alter substrate and enable later colonists; some ecological states may be irreversibly transformed.

Represent recovery as state-dependent trajectories with alternative stable outcomes and uncertainty.

## 32. Impact-driven evolution and ecological selection

Impacts can impose strong selection through habitat loss, temperature stress, chemical changes, dispersal bottlenecks and altered resource networks. Evolutionary outcomes depend on heritable variation, generation time, population size, migration and ecological interactions.

Do not generate beneficial mutations as a direct deterministic consequence of impact radiation or stress. Separate mutation supply, selection, drift, bottlenecks and demographic recovery.

## 33. Impact delivery of volatiles and organics

Impactors can deliver water, carbon-bearing compounds, nitrogen, sulfur, metals and organic molecules. Survival depends on impact velocity, target conditions, atmospheric entry, shock heating and subsequent chemical alteration.

Delivery and destruction happen together. The net retained inventory depends on the fraction of projectile material that survives, vaporizes, escapes, reacts or becomes buried.

## 34. Planetary differentiation and early bombardment

Early impacts can contribute to accretion, core formation, mantle mixing, volatile delivery/loss and crustal reworking. Giant impacts can alter rotation, obliquity, satellite formation and thermal state.

Impact history must couple to formation chronology and interior evolution, not be modeled solely as surface cratering.

## 35. Small bodies, rubble piles and catastrophic disruption

Small asteroids and comets may be porous, fractured aggregates with low effective strength. Collisions can crater, reshape, spin up, shed mass or catastrophically disrupt them.

Catastrophic disruption depends on size, velocity, material strength, gravity, porosity and spin. The specific disruption energy threshold is not a universal constant; it varies with target properties and scale.

## 36. Gravity, rotation and shape effects

Planetary gravity affects crater scaling, ejecta range, collapse and escape. Rotation affects trajectories, surface-relative motion, Coriolis deflection and global redistribution for long-duration processes.

Small bodies require irregular gravity fields and non-spherical shape where precision matters. Spherical constant-gravity assumptions are acceptable only within declared limits.

## 37. Numerical methods and model hierarchy

Method families:
- Analytical crater scaling for population-level estimates.
- Hydrocodes for shock compression, material strength, damage, melt and excavation.
- SPH and mesh-free methods for large deformation and fragmentation.
- Eulerian and ALE methods for shock and material interfaces.
- DEM/granular models for ejecta emplacement and regolith mechanics.
- Ballistic transport for ejecta trajectories.
- CFD and multiphase models for plumes and atmosphere/ocean coupling.
- Darcy/Brinkman or discrete-fracture flow for hydrothermal circulation.
- Reactive transport for alteration and geochemical evolution.
- Ecological population and food-web models for recovery.

Each model must state assumptions, resolution, conservation behavior and validity domain. Coupling should exchange well-defined fields and extensive quantities rather than unstructured state dumps.

## 38. Impact event energy and mass ledgers

Track:
- Initial impactor kinetic energy and momentum.
- Atmospheric deposition and ablation.
- Shock compression and irreversible heating.
- Target/impactor kinetic motion.
- Fracture and compaction work.
- Melt and vapor enthalpy.
- Ejecta kinetic and gravitational potential energy.
- Seismic and acoustic energy.
- Radiative losses and escaping mass.
- Post-impact thermal and chemical energy.

The sum of all destinations must reconcile with the initial budget within declared numerical and physical approximations. Avoid double-counting energy across impact, atmosphere, hydrothermal and ecology subsystems.

## 39. Observation and inference

Crater morphology, ejecta composition, shock minerals, impact glass, geophysical anomalies, hydrothermal alteration and isotope signatures are observations or derived interpretations. They do not expose the full impact event directly.

Preserve raw imagery, topography, spectra, sample provenance, instrument calibration and model uncertainty. Competing impactor size, velocity, angle and target models may fit the same observed crater.

## 40. Proposed Seedrift logical services

1. ImpactorPopulationRegistry — populations, distributions and chronology.
2. ImpactorTrajectoryService — incoming state and incidence geometry.
3. AtmosphericEntryService — ablation, deceleration and fragmentation.
4. ImpactEventScheduler — event timing and deterministic execution.
5. ImpactEnergyLedger — energy partition and reconciliation.
6. ImpactMomentumLedger — momentum exchange and ejecta accounting.
7. ShockEOSRegistry — material-specific equations of state.
8. PorousCompactionService — pore collapse and compaction work.
9. ImpactDamageService — strength, fracture and fragmentation.
10. CraterScalingService — transient crater scaling and uncertainty.
11. CraterExcavationService — excavation flow and source-depth mapping.
12. CraterModificationService — collapse and final morphology.
13. EjectaProvenanceService — source, composition and shock history.
14. EjectaBallisticsService — trajectories and escape/reimpact.
15. EjectaEmplacementService — blankets, granular flows and deposits.
16. SecondaryImpactService — secondary crater generation.
17. RegolithGardeningService — vertical/lateral mixing and burial.
18. ImpactSeismicSourceService — seismic and acoustic source functions.
19. ShockMetamorphismService — mineral transformation and diagnostic features.
20. ImpactMeltService — melt production, flow and quenching.
21. ImpactVaporService — vapor plume and condensate transport.
22. AtmosphericImpactResponseService — dust, gas and climate forcing.
23. OceanImpactService — cavity, wave and tsunami generation.
24. CryosphereImpactService — ice fracture, melt and refreezing.
25. ImpactHydrothermalService — initial thermal and hydraulic conditions.
26. FracturePermeabilityService — permeability evolution.
27. HydrothermalReactiveTransportService — fluid-rock chemistry.
28. ImpactEcologicalDisturbanceService — mortality and habitat change.
29. EcologicalRefugiaService — survival and connectivity.
30. PostImpactSuccessionService — recolonization and recovery.
31. ImpactVolatileDeliveryService — retained/lost volatiles and organics.
32. ImpactObservationOperatorService — synthetic crater and geophysical observations.
33. ImpactInferenceService — probabilistic reconstruction.
34. ImpactResourceGovernor — bounded event and solver budgets.

These are logical responsibilities, not a requirement for 34 autoloads. Use cohesive managers and data resources; avoid unnecessary global services.

## 41. Data contracts

**Impactor state:** object_id, mass, shape, density, porosity, composition, strength, temperature, velocity_vector, spin, covariance and provenance.

**Target state:** material_layers, density, porosity, EOS_id, strength_model_id, thermal_state, volatile_inventory, water/ice distribution, gravity, topography and uncertainty.

**Impact event:** event_id, epoch, location, incidence_angle, velocity_vector, impactor_state, target_snapshot_id, solver_configuration and deterministic_seed.

**Shock state:** material_id, pressure, density, internal_energy, temperature, phase, strain_rate, damage, porosity and validity_flags.

**Crater result:** transient_geometry, final_geometry, excavation_volume, displaced_mass, melt_mass, vapor_mass, ejecta_mass, uncertainty and scaling_regime.

**Ejecta parcel:** source_location, source_depth, material_id, mass, fragment_size, launch_velocity, launch_angle, shock_state, trajectory and destination.

**Hydrothermal state:** temperature, pressure, fluid_composition, permeability_tensor, fracture_connectivity, porosity, reaction_progress, flow_fluxes and solver_version.

**Ecological impact:** taxon, life_stage, habitat, exposure, mortality_probability, refugia_access, trophic_dependencies, recovery_traits and uncertainty.

**Observation record:** instrument, raw_measurement, calibration, geometry, timestamp, processing_lineage, inferred_features and uncertainty.

Contracts specify units, frames, time basis, extensive/intensive quantities, uncertainty, provenance, missingness and validity range.

## 42. Safeguards and correctness constraints

1. Separate impactor population flux from individual impact events.
2. Preserve vector velocity and incidence geometry.
3. Do not infer impact energy from diameter alone.
4. Separate atmospheric entry deposition from surface-impact energy.
5. Preserve mass loss, fragmentation and residual impactor mass.
6. Use material-specific EOS and declared validity domains.
7. Do not extrapolate crater scaling silently outside calibration.
8. Distinguish strength and gravity regimes.
9. Track porosity compaction work and residual porosity.
10. Distinguish damage, fracture, melt, vapor and excavation.
11. Keep transient and final crater geometry separate.
12. Account for gravitational collapse and target rheology.
13. Preserve excavation source depth and material provenance.
14. Track ejecta that escapes, remains bound and reimpacts separately.
15. Use incidence- and topography-aware ejecta emplacement.
16. Do not model secondaries as unrelated primary impacts.
17. Track impact gardening as size- and depth-dependent transport.
18. Do not assume burial monotonically protects volatiles or ice.
19. Couple seismic energy as a fraction of the physical energy budget, not all kinetic energy.
20. Preserve shock metamorphic indicators and ambiguity.
21. Track melt composition and mixing.
22. Track vapor species and condensates separately.
23. Do not assume every large impact causes global extinction or climate catastrophe.
24. Resolve regional versus global atmospheric forcing.
25. Couple ocean impacts to bathymetry and basin geometry.
26. Use body-specific gravity and ocean depth.
27. Track ice fracture, melt, brine and refreezing as separate reservoirs.
28. Pass shock-derived thermal and permeability states into hydrothermal models.
29. Allow permeability to evolve through fracture, compaction, precipitation and healing.
30. Do not infer life from impact hydrothermal habitability.
31. Separate abiotic organics from biological signatures.
32. Model ecological refugia and dispersal explicitly.
33. Do not assume ecological recovery returns to the original state.
34. Separate mutation, selection, drift and demographic bottlenecks.
35. Account for volatile delivery and destruction together.
36. Couple early impacts to interior differentiation and rotation where relevant.
37. Use irregular gravity/shape for small bodies when required.
38. Preserve uncertainty in impact chronology and crater age.
39. Separate observation, inferred impact history and physical state.
40. Reconcile mass, momentum and energy across subsystem handoffs.
41. Bound particle counts, fragments, ejecta parcels and local refinement.
42. Use deterministic event ordering and reproducible seeds.
43. Record solver, EOS, scaling law and material data versions.
44. Preserve model discrepancy and alternative reconstructions.
45. Avoid converting every impact into a permanent high-detail simulation object.

## 43. Integrated scenarios

1. A porous asteroid fragments during atmospheric entry and deposits energy as an airburst.
2. A strong compact impactor penetrates deeper than a weak porous body of similar diameter.
3. An oblique impact forms an asymmetric transient crater and ejecta blanket.
4. A high-gravity planet produces a different crater collapse regime from a low-gravity moon.
5. A porous regolith target compacts and heats differently from competent basalt.
6. A layered target excavates deep material and produces compositionally distinct ejecta.
7. A transient crater collapses into a complex final crater with central uplift.
8. Ejecta blocks escape a small asteroid while finer material reimpacts.
9. Secondary impacts dominate shallow regolith mixing around a primary crater.
10. Gardening exposes buried ice and cosmogenic tracers at the surface.
11. A crater ejecta blanket buries and preserves a local stratigraphic marker.
12. Impact melt ponds in a crater floor and later crystallizes into a differentiated sheet.
13. Vaporized hydrated target material changes local atmospheric chemistry.
14. A large ocean impact produces near-field waves and a basin-scale tsunami.
15. An ice-shell impact creates a transient melt lens and fractures that later refreeze.
16. Impact shock heating starts hydrothermal circulation through fractured basalt.
17. Mineral precipitation progressively seals a hydrothermal fracture network.
18. Hydrothermal alteration creates mineral assemblages that are later sampled by a rover.
19. An impact hydrothermal habitat supports a microbial refuge but not a globally uniform biosphere.
20. A regional impact destroys surface communities while subsurface refugia persist.
21. Post-impact pioneers alter soil chemistry and enable later ecological succession.
22. A large impact changes volatile inventories through combined delivery, vaporization and escape.
23. A crater morphology inversion returns multiple viable impactor trajectories.
24. A bounded event scheduler degrades distant impact detail while preserving mass and energy totals.

## 44. Resource tiers and dependency order

**Tier 0 — Existing/simple runtime abstraction:** deterministic impact events, crater decals/terrain deformation at bounded scales, coarse ejecta and environmental disturbance. These are game abstractions, not hydrocode results.

**Tier 1 — Reduced-order physical models:** scaling-law crater geometry, ejecta distribution tables, energy partition, simplified atmospheric entry and regolith gardening.

**Tier 2 — Regional coupled models:** selected shock/damage approximations, granular emplacement, impact seismic source functions, ocean/ice response and hydrothermal reduced-order flow.

**Tier 3 — Offline research:** hydrocode simulations, SPH/ALE, detailed material EOS, fracture networks, reactive transport and impact inversion.

**Tier 4 — Planetary evolution/HPC:** impact population evolution, global bombardment, coupled climate/interior/ocean effects, long-term ecology and uncertainty ensembles.

Recommended dependency order:
1. Define impactor and target material registries.
2. Define event, time, frame and energy/momentum contracts.
3. Establish planetary gravity, atmosphere, ocean and material context.
4. Implement deterministic impact population/event scheduling.
5. Add crater scaling and transient/final geometry separation.
6. Add ejecta provenance, transport and secondary impacts.
7. Couple impact seismic and atmospheric/ocean source terms.
8. Add melt, vapor and post-impact thermal states.
9. Add hydrothermal flow and reactive alteration.
10. Add regolith gardening and geological preservation.
11. Add ecological disturbance, refugia and succession.
12. Add observation operators and inversion uncertainty.
13. Expand to detailed hydrocodes only where a research question requires them.

## 45. Evaluation plan (not performed)

If implementation is later authorized, evaluation should include:
- Analytic kinetic energy and momentum initialization.
- Atmospheric entry mass/energy partition.
- EOS shock Hugoniot benchmark comparisons.
- Porosity compaction energy accounting.
- Crater scaling across strength/gravity regimes.
- Transient-to-final crater morphology.
- Ejecta mass, velocity and provenance conservation.
- Ballistic escape/reimpact trajectories.
- Secondary crater size-frequency and spatial distributions.
- Regolith gardening depth profiles.
- Seismic coupling and source-time function sensitivity.
- Melt/vapor mass and enthalpy budgets.
- Ocean wave propagation and basin response.
- Ice fracture/refreezing and brine mass balance.
- Hydrothermal thermal decay, fluid mass conservation and permeability evolution.
- Mineral reaction and precipitation effects.
- Ecological refugia, succession and alternative recovery trajectories.
- Inverse problem non-uniqueness and uncertainty coverage.
- Deterministic replay and bounded resource behavior.

This is a proposed evaluation plan only. No tests, audits, benchmarks or runtime validations are claimed.

## 46. Open research questions

- How should impactor populations be initialized for distinct planetary system ages and architectures?
- Which EOS and strength models are adequate for Seedrift's target materials?
- How should porosity and damage be represented across regolith, breccia and fractured bedrock?
- Which crater scaling laws remain reliable for icy, volatile-rich and highly porous targets?
- How should ejecta provenance be retained without excessive particle counts?
- What is the best reduced-order model for secondary crater gardening?
- How do impact-generated fracture networks evolve under thermal and chemical feedback?
- Which crater hydrothermal systems persist long enough to support sustained chemical gradients?
- How do impact-generated brines interact with cryosphere mechanics?
- How should impact effects on atmospheric climate depend on target sulfur, carbonate, water and organic content?
- What determines ecological refugia and recovery pathways across different planetary biospheres?
- How can impact signatures be distinguished from volcanic, tectonic and anthropogenic alternatives?
- How should model discrepancy be represented when laboratory material data are sparse?

## 47. Selected scientific references

1. Holsapple, K. A. **The Scaling of Impact Processes in Planetary Sciences.** (1993), *Annual Review of Earth and Planetary Sciences*. https://doi.org/10.1146/annurev.ea.21.050193.001233
2. Collins, G. S., Melosh, H. J., & Marcus, R. A. **Earth Impact Effects Program: A Web-based computer program for calculating the regional environmental consequences of a meteoroid impact on Earth.** (2005), *Meteoritics & Planetary Science*. https://doi.org/10.1111/j.1945-5100.2005.tb00157.x
3. Melosh, H. J. **Impact Cratering: A Geologic Process.** Oxford University Press. https://global.oup.com/academic/product/impact-cratering-9780195042849
4. Osinski, G. R., et al. **Impact-generated hydrothermal systems on Earth and other planetary bodies.** (2020), *Astrobiology*. https://doi.org/10.1089/ast.2019.2203
5. **Evolution of Impact-Generated Hydrothermal Systems in Basaltic Targets on Earth and Implications for Habitats on Mars.** (2024), *Icarus*, 417, 116140. https://doi.org/10.1016/j.icarus.2024.116140
6. Trowbridge, A. J., Marchi, S., Taron, J. M., & Osinski, G. R. **Advancing Current Understanding of Martian Impact-Generated Hydrothermal Systems Through Novel Coupled Modeling: Insights From Gale, Jezero, and Other Craters.** (2025), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2024JE008896
7. Lucey, P. G., et al. **Secondary Impact Burial and Excavation Gardening on the Moon and the Depth to Ice in Permanent Shadow.** (2021), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2021JE006933
8. Zhu, M.-H., et al. **Impact Gardening Affects the Composition of Chang'e-5 Lunar Soils.** (2025), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2024JE008501
9. **The Mixing of Lunar Regolith: Vital Updates to a Canonical Model.** (2018), *Icarus*, 314, 327–344. https://doi.org/10.1016/j.icarus.2018.05.023
10. **Quantifying Crater Production and Regolith Overturn on the Moon with Temporal Imaging.** (2016), *Nature*. https://doi.org/10.1038/nature19829
11. **Modeling the Evolution of Lunar Regolith: Formation Mechanism Through Individual Simple Impact Craters.** *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2023JE007850
12. **Provenance and Evolution of Lunar Regolith at the Chang'e-6 Sampling Site.** (2025), *Nature Astronomy*. https://doi.org/10.1038/s41550-025-02525-7
13. **Impact Gardening as a Constraint on the Age, Source, and Evolution of Ice on Mercury and the Moon.** (2019), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2019JE006172
14. **Regolith in Motion: Dynamic Surface Evolution After Lunar Impacts.** (2026), *Geophysical Research Letters*. https://doi.org/10.1029/2026GL123977
15. **Gardening on the Moon: An Advection-Diffusion Model to Guide the Search for Supernova Debris in the Lunar Regolith.** (2026), *Physical Review Letters*. https://doi.org/10.1103/14kh-nkgl



## 48. 2026 literature update: variable-gravity ejecta, polar volatiles and hydrothermal inference

Research published during 2026 sharpens several of the domain's important boundary conditions:

- **Variable-gravity ejecta emplacement:** Runyon et al. (2026) report reduced-gravity experimental work on ballistic sedimentation and its geomorphological effects. This supports treating ejecta deposition as a coupled process involving gravity, runout, erosion and subsurface regolith shear, rather than assuming that a ballistic landing map alone determines the final deposit. DOI: https://doi.org/10.3847/PSJ/ae9875.
- **Lunar permanently shadowed regions:** Vijayan et al. (2026) map small craters in south-polar permanently shadowed regions and model how impacts can redistribute shallow ice. The result reinforces a dual effect: ejecta can remove exposed volatile material, but burial and vertical mixing can also help preserve or relocate ice into cold traps. DOI: https://doi.org/10.1038/s44453-026-00032-1.
- **Hydrothermal alteration and crater provenance:** A 2026 Toro crater study uses iSALE-2D impact simulations to test whether observed alteration minerals could have predated crater formation or been exposed/modified by the impact. It illustrates why the excavation and thermal history must be used to interpret mineral detections; mineral presence alone does not establish post-impact hydrothermal formation. DOI: https://doi.org/10.1016/j.icarus.2026.117267.
- **Crater degradation and geophysical persistence:** 2026 numerical work links landscape evolution and lithology-dependent crater degradation to gravity anomalies. Morphology can be substantially erased while geophysical signatures persist, so observation operators should not assume that present topography is a direct proxy for original crater structure. DOI: https://doi.org/10.1029/2025EA004634.
- **Hydrothermal duration and detectability:** Trowbridge et al. (2025) report coupled iSALE–HYDROTHERM models suggesting long-lived thermal/hydrothermal conditions in large Martian craters, while unsaturated near-surface layers may suppress vertical fluid flow and surface alteration signals. This cautions against treating absence of visible surface alteration as proof that no deep hydrothermal system existed. DOI: https://doi.org/10.1029/2024JE008896.
- **Ejecta as geological provenance:** Stopar (2026) examines large ejecta-fragment transport across the Moon and its implications for sample provenance. A source crater can contribute material to distant sampling sites, but fragments may fragment again, form secondary craters and become mixed into local regolith. DOI: https://doi.org/10.1029/2025JE009198.
- **Small artificial impacts as experiments:** 2026 analysis of Perseverance descent hardware craters demonstrates that known projectile properties and observed crater dimensions can constrain shallow target strength. It also shows that conventional pi-scaling may fail in unusual shallow-angle, high-density-contrast regimes, reinforcing the need for model-domain warnings. DOI: https://doi.org/10.1029/2026GL122337.
- **Impact hydrothermal ecology:** A 2026 laboratory microcosm study using impact breccia and hydrothermal conditions reports rapid establishment of diverse microbial communities with multiple metabolic potentials. This supports treating impact breccia as heterogeneous habitat, but laboratory enrichment and metabolic gene annotations are not evidence that a particular extraterrestrial crater hosted life. DOI: https://doi.org/10.1111/gbi.70070.

### Updated implications

1. Ejecta transport needs a gravity-sensitive emplacement phase after ballistic trajectory calculation.
2. Volatile transport in cold traps must account for both excavation loss and burial preservation.
3. Impact mineral observations need a pre-impact/post-impact provenance test.
4. Crater interpretation should combine morphology with gravity, magnetic, seismic and compositional evidence.
5. Hydrothermal non-detection at the surface is not a reliable universal negative test for deep circulation.
6. Scaling laws require regime-aware diagnostics for shallow-angle, high-density-contrast and unusual material combinations.
7. Hydrothermal habitability, laboratory microbial growth and extraterrestrial life detection remain distinct evidential claims.

These 2026 findings strengthen the existing architecture without changing its core recommendation: a causal, staged event with explicit conservation ledgers, material provenance and uncertainty-aware model handoffs.

## Final recommendation

Seedrift should represent impacts as **causal, multi-stage planetary events**, not isolated crater-generation commands. The initial collision must establish physically consistent mass, momentum and energy budgets; crater and ejecta models must preserve provenance; and post-impact hydrothermal, atmospheric, oceanic and ecological responses must evolve on their own timescales.

The highest-value coupling is the handoff from shock physics to the post-impact state: temperature, damage, melt fraction, volatile release and fracture permeability establish the initial conditions for hydrothermal and geochemical evolution. The next most important is ejecta/regolith provenance, because it determines what later sensors and samples can observe.

Research-only status: this document contains scientific synthesis and proposed architecture. It does not claim that these solvers or services currently exist in Seedrift. No runtime code was changed and no tests, audits, benchmarks or validations were performed.
