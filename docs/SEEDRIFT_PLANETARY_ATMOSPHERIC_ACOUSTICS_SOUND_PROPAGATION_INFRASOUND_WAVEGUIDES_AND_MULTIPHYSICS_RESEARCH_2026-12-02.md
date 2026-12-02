# Seedrift Research: Planetary Atmospheric Acoustics, Sound Propagation, Infrasound, Waveguides and Multiphysics Acoustic Phenomena

**Date:** 2026-12-02  
**Repository:** RamProjector/SRGG  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** Research and proposed architecture only. No runtime implementation.

## Executive synthesis

Atmospheric acoustics is the generation, propagation, transformation and detection of pressure waves in a compressible medium. Its behavior is determined by atmospheric composition, pressure, temperature, density, thermodynamic relaxation, viscosity, thermal conductivity, humidity or condensable abundance, wind, turbulence, stratification, gravity, surface impedance and source geometry. Planetary acoustics therefore cannot be represented by a universal speed-of-sound constant plus distance-based volume falloff.

Mars has provided the first direct in-situ acoustic environment characterization on another planet. Perseverance recordings span 20 Hz to 50 kHz and show two frequency-dependent sound-speed regimes separated near 240 Hz, along with strong high-frequency attenuation associated with CO2 vibrational relaxation in the low-pressure atmosphere. The same observations reveal atmospheric turbulence at very small scales. <Cite refs={["turn699269search0","turn699269search3","turn699269search7"]}/>

Follow-up modeling has demonstrated strong geographical, seasonal and diurnal variability in Martian sound speed and attenuation. Near-surface temperature gradients can bend sound upward, creating a quieter region close to the ground; the effect varies strongly with altitude and frequency. A parabolic-equation model further finds that wind profiles, thermal refraction, ground interaction and turbulence alter the received field, with midday refraction losses on Mars much stronger than typical Earth cases. <Cite refs={["turn699269search1","turn699269search8"]}/>

Mars is not the only planetary acoustic regime. Titan's dense, cold nitrogen-methane atmosphere has relatively weak relaxational dispersion and can support long-range sound with comparatively low absorption; Huygens active acoustic measurements constrain modeled vertical sound speed. Venus's extremely dense, hot CO2 atmosphere has very high acoustic impedance and requires non-ideal thermodynamics, including real-gas behavior near and below the supercritical regime. <Cite refs={["turn754680search11","turn754680search8","turn754680search69"]}/>

Atmospheric sound also provides a scientific measurement channel. Microphones can measure wind-induced pressure fluctuations, dust-grain impacts, rotor and machinery signatures, laser-induced acoustic sources, electrical-discharge shock waves, volcanic/infrasound events and impact-generated airblasts. A sound signal is not automatically a direct observation of the source: propagation, sensor coupling, wind noise, platform vibration, electromagnetic interference and instrument response all shape it.

The recommended Seedrift architecture is a medium-aware acoustic propagation service that consumes atmospheric profiles from the existing atmosphere authority, combines source spectra with frequency-dependent absorption and refraction, and provides bounded propagation to listeners and scientific instruments. It should share material and terrain boundary data with surface acoustics while keeping atmospheric pressure-wave propagation distinct from creature hearing, seismic waves, electromagnetic signals and visual effects.

This research does not claim that the current Seedrift runtime implements a planetary atmospheric acoustic solver, frequency-dependent gas relaxation, acoustic ray tracing, parabolic-equation propagation, infrasound waveguides or scientific microphone observation models.

## 1. Scope and physical boundaries

The domain includes:
- sound generation by turbulent flow, impacts, explosions, electrical discharges, machinery, biological sources and volcanic processes;
- propagation in compressible planetary atmospheres;
- frequency-dependent sound speed and attenuation;
- molecular relaxation and non-equilibrium thermodynamic response;
- viscous and thermal absorption;
- geometric spreading, diffraction, scattering and refraction;
- wind advection and turbulence-induced fluctuations;
- atmospheric ducts and waveguides;
- infrasound, audible sound and ultrasound;
- ground, water, ice and structure boundary interactions;
- source and receiver coupling;
- acoustic sensor response, signal processing and inference;
- cross-coupling to atmospheric dynamics, volcanology, impacts, electrical discharges and planetary observatories.

The model boundary must state whether it covers a local near-surface domain, a vertical atmospheric column, regional propagation, global infrasound or coupled atmosphere-surface waves. Different scales require different numerical methods.

## 2. Acoustic state variables and units

Represent pressure perturbation, particle velocity, density, temperature, sound speed, acoustic impedance, frequency, wavelength, wavenumber, phase, intensity, energy flux and attenuation separately. Use SI units internally. Sound pressure level is referenced to a stated reference pressure; the reference convention must be explicit because terrestrial airborne reference pressure is not automatically appropriate for other media or mission conventions.

Store source and receiver geometry, atmospheric profile version, time, frequency band and uncertainty. A scalar loudness value discards phase, spectrum, direction and propagation history.

## 3. Compressible fluid foundations

Acoustic waves are small perturbations of a compressible medium. Linearized mass, momentum and energy conservation produce wave equations under assumptions about perturbation amplitude, thermodynamic closure and background flow. Large-amplitude shocks, blast waves and nonlinear steepening require nonlinear compressible-flow treatment rather than linear acoustics.

A practical architecture should define a clear handoff: nonlinear source generation produces a near-field waveform or equivalent source-time function; a propagation solver carries the wave into the far field under a documented linear or weakly nonlinear approximation.

## 4. Equation of state and thermodynamic closure

