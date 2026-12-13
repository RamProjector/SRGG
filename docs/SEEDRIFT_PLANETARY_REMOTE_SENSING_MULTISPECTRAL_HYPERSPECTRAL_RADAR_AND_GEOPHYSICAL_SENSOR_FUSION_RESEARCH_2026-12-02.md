# Seedrift Research: Planetary Remote Sensing, Multispectral and Hyperspectral Imaging, Radar and Geophysical Sensor Fusion

**Date:** 2026-12-02  
**Scope:** Research and architecture guidance only  
**Target:** Seedrift planetary simulation, observatories, persistent geological state and scientific exploration  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

Planetary remote sensing is an inverse measurement system, not a magical surface scanner. Instruments record radiance, backscatter, phase, travel time, point returns, gravity or magnetic fields. Scientific products emerge after calibration, geometry reconstruction, atmospheric/propagation correction, physical modeling, inversion and uncertainty analysis.

Seedrift should preserve a strict chain: **planetary physical truth → platform and sensor state → raw observation → calibrated measurement → derived product → scientific interpretation → visualization**. Fusion may associate evidence, but must not erase differences in acquisition time, footprint, resolution, penetration depth, viewing geometry, calibration epoch or uncertainty. A radar reflector is not automatically an ice layer; a spectral absorption is not a unique mineral; a thermal anomaly is not automatically volcanism; a gravity residual is not a directly observed void.

This creates an observation-limited representation of the world. Players, rovers, orbiters and autonomous observatories progressively discover surface composition, temperature, roughness, buried interfaces and field anomalies without receiving perfect simulation state. It supports exploration while preserving the distinction between what exists and what an instrument can infer.

## 1. Scope and boundaries

This research covers passive optical, multispectral and hyperspectral imaging; thermal infrared and passive microwave; SAR and radar sounding; lidar and photogrammetry; gravity, radio science and magnetometry; in situ instruments; calibration and geometry; atmospheric correction; cross-sensor registration and fusion; geological inference; planetary diversity; uncertainty; archives; adaptive observation planning; and a feasible Seedrift architecture.

Do not simulate every photon or radar pulse globally. Use physically interpretable forward models and observation operators at selected scales, reduced-order models for routine operation and higher-fidelity processing for selected missions or regions.

## 2. Observation chain

Each observation is produced from:
1. Physical scene state at acquisition time: terrain, materials, atmosphere, fluids, ice, biological cover, temperature, roughness, dielectric properties, density and magnetization.
2. Platform state: orbit/trajectory, position, velocity, attitude, pointing, altitude, vibration, thermal state and clock.
3. Sensor state: calibration, spectral response, antenna pattern, aperture, polarization, noise, gain, saturation, bandwidth, sampling and health.
4. Propagation and interaction: illumination, atmospheric transmission, scattering, absorption, reflection, refraction, attenuation, multipath and surface/subsurface coupling.
5. Instrument observable: radiance/counts, spectral radiance, brightness temperature, radar echo, phase history, point return, gravity or magnetic measurement.
6. Calibration and geometric reconstruction.
7. Derived products: reflectance, emissivity, temperature, elevation, backscatter, roughness, spectra, radargrams, point clouds and field anomalies.
8. Inference: composition, material class, stratigraphy, ice thickness, buried structure, geological process, change or hazard.
9. Quality, uncertainty, provenance and alternative hypotheses.

Every stage needs a version, timestamp, input references, configuration and quality state. Derived products never overwrite source observations.

## 3. Sensor families and observables

### 3.1 Passive optical imaging
Visible and near-infrared cameras measure reflected illumination plus instrument/background contributions. Appearance depends on illumination angle, incidence/emission and phase angles, shadows, atmospheric scattering, roughness, grain size, viewing geometry, detector response and bandpass. Images support morphology, mapping, change detection, photometry and stereo. They do not directly provide mineral identity or absolute albedo without calibration and photometric correction.

### 3.2 Multispectral imaging
Multispectral instruments sample a finite set of relatively broad wavelength bands. Band ratios and indices can distinguish broad surface units, alteration patterns, ice/dust mixtures or vegetation-like pigments when supported by calibration and suitable spectral libraries. Band selection is mission-specific. Broad bands are economical but may merge materials with similar responses.

