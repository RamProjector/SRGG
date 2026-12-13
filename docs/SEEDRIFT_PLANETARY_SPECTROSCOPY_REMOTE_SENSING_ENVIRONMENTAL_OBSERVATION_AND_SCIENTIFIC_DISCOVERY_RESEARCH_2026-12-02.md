# Seedrift Planetary Spectroscopy, Remote Sensing, Environmental Observation and Scientific Discovery

**Date:** 2026-12-02  
**Project:** Seedrift (SRGG)  
**Status:** Research and proposed architecture; no runtime implementation claimed  
**Scope:** Radiometric observation, spectroscopy, multispectral/hyperspectral imaging, atmospheric correction, mineral and biological mapping, ocean color, thermal infrared, radar, lidar, geophysical inversion, sensor fusion, uncertainty, planetary exploration and scientific discovery.

---

## 1. Executive synthesis

A scientifically meaningful planetary simulation needs a distinction between **world state** and **observed world state**. The simulation may know exact local temperature, mineral composition, water content, gas abundance and biological biomass. A player, rover, drone, orbiter or research station should only know what its instruments can measure and infer.

A sensor does not read the world directly. It measures a signal shaped by:
- Illumination source and spectrum.
- Surface reflectance, absorption, transmission and emission.
- Material grain size, texture, roughness, porosity and orientation.
- Atmospheric absorption, scattering, clouds, aerosols and path length.
- Water-column absorption and scattering.
- Viewing and illumination geometry.
- Sensor spectral response, spatial point-spread function and pixel footprint.
- Exposure, integration time, detector noise, calibration drift and saturation.
- Motion, registration error and data-processing assumptions.

The observation pipeline must therefore be a forward physical model followed by a measurement model and an inference process. The forward model predicts what a sensor should receive from a hypothesized world state. The sensor model samples and corrupts that signal. Retrieval algorithms infer likely materials or environmental properties while retaining uncertainty and ambiguity.

The strongest architectural recommendation is a **Planetary Observation System** with independent sensor platforms, instrument response models, observation products, spectral libraries, retrieval algorithms and evidence/provenance. It should never directly reveal hidden simulation variables. Instead, it produces measurements and estimates whose quality depends on instrument capability and environmental conditions.

NASA/JPL's imaging spectroscopy workflow describes how spatially resolved spectra can be used to detect constituents, estimate proportions in mixed pixels, map their distribution and monitor change. It also stresses calibration, atmospheric compensation, spectral fitting and independent validation. [1] The 2026 review of exoplanet retrievals reinforces that model assumptions, priors, noise and degeneracies can substantially affect inferred composition. [2]

## 2. Existing Seedrift foundations and limits

Known foundations from previous repository research:
- Seeded planetary terrain, elevation, climate, moisture and biome sampling.
- Regional atmosphere with gas composition, wind, pressure approximation, cloud water and simplified chemistry.
- Surface, soil, hydrology, freshwater, ocean, cryosphere, geology, vegetation and ecosystem research.
- A planetary radiation and photochemistry research document.
- A planetary electrical/plasma research document.
- Deterministic regional simulation and persistent state.

These foundations do not establish implemented scientific sensor instruments, radiometric forward modeling, hyperspectral datacubes, atmospheric correction, mineral spectral libraries, ocean-color retrieval, SAR, lidar, sensor calibration, Bayesian retrieval or a scientific observation archive. The existing rendered world and simulation state should not be confused with instrument observations.

## 3. Observation as a separate layer of reality

Maintain four separate representations:

1. **Truth state:** authoritative simulation state, accessible only to domain systems and privileged debug tools.
2. **Forward observation:** predicted physical signal at a sensor given truth state, illumination and geometry.
3. **Raw measurement:** instrument output after sampling, noise, quantization, calibration effects and missing-data conditions.
4. **Retrieved product:** an estimate such as mineral class, vegetation water content, surface temperature, aerosol optical depth, ice thickness or gas abundance.

A scientific instrument must not query a hidden truth variable and display it as measured. For example, a thermal camera should infer surface temperature from radiance and emissivity assumptions; it should not read the exact simulation temperature without an observation model.

This separation enables exploration, research progression, uncertainty, sensor upgrades, calibration tasks and discoveries that are genuinely evidence-based.

## 4. Measurement physics and radiometry

### 4.1 Radiance

Spectral radiance describes directional radiant power per projected area, solid angle and wavelength interval. It is a central quantity for optical and thermal remote sensing. Keep radiance distinct from irradiance, reflectance, albedo and emitted flux.

### 4.2 Irradiance

