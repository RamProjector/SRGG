# Seedrift Planetary Seismic Noise, Instrument Self-Noise, Environmental Noise Climatology, Sensor Coupling and Observatory Network Design Research — 2026-12-02

**Date:** 2026-12-02  
**Repository:** `RamProjector/SRGG`  
**Target branch:** `feature/biome-ground-cover-instancing`  
**Status:** research and architecture guidance only; no runtime implementation claimed.

## 1. Scope and central conclusion

This document studies the complete observation environment around planetary seismology: the physical noise field, instrument self-noise, mechanical coupling, lander and platform interference, environmental cycles, sensor placement, calibration, network geometry, data quality, event detectability and long-duration observatory operations.

It covers:
- seismic noise as a frequency-dependent, time-varying physical field;
- power spectral density, amplitude spectral density, probability distributions and noise models;
- intrinsic sensor and electronics noise;
- thermal, pressure, wind, tilt, gravity-gradient, magnetic, acoustic, hydrological and ocean-generated interference;
- lander, spacecraft, tether, solar-panel, deployment and platform resonances;
- lunar thermal moonquakes, regolith and the poorly constrained natural lunar noise floor;
- Mars InSight SEIS observations and environmental-noise lessons;
- ocean-bottom seismic noise, microseisms, infragravity waves, currents, compliance and coupling;
- cryoseismic and icy-world noise sources;
- instrument burial, shielding, anchoring, vaults, leveling and isolation;
- sensor orientation, clock synchronization, dynamic range and calibration;
- station siting, network geometry, coverage, redundancy and communication;
- signal detection, noise decorrelation, polarization and event classification;
- long-term noise climatology, environmental metadata and reproducible archives;
- autonomous planetary observatories, power budgets, thermal survival and fault tolerance;
- deterministic Seedrift architecture and integration with prior impact/seismic research.

**Central conclusion:** an instrument does not record “the earthquake.” It records the convolution of ground motion, sensor transfer function, installation coupling, platform motion, environmental interference, electronics and sampling. A credible observatory model must represent those pathways independently. Quiet conditions are not a permanent property of a planet: they vary by location, frequency, local time, season, weather, tides, illumination and instrument state.

The most important operational implication is that **noise must be modelled before detectability is claimed**. A predicted seismic source that exceeds a theoretical instrument sensitivity may still be undetectable because platform resonances, pressure coupling, thermal glitches, tilt or local environmental noise dominate the relevant frequency band.

## 2. What seismic noise means

### 2.1 Signal, noise and interference are contextual

A waveform component is not intrinsically signal or noise. A wind-driven ground vibration is noise for a marsquake study but a useful signal for atmospheric boundary-layer research. A thermal moonquake is noise for impact detection but a target signal for studying regolith thermal stress. A current-induced tilt signal can obscure seismic motion while revealing ocean-bottom circulation.

Seedrift should classify observations relative to a scientific or gameplay task:
- target signal;
- environmental background;
- transient interference;
- instrument artifact;
- uncertain or mixed-origin observation.

Never permanently label a waveform as noise without preserving the raw record and the context of the classification.

### 2.2 Noise is spectral

A single scalar “noise level” hides the fact that different sources dominate different frequency bands. Wind buffeting, platform resonances, microseisms, tilt, electronic noise and thermal drift have different spectral shapes. A station may be excellent for one period range and unusable for another.

### 2.3 Noise is statistical and time-varying

Ambient noise is often described with probability distributions of power spectral density (PSD) over time windows. Median spectra summarize typical conditions, while lower and upper percentiles show quiet and noisy intervals. A single average can hide intermittent storms, instrument glitches and diurnal changes.

### 2.4 Environmental and instrument noise must be separated

Environmental noise enters through the ground, atmosphere, fluid, platform or local objects. Instrument self-noise arises within the sensor, feedback electronics, digitizer, clock, power supply or mechanical assembly. In practice, the recorded data can contain both, and the separation requires independent sensors, calibration, cross-comparison or physical modelling.

## 3. Frequency-domain representations

### 3.1 Power spectral density

For a stationary random process x(t), the PSD describes how signal power is distributed across frequency. In practice, seismic PSD estimates are often computed over finite windows using Welch-style averaging or related estimators.

The PSD has units squared per hertz, for example:
- acceleration PSD: (m/s²)²/Hz;
- velocity PSD: (m/s)²/Hz;
- displacement PSD: m²/Hz.

### 3.2 Amplitude spectral density

Amplitude spectral density (ASD) is the square root of PSD:

\[
ASD(f)=\sqrt{PSD(f)}
\]

ASD is commonly expressed as displacement, velocity or acceleration per square-root hertz. The physical quantity and units must always be stated. Do not compare an acceleration ASD directly with a displacement ASD without applying the frequency-dependent conversion.

### 3.3 Fourier and transfer-function conventions

For harmonic frequency f, angular frequency is \(\omega=2\pi f\). In the frequency domain, ideal differentiation multiplies by \(i\omega\), and integration divides by \(i\omega\), subject to treatment of zero frequency and instrument response. Therefore acceleration, velocity and displacement spectra differ strongly at low frequencies.

A robust archive stores the raw counts and the calibration/response metadata needed to convert them into physical units. It should not store a spectrum without specifying the input quantity, window, estimator, taper, overlap, sampling rate and response correction.

### 3.4 Instrument response

A sensor's transfer function maps ground motion into measured voltage or digital counts. It includes mechanical resonance, damping, feedback, analog filtering, digitization and calibration gain. A corrected ground-motion spectrum depends on an accurate response model and valid calibration state.

### 3.5 Spectral percentiles

A noise probability density function or percentile representation can distinguish:
- typical background;
- quiet windows;
- noisy windows;
- rare transients;
- seasonal and local-time changes.

A planet-wide “noise map” should therefore include frequency band and percentile, not one universal value per region.

## 4. Global and terrestrial noise models as methodological references

### 4.1 Peterson low- and high-noise models

Peterson's New Low Noise Model (NLNM) and New High Noise Model (NHNM) are empirical reference envelopes derived from terrestrial seismic observations. They are useful for comparing station performance and identifying unusually quiet or noisy frequency bands.

They are not universal planetary laws. Earth ocean microseisms, human activity, atmosphere and geology shape the empirical curves. A Mars, Moon, Titan or Europa station requires its own background model.

### 4.2 Why terrestrial models cannot be copied directly

