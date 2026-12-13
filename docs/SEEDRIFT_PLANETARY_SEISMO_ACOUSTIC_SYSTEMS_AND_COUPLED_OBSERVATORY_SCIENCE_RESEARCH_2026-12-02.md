# Planetary Seismo-Acoustic Systems and Coupled Observatory Science
**Research date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Status:** Research and architecture guidance only; no runtime implementation.

## Executive synthesis

A planetary observatory does not measure isolated earthquakes, sound or weather. It samples a coupled mechanical system in which solid ground, porous regolith, atmosphere, ocean, ice, structures and instruments exchange energy. Pressure waves deform surfaces and appear on seismometers; seismic waves radiate acoustic energy into atmospheres and oceans; impacts generate shock, infrasound and ground motion along different paths; ice fracture radiates elastic waves into oceans and excites ocean-bottom motion. These pathways reveal otherwise inaccessible environments, but also create correlated noise and false source interpretations.

Seedrift should model physical wavefields and interface conversion explicitly while treating every sensor as a separate observation operator. Use a tiered architecture: inexpensive regional approximations for broad simulation, with local high-fidelity solvers reserved for scientifically important events and observatories. No single Earth-centric acoustic model fits Mars, Venus, Titan, Europa, Enceladus, the Moon, airless asteroids and ocean-bearing worlds.

Core rule: **one causal event, multiple coupled wavefields, multiple sensor observations, one provenance graph**. Energy transferred between media must be accounted for exactly once. Seismic, acoustic, atmospheric, oceanic, optical and electromagnetic observations may corroborate one another, but none is silently substituted for another.

## 1. Scope and relationship to prior research

This domain extends Seedrift research on seismic noise, ambient-noise interferometry, arrays and rotational sensing, source localization and moment tensors, tomography and full-waveform inversion, heterogeneous/fractured/porous propagation, and source-medium damage. It focuses on cross-medium wave generation, propagation, conversion, observatory response and event reconstruction.

Included: solid elastic and inelastic wavefields; atmospheric acoustic/infrasound; ocean and subsurface-fluid acoustics; ice-shell propagation and ice-ocean transmission; ground-air, ground-water, ice-water and porous-boundary conversion; platform and instrument dynamics; multimodal observations and inference.

Detailed biological communication, active sonar tactics, full atmospheric circulation, full ocean circulation and complete plasma/electromagnetic propagation are outside scope. Those domains may supply environmental state or receive event outputs through explicit interfaces.

## 2. Physical fields are not measurements

Maintain four distinct layers.

1. **Source truth:** impact, rupture, explosion, volcanic gas pulse, ice fracture, fluid eruption or machinery, with location, time history, mechanism and uncertainty.
2. **Propagating fields:** elastic displacement, velocity and stress in solids; pressure and particle velocity in fluids; atmospheric density/pressure/velocity perturbations; optional gravity-wave and thermal perturbations.
3. **Interface and platform response:** transmission, reflection, mode conversion, ground compliance, structural vibration, sensor mounting, cable coupling, lander response and local site effects.
4. **Observations and inference:** digitized channels, calibration, quality flags, detection, association, source inversion and environmental estimation.

A sensor record is not a wavefield. A seismometer can contain ground motion, pressure-induced compliance, wind-driven platform motion, cable motion and instrument self-noise. A microphone can record source radiation, wind turbulence and local reflections. A hydrophone may observe water pressure and structure-borne vibration. Preserve decomposition as model hypotheses rather than pretending it is uniquely known.

## 3. Governing quantities and constitutive assumptions

For fluid acoustics, primary perturbations are pressure, density and particle velocity. Linear acoustics is appropriate when perturbations are small relative to background state and the medium behaves approximately continuously. The model needs local density, compressibility/bulk modulus, sound speed, attenuation and background flow.

For solids, retain displacement, velocity, stress, density, elastic moduli, anisotropy, attenuation and constitutive state. At interfaces, continuity conditions and impedance contrasts determine reflected and transmitted energy; porous or fractured boundaries may require effective compliance and frequency-dependent response.

