# Planetary Ambient-Noise Interferometry, Passive Seismic Imaging, Data Assimilation and Subsurface Model Updating Research

**Date:** 2026-12-02  
**Project:** Seedrift  
**Status:** Research and architecture guidance; no runtime implementation  
**Scope:** Passive seismic observation, ambient wavefields, interferometry, array processing, planetary subsurface inference, sequential model updating and uncertainty-aware archives.

---

## Executive synthesis

Passive seismic imaging uses naturally occurring wavefields rather than a deliberately controlled source. The ambient field may include ocean-generated microseisms, atmospheric pressure and wind coupling, thermal cracking, tides, moonquakes, marsquakes, meteorite impacts, cryoseismic events, volcanic activity, machinery, rover motion and local granular or structural noise. These sources differ in spectrum, directionality, intermittency, repeatability and coupling. They must not be treated as interchangeable white noise.

The central opportunity is that cross-correlations between stations can recover parts of the propagation response between them under suitable wavefield conditions. In ambient-noise surface-wave tomography, the cross-correlation is interpreted as an empirical Green's function (EGF), approximately equivalent to the response at one station to a virtual source at the other. Dense arrays and long observation windows can therefore provide useful path coverage even where earthquakes are sparse. A 2024 open review details the theory, processing chain and multimode surface-wave inversion path from reference 1-D models through phase-velocity maps to 3-D S-wave models [1].

The central caution is equally important: the EGF interpretation is conditional. It depends on source distribution, station geometry, wavefield diffuseness, temporal stability, component orientation, instrument response, attenuation, scattering and processing. A 2024 study demonstrates that assuming a uniform ambient-noise source distribution when it is not uniform can increase subsurface model misfit [2]. Surface-wave phase may be robust under conditions where amplitude and attenuation are not. A 2025 study develops explicit diffuseness screening and multimode treatment to improve attenuation estimates [3]. Thus a passive observation archive must retain source-direction and wavefield-quality diagnostics rather than presenting every correlation as a calibrated virtual earthquake.

Planetary application is especially compelling but not a simple transfer of terrestrial methods. On Earth, ocean swell and nonlinear wave interactions provide persistent microseismic illumination. On the Moon, recurring thermal moonquakes are a prominent ambient source, but a 2026 numerical study of lunar lava-tube imaging finds that resolving structures deeper than roughly 10 m would require frequencies below 1 Hz, lower than the typical range of the dominant thermal moonquake signals. The authors conclude that multiple passive methods and complementary geophysics are likely required [4]. This is a powerful design constraint: natural illumination determines what can be resolved, irrespective of how sophisticated the inversion is.

For Seedrift, passive seismology should be a distinct observation-and-inference system that consumes a common planetary wavefield, station response, geology and environmental context. It should not own tectonics, impacts, cryosphere state or instrument health. Those systems create causes and physical state; a sensor/observation layer measures them; inference updates a probabilistic subsurface model without rewriting the authoritative geology. The model must preserve multiple plausible interpretations, resolution limits, data provenance and uncertainty.

## 1. Research questions and boundaries

The domain addresses:
- What naturally excites seismic waves on each planetary body?
- Which wavefield components can be reconstructed by autocorrelation, cross-correlation, beamforming, array methods or coda interferometry?
- What array geometry and observation duration are needed for a target depth and wavelength?
- How do directional or changing sources bias empirical Green's functions?
- Which properties are identifiable: layer thickness, shear velocity, interface geometry, attenuation, anisotropy, fractures, voids or fluid state?
- How should new waveforms update an existing subsurface model while retaining uncertainty and geological history?
- How should passive and active surveys, radar, gravity, magnetics, thermal observations and surface geology constrain one another without double-counting evidence?

This is not a proposal to simulate every seismic waveform at full elastic finite-element resolution. The target is a hierarchy: physically meaningful source and propagation models, bounded synthetic observation, reduced-order processing and explicit uncertainty. High-resolution inversion is an offline or mission-level operation, not a per-frame gameplay task.

## 2. Ambient seismic wavefield: source taxonomy

An ambient wavefield is the sum of many sources after propagation through the local and global medium. Relevant source classes include:

1. **Ocean microseisms and seismic hum.** Ocean waves excite the solid Earth through pressure loading and nonlinear interactions. The 2024 review distinguishes seismic hum, primary microseisms and secondary microseisms by approximate frequency bands and excitation processes [1]. Their strength depends on ocean state, bathymetry, coastlines, storm tracks and season.
2. **Atmospheric coupling.** Wind, pressure fluctuations, infrasound and atmospheric gravity waves can load the surface, excite structures and contaminate very sensitive instruments. The seismic-noise research document already established that atmospheric and platform interference must be modeled as separate pathways.
3. **Thermal cracking and thermal moonquakes.** Repeated day-night thermal stress produces shallow, recurring lunar events. Their recurrence may create a temporally structured source population rather than a stationary random field.
4. **Tectonic and volcanic seismicity.** Earthquakes, fault slip, volcanic tremor, dike motion, fluid movement and resonance provide intermittent natural illumination.
5. **Impacts.** Micrometeorites and larger impacts create impulsive seismic signals. Their source location, energy and coupling are uncertain; event cataloguing must remain distinct from continuous ambient noise.
6. **Cryoseismic activity.** Ice cracking, tidal flexure, basal slip, glacier motion, thermal contraction and ocean-ice coupling can produce events and persistent noise.
7. **Hydrologic and granular activity.** Rockfall, avalanches, sediment transport, fluid flow, bubble collapse, pore-pressure changes and regolith rearrangement can create local seismic signals.
8. **Biological and anthropogenic sources.** On an inhabited or biologically active world, footsteps, burrowing, vocalization-induced substrate vibration, machinery and vehicles may be meaningful sources or contaminants. Seedrift can represent these as contextual source classes rather than pretending the ambient field is geologically pure.
9. **Instrument and platform noise.** Sensor self-noise, lander resonance, cable motion, thermal drift and local coupling are not ground sources, even when they appear in recorded traces.