The absence of oceans can remove a major source of microseismic energy, but other sources may become dominant. Mars InSight experienced strong wind/pressure and lander-related contamination despite a comparatively quiet seismic environment. The Moon lacks atmospheric pressure loading but has thermal moonquakes, tilt artifacts and poorly constrained natural microseismic noise. Ocean worlds have fluid and ice-related sources unlike terrestrial land stations.

### 4.3 Noise models are site-specific

Even within one planet, local geology, elevation, slope, regolith thickness, atmospheric circulation, wind exposure, proximity to ocean or ice, and station installation can change the noise spectrum. Seedrift should maintain body-class priors and site-specific updates rather than impose a global curve.

## 5. Instrument self-noise

### 5.1 Mechanical sensor noise

Mechanical elements can produce thermal Brownian motion, friction, suspension noise, flexure, damping noise and internal resonances. Sensor geometry and material properties determine the frequency dependence.

### 5.2 Feedback and capacitive sensing

Broadband seismometers often use feedback to hold a proof mass near a reference position. Capacitive displacement sensors and feedback circuits introduce electronic and electrostatic noise. Force rebalance, electrostatic actuation and mechanical centering can introduce additional disturbances.

### 5.3 Electronics and digitization

Noise sources include:
- amplifier voltage/current noise;
- resistor thermal noise;
- reference-voltage instability;
- analog-to-digital quantization;
- clock jitter;
- power-supply ripple;
- electromagnetic interference;
- digital processing and telemetry artifacts.

The digitizer should not be assumed to be the dominant noise source. In a well-designed broadband system, ambient environmental noise may exceed quantization noise over much of the band.

### 5.4 Thermal drift and stress relaxation

Large temperature gradients can change sensor geometry, spring constants, alignment, cable stress and mechanical contact. Stress relaxation can generate discrete transient glitches that resemble impulsive seismic signals. Temperature can also shift resonance frequencies and alter instrument gain or phase.

### 5.5 Magnetic and electrostatic coupling

Magnetic fields can interact with magnetic components, cables and conductive structures. Electrostatic forces can act on sensor masses or exposed components. Whether these terms matter depends on sensor design and the local electromagnetic environment; they should be measured or bounded, not assumed dominant.

### 5.6 Self-noise measurement

Self-noise is difficult to measure directly when ambient ground noise is larger. Methods include:
- side-by-side comparison of nominally identical sensors;
- three-cornered-hat and cross-spectral approaches;
- coherence analysis;
- theoretical component noise budgets;
- laboratory characterization in quiet environments;
- calibrated mechanical/electrical excitation.

Comparison methods require care: correlated environmental noise, different coupling and transfer-function mismatch can bias estimates.

### 5.7 Redundancy and sensor pairs

Two or three sensors at one site can help identify common ground motion and independent instrument noise. Common-mode environmental noise can remain correlated, while self-noise may be less correlated. Redundancy costs mass and power, so planetary mission designs may use it selectively.

## 6. Environmental noise sources on solid planetary surfaces

### 6.1 Wind loading

Wind can act directly on the sensor housing, cable, thermal shield, lander, solar panels, mast and nearby structures. It can also deform the ground through pressure fluctuations. A shield around the seismometer does not isolate it from the vibration of the lander or the soil beneath the shield.

### 6.2 Pressure fluctuations

Atmospheric pressure changes load the ground and can produce elastic deformation. Pressure can also act on cavities, porous regolith, structures and instrument housings. The coupling depends on atmospheric density, ground permeability, local topography and sensor installation.

### 6.3 Thermal gradients

Day-night and seasonal temperature changes can produce:
- ground expansion and contraction;
- thermal cracking;
- instrument drift;
- cable movement;
- differential expansion across a lander;
- mechanical stress relaxation;
- local convection or thermal radiation changes.

A thermal sensor array around the seismometer can help separate ground temperature from instrument temperature.

### 6.4 Tilt and rotation

A seismometer intended to measure horizontal acceleration can be sensitive to tilt because gravity projects onto its horizontal axes. Small rotations can create apparent acceleration. Tiltmeters and multi-axis inertial sensors help identify this contamination.

### 6.5 Gravity-gradient and mass redistribution

Nearby moving masses, fluid redistribution or platform motion can produce small gravitational effects. For ordinary seismic event detection these may be negligible, but long-period gravimetry and ultra-low-frequency seismology may require them.

### 6.6 Local granular motion

Dust devils, avalanches, grain saltation, regolith creep, frost movement, falling rocks and nearby impacts can produce local transients. These may be physically real ground motion but not deep seismic events. Microphones, pressure sensors, cameras and dust sensors provide context.

### 6.7 Human and robotic activity

Drilling, sample acquisition, rover locomotion, robotic arm movement, wheel contact, deployment mechanisms and lander operations can contaminate the record. A mission should publish operation schedules and instrument activity logs to support data flagging.

### 6.8 Local topography and geological heterogeneity

Slopes, cliffs, boulders, crater walls, cavities and shallow layers can amplify or filter ground motion. Site amplification may make a station sensitive to some frequencies and poor at others. A station's transfer function includes local geology, not only the instrument.

## 7. Mars InSight: lessons from real planetary observations

### 7.1 A quiet planet is not a quiet station

Mars lacks Earth's extensive surface oceans and therefore lacks the same global ocean-generated microseism background. Nevertheless, the InSight SEIS instrument recorded wind, pressure, lander and thermal disturbances.

### 7.2 Wind and lander coupling

Wind-driven vibration of the lander, cables and nearby structures can enter the seismometer through mechanical and ground pathways. A sensor shield protects against some direct disturbance but cannot eliminate all platform-mediated vibration.

### 7.3 Diurnal variation

Martian seismic noise changes with local time. Daytime turbulence and wind can increase noise; nighttime windows can be quieter. The degree of contrast also changes seasonally and over the mission lifetime. A fixed daily quiet window is therefore not guaranteed.

### 7.4 Instrument resonances

Narrow-band spectral peaks can be generated by lander or instrument resonances. Their frequencies and amplitudes may vary with temperature and wind. A persistent narrow-band feature is not automatically a planetary resonance.

### 7.5 Glitches

Thermal stress relaxation and instrument-internal processes can create impulsive transients. Some glitches can be comparable in amplitude to weak marsquakes. Detection systems must use polarization, waveform shape, spectral behavior, temperature context and instrument state.

### 7.6 Independent environmental monitoring