Sound speed depends on the derivative of pressure with respect to density under the relevant thermodynamic process. For an ideal gas in the simple adiabatic limit, the familiar expression depends on heat-capacity ratio, specific gas constant and temperature. Real mixtures, dense fluids, supercritical states and molecular relaxation require more general thermodynamic derivatives.

Do not calculate sound speed from temperature alone if composition, phase or real-gas behavior varies materially. The acoustic service should query the authoritative equation-of-state/thermodynamic model or a versioned composition-specific table.

## 5. Mixture composition and effective properties

A planetary atmosphere may contain multiple gases with different molecular masses, heat capacities, relaxation processes and transport coefficients. Effective properties depend on mixture fractions, temperature, pressure and sometimes frequency. The same bulk composition can have frequency-dependent effective acoustic response when internal molecular degrees of freedom do not equilibrate over one wave period.

Do not average component sound speeds arithmetically. Use mixture thermodynamics and frequency-dependent constitutive relations.

## 6. Acoustic impedance and source coupling

Characteristic acoustic impedance relates pressure and particle velocity for a traveling wave and depends on density and sound speed in the simplest plane-wave regime. Low impedance can make a source radiate weakly into the atmosphere; high impedance changes the coupling to surfaces and machinery.

Mars's low atmospheric density produces much weaker acoustic coupling than Earth for comparable source conditions. NASA's mission explanation notes that the thin atmosphere makes sounds quieter and strongly attenuates higher frequencies. <Cite refs={["turn699269search7","turn754680search6"]}/>

Source strength must therefore be represented as a physical source model or calibrated source spectrum, not as an arbitrary Earth-normalized audio asset.

## 7. Frequency-dependent sound speed and dispersion

Dispersion occurs when phase velocity or group velocity depends on frequency. Molecular vibrational/rotational relaxation can cause sound speed dispersion and absorption. Mars observations identify two distinct sound-speed values about 10 m/s apart below and above approximately 240 Hz, a distinctive feature of low-pressure CO2-rich air. <Cite refs={["turn699269search0","turn699269search3"]}/>

A single constant sound speed can be acceptable for a narrow-band, short-range approximation only when the frequency range and atmospheric conditions justify it. Broadband events need band-resolved propagation or a dispersive waveform model.

## 8. Molecular relaxation and intrinsic absorption

Acoustic energy can be transferred into internal molecular degrees of freedom through relaxation processes. The relaxation time relative to the acoustic period controls frequency-dependent attenuation and dispersion. CO2 vibrational relaxation is an important contributor to audible-frequency attenuation in the Martian atmosphere. <Cite refs={["turn699269search0","turn699269search2"]}/>

Other gas mixtures have different relaxation spectra. A planetary profile must include relevant molecules and thermodynamic conditions. Do not transplant terrestrial humidity absorption tables to CO2-, methane- or hydrogen-rich atmospheres.

## 9. Classical viscous and thermal absorption

Viscosity dissipates organized acoustic motion into heat; thermal conduction exchanges heat across compressions and rarefactions. These mechanisms become important depending on frequency, density, temperature and gas transport properties. At low pressure, continuum assumptions can fail as molecular mean free path grows relative to acoustic length scales.

A model should distinguish classical absorption from molecular relaxation and scattering. Combining all losses into one opaque “air absorption” coefficient makes calibration and extrapolation difficult.

## 10. Continuum validity and rarefied-gas acoustics

The continuum approximation depends on Knudsen number, comparing molecular mean free path to a characteristic length. At sufficiently low pressure or high frequency, continuum fluid acoustics may require kinetic corrections. Mars's thin atmosphere makes this an explicit issue for some acoustic regimes; theoretical work has discussed when Boltzmann-based treatment may be required. <Cite refs={["turn754680search8"]}/>

Seedrift should mark validity ranges for each propagation parameterization. Outside those ranges, report a degraded model confidence or use a specialist kinetic model rather than silently extrapolating.

## 11. Geometrical spreading and source directivity

A point source in a homogeneous unbounded medium has geometric spreading that depends on wavefront geometry; real sources may be directional and frequency-dependent. Ground reflection, source height, terrain and near-field behavior modify the simple free-field result.

Keep geometric spreading separate from intrinsic atmospheric absorption, refraction and turbulence. This separation is essential for source localization and acoustic energy estimation.

## 12. Wind advection and moving media

Wind changes the effective propagation speed and direction relative to the ground. In a moving, stratified atmosphere, ray paths and travel times depend on the wind vector projected along the path. Strong shear can create refraction and ducting. Moving sources and receivers add Doppler shifts.

Use the atmospheric wind field already owned by the atmosphere model. Avoid applying one global wind speed to every acoustic path.

## 13. Temperature and density stratification

Vertical gradients of temperature, density and composition change sound speed and refractive index. Acoustic rays bend toward regions of lower effective sound speed under standard ray approximations. Strong near-surface thermal gradients can produce upward or downward bending, shadow zones and changes in received intensity.

Mars modeling finds that midday temperature profiles can create upward refraction and non-negligible acoustic losses, stronger than typical refraction-related losses on Earth. <Cite refs={["turn699269search1","turn699269search8"]}/>

## 14. Turbulence and acoustic fluctuations

Turbulence changes local temperature, velocity and density, causing travel-time fluctuations, amplitude scintillation, scattering and phase distortion. Acoustic propagation can therefore act as a probe of atmospheric turbulence. Perseverance microphone measurements have been used to investigate near-surface turbulent fluctuations and the dissipation regime. <Cite refs={["turn699269search6","turn699269search12","turn699269search13"]}/>

Turbulence is not equivalent to a generic audio-noise overlay. Its effects depend on eddy scales, propagation range, frequency, mean wind and sensor geometry.

