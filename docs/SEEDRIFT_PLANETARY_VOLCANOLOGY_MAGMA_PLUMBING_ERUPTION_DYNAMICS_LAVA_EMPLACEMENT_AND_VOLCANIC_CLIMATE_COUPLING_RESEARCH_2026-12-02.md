# Seedrift Research: Planetary Volcanology, Magma Plumbing, Eruption Dynamics, Lava Emplacement and Volcanic Climate Coupling

**Date:** 2026-12-02  
**Repository:** RamProjector/SRGG  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** Research and architecture proposal only; no runtime implementation.

## Executive synthesis

Volcanism is a coupled planetary process, not a visual effect or one event type. It begins with heat transport and melt generation, continues through segregation, intrusion and storage, and may culminate in effusive, explosive, phreatomagmatic or cryovolcanic activity. Erupted products then cool, crystallize, degas, fragment, flow, build landforms, alter substrate and exchange heat and volatiles with atmosphere, hydrosphere, cryosphere and biosphere. Intrusions that never erupt are equally important to crustal construction and thermal evolution.

Seedrift should represent volcanism as a causal, stateful system with explicit material provenance and mass, energy, momentum, volatile and chemical ledgers. A magma batch needs composition, phase fractions, crystals, bubbles, dissolved volatiles, rheology, pressure, temperature, density, geometry, connectivity, age and uncertainty. Eruptions emerge from supply, buoyancy, overpressure, stress, conduit geometry, volatile exsolution, crystallization, external water/ice and host-rock mechanics.

No single eruption model applies across Earth, Venus, Mars, Moon, Io, ocean worlds, small bodies and exoplanets. Gravity, atmospheric pressure, volatile inventory, redox state, tidal forcing, lithosphere strength, surface temperature and external fluids alter thresholds and styles. Earth-calibrated empirical relations are conditional priors, not universal laws.

**Architecture recommendation:** build a deterministic, event-driven, reduced-order volcanic system first. Separate mantle melt production, magma transport/storage, eruption source, plume/flow emplacement, cooling/crystallization, volatile exchange, terrain modification and observations. Use bounded specialist solvers for selected lava flows, conduits and plumes; reserve high-fidelity multiphase CFD and 3-D thermo-mechanical calculations for offline research. These solvers are not claimed to exist in the current Seedrift runtime.

## 1. Volcanism as a planetary process network

Represent the system as linked but independently stateful processes:
1. Heat generation and transport in mantle/crust.
2. Partial melting and melt segregation.
3. Melt extraction, porous flow, diking and sill emplacement.
4. Magma storage, mixing, recharge, cooling and crystallization.
5. Volatile dissolution, saturation, bubble nucleation and exsolution.
6. Conduit propagation, fracture opening and magma ascent.
7. Effusive, explosive, phreatomagmatic, cryovolcanic or intrusive outcome.
8. Plume/tephra transport, lava or pyroclast emplacement.
9. Cooling, solidification, degassing, alteration and erosion.
10. Atmospheric, hydrological, cryospheric and ecological response.
11. Geological preservation, remote observation and inverse reconstruction.

Stages may overlap, recur or terminate without eruption. A magma body may freeze, leak into a dike, feed multiple vents, mix with new magma or remain intrusive. A volcanic field can contain multiple systems sharing deep supply. Do not require one central volcano or global activity clock.

## 2. Comparative planetary boundary conditions

Every body needs a versioned environment profile: gravity, radius/curvature, surface and atmospheric pressure, atmospheric composition, surface temperature, heat flux, lithosphere thickness/strength, crust composition, mantle mineralogy, volatile inventory, oxidation state, rotation, tides, magnetic/plasma context and external water/ice.

- **Earth-like wet terrestrial planets:** volatile-rich magmas, water-driven explosive activity, plate-boundary and intraplate settings, hydrothermal systems, erosion and strong atmosphere/ocean coupling.
- **Venus-like worlds:** high surface temperature and pressure, dense CO2 atmosphere, radar-dominated observations and potentially episodic regional resurfacing. Change detection is vulnerable to incidence-angle and acquisition differences.
- **Mars-like worlds:** lower gravity and evolving atmospheric pressure alter volatile exsolution, plume rise and fragmentation; water/ice interaction and long-lived hydrothermal systems may occur.
- **Moon-like bodies:** low gravity and near-vacuum change plume and ballistic emplacement; pyroclastic glass and mare basalts preserve source and eruption history.
- **Mercury-like bodies:** low gravity, volatile-bearing pyroclastic deposits and unusual crustal conditions require body-specific assumptions.
- **Io:** extreme tidal energy, spatial heterogeneity, rapid resurfacing, sulfur-rich volatiles and hot silicate eruptions. Do not assume a shallow global magma ocean.
- **Europa, Enceladus, Titan and other ocean worlds:** distinguish silicate magmatism at rocky interiors from water/brine/volatile cryovolcanism in ice shells.
- **Small bodies:** low gravity, vacuum, weak lithostatic pressure, impact heating and volatile-driven activity dominate.
- **Exoplanets:** use only where a solid/liquid silicate surface or relevant condensate system is physically appropriate; do not transplant terrestrial volcano categories onto gas giants.

