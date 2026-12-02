# Seedrift Research: Planetary Geothermal Systems, Subsurface Heat Networks, Hydrothermal Circulation and Reservoir Evolution

**Date:** 2026-12-02  
**Repository:** RamProjector/SRGG  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** Completed research and architecture proposal. No runtime implementation is included.

## Executive synthesis

A geothermal system is a coupled heat-and-mass transport network embedded in evolving rock, not simply a hot location or a surface steam effect. Heat may originate from primordial accretion, differentiation, radiogenic decay, tidal dissipation, magmatic intrusion, exothermic water-rock reactions or external forcing. Fluids may be meteoric, magmatic, metamorphic, formation-derived, oceanic, cryospheric or generated/consumed by reactions. Permeability is structured by pores, faults, fractures, breccias and evolving mineral seals. Flow redistributes heat and solutes; reactions alter porosity and permeability; thermal stresses change fractures; and cooling may eventually extinguish circulation or redirect it.

For Seedrift, the core model should represent a geothermal system as a persistent, spatially distributed set of heat sources, fluid reservoirs, conduits, barriers, reaction zones and discharge regions. Each domain needs explicit mass, enthalpy, species and momentum/pressure accounting, with optional mechanical work and electrical/chemical energy terms. A single “geothermal activity” scalar cannot capture recharge, thermal breakthrough, mineral sealing, pressure communication, boiling, phase separation or biological energy gradients.

Planetary transfer is especially important. Earth hydrothermal circulation depends on liquid water, gravity, crustal permeability and surface boundary conditions. Ocean worlds can have seafloor hydrothermal circulation beneath ice, but ocean stratification and ice-shell transport can limit delivery of heat and chemical products to plumes. Mars may preserve ancient hydrothermal systems after surface conditions change. Io’s tidal heating is not equivalent to Earth-like water circulation. Small icy bodies may host brines or transient liquid pockets. Every model must declare its body-specific phase diagram, gravity, pressure, fluid chemistry, heat source and geological context.

**Architecture recommendation:** build a deterministic, event-driven, reduced-order thermal-fluid network with explicit reservoirs, conduits, recharge, discharge, heat exchange and reaction ledgers. Use Darcy/fracture flow and enthalpy balances for bounded regional domains; add phase-change, reactive transport and thermo-mechanical feedback only where needed. High-resolution pore-scale, multiphase CFD and coupled THMC solvers belong in specialist/offline research tiers. This is proposed architecture, not a claim that a complete geothermal solver exists in Seedrift today.

## 1. System definition and boundaries

A geothermal system contains a heat source, a thermal gradient, a working fluid or conductive pathway, a permeable/connected transport network, heat exchange surfaces and sinks/discharge boundaries. Natural hydrothermal systems may be open, semi-closed or compartmentalized. Engineered geothermal reservoirs add injection/production wells and operational controls, but those are useful physical analogues rather than a default planetary-world mechanic.

Separate:
- conductive heat transfer through solid rock;
- advective heat transport by moving fluids;
- convective circulation driven by buoyancy and pressure;
- latent heat transport during boiling, condensation, melting or freezing;
- reaction heat and chemical energy;
- mechanical work associated with deformation and fluid pressure;
- surface and ocean boundary heat exchange.

A geothermal anomaly does not automatically imply a productive reservoir. High temperature without connected permeability or fluid may transfer heat conductively only. High permeability without a heat source may produce cool groundwater. A hot spring is one possible surface expression, not the system itself.

## 2. Planetary heat sources and thermal history

Heat sources include:
1. Primordial accretional heat and impact heating.
2. Gravitational differentiation and core formation.
3. Radiogenic heat from long-lived radionuclides (notably U, Th and K-bearing phases).
4. Secular cooling of mantle, crust and core.
5. Latent heat released during crystallization and phase transitions.
6. Tidal dissipation in solid interiors, oceans and ice shells.
7. Magmatic intrusions and crystallizing plutons.
8. Exothermic water-rock reactions, including serpentinization.
9. Solar/stellar and atmospheric boundary forcing, usually shallow and not equivalent to deep geothermal heat.

Each source needs a spatial distribution, time history, uncertainty and owning domain. Radiogenic heat should be derived from isotope inventory and decay, not independently duplicated as a geothermal source. Magmatic heat transferred into a hydrothermal reservoir must be debited from the intrusion’s thermal state. Tidal dissipation must be owned by the orbital/interior energy budget. Reaction enthalpy must be computed from reaction extent and thermochemistry.

Planetary heat flow changes over deep time. A body’s present-day geothermal regime depends on formation, differentiation, mantle convection, crustal insulation, tectonic regime, radiogenic inventory, volatile evolution and tidal history. Do not initialize all worlds with a constant terrestrial gradient.

## 3. Conductive heat transport

Fourier conduction is the baseline:
\[
\mathbf{q}=-k\nabla T
\]
where heat flux depends on conductivity and temperature gradient. Conductivity varies with mineralogy, porosity, saturation, pressure, temperature, anisotropy, fractures and alteration. Thermal diffusivity depends on conductivity, density and heat capacity.

Layered crusts and anisotropic fabrics can focus or impede heat flow. Fractures may enhance fluid transport while reducing effective solid conduction in some configurations; mineral fill may reverse this. Thermal contact resistance and changing saturation matter at interfaces. A constant conductivity is acceptable only as a declared reduced approximation.

