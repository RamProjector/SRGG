# Seedrift Research: Planetary Molecular Spectroscopy, Chemical Sensing, Laboratory Measurement Physics and Observation Models

**Date:** 2026-12-02  
**Research type:** Scientific and architecture research; no runtime implementation  
**Project:** Seedrift / SRGG  
**Branch target:** feature/biome-ground-cover-instancing

## Executive synthesis

A planetary simulation should not turn its internal chemistry directly into perfect observations. A simulated fluid may contain a known mixture of water, salts, dissolved gases, organics and mineral particles, but a spectrometer does not observe that list. It observes photons, ions, diffracted X-rays, neutrons, gamma rays, electrical currents, thermal emission or other instrument-specific signals after they have interacted with a sample, an atmosphere, an optical path, an instrument and a data-processing pipeline.

This research develops an instrument-to-chemistry observation framework for Seedrift. It spans molecular spectroscopy, mineral spectroscopy, elemental analysis, mass spectrometry, diffraction, radiometry, electrochemical sensing, sample preparation, calibration, contamination, detection limits, signal processing, spectral retrieval, uncertainty and planetary mission operations.

The core recommendation is to introduce a **forward observation layer** between simulated physical/chemical state and reported measurement. The forward layer should model:
1. The actual target state and its spatial/temporal heterogeneity.
2. The physical interaction between target and probe or emitted radiation.
3. Propagation through atmosphere, plume, regolith, ice, sample cell or optical path.
4. Instrument transfer function, spectral response and detector behavior.
5. Noise, background, drift, saturation, quantization and data compression.
6. Calibration and correction products.
7. Retrieval algorithms that infer composition from the signal.
8. Uncertainty, ambiguity, detection limits and provenance.

A measurement is not the underlying truth; it is a noisy, filtered, instrument-dependent observation. The inversion from signal to composition is often non-unique. This is particularly important for mixed minerals, overlapping molecular bands, fluorescence backgrounds, fragmented molecules in mass spectrometry, aerosols, low signal-to-noise measurements and exoplanet atmospheric retrieval.

### Key findings

- **No single instrument measures all chemistry.** Raman is sensitive to molecular vibrations and mineral phases; LIBS produces elemental plasma emission; infrared spectra constrain vibrational bands and thermal emission; X-ray diffraction identifies crystalline structure; mass spectrometry resolves mass-to-charge signals; gas chromatography separates mixtures before mass analysis; neutron and gamma-ray spectroscopy constrain bulk elemental composition.
- **Instrument complementarity is a scientific requirement.** NASA's SuperCam integrates LIBS, Raman, time-resolved fluorescence and passive visible/infrared spectroscopy, with imaging context and a microphone. This is a strong reference architecture for cross-checking independent observables.
- **A spectrum is not a direct chemical inventory.** Grain size, opacity, intimate mixing, temperature, pressure, phase, orientation, surface roughness, optical path and calibration all change signal amplitude and shape.
- **Raman measurements in mixtures can be biased by absorption.** A 2026 study develops explicit models for nonlinear attenuation by dark minerals, showing that peak intensity cannot always be translated directly into abundance.
- **LIBS is environment-dependent.** Plasma lifetime, size and emission change with atmosphere, pressure, irradiance, sample composition and timing. Calibration trained under terrestrial air cannot simply be transferred to Mars, Titan or vacuum.
- **Mass spectrometry is a chain of processes.** Sampling, desorption or pyrolysis, ionization, fragmentation, mass analysis, detector response and chromatographic separation each introduce selectivity and uncertainty.
- **Sample handling is part of the measurement.** The SAM instrument on Curiosity illustrates how derivatization chemistry, leaks, blanks, baked surfaces, ovens, traps and column selection affect interpretation. A measured organic can be indigenous, a reaction product, a contaminant or an instrument artifact.
- **Spectral retrieval is an inverse problem.** Atmospheric retrieval requires opacity data, radiative transfer, line broadening, instrument convolution and statistical inference. Different forward models can produce retrieval differences of tens of ppm in some exoplanet cases.
- **Calibration is a continuous evidence stream.** Internal standards, dark measurements, wavelength references, radiometric sources, witness plates, procedural blanks, calibration targets and repeat measurements are not optional decoration.
- **Seedrift already has simplified atmospheric composition sampling and gas-state simulation, but it does not have a general spectrometer, mass spectrometer, XRD, chemical sensor or full measurement pipeline.** The architecture below is proposed, not implemented.

## 1. Scope and measurement philosophy

The research covers optical and non-optical planetary chemical sensing, including:
- Raman and surface-enhanced Raman concepts.
- Laser-induced breakdown spectroscopy (LIBS).
- Photoluminescence and time-resolved fluorescence.
- Infrared absorption, reflectance and thermal emission.
- Ultraviolet-visible spectroscopy and atmospheric absorption.
- X-ray diffraction (XRD) and X-ray fluorescence (XRF).
- Mass spectrometry, laser desorption, ionization and fragmentation.
- Gas chromatography and evolved-gas analysis.
- Tunable laser spectroscopy and isotope ratios.
- Neutron and gamma-ray spectroscopy.
- Thermal, electrical, dielectric and electrochemical sensors.
- Sample acquisition, preparation, separation and contamination control.
- Calibration, detector physics, signal processing and retrieval.
- Observation operators for planetary and exoplanet environments.

The design principle is to separate five concepts:
1. **Latent physical state:** the actual simulated material, composition, phase and environment.
2. **Physical signal generation:** the interaction of the material with light, particles, fields, heat or chemical probes.
3. **Instrument response:** how optics, sensors, electronics and sampling hardware transform the signal.
4. **Observed data:** raw counts, voltages, spectra, images or event lists.
5. **Inferred scientific result:** estimated species, abundance, phase, isotope ratio or geological interpretation.

Never collapse these into one variable called "measured chemistry."

## 2. Measurement chain and observation operator

A general observation operator can be represented as:

    y = D( I( P( S(x, theta_target), theta_env ), theta_instrument ) ) + noise

where:
- x is the underlying planetary state.
- S is the target-signal interaction model.
- P represents propagation through atmosphere, plume, regolith, ice, sample chamber or optical path.
- I is the instrument transfer function.
- D is detector and electronics response, including sampling and quantization.
- noise includes stochastic and correlated effects.
- theta values are target, environment and instrument parameters.

A calibration and retrieval pipeline then maps raw data y to an estimate:

    x_hat, uncertainty = R( C(y, calibration), prior, forward_model )

where C is calibration and correction, and R is the retrieval/inference method. The result x_hat is an estimate, not the original state.

The observation operator should be composable. For example, a Raman instrument may require a laser source model, target scattering model, fluorescence background, optical collection, spectrometer line-spread function, detector quantum efficiency and readout noise. A mass spectrometer requires sample processing, ionization, mass analyzer transmission, detector response and calibration. Each stage should be independently inspectable.

## 3. Optical spectroscopy foundations