## 15. Martian acoustic attenuation and seasonal variability

A 2024 first-principles model calculates geographical, seasonal and diurnal variations in Martian sound speed and attenuation. Temperature is the dominant sensitivity in many near-surface cases; CO2 abundance and pressure also contribute. The vertical difference in attenuation can be substantial, especially at kilohertz frequencies in the first few meters. <Cite refs={["turn699269search1","turn699269search16"]}/>

This means even a rover-height acoustic path can differ from a ground-level path. A fixed attenuation curve per planet is inadequate for high-fidelity work.

## 16. Martian acoustic propagation modeling

A 2024 operational model uses the parabolic-equation method to simulate sound fields from sources at different locations and times, including ground properties, vertical temperature and wind profiles. It finds a strong influence from wind and temperature refraction; turbulence slightly modifies refraction losses. <Cite refs={["turn699269search8"]}/>

This provides a useful specialist reference for Seedrift: ray tracing is efficient in suitable high-frequency/weakly varying regimes, while parabolic-equation methods capture diffraction and range-dependent propagation more robustly in layered environments.

## 17. Atmospheric boundary layers and near-surface acoustics

The planetary boundary layer contains strong vertical gradients, surface-generated turbulence and time-varying stability. Day/night transitions can reverse thermal gradients and alter acoustic paths. Dust, roughness, vegetation analogues, rocks and built structures influence local source and receiver coupling.

Near-surface acoustics should sample the actual source and microphone heights, not assume a uniform atmospheric column from ground to listener.

## 18. Infrasound

Infrasound occupies frequencies below the conventional 20 Hz audible threshold. It can propagate over long distances under favorable atmospheric conditions and is generated by explosions, volcanic activity, impacts, storms, dust devils, ocean-wave interactions and other large-scale sources.

Infrasound may be inaudible but scientifically useful. Theoretical work on Mars has proposed dust-devil generation mechanisms with fundamental frequencies in the approximate 0.1–10 Hz range. <Cite refs={["turn754680search8"]}/>

Do not equate inaudible with absent. A microphone or pressure sensor must have suitable low-frequency response and sampling.

## 19. Acoustic waveguides and ducts

Vertical temperature and wind profiles can create refractive layers that trap or guide acoustic energy. Ducts can occur near the surface, in elevated atmospheric layers or through stratospheric/thermospheric structure depending on planetary conditions. Ducting can extend detection range, create distant arrivals and produce shadow zones.

A global infrasound model needs time-varying 3-D atmospheric profiles and curved propagation paths. A local game audio model can use simplified regional path classes, but must not claim global detection ranges from that approximation.

## 20. Atmospheric absorption and scattering regimes

Atmospheric attenuation may include molecular relaxation, viscosity, thermal conduction, aerosol/particle scattering, turbulence and boundary losses. Their relative importance changes with frequency, pressure, temperature and composition.

Store loss mechanisms separately in diagnostics. A single total attenuation coefficient may be used in a runtime lookup after the contributions have been computed or calibrated, but the source data and validity range should remain available.

## 21. Ground interaction and surface impedance

Acoustic waves interact with the ground through reflection, absorption, scattering and elastic coupling. Porosity, grain size, compaction, moisture/ice content and roughness affect surface impedance. On Mars, modeling suggests ground effects can be smaller than some atmospheric effects for specific near-surface configurations, but this is not a universal rule. <Cite refs={["turn699269search8"]}/>

Do not treat the ground as a perfectly rigid plane everywhere. Terrain and regolith material classes should supply bounded acoustic boundary properties.

## 22. Atmospheric-surface coupling

Acoustic pressure can couple to the ground and excite elastic waves; ground motion can radiate sound back into the atmosphere. The coupling depends on impedance contrast, incidence angle, porosity and frequency. This creates a bridge between atmospheric acoustics and seismology, but acoustic and seismic state variables must remain distinct.

A single physical event can create both an atmospheric pressure wave and a ground wave. Link them by event lineage and energy partition rather than counting one source twice.

## 23. Atmosphere-ocean coupling

On ocean worlds or planets with surface liquids, atmospheric pressure waves couple to surface waves and underwater sound through the interface. Impedance contrast and wave mode conversion govern energy transfer. Underwater propagation follows its own sound-speed profile, absorption, scattering and boundary interactions.

Do not use an atmospheric audio model for underwater environments. Share source event identity and interface flux contracts, but use separate propagation media.

## 24. Atmosphere-ice and cryogenic coupling

Ice sheets, glaciers, sea ice and cryogenic crusts can transmit elastic and guided waves while their surfaces radiate sound into the atmosphere. Cracking, calving, impacts and plume interactions can generate coupled signals. Exotic ice phases and cryogenic temperatures change material properties.

Represent ice as a solid elastic medium with its own dispersion and attenuation, coupled to atmospheric acoustics at interfaces.

## 25. Dust devils and dust storms as acoustic sources

Dust devils generate pressure fluctuations through turbulent vortex flow; grain impacts can create high-frequency impulses; wind produces broadband low-frequency microphone signals. Perseverance recorded a direct dust-devil encounter with a multi-instrument dataset, including microphone, imaging and environmental measurements. <Cite refs={["turn754680search3","turn754680search4"]}/>

The acoustic signature depends on vortex geometry, distance, wind speed, microphone height, grain loading and platform coupling. A dust devil should not emit a generic looping wind sound independent of its physical state.

## 26. Saltation and granular impact acoustics