Thermal boundary conditions include fixed temperature, fixed heat flux, radiative exchange, convective fluid exchange, latent heat interfaces and moving boundaries. A model should identify which condition is used at each interface and preserve units and sign conventions.

## 4. Advection, convection and buoyancy

Fluid circulation transports enthalpy according to mass flux and fluid enthalpy. Buoyancy depends on density differences caused by temperature, pressure, salinity and composition. Flow may be driven by hydrostatic head, tectonic pumping, tidal deformation, pressure gradients, boiling, density contrasts or imposed operational injection.

Convection onset depends on geometry, permeability, fluid properties, thermal gradient and boundary conditions. Rayleigh-Darcy scaling can characterize porous convection, but critical thresholds depend on the domain and assumptions. Do not apply a single Rayleigh threshold to fractured, multiphase or rotating ocean systems without qualification.

At large scales, circulation can organize into upwellings, downwellings, cells, chimney-like conduits or channelized fracture networks. Prefer reduced network models for routine simulation and spatial porous-flow solvers for selected regions.

## 5. Fluid sources, recharge and reservoirs

Possible fluids include meteoric water, groundwater, seawater, magmatic fluids, metamorphic fluids, formation brines, ammonia-water mixtures, hydrocarbon-rich fluids, CO2-rich fluids and volatile-bearing cryogenic liquids. Their provenance must be explicit.

A reservoir state should include:
- fluid mass and composition;
- pressure, temperature, enthalpy and phase fractions;
- salinity/ionic strength and dissolved gases;
- porosity, permeability and saturation;
- geometry, boundaries and connectivity;
- recharge/discharge rates and mixing history;
- mineral saturation indices and reaction state;
- age, uncertainty and model provenance.

Recharge may occur through precipitation infiltration, ocean exchange, deep fluid release, melting ice, fracture opening or cross-compartment flow. Discharge may be diffuse seepage, springs, geysers, fumaroles, vents, plumes or subsurface transfer. Do not create water from a heat source.

## 6. Porous flow and Darcy-scale transport

For a porous medium, Darcy flux is a reduced representation of pressure/gravity-driven flow:
\[
\mathbf{u}=-\frac{\mathbf{k}}{\mu}(\nabla p-\rho\mathbf{g})
\]
with permeability tensor \(\mathbf{k}\), dynamic viscosity \(\mu\), pressure \(p\), density \(\rho\) and gravity \(\mathbf{g}\). Compressibility, capillarity, relative permeability and multiphase saturation require extensions.

Permeability is not simply porosity. Two rocks with similar porosity may have very different connected pathways. Fracture aperture, orientation, roughness, connectivity and mineral infill can dominate effective permeability. Upscaling must preserve directional flow and uncertainty.

Darcy flow is not valid for every pore scale or high-velocity conduit. Use fracture-network or channel models where discrete structures dominate; use non-Darcy/turbulent closures only when regime evidence supports them.

## 7. Fractures, faults and permeability evolution

Fractures may open, close, shear, dilate, branch, connect or become mineral-sealed. Effective aperture responds to normal stress, pore pressure, thermal stress, roughness, shear displacement, proppant/grain support and precipitation/dissolution. Permeability often changes nonlinearly with aperture.

Thermal contraction can open fractures near cooled injection pathways while increasing stress or triggering delayed slip farther away. Pressure diffusion can activate faults. Microseismicity indicates deformation/fracture activation but does not by itself prove a productive flow path or leakage route.

Represent fracture state with geometry, aperture, transmissivity, stress, slip history, mineral fill, thermal exposure, connectivity and confidence. A single “fracture density” parameter is insufficient for many systems.

## 8. Thermo-hydro-mechanical-chemical coupling

THMC feedbacks are central:
- temperature changes fluid viscosity/density and rock stress;
- pressure changes effective stress and fracture aperture;
- deformation changes porosity/permeability;
- flow changes temperature and chemical composition;
- reactions dissolve or precipitate minerals;
- mineral volume changes alter pore space and permeability;
- cooling can cause thermal cracking and stress redistribution;
- seismic slip can abruptly change hydraulic connectivity.

Coupling should be modular with explicit exchange terms and update order. Do not allow independent solvers to overwrite the same pressure, temperature, aperture or species state. Use a staggered scheme with conservation checks and controlled iteration for tightly coupled cases.

## 9. Fluid thermodynamics and phase behavior

Water properties vary strongly with pressure and temperature. At sufficient pressure, liquid water may remain stable above its normal boiling point; at low pressure it may flash to vapor. Near critical conditions, density, heat capacity and transport properties change sharply. Supercritical fluid is a thermodynamic state, not a synonym for merely very hot water.

For other worlds, ammonia-water, salts, hydrocarbons and volatile mixtures require body-appropriate phase diagrams. Brines freeze/depress melting points and may precipitate salts as they cool or concentrate. Gas hydrates/clathrates may store and release volatiles under selected pressure-temperature conditions.

Use validated property tables or bounded approximations with explicit temperature/pressure ranges. Do not extrapolate terrestrial liquid-water equations into arbitrary icy-world regimes.

