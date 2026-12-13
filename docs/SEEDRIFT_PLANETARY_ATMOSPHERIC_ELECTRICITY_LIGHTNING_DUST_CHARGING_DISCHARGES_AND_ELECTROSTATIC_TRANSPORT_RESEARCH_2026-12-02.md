# Seedrift Research: Planetary Atmospheric Electricity, Lightning, Dust Charging, Electrical Discharges and Electrostatic Transport

**Date:** 2026-12-02  
**Repository:** RamProjector/SRGG  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** Research and proposed architecture only. No runtime implementation.

## Executive synthesis

Atmospheric electricity is a coupled charge-generation, separation, transport, dissipation and electromagnetic-radiation problem. It spans fair-weather conduction, cloud electrification, lightning, corona and point discharge, triboelectric dust charging, volcanic plume electrification, charged aerosol transport, ion chemistry, plasma channels, and coupling to the ionosphere and magnetosphere. It is not adequately represented by a binary “lightning enabled” weather flag.

A planetary atmosphere's electrical behavior depends on gas composition, pressure, temperature, density, humidity or condensable abundance, ionization sources, electron attachment, ion mobility, aerosol loading, particle collisions, conductivity, geometry, gravity and external particle/radiation environment. The same charge-separation mechanism can produce different outcomes under different pressure and composition. Electrical breakdown is not characterized by one universal electric-field threshold: the Paschen relation depends on gas composition and the product of pressure and gap distance, while nonuniform fields, particle surfaces, attachment, electron runaway and local geometry complicate the threshold.

A major observational update is the in-situ detection of 55 triboelectric discharge events during two Martian years using Perseverance's SuperCam microphone and associated environmental context. Events were commonly associated with dust devils and dust-storm convective fronts. This is evidence of electrical discharges in the near-surface Martian environment; it is not evidence that Mars has Earth-like cloud-to-ground thunderstorm lightning. Modeling of the MY 34 global dust storm separately indicates geographically and seasonally structured discharge-favorable layers, but a modeled favorable condition is not itself an observed discharge. <Cite refs={["turn491379search0","turn491379search3","turn491379search2"]}/>

The recommended Seedrift approach is a conservative, event-driven electrical subsystem coupled to atmospheric dynamics, dust/aerosol microphysics, plasma chemistry, volcanology, radiation and observation. It should track particle charge distributions, ion/electron populations, conductivity, electric fields and potentials, current paths, discharge energy and chemical products as distinct state. A discharge event should carry source mechanism, location, altitude, duration, waveform, energy partition, uncertainty and sensor evidence. Runtime can use bounded reduced-order charge-separation and breakdown models; detailed kinetic plasma and streamer simulations should remain specialist/offline.

This research does not claim that the current Seedrift runtime implements atmospheric electricity, lightning, dust charging, plasma discharge, global electrical circuits or discharge chemistry.

## 1. Scope and system boundaries

Atmospheric electricity includes:
- charge generation through particle collisions, fragmentation, freezing, melting and phase transitions;
- charge separation by gravity, turbulence, convection, differential settling and electric forces;
- ionization by radiation, cosmic rays, energetic particles, radioactive sources and discharges;
- conduction through ions and electrons;
- dielectric polarization and surface charging;
- corona, streamer, leader and spark-like breakdown;
- lightning and other impulsive discharges;
- electrostatic transport and deposition of charged particles;
- electromagnetic emissions and wave propagation;
- chemical changes caused by energetic electrons, ions, radicals and plasma;
- coupling to planetary surfaces, oceans, ice, volcanoes and near-space plasma.

The model boundary must include atmosphere, cloud/aerosol populations, surface boundary conditions and ionosphere where relevant. The magnetosphere is an external driver/boundary unless the model explicitly includes electrodynamic coupling.

## 2. Electrical state variables and units

Represent charge density, electric field, electric potential, current density, conductivity, permittivity, ion/electron number density, mobility, particle charge distribution and energy deposition explicitly. Use consistent SI units internally. Charge density is not equivalent to electric field; electric field is not equivalent to potential; current density is not equivalent to total current.

For a region, store geometry and reference frame with field values. A scalar field magnitude loses polarity and direction; vector fields are required for force, drift and current calculations. Preserve uncertainty and temporal sampling for rapidly varying discharge signals.

## 3. Charge conservation and continuity

Charge conservation is governed by a continuity relation: local charge changes through current divergence and explicit source/sink terms. Chemical ionization/recombination, particle charging, boundary currents and discharge transfer must be represented without creating net charge from nowhere. Charge separation redistributes positive and negative charge; it does not create net charge.

Numerical updates should track charge in gas ions/electrons, charged aerosols, surfaces and conducting boundaries. Any charge-neutrality approximation must declare its scale and validity. Discharge channels redistribute charge and dissipate field energy; they should not erase charge inventories silently.