Each source should carry a location or spatial distribution, time process, spectral signature, polarization, directional radiation, amplitude distribution, coupling path, uncertainty and causal owner. Do not collapse them into one scalar noise amplitude.

## 3. Wavefield representation and station observations

At a station, the recorded signal is not ground displacement alone. A simplified observation model is:

`d_i(t)=R_i(t)*u(x_i,t)+n_{env,i}(t)+n_{inst,i}(t)`

where `u` is the physical ground-motion vector, `R_i` is the station/instrument response including orientation and coupling, `n_env` is environmental or platform interference, `n_inst` is instrument self-noise and `*` denotes convolution. A more complete model includes clock error, sampling, digitization, clipping, gaps, telemetry and coordinate uncertainty.

Store raw or minimally processed time series with:
- Station identity, global/body-fixed/local coordinates and orientation.
- Sensor type, axes, transfer function, gain, response epochs and calibration.
- Sampling rate, clock source, timing uncertainty and data gaps.
- Coupling and installation metadata.
- Environmental context: pressure, wind, temperature, tilt, local activity, ocean state, tidal phase or platform state where applicable.
- Quality flags, saturation/clipping, transient contamination and health metrics.
- Processing recipe and version for every derived product.

The station observation is a measurement, not a direct truth query of the subsurface.

## 4. Spectral characterization and preprocessing

The power spectral density (PSD) describes signal power by frequency; amplitude spectral density is its square root. Use windows with explicit tapering and overlap, robust spectral estimators and frequency-dependent quality metrics. Separate long-period drift, narrow-band resonance, transient bursts and broadband stochastic energy.

Preprocessing choices have consequences:
- Detrending and demeaning reduce low-frequency offsets but can remove real long-period content.
- Instrument response removal requires valid response metadata and stable calibration.
- Band-pass filtering defines the target depth/wavelength range; it cannot create missing low-frequency illumination.
- One-bit normalization, running-absolute-mean normalization and spectral whitening reduce domination by transient or narrow-band sources but distort amplitudes and may alter phase statistics.
- Time-window rejection should be based on declared quality criteria and preserve rejection provenance.
- Component rotation must use known station orientation; unknown orientation should be estimated with uncertainty or flagged.
- Resampling must preserve anti-alias filtering and timing metadata.

Maintain both amplitude-preserving and normalized processing branches. The first is necessary for physically meaningful amplitudes and attenuation when the wavefield supports it; the second may improve phase retrieval under highly variable source amplitudes. Neither is universally superior.

## 5. Seismic interferometry and empirical Green's functions

For two station signals `u_A(t)` and `u_B(t)`, a cross-correlation can be written as:

`C_AB(tau)=integral u_A(t) u_B(t+tau) dt`

In a sufficiently well-sampled and suitably diffuse wavefield, the correlation approximates a symmetrized Green's function between the stations. The positive and negative lag branches can represent opposite propagation directions. This creates a virtual-source interpretation, not a physical source that actually occurred.

The approximation depends on assumptions including source distribution, station geometry, reciprocity, time invariance over the stack, adequate illumination and correct instrument treatment. Real planetary wavefields can violate these assumptions. A dominant storm sector, a single impact direction or recurring thermal events may create strongly asymmetric illumination. Correlation asymmetry and azimuthal diagnostics are therefore data-quality signals, not cosmetic imperfections.

Use a staged EGF quality record:
- Raw correlation and normalization branch.
- Positive/negative lag signal-to-noise ratio.
- Causal/acausal symmetry measure.
- Frequency-dependent coherence.
- Source-direction coverage estimate.
- Diffuseness or equipartition diagnostic.
- Stability across time windows.
- Station-pair geometry and effective aperture.
- Uncertainty in travel time, phase velocity and amplitude.

Do not label a correlation an EGF if the quality gates fail. It may remain useful as a directional cross-correlation or a source-specific observation.

## 6. Source distribution and non-diffuse wavefields

The assumption of uniformly distributed noise sources is often violated. A 2024 Geophysical Journal International study modeled the effect of nonuniform ambient source distributions and found that treating a directional source field as uniform increased the misfit of inferred subsurface models [2]. This is directly relevant to planets: storms may cluster, thermal cracking may follow the terminator, volcanic sources may be localized, and impactors arrive with preferred orbital geometry.

Represent source intensity as a time-varying angular and spatial distribution, not just a global amplitude. When source locations are unknown, infer a family of plausible distributions and propagate them into EGF and model uncertainty. Possible diagnostics include:
- Beamforming and frequency-wavenumber analysis.
- Array azimuthal energy histograms.
- Correlation asymmetry.
- Seasonal and local-time dependence.
- Source coherence across environmental sensors.
- Robustness of inferred velocity to directional window selection.
- Synthetic recovery tests using candidate source distributions.