Barometers, wind sensors, temperature probes and platform telemetry are essential. Environmental data enable decorrelation and classification. A seismic station without context sensors may detect events but struggle to explain them.

### 7.7 In-situ model updating

Pre-mission noise budgets are hypotheses. Once deployed, measured spectra, transient rates and environmental correlations should update the noise model. Pinot et al. (2024) evaluated the SEIS noise model against in-situ measurements and found that pressure and lander noise were important contributors, while some pre-mission estimates were revised.

### 7.8 Lessons for Seedrift

- Do not equate low ambient seismic background with high event detectability.
- Model the entire mechanical path from environment to platform to sensor.
- Include local-time and seasonal noise windows.
- Keep resonance modes distinct from planetary normal modes.
- Preserve glitches as raw observations with artifact annotations.
- Use independent environmental sensors to support event discrimination.

## 8. Lunar noise and thermal moonquakes

### 8.1 Lack of atmospheric pressure noise

The Moon has no substantial atmosphere, so ordinary wind and atmospheric pressure loading are absent. This removes an important terrestrial and Martian class of interference.

### 8.2 Thermal moonquakes

Lunar surface temperature changes drive thermal expansion and contraction in rocks and regolith. Repeated heating/cooling can generate recurring shallow events, often associated with sunrise/sunset transitions. These are real seismic sources, not instrument noise.

### 8.3 Regolith and local scattering

Loose regolith and highly fractured near-surface material scatter waves and complicate source interpretation. Local granular movement can also generate high-frequency transients.

### 8.4 Apollo noise-floor limitations

Apollo data provide a valuable record, but the true natural lunar seismic background is not fully constrained in all frequency bands. Some low-noise intervals appear limited by instrument self-noise, and horizontal channels can be affected by tilt. Absence of a detected background signal does not prove the physical background is zero.

### 8.5 Polar environments

Apollo stations were not a comprehensive sample of lunar polar environments. Polar illumination, shadowing, thermal cycling, ice occurrence and topography differ substantially. Noise climatology at permanently shadowed or intermittently illuminated terrain remains uncertain.

### 8.6 Micrometeorite impacts

Small impacts can contribute to the seismic background and may form a natural stochastic source field. Their contribution depends on impact flux, source coupling, regolith and instrument bandwidth.

### 8.7 Passive seismic imaging

Ambient noise and repeated thermal moonquakes can potentially be used as illumination sources for subsurface imaging. However, source distribution and repeatability assumptions must be tested; a thermal source is not necessarily spatially uniform or stationary.

## 9. Earth and ocean-bottom seismic noise as analogues

### 9.1 Primary microseisms

Ocean surface waves interacting with coastlines and bathymetry can generate seismic energy at frequencies related to the ocean swell. The primary microseism is commonly associated with periods comparable to ocean-wave periods.

### 9.2 Secondary microseisms

Nonlinear interactions of opposing ocean waves can generate a strong double-frequency seismic source. This is a major component of Earth's ambient seismic field and is absent or altered on planets without large liquid oceans.

### 9.3 Infragravity-wave compliance noise

Long-period ocean waves create pressure fluctuations that deform the seafloor. The response depends on water depth and wave wavelength. Pressure sensors can help model or remove this noise.

### 9.4 Bottom-current tilt noise

Ocean-bottom currents exert drag on instrument housings, cables and attached structures. The resulting tilt can contaminate horizontal components and sometimes couple into vertical channels. Low-profile hydrodynamic designs and burial can reduce some of this effect.

### 9.5 Shallow-water wave noise

Shallow-water instruments experience stronger coupling to surface-wave orbital motion and pressure loading. Noise can be substantially different from deep-ocean deployments.

### 9.6 Animal and sediment transients

Animals contacting sensors, bubbles moving through sediments and local sediment motion can produce short transients. They should be retained and classified rather than blindly removed.

### 9.7 Lessons for ocean worlds

An ocean-world seismometer deployed on the seafloor or within an ice shell will face different noise sources depending on the coupling path. Water-column pressure waves, currents, ice cracking, tides, ocean circulation and lander/platform resonances need independent monitoring.

## 10. Icy-world and cryoseismic noise

### 10.1 Tidal loading

Orbital forcing can impose periodic stress on an ice shell. Tidal cracking and frictional slip may generate real cryoseismic events. Their occurrence can be phase-locked or statistically related to orbital phase.

### 10.2 Thermal cracking

Surface temperature gradients and seasonal illumination can generate tensile stress and fracture events. This may be particularly relevant near day-night boundaries, polar terrain and active fractures.

### 10.3 Ocean and ice-shell coupling

A liquid ocean can generate pressure fluctuations and hydrodynamic loading on the ice shell. Ice-ocean interfaces and basal topography can influence both the physical noise field and propagation of seismic waves.

### 10.4 Cryovolcanism and plume activity

Plume jets, venting, geyser-like eruptions and particle impacts can produce mechanical/acoustic/seismic signals. These are environmental sources and may also be science targets.

### 10.5 Icequakes versus impacts

Icequakes may have different source mechanisms, spectral content and temporal relationships than impact events. However, source ambiguity remains when only one station is available. Event classification should retain confidence and competing hypotheses.

### 10.6 Titan and Dragonfly implications

Recent modelling of a short-period seismometer for Titan evaluates body-wave detectability of tidal ice cracking under realistic source and noise assumptions. This demonstrates that detectability depends on source geometry, attenuation, interior structure and expected background noise—not merely nominal sensor sensitivity.

## 11. Platform, lander and deployment-system noise

### 11.1 Mechanical resonances

Lander structures, decks, legs, solar arrays, booms, cables and thermal shields have natural modes. Environmental forcing can excite these modes and produce narrow-band or transient features.

### 11.2 Cable and tether coupling

A cable can transmit vibration, thermal stress and electrostatic disturbance. Cable routing, slack, anchoring and material stiffness influence coupling. A sensor can be mechanically isolated from the main lander yet remain coupled through a tether.

### 11.3 Deployment contact

A sensor dropped or placed on loose soil may not achieve stable coupling. A deployment mechanism can compact soil unevenly or leave the sensor rocking on a few contact points. Installation quality must be recorded.

### 11.4 Burial and anchoring

Burial can reduce wind and thermal effects and improve mechanical coupling, but depth, soil stiffness, compaction and local stratigraphy matter. Drilling can itself create disturbed zones. Anchoring in rock can provide stable coupling but may be difficult on fractured or porous substrates.