Saltating grains impact the ground, one another and exposed hardware. These collisions create short impulses and high-frequency noise. The Perseverance dust-devil recording included 2–4 kHz impact signals interpreted as grain impacts near the rover or microphone assembly, with some ambiguity between airborne acoustic and mechanical transmission paths. <Cite refs={["turn754680search3","turn754680search10"]}/>

A Seedrift model should distinguish ground impacts, direct microphone hits, structure-borne vibration and airborne sound. The event may be physically real even when the propagation path is uncertain.

## 27. Electrical discharge and lightning acoustics

Electrical discharges can create rapid local heating and pressure waves, including small shock-like acoustic signals. On Mars, NASA reported that Perseverance recorded electrical crackles and associated mini-sonic booms in dust devils; SuperCam captured 55 distinct electrical events over the mission period described in the report. <Cite refs={["turn754680search1","turn754680youtube70"]}/>

The electromagnetic pulse can couple into instrument wiring and produce an apparent electrical artifact at nearly zero propagation delay, while the actual acoustic wave arrives later. Event classification should use timing, sensor response and independent evidence. Do not treat all microphone crackles as acoustic pressure waves.

## 28. Volcanic acoustics

Volcanic sources include explosions, gas bursts, conduit resonance, degassing, lava fountains, pyroclastic density currents, ash impacts, dome collapses and plume turbulence. Infrasound can detect explosive events and constrain source timing and dynamics. Atmospheric composition and pressure change propagation and source coupling.

A volcanic event should emit a source-time function or source spectrum tied to eruption physics. It should not merely trigger a fixed explosion sound.

## 29. Impact airblasts and shock waves

Impacts can produce shock waves in an atmosphere, followed by nonlinear-to-linear transition and far-field acoustic propagation. Source energy partitions into crater formation, ejecta, ground motion, thermal energy and atmospheric waves. The airblast depends on impactor size/velocity, entry breakup, impact angle, atmospheric density and surface coupling.

Use a blast/CFD or empirical near-field model to produce an acoustic source for the far-field solver. Do not double-count impact energy as both acoustic and seismic energy.

## 30. Weather, storms and convective acoustics

Convection, wind shear, turbulence, precipitation, hail-like particles and cloud processes generate acoustic and infrasonic signals. Storm acoustics can be dominated by wind noise at the sensor, while thunder-like discharges may be absent or physically different in alien atmospheres. Atmospheric electrical research and cloud microphysics should provide source events and environmental conditions.

Keep weather-driven ambient sound distinct from discrete event sources.

## 31. Biological and ecological atmospheric sound

Organisms can produce calls, wing beats, locomotion noise and substrate-coupled signals. Propagation depends on atmospheric acoustics, vegetation/terrain obstruction, source directivity and listener hearing. The biological source model and medium propagation model should remain separate.

Creature hearing thresholds should be expressed as frequency-dependent sensitivity and dynamic range, not a universal hearing radius. Alien atmospheric composition can reshape communication ranges and spectral niches.

## 32. Acoustic source models

Represent sources by:
- event identity and causal owner;
- source location, orientation and motion;
- source-time function and duration;
- spectral power or pressure amplitude;
- directivity and source dimensions;
- near-field model and validity;
- uncertainty and event provenance.

Source classes may include point/compact, line, distributed turbulence, moving rotor, impulsive impact, blast, discharge and extended volcanic plume. The source class determines the propagation handoff.

## 33. Propagation method hierarchy

Potential methods:
- free-field geometric spreading plus frequency-band absorption for simple local audio;
- ray tracing for travel time and refractive paths;
- parabolic equation for range-dependent, layered propagation and diffraction;
- finite-difference time-domain or finite-element methods for local complex geometry;
- boundary-element methods for structures and surfaces;
- stochastic turbulence propagation for phase/amplitude statistics;
- kinetic/Boltzmann approaches for rarefied-gas regimes;
- coupled CFD/acoustics for source generation and strong flow interaction.

No one solver is best for every frequency, scale and planetary environment.

## 34. Frequency bands and multi-resolution scheduling

Different bands have different attenuation, source content and propagation range. Low-frequency infrasound may require long temporal windows and large spatial domains; high-frequency local sound requires fine time resolution and strong attenuation handling. Runtime should schedule bands selectively based on active sources and listeners.

Use bounded source counts, path counts, ray budgets and event lifetimes. Scientific recording may use a higher-fidelity local window without requiring every region to run full acoustics continuously.

## 35. Doppler effects and moving sources/listeners

Moving sources, receivers and background wind change observed frequency and arrival time. Rotorcraft, creatures, vehicles, falling objects and moving storms can create Doppler shifts. Relativistic corrections are normally negligible for atmospheric gameplay speeds, but the classical moving-medium formulation must be applied consistently.

Do not simulate Doppler by arbitrary pitch changes detached from relative velocity and propagation direction.

## 36. Acoustic energy and intensity

Acoustic intensity is energy flux; pressure amplitude depends on medium impedance and wave regime. Equal sound pressure levels in different media do not imply equal acoustic energy flux. Planetary comparisons must declare reference pressure and impedance.

Energy conservation requires tracking source work, propagation losses, boundary absorption, scattering and received energy. Audio gain is a presentation choice, not a physical energy ledger.

## 37. Microphone and pressure-sensor response

A sensor measures pressure through a mechanical/electrical transfer function, frequency response, directionality, noise floor, dynamic range, sampling rate, anti-alias filtering and mounting. The rover body, mast, windscreen and mounting structures can introduce resonances and mechanical coupling.

Instrument response must be applied before synthetic recordings are compared to real data. Preserve raw sensor output and calibrated pressure separately.

## 38. Wind noise and platform contamination