### 3.3 Hyperspectral imaging
Hyperspectral instruments acquire many narrow spectral channels. Absorption features may constrain minerals, hydration, ices, organics or atmospheric constituents. Retrieval requires wavelength and radiometric calibration, dark-current correction, bad-pixel handling, atmospheric/path correction, continuum treatment, spectral-library compatibility and uncertainty estimation. Mixed pixels, grain size, intimate versus areal mixtures, temperature, coatings and viewing geometry alter signatures. Return ranked candidates and confidence, not one absolute label.

### 3.4 Thermal infrared and passive microwave
Thermal infrared radiance constrains surface temperature and emissivity jointly. Retrieval accounts for local time, illumination, thermal inertia, roughness, shadows, atmospheric transmission, emissivity assumptions and subpixel mixtures. Repeated local-time observations help separate thermal inertia from albedo/emissivity effects. Passive microwave brightness temperature probes dielectric and thermal properties over a frequency-dependent effective depth and footprint; it complements active radar but is not radar sounding.

### 3.5 Active radar imaging and SAR
Radar measures returned amplitude, phase, delay and polarization after transmitting a coherent signal. SAR uses platform motion to synthesize an aperture. Backscatter depends on wavelength, incidence angle, polarization, dielectric contrast, roughness relative to wavelength, subsurface layering, volume scattering, geometry and speckle. SAR can image in darkness and may penetrate clouds or dust that obscure optical sensors, but is not universally immune to atmospheric effects or ambiguity.

Products include calibrated backscatter, complex single-look data, interferograms, coherence, polarimetric descriptors, terrain-corrected images and change products. Speckle is intrinsic to coherent imaging; filtering reduces variance but can erase fine structure. Interferometric phase responds to path length and geometry but is affected by decorrelation, baseline errors, atmosphere/ionosphere, topography and temporal change. Deformation claims require a complete error budget.

### 3.6 Radar sounding and ground-penetrating radar
Radar sounders transmit pulses into a surface or ice shell and record reflections from dielectric contrasts. Range resolution depends on bandwidth and propagation velocity; penetration depends on frequency, dielectric loss, conductivity, scattering, porosity, temperature, impurities and geometry. Lower frequency can improve penetration while reducing vertical resolution. Radargrams contain clutter and off-nadir echoes; an apparent reflector may be a side lobe, multiple, roughness effect or genuine interface. Depth conversion depends on uncertain dielectric permittivity.

SHARAD and MARSIS at Mars and REASON and RIME for icy moons illustrate different frequency regimes and penetration/resolution trade-offs. Icy-world interpretation remains constrained by shell composition, thermal state, porosity, brine and attenuation. Fuse radar with passive microwave, gravity, topography, geology and thermal evidence.

### 3.7 Lidar and laser altimetry
Laser altimeters measure time-of-flight and return characteristics to estimate range, elevation and sometimes reflectance or atmospheric returns. Rover/airborne lidar produces local point clouds; orbital altimeters produce tracks or swaths. Accuracy depends on timing, pointing, orbit, boresight, waveform interpretation, footprint, slope, roughness and reflectance. A point cloud is sampled evidence, not a complete terrain mesh.

### 3.8 Photogrammetry and stereo
Stereo reconstructs three-dimensional geometry from overlapping images with camera geometry. It depends on parallax, baseline, texture, illumination, calibration, tie points, bundle adjustment, terrain shape and occlusion. Shadows, repeated patterns, steep cliffs, moving surfaces and poor texture create uncertainty or gaps. Terrain products retain source image IDs, camera models, control points, processing version, resolution and confidence.

### 3.9 Gravity and radio science
Gravity science measures spacecraft acceleration, Doppler/range perturbations, gradiometry or related observables. Inversion can constrain mass distribution, density contrasts, crustal thickness, porosity, buried basins, ice-shell structure and interior layering. Gravity inversion is non-unique: different density geometries produce similar external fields. Orbit determination, non-gravitational spacecraft forces, tides, topography and reference fields matter. Gravity products are broad-scale, not high-resolution direct imagery.