A model that only fits under an unrealistic uniform-source assumption should carry a model inadequacy warning.

## 7. Diffuse fields, equipartition and attenuation

Wavefield diffuseness matters especially for amplitude and attenuation estimation. In a diffuse field, energy is sufficiently randomized among directions and modes that statistical correlations can encode propagation properties. Real ambient noise may be dominated by a few source directions or modes.

A 2025 study on multimodal surface-wave attenuation proposes quantifying diffuseness and excluding non-diffuse segments before estimating attenuation; it also treats the observed coherency as a weighted contribution from multiple modes [3]. This reinforces a critical design rule: phase travel-time inference and amplitude/attenuation inference require separate quality gates.

Attenuation can arise from intrinsic anelastic loss, scattering, geometrical spreading, mode conversion and imperfect coupling. These mechanisms are difficult to separate. A lower observed amplitude is not automatically higher intrinsic attenuation. Seedrift should avoid turning raw amplitude decay into a material property without calibrated source statistics, station response and path geometry.

## 8. Array processing and spatial coherence

Arrays improve the ability to resolve wave direction, apparent velocity and spatial coherence. Methods include:
- Beamforming and frequency-wavenumber (f-k) analysis.
- Spatial autocorrelation (SPAC) and related microtremor methods.
- Multichannel analysis of surface waves (MASW) using passive wavefields.
- Cross-correlation interferometry between station pairs.
- Dense-array wavefield reconstruction and slowness scanning.
- Rotational seismology and translational/rotational joint measurements.
- Distributed acoustic sensing (DAS), where available, along cables or linear structures.

Array aperture controls the longest resolvable wavelength and therefore depth sensitivity; station spacing controls spatial aliasing and high-frequency limits. A sparse array may still be valuable if geometry and source illumination are favorable, but it cannot resolve arbitrary fine structure. Station count alone is not a measure of imaging quality.

For an idealized array, Nyquist-like spatial sampling considerations apply to the apparent wavelength, but real wavefields include multiple modes, scattered energy, anisotropy and irregular geometry. Design should be based on synthetic resolution tests, not a single rule of thumb.

## 9. Surface waves, dispersion and depth sensitivity

Rayleigh and Love waves are dispersive in layered media. Phase and group velocities vary with frequency because different wavelengths sample different depth ranges. Fundamental and higher modes carry different sensitivity kernels. Multimode measurements can improve depth resolution, but mode identification can be ambiguous when modes overlap or when the wavefield is not diffuse.

The 2024 multimode tomography review describes a common sequence: construct reference 1-D models, measure path phase velocities, invert 2-D phase-velocity maps, then derive 3-D S-wave velocity models from local 1-D inversions [1]. This is a useful modular pipeline for Seedrift. However, the model should retain path coverage, sensitivity kernels, mode identity and uncertainty rather than only storing the final voxel field.

Dispersion curves constrain elastic structure but do not uniquely determine lithology, porosity, saturation, temperature or composition. A low shear velocity may be caused by loose regolith, fractures, partial melt, high porosity, warm ice or fluids depending on the planetary context.

## 10. Body-wave retrieval, autocorrelation and coda methods

Ambient-noise processing is strongest for surface waves in many settings. Body-wave retrieval is harder because body-wave energy may be weaker, source geometry is restrictive and surface waves dominate. A 2024 study of regional arrays shows that recovered body-wave signals depend strongly on noise-source distribution [5].

Autocorrelation methods use a station's own signal to estimate reflection-like responses under specific assumptions about source distribution and wavefield illumination. They can potentially provide local vertical structure without a second station, but they are sensitive to free-surface effects, source depth, wavefield direction and instrument response. Do not treat every autocorrelation peak as a geological interface.

Coda-wave interferometry compares scattered wavefields across time. Small changes in travel time or waveform decorrelation can indicate changes in elastic properties, stress, temperature, saturation or damage. The method is valuable for monitoring, but it often detects relative changes more robustly than absolute structure. Changes in source distribution or instrument coupling can mimic medium changes and must be controlled.

## 11. Passive imaging of voids, lava tubes and shallow targets

Passive imaging may identify void-related contrasts through dispersion, scattering, resonance, H/V spectral ratios, rotational response and array coherence. The 2026 lunar lava-tube study evaluates interferometry, H/V, DAS and rotational measurements in 2-D numerical models. It finds sensitivity to voids and useful roof-thickness estimates, but total tube depth is harder to constrain; deeper-than-about-10-m resolution requires sub-1-Hz ambient energy, below the typical dominant thermal-moonquake band [4].

This result is a useful calibration case, not a universal guarantee. The study is numerical and based on modeled geometries. Real lava tubes have irregular roofs, rubble, partial collapse, fractures, regolith cover and uncertain elastic properties. A robust exploration system should combine seismic evidence with orbital imagery, thermal anomalies, gravity, radar, electrical properties and surface skylight morphology.

Other shallow targets include buried boulders, regolith thickness, lava flows, crater ejecta, faults, voids, ice lenses, permafrost, aquifers and sedimentary layers. The detectable property is often an impedance or velocity contrast, not a unique material identity.