Wind across a microphone creates pressure fluctuations and flow-induced noise. The effect depends on wind speed, turbulence, sensor orientation, windscreen and frequency. Platform vibration and direct grain impacts can masquerade as airborne acoustic signals.

Perseverance studies show that microphone spectra correlate with wind measurements and can provide high-frequency wind estimates when calibrated against independent sensors. <Cite refs={["turn699269search14","turn699269search15"]}/>

Seedrift observation operators should model wind noise as a sensor/source interaction, not simply add it after propagation.

## 39. Sampling, aliasing and signal processing

A microphone's sampling frequency and analog bandwidth constrain observable frequencies. Anti-alias filters, windowing, spectral leakage, quantization, compression and telemetry can alter recorded signals. Event detectors may use bandpass energy, matched filters, spectrograms, beamforming or time-frequency features.

Keep raw waveform, filtered signal, detected event and classified source as separate data products. Do not silently discard low-frequency or high-frequency evidence outside the current gameplay audio band.

## 40. Acoustic localization and observability

Source localization depends on sensor geometry, timing, propagation speed, atmospheric uncertainty and source directivity. A single microphone generally cannot uniquely determine three-dimensional source location from amplitude alone. Arrays can estimate direction and travel-time differences, but atmospheric refraction and wind introduce biases.

Preserve uncertainty ellipsoids or posterior distributions. Distinguish a detected acoustic event from an identified physical source.

## 41. Planetary regimes: Earth

Earth provides the best-characterized acoustic reference with abundant infrasound, atmospheric ducts, wind/temperature refraction, ground coupling and biological sound. Its humid-air relaxation absorption, density, gravity and surface conditions must not be copied to other planets.

Use Earth datasets to validate generic solver behavior, not to define all planetary parameters.

## 42. Planetary regimes: Mars

Mars is a low-pressure CO2-dominated atmosphere with strong intrinsic high-frequency attenuation, measurable dispersion, weak acoustic impedance and large near-surface thermal gradients. Perseverance provides a unique in-situ benchmark for sound speed, attenuation, wind turbulence, dust devil acoustics and discharge signatures. <Cite refs={["turn699269search0","turn699269search1","turn699269search8","turn754680search1"]}/>

The soundscape is very quiet at distance; high-frequency sources may become inaudible quickly, while low-frequency signals propagate farther. A Mars profile must use pressure, temperature, composition and height-dependent acoustic properties.

## 43. Planetary regimes: Venus

Venus has a dense CO2 atmosphere with high acoustic impedance, high temperature and non-ideal thermodynamic behavior near the surface. Acoustic models have explored propagation and sensing at cloud-deck/upper-atmosphere altitudes and infrasound in the dense lower atmosphere. <Cite refs={["turn754680search8","turn754680search69"]}/>

At high pressure and temperature, ideal-gas acoustic formulas may be inadequate. Use real-gas thermodynamics and transport properties; distinguish the surface from the much cooler cloud-level environment.

## 44. Planetary regimes: Titan

Titan's nitrogen-methane atmosphere is cold and dense enough to support comparatively low acoustic absorption in modeled conditions. Huygens acoustic measurements constrain sound speed, and a vertical model including heat capacities, viscosity and thermal conductivity predicts relatively long-range propagation with modest transmission loss. <Cite refs={["turn754680search11"]}/>

Titan sound propagation must account for methane fraction, temperature structure, winds and possible surface-liquid boundary interactions. Do not assume Mars-like high-frequency attenuation.

## 45. Giant planets and ice giants

Jupiter, Saturn, Uranus and Neptune have deep atmospheres with pressure-dependent composition and thermodynamics. Sound speed changes strongly with depth and gas mixture; cloud layers and convective structures generate sources and refractive boundaries. At great depths, high pressure and non-ideal effects become important.

A planetary probe acoustic model should use local thermodynamic state and gas composition, not one surface-like constant. Global propagation through deep giant-planet atmospheres is a specialist problem.

## 46. Exospheres and tenuous atmospheres

In very tenuous exospheres, ordinary continuum sound propagation may not be meaningful because molecular collisions are too infrequent to sustain a conventional acoustic wave. A microphone-like sensor can still detect structure-borne vibration, impacts or electromagnetic pickup, but those are not atmospheric sound.

Seedrift should disable or replace atmospheric acoustics when the local mean free path invalidates the continuum model. Preserve solid-borne and electromagnetic channels independently.

## 47. Coupling to existing Seedrift systems

Potential interfaces:
- AtmosphereController supplies pressure, temperature, composition, wind and vertical-layer state.
- WeatherController supplies weather event context but is not itself an acoustic propagation model.
- Aerosol/dust systems supply particle loading, saltation and impacts.
- Volcanology and impact systems provide physical source-time functions and event energy partitions.
- Atmospheric electricity supplies discharge events and their separate EM/acoustic signatures.
- Terrain/material systems provide ground impedance and surface scattering classes.
- Creature acoustics supplies biological source and listener state.
- Observatory systems provide microphone arrays, calibration, sampling and data products.
- Seismology provides solid-earth wave coupling through explicit interface fluxes.

Do not duplicate atmospheric state or create competing event authorities.

## 48. Proposed Seedrift architecture

A layered architecture is recommended:
1. **Source layer:** physical source event and source-time function.
2. **Medium layer:** atmospheric thermodynamic/acoustic profile.
3. **Propagation layer:** frequency-dependent attenuation, refraction, wind and boundaries.
4. **Receiver layer:** microphone/creature ear/structure response.
5. **Inference layer:** detection, classification, localization and uncertainty.
6. **Presentation layer:** spatialized audio and visual/audio feedback.

Physical source, propagated wave, sensor observation and rendered audio are distinct artifacts linked by stable event identity.