### 3.10 Magnetometry and electromagnetic sounding
Magnetometers measure field vectors and sometimes gradients or wave fluctuations. Sources include dynamo fields, crustal remanence, induced fields, plasma currents and external space weather. Interpretation requires magnetic cleanliness, attitude, timing, plasma context and separation of internal/external contributions. Electromagnetic induction can constrain conductivity and ocean/ice properties but remains model-dependent.

### 3.11 In situ instruments
Rovers and landers may carry contact spectroscopy, X-ray fluorescence/diffraction, Raman/LIBS, microscopic imaging, thermal probes, seismometers, dielectric probes and chemical sensors. They provide local ground truth but sample tiny volumes relative to orbital footprints. Link measurements to exact sample locations, contact geometry, preparation, instrument state and sample identity. A local measurement does not validate an entire regional map unit.

## 4. Spatial and temporal support

Every observation needs a support model: footprint shape, ground sample distance, point-spread function, line-of-sight, incidence angle, depth sensitivity, integration interval, revisit period and aggregation kernel. Pixel size is not independent spatial resolution. Resampling to a common grid creates no new information. A high-resolution image and coarse gravity anomaly can be co-registered while retaining distinct spatial support.

Represent acquisition time as an interval or exposure window. Moving platforms change geometry during acquisition. Time-varying surfaces require state interpolation or an explicit mixed-epoch warning. Fusion preserves offsets between seasons, tidal phases and geological events.

## 5. Geometry, georeferencing and coordinate discipline

Processing requires spacecraft ephemeris, attitude, instrument boresight, detector geometry, planetary shape model, body-fixed/inertial frames, local terrain and time standards. Reuse Seedrift's canonical planetary reference system. Planetocentric and planetodetic latitude are not interchangeable on an oblate body.

Georeferencing assigns observations to planetary coordinates. Orthorectification corrects viewing and terrain displacement using a shape/terrain model and therefore introduces model dependence. Record the terrain model version. Off-nadir imaging may reveal cliff faces unavailable in nadir views. Preserve native geometry alongside map-projected products.

## 6. Radiometric and spectral calibration

Calibration converts detector output into meaningful physical quantities. A generalized chain includes detector bias/dark current, nonlinearity, gain, flat field, bad pixels, saturation, stray light, spectral response, wavelength registration, radiometric scale, temperature dependence and instrument degradation. Coefficients and validity intervals are versioned; calibration uncertainty propagates to derived products.

Optical reflectance retrieval may require solar irradiance, exposure, detector response and photometric function. Atmospheric correction requires a planetary atmosphere model appropriate to pressure, dust/aerosols, gas absorption, clouds and viewing path. Do not apply Earth algorithms blindly to thin Mars air, dense Venus atmosphere, Titan haze or airless lunar terrain.

Thermal retrieval distinguishes brightness temperature from kinetic surface temperature and accounts for emissivity. Hyperspectral retrieval preserves wavelength axis, spectral response, channel quality and continuum-processing choices. Spectral libraries record material context, temperature, grain size, mixture assumptions and provenance.

## 7. Radar calibration and processing

Radar processing includes instrument calibration, timing, range compression, Doppler processing, antenna-pattern correction, radiometric and phase calibration, focusing, geolocation, terrain correction, speckle characterization and product generation. Sounding adds clutter simulation, dielectric propagation velocity, attenuation, reflector picking and depth uncertainty. SAR interferometry adds coregistration, baseline estimation, phase unwrapping, atmospheric/ionospheric corrections and coherence assessment.

Record frequency/bandwidth, polarization, incidence angle, pulse repetition, antenna geometry, processing window, noise floor, dynamic range, clutter assumptions and calibration. Subsurface picks carry confidence, alternative associations and depth-conversion model. A reflector's absence does not prove absence of a layer: penetration failure, destructive interference, geometry, attenuation and detection threshold may explain non-detection.

## 8. Sensor fusion levels

- **Observation/pixel level:** combine aligned calibrated samples only when physical meaning, acquisition time, footprints and resolution support it.
- **Feature level:** associate edges, lineaments, absorption features, roughness, thermal inertia, radar coherence, elevation derivatives or anomaly descriptors.
- **Model/latent level:** combine likelihoods or physical constraints in a shared forward/inverse model; requires covariance, priors and model-discrepancy treatment.
- **Decision level:** combine independently produced hypotheses with calibrated reliability and dependence modeling.