Irradiance is radiant power incident on a surface per unit area. Downwelling and upwelling irradiance differ. A sensor may measure radiance in a narrow direction while the physical energy budget uses hemispherically integrated flux.

### 4.3 Reflectance and reflectance factor

Reflectance is a ratio of reflected to incident energy under a specified geometry. Real surface bidirectional reflectance is not generally a single geometry-independent scalar. A BRDF describes directional reflection as a function of incoming and outgoing directions.

### 4.4 Emissivity

Thermal emissivity relates a surface's thermal emission to that of an ideal blackbody at the same temperature and wavelength/angle. Temperature retrieval is coupled to emissivity; confusing them creates ambiguity.

### 4.5 Absorption, transmission and scattering

A measured signal is modified by material absorption, transmission, reflection and scattering. The same material can produce different measured spectra under different grain size, surface roughness, hydration, temperature and viewing geometry.

### 4.6 Photon and energy accounting

Radiometric observations should use the planetary radiation service's spectral energy/photon framework. The sensor consumes or samples a modeled signal; it must not remove energy from the world unless the physical instrument interaction is explicitly significant. Sensor records are observations, not an energy sink.

## 5. Electromagnetic spectrum and sensor families

Useful observation domains include:
- Ultraviolet: atmospheric photochemistry, ozone-like absorbers, fluorescence and high-energy surface effects.
- Visible: color, pigments, water clarity, clouds, aerosols and broad material classes.
- Near infrared: vegetation structure/water, mineral features, ice and surface composition.
- Shortwave infrared: water-bearing minerals, leaf water, snow/ice and alteration minerals.
- Midwave infrared: thermal emission and selected molecular/mineral features.
- Longwave thermal infrared: surface temperature, thermal inertia and emissivity.
- Microwave: radar backscatter, dielectric properties, roughness, soil moisture, ice and subsurface sensitivity.
- Radio: atmospheric/ionospheric propagation, plasma effects and selected remote sounding.
- Gamma/X-ray: rare energetic events, elemental fluorescence or high-energy radiation contexts; specialized rather than routine planetary mapping.

The exact band set should be selected from the scientific question, atmosphere, star spectrum, surface materials and instrument cost. More bands are not automatically better if their signal-to-noise ratio is poor or their responses are highly redundant.

## 6. Multispectral and hyperspectral imaging

### 6.1 Multispectral

Multispectral sensors measure a modest number of separated spectral bands. They are efficient for broad mapping and repeat observations. Their bands should be chosen for information content rather than visual color alone.

NASA's Landsat band descriptions illustrate practical differences: visible bands support surface/vegetation contrast, near-infrared is strongly useful for vegetation, shortwave infrared responds to leaf water and some mineral features, and thermal infrared senses emitted surface heat. [3]

### 6.2 Hyperspectral

Hyperspectral imaging measures many narrow, often contiguous bands, producing a spectrum for each spatial pixel. This supports finer discrimination of minerals, pigments, organic materials, aerosols and water constituents, but increases data volume and sensitivity to calibration/noise.

JPL AVIRIS describes a 224-channel example spanning roughly 400–2500 nm at approximately 10 nm intervals, and lists applications including atmospheric constituents, vegetation chemistry, geology, coastal waters, snow/ice and biomass burning. [1]

### 6.3 Spectral resolution versus spatial resolution

A sensor often trades spatial resolution, spectral resolution, swath width, temporal revisit and signal-to-noise. Fine spectral bands do not compensate for pixels that mix many materials. A planetary instrument design should explicitly declare these tradeoffs.

### 6.4 Spectral sampling

A narrow absorption feature can be missed if the instrument bands are too wide or poorly placed. Conversely, sampling far more finely than the instrument's true spectral resolving power creates redundant channels rather than new information.

## 7. Spectral signatures and material libraries

### 7.1 Spectral endmembers

An endmember is a representative spectral signature for a relatively pure material under defined conditions. Candidate classes include minerals, rocks, soils, salts, ices, liquid water, organic matter, vegetation pigments, aerosols and biological materials.

### 7.2 Libraries are conditional, not universal truth

A spectral library entry should include:
- Material identity and composition.
- Phase and hydration state.
- Grain-size range and particle morphology.
- Surface preparation/roughness.
- Temperature and pressure if relevant.
- Measurement geometry.
- Wavelength range and spectral resolution.
- Instrument and calibration metadata.
- Uncertainty and sample provenance.

The USGS Spectral Library contains measured spectra for minerals, soils, rocks, mixtures and other materials over broad wavelength coverage. It demonstrates the value of measured reference libraries, but fictional planetary materials need their own physically plausible signatures and environmental dependencies. [4]