### 11.5 Vaults and shields

A vault protects from direct thermal and mechanical disturbances, but may create its own resonances or couple to the ground in undesirable ways. Shielding is not a substitute for a good site and platform design.

### 11.6 Platform operations schedule

Every operation that can excite the platform should have a timestamped activity record. The archive should identify instrument deployment, arm movement, drilling, sample handling, communications, heater cycles, antenna motion and power switching.

## 12. Site selection and environmental characterization

### 12.1 Geological criteria

A site should be characterized for:
- regolith thickness and grain size;
- porosity and compaction;
- bedrock depth;
- fracture density;
- slope and local topography;
- boulders and cavities;
- thermal properties;
- groundwater, brine, ice or ocean proximity;
- expected tectonic and impact activity.

### 12.2 Environmental criteria

Also characterize:
- wind speed and direction;
- atmospheric pressure and temperature;
- diurnal and seasonal cycles;
- illumination and shadowing;
- dust and particle transport;
- ocean wave/current exposure;
- tidal forcing;
- cryovolcanic or plume activity;
- local robotic or human activity.

### 12.3 Scientific objective drives siting

A quiet site is not always the best site. A network intended to study tectonic boundaries may need to accept higher local noise to gain source coverage. A thermal moonquake study may intentionally target strong thermal gradients. A hydroacoustic station must be placed in an appropriate water depth and acoustic environment.

### 12.4 Reconnaissance before deployment

Orbital imagery, topography, thermal data, radar, spectroscopy and geologic mapping can narrow candidate sites. A rover can perform local noise tests, ground-contact experiments, shallow active seismic tests and environmental monitoring before committing a permanent instrument.

### 12.5 Site transfer function

The local geology and installation produce a frequency-dependent transfer function. Seedrift should represent station-site response separately from sensor response. A station's effective response is the product of sensor, coupling, platform and site effects.

## 13. Sensor installation and mechanical coupling

### 13.1 Coupling quality

A sensor should follow the ground motion it is intended to measure. Poor coupling can introduce rocking, slip, resonances, contact nonlinearity and frequency-dependent attenuation.

### 13.2 Contact stiffness and resonance

The sensor's support stiffness and mass create mechanical resonances. Loose or uneven contact can produce resonances within the science band. Installation procedures should measure or estimate these modes.

### 13.3 Leveling and orientation

A sensor must be leveled and oriented relative to a known reference frame. Misalignment mixes vertical and horizontal components. Tilt changes can masquerade as acceleration.

### 13.4 Burial depth trade-off

Greater burial can reduce thermal and wind disturbance but increases deployment complexity and may place the instrument in heterogeneous or unstable material. Optimal depth is site-specific.

### 13.5 Rock-mounted versus regolith-mounted

Competent bedrock can provide robust coupling, while loose regolith may attenuate or scatter high-frequency motion. However, rock can have strong local fractures and anisotropy. Neither substrate is universally superior.

### 13.6 Installation verification

After deployment, use controlled mechanical excitation, leveling telemetry, tilt measurements, noise spectra and environmental correlations to verify coupling. Store the installation state and any later changes.

## 14. Sensor types and complementary observations

### 14.1 Broadband seismometer

Measures a wide range of ground motion frequencies and supports body/surface wave and long-period studies. Sensitive to tilt, temperature and installation effects.

### 14.2 Short-period seismometer

Optimized for higher-frequency signals and local events. May be less suitable for very long-period planetary modes.

### 14.3 Geophone

Often robust and useful for higher-frequency ground vibration, but has a narrower response than a broadband seismometer.

### 14.4 Accelerometer

Useful for strong motion and platform vibration. Can complement a high-sensitivity broadband sensor and help identify local mechanical disturbances.

### 14.5 Tiltmeter and rotation sensor

Measures slow tilt or rotation that can contaminate horizontal seismic channels. A co-located tilt sensor can improve correction and source interpretation.

### 14.6 Barometer and pressure sensor

Measures atmospheric pressure fluctuations that load the ground or platform. On airless bodies, this channel is absent or replaced by other environmental sensors.

### 14.7 Wind and temperature sensors

Measure atmospheric forcing and thermal context. Wind sensors should be placed so that their own mounting does not introduce additional mechanical noise into the seismic package.

### 14.8 Hydrophone and ocean pressure sensor

Measure water-column pressure and acoustic signals. A pressure sensor can help predict compliance noise at ocean-bottom stations.

### 14.9 Infrasound microphone

Measures atmospheric pressure waves, helping distinguish airburst and environmental acoustic events from ground motion.

### 14.10 Magnetometer and electrical sensors

Can identify electromagnetic interference or correlated impact-generated electromagnetic signatures. Their presence should not imply that a magnetic anomaly is seismic.

### 14.11 Cameras and environmental imagers

Can identify dust devils, plume activity, falling rocks, landslides, moving equipment and surface changes. Visual confirmation is powerful but limited by illumination, field of view and temporal sampling.

## 15. Station network geometry

### 15.1 Single-station limitations

A single station can detect and characterize some events using polarization, phase timing, frequency content and prior structure models. However, source location and mechanism remain ambiguous. A single station cannot provide the same geometric constraints as a network.

### 15.2 Multiple stations

Multiple stations improve arrival-time triangulation, phase association, source mechanism estimation and discrimination between local and distant events. Network geometry matters as much as station count.

### 15.3 Spatial coverage

Stations should sample different geological provinces, tectonic settings, crustal thicknesses, impact populations, elevations and environmental regimes. A cluster of stations in one region may be less informative than a more distributed network.

### 15.4 Baseline and aperture

Short baselines help characterize local sources and site effects. Long baselines improve global path coverage and interior imaging. The optimal network balances event location, phase sampling, communication and power.

### 15.5 Redundancy

Redundant stations protect against failure and provide cross-validation. A network with no redundancy can lose global scientific value when one instrument fails or becomes noisy.

### 15.6 Orbital and surface complementarity

Orbital imaging can identify new craters and landslides; surface stations record seismic waves. Orbital remote sensing can also monitor thermal, topographic and atmospheric changes. Joint observation reduces event ambiguity.

### 15.7 Mobile and temporary stations

Rovers or deployable sensor packages can provide temporary arrays for local investigations. Their motion and deployment activities must be logged; mobile sensors are not equivalent to fixed stations.

## 16. Network design as an optimization problem

### 16.1 Objective functions