Feature-level fusion is a pragmatic starting point. Features are not automatically independent: optical and thermal products may share illumination/atmospheric errors; SAR coherence and optical change may respond to the same disturbance; gravity and topography may share reference errors. Model shared causes to avoid false confidence.

A fusion record includes sensor/product IDs, observation intervals, support geometry, calibration epoch, feature extraction version, registration residuals, covariance assumptions, model version, weights/likelihoods, missing modalities, alternatives and output uncertainty.

## 9. Geological and environmental inference

**Lithology/mineralogy:** combine spectral absorption, thermal emissivity, radar roughness/polarimetry, morphology, topography, gravity context and in situ spectroscopy. Preserve mixed-unit probabilities and alternatives. Coatings, dust, space weathering and grain size can hide substrate composition.

**Ice/volatiles:** combine spectral ice absorptions, thermal stability, neutron/gamma-ray constraints where available, radar reflectivity/sounding, topography, gravity and local geology. Distinguish exposed frost, buried ice, massive ice, brine, pore ice and ice-rich regolith. A thermal anomaly or bright radar reflector alone is insufficient to identify an ocean or deposit.

**Buried structures/voids:** radar sounding, gravity, magnetic anomalies, thermal inertia, collapse morphology, lidar and seismic constraints can evaluate lava tubes, cavities, faults, channels, buried craters or ice interfaces. Gravity responds to density contrast but is non-unique; radar responds to dielectric contrast and penetration limits; thermal response depends on near-surface properties. Ground truth or independent constraints are essential.

**Active geology/change:** repeat optical/SAR/thermal/topographic observations can reveal deposits, landslides, dune migration, volcanic deposits, ice motion, subsidence, uplift and crater formation. Correct geometry, illumination, atmospheric state, instrument drift and viewing angle. A change map separates observed difference from inferred cause.

**Tectonics/interior:** combine topography, gravity, magnetics, radar, thermal data, seismic waveforms and geodetic deformation. Observables constrain different depth ranges and parameters. Joint inversion exposes trade-offs and resolution rather than hiding them in a single 3D model.

## 10. Planetary diversity

**Airless rocky bodies:** optical/thermal imaging, altimetry, radar, gravity and magnetometry are effective, but illumination extremes, thermal cycling, electrostatic dust, regolith scattering and space weathering complicate retrieval. Lunar polar radar/neutron data require separation of roughness, hydrogen-bearing material and buried-ice hypotheses.

**Mars:** thin atmosphere, dust, seasonal frost, polar layered deposits, aeolian activity and alteration minerals create a rich multisensor setting. Optical/hyperspectral maps mineralogy and morphology; thermal infrared constrains thermophysical units; SHARAD/MARSIS probe selected subsurface structures; altimetry/gravity constrain regional structure; rovers supply local ground truth.

**Venus:** dense atmosphere and opaque clouds make radar central to orbital surface mapping. Atmospheric windows and emissivity/thermal methods are complementary but require specialized radiative transfer. Surface emissivity, roughness, dielectric properties and resurfacing hypotheses remain distinct.

**Titan:** thick nitrogen atmosphere and haze limit visible surface imaging; radar, near-IR windows, altimetry and radiometry complement one another. Lakes, dunes, channels and organic deposits have different responses. Surface liquid state, dielectric properties, roughness and atmospheric opacity must be jointly modeled.

**Europa/Ganymede:** radar sounding, passive microwave, magnetometry/induction, gravity, altimetry and imaging constrain ice-shell and ocean hypotheses. Penetration depends on temperature, impurities, brines, porosity, scattering and dielectric losses. Induced magnetic response depends on ocean conductivity and external Jovian fields.

**Enceladus/other ocean worlds:** imaging, thermal observations, plume sampling, gravity, magnetometry and radar concepts constrain surface geology and ocean processes. Plume composition is sampled flux, not a complete ocean inventory. Small bodies require irregular-shape, rotation, low-gravity and heterogeneous-regolith geometry.

## 11. Uncertainty, ambiguity and negative evidence

Sources include instrument noise, calibration, geometry, registration, atmosphere, roughness, subpixel mixtures, physical model discrepancy, priors, regularization and incomplete sampling. Represent uncertainty at native support; do not turn broad regional confidence into unjustified pixel precision.