## 12. Planet-specific ambient source and imaging regimes

### Earth-like ocean planets
Persistent microseisms and seismic hum provide broad illumination. Ocean depth, swell direction, bathymetry, coastlines, currents and storms create strong spatial and seasonal source variability. Ocean-bottom stations face pressure compliance, tilt and current noise; the prior observatory-noise research should supply those corrections. Coastal and seafloor arrays can combine oceanographic sensors with seismometers.

### Moon
Thermal moonquakes, shallow/deep moonquakes and impacts are important source populations. Thermal moonquakes recur with lunar thermal cycles and may be localized to instrument sites. The lack of ocean-generated microseisms means terrestrial ambient-noise assumptions cannot be copied. The 2026 lava-tube modeling study exposes a frequency-depth mismatch for deeper void imaging [4]. Passive methods should be paired with active sources, radar, gravity and thermal sensing.

### Mars
Atmospheric pressure and wind can couple into the ground and lander; marsquakes and impacts provide natural events. InSight demonstrated that a sparse station can return rich seismic observations, but source detection and interpretation are affected by lander resonances, wind/pressure and instrument installation. The previous Seedrift noise research already details these constraints. Ambient-noise analysis should include local time, season, atmospheric state, lander dynamics and instrument health.

### Venus
A dense atmosphere, high surface temperature and extreme weathering create distinct coupling and instrument survival challenges. Wind and atmospheric pressure may be strong sources and contaminants. Long-lived surface arrays may be difficult; short mission lifetimes and harsh thermal conditions limit stacking duration. Passive methods need robust high-temperature instruments and source discrimination.

### Titan
Dense atmosphere, low gravity, hydrocarbon seas and organic-rich surface materials create a coupled atmospheric, hydrologic and cryogenic source environment. Wind, precipitation, shoreline processes, tides and ice-shell cracking could contribute. The wave propagation model must distinguish porous organic sediments, water ice and possible liquid reservoirs; source statistics remain highly uncertain.

### Europa and Enceladus
Tidal flexure, ice-shell cracking, plume activity, basal slip and ocean-shell coupling may create recurring or episodic sources. A station could observe ice-shell modes, crack events and coupled ocean/solid response. Elastic anisotropy, fractures, brine inclusions and temperature-dependent rheology can dominate propagation. Ambient-source availability and instrument deployment are major unknowns, so the system should support scenario families rather than a single asserted noise spectrum.

### Small bodies and asteroids
Impacts, thermal fracturing, granular rearrangement and spacecraft contact dominate. Low gravity and unconsolidated regolith change wave propagation and coupling. A small array may have limited aperture; active/passive hybrid methods and direct mechanical contact experiments may be more realistic than classical regional tomography.

## 13. Joint observation with non-seismic methods

Passive seismic inference is non-unique. Integrate independent measurements where they constrain different physical properties:
- Ground-penetrating radar and orbital radar: dielectric interfaces, layering and potential void geometry.
- Gravity: density distribution, mass deficits, cavities, buried basins and crustal thickness.
- Magnetics: magnetic mineralogy, crustal structure, alteration and conductive regions.
- Electrical/magnetotelluric methods: conductivity, fluids, brines, melt and temperature-sensitive phases.
- Thermal inertia and heat flow: near-surface material and thermal state.
- Surface imagery and geomorphology: fractures, collapse pits, lava flows, fault scarps, ejecta and stratigraphy.
- Geochemistry and returned samples: compositional constraints and material priors.
- Active seismic surveys: known source signatures and improved depth/velocity constraints.

Fusion must occur through a shared probabilistic geological model. Do not add scores from unrelated sensors as if they were independent if they share a common source, calibration error or prior assumption.

## 14. Forward models and inverse problems

The forward problem predicts waveforms or derived observables from a subsurface model, source distribution, station geometry and instrument response. The inverse problem seeks model parameters that explain observations. For passive methods, source distribution is itself an unknown or nuisance parameter.

Model parameters may include:
- Layer thickness and interface geometry.
- P- and S-wave velocities.
- Density and elastic moduli.
- Intrinsic attenuation and scattering parameters.
- Anisotropy and fracture orientation.
- Porosity, saturation and effective stress proxies.
- Ice temperature, brine fraction and damage state.
- Void dimensions and roof thickness.
- Source distribution, spectral power and temporal variability.
- Station coupling and orientation uncertainty.

The inversion should compare predicted and observed travel times, dispersion, correlation waveforms, spectral ratios, coherence, attenuation and time-lapse changes. Different observables have different error distributions. Robust losses and explicit outlier models are preferable to treating every residual as Gaussian.

## 15. Bayesian inference and uncertainty

Bayesian inference combines prior geological knowledge with likelihoods from observations to form a posterior distribution. A 2026 Reviews of Geophysics review surveys gradient-free and gradient-informed approaches, surrogate forward models and differentiable Bayesian inversion for high-dimensional geophysical problems [6].

For Seedrift, the conceptual form is:

`p(m,s|d) proportional to p(d|m,s) p(m) p(s)`

where `m` is the subsurface model, `s` is the ambient source distribution and `d` is the observation set. Nuisance parameters should not be silently fixed if they materially affect the answer.