## 4. Electric fields, potentials and electrostatic forces

Electric fields arise from charge distributions and boundary potentials. Potential differences drive currents; electric fields exert forces on charged particles and influence ion/electron motion. In heterogeneous media, dielectric contrasts and conductive surfaces change field geometry.

A regional Seedrift approximation may use local field/potential states and bounded geometry-aware coupling rather than solving full planetary Poisson equations every frame. Avoid treating a field magnitude threshold as a complete discharge model.

## 5. Atmospheric electrical conductivity

Conductivity depends on charge-carrier abundance, mobility, pressure, temperature, composition, attachment and loss processes. Small ions may attach to aerosols and cloud droplets, reducing free-ion conductivity. Cosmic rays and energetic particle precipitation can alter ion production with altitude and latitude.

Earth's global electric circuit illustrates the coupling of thunderstorm generators, conducting ionosphere and surface, and fair-weather return currents. Its numerical values are Earth-specific and must not be copied to other planets. <Cite refs={["turn754883search0","turn754883search2","turn754883search5"]}/>

## 6. Ionization sources and charge-carrier populations

Ionization sources include solar UV/X-rays, cosmic rays, solar energetic particles, magnetospheric precipitation, radioactive decay, impact vapor, lightning and triboelectric discharges. Each source has a spectrum, spatial distribution and altitude-dependent energy deposition.

Track positive and negative small ions, electrons, molecular/cluster ions and charged aerosol carriers when their lifetimes and transport matter. Do not convert a radiation dose directly into an arbitrary conductivity scalar without an ion production and loss model.

## 7. Ion attachment, recombination and aerosol scavenging

Positive and negative ions recombine; electrons attach to electronegative molecules; ions attach to aerosol particles; charged particles coagulate or deposit. These processes change carrier number and mobility and therefore conductivity. Aerosols can reduce free-ion conductivity while increasing the amount of charge stored on large, slow-moving particles.

Aerosol charging and atmospheric conductivity must share the same ion inventory to avoid counting ions both as free carriers and particle-bound charge.

## 8. Triboelectric charging fundamentals

Triboelectric charging occurs when dissimilar materials contact and separate, transferring charge through mechanisms that can include electron transfer, ion transfer and material transfer. The sign and magnitude depend on material composition, surface state, humidity, contact history, particle size and collision conditions. A universal triboelectric series is not a complete predictive law for natural granular mixtures.

For Seedrift, use material-pair distributions and calibrated/assumed charging parameterizations with uncertainty. Do not assign one fixed charge sign to all dust grains of a mineral type.

## 9. Granular collision charging and charge separation

Repeated grain collisions can create charge distributions. Differences in size, composition, contact mechanics and collision history may produce size-dependent or sign-dependent charging. In convective dust structures, smaller particles may be lofted while larger grains remain lower, separating charge vertically.

The resulting field depends on particle number, charge per particle, vertical segregation, cloud geometry, atmospheric conductivity and leakage. Dust mass loading alone is insufficient to infer electric field.

## 10. Saltation, dust devils and dust storms

Saltating grains collide with the surface and other grains; dust devils and storms lift particles into vertically structured flows. Dust charging is influenced by collision frequency, particle size sorting, turbulent transport and electrical relaxation. Mars is especially relevant because its thin CO2 atmosphere and frequent aeolian activity create conditions distinct from terrestrial dust storms.

Perseverance observations report 55 discharge events across two Martian years, often associated with dust devils and convective fronts in dust storms. The microphone's acoustic signatures and contextual measurements provide a multi-sensor evidence chain. <Cite refs={["turn491379search0","turn491379search3"]}/>

## 11. Electrical feedback on dust transport

Charged particles experience electrostatic forces in addition to gravity, drag, cohesion and turbulent forces. Electric forces can alter particle trajectories, aggregation, deposition and surface interactions when field and charge are sufficiently large. Feedback may change dust lifting thresholds and spatial transport.

Do not assume electrical forces dominate ordinary dust motion. Compute or parameterize the ratio of electric to gravitational, drag and cohesive forces, with body-specific validity.

## 12. Electrical breakdown and Paschen behavior

Gas breakdown depends on pressure, gap length, gas composition, electron energy distribution, attachment/ionization coefficients and electrode or particle geometry. Paschen-type curves describe idealized breakdown voltage as a function of pressure-gap product under defined conditions. Natural atmospheres contain nonuniform fields, particles, turbulence and complex chemistry that violate simple parallel-plate assumptions.

A model should compute a local breakdown margin using a gas-specific parameterization and geometry, not a universal threshold copied from Earth. Mars experiments and models show composition and pressure dependence; published laboratory values vary with gas mixture and test setup. <Cite refs={["turn491379search4","turn491379search10"]}/>

## 13. Corona, point discharge and surface leakage