Keep separate measurement uncertainty, geolocation uncertainty, classification confidence, posterior parameter uncertainty, model discrepancy, detection probability and completeness. A non-detection includes sensitivity, coverage, noise floor, expected signal, quality flags and the hypotheses it constrains. Absence of evidence is evidence of absence only under a quantified detection model.

## 12. Product levels and provenance

Conceptual levels:
- L0: raw or minimally unpacked telemetry and ancillary state.
- L1: calibrated measurements with geometry and quality.
- L2: retrievals such as reflectance, brightness temperature, elevation, backscatter or spectral parameters.
- L3: registered/gridded mosaics and regional products.
- L4: interpretation, inversion, classification, change or geological model.

These labels map to actual archive conventions rather than being forced onto every mission. Products record inputs, algorithm, software/environment version, calibration, geometry, units, time and spatial support, quality, uncertainty, provenance and citation identifiers. Reprocessing creates a new version. Preserve raw data and previous products.

## 13. Registration and support harmonization

Use a shared planetary frame, control networks, shape model and explicit residuals. Propagate co-registration error into feature association. Record resampling choice (nearest, bilinear, cubic, area-weighted, point-cloud interpolation) because it changes statistical properties. Never upsample coarse data and label it higher-resolution evidence.

For asynchronous observations, define temporal windows and state-evolution assumptions. If the planet changes between acquisitions, model change, estimate a common reference epoch with uncertainty or retain separate observations. Seasonal/tidal effects may be the signal, not registration error.

## 14. Forward models and inverse problems

Each sensor needs a forward observation operator predicting measurements from candidate physical state: radiative transfer, thermal conduction/emissivity, radar scattering/propagation, lidar geometry, photogrammetric projection, gravity field or magnetic induction. Inversion compares predictions with observations under noise/covariance models and priors.

Match fidelity to the question. Broad classification does not need a full electromagnetic solver. Radar depth needs dielectric uncertainty. Gravity inversion needs parameterization and regularization analysis. Mineral retrieval needs spectral response and mixture assumptions. Include model discrepancy where relevant physics is omitted.

## 15. Adaptive observation planning

Schedule observations to maximize expected information gain, coverage, revisit priority or risk reduction under energy, thermal, data-volume, pointing, orbital geometry, downlink and mission-lifetime constraints. Rank targets by science value, uncertainty, novelty, expected sensor performance and cost. Under-sampled regions may be more valuable than the highest-contrast target.

The planner can request another look, wavelength, incidence angle, stereo pair or complementary instrument. Record why it selected an observation and which uncertainty it expects to reduce. Decision logs must be deterministic and safety constraints inviolable.

## 16. Persistent planetary state and exploration gameplay

Authoritative planet state remains generated/physical simulation state. Remote sensing creates a time-stamped evidence layer, not an alternate terrain generator. Discovery progressively reveals surface units, temperature patterns, buried interfaces, mineral candidates, gravity anomalies, magnetic structures and change. Confidence depends on capability, geometry, calibration, coverage and evidence consistency.

The map may show the best current interpretation, while the archive retains raw observations, competing hypotheses and version history. Later scans revise interpretations without retroactively changing physical world state. Survey coverage, evidence quality and scientific confidence are distinct progression metrics.

## 17. Proposed Seedrift architecture