## 10. Boiling, flashing, condensation and two-phase flow

Pressure decrease may cause flashing; cooling may condense vapor; boiling can separate liquid and gas and create strong buoyancy/pressure feedback. Two-phase flow depends on saturation, relative permeability, capillary pressure, slip, nucleation and geometry. Flow can become unstable or oscillatory.

Geysering requires a specific combination of heat supply, fluid column, conduit geometry, pressure, phase separation and transient discharge. A hot spring is not necessarily a geyser. Fumaroles may carry steam and non-condensable gases through conduits; gas composition changes through cooling, condensation and reaction.

A low-cost model may use equilibrium flash calculations and discrete discharge events. Detailed two-phase instabilities require specialist models and should not be represented as a guaranteed periodic timer.

## 11. Hydrothermal circulation and heat exchange

Hydrothermal circulation transfers heat from hot rock/intrusions into circulating fluid and redistributes it. In oceanic crust, seawater enters permeable crust, heats at depth and exits through focused vents or diffuse flow. In continental systems, recharge may descend along faults and rise through permeable structures.

Heat exchange depends on rock-fluid surface area, residence time, flow rate, thermal conductivity, heat capacity, reaction and channel geometry. Fast flow may produce high discharge but low equilibration; slow flow may exchange more heat per unit mass but lower total power. Preferential short-circuiting can bypass hot rock and reduce extraction.

Represent heat extraction as a finite transfer from rock to fluid. Fluid cannot leave hotter than allowed by its available enthalpy and boundary conditions. The reservoir cools or is replenished; it is not an infinite hot-water generator.

## 12. Hydrothermal vents and chemical ecosystems

Vent fluids can carry reduced compounds, metals, hydrogen, methane, sulfide, iron, manganese and other solutes. Mixing with oxidants in seawater creates chemical disequilibria that can support chemosynthesis. Biological productivity depends on flux, gradients, nutrient availability, temperature, pressure, pH, toxicity, mixing and habitat structure.

Not all vents are black smokers, and not all hydrothermal ecosystems are sulfide-driven. Diffuse flow, alkaline vents, serpentinization systems and low-temperature circulation can have different chemistry and habitats. A chemical energy source is not automatically biologically accessible: organisms need suitable pathways, electron donors/acceptors, catalysts, nutrients and tolerable conditions.

Couple microbial metabolism to species fluxes and free-energy yield, with maintenance costs and ecological competition. Avoid a direct “vent present = life present” rule.

## 13. Serpentinization and water-rock reaction systems

Serpentinization transforms ultramafic minerals in the presence of water, producing serpentine-group minerals and often brucite, magnetite and hydrogen under suitable conditions. Reduced fluids may support abiotic synthesis of methane and other organics, though pathways and yields are context-dependent. Reaction progress depends on temperature, pressure, fluid/rock ratio, mineralogy, grain size, permeability and kinetics.

This process couples water consumption, mineral volume change, heat release, H2 production, redox evolution and permeability. It can create or seal pathways. It is a candidate habitability context on early Earth, Mars and some ocean-world rocky interiors, not a universal source of hydrogen.

Track reactants/products and mineral phase volumes. Distinguish measured products from inferred abiotic pathways and speculative biological interpretation.

## 14. Mineral dissolution, precipitation and scaling

Hydrothermal fluids may dissolve primary minerals and precipitate silica, carbonates, sulfides, oxides, clays, zeolites and evaporites. Saturation depends on temperature, pressure, pH, redox, salinity, speciation and fluid mixing. Kinetics may be slow relative to flow or fast enough to alter conduits.

Precipitation can seal fractures, form chimney structures, create sinter terraces or reduce well injectivity. Dissolution can enlarge pores and promote channelization. Reaction fronts migrate as fluid composition and temperature change. Mineral deposition is not a decorative layer; it changes mass, chemistry, permeability and thermal properties.

Use thermodynamic equilibrium only where justified; kinetic rates are required for transient systems. Track mineral mass and volume change explicitly.

## 15. Hydrothermal alteration and geologic memory

Alteration produces mineral assemblages that record fluid temperature, chemistry, water/rock ratio and redox history. Later fluids can overprint earlier assemblages. Fracture sealing, replacement textures, veins and alteration halos preserve time-ordered evidence.

Persist alteration zones as stratigraphic/material records with age, source-fluid hypotheses and uncertainty. Do not overwrite primary lithology: retain protolith, alteration products and cross-cutting chronology. Alteration can affect strength, porosity, color, spectral signature and erosion resistance.

## 16. Surface expressions: hot springs, geysers, fumaroles and mud pots

Surface manifestations are controlled by subsurface supply, topography, pressure, boiling, gas content, permeability and mixing with shallow groundwater. Hot springs discharge liquid; fumaroles emit steam/gases; geysers are intermittent multiphase eruptions; mud pots form where acidic fluids alter rock into clay-rich slurry and gas/steam escapes.

These expressions can migrate, cease, reactivate or change chemistry as pathways evolve. Surface temperature alone does not identify source depth or reservoir size. Preserve distinct discharge chemistry and uncertainty. Include weather, freezing, evaporation, sedimentation and biological mats where relevant.

## 17. Hydrothermal hazards and environmental effects