Approaches:
- Markov chain Monte Carlo for multimodal posterior exploration where compute permits.
- Ensemble methods for approximate uncertainty and sequential updates.
- Variational inference for scalable approximate posteriors.
- Laplace/local Gaussian approximations near a solution, with explicit local-validity caveats.
- Gradient-based inversion when the forward model is differentiable and the posterior geometry supports it.
- Surrogate models for expensive forward calculations, with surrogate error included in uncertainty.
- Hierarchical models for shared priors across stations, regions or planetary epochs.

The 2026 review emphasizes that high-dimensional inverse problems are computationally demanding and that geological priors, physical forward models and uncertainty quantification must be integrated [6]. Seedrift should represent a posterior or ensemble of plausible subsurface states, not a single best-fit texture map.

## 16. Sequential data assimilation and geological memory

A subsurface model evolves as new observations arrive, but not every change in a measurement implies that geology changed. Separate:
1. **Static or slowly evolving structure:** stratigraphy, crustal boundaries, large faults, persistent voids.
2. **Dynamic state:** stress, pore pressure, temperature, saturation, ice damage, magma/fluid movement.
3. **Observation nuisance state:** instrument response, coupling, source distribution, clocks and environmental interference.
4. **Knowledge state:** posterior uncertainty, alternative hypotheses, confidence and provenance.

Sequential Bayesian updating, ensemble Kalman filters, particle filters or variational updates may assimilate new measurements. Ensemble Kalman approaches are efficient for approximately Gaussian, near-linear updates but can underrepresent multimodal posteriors and nonlinear topology changes. Particle methods better represent multimodality but can be computationally expensive. The system should choose a method according to problem scale and uncertainty shape, not force every update through one filter.

A new survey should not overwrite a prior geological model wholesale. It should create a versioned posterior update with:
- Prior model identifier.
- Observation and calibration IDs.
- Likelihood and noise assumptions.
- Algorithm and hyperparameters.
- Posterior ensemble or summary.
- Resolution and sensitivity masks.
- Changed regions and unchanged regions.
- Rejected or contradictory evidence.
- Confidence and model adequacy diagnostics.

## 17. Time-lapse monitoring and change detection

Repeated passive observations can monitor velocity changes caused by stress, temperature, fluid saturation, damage, freezing/thawing, magma movement, compaction or tidal loading. Coda decorrelation and relative travel-time shifts can detect small changes even when absolute structure is poorly known.

However, source changes can mimic subsurface changes. For example, a seasonal storm may alter source azimuth and spectral content; a sensor may settle; a station may experience thermal drift. Change detection must first compare station health, source distribution, environmental context and processing stability. Use control station pairs or reference bands where appropriate.

Report:
- Relative velocity change with uncertainty.
- Frequency and path dependence.
- Spatial support and resolution.
- Candidate physical explanations.
- Competing source/instrument explanations.
- Persistence and reversibility.
- Whether the change is observed, inferred or merely hypothesized.

## 18. Resolution, identifiability and non-uniqueness

Resolution is not the same as visual smoothness or voxel size. It depends on wavelength, frequency band, array aperture, station spacing, source distribution, path coverage, noise, sensitivity kernels, model parameterization and prior assumptions.

Resolution tests should include:
- Synthetic checkerboard and targeted anomaly recovery.
- Point-spread or averaging-kernel estimates.
- Posterior covariance and parameter correlations.
- Competing geological model comparisons.
- Frequency-band and station-subset sensitivity.
- Source-distribution perturbations.
- Instrument-response perturbations.
- Blind synthetic recovery with withheld truths.

A model should mark regions with weak illumination or broad posterior uncertainty. Never paint unobserved deep structure with high-confidence detail because the renderer expects a complete volume.

## 19. Deterministic simulation and computational architecture

The game simulation should not run dense waveform correlations or MCMC every rendered frame. Use a multi-rate pipeline:
- Physical source generation at domain-specific event cadence.
- Wavefield propagation through a bounded local/regional model when a station or event requires it.
- Sensor sampling on fixed station clocks.
- Rolling spectral and correlation windows on scheduled background ticks.
- Inversion jobs only when sufficient new data or mission events justify them.
- Archive compaction and persistence at controlled checkpoints.

All randomness should derive from world seed, source identity, station identity, epoch and explicit algorithm version. Use stable ordering for station pairs and event windows. Avoid wall-clock randomness. Keep deterministic input snapshots so the same observation batch can be replayed.

Potential fidelity tiers:
- **Tier 0:** no waveform synthesis; event catalog and precomputed noise climatology.
- **Tier 1:** stochastic band-limited ambient source field and station PSD.
- **Tier 2:** local wave propagation using reduced travel-time/dispersion kernels.
- **Tier 3:** multi-station correlation and array processing for bounded regional windows.
- **Tier 4:** offline synthetic waveform inversion for selected mission/landmark investigations.

Tier selection should be explicit and saved with the observation and inference product.

## 20. Proposed Seedrift architecture

These are proposed contracts, not claims about existing runtime classes.

### AmbientSeismicSourceRegistry
Registers time-varying natural and anthropogenic sources with type, position, spectrum, directional distribution, event process, coupling, uncertainty and domain owner.

### PlanetaryAmbientWavefieldService
Combines source classes and planetary propagation context into a bounded wavefield approximation. It does not own tectonic or atmospheric state.