Logical boundaries (not a mandate for 22 autoloads):
1. RemoteSensingMissionService — objectives, platforms, targets and plans.
2. ObservationPlatformState — orbit/trajectory, attitude, pointing, power, thermal and clock.
3. SensorRegistry — instrument type, bandpass, geometry, calibration, noise and capability.
4. SensorCalibrationRegistry — versioned coefficients and validity intervals.
5. ObservationGeometryService — footprints, line-of-sight, incidence, emission and shadows.
6. OpticalObservationModel — reflected radiance and photometric response.
7. AtmosphericRadiativeTransferModel — planetary path transmission, scattering and absorption.
8. SpectralRetrievalService — multispectral/hyperspectral processing and candidate retrieval.
9. ThermalObservationModel — radiance, emissivity, thermal inertia and local-time response.
10. RadarObservationModel — backscatter, polarization, speckle and coherent products.
11. RadarSoundingService — pulse returns, clutter, reflector association and dielectric depth conversion.
12. LidarPhotogrammetryService — range observations, stereo, point clouds and terrain reconstruction.
13. GravityMagneticObservationService — field observables and forward-model interfaces.
14. InSituMeasurementService — contact/sample measurements and local context.
15. ObservationProcessingGraph — versioned deterministic processing DAG.
16. CrossSensorRegistrationService — coordinate, time and support alignment with residuals.
17. SensorFusionService — feature/likelihood fusion with correlated-error models.
18. GeophysicalInferenceRegistry — versioned hypotheses, posterior models and alternatives.
19. ObservationQualityService — noise, completeness, calibration, coverage and detection probability.
20. ScientificProductArchive — immutable observations, products, checksums and provenance.
21. AdaptiveSurveyPlanner — information-gain and resource-constrained scheduling.
22. SurveyVisualizationAdapter — map, volume, section and timeline products without owning physical truth.

Begin with modular scripts/resources and clear ownership. Promote services only when lifecycle and dependency needs justify it.

## 18. Core data contracts

An observation contains stable ID, mission/platform/sensor IDs, acquisition interval, instrument configuration, calibration epoch, native coordinate frame, platform pose, pointing, support geometry, raw payload reference, quality flags, environmental context, time uncertainty and provenance.

A calibrated measurement adds physical quantity, units, calibration algorithm/version, uncertainty/covariance, saturation/missingness and geometry solution. A derived product adds input IDs, processing graph, output support/grid, resampling, retrieval model, algorithm environment, uncertainty, quality and lineage. An inference product adds hypotheses, prior/model versions, posterior/score, resolution, non-uniqueness, alternatives and evidence links.

Distinguish unavailable, not observed, below detection, invalid, saturated and physically zero. Null is not a substitute for all missingness semantics.

## 19. Storage, streaming and compute

Raw hyperspectral cubes, complex SAR, radargrams and point clouds can be large. Use chunked arrays, spatial tiles, compression selected for scientific fidelity and metadata-rich manifests. Preserve complex phase when needed; lossy compression can invalidate interferometric products. Maintain hot working sets for active regions, warm mission archives and cold immutable raw products. Edge platforms buffer data with explicit priority, protected event windows and delayed-transfer semantics.

Processing is event-driven and bounded. A new observation triggers only dependent graph nodes. Cache products by exact input hashes and algorithm/configuration identity. Do not recompute planetary mosaics each frame. Interactive rendering consumes prepared tiles/pyramids; scientific processing occurs in background jobs or budgeted deterministic steps.

## 20. Godot Compatibility renderer and performance

Do not assume desktop-class compute or arbitrary volume raymarching. Start with tiled textures, mesh overlays, decimated point clouds, 2D radargrams, heightfield sections and precomputed slices. Volumetric visualization can use sparse slice planes, mesh isosurfaces or CPU-preprocessed bricks at controlled resolution. Instrument processing is independent of render frame rate.

Use distinct LOD for terrain geometry, observation data, scientific grids and visualization. A low-detail terrain tile may carry a high-resolution observation overlay and vice versa. Display native resolution and uncertainty rather than interpolating visual smoothness into false precision.

## 21. Failure safeguards

1. Never treat raw detector counts as calibrated physical values.
2. Never infer unique mineral identity from one broad-band ratio without a qualified retrieval.
3. Never interpret brightness temperature as kinetic temperature without emissivity/context.
4. Never treat SAR backscatter as a direct material label.
5. Never treat a radar reflector as an unambiguous geological boundary.
6. Never convert radar delay to depth without dielectric-velocity uncertainty.
7. Never infer a void uniquely from a gravity anomaly.
8. Never fuse observations without acquisition-time and support metadata.
9. Never assume resampling equalizes effective resolution.
10. Never discard native geometry after map projection.
11. Never ignore calibration epoch or instrument degradation.
12. Never treat co-registration as exact; preserve residuals.
13. Never equate classification confidence with measurement precision.
14. Never hide non-detection limits or missing modalities.
15. Never treat correlated sensors as statistically independent.
16. Never overwrite raw observations with corrected products.
17. Never erase competing hypotheses when selecting a best estimate.
18. Never apply terrestrial atmospheric correction blindly to another planet.
19. Never use visual terrain detail as evidence of scientific resolution.
20. Never let survey planning violate platform safety, energy, thermal or downlink constraints.
21. Never let stale calibration/ephemeris silently produce a current product.
22. Never let inference mutate authoritative geological state.
23. Never silently mix local times, seasons, tidal phases or epochs in a mosaic.
24. Never claim subsurface detection beyond sensitivity and penetration limits.
25. Never use lossy compression on phase-sensitive products without a validated error budget.
26. Never allow unbounded processing queues or full-planet recomputation in interactive loops.
27. Never treat missing values as zero.
28. Never lose provenance when exporting a visualization or research package.
29. Never compare product versions without recording processing/calibration differences.
30. Never represent a model-dependent reconstruction as direct measurement.