An optical spectrum records intensity or radiance as a function of wavelength, frequency or wavenumber. The measured spectrum depends on:
- Source spectrum and stability.
- Absorption, emission, scattering and reflection.
- Optical path length and geometry.
- Target temperature and phase.
- Molecular transition strengths and line shapes.
- Grain size, porosity and surface roughness.
- Instrument spectral response and resolution.
- Detector sensitivity, dark current and background.
- Calibration and data processing.

Spectral resolution is commonly expressed as R = lambda / Delta-lambda. Wavelength accuracy, resolving power, radiometric accuracy and signal-to-noise are separate specifications. A high-resolution spectrum can still be inaccurate in absolute intensity; a high-sensitivity detector can still have poor species identifiability if spectral features overlap.

The instrument must preserve raw or minimally processed data and record every correction applied. Normalization can remove useful absolute-intensity information, while smoothing and aggressive baseline removal can erase narrow peaks or introduce false structure.

## 4. Raman spectroscopy

Raman spectroscopy measures inelastic scattering of incident photons due to vibrational or rotational transitions. The Raman shift provides molecular and mineral fingerprints. It can be used remotely and may require little or no sample preparation, making it valuable for planetary surface analysis.

Important dependencies:
- Excitation wavelength and laser linewidth.
- Raman cross-section and polarization.
- Optical geometry and collection efficiency.
- Sample temperature and pressure.
- Crystallinity, orientation and phase.
- Grain size and optical absorption.
- Fluorescence background.
- Cosmic-ray or detector artifacts.
- Spectral resolution and calibration.

Raman intensity is not a universal linear measure of concentration. In geological mixtures, absorption and scattering by other phases can attenuate excitation and return photons nonlinearly. A 2026 *Analytical Chemistry* paper specifically develops mathematical models for absorption effects in two-component mineral mixtures, including cases with dark, strongly absorbing phases. Seedrift should represent mixture optics explicitly rather than simply summing pure-mineral library spectra.

### 4.1 Fluorescence interference

Fluorescence can overwhelm Raman peaks. It depends on excitation wavelength, organic matter, transition-metal ions, defects and sample history. Mitigation strategies include changing excitation wavelength, time-gated detection, baseline modeling, spectral separation and corroborating techniques. Each mitigation has trade-offs in sensitivity, instrument complexity, photochemical damage and acquisition time.

### 4.2 Raman calibration and standards

Calibration needs:
- Wavelength/shift standards with known Raman bands.
- Relative-intensity correction standards.
- Laser power monitoring.
- Detector dark and background measurements.
- Spectral response correction.
- Repeated measurements to detect drift.
- Temperature and pressure metadata.

NIST's Raman and fluorescence relative-intensity standards program emphasizes traceable intensity correction, certified values, uncertainty and limitations under specified excitation wavelengths and Raman-shift ranges. A calibration is valid only for the instrument configuration and conditions it covers.

## 5. Laser-induced breakdown spectroscopy (LIBS)

LIBS focuses a high-energy laser pulse onto a target, generating a transient plasma. Excited atoms and ions emit characteristic optical lines as the plasma evolves. LIBS is particularly useful for elemental analysis and remote standoff measurement.

A physically meaningful LIBS forward model needs:
- Laser pulse energy, duration, wavelength, spot size and focus.
- Target absorptivity, thermal properties, composition and surface state.
- Ablated mass and plasma geometry.
- Plasma temperature, electron density and time evolution.
- Atmospheric pressure, composition and gas breakdown effects.
- Atomic/ionic line data and continuum emission.
- Self-absorption, line broadening and optical depth.
- Spectrometer response and detector gating.
- Shot-to-shot variability and crater evolution.

LIBS is not equivalent to molecular spectroscopy. Plasma emission usually destroys the local sample and reports elemental information; molecular bonds are largely broken in the plasma. Mineral identity requires inference from elemental patterns and complementary observations.

A 2025 study investigated plasma lifetime, size and emission under Earth, Mars and lunar conditions, emphasizing that environmental conditions change the plasma itself. LIBS calibration must therefore be body- and environment-aware. Atmospheric pressure and composition influence plasma confinement and line intensity.

### 5.1 Quantitative LIBS

Quantitative elemental abundance retrieval requires standards, matrix-matched calibration, plasma correction, line selection, self-absorption assessment and uncertainty. Matrix effects can cause the same element concentration to yield different line intensities in different materials. Calibration transfer between terrestrial analogues and extraterrestrial targets must be justified.

## 6. Photoluminescence and fluorescence

Photoluminescence measures light emitted after optical excitation. It can reveal defects, impurities, rare-earth elements, organics, minerals and electronic structure. Time-resolved fluorescence can distinguish emission lifetimes and suppress some backgrounds.

Key model variables:
- Excitation wavelength and pulse shape.
- Absorption cross-section.
- Quantum yield.
- Emission spectrum and lifetime.
- Temperature-dependent quenching.
- Concentration quenching and energy transfer.
- Reabsorption and scattering.
- Detector spectral response and temporal gate.

A fluorescence signal is not a unique biosignature. Minerals, defects, organics and abiotic processes can fluoresce. Interpretation requires spectral context, lifetime behavior, sample history and independent chemistry.

## 7. Infrared absorption, reflectance and thermal emission

Infrared spectroscopy probes molecular vibrational transitions, lattice modes, hydration, hydroxyl groups, carbonates, sulfates, silicates, ices and atmospheric gases. The measured quantity may be transmission, reflectance, emissivity or radiance.

For planetary surfaces, reflectance spectra depend on grain size, porosity, intimate and areal mixing, surface roughness, viewing geometry, illumination, temperature and atmospheric correction. Thermal emission spectra depend on surface temperature, emissivity, thermal gradients and radiative transfer through the granular medium.

A 2026 Monte Carlo radiative-transfer study simulates thermal infrared emission from granular planetary surfaces, including mineral mixtures and thermal gradients. This reinforces that simple linear spectral mixing can fail when grains, absorption and thermal structure interact.

### 7.1 Atmospheric infrared spectroscopy

Atmospheric retrieval requires:
- Molecular line positions and strengths.
- Temperature-dependent partition functions.
- Pressure broadening by the actual bulk gas.
- Doppler broadening.
- Continuum absorption and collision-induced absorption.
- Aerosol/cloud scattering and absorption.
- Temperature and pressure profiles.
- Geometry, path length and viewing angle.
- Instrument line-spread function and spectral sampling.

A 2026 review of exoplanet retrieval emphasizes opacity accuracy, pressure and temperature broadening, correlated-k approximations, line-by-line calculations, and computational expense. At high spectral resolution, line positions can be as important as line strengths. Low-resolution spectra may blend features that are separable at higher resolution.

### 7.2 Thermal infrared radiative transfer

For planetary surfaces, the forward model should include Planck emission, wavelength-dependent emissivity, atmospheric transmission, reflected solar contribution where relevant, multiple scattering and thermal gradients. The model should not assume one surface temperature for a heterogeneous pixel unless the approximation is explicit.