## 3. Mantle melting and melt generation

Melt generation depends on pressure, temperature, composition, water and other volatiles, oxygen fugacity, mineral phase relations and the path through P–T–X space. Mechanisms include decompression melting, flux melting, heat-transfer melting, impact melting, tidal dissipation and localized radiogenic/thermal anomalies.

Represent melt fraction using a thermodynamic state and composition, with calibrated phase-equilibrium data or a reduced surrogate. Distinguish equilibrium melt fraction from melt actually extracted. Melt may remain trapped by capillary forces, crystallize in place, react with surrounding rock or migrate along grain boundaries and fractures.

Required constraints:
- solid and melt mass fractions sum to one;
- component concentrations are conserved through melting/extraction;
- latent heat is included in energy accounting;
- melt productivity and solidus/liquidus depend on pressure and composition;
- melt connectivity is a separate state from melt fraction.

Do not use one global temperature threshold to trigger volcanoes. Warm mantle may not melt; small melt fractions may not connect; connected melt may not reach the surface.

## 4. Melt segregation and porous flow

At grain scale, melt migrates through a deforming porous matrix under buoyancy and pressure gradients. Permeability depends on melt fraction, grain geometry, wetting angle, deformation and reaction. At larger scales, melt focuses into channels, dikes, sills and trans-crustal plumbing networks.

Distinguish intergranular porous flow, reactive porous flow, compaction, channelized transport, dike/sill propagation, fault-controlled ascent and reservoir storage. Permeability is not a universal constant: closures must declare calibration range, melt fraction, grain size and topology assumptions. Compaction length and segregation velocity can guide the transition between porous transport and focused conduits.

## 5. Intrusions, dikes, sills and plumbing networks

Dikes are sheet-like magma-filled fractures; sills are predominantly concordant intrusions. Propagation depends on buoyancy, magma pressure, elastic stress, fracture toughness, host-rock rheology, cooling/crystallization, pre-existing faults and layering. A dike may stall, branch, propagate laterally, feed a sill, connect to a reservoir or erupt.

An intrusion event records source batch, geometry/orientation, injected mass and composition, pressure/thermal state, host-rock displacement/damage, cooling/crystallization, volatile transfer, connectivity and possible reactivation. Do not convert every stress anomaly into an eruption. Intrusion and eruption are distinct outcomes. Intrusive mass is removed from its source and added to crust exactly once.

## 6. Magma reservoirs and chamber evolution

A reservoir is a finite open or closed thermochemical system. State includes geometry, pressure, temperature, composition, crystal fraction, melt fraction, bubble fraction, dissolved volatiles, recharge, withdrawal, wall-rock exchange, heat loss, crystallization and mechanical boundaries.

Processes include recharge/mixing, fractional crystallization, crystal accumulation, assimilation, volatile exsolution, gas segregation, thermal convection, compositional stratification, roof/floor deformation, mush formation/remobilization, dike leakage and solidification.

Do not treat every chamber as a large liquid cavity. Crystal mushes, interconnected melt lenses, sills and distributed reservoirs may be more realistic. Preserve multiple magma batches and lineage. Mixing conserves components and enthalpy; recharge must not create mass.

## 7. Magma rheology and constitutive behavior

Viscosity depends on temperature, composition, dissolved volatile content, crystal fraction, bubble fraction, shear rate, strain history and crystal shape/orientation. Silicate melt viscosity varies by orders of magnitude with composition and temperature. Suspensions become strongly non-Newtonian as crystals/bubbles increase.

Candidate closures include Newtonian melt approximations for restricted low-crystal regimes, composition/temperature-dependent melt viscosity, qualified suspension laws, shear-thinning/yield-stress models for crystal-rich magma, viscoelastic/viscoplastic reservoir behavior and granular/frictional treatment after fragmentation. Every closure must declare its validity domain. Do not assign one viscosity per biome or volcano.

## 8. Volatile solubility, saturation and degassing

Species may include H2O, CO2, SO2, H2S, CO, H2, HCl, HF, sulfur-bearing species and noble gases where relevant. Solubility depends on pressure, temperature, melt composition and oxygen fugacity. As magma ascends and pressure falls, dissolved volatiles may supersaturate, nucleate bubbles, expand and segregate.

Keep dissolved concentration, saturation pressure, nucleation threshold, bubble number/size, gas volume fraction, gas escape/permeability, open/closed-system degassing and syn/post-eruptive degassing distinct. Gas may escape without fragmentation if bubbles coalesce and pathways become permeable. Rapid decompression, high viscosity, bubble overpressure and poor gas escape can promote fragmentation. Gas emission rate is not magma eruption rate.

## 9. Bubble nucleation, growth and fragmentation

Bubble evolution depends on supersaturation, nucleation sites, diffusion, decompression rate, melt viscosity, surface tension, crystal content and coalescence. Fragmentation occurs when gas expansion/deformation overcome magma cohesion under a regime-dependent criterion.