## 22. Integrated scenarios

1. Lunar polar volatile survey: optical illumination, thermal stability, neutron/hydrogen context, radar and in situ samples produce ranked ice hypotheses.
2. Mars buried-ice transect: sounding, topography and thermal inertia identify candidate interfaces with dielectric depth uncertainty.
3. Venus volcanic resurfacing: radar change, emissivity and atmospheric context distinguish deposits from geometry/calibration artifacts.
4. Titan methane lake mapping: radar, near-IR windows and altimetry constrain shorelines and seasonal change.
5. Europa ice-shell investigation: active radar, passive microwave, magnetometry and gravity constrain competing shell/ocean models.
6. Lava-tube candidate: radar, gravity, thermal, morphology and seismic evidence are fused without claiming unique void geometry.
7. Impact aftermath: optical, thermal, radar and topography map ejecta, melt and modification with event provenance.
8. Active landslide: stereo, lidar and repeat SAR estimate displacement while preserving geometry and uncertainty.
9. Aeolian migration: repeat optical/SAR estimates dune movement under changing illumination.
10. Hydrothermal alteration: hyperspectral/thermal data identify candidates; geochemistry and geology constrain interpretation.
11. Magnetic crustal anomaly: separate crustal remanence from external plasma-driven variation.
12. Gravity basin inversion: altimetry and orbit data constrain density models while retaining non-uniqueness.
13. Ice on an irregular body: radar/thermal observations account for rotation, shape, low gravity and illumination.
14. Autonomous rover resurvey: quality flags request a new spectral angle or close-up sample where information gain is high.
15. Cross-mission reconciliation: common control registers missions while retaining resolution, epoch and calibration differences.
16. Long-term atlas: survey evidence evolves over geological time; each map state is versioned and reproducible.

## 23. Resource and fidelity tiers

- **Tier 0 — gameplay discovery:** deterministic coverage masks and coarse capability envelopes; no raw wave physics.
- **Tier 1 — regional observatory:** interpretable spectral bands, thermal response, radar-backscatter proxies and sensor noise on bounded grids.
- **Tier 2 — mission science:** selected spectral retrievals, SAR interferometry, stereo reconstruction, radar sounding and geophysical inversion.
- **Tier 3 — offline/high-fidelity research:** detailed radiative transfer, electromagnetic scattering, full waveform radar processing, joint inversions and ensemble uncertainty.

Promotion is explicit and preserves links to lower-tier products. Approximation is not mislabeled as high fidelity.

## 24. Validation and evaluation strategy (proposed, not performed)

Evaluate sensors against synthetic scenes with known geometry and physical properties; calibration recovery; geolocation residuals; spectral discrimination; thermal retrieval under emissivity ambiguity; radar range/phase recovery; clutter rejection; lidar/stereo reconstruction; gravity/magnetic inversion resolution; fusion under correlated errors; uncertainty calibration; change-detection false alarms; adaptive planner utility; deterministic replay; and archive lineage completeness.

Use synthetic truth with controlled perturbations, independent references and ablations. Measure bias, precision, recall/detection probability, false alarm rate, spatial resolution, temporal latency, uncertainty coverage, registration error, data volume, compute cost and reproducibility. Avoid validating only on assumptions used to construct the algorithm.

## 25. Implementation dependency order