## 8. Ultraviolet-visible spectroscopy

UV-visible spectroscopy can detect electronic transitions, radicals, aerosols, atmospheric trace gases, chromophores and selected dissolved species. It is useful for planetary atmospheres, plumes, icy surfaces and laboratory analogue fluids.

Important effects:
- Solar or lamp source spectrum.
- Molecular absorption cross-sections.
- Photodissociation and fluorescence.
- Aerosol scattering.
- Rayleigh scattering.
- Solar occultation geometry.
- Stray light and detector nonlinearity.
- Radiation-induced detector degradation.
- Wavelength-dependent optical throughput.

UV observations can be highly sensitive to trace absorbers but are vulnerable to line-of-sight ambiguity and overlapping absorption. A retrieved column abundance is not automatically a local concentration.

## 9. X-ray diffraction and X-ray fluorescence

XRD measures diffraction from periodic crystal structures. It can identify crystalline phases and estimate mineral abundances from patterns, subject to crystallinity, grain statistics, preferred orientation, amorphous content and calibration.

XRF measures characteristic X-ray emission after excitation and provides elemental composition. It complements XRD because elemental abundance does not uniquely specify mineral structure, while diffraction does not quantify every amorphous or poorly crystalline component equally well.

NASA's CheMin on Curiosity combines X-ray diffraction and X-ray fluorescence. It analyzes powdered rock or soil in reusable sample cells and includes internal calibration standards. Its sample preparation, finite sample mass, acquisition time and cell history are part of the measurement system. The instrument illustrates why mineralogical identification benefits from controlled sample delivery and known standards.

Required XRD/XRF model components:
- X-ray source spectrum and geometry.
- Sample composition, crystallinity and grain size.
- Diffraction structure factors and peak positions.
- Fluorescence yields and absorption edges.
- Detector energy response and spatial response.
- Background, fluorescence overlap and detector noise.
- Sample-cell windows and absorption.
- Calibration standards and phase libraries.

XRD is not a direct universal mineral census. Amorphous phases, nanoscale crystallites, preferred orientation and overlapping peaks can complicate identification. Results should report phase uncertainty and unresolved fractions.

## 10. Mass spectrometry

Mass spectrometry measures ions by mass-to-charge ratio (m/z). It can identify isotopes, molecules, fragments and trace gases depending on ionization, mass analyzer, resolution, sensitivity and sample preparation.

A complete mass-spectrometry model includes:
1. Sample collection and transfer.
2. Desorption, heating, pyrolysis or laser ablation.
3. Ionization mechanism.
4. Ion extraction and focusing.
5. Mass analyzer transmission and resolution.
6. Detector efficiency, dead time and dynamic range.
7. Background and contamination.
8. Calibration standards and mass-axis correction.
9. Peak deconvolution and molecular identification.

Mass peaks are not always unique molecules. Isobars, fragmentation, isotopic patterns, ion-molecule reactions and unresolved mixtures create ambiguity. High mass resolution improves separation but increases instrument and data requirements.

### 10.1 Ionization methods

Electron impact, chemical ionization, photoionization, laser desorption/ionization and other methods have different fragmentation patterns and ionization efficiencies. A simulation must model the method used; the same molecule can yield different spectra under different ionization conditions.

### 10.2 Mass analyzers

Quadrupole, ion trap, time-of-flight, magnetic sector and Orbitrap-like analyzers have different mass range, resolving power, duty cycle, dynamic range, sensitivity and calibration behavior. A generic "mass spectrometer" cannot be represented by one resolution number.

A 2025 review of miniature planetary mass spectrometry discusses ion sources, mass analyzers and data acquisition as separate design constraints. Europa Clipper's MASPEX and Dragonfly's DraMS demonstrate the role of high-capability mass spectrometry in planetary plume/atmosphere and surface-organic analysis.

## 11. Gas chromatography and evolved-gas analysis

Gas chromatography separates volatile compounds by interaction with a stationary phase and transport by a carrier gas. Retention time, column chemistry, temperature program, flow rate, pressure and detector response affect separation.

Evolved-gas analysis heats a sample and monitors released volatiles as a function of temperature. It can identify water, CO2, sulfur species, organics and decomposition products, but the measured gas may be produced by thermal alteration rather than being present as a free molecule in the original sample.

Curiosity's SAM suite combines quadrupole mass spectrometry, six gas-chromatography columns and tunable laser spectroscopy. It uses pyrolysis, evolved-gas analysis, chemical derivatization and isotope measurements. This provides a strong model for staged sample-processing and measurement pipelines.

### 11.1 Pyrolysis caveats

Heating can:
- Desorb molecules.
- Decompose organics.
- Oxidize or chlorinate compounds.
- Release gases from minerals.
- Transform salts and hydrates.
- Create secondary reaction products.
- Destroy fragile compounds.

Therefore, the temperature profile and gas-release curve are part of the observation. Do not label every detected volatile as a molecule that existed unchanged in the original environment.

### 11.2 Derivatization and extraction

Derivatization can convert polar, nonvolatile molecules into forms that can pass through chromatographic columns. Reagents can leak, react with water or sample constituents, and create background products. A result must include reagent blanks, procedural blanks, internal standards, reagent lot and processing history.

## 12. Tunable laser spectroscopy and isotope measurements

Tunable laser spectroscopy measures narrow absorption features by scanning or locking a laser to selected transitions. It can measure trace gases and isotope ratios with high precision when line parameters, pressure, temperature and optical path are controlled.

The forward model must include:
- Transition frequency and line strength.
- Isotopologue abundance.
- Pressure and Doppler broadening.
- Temperature-dependent line populations.
- Path length and gas pressure.
- Laser linewidth and frequency calibration.
- Baseline etalons and optical fringes.
- Detector noise and lock-in or modulation response.

Isotope ratios require correction for fractionation during sample handling and measurement. A measured isotope ratio can constrain source and process but rarely identifies a unique origin by itself.

## 13. Neutron and gamma-ray spectroscopy

Neutron and gamma-ray measurements provide bulk elemental constraints, often over larger footprints and depths than optical surface spectroscopy.

Neutron spectroscopy can infer hydrogen abundance from changes in neutron populations and energy distributions. Gamma-ray spectroscopy can identify elemental signatures from natural radioactivity or particle-induced nuclear reactions. Detector response, cosmic-ray background, shielding, geometry, counting statistics and spatial averaging all matter.

MESSENGER's neutron and gamma-ray spectrometers are examples of elemental mapping from orbit. Gamma-ray energy resolution and detector temperature are critical; neutron energy bands provide different sensitivity to hydrogen and other materials.

These methods do not directly reveal molecular bonding or mineral phase. They should be fused with Raman, IR, XRD, LIBS and mass spectrometry rather than substituted for them.

## 14. Electrochemical, conductivity and dielectric sensing

Chemical sensors may measure ion activity, redox potential, pH-like response, conductivity, dielectric permittivity, gas partial pressure or specific analyte response.