Use staged fidelity: (1) equilibrium exsolution estimate; (2) finite-rate bubble growth and gas fraction; (3) gas-melt slip/permeability for selected conduits; (4) fragmentation criterion and particle-size distribution; (5) coupled multiphase conduit/plume solver only offline. Not all exsolved gas causes an explosive eruption; volatile abundance alone does not determine explosivity.

## 10. Conduit ascent and eruption triggering

Magma ascent couples pressure, buoyancy, viscous flow, gas expansion, crystallization, heat transfer and fracture. Triggers may include recharge, volatile exsolution, chamber pressurization, tectonic stress, dike propagation, roof failure, external water interaction or combinations.

Possible regimes include steady effusion, pulsatory discharge, bursts, sustained explosive columns, dome growth/collapse, fissure eruption, lava fountains, submarine/subglacial eruption and cryovolcanic venting. Earth style names are analogues, not universal planetary categories.

Eruption state records onset, source, vent geometry, mass eruption rate, discharge composition, temperature, gas fraction, velocity, duration, pulsation and uncertainty. The source function is conserved across conduit-to-plume/flow boundaries.

## 11. Effusive eruption and lava rheology

Lava transport depends on discharge rate, slope, topography, viscosity, yield strength, crystallinity, temperature, crust formation, channelization, cooling and substrate. Basaltic lava may form sheets, channels, levees, tubes and lobate fronts; more viscous lava may form domes or short thick flows. Gravity and atmosphere alter cooling and flow behavior.

Use a hierarchy: map-based downslope routing for low-cost regional flow; depth-averaged thin-film/shallow-layer flow for selected events; non-Newtonian rheology for crystal-rich flows; 3-D thermo-rheological flow offline. Terrain must update by deposited thickness/composition. Flow volume equals erupted volume minus explicitly tracked gas, entrainment, overflow or residual. Do not paint a lava texture and call it a physical flow.

## 12. Lava cooling, crust and solidification

Cooling depends on conduction, radiation, convection, substrate heat transfer, atmospheric pressure/composition, wind, latent heat, crust insulation and flow thickness. A solid crust may form while the interior continues moving. Tubes form when a channel roof solidifies and insulates the interior; stability depends on roof thickness, rheology, cooling and collapse.

Track temperature/enthalpy, melt/crystal fraction, crust thickness, front advance/arrest, channel/tube geometry, residual heat, cooling time, fractures, collapse pits and skylights. Use enthalpy or explicit latent-heat bookkeeping. A cooled crust does not prove the entire flow is solid.

## 13. Explosive columns, tephra and pyroclasts

Explosive eruptions produce gas-particle mixtures controlled by mass eruption rate, gas fraction, particle-size distribution, temperature, atmospheric density/pressure, gravity and wind. Column rise, umbrella spreading, buoyant/collapsing behavior and ballistic fallback differ among planets.

Tephra carries size, density, shape, temperature, composition, vesicularity and aggregation state. Transport includes plume advection, turbulent dispersion, settling, aggregation, electrostatic effects and near-vent ballistic trajectories. Low gravity does not scale column height by a fixed multiplier. Atmospheric density, gas expansion, drag and eruption rate jointly determine plume behavior. Vacuum worlds lack Earth-like convective ash columns.

## 14. Pyroclastic density currents and base surges

Hot particle-gas mixtures travel along ground, interact with topography, entrain surrounding gas, deposit and segregate particles. Underwater or ice-confined eruptions can generate density currents and evolving fluid mixtures. Reduced models may estimate runout/deposition from slope, bulk density, momentum, entrainment and cooling, but must declare validity. These are not ordinary liquid floods.

## 15. Volcanic plumes and atmospheric coupling

Volcanic emissions alter atmospheric composition, aerosol loading, optical depth, radiation, cloud microphysics and chemistry. SO2 oxidation may form sulfate aerosols; halogens and water affect chemistry; ash/dust changes radiation and nucleation. Climate effects depend on injection altitude, latitude, season, circulation, albedo and removal.

Keep emission inventories explicit by species and phase. Couple eruption source to atmosphere through fluxes, not arbitrary global temperature offsets. Distinguish local short-lived plume hazards from global climate forcing. The sign and magnitude of forcing are regime- and timescale-dependent.

## 16. Volcanic lightning and plume electrification

Ash/ice particles may charge through collisions, fragmentation, fractoelectric processes and selective transport. Charge separation can produce discharges, but thresholds depend on particle size, humidity, gas composition, pressure, plume dynamics and conductivity. Lightning is conditional, uncertain and not mandatory. If represented, couple charge conservation, particle populations, electric field and breakdown thresholds to electrodynamics.

## 17. Water, ice and external-fluid interaction

Magma-water interaction can cause rapid heat transfer, vapor expansion, fragmentation and phreatomagmatic deposits. Submarine/subglacial eruptions involve pressure, confinement, meltwater, quenching, hyaloclastite, hydrothermal circulation and changing buoyancy.