Before a large spark, strong local fields can produce corona or point discharge around sharp objects, particles and surface features. Corona transfers charge and produces ions, ozone-like or other reactive products depending on atmospheric composition. Surface leakage and conductive dust/ice layers may dissipate charge without a visible flash.

Represent corona, surface leakage and full breakdown as different regimes. A discharge system should not require a macroscopic lightning channel for all electrical energy release.

## 14. Streamers, leaders and discharge channels

Electrical breakdown may develop through avalanches, streamers and leader-like channels depending on gas density, field geometry and discharge scale. Streamers are ionization fronts; leaders are conductive channels whose propagation depends on heating and field enhancement. Terrestrial lightning is one complex large-scale outcome, not a universal template.

Runtime should use a reduced channel-growth/event model. Detailed plasma chemistry, electron kinetics, radiative transfer and channel hydrodynamics are specialist-tier problems.

## 15. Lightning classes and discharge morphology

Distinguish intracloud, cloud-to-ground, cloud-to-cloud, upward, volcanic plume, dust-associated and other atmospheric discharges. The discharge's geometry and current path affect electromagnetic radiation, acoustic signature, chemical products and hazard footprint.

Do not infer cloud-to-ground lightning from an electromagnetic pulse alone. Event classification should be probabilistic and based on multiple independent observations.

## 16. Thunderstorm charge separation

Terrestrial thunderstorm electrification involves interactions among ice crystals, graupel, supercooled droplets, collisions, updrafts and precipitation. Charge polarity and vertical structure depend on temperature, liquid water content, ice growth regime and storm dynamics. Non-inductive charging is important in many Earth storms but is not a universal planetary law.

For non-Earth atmospheres, cloud condensate phases, particle materials and collision physics may differ. A thunderstorm scheme should only activate when the relevant phases and conditions exist.

## 17. Cloud electrification and aerosol coupling

Cloud droplets, ice crystals, dust, ash and other particles may acquire charge through collisions, ion attachment, freezing, fragmentation and contact electrification. Charged cloud particles can alter collection efficiencies and precipitation processes. Aerosols also influence conductivity by scavenging small ions.

Electrical and cloud microphysics should exchange number, mass, charge and phase information explicitly. Avoid double counting charge transfer during collision and phase transition.

## 18. Volcanic plume electrification

Volcanic plumes can charge through ash fragmentation, particle collisions, ice formation, magma-water interaction and plume turbulence. Electrical discharges in ash plumes can produce distinctive radio, optical and acoustic signatures. Charge generation varies with eruption style, grain-size distribution, water content and plume dynamics.

A volcanic discharge must be causally tied to ash/ice particle flux and eruption plume state, not emitted as a decorative effect whenever an eruption starts.

## 19. Ice, snow and cryovolcanic electrification

Ice particles charge during collisions, freezing, melting, sublimation and fracture. On icy worlds, water ice, ammonia hydrates, salts, hydrocarbons and other phases may have different electrical properties. Cryovolcanic plumes can contain ice grains, salts and vapor, creating particle charging and separation pathways unlike silicate ash.

Do not assume terrestrial ice-graupel charging coefficients apply to cryogenic exotic phases.

## 20. Planetary atmospheric regimes

Planetary electrical behavior depends on gravity, gas mixture, pressure-temperature profile, conductivity, aerosols, condensates and external ionization. A planet profile must select valid physical mechanisms and parameter ranges rather than simply scaling Earth storm intensity.

Regimes include dense CO2 atmospheres, thin dusty CO2 atmospheres, hydrogen-helium giant planets, nitrogen-methane atmospheres, sulfuric-acid cloud decks, cryogenic exospheres and transient impact/vapor atmospheres.

## 21. Mars: triboelectric discharge and dust electrification

Mars is the first non-Earth body with direct in-situ evidence in this research corpus for dust-associated triboelectric discharge. The Perseverance SuperCam microphone detected 55 candidate discharge events across two Martian years, typically linked to dust devils and convective fronts. The events imply fields reaching the near-surface breakdown regime under local conditions. <Cite refs={["turn491379search0","turn491379search3"]}/>

A 2026 modeling study of the MY 34 global dust storm finds that discharge-favorable conditions were geographically concentrated and changed vertically and seasonally. It distinguishes modeled electric-field and conductivity structures from actual detected discharges. <Cite refs={["turn491379search2"]}/>

A separate 2026 experimental study investigates electromagnetic phenomena in simulated Martian dust environments, supporting the relevance of grain charging while not substituting for in-situ event detection. <Cite refs={["turn491379search7"]}/>

## 22. Mars electrical chemistry and oxidant production

Energetic electrons and plasma discharges can dissociate CO2 and H2O and generate radicals and reactive species. Laboratory work under simulated Martian conditions has reported discharge-generated radicals and conversion of chloride to oxychlorine species, including chlorate/perchlorate pathways. The environmental importance and global production rates remain uncertain and should not be inferred directly from laboratory yield per event. <Cite refs={["turn491379search10","turn491379search8","turn491379search11"]}/>