Hazards include scalding fluids, steam explosions, toxic gases, acidic waters, ground instability, hydrothermal alteration, subsidence, induced seismicity, well blowouts in engineered contexts and sudden geyser discharge. CO2 can accumulate in low areas; H2S and other gases can be toxic. Acidic fluids may mobilize metals.

Hazard exposure depends on gas/water flux, topography, atmospheric mixing, duration and access. Avoid universal danger radii. Distinguish natural planetary hazards from human-engineered operational risks. In a simulation, hazard fields should derive from physical fluxes and atmospheric transport, not a fixed hazard decal.

## 18. Geothermal energy budgets and heat extraction

Thermal power transferred by a flowing fluid is approximately mass flow multiplied by enthalpy difference, subject to phase and reference-state consistency. For a reservoir, account for:
- conductive recharge from surrounding rock;
- advective inflow/outflow;
- heat supplied by intrusions, radiogenic/tidal sources;
- sensible and latent heat;
- reaction enthalpy;
- work and boundary losses.

Thermal drawdown is not necessarily linear. Cold-front movement, channelization, fracture closure/opening, boiling and mineral precipitation change productivity. A high initial heat output may decline rapidly if flow short-circuits. Sustainable output requires reservoir-scale heat recharge and mass management; it cannot be inferred from temperature alone.

## 19. Reservoir depletion, thermal breakthrough and recovery

Thermal breakthrough occurs when cooled injected/recharge fluid reaches a production/discharge pathway. It depends on flow paths, fracture connectivity, heat-exchange area, rock heat capacity, flow rate and injection/production geometry. It may be early in a short-circuit path while nearby rock remains hot.

After circulation declines, conductive reheating may occur over long timescales; chemical seals may reopen only under changed stress/flow. Do not assume immediate recovery after shutdown. Model reservoir response with spatial memory and distinguish thermal recovery from permeability recovery.

## 20. Engineered geothermal analogues and limits

Enhanced geothermal systems (EGS) stimulate low-permeability rock to create connected circulation paths. Closed-loop systems exchange heat through wellbore structures without deliberately circulating fluid through the formation. Advanced geothermal concepts target deeper/hotter resources and may approach brittle-ductile transition conditions.

These approaches inform fracture, heat exchanger and reservoir physics, but engineered injection schedules, well integrity, proppants, economics and human risk tolerances are not automatically part of planetary natural history. Separate natural hydrothermal systems from player/mission infrastructure if the game later includes it.

## 21. Superhot and supercritical regimes

At high temperature and pressure, fluid properties and rock deformation change; near or above the critical point, heat capacity, density and transport behavior can vary sharply. Superhot resources may offer high enthalpy but can be difficult to drill, seal and circulate. At high temperatures, brittle fracture assumptions may fail as ductile creep becomes important.

High temperature does not guarantee high sustainable productivity. Durable permeability, fluid state, well materials, stress and chemical scaling remain constraints. Mark field validation, laboratory evidence and numerical prediction separately.

## 22. Hydrothermal systems on ocean worlds

An ocean-world model must couple rocky interior heat generation, seafloor permeability, ocean circulation, salinity/composition, pressure, ice-shell heat exchange and possible plume pathways. Hydrothermal circulation may occur at the seafloor, but vent products need not reach the ice shell or space.

Enceladus studies indicate that heterogeneous seafloor heat flux and ocean dynamics can concentrate heat transport and affect ice-shell structure; passive tracers can have transit times from hours to weeks in modeled ocean circulation, while actual delivery depends on assumptions and stratification. These are model results, not direct measurements of a specific vent-to-plume particle trajectory.

For Europa, Enceladus, Titan and other bodies, treat ocean depth, ice thickness, salinity, pressure, tidal forcing, core porosity and rock composition as uncertain. Hydrothermal energy is not proof of life; transport and chemistry determine accessible habitats.

## 23. Mars and ancient terrestrial hydrothermal systems

Mars may preserve hydrothermal mineral assemblages from ancient groundwater, impact heating, volcanism and crustal circulation. Surface conditions changed substantially through time, so present surface dryness does not exclude ancient hydrothermal niches. Mineral detections are observations that require geological context and alternative formation pathways.

Ancient Earth hydrothermal systems may have contributed to early geochemical cycling and habitability, but origin-of-life claims remain debated. Do not hardcode one vent type as the origin of life. Model prebiotic chemistry as conditional on energy, feedstock, concentration, cycles, catalysts and environmental persistence.

## 24. Io, tidal heating and non-water hydrothermal analogues

Io’s intense tidal heating drives silicate volcanism and interior heat transport. It should not be treated as a conventional liquid-water hydrothermal planet. Tidal dissipation distribution depends on interior structure, rheology and orbital forcing; volcanic observations and gravity/tidal response jointly constrain models.

Other bodies may have localized transient liquids, brines or volatile transport without global Earth-like hydrothermal circulation. Keep geothermal heat transport and aqueous hydrothermal chemistry distinct. A hot interior does not imply a water-based ecosystem.

## 25. Cryovolcanic and brine systems

Icy worlds can host ammonia-water, salt-rich brines, water ice, clathrates and volatile mixtures. Phase boundaries and viscosities differ from silicate magma and terrestrial water. Heat transfer can drive melting/freezing, brine migration, diapirism and extrusion. Cryovolcanic features are not necessarily driven by a silicate geothermal reservoir.