### 7.3 Environmental dependence

Hydration, oxidation, weathering, grain size, coatings, biological films and temperature can shift or suppress spectral features. A mineral's dry laboratory spectrum is not a guaranteed match for a wet, weathered, dust-coated field surface.

### 7.4 Open-set recognition

The classifier must be able to say "unknown" or "mixture not represented in library." A 2025 CRISM study explicitly evaluates open-set mineral identification because real planetary spectra may not belong to the known training classes. [5]

## 8. Spectral mixture analysis

A pixel may contain several materials. In a simple linear mixture:
[
y(\lambda) = \sum_{i=1}^{n} a_i s_i(\lambda) + \epsilon(\lambda)
]
where y is measured spectrum, s_i are endmember spectra, a_i are abundance fractions and ε is residual/noise.

Fractions may be constrained to nonnegative values and sum to one for a closed mixture model, but real observations can violate simplistic assumptions because of intimate grain mixing, multiple scattering, shadowing, topography, nonlinear interactions and atmospheric path radiance.

A 2025 review of hyperspectral unmixing surveys algorithms for estimating endmembers and their fractional abundances, and notes the common linear-mixture assumption as a starting point rather than a universal law. [6]

Recommended approach:
- Begin with constrained linear unmixing for areal mixtures.
- Add intimate-mixture radiative-transfer models for particulate surfaces.
- Use multiple endmember sets when material spectra vary.
- Report residuals and unmodeled fractions.
- Preserve unknown components rather than forcing every pixel into a known class.

## 9. Atmospheric correction

A sensor above the surface measures a combination of surface-reflected/emitted radiance and atmospheric contributions. Atmospheric correction estimates and removes or models scattering and absorption between surface and sensor.

Important terms:
- Molecular (Rayleigh) scattering.
- Aerosol scattering and absorption.
- Cloud scattering/absorption.
- Gas absorption bands.
- Multiple scattering.
- Surface-atmosphere adjacency effects.
- Path radiance and diffuse transmission.
- Sun glint and specular reflection.
- Viewing geometry and optical path length.

JPL's imaging spectroscopy workflow identifies atmospheric correction as a core processing stage and describes empirical-line and radiative-transfer approaches. [1]

Correction quality must depend on atmospheric knowledge. If cloud, dust or gas profiles are poorly known, the retrieved surface spectrum should have larger uncertainty or be flagged unusable.

## 10. Geometry, BRDF and topographic correction

Surface orientation changes illumination and apparent brightness. A slope facing the star may be brighter than a shaded slope of identical material. Roughness and microfacet orientation alter directional reflection. Terrain shadows can hide targets entirely.

Observation geometry should include:
- Sensor position and attitude.
- Target location and local surface normal.
- Star/sun position.
- Incidence and emission angles.
- Phase angle.
- Terrain occlusion and shadow.
- Atmospheric path length.

A topographic correction should not erase real material differences or invent reflectance where a surface is unobserved. BRDF-aware retrieval is particularly important for repeat observations under changing geometry.

## 11. Mineralogy and geological mapping

Spectroscopy can help identify:
- Silicates and their alteration products.
- Iron-bearing minerals and oxidation states.
- Carbonates.
- Sulfates.
- Clays and hydrated minerals.
- Salts and evaporites.
- Volcanic glass and ash.
- Ice and volatile deposits.
- Organic coatings and weathering products.

The signal depends on crystal structure, electronic transitions, vibrational absorptions, grain size, mixtures and surface coatings. Geological interpretation should combine spectra with geomorphology, stratigraphy, thermal properties and in-situ measurements.

A spectral match alone should not assert a unique geological origin. For example, a hydrated mineral detection may indicate aqueous alteration but not uniquely determine the age, duration or source of water.

## 12. Vegetation, pigments and ecosystem observation

Spectral observations can infer:
- Pigment absorption and red-edge-like transitions.
- Leaf water content.
- Canopy density and structure.
- Lignin/cellulose and non-photosynthetic vegetation.
- Plant functional groups.
- Stress, senescence, fire damage and recovery.
- Photosynthetic activity proxies.

Seedrift already models plant hydraulics, pigments, canopy structure and vegetation–climate feedbacks in research architecture. The observation layer must not expose these state variables directly. It should infer them from reflected/transmitted/emitted light and sensor geometry.

A plant species may have overlapping signatures with other species or change appearance with season, water stress, disease, nutrient status and phenology. Use a hierarchy: broad vegetation class, functional type, probable species group, then species-level identification only when evidence supports it.