Do not apply a universal sound speed. Atmospheric sound speed depends on thermodynamic state and composition; effective propagation speed also depends on wind projected along the propagation direction. Ocean sound speed depends on temperature, salinity, pressure/depth and composition. Ice and regolith require material-specific elastic properties, porosity, fractures, temperature and phase state.

## 4. Ground-atmosphere coupling

Atmospheric pressure variations load the surface and cause elastic deformation. Passing acoustic waves can therefore appear on seismometers even when the source did not generate a strong seismic wave. Conversely, ground motion can launch acoustic disturbances into the atmosphere. Coupling depends on acoustic impedance contrast, incidence angle, frequency, surface compliance, porosity, saturation, roughness and local stratigraphy.

Mars InSight is a critical design case. Pressure and seismic measurements showed coherent atmospheric contributions to ground displacement. Pressure decorrelation reduced daytime pressure-generated noise, while time-frequency methods exposed coupled wind/pressure contributions. Infrasound trapped in a nocturnal surface waveguide produced seismic signatures. Later work modeled guided impact infrasound and used its dispersion to infer Martian boundary-layer properties. This is both a scientific opportunity and a contamination pathway.

Implement separate directional interfaces for AtmosphereToGroundCoupling and GroundToAtmosphereRadiation, sharing a conservative boundary state. Do not simply copy pressure into a seismic channel. Calculate or approximate surface traction and ground response, then pass resulting atmospheric radiation in the opposite direction only where the coupled solver supports it.

## 5. Impact airblasts and impact infrasound

Impacts partition energy among projectile deformation, target shock, crater excavation, ejecta, heat, melt/vapor, seismic radiation, atmospheric shock/airblast and potentially electrical/plasma phenomena. Fractions depend on impact velocity, angle, projectile and target properties, atmosphere, terrain and impact regime. Avoid a fixed impact-energy-to-sound percentage.

Atmospheric entry and airbursts are distinct from surface impacts. An airburst can be a distributed atmospheric source along a moving energy-deposition path; a surface impact can launch a shock into the atmosphere while generating a separate subsurface source. Model source geometry and time history separately.

The InSight/Perseverance detectability study illustrates why intuitive distance rules fail: winds and weak air-to-ground coupling can make a predicted acoustic/seismoacoustic signal undetectable. Other InSight work identifies guided impact-generated infrasound as dispersive arrivals. Therefore model atmospheric source geometry and source-time function; propagate through actual atmospheric state and winds; calculate surface incidence and coupling; include sensor bandwidth, noise and station location; and retain non-detection as a valid outcome.

## 6. Volcanic and hydrothermal acoustics

Volcanic acoustic sources include explosive gas expansion, vent jets, fragmentation, plume turbulence, conduit resonance, collapsing columns, pyroclastic density currents, lava interactions, hydrothermal boiling and fluid discharge. Signals range from long-period pressure variations to audible sound and infrasound. Infrasound is useful for explosive activity, but a single waveform is not a unique eruption classifier.

Conduit resonance depends on geometry, gas fraction, temperature, pressure, wall compliance, flow regime and boundary conditions. A simplified resonator may be useful for event generation but is not a full multiphase conduit solver. Tremor may arise from sustained fluid flow, repeated brittle failure, resonance, fragmentation or combinations.

Represent a volcanic acoustic source as a typed source hypothesis linked to the volcanic/hydrothermal event. Do not infer eruption style solely from peak amplitude. Co-located seismic and infrasound channels are more informative than either alone, as emphasized by USGS volcano-monitoring guidance.

## 7. Atmospheric propagation, waveguides and gravity waves

Atmospheric propagation depends on altitude-dependent temperature, composition, density, wind, stability, turbulence and topography. Effective sound speed along a direction combines local sound speed with the wind component along that direction. Vertical gradients refract rays and can create ducts, shadow zones, turning points and long-range returns. Atmospheric gravity waves perturb the background and scatter or modulate infrasound.