Represent separate cryofluid properties, latent heat, salt partitioning, freezing-point depression, ice permeability and shell stress. Couple to ocean/ice-shell models, not the silicate magma plumbing model by analogy alone.

## 26. Geothermal ecology and deep biosphere

Subsurface ecosystems can be supported by photosynthetic organic matter transported downward, radiolytic H2, serpentinization, sulfide oxidation, methanogenesis, iron/sulfur cycling and other redox couples. Energy flux is often low and spatially heterogeneous. Microbial maintenance, dormancy, slow growth and resource limitation matter.

Habitats are constrained by temperature, pressure, pH, salinity, water activity, electron donors/acceptors, nutrients and pore connectivity. High temperature may sterilize one zone while cooler mixing margins support life. Model ecological niches as gradients and fluxes, not one habitable temperature band.

## 27. Geothermal geochemistry and chemical energy

Track aqueous speciation and redox state where fidelity allows. Chemical energy is determined by reaction Gibbs free energy under local conditions, not simply concentration difference. Mixing can generate disequilibrium, precipitates and thermal gradients. Some reactions are kinetically inhibited or require catalysts.

Potential species include H2, CH4, CO2, CO, H2S/HS-, sulfate, sulfide, Fe2+/Fe3+, Mn species, nitrate/nitrite, phosphate, silica, chloride and dissolved metals. The exact network is body- and rock-dependent. Do not assume oxygen-rich surface chemistry in reducing subsurface environments.

## 28. Geophysical and geochemical observation systems

Observations may include temperature/pressure logs, heat-flow probes, fluid chemistry, gas composition, isotope ratios, tracer tests, well tests, microseismicity, distributed acoustic/temperature sensing, electrical resistivity, magnetotellurics, gravity, seismic velocity, deformation and remote thermal imaging.

Each sensor constrains different variables. Microseismicity constrains fracture activation; it does not independently prove hydraulic connectivity. Pressure transients and tracer returns constrain connectivity and residence times. Electrical methods respond to conductivity and fluids but have non-unique inversions. Thermal anomalies may be shallow or emissivity-related.

Preserve calibration, geometry, detection threshold, sampling interval, uncertainty, processing lineage and alternative interpretations. Keep measured quantities distinct from inferred permeability, reservoir volume or heat source.

## 29. Reservoir characterization and inverse problems

Reservoir properties are underdetermined. Temperature and pressure alone cannot uniquely determine permeability architecture. Production/discharge histories, tracer returns, chemistry, seismicity, deformation and geophysics provide complementary constraints.

Use ensembles or Bayesian inference for uncertain permeability, fracture connectivity, recharge, source temperature and boundary conditions. Retain model discrepancy and alternative geological interpretations. A calibrated model is not ground truth; observations may not resolve sub-grid conduits.

## 30. Numerical methods and model hierarchy

| Process | Candidate model | Appropriate use |
|---|---|---|
| Regional heat flow | finite-volume conduction | deterministic background |
| Porous circulation | Darcy/Boussinesq or compressible porous flow | bounded domains |
| Fracture flow | discrete network or equivalent continuum | mapped structures |
| Heat exchange | enthalpy/energy balance | all tiers |
| Boiling/condensation | flash equilibrium and two-phase closure | selected reservoirs |
| Reactive transport | advection-dispersion-reaction | specialist regions |
| Mineral alteration | kinetic/thermodynamic reaction network | slow updates |
| THM feedback | staggered thermo-poroelastic coupling | selected active systems |
| Ocean circulation | rotating stratified fluid solver/reduced model | ocean-world tier |
| Geyser discharge | transient conduit/two-phase model | local events |
| Inversion | ensemble/Bayesian methods | asynchronous analysis |

Use conservative finite-volume fluxes for mass and energy. Track stiffness in reaction networks; use adaptive or implicit integration where necessary. Enforce pressure/temperature validity bounds. A failed solver must expose failure and residuals rather than clamp away lost mass or energy.

## 31. Coupling architecture and ownership

- **Planetary heat budget:** owns radiogenic, tidal, secular and primordial heat sources.
- **Interior thermal evolution:** owns mantle/crust temperature and heat flux.
- **Volcanology/magmatic system:** owns intrusion heat transfer and magmatic fluid sources.
- **Geology/fracture mechanics:** owns stress, aperture, damage and structural connectivity.
- **Hydrology/ocean:** owns water/brine inventory, circulation and boundary exchange.
- **Geothermal reservoir:** owns reservoir pressure, temperature, phase state, flow and thermal drawdown.
- **Geochemistry:** owns aqueous species, reactions, mineral saturation and alteration.
- **Atmosphere:** owns gas emission transport and surface boundary conditions.
- **Cryosphere:** owns ice/brine phase changes and shell pathways.
- **Ecology:** owns biological uptake, energy conversion and community response.
- **Observation/inference:** owns measurements, inversions, uncertainty and provenance.

Use explicit flux contracts and a declared update order. A reservoir may request fluid/heat exchange but cannot mutate the global ocean or mantle directly. Every transfer has one source, one destination, units, timestamp and provenance.

## 32. Proposed logical services