Couple discharge chemistry to atmospheric composition, local mineralogy, humidity, pressure and energy deposition. Preserve alternative chemical pathways and uncertain yields.

## 23. Venus: atmospheric electricity and observational ambiguity

Venus has decades of conflicting claims and non-detections involving optical flashes, radio emissions and plasma waves. A critical review argues that some electrical activity is supported by parts of the evidence, especially VLF signals reported by Venera landers, while optical activity does not resemble terrestrial levels and the interpretation remains uncertain. <Cite refs={["turn754883search1","turn754883search12"]}/>

A separate analysis warns that meteors may masquerade as optical lightning detections. <Cite refs={["turn754883search6","turn754883search10"]}/>

Seedrift should represent Venus atmospheric electrical activity as an uncertain hypothesis distribution, not a confirmed Earth-like lightning climatology.

## 24. Jupiter and Saturn: giant-planet lightning

Lightning has been detected on Jupiter and Saturn through radio, optical and energetic signatures. Deep water clouds, ammonia-water mixtures, vigorous convection and high-pressure cloud layers are relevant to giant-planet charge separation. Lightning observations provide constraints on storm depth and atmospheric dynamics, but detection geometry and instrument sensitivity affect inferred flash rates.

Giant-planet discharge models require high-pressure thermodynamics, deep convection and composition-specific cloud microphysics. Terrestrial cloud-to-ground pathways are not appropriate assumptions.

## 25. Titan and hydrocarbon atmospheres

Titan's nitrogen-methane atmosphere, organic haze and methane clouds provide a different set of charge carriers and condensates. Haze particles may acquire charge through ion attachment and particle collisions; methane cloud electrification remains a question for mission observations and laboratory analogues. Do not assume Titan has terrestrial lightning simply because it has clouds and storms.

Potential electrostatic effects on organic aerosol aggregation, deposition and surface chemistry should be treated as testable hypotheses.

## 26. Icy moons, ocean worlds and plumes

Enceladus and other icy bodies host plume and exosphere environments with ice grains, salts, vapor and energetic particle interactions. Charging may arise through plasma collection, photoemission, triboelectric grain collisions and plume expansion. Grain charge affects trajectories and instrument collection efficiency.

Separate atmospheric storm electrification from plasma charging of individual grains in a tenuous exosphere. A charged ice grain in a plasma is not evidence of a lightning event.

## 27. Exoplanets and brown dwarfs

Exoplanet electrical activity may depend on deep convection, condensate clouds, mineral clouds, silicate/iron rain, alkali chemistry, atmospheric pressure, magnetic environment and stellar particle input. Brown dwarfs can host vigorous weather and cloud decks but require different thermodynamic regimes.

Lightning climatology should be inferred probabilistically from atmospheric archetypes and observability, not treated as a guaranteed property of every convective atmosphere.

## 28. Global electric circuits and boundary coupling

Earth's global electric circuit links thunderstorm generators, the conducting ionosphere and surface through fair-weather atmospheric conduction. Aerosols, clouds, cosmic rays and ionospheric conditions influence circuit resistance and current. <Cite refs={["turn754883search0","turn754883search2","turn754883search3"]}/>

Other planets may have local or global electrical circuits with different boundary conductivities and plasma environments. Seedrift should model a global circuit only when the planet's boundary conditions and current closure are specified.

## 29. Ionospheric and magnetospheric coupling

Atmospheric discharges can launch electromagnetic waves that propagate through the atmosphere, ionosphere and magnetosphere. Conductivity gradients, magnetic-field geometry, plasma density and frequency determine propagation and attenuation. Conversely, energetic particle precipitation and ionospheric currents can alter lower-atmosphere ionization and conductivity.

Use explicit current/energy boundary fluxes and avoid assuming Earth's magnetic topology or ionosphere.

## 30. Schumann resonances and planetary waveguides

The surface-ionosphere cavity can support extremely low-frequency electromagnetic resonances. Resonance frequency and quality factor depend on planetary radius, conductivity, cavity height and atmospheric losses. Dust, clouds and ionization may alter propagation and damping.

Do not use Earth resonance frequencies as a fixed planetary constant. Treat them as emergent from geometry and material properties.

## 31. Lightning and atmospheric chemical synthesis

Discharges generate high-energy electrons, ions, radicals and locally hot plasma. These can drive nitrogen fixation, carbon chemistry, oxidant production and non-equilibrium reactions. Products depend on atmospheric composition, water availability, discharge energy, quenching, mineral surfaces and subsequent transport.