## 13. Ocean color and aquatic remote sensing

Ocean-color sensors infer water constituents from light leaving the water. Relevant properties include:
- Chlorophyll and phytoplankton pigment groups.
- Colored dissolved organic matter.
- Suspended mineral particles.
- Particle backscatter.
- Water absorption and scattering.
- Shallow-water bottom composition and bathymetry.
- Surface films, foam and glint.

The measured top-of-atmosphere signal can be dominated by atmospheric and surface contributions; the water-leaving component may be a small fraction. Atmospheric correction errors therefore strongly affect retrieved chlorophyll and other water properties. NASA analyses identify Rayleigh scattering and atmospheric correction as important uncertainty sources in ocean-color retrievals. [7][8]

Coastal waters are especially challenging because of adjacency effects, shallow bottoms, suspended sediments, CDOM, glint and heterogeneous aerosols. An algorithm calibrated for clear open ocean should not be applied unchanged to turbid estuaries.

## 14. Snow, ice and cryosphere observation

Optical spectra can infer snow grain size, impurities, melt state and surface type. Thermal sensors can help estimate temperature and melt conditions. Radar can observe ice/snow structure and deformation under cloud cover and at night.

Observation products may include:
- Snow cover fraction.
- Grain-size proxy.
- Wet/dry snow state.
- Ice surface temperature.
- Sea-ice concentration and deformation.
- Glacier velocity and elevation change.
- Ice-sheet surface motion.
- Permafrost freeze/thaw state.
- Ground subsidence and thermokarst change.

The 2026 SAR coordination review identifies ice sheets, glaciers, sea ice and permafrost among important application areas for current and next-generation SAR observations. [9]

## 15. Thermal infrared observation

Thermal instruments measure emitted radiance, not temperature directly. Surface temperature retrieval requires emissivity, atmospheric transmission, reflected downwelling thermal radiance and sensor calibration.

Thermal inertia is a derived property depending on conductivity, density and heat capacity. It can help distinguish materials with similar visible appearance but different subsurface/thermal behavior.

Important caveats:
- Mixed pixels average radiance, not necessarily temperature.
- Emissivity varies spectrally.
- Thin atmosphere and dense atmosphere require different correction.
- Night/day timing changes thermal contrasts.
- Vegetation canopy temperature differs from soil temperature.
- A hot target may be transient, such as fire or volcanic material.

## 16. Radar and synthetic aperture radar

### 16.1 Active microwave measurement

Radar transmits a known electromagnetic signal and measures returned energy and phase. Backscatter depends on dielectric properties, roughness, geometry, wavelength, polarization and volume structure.

### 16.2 Synthetic aperture radar (SAR)

SAR uses platform motion and coherent processing to synthesize a large aperture, producing high-resolution imagery. It can operate day/night and through many cloud conditions, unlike optical imaging.

NASA's NISAR mission overview describes L- and S-band SAR observations for land, water, vegetation, glaciers and ice sheets, with repeat observations and cloud-independent acquisition. [10]

### 16.3 Interferometric SAR

InSAR compares phase between observations to infer surface displacement or elevation under suitable coherence conditions. Applications include tectonic deformation, volcanic inflation/deflation, landslides, glacier flow and subsidence.

### 16.4 Polarimetry and wavelength

Polarization channels and wavelength provide different sensitivity to surface roughness, vegetation structure, soil moisture and subsurface scattering. No one radar band is universally optimal.

### 16.5 Radar limitations

Speckle, layover, shadow, decorrelation, vegetation penetration variability, dielectric ambiguity and geometric distortion must be represented. Radar is not a magic underground camera; penetration depth depends strongly on material, moisture, frequency and structure.

## 17. Lidar and active optical ranging

Lidar emits laser pulses and measures return time, intensity and potentially waveform shape. It can produce precise range and elevation information and, with suitable wavelengths and algorithms, vertical profiles through vegetation, clouds or water.

Potential products:
- Digital elevation models.
- Canopy height and vertical structure.
- Glacier/ice-sheet elevation.
- Cloud/aerosol vertical profiles.
- Coastal bathymetry in clear water.
- Terrain roughness and surface change.

A 2026 review of ICESat-2 photon-counting lidar describes its high-resolution profiling capability and growing use in three-dimensional ocean observation. [11]

Photon-counting instruments require background rejection and statistical detection. The system should preserve photon counts and noise distributions rather than store only an idealized line.

## 18. Atmospheric composition retrieval