## 49. Proposed logical services

Proposals only; not verified current runtime components:
1. AtmosphericAcousticProfileService
2. GasMixtureAcousticProperties
3. RealGasSoundSpeedService
4. FrequencyDependentSoundSpeedService
5. MolecularRelaxationAbsorptionService
6. ViscothermalAbsorptionService
7. RarefiedGasAcousticValidityService
8. AcousticImpedanceService
9. AcousticSourceRegistry
10. AcousticSourceTimeFunctionService
11. SourceDirectivityService
12. AtmosphericAcousticPropagationService
13. AcousticGeometricSpreadingService
14. AcousticRefractionRayTracer
15. AcousticParabolicEquationBridge
16. AcousticTurbulenceScatteringService
17. WindAdvectionAcousticsService
18. AtmosphericAcousticDuctService
19. InfrasoundPropagationService
20. AcousticGroundBoundaryService
21. AcousticSurfaceCouplingService
22. AtmosphereSeismicCouplingService
23. AtmosphereOceanAcousticCouplingService
24. AtmosphereIceAcousticCouplingService
25. DustDevilAcousticSourceService
26. SaltationImpactAcousticService
27. ElectricalDischargeAcousticBridge
28. VolcanicInfrasoundSourceService
29. ImpactAirblastSourceService
30. WeatherAcousticSourceService
31. BiologicalAcousticSourceBridge
32. MovingSourceDopplerService
33. AcousticEnergyLedger
34. MicrophoneTransferFunctionService
35. WindNoiseAndPlatformCouplingService
36. AcousticSamplingAndAliasingService
37. AcousticSignalProcessingService
38. AcousticEventDetectionService
39. AcousticSourceClassificationService
40. AcousticLocalizationAndUncertaintyService
41. PlanetaryAcousticRegimeProfile
42. AcousticObservationProvenanceService
43. AcousticSchedulerAndBudgetService
44. AcousticModelValidityRegistry
45. AcousticReferenceValidationCorpus

## 50. Data contracts

**AtmosphericAcousticProfile:** body, region, altitude grid, pressure, temperature, composition, density, sound speed by band, attenuation by mechanism, wind vector, turbulence statistics, validity and uncertainty.

**AcousticSourceEvent:** event ID, owner, source class, location, orientation, motion, source-time function, spectrum, directivity, duration, near-field model and energy budget.

**PropagationPath:** source/receiver geometry, atmospheric profile version, frequency bands, travel time, refraction path, wind correction, geometric spreading, attenuation components, boundary interactions and uncertainty.

**AcousticFieldSample:** pressure perturbation, particle velocity, phase, frequency, intensity, position, time and source lineage.

**ReceiverResponse:** sensor/listener ID, transfer function, orientation, bandwidth, dynamic range, noise, mounting/coupling and calibration.

**AcousticObservation:** raw waveform, sample rate, calibration, filters, noise model, timebase, event candidates and provenance.

**AcousticDetection:** event ID, detection confidence, time/frequency features, candidate source classes, localization uncertainty and evidence references.

**AcousticEnergyTransfer:** source energy, radiated acoustic energy, atmospheric dissipation, surface absorption, scattered energy and received energy.

## 51. Conservation and coupling requirements

- Source mechanical/thermal/electrical energy is partitioned among acoustic radiation, heat, deformation, electromagnetic emission and other products.
- Propagation losses transfer acoustic energy to medium heating, scattering, boundary absorption or other explicitly represented reservoirs.
- Refraction changes wave paths and arrival times but does not create acoustic energy.
- Wind changes propagation and exchanges energy/momentum with the acoustic field under the selected approximation.
- Interface coupling transfers energy between atmosphere, solid ground, ocean or ice exactly once.
- Microphone response transforms physical pressure into electrical signal; it does not alter the environmental acoustic field.
- Audio gain, compression and spatialization are presentation transformations, not physical energy.
- Source events from lightning, impacts and eruptions must share lineage with their parent event energy budgets to prevent double counting.

## 52. Safeguards and failure modes