Experiments simulating early-Earth lightning-induced electrochemistry show that plasma can drive reactions across gas-liquid-solid interfaces and produce nitrogen- and carbon-bearing feedstocks. These results support plausible pathways, not proof that lightning alone caused abiogenesis. <Cite refs={["turn491379search12","turn491379search13"]}/>

## 32. Discharge energy partition and thermal effects

Discharge energy partitions into gas heating, ionization, excitation, dissociation, radiation, acoustic waves, electromagnetic emissions, electrode/surface heating and chemical products. The partition depends on waveform, current, channel geometry and atmospheric state.

A model should not convert all discharge energy into heat or all into chemical work. Use bounded parameterizations with energy closure and uncertainty.

## 33. Acoustic and electromagnetic signatures

Discharges can produce impulsive acoustic waves, radio-frequency emissions, optical/UV emission, local magnetic perturbations and chemical changes. Signal propagation depends on atmospheric density, temperature, wind, ionospheric state and instrument geometry.

Perseverance's Mars detections illustrate the value of acoustic evidence combined with environmental context. A microphone event alone still requires discrimination from mechanical impacts, wind and instrument artifacts. <Cite refs={["turn491379search0","turn491379search3"]}/>

## 34. Observation, detection and inference

Observation channels include electric-field mills, Langmuir probes, plasma-wave instruments, magnetometers, radio receivers, optical/UV cameras, microphones, particle counters, dust sensors and chemical analyzers. Each measures a different quantity and has its own sensitivity, bandwidth, saturation and false-positive modes.

Keep raw measurement, calibrated signal, event detection, event classification and inferred discharge source as separate records. A non-detection constrains only the instrument's observable domain and sampling window.

## 35. Mission and instrument design

Electrical sensors require careful grounding, shielding, contamination control, calibration and electromagnetic compatibility. A lander or rover can itself charge through wheel contact, dust deposition, triboelectric materials and dielectric surfaces. Sensor deployment geometry can perturb the local field.

Instrument models should include self-noise, platform charging, antenna response, sampling bandwidth and clock synchronization. A rover's electrical signature must not be mistaken for a natural atmospheric event.

## 36. Hazard and operational implications

Discharges may pose risks to electronics, sensors, exposed conductors, surface operations, airborne vehicles and human exploration systems. Risk depends on discharge rate, current, voltage, energy, coupling path, shielding, atmospheric conductivity and mission design. Dust adhesion and electrostatic deposition can be operational hazards even without lightning.

Do not infer mission hazard directly from flash count. Estimate exposure, coupling and consequence with uncertainty.

## 37. Numerical and physical model hierarchy

Candidate approaches:
- electrostatic Poisson solvers and charge continuity;
- reduced-order particle charge distributions;
- ionization/recombination/conductivity chemistry;
- triboelectric collision parameterizations;
- Paschen-like breakdown margins with composition/pressure context;
- stochastic discharge event models;
- streamer/leader channel solvers;
- plasma kinetic and particle-in-cell models;
- electromagnetic wave propagation;
- atmospheric chemistry and energy-deposition coupling;
- ensemble inversion and observation operators.

Use high-fidelity kinetic/plasma methods offline or in localized specialist simulations. Runtime should prioritize bounded, conservative and deterministic approximations.

## 38. Proposed Seedrift architecture

Logical ownership:
- charge-carrier registry and inventories;
- particle charging and collision model;
- atmospheric conductivity state;
- electric field and potential approximation;
- breakdown and discharge event service;
- discharge energy partition and chemistry bridge;
- aerosol electrostatic force bridge;
- electromagnetic/acoustic observation operators;
- planetary electrical boundary and circuit model;
- provenance, uncertainty and event catalogues.

The system should integrate with existing atmosphere, dust/aerosol, electromagnetism, volcanology, geochemistry and observation domains through explicit interfaces.

## 39. Proposed logical services

Proposals only; not verified current runtime components:
1. AtmosphericChargeCarrierRegistry
2. ChargeConservationLedger
3. IonizationSourceService
4. IonAttachmentRecombinationService
5. AtmosphericConductivityService
6. ElectricPotentialFieldService
7. ElectrostaticBoundaryConditionService
8. TriboelectricMaterialPairRegistry
9. GranularCollisionChargingService
10. DustChargeDistributionService
11. SaltationElectrificationService
12. DustDevilChargeSeparationService
13. DustStormElectrodynamicsService
14. ElectrostaticParticleForceService
15. ParticleChargeRelaxationService
16. GasBreakdownThresholdService
17. PaschenParameterizationService
18. CoronaPointDischargeService
19. StreamerInitiationService
20. LeaderChannelGrowthService
21. LightningEventService
22. CloudChargeSeparationService
23. IceParticleElectrificationService
24. VolcanicPlumeElectrificationService
25. CryogenicPlumeChargingService
26. DischargeEnergyPartitionService
27. DischargePlasmaChemistryBridge
28. AtmosphericRadicalProductionService
29. OxychlorineFormationResearchModel
30. ElectromagneticPulseSourceService
31. DischargeAcousticSourceService
32. AtmosphericWavePropagationBridge
33. GlobalElectricCircuitService
34. IonosphericCurrentCouplingService
35. MagnetosphericParticleInputBridge
36. SchumannResonanceModel
37. PlanetaryElectricalRegimeProfile
38. ElectricalObservationOperator
39. DischargeDetectionAndClassificationService
40. InstrumentSelfChargingModel
41. ElectricalHazardAssessmentService
42. AtmosphericElectricityScheduler
43. ElectricalEventProvenanceService
44. ElectricalUncertaintyService
45. ElectricalConservationAuditService