Possible objectives include:
- event detection probability;
- source location uncertainty;
- interior path coverage;
- noise diversity characterization;
- resilience to station failure;
- power and communication efficiency;
- science value per unit mass.

### 16.2 Coverage and geometry

Network design should consider expected source distribution, phase paths, station azimuthal coverage and depth sensitivity. A dense network is not automatically optimal if all stations are clustered.

### 16.3 Noise-aware siting

A site can be selected by expected signal-to-noise ratio for a target event class, not simply minimum total noise. For example, a site with high wind noise may still be valuable for deep interior phases during quiet nighttime windows.

### 16.4 Bayesian design

A design can maximize expected information gain about uncertain parameters such as crustal thickness, mantle velocity, ocean depth or impact source distribution. This requires explicit priors and a forward model.

### 16.5 Adaptive deployment

After early observations, a mission can update the noise map and redeploy mobile instruments toward regions with poor coverage or unexpectedly quiet conditions. The policy should preserve deterministic decision logs in Seedrift.

## 17. Calibration and instrument health

### 17.1 Pre-deployment calibration

Laboratory calibration should measure gain, phase, resonance, damping, cross-axis sensitivity, temperature dependence, dynamic range, linearity and self-noise.

### 17.2 In-situ calibration

Where possible, apply known calibration signals through electrostatic, mechanical or other approved actuators. In-situ calibration can reveal changes due to temperature, aging and installation.

### 17.3 Continuous health telemetry

Track:
- sensor temperature;
- electronics temperature;
- supply voltage/current;
- digitizer status;
- leveling state;
- proof-mass centering;
- gain and feedback state;
- clock quality;
- data gaps;
- saturation/clipping;
- calibration version;
- thermal-control state.

### 17.4 Drift and aging

Long-duration missions can experience sensor drift, material creep, radiation damage, cable degradation, dust ingress and changing thermal contact. A health model should distinguish gradual degradation from sudden faults.

### 17.5 Redundant health checks

Compare independent channels, reference sensors, neighboring stations and environmental data. A sensor that reports implausible quietness may be failed or disconnected, not scientifically exceptional.

## 18. Signal-to-noise ratio and event detectability

### 18.1 Basic signal-to-noise ratio

For a specified band and window, a simple amplitude SNR can be expressed as:

\[
SNR=\frac{A_{signal}}{A_{noise}}
\]

Power SNR uses a power ratio; decibel forms depend on whether amplitude or power is compared. Always state the convention and frequency band.

### 18.2 Detection threshold is not one number

Detection depends on waveform duration, frequency content, phase coherence, station noise, processing method and false-alarm tolerance. A short impulsive signal and a long-period wave can require different thresholds.

### 18.3 Probability of detection and false alarm

A reliable detector should report probability of detection under a specified noise distribution and false-alarm rate. A threshold that catches every small event may generate too many false positives.

### 18.4 Matched filtering

Matched filters can detect events with known or similar waveforms. They are useful for repeated thermal moonquakes, known impact signatures or recurring local events, but they can miss events with different source mechanisms or paths.

### 18.5 Template and model uncertainty

A template depends on source, path, instrument response and installation. If the velocity model or station response changes, template mismatch can reduce detection or bias amplitude.

### 18.6 Detection as a mission-level metric

A mission should evaluate detectability across source classes, locations, depths, frequencies, seasons and environmental states. One best-case synthetic signal is insufficient.

## 19. Noise removal and decorrelation

### 19.1 Preserve raw data

Never replace raw sensor records with filtered or corrected records. Store every processing stage as a derived product with provenance.

### 19.2 Environmental regression

Pressure, wind, temperature, tilt, current and platform telemetry can be used as explanatory variables. Regression is only valid when the physical relationship is understood and stable enough for the analysis window.

### 19.3 Coherence-based correction

Cross-spectral coherence can identify correlated environmental signals. A correction can subtract predictable components, but overcorrection may remove real seismic energy that is also correlated with the environmental sensor.

### 19.4 Polarization filtering

Three-component motion can be decomposed by polarization and time-frequency behavior. This helps separate P/S/surface phases from local wind, platform resonances and glitches, but overlapping wavefields and complex paths can defeat simple filters.

### 19.5 Time-frequency analysis

Spectrograms, wavelets and adaptive filters can identify transient glitches, narrow-band resonances and evolving noise. These methods should preserve timing and phase where required for source inversion.

### 19.6 Machine learning

Machine-learning classifiers can identify wind, glitches, lander modes and seismic events when trained on representative labeled data. They must report uncertainty, avoid training leakage, preserve rare-event recall and remain interpretable enough for mission-critical decisions.

### 19.7 Noise correlations

Ambient-noise cross-correlation can estimate Green's functions or reveal subsurface structure under suitable assumptions. Instrument glitches, time-varying resonances, nonstationary sources and uneven illumination can create spurious correlations. Data screening and station-pair quality metrics are essential.

## 20. Noise climatology and temporal structure

### 20.1 Diurnal cycles

Atmospheric turbulence, surface heating, thermal stress and platform temperature can create local-time variation. Store local solar time and planetary time, not only UTC-like timestamps.

### 20.2 Seasonal cycles

Solar declination, dust seasons, monsoons, cryosphere changes, ocean circulation and seasonal winds can alter noise. A station's annual noise climatology should preserve season and environmental state.

### 20.3 Tidal and orbital cycles

Tidal deformation can produce real cryoseismic or tectonic events and can change ocean currents or instrument tilt. Store orbital phase and relevant tidal forcing when available.

### 20.4 Weather events

Storms, dust devils, atmospheric rivers, cyclones and strong winds can create transient or sustained noise. A noise event archive should link to weather event identities.

### 20.5 Long-term drift

Instrument aging, surface compaction, frost, sediment deposition, dust accumulation and tectonic changes can alter the station response over months or years.

### 20.6 Regime shifts

A new crack, landslide, crater, plume or seasonal ice transition can permanently change the noise field. Noise climatology should support change-point detection rather than assume stationarity.

## 21. Autonomous planetary observatory operations

### 21.1 Power budget

Continuous high-rate sampling, heaters, environmental sensors, communication and onboard processing compete for power. The system should prioritize critical channels and retain event-triggered high-rate windows where feasible.

### 21.2 Thermal control

Heaters and thermal switches can themselves create mechanical or electrical noise. Thermal cycles should be scheduled and logged, and instrument temperature stability should be balanced against power consumption.

### 21.3 Data volume