### SeismicStationObservationService
Samples ground motion through station response, orientation, coupling, environmental noise, instrument noise, clock error and data gaps.

### SeismicArrayProcessingService
Performs beamforming, SPAC/f-k diagnostics, array coherence, source direction estimation and station-pair selection.

### SeismicInterferometryService
Builds autocorrelations and cross-correlations, tracks positive/negative lag quality, estimates EGF suitability and stores processing provenance.

### AmbientNoiseQualityController
Computes source diffuseness, directionality, station health, transient contamination, stationarity and frequency-dependent quality flags.

### PassiveSeismicDispersionService
Measures phase/group dispersion, mode identity, uncertainty and path coverage from qualified correlation products.

### PassiveSubsurfaceInversionService
Runs bounded refraction/surface-wave/ambient-noise inversion and stores posterior ensembles, resolution and non-uniqueness.

### SubsurfaceStateEstimator
Fuses seismic products with radar, gravity, magnetic, thermal, electrical and geological evidence through declared likelihoods and shared latent parameters.

### GeophysicalDataAssimilationCoordinator
Creates sequential posterior updates, records prior/posterior lineage and prevents observation nuisance changes from being mistaken for geological evolution.

### SeismicChangeDetectionService
Detects relative changes in velocity, coherence, coda and spectral response while testing source and instrument confounders.

### PlanetaryGeophysicalArchive
Stores raw observations, station epochs, source context, derived correlations, inversion versions, posterior summaries and provenance.

## 21. Data contracts and provenance

Recommended conceptual records:

**AmbientSourceRecord:** source_id, source_type, epoch_start/end, location/distribution, spectrum, directionality, event_rate, amplitude_distribution, coupling_model, uncertainty, owner, model_version.

**StationEpochRecord:** station_id, coordinates/frame, orientation, sensor_type, response_id, coupling_state, clock_quality, environmental_context, valid_from/to.

**WaveformSegment:** station_id, time_epoch, sample_rate, component, samples/reference, calibration_id, gap_mask, clipping_mask, quality_flags.

**CorrelationProduct:** station_a, station_b, window, frequency_band, normalization, correlation, positive/negative lag quality, source_diffuseness, uncertainty, processing_recipe, input_hashes.

**DispersionObservation:** station_pair, mode, frequency/period, phase_velocity, group_velocity, uncertainty, path_geometry, quality_grade, source_illumination.

**SubsurfacePosterior:** model_id, prior_id, posterior representation, parameter definitions, covariance/ensemble, sensitivity, resolution mask, evidence IDs, inversion recipe, convergence/adequacy status.

**AssimilationUpdate:** update_id, prior_model, observation batch, nuisance-state estimates, posterior_model, changed state, uncertainty delta, algorithm version and provenance.

All records must be versioned. Processing must be reproducible from the raw or minimally processed data plus exact recipe and calibration. Preserve negative evidence and failed quality checks; they help explain why a region remains unresolved.

## 22. Interactions with existing Seedrift systems

Known foundations in the current project include deterministic planetary sampling, a regional fixed-step simulation, simplified weather and atmospheric controllers, regional hydrology, tectonic boundary descriptors, physical surface material profiles, bounded acoustic event propagation and save snapshots. These are not a planetary seismic solver or observatory network.

Integration recommendations:
- Tectonic geology supplies fault/boundary context and candidate seismic sources; it does not receive direct updates from noisy waveform guesses.
- Impact physics supplies event timing, location and uncertain source parameters.
- Atmosphere and weather supply pressure/wind/thermal source context and interference predictors.
- Hydrology supplies saturation, groundwater and runoff context that may alter near-surface velocity.
- Cryosphere supplies ice temperature, tidal stress, fracture and basal-state context.
- Planetary timekeeping supplies local solar time, seasonal/tidal phase and consistent epochs.
- Geodesy supplies station coordinates, reference frames and path lengths.
- Active-source surveys provide calibrated source-response constraints.
- Existing seismic noise research supplies station self-noise, wind/pressure/tilt and platform contamination models.
- Geophysical archive stores observations and inferred model versions.
- The renderer may visualize uncertainty, station coverage and resolved structures but must not own scientific state.

## 23. Integrated experiment scenarios