A sensor model must distinguish:
- Thermodynamic state from electrode potential.
- Reference electrode and junction potential.
- Temperature compensation.
- Calibration curve and sensor drift.
- Selectivity and cross-sensitivity.
- Fouling, poisoning and surface aging.
- Response time and hysteresis.
- Detection range and saturation.

An electrode reading is operationally defined by the electrode system and calibration. It is not automatically an absolute universal chemical potential. In non-aqueous solvents and concentrated brines, conventional aqueous pH assumptions may fail.

## 15. Sampling, sample preparation and contamination

Sample handling can dominate the credibility of trace chemical detection. The measurement chain includes the collection tool, transfer path, sieve, drill, sample cup, oven, reagent, gas line, trap, column and instrument chamber.

Contamination sources include:
- Spacecraft materials, adhesives, lubricants and polymers.
- Outgassing during cruise and thermal cycling.
- Dust or residues from previous samples.
- Reagent impurities and leaks.
- Sample-cell carryover.
- Laboratory handling and terrestrial analogues.
- Memory effects in valves, tubing and traps.
- Radiation- or heat-induced decomposition of spacecraft materials.

SAM documentation describes screening materials, witness plates, procedural blanks and bakeout procedures. It also records the challenge of interpreting chlorinated organic products in the context of reagent-water interactions. This is a key lesson: contamination and instrument chemistry can produce real signals that are not indigenous planetary chemistry.

Every sample analysis should carry:
- Sample acquisition location and time.
- Collection tool and material-contact history.
- Transfer and storage duration.
- Temperature and pressure history.
- Sample mass, grain-size distribution and preparation.
- Reagent, blank and internal-standard records.
- Previous samples and cleaning cycles.
- Instrument state and calibration state.
- Contamination assessment.

## 16. Calibration architecture

Calibration should be hierarchical:

### 16.1 Detector calibration
Dark current, bias, gain, read noise, linearity, saturation, pixel response, dead time and detector quantum efficiency.

### 16.2 Spectral calibration
Wavelength or wavenumber axis, mass axis, energy axis, Raman shift, diffraction angle, line-spread function and resolution.

### 16.3 Radiometric calibration
Absolute or relative intensity, spectral throughput, source power, optical efficiency and detector response.

### 16.4 Chemical calibration
Known standards, matrix-matched samples, mixtures, isotopic references, internal standards, retention-time standards and reference gases.

### 16.5 Environmental calibration
Temperature, pressure, vacuum, gas composition, humidity, gravity, radiation environment and thermal drift.

### 16.6 Operational calibration
Repeated reference targets, blank sequences, calibration cycles, instrument health trends, contamination checks and cross-calibration between instruments.

Each calibration record must include date, configuration, reference standard, uncertainty, traceability, environmental conditions, validity range and software version.

## 17. Detector physics and noise

Common noise and systematic effects include:
- Photon shot noise.
- Dark current and dark-current shot noise.
- Readout noise.
- Thermal background.
- Cosmic-ray hits and radiation damage.
- Detector persistence and charge trapping.
- Pixel nonuniformity.
- Gain drift and nonlinearity.
- Saturation and blooming.
- Stray light and optical ghosts.
- Scattered-light background.
- Electronic crosstalk and 1/f noise.
- Pointing jitter and motion smear.
- Thermal expansion and spectral drift.
- Quantization and compression artifacts.

Random noise may average down with repeated measurements; correlated and systematic errors generally do not. Repeated exposures should not be assumed independent. A noise model should include covariance where the instrument produces correlated errors.

## 18. Signal processing and spectral interpretation

Processing stages can include:
- Dark and bias subtraction.
- Cosmic-ray rejection.
- Flat-field and pixel response correction.
- Wavelength/mass/energy calibration.
- Background and baseline estimation.
- Stray-light correction.
- Spectral response correction.
- Line fitting and deconvolution.
- Peak detection.
- Continuum removal.
- Noise covariance estimation.
- Spectral unmixing.
- Abundance inference and uncertainty propagation.

Algorithms must preserve raw data and intermediate products. Every transformation should be versioned and reversible where feasible. Avoid hiding decisions in opaque preprocessing.

Machine learning can help classify spectra and accelerate retrievals, but it must be trained on representative planetary analogues and instrument response. Domain shift is severe when changing atmosphere, pressure, temperature, matrix, grain size, laser wavelength or detector configuration. A classifier confidence score is not automatically a calibrated probability of correct chemical identification.

## 19. Spectral libraries and reference materials

A useful library entry needs more than a spectrum and a label. Store:
- Material identity and purity.
- Mineral phase or molecular structure.
- Elemental and isotopic composition where known.
- Grain size and morphology.
- Sample preparation.
- Temperature, pressure and atmosphere.
- Excitation wavelength and power.
- Geometry and polarization.
- Instrument model and calibration.
- Spectral resolution and integration time.
- Replicate count and uncertainty.
- Known mixtures and interference effects.
- Provenance and licensing.

Library spectra acquired under Earth conditions should not be treated as universal templates. Temperature, pressure, hydration, phase, radiation damage and matrix effects can shift peaks or alter intensity.

## 20. Forward models and retrieval algorithms

A forward model predicts raw or calibrated measurements from a proposed state. Retrieval inverts this model to infer the state.

For optical spectroscopy, forward models may require:
- Molecular/atomic transition databases.
- Absorption and scattering coefficients.
- Radiative transfer.
- Surface bidirectional reflectance.
- Thermal emission.
- Aerosol/cloud properties.
- Instrument spectral convolution.
- Detector sampling and noise.

For mass spectrometry, forward models may require:
- Ionization probabilities.
- Fragmentation pathways.
- Mass analyzer transmission.
- Peak shape and resolution.
- Detector efficiency and background.
- Chromatographic retention and co-elution.

Retrieval approaches include least squares, Bayesian inference, Markov chain Monte Carlo, nested sampling, regularized inversion, nonnegative unmixing, and machine-learning surrogates. Selection depends on dimensionality, multimodality, uncertainty and compute budget.

A 2026 review of exoplanet atmospheric retrieval notes that opacity model and implementation differences can shift synthetic spectra by tens of ppm and affect retrieved values. It highlights the high computational cost of large retrieval ensembles and the trade-off between physical fidelity and computational tractability.

## 21. Identifiability and false certainty

Different compositions can produce similar spectra. Examples:
- Overlapping Raman bands from different minerals.
- Similar IR features from different hydrated phases.
- Isobaric or fragment mass peaks.
- Co-eluting compounds in GC.
- Aerosol and gas spectral degeneracy.
- Surface temperature and emissivity trade-offs.
- Grain size and composition trade-offs.
- Mixtures that hide low-abundance phases.

A retrieval must report:
- Alternative candidate species or mixtures.
- Detection confidence and false-positive risk.
- Parameter correlations.
- Upper limits when a species is not detected.
- Detection limit under actual observation conditions.
- Model discrepancy and calibration uncertainty.
- Whether the data uniquely identify the interpretation.