## 40. Data contracts

**ChargeCarrierState:** body, region, altitude, species, sign, number density, mobility, temperature, source, loss and uncertainty.

**ChargedParticlePopulation:** material, size distribution, number, mass, charge distribution, collision history, humidity/phase state, position and provenance.

**ElectricalFieldState:** vector field, potential, charge density, conductivity, permittivity, boundary conditions, timestamp and validity domain.

**ChargingTransfer:** collision pair, pre/post charge distributions, material pair, contact conditions, transferred charge, uncertainty and source event.

**BreakdownMargin:** gas mixture, pressure, temperature, gap geometry, local field, effective threshold, model identifier, validity range and uncertainty.

**DischargeEvent:** event ID, type, source mechanism, location/altitude, start/end, channel geometry, current/voltage/waveform estimate, energy partition, chemical products, confidence and evidence references.

**ElectricalFlux:** source/destination reservoir, charge/current, energy, carrier species, boundary orientation and provenance.

**ElectricalObservation:** instrument, raw/calibrated waveform, bandwidth, geometry, noise model, detection threshold, calibration and event association.

## 41. Conservation and coupling ledgers

Track:
- net charge and charge redistribution among ions, electrons, aerosols and surfaces;
- particle number, mass and charge under collision/coagulation;
- current continuity and boundary currents;
- electric-field energy and discharge energy partition;
- ionization energy and chemical product energy;
- atmospheric gas/aerosol species changes caused by discharge chemistry;
- electromagnetic and acoustic energy emitted or absorbed;
- charge carried by deposited or escaping particles.

Triboelectric transfer redistributes charge between colliding materials. Ion attachment transfers a carrier to a particle. Recombination removes a positive/negative pair. Discharge transfers charge along a conductive path and dissipates stored field energy. These are distinct operations.

## 42. Safeguards and failure modes

1. Do not represent atmospheric electricity as a binary lightning toggle.
2. Conserve net charge across all reservoirs and boundaries.
3. Keep charge density, field, potential, current and conductivity distinct.
4. Preserve field direction and polarity where forces or current depend on them.
5. Track carrier number and mobility when computing conductivity.
6. Include ion attachment to aerosols and cloud droplets where relevant.
7. Do not equate radiation dose directly with conductivity.
8. Preserve ionization source spectra and altitude dependence.
9. Use material-pair context for triboelectric charging.
10. Do not assume one universal triboelectric series predicts natural dust charging.
11. Track charge distributions, not only mean particle charge.
12. Couple charge separation to particle size sorting and transport.
13. Do not infer electric field from dust mass alone.
14. Include electrical relaxation and leakage.
15. Keep electrostatic forces subordinate to other forces unless ratios support them.
16. Make breakdown thresholds depend on gas, pressure, temperature and geometry.
17. Do not use one Earth-derived field threshold on all planets.
18. Distinguish corona, streamer, leader and spark regimes.
19. Do not label every discharge as cloud-to-ground lightning.
20. Separate observed events from modeled breakdown-favorable conditions.
21. Treat Mars dust-associated discharge as distinct from terrestrial thunderstorm lightning.
22. Preserve uncertainty in Venus lightning claims.
23. Do not treat meteors or instrument artifacts as confirmed lightning.
24. Do not infer Titan lightning solely from methane clouds.
25. Use high-pressure cloud physics for giant planets.
26. Do not transfer terrestrial ice charging coefficients to exotic cryogenic phases without evidence.
27. Couple volcanic electrification to ash/ice and plume state.
28. Track particle charge transfer during collisions exactly once.
29. Preserve particle mass and charge during coagulation.
30. Keep surface charging and atmospheric charging distinct but coupled.
31. Conserve energy across heating, ionization, chemistry, radiation, sound and EM emission.
32. Do not convert all discharge energy to heat.
33. Bound plasma chemistry and expose uncertain product yields.
34. Keep oxychlorine formation as a chemistry hypothesis with environmental context.
35. Separate ion chemistry from neutral photochemistry.
36. Preserve discharge waveform and instrument bandwidth.
37. Do not infer flash energy from acoustic amplitude alone.
38. Model sensor self-charging and platform interference.
39. Keep raw observations, detections, classifications and physical truth separate.
40. Interpret non-detection relative to sensitivity and coverage.
41. Couple global circuits only with explicit boundary conditions.
42. Do not assume Earth's ionospheric potential or current applies to other planets.
43. Couple magnetospheric precipitation through energy-resolved particle fluxes.
44. Keep all runtime charge/discharge work bounded and deterministic.
45. Preserve model versions, provenance, uncertainty and validity domains.