Use a hierarchy: local homogeneous or layered approximation for short-range low-cost effects; range-dependent ray tracing or parabolic-equation-style propagation for regional studies; time-dependent 3D propagation only for selected high-value events.

Carry frequency or band dependence because attenuation, scattering and dispersion vary with frequency. Do not claim a ray path is a complete wave solution near caustics, strong scattering, sharp boundaries or nonlinear shocks. Strong airblasts require nonlinear shock treatment or a parameterized near-field source followed by a justified linear far-field handoff.

Wind noise at sensors is not the same as atmospheric infrasound. Wind turbulence creates local incoherent pressure fluctuations; wind also changes propagation and mechanically disturbs structures. Array coherence and wind-noise reduction belong in observation processing, not as substitutes for modeling the environmental field.

## 8. Ocean acoustics and water-column propagation

Underwater sound is shaped by sound-speed profiles, bathymetry, surface roughness, seafloor impedance, suspended sediment, bubbles, organisms, temperature, salinity and pressure. Propagation includes refraction, reflection, scattering, diffraction, absorption and mode conversion into the seabed. Multipath arrivals are expected. Sound-speed minima can form long-range channels; shallow-water boundaries create complex modal propagation.

A minimal ocean acoustic state includes water density, temperature, salinity and pressure/depth; sound speed and frequency-dependent absorption; bathymetry and seafloor material/roughness; surface state, ice cover and bubble fields; and current/turbulence where relevant.

Hydrophones measure pressure; vector sensors can additionally measure particle motion and directionality. Ocean-bottom seismometers observe solid motion and may include water-pressure loading and instrument/package response. Co-located pressure and seismic channels can distinguish water-column arrivals from seabed arrivals and reveal transmission into sediment.

Avoid assumptions that all low-frequency sound travels indefinitely or that the seabed is a perfect reflector. Soft sediment, layered sediment and fractured rock transmit and attenuate energy differently. A local coupled fluid-solid boundary solver is appropriate for high-value ocean-bottom observatories.

## 9. Ice-ocean and cryoseismic coupling

Ice shells generate seismic/acoustic events through tidal flexure, fault slip, brittle cracking, thermal stress, plume/conduit activity, block collisions and basal interactions. Ice transmits elastic waves; the ice-water boundary transmits only part of the energy into the ocean and reflects or mode-converts the rest. Ocean pressure waves can load the ice shell in return.

Enceladus modeling shows that three-dimensional ice-shell structure materially affects wavefields and inversion sensitivity. Passive acoustic technologies have been proposed for ocean worlds, with terrestrial icequake and tremor analogues informing possible source mechanisms and bands. These are mission-design opportunities, not evidence that a hydrophone has already operated in an extraterrestrial ocean.

Distinguish ice fracture source; elastic propagation in ice; transmission into liquid ocean; ocean acoustic propagation; ocean-floor and lander/package response; and observations by seismometer, hydrophone, pressure sensor or remote plume/optical instrument.

Do not assume Europa or Enceladus oceans have Earth-like salinity, pressure, bathymetry or sound-speed profiles. Represent uncertain planetary parameters as ensembles.

## 10. Planetary comparative regimes

**Earth:** dense atmosphere, extensive oceans, complex topography and biological/acoustic sources. Seismic, infrasound, hydrophone and ocean-bottom observations can be co-located. Human infrastructure and anthropogenic noise should be optional source classes.

**Mars:** thin CO2-rich atmosphere, low pressure, strong diurnal thermal cycles, dust activity and regolith. InSight demonstrates pressure-to-ground coupling, guided infrasound, wind-induced noise and impact acoustic detection. Propagation and coupling differ from Earth.

**Venus:** dense, hot, high-pressure CO2 atmosphere changes acoustic impedance and makes surface instrumentation difficult. Research explores seismo-acoustic detection by balloons in cloud layers and remote airglow perturbations. A balloon/airglow sensor is an indirect observation, not a ground seismometer. Modeled coupling may be stronger than Earth's in some conditions, but depends on surface and atmospheric assumptions.