A non-detection is not proof of absence. It may indicate insufficient sensitivity, obscuration, poor sampling, unfavorable transition strength or instrument limitations.

## 22. Multi-instrument fusion

Combine methods according to their actual physical sensitivities:
- Raman + LIBS: molecular/mineral fingerprint plus elemental constraints.
- Raman + fluorescence: phase fingerprint plus defect/organic emission behavior.
- IR + thermal imaging: composition and hydration with temperature/emissivity context.
- XRD + XRF: crystalline phase and elemental composition.
- GC-MS + tunable laser spectroscopy: molecular identification and selected isotope/trace gas constraints.
- Mass spectrometry + dust impact/particle analysis: composition of plume grains and neutral gas.
- Neutron + gamma ray: hydrogen and bulk elemental constraints.
- Spectroscopy + imaging + geophysics: composition anchored to geology and subsurface context.

Fusion should happen at the observation and inference level with uncertainty propagation, not by forcing every instrument into one shared scalar abundance. Preserve each sensor's native measurement and forward model.

## 23. Planetary mission examples and lessons

### 23.1 Mars rovers

SuperCam demonstrates remote multimodal spectroscopy: LIBS, Raman, fluorescence and passive VISIR measurements with context imaging. Curiosity's CheMin shows XRD/XRF and internal standards; SAM shows sample preparation, pyrolysis, GC-MS, TLS and contamination controls. These suites demonstrate why chemical interpretation benefits from multiple independent measurement channels.

### 23.2 Europa Clipper

Europa Clipper includes instruments with complementary observation roles. MASPEX analyzes neutral gases in Europa's faint atmosphere and possible plume material; SUDA analyzes dust grains; Europa-UVS observes ultraviolet emissions and absorptions; E-THEMIS maps thermal properties; radar probes ice structure. No one instrument directly samples all ocean chemistry. Surface radiation processing, plume sampling biases and ocean-surface exchange must be included in interpretation.

### 23.3 Dragonfly at Titan

Dragonfly's DraMS is designed to analyze surface materials and compounds of prebiotic interest, with sample acquisition and processing by DrACO and chemical analysis by mass spectrometry. The architecture includes laser desorption and gas-chromatographic analysis pathways. Titan's cold surface and high-molecular-weight organic chemistry make sample thermal history and pyrolysis products essential to interpretation.

### 23.4 Orbital and telescopic observations

Remote sensing of planets and exoplanets requires line-of-sight integration, radiative transfer, spectral convolution, stellar/solar reference calibration, telluric or foreground correction and retrieval. A disk-integrated spectrum can combine multiple climates, clouds, surfaces and atmospheric regions. Do not interpret it as a point measurement.

## 24. Planetary environment-specific measurement challenges

### Mars
Dust, oxidants, perchlorates, low pressure, thermal cycling and radiation affect sample chemistry and instrument operation. Distinguish native organics from pyrolysis and reagent products. LIBS plasma behavior must reflect low-pressure CO2 atmosphere.

### Titan
Cryogenic sample lines, methane-nitrogen atmosphere, hydrocarbon aerosols, low temperatures and high-molecular-weight organics challenge transfer, separation and mass analysis. Heating a sample can produce compounds absent in the unheated sample.

### Venus
High temperature, pressure, sulfuric-acid aerosols and strong atmospheric absorption affect optical windows, sensor materials and sample survival. Cloud droplet composition retrieval requires coupled aerosol/gas radiative transfer.

### Europa and Enceladus
Radiation-altered surface chemistry, salt/ice mixtures, vacuum exposure, plume fractionation and sampling geometry can decouple surface material from ocean composition. Plume spectra are indirect constraints, not direct ocean sampling.

### Io
High-temperature sulfur and silicate chemistry, plasma interactions, volcanic gases and rapidly changing surfaces require specialized spectral libraries and instrument thermal protection.

### Mercury and airless bodies
Solar illumination, thermal extremes, space weathering, impact gardening and vacuum alter reflectance and surface chemistry. Neutron/gamma-ray measurements average over large volumes and require transport modeling.

### Exoplanets
No sample handling is possible. Retrievals infer atmospheric properties from remote spectra, often with degeneracies among clouds, temperature, abundance and geometry. Priors and model discrepancy are critical.

## 25. Observation data contracts

These are proposed contracts, not current Seedrift runtime types.

### 25.1 InstrumentDefinition
- instrument_id, instrument_family, model_version.
- source, analyzer, detector and optical configuration.
- spectral range, resolution, sampling grid.
- field of view, footprint and geometry.
- operating temperature, pressure and power state.
- calibration profile and validity domain.

### 25.2 TargetSample
- target_id, location, acquisition time.
- composition reference and phase fractions.
- temperature, pressure, density and grain-size distribution.
- surface roughness, porosity and optical properties.
- sample history, handling and contamination metadata.
- spatial heterogeneity and uncertainty.

### 25.3 ObservationConfiguration
- instrument_id and target_id.
- measurement mode and acquisition sequence.
- illumination or excitation settings.
- integration time, pulse energy and repetition count.
- viewing geometry, distance and path length.
- detector gain, temperature and sampling mode.
- environmental conditions and calibration references.

### 25.4 RawObservation
- observation_id, instrument_id, configuration_id.
- raw counts, voltages, event list or pixel array.
- wavelength, wavenumber, m/z or energy axis.
- timestamps, integration windows and exposure metadata.
- detector state, saturation flags and quality flags.
- telemetry compression and packet provenance.

### 25.5 CalibrationRecord
- calibration_id, instrument_id, calibration_type.
- standard/reference identity and certificate.
- calibration date and environmental conditions.
- fitted parameters, residuals and covariance.
- validity domain and uncertainty.
- software and firmware versions.

### 25.6 RetrievalResult
- retrieval_id, source observation IDs.
- forward model and library versions.
- candidate species, phases and abundances.
- posterior or confidence intervals.
- detection limits, upper limits and ambiguity flags.
- goodness-of-fit and residual spectra.
- calibration, model and prior assumptions.
- provenance and analyst decision.

### 25.7 ContaminationRecord
- sample and instrument path identifiers.
- witness plate, blank and cleaning records.
- spacecraft material background.
- reagent lot and procedural history.
- estimated contaminant inventory and uncertainty.
- carryover and memory-effect assessment.

## 26. Proposed Seedrift architecture

The following are proposed logical services, not existing runtime components.