## 43. Integrated scenarios

1. Dust grains collide and develop a size-dependent charge distribution.
2. A dust devil lofts smaller charged particles, producing vertical charge separation.
3. A dust storm modifies conductivity through aerosol attachment of ions.
4. Charge accumulation approaches a composition-specific breakdown margin.
5. A local discharge produces acoustic and electromagnetic impulses.
6. Perseverance-like sensors detect an event amid wind and mechanical noise.
7. A modeled global dust storm produces geographically variable discharge-favorable layers without asserting every region discharges.
8. Electrostatic forces modify a small fraction of dust trajectories under high-field conditions.
9. Charged dust deposits preferentially on a rover surface.
10. Rover wheel motion creates instrument/platform charging that must be separated from ambient events.
11. A volcanic ash plume charges through fragmentation and collisions.
12. Ice-bearing eruption plume particles create a second charging pathway.
13. A terrestrial-like storm separates charge among ice crystals and graupel.
14. A non-Earth cloud uses alternative condensate phases and different charging coefficients.
15. A Venus atmospheric wave burst is classified with competing lightning and non-lightning hypotheses.
16. A Venus optical flash candidate is tested against meteor contamination.
17. A Jupiter storm produces radio signatures associated with deep convective discharge.
18. A Saturn storm's optical/radio observations constrain event depth and occurrence.
19. Titan haze particles acquire charge through ion attachment and alter aggregation.
20. An icy-moon plume grain is charged by plasma collection without any lightning event.
21. Cosmic-ray ionization increases conductivity and changes charge relaxation time.
22. Aerosol loading reduces small-ion conductivity while increasing particle-bound charge.
23. A discharge creates reactive radicals and changes local gas chemistry.
24. Plasma chemistry transforms chloride-bearing surface material into oxychlorine products under bounded conditions.
25. A discharge partitions energy among heat, radiation, chemistry, sound and EM emission.
26. A discharge launches a wave that propagates through the ionosphere with frequency-dependent attenuation.
27. A global electric circuit links localized generators to remote return currents.
28. Magnetospheric particle precipitation changes upper-atmosphere ionization.
29. A Schumann-like resonance shifts with planetary cavity conductivity and geometry.
30. A sensor non-detection constrains only the time/frequency/geometry domain it sampled.
31. Two sensors disagree because of different bandwidths and viewing geometry.
32. A discharge hazard assessment combines event rate, energy, coupling path and equipment exposure.
33. An exoplanet cloud model predicts plausible electrification but reports broad uncertainty.
34. A reduced runtime model preserves charge and energy while a detailed plasma solver runs offline.

## 44. Implementation order and resource tiers

**Tier 0 — contracts and conservation:** charge carriers, particle charge, charge ledger, units, event provenance and deterministic scheduling.

**Tier 1 — conductivity and dust charging:** ion production/loss, aerosol attachment, material-pair charging and bounded particle charge distributions.

**Tier 2 — electrostatic transport:** local field approximation, particle forces, charge relaxation and surface exchange.

**Tier 3 — discharge events:** composition-dependent breakdown margin, stochastic/reduced event initiation, energy partition and observation signatures.

**Tier 4 — chemistry and coupling:** plasma radical production, aerosol/soil geochemistry, volcanic plume coupling, electromagnetic/acoustic source integration.

**Tier 5 — planetary specialization:** Mars dust discharges, Venus uncertain electrical activity, giant-planet storm discharges, Titan aerosol charging and cryogenic plume grain charging.

**Tier 6 — specialist/offline:** kinetic plasma, particle-in-cell, streamer/leader dynamics, detailed electromagnetic wave propagation and global electrical circuit solvers.

The current Seedrift runtime has simplified regional atmospheric gas, wind, cloud-water and emitter systems. This research recommends integration through those existing owners, not creation of a competing atmosphere or an unbounded per-frame plasma simulation.

## 45. Open research questions