Model external fluid phase/availability, confining pressure, water/ice temperature and salinity, magma temperature/composition, contact geometry, mixing, heat transfer, vapor generation, fragmentation, deposition and fluid chemistry. Cryovolcanism is not silicate volcanism at lower temperature: water, ammonia, salts, methane and other volatiles have distinct phase diagrams, rheologies, latent heats and transport. Separate cryomagma, brine, ice grains and gas.

## 18. Hydrothermal systems and volcanic alteration

Intrusions and cooling lava drive hydrothermal circulation. Permeability evolves through thermal cracking, precipitation, dissolution, alteration, compaction and sealing. Hydrothermal systems transport heat, solutes, metals, reduced species and volatiles, creating gradients and mineral deposits.

Hydrothermal subsystems consume volcanic heat and rock/fluid fluxes from their owning domains. Do not create a second heat source for the same intrusion. Couple fluid-rock kinetics, Darcy/fracture flow, saturation, pH/redox and trace-element availability. Preserve distinction between hydrothermal alteration and later weathering.

## 19. Volcanic landforms and long-term construction

Repeated eruptions build shields, cones, domes, fissure plains, flood basalts, calderas, lava plateaus, volcanic islands and cryovolcanic constructs. Evolution depends on eruption location/duration/composition, topography, collapse, erosion, sedimentation, tectonics and resurfacing.

Landforms should derive from persistent emplacement events. A static volcano prefab is not an authoritative geological record. Store chronology, material layers, vent migration, intrusion, collapse and erosion. Morphology is an observation/diagnostic, not a unique indicator of composition or age.

## 20. Caldera formation, collapse and unrest

Large reservoirs may depressurize and roofs may fail, producing subsidence, ring faults and calderas. Collapse depends on reservoir geometry, withdrawal/recharge, roof thickness, strength, faulting and timescale. Not every large eruption forms a caldera; not every caldera represents one catastrophic event.

Unrest signals—deformation, seismicity, gas flux and thermal anomalies—are observations with competing causes. Preserve hypotheses and uncertainty; do not convert every anomaly into a deterministic eruption countdown.

## 21. Volcanic seismicity and deformation

Systems produce long-period events, tremor, volcano-tectonic earthquakes, dike-induced seismicity, resonance, degassing tremor and collapse signals. Deformation may be measured by InSAR, radar, topography, thermal imaging, gravity or ground sensors. Account for geometry, resolution, noise, instrument drift and sampling.

A seismic/deformation anomaly does not uniquely reveal magma volume or eruption imminence. Use forward models and inversion with uncertainty. Keep physical intrusion/pressure state separate from observed seismicity and inferred chamber models.

## 22. Chronology, recurrence and stochasticity

Eruptions are not necessarily periodic. Sequences may be clustered, renewal-like, supply-limited, stress-triggered or controlled by evolving plumbing. Recurrence estimates depend on incomplete geological records, preservation bias, dating uncertainty and detection limits.

Use catalogues with completeness metadata and alternative recurrence models. Forecasts are probabilistic, not deterministic timers. Long quiescence does not prove extinction; frequent activity does not guarantee another eruption on a fixed schedule.

## 23. Volcanic gases and geochemical fingerprints

Gas ratios can constrain source, degassing depth and magma evolution, but interpretation depends on solubility, redox, temperature, mixing, scrubbing, sampling and atmospheric processing. Track emissions by species, phase, batch and time with measurement uncertainty.

Important species include H2O, CO2, SO2, H2S, CO, H2, HCl, HF and noble gases where relevant. Do not treat all sulfur as SO2 or assume oxidized Earth-like gas speciation for reducing interiors. Gas flux is not magma flux without a degassing model.

## 24. Climate, water and ecological effects

Eruptions alter climate through aerosols/gases, disrupt hydrology, melt ice, create lahars/floods, change albedo, bury habitats, introduce nutrients/toxic compounds and create geothermal niches. Ecological response depends on dose, duration, spatial heterogeneity, refugia, recolonization and resource availability.

Represent acute mortality, chronic toxicity, burial, thermal exposure, altered water chemistry and new-substrate succession separately. Do not apply one universal biodiversity penalty to an eruption.

## 25. Planetary case studies and implications

### Earth
Use as a well-constrained reference but preserve distinctions among arcs, rifts, hotspots, ridges, intraplate provinces and continental systems. Water, atmosphere, erosion and tectonics strongly shape observed styles.

### Venus
Radar/emissivity dominate. Current activity evidence is debated: some studies interpret repeat Magellan observations as eruption-related changes; a 2026 analysis argues that viewing geometry can explain key backscatter variations. Model geometry and uncertainty, not a binary assumption. Candidate activity needs repeat imaging, polarimetry, topography, morphology and independent context.

### Mars
Lower gravity and atmospheric evolution influence explosive eruption potential, plume behavior and deposition. Ancient water/ice and pressure changes modify magma-water interaction. Mineral alteration and stratigraphy record multiple fluid episodes.