Continuous high-rate waveform data can exceed communication capacity. Use local buffering, event summaries, noise statistics, selected waveform windows and priority data products while retaining raw data until safe downlink or archive.

### 21.4 Event-triggered recording

A trigger can preserve high-rate windows around candidate events, but continuous background sampling is still needed to estimate false-alarm rates and characterize noise. Store pre-event buffers and post-event tails.

### 21.5 Autonomy and fault management

An observatory should detect sensor faults, saturation, clock drift, power anomalies and communications loss. Recovery actions must be bounded and logged. Do not automatically reboot a sensor during a valuable event without recording the interruption.

### 21.6 Mission lifetime and consumables

Moving parts, leveling mechanisms, drilling tools, heaters, batteries and communication systems have finite lifetimes. A network plan should include degraded modes and graceful loss of capabilities.

## 22. Data quality, metadata and archive design

### 22.1 Raw waveform archive

Store raw counts with sampling rate, channel identity, timestamp, clock uncertainty, instrument response version, calibration, station orientation and data-quality flags.

### 22.2 Environmental metadata

Co-register pressure, wind, temperature, tilt, illumination, platform telemetry, ocean pressure/current, dust and mission operations. The time bases must be reconciled.

### 22.3 Derived data products

Store calibrated physical waveforms, PSD/ASD, spectrograms, noise percentiles, event detections, polarization estimates, corrected waveforms and source inversions as separate derived products.

### 22.4 Quality flags

Use explicit flags for:
- data gap;
- clipping/saturation;
- clock uncertainty;
- calibration invalid;
- leveling fault;
- thermal transient;
- platform operation;
- wind/pressure contamination;
- sensor coupling degradation;
- suspected glitch;
- environmental event;
- uncertain provenance.

Flags should not erase observations or silently exclude data.

### 22.5 Processing provenance

Each derived product records algorithm, version, parameters, input data hashes, calibration state, environment channels and processing timestamp. Reprocessing must be reproducible.

### 22.6 Archive longevity

Planetary missions may outlast communication windows and software versions. Use stable, documented schemas, checksums, redundant storage and forward-compatible metadata.

## 23. Proposed Seedrift architecture

These are proposed boundaries, not existing runtime classes.

### 23.1 PlanetarySeismicNoiseModel

Maintains body-class and site-specific frequency-dependent noise distributions, percentiles and temporal regimes. It exposes expected noise for a station and target event band.

### 23.2 SeismicInstrumentResponseRegistry

Stores sensor transfer functions, gain, phase, self-noise curves, calibration state, dynamic range and temperature dependencies.

### 23.3 StationCouplingModel

Represents sensor-to-ground contact, burial/anchoring, platform isolation, local geology, resonances and coupling degradation.

### 23.4 EnvironmentalInterferenceService

Consumes wind, pressure, temperature, tilt, tides, currents, dust, thermal state and platform operations. It produces physically categorized interference components and metadata.

### 23.5 ObservatoryPlatformDynamics

Represents lander, tether, shield, mast, solar panel and deployment-system modes. It must remain distinct from planetary normal modes.

### 23.6 SeismicStationRegistry

Stores location, orientation, sensor type, installation state, power, clock, health, data availability, communication and environmental sensor suite.

### 23.7 SeismicNetworkPlanner

Evaluates source coverage, noise-aware placement, station redundancy, event location uncertainty and expected information gain.

### 23.8 NoiseClimatologyArchive

Stores PSD/ASD percentiles, time-of-day and seasonal patterns, environmental correlations, station response changes and regime shifts.

### 23.9 SeismicSignalQualityService

Computes band-limited SNR, detection probability, false-alarm estimates, data-quality flags and uncertainty.

### 23.10 SeismicObservationProcessor

Runs response correction, filtering, polarization analysis, transient detection, event association and provenance-preserving noise correction.

### 23.11 ObservatoryHealthManager

Tracks sensor aging, thermal stability, clock drift, calibration, power and data gaps; emits bounded health events.

### 23.12 PlanetarySeismicDataArchive

Persists raw and derived waveforms, metadata, environmental context, calibration and processing lineage.

## 24. Data contracts and uncertainty

### 24.1 Physical noise versus instrument noise

Maintain separate component budgets and combine them at the measurement stage. Do not simply add ASD values linearly; independent noise powers add under appropriate assumptions, while correlated noise requires cross-spectral terms.

### 24.2 Correlation

If noise sources are correlated, total PSD includes cross terms. Wind and platform vibration may be correlated; temperature and resonance drift may be correlated; pressure and ground deformation may be correlated. Independence must not be assumed without justification.

### 24.3 Station response

A measurement should be modeled as a ground-motion input passed through the local site/coupling response and instrument transfer function, plus environmental and self-noise contributions. The exact ordering depends on the physical pathway.

### 24.4 Uncertainty

Store uncertainty in:
- sensor response;
- coupling quality;
- site transfer function;
- noise spectrum;
- environmental measurements;
- clock;
- orientation;
- source prediction;
- event detection;
- event classification.

### 24.5 Missing context

If environmental channels are unavailable, the system should widen uncertainty and reduce confidence. It should not invent a wind or temperature correction.

## 25. Deterministic scheduling and performance

- Use stable station and event identities derived from world seed and authored deployment records.
- Keep simulation time, station clock time and received telemetry time distinct.
- Use deterministic fixed windows for PSD and climatology updates.
- Bound active stations, channels, waveform buffers and event candidates.
- Use event-triggered high-rate processing while retaining low-rate background statistics.
- Update noise distributions on scheduled intervals, not every rendered frame.
- Preserve the exact environmental and calibration versions used for each detection.
- Use seeded uncertainty only when simulating stochastic noise; record the seed and model version.
- Make station failure, degradation and data gaps explicit events.
- Keep physical noise separate from presentation effects and player hearing.
- Avoid omniscient event detection: the player and observatory should only know what available sensors and telemetry can support.

## 26. Integration with Seedrift's existing research and runtime foundations

### 26.1 Existing research foundations

- Impact/seismicity research defines source and wave propagation.
- Impact-generated plasma research provides independent electromagnetic event channels.
- Planetary atmosphere research provides wind, pressure, temperature and weather forcing.
- Ocean research provides waves, currents, tides and water-column dynamics.
- Cryosphere research provides ice mechanics and thermal/tidal forcing.
- Geodesy research provides station coordinates and reference frames.
- Planetary timekeeping research provides local solar time, orbital phase and long-term time conversion.
- Tectonics and fracture research provide endogenous seismic sources.
- Natural-hazard research provides cascading event lineage and uncertainty.
- Existing acoustics research provides a separate local sound system; it should not be mistaken for a planetary observatory.