1. ObservationStateRegistry — canonical latent state and observation references.
2. InstrumentRegistry — instrument definitions and versions.
3. ObservationSequencePlanner — deterministic acquisition scheduling.
4. OpticalSourceModel — laser, lamp, solar and thermal source models.
5. RamanForwardModel — Raman shift, cross-section and scattering.
6. LIBSPlasmaModel — laser ablation and transient plasma emission.
7. FluorescenceForwardModel — photoluminescence and lifetime signals.
8. InfraredSurfaceModel — reflectance and thermal emission.
9. AtmosphericRadiativeTransferModel — gas, aerosol and cloud transmission.
10. UVVisibleAbsorptionModel — molecular absorption and scattering.
11. XRayDiffractionModel — crystalline diffraction patterns.
12. XRayFluorescenceModel — elemental fluorescence response.
13. MassSpectrometryModel — ionization, m/z and detector response.
14. IonFragmentationNetwork — ionization-specific fragmentation pathways.
15. GasChromatographyModel — retention, separation and co-elution.
16. EvolvedGasAnalysisModel — thermal release and secondary products.
17. TunableLaserModel — line absorption and isotope signatures.
18. NeutronTransportObservationModel — neutron energy response.
19. GammaRayObservationModel — elemental gamma-ray response.
20. ElectrochemicalSensorModel — electrode and sensor response.
21. SampleAcquisitionModel — drill, scoop, filter and transfer.
22. SamplePreparationModel — sieving, crushing, heating, extraction and derivatization.
23. ContaminationBudgetService — spacecraft, reagent and carryover inventory.
24. CalibrationRegistry — reference standards and calibration lineage.
25. DetectorNoiseModel — random and correlated detector effects.
26. InstrumentTransferFunction — throughput, line-spread and response.
27. SpectralProcessingPipeline — versioned corrections and preprocessing.
28. SpectralLibraryRegistry — reference spectra and metadata.
29. SpectralUnmixingService — mixture decomposition.
30. ChemicalRetrievalService — composition inference and uncertainty.
31. ObservationUncertaintyService — covariance and model discrepancy.
32. CrossInstrumentFusionService — combine independent constraints.
33. DetectionLimitService — detection probability and upper limits.
34. InstrumentHealthMonitor — drift, degradation and saturation.
35. ObservationProvenanceService — immutable measurement lineage.
36. ObservationReplayService — deterministic reproduction of raw signals.
37. MissionOperationsScheduler — power, thermal, sample and time constraints.
38. ObservationDataCompressor — bounded telemetry and loss-aware compression.
39. DomainShiftMonitor — transferability of libraries and calibration.
40. ReferenceCaseLibrary — curated synthetic and laboratory validation cases.

## 27. Numerical and computational design

The observation layer should use multiple fidelity levels:
- Analytic approximations for simple absorption, emission and detector response.
- Precomputed spectral libraries and response functions for common materials.
- Reduced radiative-transfer models for routine planetary simulation.
- Detailed line-by-line or Monte Carlo radiative transfer for selected research cases.
- Molecular and plasma simulations for specialized calibration datasets.
- Bayesian retrieval and uncertainty analysis offline or on demand.

Avoid computing high-resolution spectra for every particle or every frame. Cache reusable material spectra, instrument response and environmental transfer functions with keys that include temperature, pressure, phase, wavelength grid, composition and model version.

A reduced model must be benchmarked against a higher-fidelity reference over a documented domain. Interpolation outside that domain should trigger an explicit warning and uncertainty increase.

## 28. Data volume, scheduling and mission operations

Instrument operations compete for energy, thermal stability, time, memory, bandwidth, sample availability and mechanism lifetime. A physically meaningful instrument can still be operationally unavailable.

Track:
- Warm-up and cool-down time.
- Detector and source operating temperature.
- Laser energy and lifetime.
- Sample cup or cell capacity.
- Consumables and reagent inventory.
- Calibration opportunities.
- Data volume and compression.
- Sample acquisition time and mechanical risk.
- Radiation exposure and detector degradation.
- Pointing and illumination constraints.
- Duty cycle and thermal recovery.

Scheduling should maximize scientific value subject to power, thermal, storage and risk constraints. A calibration measurement can be more valuable than another science exposure if drift is suspected.

## 29. Uncertainty, Bayesian inference and evidence grading

Separate uncertainty sources:
- Target heterogeneity.
- Thermodynamic and optical constants.
- Sample preparation and contamination.
- Instrument calibration.
- Detector noise.
- Forward-model discrepancy.
- Retrieval algorithm and prior.
- Spectral library coverage.
- Domain shift.

Report posterior distributions or confidence intervals where appropriate. Avoid one abundance number without uncertainty. Keep a clear distinction between:
- Detected feature.
- Candidate species.
- Probable identification.
- Quantified abundance.
- Unique identification.
- Biological interpretation.

A biosignature interpretation requires independent lines of evidence, contextual geology, contamination control and abiotic alternatives. A spectral feature is not itself proof of life.

## 30. Validation strategy for future implementation

No tests or validation were run for this research document. Future validation should include:
1. Synthetic pure-species spectra against analytic references.
2. Known mineral standards and mixtures.
3. Dark-mineral absorption and nonlinear Raman attenuation.
4. LIBS plasma cases at multiple atmospheric pressures and compositions.
5. Fluorescence background and time-gated Raman cases.
6. XRD phase mixtures with amorphous fractions and preferred orientation.
7. Mass spectral fragmentation and isobar overlap cases.
8. GC co-elution and retention-time drift cases.
9. Pyrolysis blanks and reagent reaction cases.
10. Detector dark, gain, nonlinearity and saturation cases.
11. Calibration drift and standard uncertainty propagation.
12. Exoplanet retrieval model intercomparison.
13. Multi-instrument fusion with correlated errors.
14. Contamination false-positive challenge cases.
15. Deterministic observation replay.
16. Compute, memory and data-volume budget tests.

Each case should define a ground-truth target, instrument configuration, raw signal reference, retrieval result and acceptable error envelope.

## 31. Safeguards