Atmospheric spectroscopy can infer gas abundance, temperature structure, cloud/aerosol properties and sometimes vertical distribution from absorption/emission features. Retrieval depends on:
- Spectral line data and pressure broadening.
- Temperature and pressure profiles.
- Cloud and aerosol opacity.
- Path length and viewing geometry.
- Spectral resolution and calibration.
- Prior assumptions and parameterization.

A 2026 review of exoplanet retrieval emphasizes computational cost, prior dependence, model incompleteness and degeneracies. Similar issues apply to in-world atmospheric remote sensing: several combinations of gas abundance, temperature, clouds and aerosols can produce similar spectra. [2]

Do not convert a single absorption band into a definitive gas detection. Use multiple bands, independent measurements and posterior uncertainty.

## 19. In-situ instruments and ground truth

Orbital/airborne remote sensing should be complemented by:
- Contact spectrometers.
- Microscopes and imaging systems.
- X-ray fluorescence or diffraction instruments.
- Gas chromatographs and mass spectrometers.
- Electrochemical sensors.
- Thermometers and heat-flow probes.
- Soil moisture and conductivity probes.
- Seismometers and acoustic instruments.
- Biological sampling and microscopy.

In-situ measurements have high local detail but limited spatial coverage and may disturb the sample. Their value is calibration and ground truth for remote retrieval, not universal replacement of remote sensing.

## 20. Calibration and instrument characterization

A sensor model requires:
- Spectral response function for each band.
- Radiometric gain and offset.
- Dark current and detector noise.
- Nonlinearity and saturation.
- Point-spread function and modulation transfer.
- Pixel geometry and distortion.
- Wavelength calibration.
- Polarization sensitivity.
- Temperature dependence.
- Drift and aging.
- Internal/external calibration references.

Calibration should have a history. A damaged or aging sensor may drift, saturate or lose bands. A player may perform calibration observations against known references, but calibration cannot fix an invalid forward model or unmodeled atmosphere.

## 21. Noise and uncertainty model

Measurement uncertainty includes:
- Photon shot noise.
- Read noise.
- Dark current.
- Quantization.
- Thermal noise.
- Calibration uncertainty.
- Spectral stray light.
- Atmospheric correction error.
- Geolocation/registration error.
- Model discrepancy.
- Temporal mismatch between observation and ground truth.

Represent at minimum:
- Random noise.
- Systematic bias.
- Missing/saturated bands.
- Quality flags.
- Uncertainty covariance or per-band uncertainty.
- Confidence/probability for derived products.

Do not compress uncertainty into a single confidence percentage when the uncertainty is strongly wavelength-dependent or multimodal.

## 22. Retrieval, inversion and classification

### 22.1 Forward model

Given hypothesized surface/atmosphere state and geometry, predict sensor measurements. This is the physical backbone and should be reusable for rendering, sensor simulation and algorithm testing.

### 22.2 Inversion

Estimate state parameters from measurements. The problem may be ill-posed: multiple hidden states can generate similar observations.

### 22.3 Bayesian retrieval

A Bayesian retrieval combines likelihood and prior:
[
p(\theta\mid y) \propto p(y\mid\theta) p(\theta)
]
The output is a posterior distribution, not an unquestionable point truth. Priors must be inspectable and should not silently force a desired result.

### 22.4 Optimal estimation

Optimal estimation can efficiently retrieve parameters when the forward model and prior covariance are well characterized. It is useful for bounded parameter sets but can be sensitive to assumptions and local linearization.

### 22.5 Machine learning

Machine learning can accelerate classification and approximate expensive forward models, but needs representative training data, out-of-distribution detection and calibration. A model trained on one atmosphere or sensor should not be assumed valid for another.

### 22.6 Retrieval degeneracy

Different combinations of temperature, abundance, cloud opacity, surface composition and grain size can yield similar spectra. The 2026 review specifically warns that retrieval conclusions depend on priors, model completeness and data quality. [2]

### 22.7 Model comparison and detection claims

Evidence for one material over another depends on the candidate model set. If the correct material is absent from the library, the algorithm may confidently select the least-wrong option. Open-set recognition, residual diagnostics and "unknown" classes are essential.

## 23. Change detection and temporal observation

Repeated observations enable:
- Glacier retreat and ice-sheet motion.
- Vegetation phenology and succession.
- Drought stress and recovery.
- Fire scars and post-fire regrowth.
- Volcanic deformation and ash deposition.
- Flood extent and sediment plume evolution.
- Shoreline migration and delta change.
- Soil moisture and freeze/thaw cycles.
- Ocean blooms and marine heatwave impacts.

Change detection requires co-registration, comparable illumination/view geometry, consistent calibration and seasonal context. A change in sensor geometry can look like a material change.