1. **Lunar thermal-noise lava-tube survey:** a small surface array records thermal moonquakes; dispersion and H/V methods constrain roof thickness while the system reports weak sensitivity to deeper tube geometry.
2. **Lunar active/passive hybrid:** an active source adds high-frequency illumination; passive data constrain recurring background and provide temporal monitoring.
3. **Mars wind-contaminated correlation:** atmospheric pressure and lander resonance produce directional coherent noise; quality controller rejects affected windows and preserves environmental context.
4. **Ocean-planet seasonal microseisms:** storm-track migration changes source azimuth; a seasonal source model prevents a false apparent velocity anomaly.
5. **Europa tidal crack monitoring:** repeated tidal-phase observations reveal changing coda coherence; model separates ice damage from changing source rate.
6. **Enceladus plume-associated activity:** event bursts correlate with plume/thermal context; source catalog remains probabilistic until location and coupling are constrained.
7. **Titan shoreline and rainfall noise:** precipitation and wave action create spatially varying sources; array processing distinguishes shallow sediment structure from source directionality.
8. **Fault-zone stress monitoring:** repeated coda measurements reveal a small relative velocity change; alternative temperature and coupling explanations remain in posterior.
9. **Aquifer or brine change:** seasonal fluid movement changes near-surface shear velocity; electrical and hydrological observations constrain saturation ambiguity.
10. **Buried void detection:** passive dispersion, rotational measurements and gravity jointly identify a candidate cavity; roof thickness is better constrained than full cavity depth.
11. **Sparse rover-deployed array:** stations have irregular geometry and clock uncertainty; geometry-aware processing reports weakly constrained azimuths.
12. **DAS cable observatory:** a linear sensor array provides dense spatial sampling but requires cable coupling and temperature corrections.
13. **Instrument settlement event:** a station's coupling changes after a thermal cycle; change detector attributes a local response shift to station epoch metadata rather than planetary structure.
14. **Impact-generated passive illumination:** a natural impact provides a known event family; aftershock/coda records improve local imaging but are not falsely classified as stationary ambient noise.
15. **Ocean-bottom observatory:** microseisms illuminate structure while pressure compliance and currents contaminate records; environmental sensors and station response are jointly modeled.
16. **Conflicting geophysical evidence:** seismic velocity suggests a low-velocity zone, while gravity and radar admit several alternatives; posterior retains competing geological explanations.
17. **Long-term tectonic model update:** new station pairs improve coverage over many epochs; the system updates confidence and resolution without erasing older posterior versions.
18. **No-illumination region:** a deep basin has inadequate low-frequency sources; the archive explicitly marks it unresolved and recommends an active survey or new station geometry.

## 24. Failure modes and safeguards

- **False EGF assumption:** do not interpret arbitrary correlations as virtual-source Green's functions.
- **Directional source bias:** estimate and propagate source distribution.
- **Amplitude misuse:** do not infer attenuation from normalized traces without amplitude-preserving validation.
- **Source/medium confusion:** model source variability as nuisance parameters.
- **Station coupling drift:** version station epochs and calibrations.
- **Clock error:** preserve timing uncertainty and reject phase-sensitive products where needed.
- **Spatial aliasing:** test station spacing against target frequencies and apparent velocities.
- **Mode confusion:** store mode labels and competing assignments.
- **Overconfident inversion:** preserve posterior breadth and resolution masks.
- **Prior domination:** run prior sensitivity tests and show where data contribute information.
- **Double-counted evidence:** model shared errors and correlated sensors.
- **Temporal aliasing:** ensure observation cadence can resolve the target process.
- **Deterministic replay failure:** store seeds, ordering, algorithm versions and exact input hashes.
- **Compute runaway:** cap station pairs, windows, frequency bins, ensemble size and inversion iterations.
- **False geological change:** compare source, environmental and instrument states before updating geology.

## 25. Performance and scheduling

The computational cost scales with station count, station-pair count, window count, frequency bins and ensemble size. Naively correlating every station pair grows as N(N-1)/2. Use geometry-aware pair selection, neighborhood graphs, frequency bands, rolling windows and priority based on information gain.

Suggested bounded policies:
- Maintain a fixed maximum number of active station pairs per region.
- Prefer pairs that add new azimuths or path coverage.
- Accumulate long-window products incrementally.
- Process high-priority event windows before routine background windows.
- Run inversion only after minimum quality/coverage thresholds or explicit mission requests.
- Use coarse regional models for far-field context and detailed local models only near stations or targets.
- Cache transfer functions and dispersion kernels by geology version.
- Stop or degrade gracefully when source quality, station uptime or data volume falls below threshold.
- Keep a deterministic work queue with explicit debt limits and stable tie-breaking.

## 26. Validation strategy for a future implementation

This is a proposed validation plan, not a claim that tests were run.

1. Verify synthetic homogeneous half-space correlations recover expected travel times under controlled diffuse illumination.
2. Test directional source distributions and confirm quality metrics detect biased EGF recovery.
3. Compare phase and amplitude retrieval under normalized and unnormalized processing.
4. Recover known layered velocity models from synthetic dispersion curves.
5. Demonstrate mode ambiguity and report alternative models.
6. Inject station orientation, response, clock and coupling errors and verify uncertainty expands.
7. Perform source-distribution perturbation tests.
8. Verify a known velocity perturbation is detectable only where sensitivity and resolution support it.
9. Confirm source-rate changes alone do not trigger false subsurface updates.
10. Compare posterior coverage against synthetic truth over repeated experiments.
11. Verify sequential updates preserve prior versions and exact provenance.
12. Benchmark worst-case station-pair, window, frequency and ensemble budgets.
13. Verify deterministic replay from identical saved inputs.
14. Validate multi-sensor fusion with correlated measurement errors and contradictory evidence.

## 27. Implementation dependency order

1. Establish common station, source, coordinate, time and calibration records.
2. Reuse instrument-response and environmental-noise contracts from the seismic-noise domain.
3. Define a small deterministic ambient source taxonomy and synthetic source field.
4. Implement station observation with response, coupling and timing metadata.
5. Add PSD, quality and environmental-context products.
6. Add array geometry, beamforming and source-direction diagnostics.
7. Add correlation processing with explicit EGF quality gates.
8. Add dispersion measurement and path coverage.
9. Add a bounded layered-medium forward model and synthetic inversion.
10. Add uncertainty/resolution representation and posterior archive.
11. Add sequential assimilation and change detection.
12. Integrate active-source, impact, hydrology, cryosphere, radar, gravity and magnetic evidence.
13. Add higher-fidelity regional wave propagation only where the simulation budget and gameplay purpose justify it.