### 26.2 Known runtime state

Seedrift has a deterministic regional simulation, seeded planetary sampler, simplified tectonic plate-boundary signals, regional weather and atmosphere approximations, shared surface-material descriptors, hydrology and event-oriented systems. The current acoustics system is bounded local sound propagation for creatures/player and does not model planetary seismic noise or observatory instrumentation.

The runtime does not currently establish a full seismic wavefield, instrument self-noise model, environmental noise climatology, station network, waveform processor or planetary seismic archive. All proposed classes in this document remain design proposals.

### 26.3 Ownership boundaries

- Atmosphere owns wind, pressure and temperature fields.
- Ocean owns wave, current and water-pressure fields.
- Cryosphere owns ice temperature, deformation and cracking.
- Geology owns local substrate and material properties.
- Platform dynamics owns lander and deployment mechanics.
- Instrument registry owns transfer functions and self-noise.
- Station coupling owns the mechanical path between ground and sensor.
- Noise model combines independent and correlated measurement contributions.
- Signal processor owns derived detection products and uncertainty.
- Archive owns raw observations and provenance, not physical truth.
- Event orchestrator may link a detection to a physical event but cannot declare certainty unsupported by observations.

## 27. Integrated scenarios

1. **Quiet airless equatorial station:** low atmospheric noise, but thermal moonquakes and instrument tilt dominate selected bands; self-noise limits the quietest windows.
2. **Lunar polar station:** irregular illumination and shadowing create a different thermal-noise cycle from Apollo equatorial sites; the model carries large prior uncertainty until local measurements exist.
3. **Mars lander in afternoon winds:** platform and cable resonances rise with wind; a shielded seismometer remains contaminated through mechanical coupling.
4. **Mars quiet-night observation:** reduced environmental noise improves detection, but thermal glitches and sensor self-noise still create false candidates.
5. **Ocean-bottom station in shallow water:** wave loading, infragravity pressure and currents dominate; a pressure sensor and hydrodynamic shielding improve usable bands.
6. **Deep-ocean station:** lower wave orbital motion but current buffeting and local site conditions still matter.
7. **Icy moon tidal phase:** genuine icequakes increase during particular orbital phases; a station distinguishes them from platform vibration using environmental and timing context.
8. **Cryovolcanic plume nearby:** particle impacts, mechanical loading and acoustic transients create a mixed observation; independent sensors help classify it.
9. **Sensor coupling degradation:** seasonal frost or regolith settling changes the station transfer function, causing apparent amplitude trends unrelated to source strength.
10. **Platform resonance mistaken for planetary mode:** narrow-band peak shifts with temperature and wind; telemetry reveals the platform origin.
11. **Sparse global network:** one station detects an impact but cannot locate it precisely; orbital crater imaging narrows the source region.
12. **Network station failure:** redundant stations preserve event detection and interior path coverage while health manager records the loss.
13. **Ambient noise tomography:** repeated thermal sources and ambient correlations are used for shallow structure estimation, with source-distribution uncertainty preserved.
14. **Long-term noise regime shift:** a landslide buries or tilts a sensor; station coupling and noise climatology detect a persistent change.
15. **Multi-channel event discrimination:** seismic, barometric, infrasound, camera and magnetometer observations jointly classify an impact without conflating their physical signals.

## 28. Future validation strategy

No runtime validation or tests are claimed here. If implementation is authorized, validate:

- PSD and ASD units and acceleration/velocity/displacement conversions;
- instrument response correction across the full declared bandwidth;
- independent noise powers add correctly and correlated sources include cross terms;
- environmental noise changes with physically relevant wind, pressure, temperature, tide and current states;
- platform resonances remain distinct from planetary normal modes;
- sensor coupling degrades or improves the transfer function predictably;
- tilt cannot silently masquerade as horizontal ground acceleration;
- clipping, data gaps, clock drift and calibration faults are surfaced;
- quiet periods do not imply zero noise;
- event detection reports probability/uncertainty and false-alarm behavior;
- filtering preserves raw observations and processing provenance;
- noise climatology captures diurnal, seasonal and long-term regime changes;
- network coverage and event location uncertainty respond to station geometry;
- loss of one station does not erase prior data or event lineage;
- save/restore preserves station identity, health and noise state deterministically.

## 29. Scientific uncertainty and limitations

- The true lunar ambient seismic noise floor remains incompletely measured in important bands.
- Planetary noise models are site-specific and may change after deployment.
- Environmental and platform pathways can be correlated and difficult to separate.
- Instrument self-noise can be difficult to measure below ambient noise.
- A shield may reduce direct wind but not platform or ground-mediated noise.
- Ocean-bottom noise is strongly dependent on depth, currents, bathymetry, design and burial.
- Icy-world background noise is poorly constrained by direct in-situ seismic observations.
- Machine-learning classifiers can fail under domain shift and rare event classes.
- Ambient-noise methods rely on assumptions about source distribution and stationarity.
- A sparse network cannot uniquely recover all source and interior parameters.
- Pre-mission simulations cannot guarantee actual deployment coupling or noise.
- Noise correction can remove real signal if environmental coupling is misidentified.

Every observatory product should carry a confidence level and a description of the assumptions behind it.

## 30. Implementation dependency order

If implementation is later authorized:

1. Define raw waveform, channel, clock, station and instrument metadata schemas.
2. Define instrument response and self-noise registry.
3. Define station installation and coupling descriptors.
4. Add environmental context channels from atmosphere, ocean, cryosphere and platform.
5. Build a site- and band-specific noise model with time-varying percentiles.
6. Add synthetic waveform measurement through station and instrument response.
7. Add data-quality flags and calibration provenance.
8. Add signal detection and SNR estimation with false-alarm control.
9. Add environmental decorrelation and polarization processing with raw data preserved.
10. Add noise climatology and long-term health monitoring.
11. Add network planning and station location uncertainty.
12. Add multi-medium observatories and icy-world-specific environmental channels.
13. Add ambient-noise imaging and data assimilation only after source and station assumptions are explicit.

Do not begin by assigning every station one arbitrary noise scalar or by assuming the sensor reads the true ground motion directly.

## 31. Further research topics exposed