The observation archive should retain timestamps, instrument configuration and processing version so that old products can be reprocessed when algorithms improve.

## 24. Sensor platforms and deployment

Possible platforms:
- Handheld instruments for local sampling.
- Surface stations for continuous monitoring.
- Rovers for transects and contact measurements.
- Aircraft/drones for regional high-resolution mapping.
- Balloons for atmospheric profiles.
- Orbiters for global or regional repeat coverage.
- Submersibles for water-column and seafloor observations.
- Fixed buoys and landers for long-term monitoring.

Platform constraints include energy, mass, power, thermal limits, communication bandwidth, mobility, terrain accessibility, atmospheric flight conditions and instrument contamination.

A platform's observation footprint must be derived from geometry and instrument characteristics, not simply a circular reveal radius.

## 25. Observation scheduling and mission planning

Scientific value depends on timing:
- Optical sensors need illumination and clear atmospheric windows.
- Thermal instruments benefit from day/night contrasts.
- Radar can operate in darkness and many cloud conditions but needs power and coherent geometry.
- Repeat-pass InSAR needs stable geometry and sufficient coherence.
- Atmospheric sounding may require limb or nadir geometry.
- Ocean color may require low glint and favorable atmosphere.
- Phenology and seasonal processes require repeated sampling at meaningful intervals.

A mission planner should balance target priority, revisit interval, weather, orbital geometry, power, data storage and communications.

## 26. Data products and provenance

Use a layered product model:
- Level 0: raw instrument telemetry.
- Level 1: calibrated measurements with geometry.
- Level 2: geophysical retrievals (reflectance, temperature, mineral class, water constituents).
- Level 3: gridded or temporally aggregated products.
- Level 4: model-derived synthesis, trends and forecasts.

The exact labels can be simplified for gameplay, but provenance must remain. Each product should record sensor ID, calibration version, algorithm version, timestamp, geometry, quality flags, uncertainty and source observations.

## 27. Planetary Observation System architecture

Proposed components:

### 27.1 ObservationCoordinator
Schedules acquisition, manages sensor state and coordinates product creation.

### 27.2 SensorPlatform
Owns location, orientation, mobility, energy, thermal condition, communications and payload mounting.

### 27.3 InstrumentModel
Owns spectral response, spatial footprint, point-spread, integration time, noise, calibration and failure modes.

### 27.4 ObservationForwardModel
Queries domain-owned physical properties through observation-safe interfaces and computes expected radiance/backscatter/range response.

### 27.5 MeasurementPipeline
Applies sampling, noise, quantization, missing data, calibration and raw-data storage.

### 27.6 RetrievalEngine
Runs classification, spectral unmixing, physical inversion, Bayesian retrieval or model-assisted inference.

### 27.7 SpectralLibrary
Stores versioned material signatures with conditions, uncertainties and provenance.

### 27.8 ObservationArchive
Stores raw and derived products, metadata, spatial coverage, processing history and confidence.

### 27.9 ScientificKnowledgeGraph
Links observations to hypotheses, inferred materials, environmental changes, samples and supporting/contradicting evidence.

None of these systems owns geology, atmosphere, ocean, ecology or hydrology truth. They consume read-only measurement interfaces and return evidence products.

## 28. Deterministic acquisition pipeline

1. Select target, sensor, time and observation geometry.
2. Snapshot relevant domain state and environmental conditions.
3. Calculate illumination/active transmission and target response.
4. Apply atmospheric/water-column propagation.
5. Integrate over sensor spectral and spatial response.
6. Add detector noise, quantization and instrument effects using deterministic seeds.
7. Write raw measurement with geometry and provenance.
8. Run calibration and quality screening.
9. Run retrieval and model comparison.
10. Store product, uncertainty and residual diagnostics.
11. Update scientific knowledge only from the retrieved product.
12. Preserve lineage to raw measurement and model versions.

This staged process prevents the retrieval from reading a later-mutated truth state and ensures reproducibility.

## 29. Performance, LOD and data-volume management

### Planetary scale
Use coarse observation products, low spectral dimensionality and precomputed material response tables. Orbital sensors sample swaths and footprints rather than every rendered pixel.

### Regional scale
Use medium-resolution multispectral or selected hyperspectral tiles, with more detailed atmospheric correction and temporal compositing.

### Local scale
Use high-resolution spectra, contact sensors, lidar waveforms, microscopy and detailed sample analysis.

### Data compression
Store calibrated products and sparse diagnostic spectra for routine use; retain raw data selectively for important discoveries or research missions. Use tiled, chunked, multiresolution data.