1. Define sensor/observation/product schemas and stable identities.
2. Connect to planetary coordinate and time services.
3. Implement platform geometry and instrument capability metadata.
4. Establish calibration registry and raw observation archive.
5. Add one simple optical observation path and quality/provenance chain.
6. Add spectral retrieval as separate versioned processing.
7. Add thermal observation and emissivity-aware retrieval.
8. Add radar backscatter, then sounding with clutter and dielectric uncertainty.
9. Add lidar/stereo terrain reconstruction.
10. Add gravity/magnetic observation operators and non-unique inversion products.
11. Implement registration and support-aware feature fusion.
12. Add inference registry, alternatives and uncertainty.
13. Add adaptive survey planning and resource budgets.
14. Integrate visualization adapters without mutating physical truth.
15. Add archives, replay, reproducibility and long-duration retention.

## 26. Dependencies on prior Seedrift research

This domain builds on planetary geodesy/navigation and reference frames; timekeeping/ephemerides; radiative transfer, photochemistry and stellar spectra; planetary magnetism and space weather; cryosphere physics; planetary water and ocean systems; geomorphology and sediment connectivity; tectonics and interior evolution; seismic propagation, arrays, tomography and observability; scientific archives/provenance; and uncertainty-aware visualization. Remote sensing consumes these models as forward-model context rather than duplicating their physical ownership.

## 27. Open research questions

- Which sensor suites suit each planetary class and mission tier?
- How should instrument degradation and calibration drift evolve over centuries?
- Which spectral libraries and dielectric models suit unfamiliar chemistries and exotic ices?
- How should uncertain atmospheric correction interact with surface retrieval on Titan and Venus?
- What compact representation preserves phase-sensitive SAR and sounding evidence?
- How can cross-sensor covariance be estimated without ground truth?
- How should autonomous planning value under-sampled regions versus high-impact anomalies?
- Which remote observations constrain ecological state without pretending to identify every organism?
- How can long-term planetary change be separated from sensor drift and changing geometry?
- What minimum fidelity enables meaningful discovery without false certainty?

## 28. Final recommendations

Build remote sensing as a versioned observation-and-inference subsystem layered over authoritative planetary state, not as an alternate terrain generator. Start with calibrated geometry, one optical path, explicit footprints and quality metadata. Expand through spectroscopy, thermal imaging, radar, lidar, gravity and magnetics using independent forward operators and processing graphs. Use feature-level fusion as a practical first step; add model-level joint inversion only when covariance and physical models are defensible.

The key product is not merely a prettier map. It is a traceable scientific explanation: what was observed, when and where; which instrument and calibration produced it; how it was processed; what the data support; what remains ambiguous; and which future observation could reduce that ambiguity.

## Selected references and technical resources

1. USGS, Planetary Data: Collection to Use — georeferencing, calibration, orthorectification, topography, radar and in situ context: https://www.usgs.gov/science/science-explorer/planetary-science/planetary-data
2. Morley et al. (2025), Detecting shallow subsurface anomalies with airborne and spaceborne remote sensing: A review, Science of Remote Sensing 11, 100187: https://doi.org/10.1016/j.srs.2024.100187
3. A critical review on multi-sensor and multi-platform remote sensing data fusion approaches (2024): https://doi.org/10.1080/01431161.2024.2429784
4. NASA, NISAR Calibration & Validation: https://science.nasa.gov/mission/nisar/calibration-and-validation/
5. NASA/JPL, REASON instrument and radar sounding background: https://pmc.ncbi.nlm.nih.gov/articles/PMC11211191/
6. Passive Microwave Radiometry and Active Radar Sounding as Complementary Tools for Geophysical Investigations of Icy Ocean Worlds (2026): https://doi.org/10.1029/2025JE009301
7. Radar Polarimetry in Glaciology: https://doi.org/10.1029/2024RG000842
8. NASA PDS Standards Reference: https://pds.nasa.gov/datastandards/documents/sr/
9. NASA SPICE documentation: https://naif.jpl.nasa.gov/naif/documentation.html
10. USGS Astrogeology Science Center: https://astrogeology.usgs.gov/
11. NASA PDS Imaging Node: https://pds-imaging.jpl.nasa.gov/
12. ESA Planetary Science Archive: https://www.cosmos.esa.int/web/psa

---

**Status:** Research/design guidance only. No Seedrift runtime implementation, tests, audits or validation are claimed by this document.