- planetary seismic instrument engineering, proof-mass mechanics, feedback and radiation-hardened electronics;
- planetary environmental sensor suites and cross-calibration;
- seismic event detection under nonstationary and non-Gaussian noise;
- active seismic surveys, hammer sources, impactors and controlled calibration events;
- planetary ambient-noise interferometry and passive imaging;
- station network optimization under power, mass and communication constraints;
- planetary surface mechanical impedance, regolith compaction and long-term coupling;
- atmospheric pressure loading and seismic-gravity coupling;
- ocean-world hydroacoustics and ice-ocean sensor packages;
- tidal cryoseismicity and orbital-phase event statistics;
- autonomous geophysical observatories and distributed sensor swarms;
- radiation effects, dust contamination, thermal cycling and long-duration sensor aging;
- planetary geophysical data standards, uncertainty provenance and open archives;
- multi-sensor fusion across seismic, acoustic, optical, electromagnetic and orbital channels;
- seismic observability of biological and hydrothermal environments.

These topics should each receive complete research rather than being compressed into an implementation checklist. The next adjacent domain should be active-source planetary geophysics and controlled seismic calibration, followed by planetary ambient-noise imaging and data assimilation.

## 32. Selected scientific and institutional references

1. Pinot, B. et al. (2024), *The In Situ Evaluation of the SEIS Noise Model*, Space Science Reviews 220, 26. In-situ evaluation of environmental and instrument noise sources for Mars InSight. https://doi.org/10.1007/s11214-024-01056-3
2. InSight SEIS Team, *Noise and Sources of Interference*. Mission instrument explanation of wind, pressure, lander, thermal and electronics pathways. https://www.seis-insight.eu/en/public-2/seis-instrument/noise-sources
3. *Applications of Time-Frequency Domain Polarization Filtering to InSight Seismic Data* (2023), Earth and Space Science. Demonstrates wind noise, glitches and lander resonance contamination. https://doi.org/10.1029/2023EA003169
4. *Potential Pitfalls in the Analysis and Structural Interpretation of Seismic Data from the Mars InSight Mission* (2022), Journal of Geophysical Research: Planets. Explains glitches, lander resonances and artifacts in ambient noise correlations. https://pmc.ncbi.nlm.nih.gov/articles/PMC8739436/
5. *WindSightNet: The Inter-Annual Variability of Martian Winds Retrieved From InSight's Seismic Data With Machine Learning* (2025), Journal of Geophysical Research: Planets. Uses seismic records to study atmospheric wind signatures. https://doi.org/10.1029/2024JE008695
6. *Response of InSight resonance modes to environmental factors on Mars* (2024), Earth and Planetary Physics. Examines temperature and wind dependence of platform/instrument resonances. https://doi.org/10.26464/epp2024036
7. *Broad-band ocean bottom seismometer noise properties* (2023), Geophysical Journal International. Multi-deployment noise analysis across instrument types, water depths and sites. https://doi.org/10.1093/gji/ggac450
8. An, C. et al. (2024), *Water-Wave-Induced OBS Noise: Theories, Observations, and Potential Applications*, Journal of Geophysical Research: Solid Earth. Describes shallow-water wave and current noise and correction. https://doi.org/10.1029/2023JB027787
9. *Physical Sources of High-Frequency Seismic Noise on Cascadia Initiative Ocean Bottom Seismometers* (2020), Geochemistry, Geophysics, Geosystems. Relates noise to waves, wind, currents and instrument design. https://doi.org/10.1029/2020GC009085
10. *Optimizing Ocean Bottom Seismometers for Shallow Water Using Shielding and Horizontal Pressure Gradient Data* (2023), Journal of Geophysical Research: Solid Earth. Shows shielding and pressure-gradient correction benefits. https://doi.org/10.1029/2023JB026356
11. *The Effect of Deep Ocean Currents on Ocean-Bottom Seismometer Records* (2023), Natural Hazards and Earth System Sciences. Reviews current-driven tilt and microseismic bands. https://nhess.copernicus.org/articles/23/1433/2023/
12. *Lunar Gravitational-Wave Detection* (2023), Space Science Reviews. Reviews lunar seismic background and Apollo noise limitations. https://doi.org/10.1007/s11214-023-01015-4
13. *Evaluating Seismic Ambient Noise Techniques for Detecting Ice-Bearing Rocks on the Moon* (2025), Earth and Space Science. Discusses thermal moonquakes and lunar ambient-noise imaging. https://doi.org/10.1029/2025EA004369
14. *Investigating the Detectability of Body Wave Phases From Tidal Ice Cracking Events on Titan With the Dragonfly Short-Period Seismometer* (2026), Journal of Geophysical Research: Planets. Quantifies signal-to-noise and icequake detectability under Titan conditions. https://doi.org/10.1029/2025JE009432
15. *Performance Assessment of Geophysical Instrumentation Through the Automated Analysis of Power Spectral Density Estimates* (2022), Earth and Space Science. Provides PSD probability and instrument-noise assessment methods. https://doi.org/10.1029/2021EA001675
16. Peterson, J. (1993), *Observations and Modeling of Seismic Background Noise*, USGS Open-File Report 93-322. Foundational empirical terrestrial low/high noise models.
17. McNamara, D. E. and Buland, R. P. (2004), *Ambient Noise Levels in the Continental United States*, Bulletin of the Seismological Society of America. Practical probabilistic noise analysis and station comparison.

## 33. Final design principles

1. Model noise as a frequency-dependent distribution, not a single scalar.
2. Separate environmental noise, platform interference, site response and instrument self-noise.
3. Treat sensor coupling and installation as part of the measurement chain.
4. Use independent environmental sensors to explain and classify interference.
5. Preserve raw data and all processing provenance.
6. Account for diurnal, seasonal, tidal and long-term changes.
7. Distinguish real local seismic sources from deep planetary events.
8. Design networks around target event classes, source coverage and uncertainty—not station count alone.
9. Include redundancy, health telemetry, clock quality and graceful degradation.
10. Never claim event detectability without a noise model, instrument response and explicit false-alarm assumptions.

**Bottom line:** a planetary seismic observatory is a coupled geophysical and engineering system. Its scientific value depends as much on understanding what the sensor cannot distinguish as on its nominal sensitivity. Seedrift should simulate observation as an imperfect, context-rich measurement process: a real planetary wavefield filtered by geology and installation, contaminated by environmental and platform noise, limited by instrument self-noise, and interpreted with uncertainty by a finite network.