**Titan:** dense nitrogen atmosphere, methane weather, hydrocarbon lakes/seas and low gravity. Propagation must use Titan thermodynamics and liquid composition rather than terrestrial air/water constants. Lakes may support liquid acoustics, but no in-situ hydrophone network is established. Treat as uncertain modeled scenarios.

**Moon and airless bodies:** no atmospheric infrasound propagation. Impact, fracture and thermal events propagate through regolith and crust; vacuum removes air coupling but not structural/platform vibration. Dust impacts and lander operations can contaminate instruments mechanically.

**Europa and Enceladus:** ice-shell seismicity, ocean coupling and possible passive acoustic observatories are high-value future mission concepts. Their ice/ocean structure, attenuation and source populations are uncertain. Enceladus 3D ice-shell modeling demonstrates why 1D shell assumptions can bias source and structure inference.

## 11. Sensor families and measured quantities

| Sensor | Primary observable | Main caveats |
|---|---|---|
| Broadband seismometer | Ground acceleration/velocity/displacement after response correction | Tilt, pressure loading, thermal drift, platform/cable coupling |
| Short-period geophone | Ground velocity over limited band | Coupling, resonance, temperature and bandwidth |
| Microbarometer | Atmospheric pressure fluctuations | Wind turbulence, inlet response, thermal effects |
| Microphone | Local acoustic pressure | Wind, saturation, platform noise, frequency response |
| Infrasound array | Coherent pressure arrivals, back azimuth and trace velocity | Geometry, phase calibration, wind noise, atmospheric variability |
| Hydrophone | Underwater acoustic pressure | Flow noise, self-noise, depth response, mounting and cable vibration |
| Vector hydrophone | Pressure plus particle motion/direction | Orientation, calibration and vector-channel phase |
| Ocean-bottom seismometer | Seabed motion | Tilt, current/flow noise, pressure loading, package resonance |
| Rotational sensor | Ground rotation/angular velocity | Bias, orientation and cross-axis response |
| Distributed acoustic sensing | Strain/strain-rate along fiber | Coupling, interrogator response, spatial averaging and cable routing |
| Balloon pressure payload | Atmospheric pressure perturbations at altitude | Platform motion, altitude drift, payload resonance and wind |
| Optical/airglow imager | Radiance/brightness perturbations | Chemistry, cloud, illumination and viewing geometry can mimic wave signatures |

The registry must store sensor response, orientation, calibration epoch, sampling rate, anti-alias filter, noise model, saturation limits, deployment state, location and clock quality. Sensor class alone is insufficient.

## 12. Arrays, geometry and synchronization

Optimize array geometry for the target parameter: detection, back azimuth, trace velocity, slowness, source localization, wavefront curvature or source discrimination. Larger is not automatically better. Aperture, spacing, channel count, frequency band, terrain and expected wavefront curvature determine useful geometry.

For infrasound arrays, spatial aliasing and coherent wind noise matter. Porous-hose or pipe wind-noise reduction systems have their own transfer functions and must be calibrated as part of the measurement chain. Phase uncertainty can degrade back-azimuth and trace-velocity estimates, especially at low frequencies.

Cross-modal synchronization is essential. Store clock source, offset, drift, uncertainty, synchronization method and timing epoch for every channel. Compare pressure and seismic arrivals using uncertainty intervals, not assumed exact timestamps. If clocks are not synchronized, lower confidence in arrival-time fusion rather than inventing a correction.

## 13. Lander, rover, spacecraft and platform contamination

A deployed instrument is mechanically coupled to its support system. Noise sources include lander deck vibration, solar-array flutter, cable motion, robotic arm movement, rover wheels/tracks, motors, pumps, thermal cycling, deployment release, footfall, wind loading and local soil compaction. A wind/thermal shield reduces direct forcing but cannot eliminate ground-mediated or structure-mediated pathways.

Represent the observatory as a mechanical system with platform mass/inertia and structural modes; mounting stiffness/damping; cable/contact transfer paths; actuator and machinery schedules; thermal expansion; foundation/soil contact and local settlement; and sensor placement/orientation.