1. Do not use a universal planetary speed of sound.
2. Derive sound speed from composition, thermodynamic state and frequency regime.
3. Use real-gas equations of state where ideal-gas assumptions fail.
4. Keep phase velocity and group velocity distinct in dispersive regimes.
5. Preserve molecular relaxation absorption separately from classical viscothermal loss.
6. Do not reuse terrestrial humid-air absorption tables for alien mixtures.
7. Track pressure and density, not temperature alone.
8. Declare continuum validity and Knudsen-number limits.
9. Do not run continuum acoustics in an effectively collisionless exosphere.
10. Keep geometric spreading separate from absorption.
11. Preserve source directivity and source dimensions.
12. Distinguish near-field generation from far-field propagation.
13. Use a documented handoff from shocks/blasts to linear acoustics.
14. Include wind vectors and shear in propagation.
15. Use vertical temperature/composition profiles where refraction matters.
16. Do not treat atmospheric turbulence as generic audio noise.
17. Preserve turbulence scale and propagation-range assumptions.
18. Allow shadow zones and upward/downward refraction.
19. Do not assume attenuation is constant with altitude.
20. Make attenuation frequency-, pressure- and temperature-dependent.
21. Include dust/aerosol scattering only with a valid particle model.
22. Distinguish infrasound from audible sound and ultrasound.
23. Do not infer absence of an event from a sensor band that cannot observe it.
24. Use atmospheric ducts only when the profile supports them.
25. Do not extrapolate local ray tracing to global infrasound without validation.
26. Keep ground impedance distinct from atmospheric absorption.
27. Couple atmosphere and ground waves through explicit interface energy flux.
28. Keep underwater acoustics as a separate propagation medium.
29. Model ice as a solid elastic medium, not as atmospheric gas.
30. Distinguish air-coupled signals from structure-borne vibration.
31. Tie dust-devil acoustics to vortex geometry and wind state.
32. Separate saltation impacts from airborne propagation.
33. Preserve ambiguity between direct microphone impacts and structure transmission.
34. Tie discharge booms to discharge event timing and energy.
35. Separate electromagnetic pickup from delayed acoustic arrival.
36. Do not label every crackle as lightning or every impulse as a pressure wave.
37. Tie volcanic infrasound to eruption source dynamics.
38. Partition impact energy between acoustic, seismic and crater/ejecta channels.
39. Do not trigger fixed sound effects independent of physical source state.
40. Keep biological source spectra separate from medium transfer.
41. Use listener frequency sensitivity and thresholds, not a universal hearing radius.
42. Apply Doppler from relative motion and propagation direction.
43. Compare SPL only with declared reference pressure and medium conventions.
44. Keep acoustic pressure and intensity distinct.
45. Model microphone transfer function, bandwidth and directionality.
46. Include windscreen, mast and platform coupling.
47. Include sampling, anti-alias filtering, quantization and noise.
48. Preserve raw waveform separately from filtered and classified outputs.
49. Account for timing uncertainty in localization.
50. Do not localize a 3-D source from one amplitude-only microphone.
51. Preserve model validity and uncertainty in every propagation result.
52. Bound active sources, paths, rays, frequency bands and event lifetimes.
53. Schedule expensive propagation only when sources/listeners require it.
54. Keep current creature acoustic behavior distinct from the proposed planetary solver.
55. Reuse AtmosphereController as state authority; do not create duplicate atmosphere state.
56. Never let audio presentation gain alter physical propagation or energy accounting.

## 53. Integrated scenarios

1. A compact impact source radiates a broadband pulse into a thin CO2 atmosphere.
2. The same source is heard differently at two distances because high frequencies attenuate faster.
3. A low-frequency infrasound component travels beyond the audible range.
4. A midday Martian thermal gradient bends sound upward and creates a near-ground quiet zone.
5. A night-time inversion bends sound back toward the surface.
6. A seasonal pressure change alters acoustic impedance and source coupling.
7. CO2 relaxation produces frequency-dependent speed and attenuation.
8. A methane-nitrogen atmosphere supports a longer-range sound path than a thin CO2 atmosphere under modeled conditions.
9. A dense hot CO2 atmosphere uses real-gas sound speed and high acoustic impedance.
10. A dust devil generates low-frequency vortex pressure fluctuations.
11. Saltating grains create high-frequency impulses near a rover microphone.
12. A microphone records a wind gust and grain impacts, while independent sensors constrain the vortex.
13. A dust storm changes both atmospheric attenuation and wind-noise contamination.
14. An electrical discharge produces an EM pulse followed by a delayed acoustic crackle.
15. A sensor cable couples EM energy and creates a false near-instantaneous waveform component.
16. A volcanic explosion produces an infrasound source-time function.
17. A lava fountain produces continuous turbulent acoustic energy.
18. An impact creates a nonlinear airblast that transitions to a far-field acoustic wave.
19. A thunderstorm-like convective cell produces turbulent ambient noise and a separate discharge event.
20. A creature call propagates through an alien atmosphere with shifted attenuation and hearing range.
21. A moving creature call produces a Doppler shift at a stationary listener.
22. A surface microphone and an elevated microphone receive different signals due to vertical refraction.
23. A wind shear layer creates a duct and distant acoustic arrival.
24. A profile change opens or closes an acoustic shadow zone.
25. A ground material absorbs some frequencies and reflects others.
26. A seismic event couples a surface wave into an atmospheric pressure wave.
27. An ocean-world atmosphere transfers a source into underwater acoustic propagation at the interface.
28. An icequake produces both elastic ice waves and atmospheric sound.
29. A sensor array localizes a source with uncertainty due to unknown wind profile.
30. A single microphone detects an event but cannot uniquely infer 3-D source position.
31. A microphone's sampling rate excludes a high-frequency component from its observable band.
32. A rover platform resonance is separated from the environmental source.
33. An acoustic instrument uses a known laser source to infer local sound speed.
34. A Titan probe uses active acoustic measurements to constrain the atmospheric profile.
35. A Venus aerostat uses real-gas acoustic properties at its deployment altitude.
36. A giant-planet probe uses depth-dependent sound speed and local thermodynamic state.
37. An exosphere model disables ordinary airborne sound and preserves structure-borne impacts.
38. A regional audio renderer uses a low-cost approximation while a local science microphone uses a high-resolution solver.

## 54. Implementation order and resource tiers

**Tier 0 — contracts and physical profiles:** units, sound speed, impedance, composition/pressure/temperature profiles, validity ranges and event provenance.

**Tier 1 — local frequency-band propagation:** geometric spreading, band-dependent attenuation, wind correction, source directivity and receiver response.

**Tier 2 — vertical refraction and boundaries:** layered sound-speed profiles, local ray tracing, surface impedance and shadow zones.

**Tier 3 — source specializations:** dust-devil turbulence, saltation impacts, volcanic infrasound, impact airblasts and electrical-discharge acoustic signatures.

**Tier 4 — observation and inference:** microphone response, wind noise, sampling, event detection, localization and uncertainty.

**Tier 5 — regional/global specialist models:** parabolic-equation propagation, infrasound ducts, stochastic turbulence and coupled atmosphere-ground/ocean/ice models.