### Caching
Cache forward-model response by material/condition/band/geometry bins, but include model version and environmental state in cache keys. Do not cache a spectrum solely by material name.

### Streaming
Observation products must survive chunk unloads. A map tile should reference persistent products and their provenance, not depend on live scene nodes.

## 30. Cross-domain integration

- Radiation: spectral illumination, atmospheric transmission, surface emission and photon propagation.
- Atmosphere: gas absorption, clouds, aerosols, scattering and path correction.
- Geology: mineral spectra, grain size, alteration, topography and thermal inertia.
- Soil: moisture, organic matter, texture, salinity and surface crust.
- Vegetation: pigments, water content, canopy architecture and stress.
- Ocean: water-leaving radiance, turbidity, chlorophyll, CDOM and bottom reflectance.
- Cryosphere: snow grain size, ice phase, surface temperature and deformation.
- Hydrology: flood extent, water quality and moisture retrieval.
- Electricity/plasma: auroral emission, lightning optical signatures and ionospheric radio effects.
- Hazards: fire scars, volcanic ash, landslide deformation, flood extent and post-event change.
- Biology: inferred biomass/functional type, not direct organism state.

## 31. Scientific discovery and evidence quality

A discovery should be a hypothesis supported by observations, not a hidden-state unlock. Examples:
- A spectral feature suggests a hydrated mineral; a rover sample confirms it.
- Repeated thermal observations suggest subsurface heat flow; a probe measures a gradient.
- A vegetation spectral shift suggests drought stress; soil and atmospheric observations help discriminate causes.
- A radar deformation pattern suggests magma movement; seismic and gas observations strengthen or weaken the hypothesis.
- Ocean-color change suggests a bloom; water sampling identifies pigments and species.

Evidence can be graded:
- Candidate signal.
- Repeated/independent detection.
- Multi-instrument corroboration.
- In-situ confirmation.
- Mechanistic explanation supported by model and observations.

Contradictory evidence should update confidence rather than be discarded.

## 32. Calibration, validation and benchmarks

Validation should compare:
- Forward-model radiance against reference calculations.
- Instrument response against calibration targets.
- Spectral library signatures against independent measurements.
- Retrievals against synthetic known-truth cases and in-situ samples.
- Atmospheric correction across clear, hazy, cloudy and high-aerosol cases.
- Mineral unmixing across pure and mixed pixels.
- Ocean-color retrieval across clear, coastal and turbid waters.
- SAR backscatter/InSAR displacement against known surfaces and motion.
- Lidar range and waveform response against geometric targets.
- Uncertainty calibration: stated intervals should achieve appropriate coverage over repeated trials.

A retrieval with high classification accuracy but uncalibrated confidence is not scientifically reliable.

## 33. Failure modes

1. Reading hidden truth state directly into the observation result.
2. Treating RGB render color as a calibrated spectrum.
3. Ignoring atmosphere and surface geometry.
4. Treating reflectance as independent of illumination/view geometry.
5. Assuming a material has one invariant spectrum.
6. Forcing unknown materials into known classes.
7. Ignoring mixed pixels and subpixel heterogeneity.
8. Treating all spectral bands as equally informative.
9. Confusing thermal radiance with temperature.
10. Ignoring emissivity uncertainty.
11. Applying open-ocean algorithms to turbid coastal water.
12. Treating radar as direct subsurface imaging.
13. Ignoring speckle, layover, shadow and decorrelation.
14. Treating lidar returns as noiseless points.
15. Claiming gas detection from one ambiguous absorption feature.
16. Hiding retrieval priors and model assumptions.
17. Reporting a single confidence score for multimodal posteriors.
18. Ignoring calibration drift and instrument aging.
19. Losing observation provenance after reprocessing.
20. Comparing non-co-registered images as if they were identical footprints.
21. Storing all raw hyperspectral data at full resolution without a budget.
22. Letting sensor LOD depend on rendered terrain LOD.
23. Generating a discovery from a classification without residual checks.
24. Failing to represent missing bands, clouds, saturation or low SNR.

## 34. Staged roadmap

1. Define observation-safe domain interfaces and the truth/measurement separation.
2. Build a compact multispectral radiometric forward model for a few material classes.
3. Add instrument response, geometry, atmosphere and deterministic noise.
4. Add calibration and raw observation provenance.
5. Add basic classification with unknown class and confidence diagnostics.
6. Add spectral libraries and constrained linear unmixing.
7. Add vegetation and mineral retrievals.
8. Add thermal infrared temperature/emissivity inversion.
9. Add ocean-color and water-column retrieval.
10. Add SAR backscatter and repeat-pass deformation products.
11. Add lidar range/waveform and terrain/canopy products.
12. Add Bayesian atmospheric retrieval and scientific hypothesis tracking.
13. Add multi-instrument data fusion and mission planning.
14. Add planetary-specific spectral libraries and non-Earth atmosphere models.