Do not subtract lander noise without preserving the original channel and correction model. Corrected products retain raw data, response version, ancillary channels, uncertainty and processing provenance.

## 14. Source discrimination and multimodal reconstruction

Different source classes share single-channel signatures. Seismic and infrasound fusion has improved earthquake/explosion discrimination in recent research, with infrasound contributing strongly to explosion classification. Machine learning does not remove the need for physical plausibility, calibration, class balance and uncertainty.

Use a staged pipeline: detect candidates independently per sensor family; associate candidates using timing uncertainty, propagation models and geometry; estimate propagation class and medium; compare source hypotheses and predicted cross-modal arrivals; invert source parameters with competing models; report posterior uncertainty, alternatives and missing channels.

A multimodal event graph connects source hypothesis, predicted wavefield paths, interface conversions, observed channels, processing steps and inference products. A missing expected channel is informative only when its detection probability is modeled.

## 15. Coupled numerical methods and solver interfaces

Candidate method families include finite-difference, finite-element or spectral-element elastic solvers; finite-volume or discontinuous Galerkin compressible-fluid solvers; ray tracing and parabolic equation methods for selected atmospheric/ocean ranges; boundary/interface operators for transmission; poroelastic/fracture solvers for near-surface coupling; and reduced-order transfer functions for platform and sensor mechanics.

Do not force one solver to own every medium. Exchange boundary traction, normal velocity, pressure, particle velocity, energy flux and time-step metadata. For strong coupling, exchange synchronized boundary states conservatively. For weak coupling, use one-way transfer only when back-reaction is negligible and document the approximation.

Near-field nonlinear shocks and far-field linear acoustics need a controlled handoff preserving arrival time, phase-relevant bandwidth, energy flux, directionality and uncertainty. Do not double-count the source when transferring from a high-resolution near-field model to a regional solver.

## 16. Numerical fidelity and computational budgets

Use three tiers:
- **Tier 0:** event metadata and empirical/parameterized arrival envelopes for distant low-priority regions.
- **Tier 1:** regional layered-medium propagation with frequency bands and approximate interface conversion for active observatory regions.
- **Tier 2:** local 2D/3D coupled solid-fluid/atmosphere/ice solver for selected events, calibration scenes and high-value science.

Budget by active sources, observatory count, propagation radius, frequency bands, solver steps and output cadence. Do not solve the full planetary acoustic field at audio sample rates. Use event-triggered windows, adaptive mesh/frequency resolution, cached Green's functions or transfer functions only where assumptions hold, and deterministic fallbacks when budgets are exceeded.

Every solver declares its validity envelope: frequency, amplitude, medium regime, geometry, linearity, material state, spatial resolution and time-step limits. Outside the envelope, lower confidence or select another tier.

## 17. Observation processing and quality control

Preserve raw observations immutably. Derived products may include response-corrected signals, deconvolved ground motion, pressure-corrected seismic estimates, beamformed arrays, time-frequency features and event detections. Each derived product records raw channel identifiers/time ranges; calibration and response versions; clock corrections and uncertainty; filters/windows/resampling; environmental ancillary data; noise estimates and quality flags; algorithm/version; assumptions and limitations.

Pressure decorrelation must not erase a real acoustic signal physically coupled to the ground. Maintain raw and corrected products and label the correction target rather than asserting all coherent pressure content is contamination.

## 18. Detection limits, non-detections and uncertainty

Detection probability depends on source spectrum, propagation path, attenuation, geometry, sensor response, environmental noise, sampling and processing. A non-detection is not evidence that a source did not occur. Store predicted detectability and reasons for missing observations.

Partition uncertainty into source, medium, interface, propagation, platform, instrument, timing, processing and inference components. Do not collapse them into one confidence score without retaining components. Report frequency-dependent SNR and channel-specific quality. Use posterior predictive checks to assess whether a source hypothesis explains all observed channels and absent channels.

## 19. Proposed Seedrift architecture