**Tier 6 — high-fidelity research:** nonlinear blast/CFD, kinetic rarefied-gas acoustics, full-wave numerical methods and coupled aeroacoustics.

The current Seedrift runtime has bounded creature acoustics with obstruction rays, weather/wind coupling and material absorption, but it does not implement the atmospheric physical propagation layers described here. Existing acoustic gameplay should not be replaced by an unbounded solver; the proposed service can later provide a medium response or specialized science path.

## 55. Open research questions

- Which atmospheric property tables are sufficient for each target planetary atmosphere?
- How should frequency-dependent CO2 relaxation be approximated across large temperature/pressure ranges?
- What is the practical threshold for switching from continuum to kinetic acoustics?
- Which runtime propagation method best balances diffraction, refraction and cost?
- How should wind and turbulence statistics be downscaled to local paths?
- How should acoustic particle scattering be represented in dust-rich atmospheres?
- Which source classes need nonlinear near-field solvers?
- How should coupled air-ground energy transfer be represented on porous regolith?
- How can the current creature acoustic engine consume medium-specific propagation without duplicating state?
- What are defensible sound-speed/attenuation profiles for Venus, Titan and giant planets at mission altitudes?
- Which sensor suite best separates acoustic pressure, wind noise, structure vibration and EM pickup?
- How can infrasound and audible-band simulation share source events without duplicating energy?
- How should uncertainty in atmospheric profiles propagate into source localization and event classification?

## 56. Research synthesis and Seedrift recommendation

Planetary atmospheric acoustics should be a physically separate medium-propagation layer connected to source events, not a global audio filter. The key causal chain is: source dynamics produce a waveform; atmospheric thermodynamics and composition determine acoustic properties; wind, stratification and turbulence alter the path; boundaries exchange or dissipate energy; receivers transform pressure into observations; inference estimates source and environment with uncertainty.

Mars demonstrates why composition- and frequency-dependent acoustics matter. Titan and Venus show that planetary regimes can differ in opposite directions: Titan can support relatively low-loss propagation in modeled conditions, while Mars's low-pressure CO2 strongly attenuates high frequencies and Venus's dense CO2 requires real-gas treatment. Seedrift should therefore use planet-specific profiles, bounded multi-fidelity propagation and explicit event/energy lineage. Runtime creature acoustics remains a separate, already-existing system that can later consume this richer medium model through a narrow contract.

## 57. Current runtime status and scope boundary

This document does not claim that Seedrift currently implements frequency-dependent planetary sound speed, molecular relaxation, rarefied-gas acoustics, parabolic-equation propagation, atmospheric infrasound ducts, acoustic refraction, scientific microphone simulation, volcanic infrasound or coupled atmosphere-ground acoustic solvers.

The current runtime includes bounded creature acoustic propagation, obstruction rays, weather/wind coupling and material absorption. It lacks frequency bands, diffraction, refraction and reverberation. This research proposes a future atmospheric physical layer; no runtime code was changed.

## Selected references

1. Maurice et al. (2022), “In situ recording of Mars soundscape,” *Nature*. https://doi.org/10.1038/s41586-022-04679-0
2. Chide et al. (2022), “The sound of a Martian dust devil,” *Nature Communications*. https://doi.org/10.1038/s41467-022-35100-z
3. “Geographical, Seasonal and Diurnal Variations of Acoustic Attenuation, and Sound Speed in the Near-Surface Martian Atmosphere” (2024), *JGR: Planets*. https://doi.org/10.1029/2023JE008257
4. “Acoustic Propagation in the Near-Surface Martian Atmosphere” (2024), *JGR: Planets*. https://doi.org/10.1029/2024JE008469
5. “Measurements of sound propagation in Mars' lower atmosphere” (2023), *Earth and Planetary Science Letters*. https://doi.org/10.1016/j.epsl.2023.118200
6. “Acoustic properties in the low and middle atmospheres of Mars and Venus” (2016), *JASA*. https://doi.org/10.1121/1.4960784
7. “A model for the vertical sound speed and absorption profiles in Titan's atmosphere based on Cassini-Huygens data” (2012), *JASA*. https://doi.org/10.1121/1.3699205
8. Ainslie & Leighton (2016), “Sonar equations for planetary exploration,” *JASA*. https://doi.org/10.1121/1.4961025
9. “The Dissipation Regime of Turbulence on Mars Observed With Microphone Data From the Mars 2020 Perseverance Rover” (2026), *Geophysical Research Letters*. https://doi.org/10.1029/2025GL117975
10. “An acoustic investigation of the near-surface turbulence on Mars” (2024), *JASA*. https://doi.org/10.1121/10.0023352
11. “Acoustics Reveals Short-Term Air Temperature Fluctuations Near Mars' Surface” (2022), *Geophysical Research Letters*. https://doi.org/10.1029/2022GL100333
12. “Wind and Turbulence Observations With the Mars Microphone on Perseverance” (2023), *JGR: Planets*. https://doi.org/10.1029/2022JE007547
13. “Discussion of sound propagation through the turbulent Martian atmosphere and implications for inference of turbulence spectra” (2024), *JASA*. https://doi.org/10.1121/10.0028166
14. NASA/JPL (2025), “NASA Rover Detects Electric Sparks in Mars Dust Devils, Storms.” https://www.jpl.nasa.gov/news/nasa-rover-detects-electric-sparks-in-mars-dust-devils-storms/
15. NASA, “Sounds of Mars.” https://science.nasa.gov/mission/mars-2020-perseverance/sounds-of-mars/

---
**Completion:** Research and proposed architecture documented. No runtime code changed; no tests, audits, benchmarks or gameplay validation performed.