These are proposals, not verified existing Seedrift runtime services:
1. PlanetaryHeatSourceRegistry
2. ThermalBoundaryConditionService
3. ConductiveHeatTransportService
4. GeothermalEnvironmentProfileService
5. FluidProvenanceService
6. ReservoirStateService
7. ReservoirRechargeDischargeService
8. PorousFlowService
9. FractureNetworkFlowService
10. FractureApertureEvolutionService
11. THMCExchangeCoordinator
12. FluidThermodynamicPropertyService
13. MultiphaseFlashService
14. HydrothermalConvectionService
15. RockFluidHeatExchangeService
16. HydrothermalReactionNetworkService
17. MineralDissolutionPrecipitationService
18. HydrothermalAlterationMemoryService
19. SurfaceThermalManifestationService
20. GeyserTransientEventService
21. FumaroleGasFluxService
22. HydrothermalHazardFieldService
23. GeothermalEnergyLedgerService
24. ThermalBreakthroughService
25. ReservoirRecoveryService
26. OceanWorldSeafloorHydrothermalService
27. CryobrineThermalTransportService
28. GeothermalEcologyEnergyService
29. ReservoirObservationOperatorService
30. GeothermalInverseModelService
31. GeothermalEventScheduler
32. GeothermalConservationAndProvenanceService

## 33. Data contracts

**PlanetaryHeatSource:** source ID/type, spatial footprint, power/flux, temporal history, owning domain, uncertainty and provenance.

**GeothermalFluidParcel:** immutable parcel ID, source provenance, mass, composition/species, pressure, temperature, enthalpy, phase fractions, salinity, density, viscosity and uncertainty.

**ReservoirSnapshot:** reservoir ID/geometry, porosity, permeability tensor/fracture network, pressure, temperature/enthalpy, fluid mass and composition, phase state, recharge/discharge, mineral reaction state, connectivity, update epoch and residuals.

**ConduitSegment:** geometry, aperture/radius, roughness, material, pressure loss, heat exchange, flow state, mineral fill and connectivity.

**HydrothermalReactionEvent:** reactants/products, reaction extent, enthalpy/Gibbs energy, mineral volume change, kinetic law, local conditions, uncertainty and provenance.

**ThermalDischargeEvent:** spring/geyser/fumarole/vent identity, fluid/gas mass flux, temperature, composition, phase state, duration, location, uncertainty and parent reservoir.

**GeothermalObservation:** instrument, measured quantity/unit, time, frame, calibration, detection threshold, uncertainty, processing lineage and inferred-variable links.

## 34. Conservation and energy accounting

Maintain explicit ledgers:
- **Fluid mass:** recharge, production/discharge, storage, phase transfer and leakage.
- **Species:** dissolved, gas, mineral-bound and biological uptake/release.
- **Energy:** conduction, advection, convection, latent heat, reaction enthalpy, mechanical work and boundary losses.
- **Minerals/solids:** dissolution, precipitation, alteration and transported particles.
- **Water/ice:** melt, freeze, evaporation, condensation, ocean exchange and brine partitioning.
- **Pressure/work:** injection, deformation and fluid expansion where modeled.
- **Provenance:** source body, reservoir, parcel, reaction, observation and inference lineage.

Phase changes transfer mass between phases; they do not create or destroy it. Chemical reactions conserve atoms and charge. Heat extracted from rock reduces its energy unless replenished. Avoid double counting the same radiogenic, tidal or magmatic energy in multiple subsystems.

## 35. Determinism, time and persistence

Use fixed simulation epochs and deterministic event IDs. Reservoir state evolves at a cadence appropriate to its timescale; active geysers, vent pulses and local hazards may require finer event updates. Slow alteration and thermal recovery can advance coarsely. Avoid global per-frame fluid solvers.

Persist reservoirs, conduits, fluid inventories, reaction progress, mineral seals, thermal history, discharge chronology and uncertainty. Reconstruct transient steam/particle visuals from authoritative event state. Save/restore must preserve parcel lineage, conservation baselines and schema versions.

## 36. Performance and residency tiers

- **Tier 0 — geological prior:** static heat-source provinces, lithology and broad geothermal potential.
- **Tier 1 — dormant regional system:** coarse conduction, reservoir state and slow alteration.
- **Tier 2 — active circulation:** bounded porous/fracture flow and heat exchange.
- **Tier 3 — local manifestation:** spring, vent, geyser, fumarole, brine seep and hazard dynamics.
- **Tier 4 — ecological/geochemical hotspot:** local chemistry, energy availability and microbial response.
- **Tier 5 — specialist/offline:** detailed multiphase flow, reactive transport, fracture mechanics, ocean circulation and inverse ensembles.

Visual detail, collision, terrain residency and physical solver fidelity must remain independent. Distant systems may update aggregated heat/species fluxes without simulating every pore or particle.

## 37. Safeguards and failure modes

