# Seedrift Research: Planetary Geochemical Reservoirs, Fluid–Rock Reactive Transport, Deep Volatile Cycling and Long-Term Chemical Evolution

**Date:** 2026-12-02  
**Scope:** Comprehensive scientific synthesis and proposed architecture; research-only  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

Planetary chemical evolution is a coupled transport-and-reaction problem. Elements and chemical species move among core, mantle, crust, regolith, groundwater, oceans, ice shells, atmospheres, aerosols and living systems. Their distribution changes through melting, crystallization, weathering, dissolution, precipitation, adsorption, ion exchange, fluid circulation, degassing, burial, subduction-like recycling, impact processing, photochemistry and biological metabolism.

A realistic geochemical model must distinguish **reservoir inventories**, **mobile chemical species**, **mineral phases**, **fluid composition**, **reaction progress**, **transport fluxes**, and **observations/inferences**. It must preserve elemental mass and charge, account for enthalpy and redox transfers, and represent finite reaction rates. Chemical equilibrium is a useful thermodynamic constraint but not a substitute for the actual kinetic path: fluid access, diffusion, nucleation barriers, surface area, passivation, fracture connectivity and residence time control what reacts.

The most important cross-scale feedback is that reactions alter the medium that carries them. Dissolution can open pore space; precipitation can clog pores; swelling clays can change permeability; carbonation can seal fractures or induce stress; serpentinization can expand and weaken rock; thermal and chemical gradients can drive convection; and reaction-induced stress can create new fluid pathways. Thus reactive transport couples geochemistry to hydrology, mechanics, heat flow, mineral physics and ecology.