### Moon
Mare basalts, pyroclastic glass, volcanic beads, vents and sinuous rilles preserve complex history. Sample-based work reported approximately 120 Ma volcanic glass; models explore localized radiogenic enrichment and changing ascent mechanisms. Model low-pressure and low-gravity plume/ballistic behavior.

### Io
Tidal heating, heterogeneous mantle rheology, rapid resurfacing and extreme heat flux make Io distinct. Tidal observations do not support a shallow global magma ocean; melt may be distributed and feedback between melt and dissipation can shift heating patterns. Combine gravity/tidal constraints with volcanic distribution.

### Ocean worlds
Separate rocky-core magmatism/hydrothermalism from ice-shell cryovolcanism. Ocean transport, stratification, ice-shell pathways and seafloor heat heterogeneity control whether hydrothermal products reach plumes.

### Small bodies
Low gravity, impact heating, sublimation and weak confinement dominate. Activity may be better represented by gas-driven jets, cryovolcanic extrusion or impact-related mobilization than conventional volcanoes.

## 26. Observation systems and volcanic detection

Observations include visible/near-IR repeat imaging, thermal infrared/emissivity, radar backscatter/polarimetry/topography, gravity/tidal response, seismicity/deformation, gas spectroscopy/plume composition, and in-situ mineralogy/chemistry/samples.

Each observation needs timestamp, coordinate frame, viewing/illumination geometry, calibration, spatial resolution, detection threshold, uncertainty, provenance and processing version. Cross-mission change detection must correct look angle, incidence angle, polarization, wavelength, illumination, registration and atmospheric effects. A changed pixel is not automatically a new lava flow.

## 27. Inverse problems and identifiability

Eruption style/interior state are underdetermined by morphology alone. Similar landforms can result from different composition, eruption rate, gravity, atmosphere and erosion. Thermal anomalies may reflect lava, hot fractures, emissivity or instrument artifacts. Gas ratios may be altered by scrubbing and atmospheric chemistry.

Preserve alternative hypotheses for magma composition/volatile content, source depth/reservoir geometry, age/duration, flow thickness/volume, plume altitude, radar/thermal interpretation, subsurface melt fraction and connectivity. Never silently promote a best-fit estimate into authoritative physical truth.

## 28. Numerical methods and model hierarchy

| Process | Candidate method | Runtime posture |
|---|---|---|
| Melt generation | phase-equilibrium lookup/reduced surrogate | bounded deterministic |
| Porous melt segregation | Darcy/compaction reduced model | regional/offline |
| Dike/sill propagation | fracture mechanics or calibrated surrogate | event-driven |
| Reservoir evolution | finite-volume batch/enthalpy ledger | bounded |
| Volatile exsolution | equilibrium plus finite-rate reduced model | bounded |
| Conduit ascent | 1-D multiphase compressible flow | specialist |
| Lava emplacement | terrain routing/depth-averaged flow | selected events |
| Plume/tephra | integral plume plus particle transport | selected events |
| Hydrothermal circulation | Darcy/fracture reactive transport | regional/offline |
| Intrusion/collapse | thermo-mechanical/poroelastic solver | offline |
| Observation inversion | Bayesian/ensemble inference | asynchronous |

Use adaptive timesteps around eruption onset, rapid decompression, fragmentation and flow-front transitions. Keep conservation residuals, tolerances, constitutive validity and failure states visible. Solver failure must not silently discard magma or energy.

## 29. Coupling graph and ownership

- **Interior thermal evolution:** mantle/crust heat, melt productivity and long-term source.
- **Petrology/phase equilibria:** mineral/melt composition, phases, EOS and rheology.
- **Geochemistry:** volatile species, aqueous chemistry, redox and reaction products.
- **Tectonics/fractures:** stress, faults, host-rock damage and intrusion paths.
- **Magma plumbing:** batch identity, reservoir state, dikes/sills and connectivity.
- **Eruption source:** vent discharge, mass eruption rate, gas and particle source terms.
- **Surface emplacement:** lava, tephra, deposits and terrain change.
- **Atmosphere/climate:** plume transport, gas chemistry, aerosol/radiative effects.
- **Hydrology/cryosphere:** water/ice interaction, meltwater, brines and external-fluid coupling.
- **Hydrothermal systems:** fluid circulation, heat extraction and alteration.
- **Ecology:** exposure, habitat change, mortality, succession and refugia.
- **Observation/inference:** sensors, catalogues, change detection and inversion.

One domain owns each physical quantity. Coupling transfers are explicit messages/fluxes, not duplicate state mutation.

## 30. Proposed logical services