1. Do not equate high temperature with a productive geothermal reservoir.
2. Do not assume a fluid exists wherever heat exists.
3. Keep primordial, radiogenic, tidal, magmatic and reaction heat sources separately owned.
4. Never double count heat transferred from an intrusion.
5. Derive radiogenic heat from isotope inventory and decay if modeled.
6. Preserve body-specific heat history and boundary conditions.
7. Do not use one Earth-like geothermal gradient for every planet.
8. Distinguish conduction, advection and convection.
9. Do not equate porosity with permeability.
10. Preserve permeability anisotropy and fracture connectivity.
11. Do not infer productive pathways from microseismicity alone.
12. Couple aperture to stress, pressure, thermal state and mineral fill.
13. Track fracture activation separately from hydraulic connectivity.
14. Declare Darcy-flow validity and non-Darcy limits.
15. Use body-appropriate fluid properties and phase diagrams.
16. Do not call all hot compressed fluids supercritical.
17. Preserve salinity and dissolved gas effects.
18. Account for boiling, flashing and phase separation.
19. Do not implement geysers as guaranteed periodic timers.
20. Distinguish hot springs, fumaroles, geysers and mud pots.
21. Conserve fluid mass through recharge, discharge and phase change.
22. Conserve atoms and charge in reaction networks.
23. Track mineral precipitation/dissolution volume changes.
24. Do not assume alteration always increases permeability.
25. Do not assume permeability enhancement persists.
26. Model thermal breakthrough through flow-path geometry.
27. Do not infer sustainable heat output from initial temperature.
28. Include reservoir drawdown and delayed recovery.
29. Distinguish natural geothermal systems from engineered EGS.
30. Do not transfer terrestrial operational risk thresholds to planetary worlds.
31. Separate silicate magmatism from aqueous hydrothermal circulation.
32. Do not treat Io as an Earth-like water hydrothermal world.
33. Keep cryovolcanism and brine transport phase-specific.
34. Do not assume hydrothermal products reach ocean-world plumes.
35. Preserve ocean stratification and transport uncertainty.
36. Do not infer life from heat, water or vents alone.
37. Model chemical energy by thermodynamic disequilibrium and accessibility.
38. Distinguish geochemical evidence from biological interpretation.
39. Preserve temperature/pressure/property-table validity ranges.
40. Expose solver residuals and failed convergence.
41. Do not silently clamp away mass, energy or species.
42. Keep observations distinct from inferred reservoir structure.
43. Preserve calibration, geometry and uncertainty.
44. Do not interpret resistivity or seismic anomalies uniquely.
45. Version constitutive laws, fluid properties and reaction databases.
46. Use deterministic event IDs and idempotent replay.
47. Keep visuals non-authoritative.
48. Do not claim proposed services are implemented without repository evidence.

## 38. Integrated scenarios

1. Meteoric recharge descends a fault, heats at depth and rises through a separate fracture.
2. A magmatic intrusion drives a transient hydrothermal circulation cell.
3. A hot dry rock body conducts heat but lacks connected fluid pathways.
4. A high-permeability aquifer has weak heat supply and produces only warm discharge.
5. Fracture opening increases circulation, followed by silica sealing.
6. Cooling opens near-well fractures while delayed fault slip occurs farther away.
7. A short-circuit fracture causes early thermal breakthrough despite nearby hot rock.
8. A geyser transitions from recharge to pressurization, flashing and discharge.
9. A fumarole gas mixture oxidizes and acidifies surface materials.
10. A hot spring mixes with cold groundwater and precipitates carbonate/silica.
11. Serpentinization consumes water and generates hydrogen under suitable conditions.
12. Hydrothermal vent fluids mix with ocean oxidants and support a chemosynthetic community.
13. A hydrothermal ecosystem becomes energy-limited after reduced-fluid supply declines.
14. An ancient Martian hydrothermal system leaves mineral alteration after surface water disappears.
15. An Enceladus-like ocean has heterogeneous seafloor heat flux and stratified transport.
16. Hydrothermal products remain trapped at depth and fail to reach an ice plume.
17. A cryobrine pathway freezes and seals, then reopens under stress.
18. An Io-like body redistributes tidal heat through silicate volcanism without aqueous hydrothermal assumptions.
19. A reservoir is thermally depleted and slowly reheats conductively after circulation stops.
20. Mineral precipitation changes a vent from diffuse flow to focused discharge.
21. Dissolution creates a channelized pathway and alters local residence time.
22. A geothermal hazard plume pools in low terrain under weak atmospheric mixing.
23. Electrical resistivity suggests a conductive body, but inversion retains multiple fluid/temperature explanations.
24. Tracer returns reveal connectivity that microseismicity alone did not establish.
25. A deep ocean-world hydrothermal system changes ice-shell heat flow without a detectable surface plume.
26. A radiolytic hydrogen source feeds a deep subsurface microbial niche independent of magmatic heat.
27. A brine reservoir freezes seasonally and partitions salts into residual liquid.
28. A hydrothermal mineral archive is overprinted by a later fluid pulse while preserving cross-cutting chronology.

## 39. Implementation dependencies and order

1. Establish planetary heat, unit, time and coordinate contracts.
2. Integrate isotope/radiogenic heat budgets without duplicate energy ownership.
3. Define fluid parcel provenance, phase state and composition schemas.
4. Add conductive thermal fields and bounded boundary conditions.
5. Add coarse reservoir mass/enthalpy accounting.
6. Add porous and fracture-network flow with explicit connectivity.
7. Add recharge/discharge and fluid mixing.
8. Add fluid property tables and phase transitions.
9. Add rock-fluid heat exchange and thermal breakthrough.
10. Add mineral reaction and permeability feedback.
11. Add local springs, vents and geyser events.
12. Add hydrothermal hazards and atmosphere coupling.
13. Add deep biosphere energy flux and ecological constraints.
14. Add ocean-world and cryobrine-specific transport.
15. Add observation operators and uncertainty-aware inversion.
16. Consider high-fidelity THMC/multiphase solvers only after conservation and reduced models are established.