1. Never equate latent chemistry with observed measurement.
2. Never report a species solely because a simulated state contains it; model whether the instrument can detect it.
3. Preserve raw counts or minimally processed measurements.
4. Keep every processing stage versioned.
5. Record instrument configuration for every observation.
6. Record calibration state and validity domain.
7. Distinguish spectral resolution from wavelength accuracy.
8. Distinguish sensitivity from specificity and identifiability.
9. Model line-spread functions and detector response.
10. Include shot noise and relevant correlated noise.
11. Include dark current and readout noise where applicable.
12. Detect saturation, dead time and nonlinearity.
13. Track cosmic-ray and radiation-induced artifacts.
14. Track optical stray light and internal reflections.
15. Model thermal drift and wavelength-axis drift.
16. Never assume a linear mixture model where multiple scattering or absorption invalidates it.
17. Never assume Raman intensity is linearly proportional to abundance in all matrices.
18. Model fluorescence interference and background uncertainty.
19. Model LIBS plasma dependence on atmosphere and target matrix.
20. Distinguish elemental LIBS output from molecular identification.
21. Include sample temperature and pressure in spectral libraries.
22. Include grain size and morphology in surface spectral models.
23. Do not apply terrestrial calibration to alien environments without transfer validation.
24. Record mass spectrometer ionization method.
25. Record mass analyzer resolution and transmission.
26. Do not treat one m/z peak as a unique molecule without corroboration.
27. Include fragmentation and isobar ambiguity.
28. Include chromatographic retention and co-elution.
29. Distinguish evolved gas from original free volatile.
30. Record pyrolysis temperature and time history.
31. Include derivatization reagent blanks and internal standards.
32. Track sample-cell carryover and instrument memory effects.
33. Maintain witness plates and contamination budgets for trace-organic missions.
34. Do not treat a non-detection as proof of absence.
35. Report detection limits under actual observation conditions.
36. Include upper limits and false-positive risk.
37. Keep instrument response and chemical retrieval separate.
38. Keep spectral library provenance and licenses.
39. Flag domain shift in machine-learning classifiers.
40. Do not treat classifier confidence as calibrated probability without validation.
41. Preserve alternate species and phase hypotheses.
42. Propagate correlated calibration uncertainty.
43. Distinguish systematic from random errors.
44. Include line-of-sight integration for atmospheric and exoplanet observations.
45. Do not interpret disk-integrated spectra as local measurements.
46. Include aerosol/cloud scattering and absorption where relevant.
47. Couple thermal emission to temperature and emissivity.
48. Couple diffraction to crystallinity and sample preparation.
49. Couple neutron/gamma observations to spatial averaging and particle transport.
50. Distinguish electrode response from universal chemical potential.
51. Include cross-sensitivity and fouling in electrochemical sensors.
52. Preserve sample acquisition and transfer history.
53. Track reagent lot, sample mass and preparation.
54. Do not infer life from one spectral feature or one isotope ratio.
55. Require independent evidence and abiotic alternatives for biosignature claims.
56. Keep observation inference from silently mutating the simulated physical state.
57. Version calibration, firmware, forward model and retrieval software.
58. Make replay deterministic from raw data and recorded configuration.
59. Bound compute, memory, storage and acquisition budgets.
60. Keep high-fidelity offline outputs distinct from runtime approximations.
61. Report failed retrievals and invalid calibration explicitly.
62. Do not fabricate instrument data when a model is outside its validity domain.

## 32. Integrated scenario suite

These are proposed future reference cases, not completed tests.

1. Pure quartz Raman spectrum with wavelength calibration and detector noise.
2. Mixed quartz and dark oxide Raman spectrum with absorption attenuation.
3. Fluorescent organic-bearing mineral with alternate excitation wavelengths.
4. Time-resolved fluorescence separating prompt Raman and delayed background.
5. LIBS basalt target under Earth-like air.
6. Same basalt target under low-pressure CO2 atmosphere.
7. LIBS shot-to-shot variability over rough heterogeneous regolith.
8. Raman-LIBS cross-check for a mixed silicate and sulfate target.
9. Hydrated mineral IR spectrum across temperature and phase transitions.
10. Granular thermal IR mixture with temperature gradients.
11. Atmospheric CO2 and methane absorption with pressure broadening.
12. Titan atmospheric spectrum with overlapping hydrocarbon bands and haze.
13. Exoplanet transmission spectrum with cloud-abundance degeneracy.
14. XRD crystalline mixture with an amorphous component.
15. XRF elemental spectrum with line overlap and matrix absorption.
16. Mass spectrum with isobaric species and fragmentation ambiguity.
17. GC-MS co-elution with retention-time drift.
18. Pyrolysis of hydrated perchlorate-bearing sample with secondary products.
19. Derivatization reagent blank that produces a false organic candidate.
20. Sample carryover after a high-organic sample.
21. Tunable laser isotope ratio with pressure and temperature correction.
22. Neutron hydrogen abundance retrieval with variable regolith composition.
23. Gamma-ray elemental mapping with cosmic-ray background.
24. Electrochemical ion sensor with drift and cross-sensitivity.
25. Instrument wavelength calibration drift across thermal cycling.
26. Detector persistence after a bright exposure.
27. Cosmic-ray hit rejection in a weak spectral line.
28. Calibration transfer from Earth analog to Mars-like atmosphere.
29. Spectral library domain shift across grain size and hydration.
30. Two distinct compositions producing nearly identical low-resolution spectra.
31. Multi-instrument fusion resolving ambiguity while preserving covariance.
32. Bayesian retrieval reporting an upper limit rather than a false detection.
33. Sample contamination budget exceeding the target trace-organic threshold.
34. Calibration measurement selected over science measurement due drift.
35. Data compression preserving narrow diagnostic lines.
36. Deterministic replay of a full acquisition and retrieval chain.

## 33. Runtime fidelity tiers

**Tier 0 — observation metadata and basic sampling**
- Instrument state, acquisition geometry, calibration identifiers and simple noise.
- No full spectral forward model.
- Suitable for broad simulation and mission gameplay.

**Tier 1 — precomputed response libraries**
- Material spectra, sensor response curves, simple environmental corrections and detection limits.
- Interpolation within validated domains.
- Explicit noise and uncertainty.

**Tier 2 — bounded instrument simulation**
- Selected Raman, IR, LIBS or sensor forward models with limited spectral grids.
- Instrument convolution, detector noise and calibration drift.
- Bounded runtime and sample counts.

**Tier 3 — specialist retrieval**
- Multiphase radiative transfer, mass spectral fragmentation, XRD pattern fitting and Bayesian inference.
- Selected regions or offline analysis.
- Full provenance and residual diagnostics.

**Tier 4 — laboratory/research reference**
- High-resolution spectroscopy, plasma modeling, molecular simulation, detailed radiative transfer, instrument digital twins and calibration experiments.
- Used to generate and validate reduced libraries, not routine interactive runtime.

## 34. Dependency order

1. Define observation versus latent-state schemas.
2. Establish instrument registry, units and acquisition metadata.
3. Define calibration and provenance records.
4. Implement detector noise and instrument transfer function.
5. Build a simple Raman and IR forward-model prototype.
6. Add spectral library metadata and domain validity.
7. Add mixture optics and fluorescence.
8. Add LIBS plasma response for selected planetary atmospheres.
9. Add XRD/XRF response and sample preparation.
10. Add mass spectrometry, fragmentation and chromatography.
11. Add evolved-gas and derivatization process models.
12. Add UV-visible and atmospheric radiative transfer.
13. Add neutron/gamma and electrochemical sensor models.
14. Add retrieval and uncertainty estimation.
15. Add cross-instrument fusion.
16. Add contamination and mission operations constraints.
17. Validate reduced models against laboratory/mission reference cases.
18. Integrate with Seedrift's chemistry, atmosphere, geology, hydrology and planetary observability systems.

## 35. Current Seedrift status and integration boundary

Seedrift currently has a simplified regional atmosphere model with gas composition, regional wind, selected transport and reaction approximations, clouds, precipitation coupling and local emitters. The project also has planetary geological and environmental simulation concepts and research documents on remote sensing and observability.

However, the current runtime does not implement a general molecular spectroscopy engine, LIBS plasma model, Raman scattering model, XRD/XRF simulator, mass spectrometer, gas chromatograph, detector calibration pipeline, sample contamination model or Bayesian spectral retrieval system. The services and contracts in this document are proposals. Do not represent them as shipped functionality.