These are design proposals, not existing runtime components:
1. VolcanicEnvironmentProfileService
2. MeltProductionService
3. MeltConnectivityService
4. MeltSegregationService
5. MagmaBatchIdentityService
6. MagmaReservoirStateService
7. MagmaRechargeMixingService
8. MagmaCrystallizationService
9. MagmaRheologyService
10. VolatileSolubilityService
11. BubbleNucleationGrowthService
12. MagmaDegassingService
13. DikeSillPropagationService
14. ConduitAscentService
15. EruptionTriggerInferenceService
16. EruptionSourceLedgerService
17. EffusiveFlowService
18. LavaCoolingCrustService
19. LavaTubeEvolutionService
20. ExplosivePlumeService
21. TephraTransportDepositionService
22. PyroclasticDensityCurrentService
23. VolcanicGasEmissionService
24. VolcanicAtmosphereCouplingService
25. VolcanicHydrothermalService
26. CryovolcanicMaterialService
27. VolcanicTerrainStratigraphyService
28. VolcanicUnrestObservationService
29. EruptionCatalogueForecastService
30. VolcanicProvenanceUncertaintyService
31. VolcanicEventSchedulerService
32. VolcanicConservationAuditService

## 31. Data contracts

**PlanetaryVolcanicEnvironment:** body identity, gravity, atmospheric pressure/composition, surface temperature, crust/lithosphere profile, volatile inventory, external fluid availability, tidal/radiogenic heat context, coordinate frame, model version and uncertainty.

**MagmaBatch:** immutable batch ID and parent lineage; source region; major/trace components; isotopes if modeled; melt/crystal/bubble fractions; temperature, pressure, density, enthalpy; dissolved volatiles; rheology descriptor; age and uncertainty.

**ReservoirSnapshot:** reservoir ID/geometry; connected batches; pressure; thermal state; recharge/withdrawal; crystallization; volatile partitioning; host-rock coupling; mechanical boundary state; update epoch; conservation residual.

**IntrusionEvent:** dike/sill geometry/orientation, source batch, mass/volume, composition, pressure, host-rock displacement/damage, heat, volatile flux, emplacement time and uncertainty.

**EruptionEvent:** event ID, vent, source batches, style hypothesis, start/end, discharge history, mass eruption rate, temperature, gas/particle source terms, vent geometry, uncertainty and provenance.

**LavaFlowState:** flow ID, parent eruption, composition, mass/volume, thickness field, temperature/enthalpy, crystal fraction, crust state, front geometry, channel/tube state, deposited mass and residual.

**TephraDeposit:** source eruption, particle-size distribution, density, composition, temperature, spatial deposition, sorting, aggregation, age and uncertainty.

**VolcanicObservation:** sensor identity, measurement/unit, time, frame, geometry, calibration, processing lineage, uncertainty, detection threshold and alternative interpretations.

## 32. Conservation and provenance ledgers

Maintain separate but linked ledgers:
- **Mass:** source reservoir → intrusion/eruption → lava/tephra/gas/entrained material.
- **Components:** major elements, volatile species, trace elements and isotopes.
- **Energy:** sensible/latent heat, mechanical work, gravitational potential, radiative/convective losses and external heating.
- **Momentum:** magma discharge, plume/flow transport and host-rock displacement where modeled.
- **Charge:** only where electrification is modeled.
- **Water:** external water/ice, meltwater, steam, brine and hydrothermal flux.
- **Provenance:** source batch, mixing, crystallization, assimilation, emplacement, remobilization and observation lineage.

A quantity crossing a domain boundary transfers once. Diagnostics may report subtotals but must not add them again to totals. Numerical residuals must be explicit and bounded; unexplained mass/energy cannot be hidden by clamping.

## 33. Determinism, scheduling and persistence

Use seeded deterministic event identity and fixed simulation epochs. Large systems must not run expensive fluid solvers every frame. Schedule by physical timescale: dormant reservoirs at coarse cadence; unrest/dike propagation at finer cadence; active eruption/fronts at bounded event cadence; cooling/alteration at slower cadence.

Persist authoritative batches, reservoirs, intrusions, eruption events, deposits and chronology. Reconstruct transient visual plumes/flows from saved state rather than persisting arbitrary particles. Version save schemas and make restore robust to old/partial records. Event IDs remain stable across save/restore and streaming.

## 34. Performance and residency tiers

- **Tier 0 — static geology:** authored/seeded volcanic provinces and material profiles.
- **Tier 1 — dormant system:** coarse reservoir cooling, recharge and long-term evolution.
- **Tier 2 — unrest:** bounded seismic/deformation/gas precursor state and observation scheduling.
- **Tier 3 — active intrusion/eruption:** event-driven source and ledger updates.
- **Tier 4 — local high detail:** selected lava front, plume, vent and hazard fields near player/mission.
- **Tier 5 — offline research:** 3-D thermo-mechanical, multiphase CFD, detailed conduit/plume and inverse ensembles.

Visual LOD, collision, terrain material state, simulation fidelity and observation detail remain separate. Distant volcanoes may contribute gas flux/geological events; nearby dormant cones must not force expensive multiphase simulation.

## 35. Safety and correctness safeguards