Do not begin by implementing a full planetary waveform solver. The records, station response, source taxonomy and uncertainty contract are foundational.

## 28. Further research pipeline

Related domains that should be researched independently and then integrated:
- Seismic array geometry optimization and adaptive station placement.
- Rotational seismology and six-component sensing for planetary missions.
- Distributed acoustic sensing, fiber coupling and cryogenic/planetary cables.
- Seismic attenuation, scattering and coda-wave monitoring across ice, regolith and fractured rock.
- Planetary seismotectonics, fault-system stress transfer and earthquake catalogs.
- Ice-shell seismology, tidal flexure and ocean-solid coupling.
- Planetary radar sounding, dielectric inversion and joint radar-seismic tomography.
- Gravity/magnetic/electrical joint inversion and geological model uncertainty.
- Seismic source localization and event association for sparse planetary networks.
- Autonomous observatory scheduling, onboard compression and event-triggered acquisition.
- Geological digital twins, posterior archives and uncertainty-aware exploration planning.
- Active/passive survey design using expected information gain.

## 29. Selected scientific references

1. Nishida, K., Takagi, R. & Takeo, A. (2024). “Ambient noise multimode surface wave tomography.” *Progress in Earth and Planetary Science*, 11, 4. https://doi.org/10.1186/s40645-023-00605-8
2. “The impact of ambient noise sources in subsurface models estimated from noise correlation waveforms.” *Geophysical Journal International* (2024), 239(1), 85–98. https://doi.org/10.1093/gji/ggae259
3. “Reliable Multimodal Attenuation Estimation of Surface Waves Using Diffuse Ambient Noise: Theory and Applications.” *Journal of Geophysical Research: Solid Earth* (2025). https://doi.org/10.1029/2025JB031418
4. Keil, S. et al. (2026). “Evaluating Seismic Ambient Noise Techniques for Imaging Lava Tubes on the Moon.” *Journal of Geophysical Research: Planets*, 131(4), e2025JE009576. https://doi.org/10.1029/2025JE009576
5. “On the retrieval of body waves from ambient noise based on regional seismic arrays.” *Geophysical Journal International* (2024), 237(1), 190–202. https://doi.org/10.1093/gji/ggae037
6. Liu, M. et al. (2026). “Bayesian Inference for Subsurface Geophysical Inverse Problems.” *Reviews of Geophysics*, 64(1), e2025RG000884. https://doi.org/10.1029/2025RG000884
7. “Subsurface Imaging in Urban Areas With Ambient Noise Using DAS and Seismometer Data Sets: Granada, Spain.” *Journal of Geophysical Research: Solid Earth* (2024). https://doi.org/10.1029/2024JB029820
8. “A Frequency Domain Methodology for Quantitative Evaluation of Diffuse Wavefield With Applications to Seismic Imaging.” *Journal of Geophysical Research: Solid Earth* (2024). https://doi.org/10.1029/2024JB028895
9. “Uncertainty quantification of FWI solutions using sequential local ensemble transform Kalman filter for full waveform data.” *Geophysical Journal International* (2025), 241, 1649–1662. https://doi.org/10.1093/gji/ggaf128
10. “Surface-wave imaging with nonrandom traffic seismic sources.” *Earthquake Science* (2025), 38(3), 253–262. https://doi.org/10.1016/j.eqs.2025.01.003
11. “Combined application of FTAN and cross-spectra analysis to ambient noise recorded by a microseismic monitoring network.” *Energy Geoscience* (2025), 6(1), 100355. https://doi.org/10.1016/j.engeos.2024.100355
12. “A workflow for seismic imaging with quantified uncertainty.” *Computers & Geosciences* (2020), 145, 104615. https://doi.org/10.1016/j.cageo.2020.104615

## 30. Conclusions and Seedrift design decisions

1. Ambient noise is a structured, directional, time-varying wavefield; source identity and environmental context matter.
2. Interferometric correlations approximate empirical Green's functions only when wavefield assumptions are sufficiently satisfied.
3. Phase, amplitude, attenuation and body-wave retrieval need different quality gates.
4. Array geometry and source illumination jointly determine resolution; station count alone is inadequate.
5. Lunar passive lava-tube imaging illustrates a real frequency-depth limitation and the need for hybrid geophysics.
6. Inversion must include source nuisance parameters, station response and uncertainty, not only subsurface properties.
7. Sequential assimilation must version posteriors and distinguish geological change from source/instrument change.
8. The renderer must visualize resolved structures and uncertainty without inventing high-confidence detail in unilluminated regions.
9. Seedrift should begin with deterministic records, station response, source taxonomy, correlation quality and a bounded layered forward model.
10. This research adds design guidance only. No runtime code, gameplay systems, tests, audits or validations were changed or run.

**Core recommendation:** build passive planetary seismology as an uncertainty-aware observation and inference pipeline. Let natural sources illuminate the planet, let calibrated stations record imperfect data, let interferometry recover only the propagation information justified by wavefield quality, and let Bayesian/geological assimilation update a versioned model without confusing source variability with subsurface evolution.