Integration should be one-way by default: simulated physical state generates synthetic observations; retrieval produces a separate inferred state. If a future data-assimilation feature updates the simulation from observations, it must be an explicit, provenance-tracked transaction rather than a hidden side effect.

## 36. Final recommendations

Build the observation system as a physics-grounded forward model and an uncertainty-aware inverse model. Prioritize:
1. A clear separation between latent chemistry, physical signal, instrument response, raw observation and inferred result.
2. Calibration, contamination control and provenance from the beginning.
3. Complementary instrument families rather than one generic "spectrometer."
4. Realistic mixture, grain-size, temperature, pressure and environmental effects.
5. Instrument-specific detection limits, false-positive risk and non-detection semantics.
6. Versioned spectral libraries and calibration domains.
7. Uncertainty-aware retrieval with alternative hypotheses.
8. Tiered fidelity so expensive models are used selectively and validated reductions support runtime.
9. Explicit mission operations constraints and data-volume budgets.
10. A strict boundary between current Seedrift runtime and proposed research architecture.

The most important lesson is that **the instrument is part of the science**. A chemical prediction becomes a defensible observation only after modeling the measurement chain and its limitations.

## References

1. Hazra, M., Corpino, R., & Ricci, P. C. (2026). Windows into Planetary Science: A Review of Advances in Raman Spectroscopy, Laser-Induced Breakdown Spectroscopy, and Photoluminescence Spectroscopy for Remote Sensing Applications. *ACS Applied Optical Materials*, 4(6), 1560–1592. DOI: 10.1021/acsaom.6c00053. https://doi.org/10.1021/acsaom.6c00053
2. NASA Planetary Data System. Mars 2020 Perseverance Rover Spectrometer and Micro-Imager Suite (SuperCam) instrument context. https://pds.nasa.gov/ds-view/pds/viewContext.jsp?identifier=urn%3Anasa%3Apds%3Acontext%3Ainstrument%3Amars2020.supercam&version=1.0
3. Saeidfirozeh, H., et al. (2024). Laser-induced breakdown spectroscopy in space applications: Review and prospects. *TrAC Trends in Analytical Chemistry*, 181, 117991. DOI: 10.1016/j.trac.2024.117991. https://doi.org/10.1016/j.trac.2024.117991
4. Lifetime, size and emission of laser-induced plasmas for in-situ laser-induced breakdown spectroscopy on Earth, Mars and Moon (2025). *Icarus*, 427, 116376. DOI: 10.1016/j.icarus.2024.116376. https://doi.org/10.1016/j.icarus.2024.116376
5. Mathematical Framework for the Effects of Sample Absorption on Raman Intensity for Quantification and Detection Thresholds of Minerals in Two-Component Geological Mixtures (2026). *Analytical Chemistry*, 98(39), 28767–28783. DOI: 10.1021/acs.analchem.6c02428. https://doi.org/10.1021/acs.analchem.6c02428
6. National Institute of Standards and Technology. Relative Intensity Correction Standards for Fluorescence and Raman Spectroscopy. https://www.nist.gov/programs-projects/relative-intensity-correction-standards-fluorescence-and-raman-spectroscopy
7. NASA. What is the Chemistry and Mineralogy Instrument? (CheMin). https://www.nasa.gov/missions/mars-science-laboratory/curiosity-rover/what-is-the-chemistry-and-mineralogy-instrument/
8. NASA Mars Exploration. CheMin for Scientists. https://prod.mars.jpllab.net/msl/spacecraft/instruments/chemin/for-scientists/
9. NASA Mars Exploration. SAM for Scientists. https://production.mars.jpllab.net/msl/spacecraft/instruments/sam/for-scientists/
10. Freissinet, C., et al. (2015). The Sample Analysis at Mars Investigation and Instrument Suite. *Space Science Reviews*. https://link.springer.com/article/10.1007/s11214-012-9879-z
11. Analytical Chemistry Throughout This Solar System (2022). *Annual Review of Analytical Chemistry*. DOI: 10.1146/annurev-anchem-061020-125416. https://doi.org/10.1146/annurev-anchem-061020-125416
12. A review of the development of miniature mass spectrometry for planetary exploration (2025). *Green Analytical Chemistry*, 13, 100258. DOI: 10.1016/j.greeac.2025.100258. https://doi.org/10.1016/j.greeac.2025.100258
13. NASA Goddard Space Flight Center. Dragonfly Mass Spectrometer (DraMS). https://science.gsfc.nasa.gov/earth/projects/459/
14. NASA. Dragonfly Spacecraft and Instruments. https://science.nasa.gov/mission/dragonfly/spacecraft-and-instruments/
15. NASA. Europa Clipper Spacecraft Instruments. https://science.nasa.gov/mission/europa-clipper/spacecraft-instruments/
16. NASA Planetary Data System. MESSENGER Gamma Ray Spectrometer instrument context. https://pds.nasa.gov/ds-view/pds/viewContext.jsp?identifier=urn%3Anasa%3Apds%3Acontext%3Ainstrument%3Agrs.mess&version=1.1
17. NASA Planetary Data System. MESSENGER Neutron Spectrometer instrument context. https://pds.nasa.gov/ds-view/pds/viewContext.jsp?identifier=urn%3Anasa%3Apds%3Acontext%3Ainstrument%3Ans.mess
18. Pilorget, C., Ye, C., & Edwards, C. S. (2026). A Monte-Carlo radiative transfer model to simulate thermal infrared emission spectra from planetary surfaces: Mineralogical mixtures and thermal gradients. *Icarus*, 448, 116936. DOI: 10.1016/j.icarus.2026.116936. https://doi.org/10.1016/j.icarus.2026.116936
19. Barstow, J. K., & Welbanks, L. (2026). Computational challenges in exoplanet atmospheric retrieval. *Living Reviews in Computational Astrophysics*, 12, 6. DOI: 10.1007/s41115-026-00031-9. https://doi.org/10.1007/s41115-026-00031-9
20. Forward modelling low-spectral-resolution Cassini/CIRS observations of Titan (2024). *Icarus*. https://pubmed.ncbi.nlm.nih.gov/40510755/
21. Waldmann, I. P. (2025). The effect of spectroscopic binning on atmospheric retrievals. *Monthly Notices of the Royal Astronomical Society*, 536(3), 2618–2644. DOI: 10.1093/mnras/stae2731. https://doi.org/10.1093/mnras/stae2731
22. NASA. Mass Spectrometer Assembly: Europa Clipper MASPEX calibration. https://science.nasa.gov/missions/europa-clipper/europa-clipper-resources/mass-spectrometer-assembly/
23. NASA Planetary Data System. Curiosity CheMin instrument context. https://arcnav.psi.edu/urn%3Anasa%3Apds%3Acontext%3Ainstrument%3Achemin.msl

---
**Status:** Research and architecture proposal only. No runtime implementation, tests, audits, benchmarks, or scientific validation are claimed.