The best first implementation slice is not a complete hyperspectral satellite. It is a **small multispectral instrument with an explicit forward model, atmospheric path, geometry, sensor noise, calibration and an unknown-material result**. This proves the separation between world truth and evidence before the system grows.

---

## 35. Further research topics exposed

- Planetary geodesy, coordinate frames, map projections and reference systems.
- Navigation, localization, terrain-relative mapping and uncertainty.
- Autonomous science planning and active learning.
- Sample acquisition, contamination control and laboratory analysis.
- Planetary sensor networks, communications and data relay.
- Spectral libraries for exotic minerals, ices, organics and atmospheric aerosols.
- Radar polarimetry, tomography and subsurface sounding.
- Passive microwave radiometry and dielectric retrieval.
- Gravity and magnetic-field mapping.
- Seismic tomography and interior structure inference.
- Planetary photogrammetry, stereo reconstruction and structure-from-motion.
- Data assimilation and digital-twin state estimation.
- Scientific reproducibility, model provenance and uncertainty propagation.

---

## Selected scientific and institutional sources

1. NASA/JPL AVIRIS, “Imaging Spectroscopy.” https://aviris.jpl.nasa.gov/aviris/imaging_spectroscopy.html
2. Barstow, J. K. & Welbanks, L. (2026). “Computational challenges in exoplanet atmospheric retrieval.” *Living Reviews in Computational Astrophysics*, 12, 6. https://doi.org/10.1007/s41115-026-00031-9
3. NASA Science, “Spectral Bands and Applications.” https://science.nasa.gov/mission/landsat/spectral-bands-and-applications/
4. U.S. Geological Survey, “USGS Spectral Library.” https://www.usgs.gov/labs/spectroscopy-lab/usgs-spectral-library
5. “Open-set mineral identification from CRISM hyperspectral data.” *Planetary and Space Science* (2025), 269, 106218. https://doi.org/10.1016/j.pss.2025.106218
6. Gimenez Zapiola, A. et al. (2025). “Hyper-spectral Unmixing algorithms for remote compositional surface mapping: a review of the state of the art.” *Applied Computing and Geosciences*, 28, 100297. https://doi.org/10.1016/j.acags.2025.100297
7. NASA, “Determining the primary sources of uncertainty in retrieval of marine remote sensing reflectance from satellite ocean color sensors.” https://ntrs.nasa.gov/citations/20220006580
8. “Sensitivity of Satellite Ocean Color Data to Atmospheric Correction.” NASA Technical Reports Server. https://ntrs.nasa.gov/api/citations/20205001479/downloads/modis_vicar_tgrs_2020.pdf
9. “Observation and Coordination Needs for Current, Near-Future, and Next Generation Earth-Observing SAR Systems.” *Earth and Space Science* (2026). https://doi.org/10.1029/2025EA004868
10. NASA Science, “NISAR Mission Overview.” https://science.nasa.gov/mission/nisar/mission-overview/
11. Chen, P. et al. (2026). “Ice, Cloud, and Land Elevation Satellite-2 Photon-Counting Lidar for 3-Dimensional Ocean Observation: A Comprehensive Review of Algorithms, Applications, and Synergistic Opportunities.” *Journal of Remote Sensing*, 6, 1040. https://doi.org/10.34133/remotesensing.1040
12. NASA Goddard, “Earth Observation and Remote Sensing.” https://www.nasa.gov/goddard/frontdoor/earthobservation/
13. NASA Science, “Spectroscopy 101 – Types of Spectra and Spectroscopy.” https://science.nasa.gov/mission/webb/science-overview/science-explainers/spectroscopy-101-types-of-spectra-and-spectroscopy/
14. “Data challenges and prospects of high-resolution spectroscopy of exoplanets.” *Nature Reviews Physics* (2025). https://doi.org/10.1038/s42254-025-00839-z
15. “Towards the Habitable Worlds Observatory: retrieval of reflection spectra from evolving Earth analogues using 1D CNNs.” *RAS Techniques and Instruments* (2026). https://doi.org/10.1093/rasti/rzag084

*This document is research and architecture guidance. It does not claim Seedrift currently implements scientific remote-sensing instruments, spectral retrieval, hyperspectral mapping, SAR, lidar, calibration or a scientific observation archive.*