These are proposed service names, not claims of existing implementation:
- **SeismoAcousticEventCoordinator:** causal event identity, scheduling and lineage.
- **AcousticSourceRegistry:** impact, volcanic, hydrothermal, atmospheric and mechanical sources.
- **AtmosphericAcousticStateService:** thermodynamic profiles, wind and acoustic properties.
- **AtmosphericAcousticPropagationService:** atmospheric propagation and waveguide approximations.
- **OceanAcousticStateService:** water-column sound speed, absorption, boundaries and ambient noise.
- **OceanAcousticPropagationService:** ocean propagation and multipath approximations.
- **IceAcousticElasticCouplingService:** ice-shell propagation and ice-ocean transfer.
- **GroundAtmosphereCouplingService:** pressure loading, compliance and reciprocal radiation.
- **FluidSolidBoundaryService:** water/ice/rock transmission and reflection.
- **ObservatoryPlatformDynamicsService:** structural, cable, mounting and actuator response.
- **SensorResponseRegistry:** calibrated instrument transfer functions and metadata.
- **ObservatoryClockService:** synchronization and timing uncertainty.
- **SeismoAcousticArrayProcessor:** beamforming, slowness and back-azimuth estimates.
- **MultimodalEventAssociationService:** cross-channel candidate association.
- **SeismoAcousticInferenceService:** competing source hypotheses and uncertainty.
- **ObservatoryNoiseClimatologyArchive:** site, seasonal and frequency-dependent noise history.
- **SeismoAcousticProvenanceArchive:** immutable raw/derived data lineage.

Ownership: atmosphere and ocean services own environmental state; solid mechanics owns solid motion; event systems own source truth; observatory systems own instrument/platform response; inference systems own estimates, never authoritative physical state.

## 20. Data contracts

**Source event:** event_id, source_type, origin_time_interval, location_distribution, mechanism, source_time_function, spectrum_or_bands, energy_budget, medium_state_version, uncertainty, parent_event_ids.

**Propagating field packet:** field_id, event_id, medium, coordinate_frame, time_interval, frequency_band, field_quantity, amplitude_or_energy_flux, direction_or_slowness, solver_id, validity_envelope, uncertainty, handoff_provenance.

**Interface transfer:** interface_id, incident_field_id, transmitted_field_id, reflected_field_id, boundary_state_version, incidence_geometry, transfer_operator_version, energy_in, energy_out, dissipated_energy, numerical_residual, uncertainty.

**Sensor observation:** observation_id, station_id, sensor_id, channel_id, raw_sample_reference, timebase_id, response_version, orientation, sample_rate, quality_flags, platform_state_reference, environment_state_reference.

**Inference product:** inference_id, candidate_event_ids, source_hypotheses, posterior_or_score_distribution, used_observations, excluded_observations, model_versions, assumptions, resolution, uncertainty, alternative_explanations.

Identifiers are stable; state references are versioned. Units and coordinate frames are mandatory, never inferred from field names.

## 21. Integration with existing Seedrift systems

Dependencies: seismic source and near-source damage research supplies source-time functions, stress/damage state and energy partition; heterogeneous propagation supplies solid-medium properties; noise and instrument-response research supplies channel noise and calibration; array geometry and rotational sensing supply network design; ambient-noise interferometry and tomography supply observation-derived medium updates; atmosphere supplies regional gas, pressure, temperature and wind; ocean/hydrology/cryosphere supply water, ice, salinity, temperature, depth, bathymetry and phase state; event orchestration supplies deterministic event identity and bounded scheduling.

Current known Seedrift acoustic propagation is bounded and event-driven, with obstruction rays and material/weather effects, but lacks frequency bands, diffraction, refraction and reverberation. It is a creature/gameplay acoustic system, not a planetary seismo-acoustic observatory. Do not silently extend its semantics or claim these proposed systems already exist.

## 22. Safeguards and failure modes