2025–2026 research reinforces several important points. Planetary-system cosmochemistry links initial bulk composition and isotopic signatures to disk and accretion histories. New work on deep aqueous fluids in ultramafic planetary mantles emphasizes Mg- and Si-bearing aqueous species in addition to conventional volatile elements. Serpentinization research identifies fluid saturation, reaction kinetics and evolving reactive surface area as major controls on hydrogen generation. Ocean-world hydrothermal experiments are developing chemical tracers that may constrain otherwise inaccessible pH and temperature conditions. These are powerful research constraints, not proof that any specific world hosts life. [Bizzarro et al. 2025](https://doi.org/10.1038/s41570-025-00711-9); [Economon & Sverjensky 2026](https://doi.org/10.1029/2025GC012637); [Christiansen et al. 2026](https://doi.org/10.1038/s41467-026-73920-5); [Robinson et al. 2026](https://doi.org/10.1016/j.gca.2026.09.013).

This document proposes scientific architecture and research priorities. It does not claim that Seedrift currently contains a full reactive-transport solver, aqueous speciation engine, deep carbon-cycle model, fluid-rock kinetic network, global geochemical reservoir model or planetary isotope assimilation system.

## 1. Planetary geochemistry as a reservoir network

Represent a planet as connected reservoirs with finite inventories and exchange pathways. Candidate reservoirs include core, lower/upper mantle, lithosphere, crust, sediments, regolith, pore fluids, groundwater, lakes, oceans, ice, atmosphere, aerosols and biomass.

A reservoir has mass, volume, temperature, pressure, composition, phase distribution, redox state, residence-time distribution and uncertainty. A boundary or pathway carries a flux with direction, rate, chemical form, energy and provenance.

## 2. Elements, components and species

An element is conserved through chemical reactions even when its species and oxidation state change. Components are a chosen basis for describing bulk composition; aqueous species are actual dissolved complexes or ions; mineral phases and gases are separate phases.

Avoid conflating elemental abundance, total dissolved concentration, free-ion activity, mineral abundance and bioavailable concentration. Each has a different physical meaning and measurement operator.

## 3. Reservoir inventories and conservation ledgers

For each element or conserved component, maintain an extensive inventory. Transfers between reservoirs must be equal and opposite unless an explicitly represented external source/sink exists. Chemical reactions redistribute elements internally but cannot create or destroy them except through nuclear processes handled by the isotope/radiation subsystem.

Use ledgers for elements, water, charge, carbon, sulfur, nitrogen, phosphorus, iron, hydrogen, alkalinity and energy. Track external additions such as impactor delivery, stellar particle production, atmospheric escape and accretion separately.

## 4. Chemical potentials and activities

Chemical reactions respond to chemical potentials, not simply raw concentrations. Activities depend on concentration, activity coefficients, ionic strength, temperature, pressure and solvent properties.

At high salinity, high pressure, high temperature or unusual solvent composition, dilute-solution approximations can fail. A model must declare the activity model and calibration domain.

## 5. Aqueous speciation

Dissolved elements distribute among free ions, hydrolysis products, complexes, acid-base species and redox couples. Speciation determines solubility, mobility, mineral saturation, toxicity and biological availability.

A speciation service should solve mass action and charge balance under declared constraints. It must distinguish total analytical concentration from species activities and report uncertainty when equilibrium constants are extrapolated.

## 6. pH, alkalinity and acid-base systems

pH is an activity-based measure of hydrogen ion activity, not a universal linear concentration scale. Alkalinity represents acid-neutralizing capacity under a defined titration convention; it is not synonymous with pH or dissolved inorganic carbon.

Carbonate, phosphate, sulfide, borate, ammonia and organic acid systems buffer fluids. In non-Earth solvents or extreme pressure-temperature regimes, familiar aqueous conventions may require extension.

## 7. Redox systems and electron balance

Redox reactions transfer electrons between oxidants and reductants. Track oxidation states, electron equivalents and redox couples. A single scalar Eh may be a useful summary in some settings but does not guarantee that all redox couples are at equilibrium.

Disequilibrium can persist where reactions are kinetically inhibited or reactants are spatially separated. Such gradients may support abiotic chemistry or metabolism if flux and energy constraints are satisfied.

## 8. Ionic strength and salinity

Salinity changes activity coefficients, density, viscosity, freezing point, osmotic pressure, mineral solubility and fluid circulation. Multicomponent brines can behave differently from simple NaCl solutions.

Represent ion composition and charge balance rather than relying on a single salinity scalar when chemistry materially affects the result.

## 9. Fluid properties and solvent regimes

Fluid density, viscosity, dielectric properties, heat capacity, compressibility and phase behavior depend on composition, pressure and temperature. Supercritical water, concentrated brines, ammonia-water mixtures, hydrocarbon lakes and mixed volatile fluids require different constitutive models.

Do not assume liquid water is the universal planetary solvent. The fluid registry should support multiple solvent families and mark where thermodynamic data are sparse.

## 10. Fluid-rock interface thermodynamics

At a mineral-fluid interface, dissolution and precipitation depend on saturation state, chemical potential, surface energy, pH, redox, temperature, pressure and surface structure. A mineral's bulk composition does not fully determine its reaction rate.

Surface coatings, defects, crystallographic faces, biofilms and secondary precipitates can alter reactivity. Preserve surface-area and passivation state as dynamic descriptors.

## 11. Dissolution kinetics

Dissolution rates depend on undersaturation/supersaturation, pH, temperature, fluid composition, mineral surface area, flow regime and transport limitation. Far-from-equilibrium rate laws may differ from near-equilibrium behavior.

Distinguish surface-reaction-limited, diffusion-limited and mixed regimes. Do not apply one constant rate per mineral across all environments.

## 12. Precipitation, nucleation and crystal growth

Precipitation depends on supersaturation, nucleation barriers, seed surfaces, pore confinement, impurities, flow and mixing. Homogeneous nucleation and heterogeneous nucleation may produce different textures and timing.

Precipitation can change porosity and permeability, create cement, seal fractures or generate stress. Numerical models must avoid instantaneous precipitation of all thermodynamically allowed phases.

## 13. Reactive transport equations

A general component balance combines accumulation, advection, dispersion/diffusion, sources/sinks and reaction terms. In porous media, fluid velocity and transport are coupled to porosity, permeability, saturation and pressure.

For component i, a conceptual balance is:
\[
\frac{\partial (\phi S C_i)}{\partial t}
+\nabla\cdot(\mathbf{q}C_i-\phi S\mathbf{D}_i\nabla C_i)
=R_i+Q_i
\]
where \(\phi\) is porosity, \(S\) fluid saturation, \(C_i\) component concentration, \(\mathbf{q}\) Darcy flux, \(\mathbf{D}_i\) effective dispersion/diffusion tensor, \(R_i\) reaction source and \(Q_i\) external source. This is a schematic form; multiphase and nonideal systems require additional terms.

## 14. Advection, diffusion and dispersion

Advection transports dissolved species with moving fluid. Molecular diffusion acts down chemical-potential gradients; mechanical dispersion arises from velocity variations and unresolved pathways. Tortuosity, constrictivity and pore geometry modify effective transport.

Avoid double-counting dispersion and subgrid mixing. Directional permeability and anisotropic diffusion may be necessary in layered, fractured or foliated materials.

## 15. Pore-scale versus continuum descriptions

Pore-scale models resolve interface geometry, films, capillary effects, local reaction fronts and mineral precipitation. Continuum models average over many pores and require effective constitutive laws.

Upscaling is not automatic: preferential flow, channelization, pore blocking and reactive surface evolution can invalidate simple averages. Use pore-scale research for calibration and selected high-value settings, not every runtime cell.

## 16. Porosity-permeability feedback

Dissolution may increase pore volume; precipitation and biofilm growth may reduce it; mechanical compaction and fracture opening alter connectivity. Permeability can change nonlinearly even when porosity changes modestly.

A constitutive relation must state its geometry assumptions and hysteresis. Avoid a universal linear permeability-versus-porosity law.

## 17. Fracture-controlled flow and reaction

Fractures can dominate fluid transport in otherwise low-permeability rock. Reaction may widen fractures through dissolution or narrow them through precipitation. Stress, mineral swelling and thermal contraction can reopen pathways.

Couple fracture aperture and connectivity to fluid pressure and geomechanics while bounding network complexity. Distinguish matrix diffusion from fracture advection.

## 18. Reactive fronts and zonation

Reaction fronts develop where transported reactants encounter minerals or chemical gradients. They may migrate, sharpen, broaden, split or become self-sealing. Mineral zonation can record changing fluid composition and reaction history.

A front is not necessarily a sharp boundary: numerical diffusion, heterogeneous permeability and multiple reaction timescales create distributed zones.

## 19. Serpentinization

Serpentinization hydrates ultramafic minerals, transforms olivine and pyroxene assemblages, changes rock volume and texture, and can generate H2 through oxidation of ferrous iron under suitable conditions. It may also generate magnetite, brucite, serpentine, talc and other secondary phases depending on composition and conditions.

Hydrogen production is not guaranteed at a fixed rate. It depends on protolith composition, temperature, pressure, water/rock ratio, fluid chemistry, reaction kinetics, reactive surface area, passivation and transport. Recent work finds H2 saturation and kinetics can limit generation, with slow production in modeled natural systems. [Christiansen et al. 2026](https://doi.org/10.1038/s41467-026-73920-5); [Wang et al. 2026](https://doi.org/10.1021/acs.energyfuels.6c00873).

## 20. Abiotic hydrogen and methane

Abiotic H2 can arise through water-rock redox reactions, radiolysis and mineral-water interfacial radical chemistry. Methane can form through several pathways, including catalytic reduction of carbon-bearing species, but its source attribution is difficult.

Do not label all detected methane as biological or all H2 as serpentinization-derived. Model candidate pathways, rates, isotopic signatures and uncertainty. A 2026 review emphasizes multiple abiotic H2 pathways and substantial uncertainty in their relative global contributions. [Critical review 2026](https://doi.org/10.1016/j.earscirev.2026.105453).

## 21. Carbon reservoirs and deep carbon cycle

Carbon moves among mantle, crust, carbonate rocks, organic sediments, fluids, oceans, atmosphere and biomass. Carbonate formation, dissolution, decarbonation, melting, subduction-like recycling, metamorphism and volcanism control long-term exchange.

Separate inorganic carbon species, carbonate minerals, reduced carbon, organic matter, dissolved gas and mantle carbon reservoirs. A 2026 deep-carbon budget study demonstrates that inferred degassing efficiencies depend strongly on reservoir size and recycling assumptions. [Balancing Earth's Deep Carbon Cycle 2026](https://doi.org/10.1029/2025JB033024).

## 22. Carbonate formation and mineral carbonation

Carbonate precipitation consumes dissolved inorganic carbon and cations, potentially storing carbon in solid minerals. Carbonation can alter rock volume, porosity, fracture permeability and mechanical strength.

Rates depend on fluid chemistry, surface area, transport, temperature and passivation. Distinguish thermodynamic storage capacity from achievable reaction rates and long-term stability.

## 23. Carbonate dissolution and ocean buffering

Carbonate dissolution buffers acidity and supplies dissolved cations and inorganic carbon. Ocean alkalinity depends on weathering inputs, precipitation, sediment burial and fluid exchange.

A planetary ocean model must account for pressure, temperature, salinity, gas exchange, mineral saturation and possible non-Earth carbonate phases.

## 24. Sulfur reservoirs and redox cycling

Sulfur occurs in sulfide minerals, sulfate minerals, dissolved sulfide, sulfate, elemental sulfur, volcanic gases and organic compounds. Redox transformations link sulfur to iron, carbon, oxygen and microbial metabolism.

Track sulfur oxidation state and species explicitly. Sulfur isotope fractionation can help constrain pathways but is not a unique biosignature.

## 25. Nitrogen reservoirs and fixation

Nitrogen may reside in atmosphere, dissolved N2, ammonium, nitrate, nitrite, organic matter, minerals and mantle reservoirs. Fixation, assimilation, nitrification-like oxidation, reduction, burial and degassing alter availability.

Planetary atmospheric composition and redox conditions may favor different pathways from modern Earth. Do not assume Earth's oxygen-dependent nitrogen cycle is universal.

## 26. Phosphorus and nutrient limitation

Phosphorus is often strongly associated with mineral phases and can be released through weathering, dissolution and redox-sensitive sediment reactions. Its availability depends on mineralogy, pH, competing ions and adsorption.

Total phosphorus is not equivalent to bioavailable phosphate. Nutrient limitation should emerge from fluxes, chemical speciation and biological demand rather than a fixed biome label.

## 27. Iron and trace-metal cycling

Iron changes oxidation state and solubility, forms oxides/sulfides/carbonates and participates in electron transfer. Other trace metals can be nutrients, toxins or catalysts depending on concentration and speciation.

Track dissolved/free/complexed and solid-bound pools. Avoid assuming that bulk abundance predicts biological accessibility.

## 28. Silica and magnesium in deep fluids

Deep aqueous fluids interacting with ultramafic and silicate rocks may carry substantial Mg and Si species, not only conventional volatile elements. Their speciation and transport can influence mineral alteration, metasomatism and fluid properties.

The 2026 analysis of complex aqueous fluids in planetary ultramafic mantles motivates broader dissolved-component catalogs for deep planetary fluids. [Economon & Sverjensky 2026](https://doi.org/10.1029/2025GC012637).

## 29. Chlorine, fluorine, boron and halogen cycles

Halogens affect fluid acidity, complexation, mineral solubility, volatile transport and atmospheric chemistry. Boron can be useful as a fluid-rock tracer and participates in aqueous and mineral reservoirs.

Their behavior depends on speciation, mineral partitioning and temperature-pressure conditions. Include them where they materially affect a modeled system; avoid universal high-detail tracking without a use case.

## 30. Noble gases and volatile transport

Noble gases are chemically inert but physically informative. Solubility, diffusion, trapping, radiogenic production and atmospheric escape influence their distribution. Isotope ratios can trace degassing, mantle reservoirs and atmospheric loss.

Use the isotope/radiation subsystem as the authoritative source for radiogenic and cosmogenic production. Geochemical transport should move isotope inventories without independently recreating nuclear physics.

## 31. Water-rock exchange in ocean worlds

Ocean worlds may have liquid water in contact with silicate or high-pressure ice layers, depending on internal structure. Water-rock reaction can create dissolved ions, reduced gases and mineral alteration products, but contact area, temperature, fluid circulation and permeability are uncertain.

Hydrothermal tracer experiments on methanol, ammonia and methylamines explore potential pH/temperature indicators for Enceladus- and Europa-like environments. Such tracers are conditional geochemical indicators, not direct life detectors. [Robinson et al. 2026](https://doi.org/10.1016/j.gca.2026.09.013).

## 32. Hydrothermal circulation and thermal-chemical feedback

Hydrothermal circulation transports heat and solutes through permeable crust. Buoyancy, pressure gradients, phase changes and permeability heterogeneity shape circulation cells and discharge chemistry.

Recent ridge-flank work finds substantial local temperature and flow variability even in comparatively simple layered systems, reinforcing the importance of heterogeneous flow paths. [IODP-related study 2026](https://doi.org/10.1029/2026GC012972).

## 33. Hydrothermal vent chemistry and habitability

Vent fluids mix with ambient ocean or pore fluids, creating steep gradients in temperature, pH, redox, salinity and chemical energy. Mixing may precipitate minerals, form chimneys and generate microhabitats.

A habitability assessment needs reactant supply, reaction free energy, kinetic accessibility, fluid flux, environmental stability and ecological demand. Presence of a favorable reaction does not demonstrate a functioning ecosystem.

## 34. Brines, cryochemistry and freezing concentration

Freezing excludes many solutes from ice crystals, concentrating brines and changing pH, ionic strength, water activity and mineral saturation. Salt hydrates, eutectics, clathrates and cryovolcanic processes can redistribute components.

Ice-ocean geochemistry needs phase partitioning and transport through porous or fractured ice. Do not use liquid-water chemistry unchanged at subzero temperature or extreme salinity.

## 35. Atmosphere-ocean-crust exchange

Volcanic degassing, weathering, gas dissolution, aerosol deposition, photochemistry, atmospheric escape and ocean uptake connect reservoirs. Gas transfer depends on solubility, partial pressure, temperature, salinity and surface renewal.

Maintain explicit exchange fluxes and timescales. Avoid instantaneous equilibrium between atmosphere and ocean unless the model resolution justifies it.

## 36. Sediment burial and diagenesis

Sediments store organic and inorganic components and undergo compaction, dissolution, precipitation, redox zonation and fluid expulsion. Burial can isolate material from surface exchange while preserving or transforming chemical signals.

Track sediment age, burial depth, porewater, reaction progress and provenance. Burial is a transport and transformation pathway, not a terminal sink by default.

## 37. Biological mediation and biogeochemical cycling

Organisms transform carbon, nitrogen, sulfur, phosphorus, iron and trace elements through metabolism, growth, excretion, mineralization and biomineralization. Biological rates depend on energy yield, substrate availability, toxicity, temperature, water activity and ecological interactions.

Keep chemical energy supply separate from organismal energy capture. The biology model should consume physically available fluxes and return bounded reaction fluxes, not invent elemental sources.

## 38. Mineral-fluid-organism interfaces

Biofilms, extracellular polymers and microbial surfaces alter local pH, redox, nucleation, adsorption and mineral dissolution. Organisms can induce mineral precipitation or inhibit it through complexation and surface coverage.

Represent biological influence as local reaction/transport modifiers with finite biomass, nutrient and energy constraints. Do not assign universal biomineralization behavior to all taxa.

## 39. Isotope fractionation and geochemical tracers

Stable isotopes fractionate through equilibrium, kinetic, diffusion, phase partitioning and biological processes. Radiogenic isotope ratios evolve through nuclear decay and elemental fractionation. Isotope tracers can constrain sources, temperatures, pathways and mixing but rarely provide unique histories alone.

Couple to the dedicated isotope architecture and preserve measured ratios, fractionation models and inferred reservoir histories separately.

## 40. Geochemical fingerprints and provenance

Mineral, elemental, isotopic and molecular patterns can identify likely source reservoirs or alteration pathways. Mixing, alteration, contamination and sampling bias can obscure source signatures.

A provenance result should be a ranked set of hypotheses with uncertainty, not an unqualified source label.

## 41. Planetary diversity and non-Earth geochemistry

Different bulk elemental abundances, oxidation states, gravity, heat flow, solvent inventories, atmospheric pressures and tectonic regimes produce distinct geochemical cycles. Mars, Venus, Mercury, icy moons, Titan-like bodies and rocky exoplanets should not share one Earth-calibrated parameter set.

Use body-specific compositions and boundary conditions, with shared conservation laws and pluggable thermodynamic models.

## 42. Numerical methods and solver hierarchy

Reactive transport may combine Darcy flow, multiphase flow, advection-diffusion, aqueous speciation, mineral equilibrium, kinetic reactions, heat transfer and porosity evolution. Fully coupled implicit methods can be robust but expensive; operator splitting is efficient but can introduce splitting error and conservation defects.

Possible methods include sequential non-iterative splitting, sequential iterative coupling, fully coupled Newton methods, finite volume, finite element, discontinuous Galerkin, lattice Boltzmann and pore-network models. Choose by stiffness, scale, geometry and conservation requirements.

## 43. Stiff reaction networks and timescale separation

Reaction networks can span microseconds to geological timescales. Explicit integration may require prohibitively small steps; implicit solvers and quasi-steady reductions can help but may obscure transients.

Use adaptive substeps, positivity-preserving methods, equilibrium constraints where justified and declared quasi-steady assumptions. Do not force all reactions onto one global timestep.

## 44. Numerical conservation, positivity and thermodynamic consistency

Species concentrations and phase amounts must remain nonnegative. Elemental and charge balances should close within declared tolerances. Reaction enthalpy and fluid/solid energy transfers must be consistent with the thermodynamic model.

Operator splitting must preserve or correct conserved quantities transparently. Any correction should be logged and bounded, never silently hidden.

## 45. Uncertainty, identifiability and inverse geochemistry

Fluid composition and mineral assemblages may be compatible with multiple temperatures, pressures, water/rock ratios, reaction histories and source reservoirs. Parameter uncertainty, model discrepancy and incomplete sampling all affect inference.

Preserve ensembles or alternative histories. Do not collapse non-unique inverse solutions into one authoritative geological state.

## 46. Observations and measurement operators

Potential observations include water and gas chemistry, mineral spectroscopy, elemental mapping, isotope ratios, fluid inclusions, thermal gradients, electrical conductivity, seismic velocity, gravity, magnetic anomalies and remote sensing.

Each instrument observes a filtered projection of the physical state. Include detection limits, contamination, calibration, spatial/temporal support and sampling bias.

## 47. Proposed Seedrift logical services

1. GeochemicalReservoirRegistry — reservoir definitions and extensive inventories.
2. ElementLedgerService — conserved elemental/component bookkeeping.
3. ChemicalSpeciesRegistry — aqueous, gaseous, mineral and organic species.
4. ActivityModelService — nonideal chemical activities and fugacity.
5. AqueousSpeciationService — mass action, charge balance and complexes.
6. AcidBaseBufferService — pH, alkalinity and buffer systems.
7. RedoxLedgerService — oxidation states and electron-equivalent accounting.
8. FluidPropertyService — solvent-specific thermophysical properties.
9. MineralFluidInterfaceService — interfacial state and surface descriptors.
10. MineralDissolutionService — kinetic dissolution.
11. MineralPrecipitationService — nucleation and crystal growth.
12. ReactiveTransportService — advection, diffusion, dispersion and reactions.
13. PorosityPermeabilityFeedbackService — evolving pore geometry and connectivity.
14. FractureReactiveFlowService — fracture aperture, flow and reaction.
15. ReactionFrontService — front tracking and zonation.
16. SerpentinizationService — hydration, redox and alteration.
17. AbioticGasGenerationService — candidate H2/CH4 and other abiotic pathways.
18. CarbonReservoirService — inorganic/organic/deep carbon inventories.
19. CarbonateBufferingService — carbonate dissolution and precipitation.
20. SulfurCycleService — sulfide/sulfate/elemental sulfur transformations.
21. NitrogenCycleService — N2/ammonium/nitrate and organic pools.
22. PhosphorusAvailabilityService — mineral-bound and bioavailable P.
23. IronTraceMetalService — redox, complexation and trace-metal pools.
24. DeepFluidCompositionService — Mg/Si and high-pressure fluid speciation.
25. HalogenBoronCycleService — selected halogen and boron chemistry.
26. NobleGasTransportInterface — transport of isotope-resolved noble gas inventories.
27. OceanWorldHydrothermalService — water-rock exchange and hydrothermal chemistry.
28. CryobrineGeochemistryService — freezing concentration and brine reactions.
29. AtmosphereOceanExchangeService — gas transfer and deposition.
30. SedimentDiagenesisService — burial and porewater transformation.
31. BiogeochemicalFluxInterface — biologically mediated reaction exchange.
32. IsotopeGeochemistryInterface — fractionation and reservoir tracer coupling.
33. GeochemicalObservationOperator — instrument-specific observations.
34. GeochemicalInferenceService — competing histories and source attribution.
35. GeochemicalUncertaintyService — parameter covariance and model discrepancy.
36. ReactiveTransportResourceGovernor — bounded reaction/transport solve budgets.

These are logical responsibilities, not 36 required autoloads. Favor data-driven registries and cohesive domain managers. High-cost equilibrium and pore-scale calculations belong in offline or selected-region research tiers.

## 48. Data contracts

**Reservoir:** reservoir_id, body_id, phase_domain, volume, mass, temperature, pressure, composition_basis, extensive_inventories, redox_state, age_distribution, uncertainty and provenance.

**Component inventory:** element_or_component, amount, unit, chemical_basis, phase_partition, isotope_reference, source_sink_class and uncertainty.

**Fluid state:** solvent_id, phase_state, temperature, pressure, density, viscosity, salinity, species_activities, total_component_concentrations, pH_convention, alkalinity, redox_couples and covariance.

**Mineral reaction:** reaction_id, stoichiometry, equilibrium_constant_model, rate_law, activation_parameters, surface_area, saturation_state, passivation, enthalpy and validity_domain.

**Transport flux:** source_reservoir, destination_reservoir, phase, component_fluxes, fluid_flux, heat_flux, direction, time_interval and provenance.

**Porous medium:** porosity, permeability_tensor, saturation, pore_size_distribution, tortuosity, fracture_network_descriptor, reactive_surface_area and constitutive_model_version.

**Geochemical observation:** instrument, sample_location, sampling_time, measured_species_or_isotope, analytical_total_or_activity, detection_limit, calibration, contamination_flags, uncertainty and processing_lineage.

All contracts declare units, intensive/extensive status, reference frame, time basis, valid ranges, missing-value semantics and source/model version.

## 49. Safeguards and correctness constraints

1. Conserve every tracked element across all reservoir transfers.
2. Track nuclear production/decay only in the authoritative isotope subsystem.
3. Keep elemental totals distinct from chemical species concentrations.
4. Keep total dissolved concentration distinct from free-ion activity.
5. Declare activity and fugacity models and their validity ranges.
6. Enforce charge balance for aqueous speciation.
7. Declare pH and alkalinity conventions.
8. Do not treat a single Eh value as proof of global redox equilibrium.
9. Track oxidation state and electron equivalents for redox reactions.
10. Preserve solvent identity and non-water fluid regimes.
11. Avoid dilute-solution assumptions in concentrated brines without justification.
12. Distinguish thermodynamic equilibrium from finite-rate reaction progress.
13. Make dissolution rates depend on relevant state and surface variables.
14. Represent passivation and reactive surface-area evolution.
15. Do not precipitate every stable phase instantaneously.
16. Enforce nonnegative species and phase amounts.
17. Conserve components through every stoichiometric reaction.
18. Account for reaction enthalpy and heat exchange.
19. Distinguish advection, molecular diffusion and mechanical dispersion.
20. Avoid double-counting subgrid mixing and dispersion.
21. Preserve anisotropic transport where geology supports it.
22. Do not assume a universal porosity-permeability law.
23. Track pore clogging and dissolution-created permeability changes.
24. Couple fracture aperture to stress and reaction only through declared models.
25. Bound fracture-network growth and reactive surface complexity.
26. Preserve matrix diffusion and fracture advection as distinct pathways.
27. Avoid assuming sharp reaction fronts where heterogeneity broadens them.
28. Track serpentinization protolith composition and water/rock ratio.
29. Do not assign a fixed H2 yield to all serpentinization.
30. Account for H2 saturation, reaction kinetics and passivation.
31. Distinguish abiotic H2/CH4 pathways from biological production.
32. Do not classify methane detection alone as a biosignature.
33. Preserve carbon inventories across mantle, crust, ocean, atmosphere and biomass.
34. Distinguish carbon storage capacity from reaction-rate-limited sequestration.
35. Track sulfur species and oxidation states explicitly.
36. Distinguish total nitrogen from biologically accessible nitrogen species.
37. Distinguish total phosphorus from bioavailable phosphate.
38. Track iron and trace-metal speciation and mineral-bound pools.
39. Include Mg and Si in deep fluid composition where relevant.
40. Do not treat noble gases as chemically reactive bulk species.
41. Couple ocean-world fluid chemistry to body-specific pressure/temperature and phase structure.
42. Treat hydrothermal tracers as conditional constraints, not life detectors.
43. Account for freeze concentration and brine phase transitions.
44. Preserve atmosphere-ocean exchange fluxes and timescales.
45. Track sediment burial, diagenesis and porewater expulsion.
46. Constrain biological reaction fluxes by biomass, substrate, energy and ecology.
47. Separate biological mediation from abiotic mineral-fluid chemistry.
48. Preserve isotope fractionation model and source provenance.
49. Do not infer unique source histories from one geochemical fingerprint.
50. Include analytical detection limits and contamination in observations.
51. Propagate uncertainty and preserve multiple inverse solutions.
52. Use body-specific boundary conditions and composition libraries.
53. Bound species counts, reaction networks, solver iterations and region updates.
54. Record solver, thermodynamic database and reaction-network versions.
55. Keep expensive pore-scale and global reactive transport out of routine frame updates.
56. Keep proposed services distinct from current runtime capabilities.

## 50. Integrated scenarios

1. Ultramafic rock reacts with water and produces a serpentine-rich alteration zone.
2. H2 production slows as fluid saturation and surface passivation limit reaction.
3. Fracture opening renews reactive surface and temporarily accelerates alteration.
4. Carbonate precipitation seals a fracture and redirects hydrothermal flow.
5. Dissolution increases porosity while secondary precipitation reduces connected permeability.
6. Two contrasting lithologies meet and create a metasomatic reaction front.
7. A deep fluid transports Mg and Si species through ultramafic mantle rock.
8. A high-pressure brine changes mineral saturation relative to dilute-water assumptions.
9. Ocean-world hydrothermal fluid acquires dissolved tracers that constrain pH and temperature.
10. A brine freezes and concentrates solutes, causing secondary mineral precipitation.
11. A hydrothermal plume mixes with an ocean and forms mineral particles.
12. Carbonate dissolution buffers an acidic ocean region.
13. Mantle carbon is partitioned among retained deep reservoirs and volcanic degassing.
14. A volcanic pulse changes atmospheric CO2 and sulfur inventories.
15. Sulfide oxidation creates sulfate and changes local redox conditions.
16. Iron reduction releases dissolved Fe2+ that later precipitates as an oxide.
17. Phosphate adsorption reduces biological availability despite high total phosphorus.
18. Nitrogen fixation supplies reduced nitrogen to a nutrient-limited ecosystem.
19. A microbial biofilm changes local mineral precipitation and pore permeability.
20. Sediment burial creates redox zonation and porewater expulsion.
21. Gas exsolution changes fluid density and triggers buoyant flow.
22. Two geochemical histories fit the same measured fluid composition.
23. Isotope signatures distinguish candidate mantle and crustal sources but do not uniquely resolve mixing.
24. Atmospheric escape removes volatile species while leaving heavier reservoirs enriched.
25. A hydrothermal system shuts down as permeability collapses, then reactivates after tectonic fracturing.
26. An icy moon's ocean-rock exchange is limited by a high-pressure ice layer.
27. A non-water solvent lake produces a distinct organic and mineral reaction network.
28. An impact delivers volatile-rich material that is redistributed through crustal fluids.

## 51. Resource tiers and dependency order

**Tier 0 — Reservoir abstractions:** seeded bulk inventories, coarse source/sink fluxes and categorical alteration. Appropriate for broad world generation and low-cost gameplay, not quantitative geochemical prediction.

**Tier 1 — Mass-balanced reduced chemistry:** selected components, bounded reaction tables, simple aqueous speciation and coarse porosity/alteration state changes.

**Tier 2 — Regional reactive transport:** selected fluid-rock reactions, Darcy flow, kinetic mineral alteration, heat exchange, gas exsolution and explicit element ledgers in important regions.

**Tier 3 — Offline research:** nonideal aqueous speciation, detailed reaction networks, reactive fracture flow, pore-scale models, isotope inversion and uncertainty ensembles.

**Tier 4 — Planetary research/HPC:** coupled mantle-crust-ocean-atmosphere evolution, global volatile cycling, ocean-world hydrothermal circulation and multi-reservoir assimilation.

Dependency order:
1. Define body-specific elemental inventories and component basis.
2. Establish canonical reservoir and transfer ledgers.
3. Define species, phases, units, activities and charge conventions.
4. Add fluid property and aqueous speciation models.
5. Add mineral-fluid equilibrium and kinetic reaction definitions.
6. Implement mass-balanced reaction network and energy transfer.
7. Couple fluid flow, diffusion and dispersion.
8. Add porosity/permeability and fracture feedback.
9. Add carbon, sulfur, nitrogen, phosphorus and iron cycle modules.
10. Add serpentinization and selected abiotic gas pathways.
11. Add hydrothermal/ocean-world and cryobrine configurations.
12. Couple isotope, atmosphere, ecology and deep interior interfaces.
13. Add observation operators, inverse inference and uncertainty.
14. Expand species and spatial resolution only when evidence and resource budgets justify it.

## 52. Evaluation plan (not performed)

If implementation is authorized, evaluate:
- Element and charge conservation across closed and open reservoir networks.
- Mass-action speciation against reference solutions.
- Activity-model sensitivity across ionic strength and pressure.
- pH/alkalinity convention and buffer consistency.
- Nonnegative species and phase constraints.
- Dissolution/precipitation kinetic benchmark cases.
- Reaction enthalpy and heat-transfer closure.
- Advection-diffusion benchmark transport.
- Operator-splitting error and fully coupled comparison.
- Porosity/permeability feedback and hysteresis.
- Fracture aperture and reaction feedback stability.
- Serpentinization reaction stoichiometry and H2 production limits.
- Carbon/sulfur/nitrogen/phosphorus/iron reservoir closure.
- Ocean-world fluid composition and tracer sensitivity.
- Freeze concentration and brine phase partition.
- Biological flux constraints and ecological feedback.
- Isotope handoff consistency and fractionation uncertainty.
- Inverse-problem identifiability and alternative histories.
- Deterministic reproducibility and bounded resource use.

This is a proposed evaluation plan only. No tests, benchmarks, audits or runtime validations are claimed.

## 53. Open research questions

- Which nonideal activity models cover the salinity, pressure and temperature ranges of candidate planetary fluids?
- How should high-pressure aqueous speciation be represented when experimental data are sparse?
- Which mineral dissolution and precipitation rate laws generalize across composition and surface state?
- How can pore-scale reactive feedback be upscaled without losing channelization and self-sealing?
- Under what conditions does serpentinization sustain, stall or restart after passivation?
- How do deep Mg/Si-bearing fluids alter mantle metasomatism and volatile transport?
- What fraction of deep carbon is retained, recycled or degassed under different planetary tectonic regimes?
- Which geochemical tracers can constrain ocean-world pH and temperature through plume or surface sampling?
- How do high-pressure ice phases limit or redirect ocean-rock exchange?
- Which chemical energy fluxes remain accessible to hypothetical ecosystems after transport and kinetic losses?
- How should non-Earth solvents change the species registry and thermodynamic basis?
- How can inverse geochemical models preserve alternative source histories and model discrepancy?

## 54. Selected scientific references

1. Bizzarro, M., Johansen, A. & Dorn, C. (2025). **The cosmochemistry of planetary systems.** *Nature Reviews Chemistry*. https://doi.org/10.1038/s41570-025-00711-9
2. Economon, S. E. & Sverjensky, D. A. (2026). **The Complexity of Deep Aqueous Fluids in Planetary Ultramafic Mantles.** *Geochemistry, Geophysics, Geosystems*. https://doi.org/10.1029/2025GC012637
3. Christiansen, R. et al. (2026). **Controls on natural hydrogen generation during serpentinization of mantle rocks.** *Nature Communications*. https://doi.org/10.1038/s41467-026-73920-5
4. Nisson, D. M. et al. (2026). **Thermodynamic Constraints on H2 Production and Habitability From Mg-Rich Serpentinites as Mars Analogs.** *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2025JE009395
5. Robinson, K. J. et al. (2026). **Hydrothermal experiments reveal methanol, ammonia, and methylamines as tracers of pH and temperature with potential application to Enceladus, Europa, and other icy ocean worlds.** *Geochimica et Cosmochimica Acta*. https://doi.org/10.1016/j.gca.2026.09.013
6. Wang, S. et al. (2026). **Stimulated Serpentinization for Geologic Hydrogen: A Review of Experimental, Modeling, and Field Studies.** *Energy & Fuels*. https://doi.org/10.1021/acs.energyfuels.6c00873
7. **A critical review on abiotic geologic hydrogen generation: Mechanisms and controls.** (2026). *Earth-Science Reviews*. https://doi.org/10.1016/j.earscirev.2026.105453
8. **Balancing Earth's Deep Carbon Cycle.** (2026). *Journal of Geophysical Research: Solid Earth*. https://doi.org/10.1029/2025JB033024
9. Oyanagi, R. (2026). **Reactive-transport processes at lithological boundaries: insights from experiments, natural samples, and numerical modeling.** *Journal of Mineralogical and Petrological Sciences*. https://doi.org/10.2465/gkk.260108
10. **Subseafloor Temperature Variability During Ridge-Flank Hydrothermal Circulation: Implications for a Moderate-Temperature Earth System and Other Ocean Worlds.** (2026). *Geochemistry, Geophysics, Geosystems*. https://doi.org/10.1029/2026GC012972
11. **Pore-scale modeling of multiphase reactive transport in porous media during geological carbon storage in saline aquifers: Mechanisms, progress, and challenges.** (2026). *Gas Science and Engineering*. https://doi.org/10.1016/j.jgsce.2025.205784
12. **Mineral precipitation in porous media systems: Controlling factors and impacts on porous media evolution.** (2025). *Advances in Colloid and Interface Science*. https://doi.org/10.1016/j.cis.2025.103745
13. **Reactive transport processes in unsaturated porous media: inclusion of capillary geochemistry.** (2026). *Journal of Hydrology*. https://doi.org/10.1016/j.jhydrol.2026.136284
14. Lai, J., Hu, H. & Dai, L. (2025). **Deep carbon cycle from sediments in subduction zones.** *Acta Geochimica*. https://doi.org/10.1007/s11631-025-00797-4
15. **Geologic hydrogen as an emerging fuel: experimental insights, thermodynamics, kinetics, and reactive transport modeling.** (2026). *Fuel*. https://doi.org/10.1016/j.fuel.2025.137821
16. Wang, B. & Jeng, D.-S. (2026). **Multi-component reactive transport in near-saturated deformable porous media.** *Hydrology and Earth System Sciences*. https://doi.org/10.5194/hess-30-2247-2026
17. Farhat, S., Sole-Mari, G. & Bolster, D. (2026). **Role of Dead-End Regions and Transmitting Pores in Mixing and Reactivity in Unsaturated Porous Media.** *Water Resources Research*. https://doi.org/10.1029/2025WR041699
18. Li, X. & Yang, X. (2025). **porousRTFoam v1.0: An open-source numerical platform for simulating pore-scale reactive transport processes in porous media.** *Environmental Modelling & Software*. https://doi.org/10.1016/j.envsoft.2025.106396

## Final recommendation

Seedrift should model geochemical evolution as a network of finite reservoirs connected by mass-, charge- and energy-balanced fluxes. The foundational architecture is a canonical reservoir ledger, a species/activity framework, versioned thermodynamic and kinetic reaction data, and a reactive-transport interface that feeds back into porosity, permeability, fracture state and heat flow.

The highest-value early cases are selected water-rock reactions, weathering and carbonate buffering, serpentinization/abiotic gas generation, hydrothermal circulation, and nutrient/redox exchange. Build these as bounded reduced-order processes first. Reserve fully coupled reactive transport, pore-scale simulation and global volatile cycling for selected regions and offline research. Preserve uncertainty and alternative histories, especially when inferring inaccessible planetary oceans and deep interiors.

Research-only status: scientific synthesis and proposed architecture; no runtime code changed, no tests/audits/benchmarks/validation performed, and no claim that proposed solvers currently exist.