1. Never treat all volcanoes as terrestrial stratovolcanoes.
2. Never use one global eruption temperature threshold.
3. Never equate melt fraction with connected, extractable magma.
4. Never equate a reservoir with a fully molten cavity.
5. Preserve magma batch identity and lineage.
6. Conserve mass through recharge, intrusion, eruption and deposition.
7. Conserve components through melting, mixing, crystallization and degassing.
8. Include latent heat during melting and crystallization.
9. Do not duplicate heat sources across mantle, reservoir and hydrothermal systems.
10. Distinguish intrusion from eruption.
11. Do not infer eruption imminence deterministically from unrest.
12. Do not assume all exsolved gas causes fragmentation.
13. Do not equate gas emission rate with magma discharge rate.
14. Declare volatile-solubility calibration and composition range.
15. Declare rheology model and validity range.
16. Include crystal/bubble fractions where they materially affect viscosity.
17. Treat bubble nucleation/coalescence as finite-rate when resolved.
18. Do not use Earth gravity/atmosphere assumptions for other bodies.
19. Do not scale plume height with gravity alone.
20. Model vacuum-world particle transport separately from terrestrial ash columns.
21. Do not use universal lava viscosity or cooling time.
22. Account for latent heat and crust insulation in lava cooling.
23. Do not equate cooled crust with fully solid flow.
24. Preserve lava volume and deposit-thickness consistency.
25. Do not treat pyroclastic density currents as ordinary floods.
26. Distinguish silicate volcanism from cryovolcanism.
27. Do not assume hydrothermal products reach a surface or plume.
28. Couple external water/ice only when physically accessible.
29. Keep atmospheric gas species/redox body-specific.
30. Do not hardcode volcanic climate forcing sign/magnitude.
31. Treat volcanic lightning as conditional and uncertain.
32. Do not infer active volcanism from one radar anomaly.
33. Correct inter-mission geometry/calibration/registration before change detection.
34. Preserve competing interpretations and observation uncertainty.
35. Do not infer unique magma composition/depth from morphology alone.
36. Keep observation, inference and physical state separate.
37. Use probabilistic recurrence/forecasting, not fixed timers.
38. Bound active solvers and define fallback behavior.
39. Never silently discard solver residuals, magma mass or energy.
40. Keep visual effects non-authoritative; simulation state owns event truth.
41. Do not let visual LOD determine physical/geological residency.
42. Version EOS, phase data, solubility and constitutive laws.
43. Preserve units, frames and time bases in every contract.
44. Make event replay deterministic and idempotent.
45. Do not claim proposed services/solvers exist in current runtime.

## 36. Integrated scenarios

1. Slow basaltic fissure eruption on an Earth-like planet with channelized lava and crust formation.
2. High-viscosity dome growth with gas escape and intermittent collapse.
3. Recharge-driven dike stalls as a sill without eruption.
4. Dike intersects a fault and opens a new vent.
5. Closed-system degassing with rapid ascent and fragmentation.
6. Open-system degassing with permeable bubble escape and effusion.
7. Magma-water interaction beneath a shallow ocean.
8. Subglacial eruption with meltwater and quench fragmentation.
9. Low-gravity Martian explosive basaltic eruption and long-range tephra.
10. Lunar pyroclastic fountain under low gravity and near-vacuum.
11. Io tidal heating with spatially heterogeneous melt and localized eruptions.
12. Venus radar anomaly where acquisition geometry mimics a new lava flow.
13. Venus repeat observations with independent topographic/polarimetric constraints.
14. Lava tube formation, roof thickening, skylight collapse and later infill.
15. Lava flow crosses wet regolith and generates steam/alteration.
16. Large intrusion drives long-lived hydrothermal circulation and precipitation.
17. Volcanic SO2 plume forms aerosols and changes radiative forcing.
18. Ash deposit crosses biological refugia with partial survival.
19. Caldera subsidence after reservoir withdrawal without one catastrophic eruption.
20. Volcanic field has clustered eruptions and incomplete preservation.
21. Cryovolcanic brine/ice-grain extrusion on an ocean world.
22. Hydrothermal products traverse stratified ocean/ice shell with incomplete plume delivery.
23. Small-body volatile jet with ballistic particle fallback.
24. Old lava flow is remobilized by impact or tectonic disruption.
25. Sample mineralogy/isotopes revise inferred source of ancient province.
26. Active vent changes atmospheric composition but circulation limits global forcing.
27. Two magma batches mix while mass, enthalpy and volatiles remain balanced.
28. Reservoir crystallizes and becomes mechanically rigid without eruption.

## 37. Dependencies and implementation order

1. Establish body-specific environment and unit/coordinate/time contracts.
2. Reuse mineral physics, petrology and geochemistry for phases, composition, redox and volatile inventory.
3. Define immutable magma-batch identity and component/energy ledgers.
4. Add low-cost melt generation and connectivity estimates.
5. Add reservoir recharge, crystallization and thermal evolution.
6. Add intrusion events and host-rock stress/fracture handoff.
7. Add volatile solubility, exsolution and reduced degassing.
8. Add eruption source events and deterministic scheduling.
9. Add basic effusive emplacement with volume conservation.
10. Add cooling, crust formation and persistent deposits.
11. Add gas emission and atmospheric coupling.
12. Add hydrothermal and external-water/ice coupling.
13. Add tephra/plume models for selected regimes.
14. Add observation operators, change detection and uncertainty.
15. Add ecology, hydrology, hazards and long-term landscape feedback.
16. Only then consider specialist high-fidelity solvers and 3-D coupling.