1. Never equate a sensor channel with a physical wavefield.
2. Never double-count energy across source, near-field and far-field solvers.
3. Never assume Earth atmospheric or ocean constants on other worlds.
4. Never treat all coherent pressure/seismic correlation as removable noise.
5. Never classify eruption or impact from amplitude alone.
6. Never interpret non-detection as source absence without detectability analysis.
7. Never use a ray approximation outside its validity envelope.
8. Never ignore wind effects on propagation and sensor noise.
9. Never treat platform vibration as ground truth.
10. Never silently resample unsynchronized channels.
11. Never apply instrument response from the wrong calibration epoch.
12. Never drop raw observations after correction.
13. Never omit uncertainty from interface conversion.
14. Never force one-way coupling when back-reaction is material.
15. Never infer a unique source when multiple hypotheses fit.
16. Never represent a modeled ocean-world hydrophone as deployed hardware.
17. Never assume a lander shield removes all wind/thermal/platform noise.
18. Never make multimodal machine learning the physical source of truth.
19. Never exceed compute budgets without deterministic degradation.
20. Never mutate authoritative geology from observation-only inversion without an explicit assimilation policy.

## 23. Integrated scenarios

1. **Mars daytime pressure loading:** pressure and wind create correlated ground motion; seismometer and barometer separate environmental loading from candidate marsquake.
2. **Mars nocturnal guided infrasound:** impact-generated wave propagates in a boundary-layer duct; dispersive arrival appears on seismometer and pressure sensor.
3. **Mars impact shadow zone:** winds steer infrasound away; event occurs but expected acoustic channel is absent.
4. **Mars landing shock:** moving atmospheric shock, ground coupling and direct seismic radiation have distinct arrival predictions and detectability.
5. **Earth volcanic explosion:** seismic tremor, infrasound back azimuth and plume observations constrain competing source mechanisms.
6. **Hydrothermal geyser:** fluid pulse excites conduit resonance, ground vibration and atmospheric pressure wave; source remains probabilistic.
7. **Ocean-bottom earthquake:** seabed elastic wave radiates into water; hydrophone and seismometer record distinct coupled arrivals.
8. **Sea-ice fracture:** ice stress release creates elastic waves and ocean acoustic signal, with seasonal noise context.
9. **Enceladus icequake:** tidal fracture propagates through 3D ice shell and transmits energy into ocean; a notional lander/hydrophone network records uncertain arrivals.
10. **Europa plume event:** fracture, fluid motion and plume activity produce competing seismic/acoustic/optical hypotheses.
11. **Venus balloon observation:** seismic motion radiates infrasound into dense atmosphere; balloon array samples pressure while platform motion is modeled.
12. **Titan lake event:** atmospheric and hydrocarbon-liquid acoustic paths use distinct sound-speed and attenuation profiles.
13. **Airless lunar impact:** no atmospheric acoustic channel exists; seismic propagation and lander structural response remain.
14. **Rover motor contamination:** machinery creates narrow-band platform and ground-coupled vibration; actuator telemetry supports attribution.
15. **Unsynchronized array:** clock drift broadens back-azimuth and source-time uncertainty; inference refuses false precision.
16. **Conflicting modalities:** seismic and acoustic channels favor different source classes; competing hypotheses are retained.

## 24. Performance and residency policy

Only active event corridors and observatory neighborhoods need detailed propagation. Distant regions receive reduced-order arrivals or energy envelopes. Sensor sampling is event- and bandwidth-driven; do not simulate every microphone at arbitrary audio rates. Cache static site transfer functions only while material, water table, ice, platform and sensor configuration remain unchanged. Invalidate caches when assumptions change.

Use bounded queues, physically justified event coalescing, deterministic ordering, fixed-step coupling windows and explicit maximum solver work. A dropped or degraded computation emits a quality record; it must not silently erase an event.

## 25. Implementation dependency order

1. Define units, coordinate frames, timebase and immutable provenance contracts.
2. Establish source event and energy-partition records.
3. Extend sensor registry with response, calibration, orientation, clocks and platform metadata.
4. Implement pressure/ground coupling as a local interface with explicit assumptions.
5. Add atmospheric layered propagation and wind-dependent effective sound speed.
6. Add infrasound array geometry, timing and beamforming.
7. Add ocean acoustic state and water/seafloor boundary transfer.
8. Add ice-ocean coupling and cryoseismic source classes.
9. Add platform dynamics and ancillary telemetry.
10. Add multimodal association and uncertainty-aware inference.
11. Integrate with tomography/data assimilation only after observation and provenance contracts are stable.
12. Add higher-fidelity regional solvers only where science and performance budgets justify them.