- Which material-specific triboelectric parameterizations are defensible for alien mineral mixtures?
- How should particle charge distributions be compressed while retaining field estimates?
- Which conductivity processes dominate for each atmospheric composition and aerosol regime?
- When is a Paschen-like breakdown model adequate, and when are kinetic effects essential?
- How should electron runaway and nonuniform-field effects be represented at runtime?
- What is the relation between Mars discharge event rates and dust storm intensity?
- How much do discharges alter Martian oxidant and oxychlorine budgets at planetary scale?
- Which Venus observations can distinguish lightning from meteors, plasma waves and instrumental artifacts?
- What cloud microphysics controls charge separation on Jupiter and Saturn?
- Can Titan haze electrostatics materially alter aggregation or deposition?
- How do charged plume grains affect spacecraft sampling and interpretation?
- Which signatures are observable from orbit versus surface instruments?
- What is the minimum sensor suite for reliable multi-modal discharge classification?
- How should electrostatic hazards be translated into mission design constraints?
- Which global electrical circuit approximations are meaningful for non-Earth planets?

## 46. Research synthesis and Seedrift recommendation

Atmospheric electricity is a natural bridge between weather, granular transport, plasma physics, chemistry, geochemistry and planetary observation. Recent Mars observations make dust-associated electrical discharge a concrete planetary process rather than an exclusively speculative one. Yet planetary electrical regimes remain diverse: Venus evidence is contested, giant-planet lightning is observed through different channels, and icy-moon grain charging must not be confused with atmospheric lightning.

Seedrift should implement an explicit causal chain: particle collisions and ionization generate charge; transport separates it; conductivity and leakage determine accumulation; local breakdown produces a discharge; the discharge partitions energy and changes chemistry; fields and waves affect particles and sensors; observations constrain but do not equal physical truth. Charge and energy ledgers should span every stage. Reduced deterministic models should serve runtime while detailed plasma and channel physics remain offline until needed.

## 47. Current runtime status and scope boundary

This document does not claim current Seedrift runtime support for electric-field solving, ion/electron chemistry, atmospheric conductivity, triboelectric charging, lightning, dust discharges, plasma channels, global electric circuits, Schumann resonances or discharge-driven atmospheric chemistry.

Existing atmospheric behavior remains a simplified regional gas/wind/cloud-water model with seeded composition, emitters and hydrology coupling. Existing electromagnetism research is a separate research architecture, not evidence that a complete atmospheric electricity engine exists. No runtime code was changed.

## Selected references

1. “Detection of triboelectric discharges during dust events on Mars” (2025), *Nature*. https://doi.org/10.1038/s41586-025-09736-y
2. “Turbulence-coupled Electrodynamics of the Martian Year 34 Global Dust Storm on Mars” (2026), *The Planetary Science Journal*. https://doi.org/10.3847/PSJ/ae69db
3. Pabari & Roshni (2026), “Electrification in Martian dust devils: Possibility and implications,” *Icarus*. https://doi.org/10.1016/j.icarus.2025.116912
4. Abdelaal et al. (2026), “Electromagnetic phenomena associated with dust particle dynamics in a simulated Martian atmosphere: an experimental study,” *Advances in Space Research*. https://doi.org/10.1016/j.asr.2025.11.009
5. “Forming perchlorates on Mars through plasma chemistry during dust events” (2018), *Earth and Planetary Science Letters*. https://doi.org/10.1016/j.epsl.2018.10.002
6. Delory et al. (2006), “Oxidant enhancement in martian dust devils and storms: storm electric fields and electron dissociative attachment,” *Astrobiology*. https://doi.org/10.1089/ast.2006.6.451
7. Farrell et al. (2016), “Applications of Electrified Dust and Dust Devil Electrodynamics to Martian Atmospheric Electricity,” *Space Science Reviews*. https://doi.org/10.1007/s11214-016-0241-8
8. Lorenz (2018), “Lightning detection on Venus: a critical review,” *Progress in Earth and Planetary Science*. https://doi.org/10.1186/s40645-018-0181-x
9. “Meteors May Masquerade as Lightning in the Atmosphere of Venus” (2023), *JGR: Planets*. https://doi.org/10.1029/2023JE007914
10. “The Global Electric Circuit: Recent Advances and Open Questions” (2025), *Atmosphere*. https://doi.org/10.3390/atmos16030348
11. “Uncertainties in Evaluating Global Electric Circuit Interactions With Atmospheric Clouds and Aerosols” (2022), *Journal of Geophysical Research: Atmospheres*. https://doi.org/10.1029/2021JD035954
12. “Mimicking lightning-induced electrochemistry on the early Earth” (2024), *PNAS*. https://doi.org/10.1073/pnas.2315722121
13. “Formation and redox evolution of Earth’s early atmosphere and hydrosphere” (2026), *Nature Reviews Earth & Environment*. https://doi.org/10.1038/s43017-026-00803-0
14. “Lightning climatology of exoplanets and brown dwarfs guided by Solar system data,” *MNRAS*. https://doi.org/10.1093/mnras/stw1571
15. “The atmospheric global electric circuit: An overview” (2007), *Atmospheric Research*. https://doi.org/10.1016/j.atmosres.2006.05.005

---
**Completion:** Research and proposed architecture documented. No runtime code changed; no tests, audits, benchmarks or gameplay validation performed.