## 38. Open research questions

- How should a planetary model infer melt connectivity from unresolved grain-scale geometry?
- Which reduced rheology closures remain valid across changing crystal/bubble fractions?
- How should volatile solubility/redox be represented for compositions unlike terrestrial basalts?
- What minimum reservoir state preserves recharge, mixing and eruption variability?
- How should dike propagation couple to tectonic stress without a global fracture solver?
- Which eruption-source observables constrain mass eruption rate under uncertain plume geometry?
- How should low-gravity plume models transition to ballistic transport?
- How can lava routing preserve volume/thermal evolution on changing spherical terrain?
- What phase/chemistry detail is necessary for cryovolcanic extrusion?
- How do ocean stratification and ice permeability constrain hydrothermal delivery to plumes?
- How can inter-mission radar be normalized for look-angle and instrument differences?
- Which volcanic climate effects are robustly modeled with reduced aerosol chemistry?
- How should ecological recovery depend on refugia/recolonization rather than one disturbance score?
- What provenance is needed to reconstruct volcanic provinces over deep time?

## 39. Research findings and Seedrift-specific recommendation

The literature supports a hierarchical, body-specific volcanic model rather than a universal eruption simulator. Venus demonstrates that active-volcanism claims can remain contested when repeat radar observations differ in viewing geometry. Io demonstrates that intense tidal heating does not require a shallow global magma ocean and that lateral melt/rheology feedbacks can alter heating patterns. Mars and lunar studies show that gravity, atmospheric pressure and volatile species can change explosive behavior and magma ascent. Lava tubes illustrate how volcanic products create persistent subsurface structures whose skylights later become observable.

For Seedrift, the valuable near-term foundation is not a visually elaborate eruption. It is causal credibility: finite magma batches, explicit reservoirs/intrusions, conserved component/energy ledgers, body-specific volatile/rheology profiles, persistent deposits, and separation of observation from inference. A compact deterministic regional system can produce meaningful geological history without pretending to solve full multiphase CFD.

## 40. Current runtime status and scope boundary

This document is research and architecture guidance. It does not assert that Seedrift currently implements magma reservoirs, dike/sill mechanics, phase-equilibrium solvers, volatile solubility, bubble nucleation, conduit ascent, eruption forecasting, lava-flow thermodynamics, tephra transport, plume chemistry or hydrothermal coupling as a complete system.

The project has related planetary geology, tectonic signals, atmosphere, hydrology, material profiles and event-driven simulation foundations described elsewhere in the master plan. Those foundations are not equivalent to a physically complete volcanology engine. Future implementation requires separate inspection, focused design, explicit approval and appropriate validation.

## Selected references

1. Filiberto et al. (2025), “Assessing the evidence for active volcanism on Venus: current limitations and prospects for future investigations,” *Geochemistry*. https://doi.org/10.1016/j.chemer.2025.126316
2. “Challenges to detecting present-day volcanism on Venus,” *Nature Astronomy* (2026). https://doi.org/10.1038/s41550-026-02832-7
3. NASA/JPL (2024), “Ongoing Venus Volcanic Activity Discovered With NASA’s Magellan Data.” https://www.nasa.gov/science-research/planetary-science/ongoing-venus-volcanic-activity-discovered-with-nasas-magellan-data/
4. Park et al. (2025), “Io’s tidal response precludes a shallow magma ocean,” *Nature*. https://doi.org/10.1038/s41586-024-08442-5
5. Veenstra et al. (2025), “Lateral melt variations induce shift in Io’s peak tidal heating,” *Nature Communications*. https://doi.org/10.1038/s41467-025-62059-4
6. “Inferring Io's Internal Properties by Combining Gravity Measurements and Volcanic Activity” (2026), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2026JE009885
7. “Precipitation induced by explosive volcanism on Mars and its implications for unexpected equatorial ice,” *Nature Communications* (2025). https://www.nature.com/articles/s41467-025-63518-8
8. “Long-Term Radiogenic Heating by Abortively Erupted Basalts Triggers 120 Ma Lunar Volcanism,” *Geophysical Research Letters* (2025). https://doi.org/10.1029/2024GL114438
9. “Long-Lasting Volcanism of the Moon Aided by the Switch in Dominant Mechanisms of Magma Ascent,” *Geophysical Research Letters* (2025). https://doi.org/10.1029/2025GL115215
10. “Water Controls on Explosive Volcanism With Implications for Crustal Magma Chambers on the Moon” (2026), *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2025JE009318
11. Carrer et al. (2026), “Radar-based observation of a lava tube on Venus,” *Nature Communications*. https://www.nature.com/articles/s41467-026-68643-6
12. “Surface Change Detection on Venus: An Inter-Mission Comparison Framework Between Magellan and Future Radar Images” (2026). https://doi.org/10.1029/2026JE009994

---
**Status:** Completed research document. Proposed architecture only. No runtime code changed; no tests, audits, benchmarks or gameplay validation performed.