## 26. Research evidence and selected references

1. Lognonné et al. (2020), *Pressure Effects on the SEIS-InSight Instrument, Improvement of Seismic Records, and Characterization of Long Period Atmospheric Waves From Ground Displacements*, Journal of Geophysical Research: Planets. https://doi.org/10.1029/2019JE006278
2. Martire et al. (2021), *A Comodulation Analysis of Atmospheric Energy Injection Into the Ground Motion at InSight, Mars*, Journal of Geophysical Research: Planets. https://doi.org/10.1029/2020JE006538
3. Garcia et al. (2020), *Martian Infrasound: Numerical Modeling and Analysis of InSight's Data*, Journal of Geophysical Research: Planets. https://doi.org/10.1029/2020JE006376
4. Garcia et al. (2022), *Modeling Seismic Recordings of High-Frequency Guided Infrasound on Mars*, Journal of Geophysical Research: Planets. https://doi.org/10.1029/2022JE007483
5. Martire et al. (2024), *Inferring the Speed of Sound and Wind in the Nighttime Martian Boundary Layer From Impact-Generated Infrasound*, Geophysical Research Letters. https://doi.org/10.1029/2024GL109726
6. Williams et al. (2021), *Listening for the Landing: Seismic Detections of Perseverance's Arrival at Mars With InSight*, Earth and Space Science. https://doi.org/10.1029/2020EA001585
7. Lyons et al. (2024), *Infrasound for Volcano Monitoring*, USGS Scientific Investigations Report 2024-5062-C. https://doi.org/10.3133/sir20245062C
8. Kim et al. (2024), *Deep Multimodal Learning for Seismoacoustic Fusion to Improve Earthquake-Explosion Discrimination Within the Korean Peninsula*, Geophysical Research Letters. https://doi.org/10.1029/2024GL109404
9. Erbe, Duncan & Vigness-Raposa (2022), *Introduction to Sound Propagation Under Water*, open-access chapter. https://doi.org/10.1007/978-3-030-97540-1_6
10. Porter et al. (2025), *Fundamentals of Ocean Acoustics*, open-access chapter. https://doi.org/10.1007/978-3-031-77022-7_1
11. *Seismic Wavefield Modeling of Enceladus: Challenges and Opportunities Presented by a 3D Ice Shell* (2025). https://doi.org/10.1029/2024JE008644
12. Averbuch, Houston & Petculescu (2023), *Seismo-acoustic coupling in the deep atmosphere of Venus*, Journal of the Acoustical Society of America. https://doi.org/10.1121/10.0017428
13. *Aerial and Space-Borne Seismology on Venus: Viability and Design Implications for Future Missions* (2026). https://doi.org/10.1029/2025EA004541
14. *Seismic soundscape of the Arctic Ocean: seasonal effects of sea ice and swell on deep-sea ocean bottom seismometer records* (2025), Geophysical Journal International.
15. *Deep Ocean Passive Acoustic Technologies for Exploration of Ocean and Surface Sea Worlds in the Outer Solar System*, Oceanography.

## 27. Evidence interpretation and limitations

Mars InSight provides direct evidence for atmospheric pressure, wind, guided infrasound and ground-motion coupling. Volcano infrasound guidance provides an operational Earth analog for source monitoring and co-located arrays. Ocean acoustics references establish multipath, refraction, absorption and boundary transmission. Enceladus and Venus studies are modeling and mission-design research; they do not establish deployed extraterrestrial acoustic observatories. Titan and Europa details remain especially uncertain and should be parameterized as scenarios rather than fixed facts.

This document is a research synthesis and proposed architecture. It does not assert that any proposed service exists in the current Seedrift runtime. No runtime code, tests, parser checks, gameplay checks, audits or validation were performed.