## 40. Open research questions

- How can sub-grid fracture networks be upscaled without losing preferential pathways?
- Which permeability laws remain valid as mineral precipitation and thermal stress evolve?
- How should fluid properties be represented across supercritical, brine and ammonia-water regimes?
- What reduced model captures geyser intermittency without a full conduit solver?
- How should heat-source ownership prevent double counting across interior, magma and reservoir models?
- How can ocean stratification and rotation constrain hydrothermal plume delivery on icy moons?
- What observations best distinguish fluid saturation from temperature-driven conductivity?
- How should deep biosphere energy budgets include maintenance and dormancy?
- How should hydrothermal alteration be archived through repeated fluid pulses?
- Which timescale separation permits deterministic coarse simulation without erasing episodic events?
- How should reservoir recovery depend on heat recharge versus permeability recovery?
- What evidence is needed before inferring hydrothermal habitability from remote observations?

## 41. Research synthesis and Seedrift recommendation

Recent research reinforces three design principles. First, fracture activation, hydraulic connectivity, heat exchange and leakage are distinct observables; no single monitoring method establishes all of them. Second, permeability is dynamic: stress, cooling, mineral infill, dissolution and fracture connectivity can improve or degrade circulation over different timescales. Third, ocean-world hydrothermal systems must be coupled to ocean circulation and ice-shell transport; vent products at the seafloor do not automatically become plume material.

For Seedrift, the strongest foundation is a conservative thermal-fluid network with persistent reservoir and conduit state, body-specific heat sources and fluid chemistry, explicit reaction/permeability feedback and a clear observation/inference boundary. A small set of well-defined fluxes and ledgers will be more credible and extensible than a broad but ungrounded “geothermal activity” simulation.

## 42. Current runtime status and scope boundary

This document is research and architecture guidance. It does not assert that Seedrift currently implements a complete geothermal reservoir simulator, fracture-flow solver, phase-equilibrium package, reactive transport engine, hydrothermal vent ecology model, ocean-world circulation solver or THMC coupling framework.

Existing Seedrift systems include simplified atmosphere, hydrology, ecological and regional simulation foundations documented elsewhere in the master plan. These are not equivalent to the specialized physical models described here. Implementation would require separate inspection, design, approval and focused validation.

## Selected references

1. Meng et al. (2026), “Thermo-hydro-mechanical-chemical controls on fracture and fault responses to fluid injection in Enhanced Geothermal Systems,” *Renewable and Sustainable Energy Reviews*. https://doi.org/10.1016/j.rser.2025.116665
2. Yan et al. (2026), “Geophysical and geomechanical characterization of deep geothermal reservoirs: A critical review,” *Renewable and Sustainable Energy Reviews*. https://doi.org/10.1016/j.rser.2026.117293
3. “Monitoring and characterization of reservoir fracture systems for geothermal energy development and geological CO2 storage” (2026), *Renewable and Sustainable Energy Reviews*. https://doi.org/10.1016/j.rser.2026.117266
4. “Permeability Evolution and Heat Extraction in Superhot and Supercritical Geothermal Systems” (2026), *Energies*. https://www.mdpi.com/1996-1073/19/19/4666
5. Xie et al. (2024), “A State-of-the-Art Review of Hydraulic Fracturing in Geothermal Systems,” *Sustainability*. https://doi.org/10.3390/su162411087
6. USGS, “Geysers, Fumaroles, and Hot Springs.” https://pubs.usgs.gov/gip/volc/geysers.html
7. Letelier (2025), “Convection, but How Fast Does Fluid Mix in Hydrothermal Systems?” *Geophysical Research Letters*. https://doi.org/10.1029/2024GL112097
8. Shen et al. (2024), “Follow the serpentine as a comprehensive diagnostic for extraterrestrial habitability,” *Nature Astronomy*. https://doi.org/10.1038/s41550-024-02373-x
9. Bouffard et al. (2025), “Seafloor hydrothermal control over ocean dynamics in Enceladus,” *Nature Astronomy*. https://doi.org/10.1038/s41550-025-02490-1
10. “Biomarker evidence of a serpentinite chemosynthetic biosphere at the Mariana forearc” (2025), *Communications Earth & Environment*. https://doi.org/10.1038/s43247-025-02667-6
11. Zhang et al. (2024), “The effects of fractures on porous flow and heat transfer in a reservoir of a U-shaped closed geothermal system,” *Applied Thermal Engineering*. https://doi.org/10.1016/j.applthermaleng.2024.122852
12. “Permeability creation and durability in hydraulically stimulated superhot geothermal reservoirs near the brittle-to-ductile transition” (2026). https://www.sciencedirect.com/science/article/pii/S1364032126006775

---
**Completion:** Research document authored and indexed. Proposed architecture only. No runtime code changed; no tests, audits, benchmarks or gameplay validation performed.
