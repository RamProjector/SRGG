# Planetary Seismic Source Localization, Catalogues, Moment-Tensor Inversion, Fault Mechanisms and Forecasting

**Date:** 2026-12-02 | **Status:** Research and architecture proposal; no runtime implementation.

## Executive synthesis

A planetary observatory does not directly observe an earthquake, fault, impact, magma movement or ice fracture. It records instrument outputs shaped by a physical source, propagation through body-specific structure, local site/platform effects, sensor response, timing, sampling, telemetry and processing. Each scientific product is an inference with assumptions and uncertainty.

Seedrift should model seismic science as a staged inference graph: waveform acquisition; quality/instrument correction; transient detection; phase picking and polarization; event association; source classification; location and origin time; magnitude/source parameters; moment-tensor and fault interpretation where justified; catalogue revision; seismicity-rate estimation; probabilistic forecasting. Every stage retains input references, model versions, alternatives, uncertainty and review state.

**Separate physical source truth, sensor observation, event inference, geological interpretation and forecast products.** Link them through immutable provenance. A virtual observatory must not receive privileged simulation truth as if it were measured. It should infer the source from simulated observations, allowing blind spots, false detections, uncertain depth, misclassification and later revision.

## 1. Source, propagation and observation

A conceptual forward model is:

\[
d_i(t)=\mathcal{S}_i\{\mathcal{P}(m,\theta_s,t)\}+n_i(t)
\]

Observed waveform d at station i depends on source parameters, propagation through model m, station/instrument response and noise. Real processing may also require convolution, component rotation, nonlinear sensor effects and time-varying response.

A detection is evidence of a transient. An event hypothesis groups observations that may share a source. A located event has a posterior over source parameters. A mechanism solution is a further interpretation. A forecast is a statistical statement about future rates over a defined space-time-magnitude domain. Confidence must not transfer automatically between stages.

Maintain two pathways:
- **World truth:** exact source identity, origin and physical mechanism, owned by physical simulation.
- **Scientific reconstruction:** detections, picks, event hypotheses, posterior locations, mechanisms and forecasts, owned by observatory systems.

Truth comparison may score an inference but must never leak into sensor-facing gameplay.

## 2. Detection, phase picking and association

Continuous data can be screened with STA/LTA, band-limited energy, polarization, kurtosis, matched filters, template correlation, change-point detection or learned classifiers. STA/LTA is inexpensive for candidate generation but sensitive to nonstationary noise, overlapping events, clipping, response changes and impulsive non-seismic transients.

Detection records need onset interval, frequency band, preprocessing chain, SNR definition, detector/version, threshold, waveform reference, clipping/gap/glitch flags, timing uncertainty and candidate scores. Thresholds should be station-, band-, season- and health-aware; one global threshold creates inconsistent completeness.

P/S body waves, surface waves, converted phases and guided waves provide travel-time and polarization constraints on Earth. Planetary bodies differ in velocity profiles, attenuation, scattering, crustal thickness, core structure, ice-shell geometry and source coupling. Phase labels must be body-model-specific. Mars InSight cataloguing illustrates the value of combining picks, alignments, alternative interpretations and impact context. Weak events may be grouped by template similarity, but similarity supports a source-family/distance-class hypothesis, not proof of identical mechanism or exact location.

A picker should return an arrival-time distribution or interval, not only a point. Preserve alternate picks, component, frequency band, method, review state and model context. Later denoising or revised velocity models may change the preferred pick.

Association determines whether detections/picks are consistent with a common source. Methods include travel-time graph association, probabilistic association, waveform similarity, polarization/back-azimuth consistency and joint location-association. Handle overlapping events, recurring moonquake nests, impact clusters, secondary impacts, lander/rover transients, clock errors, telemetry gaps and local platform disturbances. Do not force every detection into an event; preserve unassociated and rejected candidates.

## 3. Source location and origin time

A hypocenter is a three-dimensional source location; an epicenter is its surface projection. Some planetary data do not justify a precise hypocenter. A probability region, distance band, source family or unresolved location is more honest than a fabricated coordinate.

For source location x, origin time t0, station i, phase p and planetary model m:

\[
t_{i,p}^{pred}=t_0+T_{i,p}(x;m)
\]

Residuals are correlated when stations share structural-model errors or timing references. A robust likelihood should distinguish pick noise, clock uncertainty, model discrepancy and outlier phases. Velocity models should be ensembles/posteriors when evidence is limited. Depth and velocity can trade off; report sensitivity to alternative structures.

A single station generally cannot triangulate from arrival times alone. It may constrain location through P-wave polarization/back-azimuth, incidence angle, S–P differential time, known velocity structure, calibrated templates, impact flash/crater imagery, or rotational/six-component observations under explicit assumptions. A 2026 lunar study combines frequency-dependent P-wave polarization with S–P time; artificial-impact benchmarks show probabilistic location recovery for sufficiently strong signals, while low-SNR directions become unstable. This is a precedent, not a universal guarantee.

Multiple stations constrain back-azimuth intersections, travel-time residuals and phase consistency. Clustered or nearly collinear geometry leaves distant sources poorly constrained; one-sided coverage weakens depth/lateral resolution. Integrate prior Seedrift array-design work: optimize geometry against target distributions and posterior uncertainty, not station count. Use actual station uptime.

Location products should include posterior samples/credible region, origin-time posterior, depth-resolution flag, velocity-model version, picks/stations used and excluded, residual diagnostics, alternate solutions, independent constraints and review state. Never report more precision than evidence supports.

## 4. Magnitude, seismic moment and energy

Magnitude scales are calibrated conventions, not universal physical energies. Local, body-wave, surface-wave and moment magnitude depend on frequency, distance, attenuation, instrument response and source duration. Planetary calibration constants cannot simply be imported from Earth.

Seismic moment is commonly expressed as:

\[
M_0=\mu A D
\]

where rigidity μ, rupture area A and average slip D are inferred parameters. Moment is not radiated energy; radiated energy depends on source-time history, stress drop, rupture dynamics, attenuation corrections and bandwidth. Keep instrument amplitude, estimated moment, radiated seismic energy and impact kinetic energy separate.

For a new body, maintain body-specific calibration curves and uncertainty. If rigidity, attenuation or duration is poorly known, report relative amplitude classes or posterior ranges. Orbital crater size can constrain impact size independently, but crater scaling is uncertain and seismic coupling is not fixed. The 2025 Mars impact study paired date-constrained orbital impact identifications with candidate InSight seismic events; this supports cross-modal association, not an assumption that every impact is seismically observable.

## 5. Moment tensors and source mechanisms

A seismic moment tensor is a symmetric second-order tensor with six independent components, representing an equivalent force system for a source under an elastic approximation. A double-couple component corresponds to shear slip on a fault. Deviations may represent volumetric expansion/contraction, compensated linear vector dipole components or more complex processes.

Full tensors may capture tensile opening, crack closure, magma intrusion, conduit collapse, fluid movement or complex impact processes. But apparent non-double-couple components can arise from source mislocation/depth, inaccurate 1D/3D structure, inadequate azimuthal coverage, orientation/response errors, noise, clipping, phase contamination, finite-source effects, point-source assumptions, frequency mismatch and regularization.

Never label every non-DC component as a real volumetric or volcanic process. Use synthetic recovery, bootstrap/jackknife ensembles, alternative structural models and posterior uncertainty. Recent catalogue comparisons emphasize dependence on data, algorithms and structural assumptions; 3D structural uncertainty is a major theory-error source.

Recommended inversion:
1. Select waveform window and frequency band with rationale.
2. Correct instrument response and rotate using measured orientation.
3. Establish location candidates and uncertainty.
4. Generate Green's functions over plausible structural models.
5. Estimate tensor and source-time function jointly or iteratively.
6. Compare double-couple, deviatoric and full-tensor hypotheses.
7. Evaluate residuals and parameter trade-offs.
8. Run synthetic recovery and noise/model perturbation tests.
9. Retain posterior/ensemble distributions.
10. Publish preferred and alternate solutions with limitations.

Do not compare raw waveform misfit alone when model complexity differs. Penalize unsupported complexity or compare predictive performance on held-out stations/components. A single station generally cannot identify a full six-component tensor without strong priors or additional observables. Rotational sensing adds information but does not remove non-uniqueness. Valid outcomes include insufficient geometry, insufficient bandwidth, unstable model or no defensible mechanism.

## 6. Fault planes and stress

A double-couple focal mechanism defines two nodal planes. Waveform radiation often cannot determine which is the actual rupture plane. Geological mapping, aftershock distribution, surface rupture, fault orientation, topography, radar, gravity, magnetic lineaments and regional stress may help.

Strike/dip/rake require a declared coordinate convention and planetary reference frame. Store frame, handedness, angular convention and transformation version. Stress inversion estimates regional orientation or relative stress tensor and is sensitive to mechanism quality, nodal-plane ambiguity, spatial/temporal mixing and assumptions about slip. Do not infer absolute stress magnitude without independent constraints.

On icy worlds, sources may involve brittle ice fracture, shell flexure, tidal shear, basal decoupling or ocean-pressure effects. Earth crustal friction laws require body-specific constitutive evidence.

## 7. Catalogue completeness and event taxonomy

A catalogue is an observation product, not the complete physical event population. Completeness depends on magnitude, frequency, distance, depth, source class, station uptime, noise, season, instrument health, processing version and analyst policy.

Magnitude of completeness Mc is the threshold above which events are sufficiently detected for a stated region/time/class and method. It is not a universal sensor constant. Estimate by spatial/temporal bins or hierarchical models where possible. Frequency-magnitude goodness-of-fit methods can fail with small samples or non-Gutenberg–Richter populations; report detection thresholds and scenario bounds when data are insufficient.

Catalogue states should include candidate, automatically associated, reviewed, confirmed, rejected, duplicate/merged, unresolved and superseded. Reprocessing creates a new revision; it must not erase old picks or interpretations. Preserve lineage when events merge, split or are reclassified.

Allow multiple hypotheses: tectonic shear rupture; shallow thermal fracture; recurring deep moonquake; cryoseismic fracture/ice-shell slip; magmatic/fluid movement; hydrothermal fracture; impact/secondary impact; landslide/rockfall/collapse; atmospheric pressure/wind transient; lander/rover operation; instrument glitch; unknown. A natural/artificial binary is too crude; sources can be coupled.

## 8. Declustering, aftershocks and triggering

Omori–Utsu describes empirical aftershock-rate decay:

\[
n(t)=\frac{K}{(t+c)^p}
\]

Parameters are sequence-dependent and cannot be stably estimated from every sparse planetary catalogue. It is not a deterministic timer.

ETAS represents background activity plus triggered offspring, often with magnitude-dependent productivity and space-time kernels. It is useful for adequately sampled clustered seismicity, but poorly constrained for sparse, nonstationary or mixed-source planetary data. Impacts, tectonic rupture, tidal nests and thermal cracking should not be merged into one undifferentiated population.

Declustering is model-dependent. Preserve the original catalogue and store declustering as a derived view with algorithm/version/parameters. Possible triggers include static/dynamic stress, tidal stress, thermal contraction, pore pressure, magma pressure, impact waves, ice-shell flexure, ocean loading, landslide loading and fluid migration. Temporal coincidence alone is not causation. Represent triggering as a hypothesis with evidence, mechanism and confidence.

## 9. Probabilistic forecasting

Forecasting estimates probabilities/rates over a defined space, time, magnitude range and source class. It does not identify the exact time/location of a future earthquake. Operational models are often strongest at capturing aftershock-rate changes and weaker at high-confidence deterministic prediction.

Candidate models include stationary/time-varying Poisson rates; Gutenberg–Richter magnitude-frequency models where completeness permits; Omori–Utsu; ETAS; renewal models for demonstrated recurring sources; tidal-phase conditional models only with evidence; spatial point processes with tectonic/thermal covariates; hierarchical Bayesian models sharing information while retaining body-specific parameters.

Choose the simplest identifiable, calibrated model that improves out-of-sample performance. Forecasts need region geometry/frame, horizon, magnitude range, source class, expected count, probability of one or more events, uncertainty interval, completeness assumptions, model version, data cutoff, catalogue revision, calibration status and caveats.

Use prospective/time-respecting evaluation; random splitting of clustered catalogues can leak aftershock information. Evaluate calibration, log score, information gain, Brier score, rate residuals, spatial skill and magnitude distribution against transparent baselines.

A probability is not an alarm threshold. Warnings require consequence, exposure, action cost and risk tolerance. Keep forecast probability, forecast skill and decision policy separate. Never turn a low-probability forecast into an urgent alert without a declared decision rule.

## 10. Comparative planetary constraints

- **Moon:** deep recurring moonquakes, shallow moonquakes, thermal cracking and impacts; strong scattering/regolith; polarization plus S–P can constrain adequate-SNR events; impact flashes and crater imaging provide independent evidence.
- **Mars:** InSight shows value of noise analysis and collaborative catalogue interpretation; candidate sources include tectonics, impacts, thermal cracking and environmental/instrumental transients; orbital crater detections constrain impact timing/location.
- **Venus:** extreme temperature/pressure, atmospheric coupling and instrument survivability; atmospheric/lander noise may dominate; require robust coupling and conservative attribution.
- **Europa/Enceladus:** tidal flexure, ice-shell fracture, fault slip, basal interaction, plume-related processes and impacts; layered ice, fractures, anisotropy and ocean coupling; keep ice seismic and ocean acoustic observations distinct but coupled.
- **Titan:** dense atmosphere/weather create pressure and wind forcing; use environmental channels to separate atmospheric transients from ground motion.
- **Small bodies:** low gravity, fractured regolith, irregular geometry and impacts can produce global ringing/granular rearrangement rather than localized earthquakes; use shape-aware models.

## 11. Multi-phenomenology evidence

Independent constraints include orbital imagery/crater chronology, radar sounding, gravity, magnetic observations, thermal imaging/heat flow, geodesy/surface displacement, atmospheric pressure/wind/infrasound, ocean acoustics and gas/volatile measurements. Fusion must be probabilistic and provenance-aware. A nearby thermal anomaly is context, not proof of volcanism; a nearby crater is a candidate association until timing/location/source consistency is evaluated.

## 12. Data contracts and provenance

Recommended entities:
- **WaveformSegment:** station/channel, time span, sample rate, units, calibration, quality flags and immutable raw reference.
- **DetectionCandidate:** detector/version, time interval, band, score, waveform and quality.
- **PhasePick:** phase family, arrival distribution, component, picker and review state.
- **EventHypothesis:** candidate association of detections/picks and alternate memberships.
- **EventSolution:** location/origin posterior, model version, residuals and contributing observations.
- **MagnitudeEstimate:** scale, calibration, bandwidth, uncertainty and derivation.
- **MomentTensorSolution:** tensor posterior, source-time function, Green's-function model and diagnostics.
- **FocalMechanism:** nodal planes, frame, ambiguity and supporting solution.
- **CatalogueRevision:** immutable snapshot, inclusion policy, completeness and lineage.
- **DeclusteringResult:** algorithm, parameters, input revision and derived labels.
- **ForecastProduct:** model, horizon, region, magnitude range, probabilities, calibration and data cutoff.
- **TriggerHypothesis:** proposed causal relation, evidence, mechanism and confidence.
- **ReviewDecision:** actor, time, rationale and superseded state.

Raw waveforms remain immutable. Corrections/processing create derived products with versioned lineage. A revised velocity model creates a new solution linked to the prior one; it does not mutate history.

## 13. Proposed Seedrift architecture

These are proposed boundaries, not existing runtime classes:
1. SeismicWaveformArchive — immutable waveforms and metadata.
2. SeismicSignalQualityService — gaps, clipping, self-noise, response and station context.
3. SeismicDetectionService — bounded transient candidates.
4. SeismicPhasePickingService — probabilistic picks and polarization.
5. SeismicEventAssociationService — multi-station/template association.
6. SeismicSourceClassifier — multi-hypothesis taxonomy.
7. SeismicLocationInferenceService — posterior location and origin time.
8. PlanetaryVelocityModelRegistry — body-specific ensembles.
9. SeismicMagnitudeCalibrationService — body/instrument calibration.
10. SeismicMomentTensorInversionService — tensor hypotheses and uncertainty.
11. FaultMechanismInterpreter — nodal planes, stress and geological constraints.
12. SeismicCatalogueService — immutable revisions and completeness.
13. SeismicDeclusteringService — optional derived views.
14. SeismicityForecastService — calibrated probabilistic rates.
15. SeismicForecastEvaluationService — prospective scores and calibration.
16. SeismicTriggerHypothesisService — stress/tidal/thermal/impact hypotheses.
17. SeismicCrossPhenomenologyFusionService — imaging, radar, gravity, thermal, magnetic and atmospheric evidence.
18. SeismicScienceReviewService — competing interpretations and review state.
19. SeismicTruthComparisonService — simulation-only scoring, never sensor input.
20. SeismicScienceArchive — scientific products with provenance.

Seedrift has a seeded planetary sampler, regional simulation and atmosphere/weather approximations, plus prior seismic research. These do not establish that waveform acquisition, inversion, catalogue or forecasting services exist.

## 14. Scheduling and determinism

A full waveform solver and global catalogue are not per-frame tasks. Use multirate processing: physical source updates at domain cadence; propagation via bounded reduced-order response; station acquisition over active channels/windows; detection on rolling windows; association/location/inversion in deterministic batches; catalogue/forecast updates at declared epochs.

Determinism requires stable event IDs, seeded noise, fixed windows, stable sorting, versioned inputs and numerical tolerances. Parallel completion must not determine catalogue order. Bound candidate count, waveform duration, stations, inversion iterations, posterior samples and forecast cells. Defer work and mark pending when budgets are exceeded; never silently drop observations.

## 15. Failure modes

| Failure | Consequence | Safeguard |
|---|---|---|
| Noise transient classified as seismic | False event | Multi-channel context, quality flags, review |
| Weak phase forced to point pick | Biased location | Arrival distribution and alternate picks |
| Wrong velocity model | Mislocation/false mechanism | Model ensembles and sensitivity |
| Clock drift ignored | False residuals | Timing uncertainty and clock health |
| Single-station result overclaimed | Artificial precision | Identifiability gates/posterior regions |
| Full tensor fit to sparse data | Spurious non-DC source | Complexity comparison/synthetic recovery |
| Nodal planes treated as unique | Wrong fault | Preserve both planes and geological evidence |
| Incomplete catalogue treated as complete | Biased rates | Completeness/detection-opportunity model |
| ETAS applied to mixed classes | Misleading forecast | Class-specific models and baselines |
| Coincidence called triggering | False causality | Evidence-bearing trigger hypothesis |
| Revised picks overwrite history | Irreproducible science | Immutable revisions |
| Forecast shown as prediction | Misleading warning | Probability, horizon and calibration |

## 16. Integrated scenarios

1. Known artificial impact calibrates station response/travel-time bias; inference is scored against hidden truth.
2. Lunar single-station moonquake: polarization plus S–P time yields a posterior; low SNR leaves location unresolved.
3. Mars impact: orbital crater evidence associates with seismic candidates; incomplete imagery preserves multiple matches.
4. Weak-event template family: infer source family/distance class without asserting exact coordinates.
5. Overlapping aftershock sequence: preserve uncertain picks and avoid merging nearby sources by time alone.
6. Thermal fracture swarm: compare rate with temperature while controlling for station thermal noise.
7. Tidal ice-shell sequence: compare phase-conditioned rate with stationary baseline; small sample returns inconclusive.
8. Volcanic intrusion: compare tensor hypotheses and thermal/gas evidence under structural uncertainty.
9. Sparse-network mechanism: return two nodal planes and broad stress orientation, not a unique fault.
10. Catalogue reprocessing: new velocity model creates new revision; old solutions remain reproducible.
11. Instrument glitch burst: health telemetry quarantines candidates without deleting waveforms.
12. Small-body global ringing: classify global oscillation/granular rearrangement, not a forced hypocenter.
13. Post-event forecast compares Poisson, Omori and ETAS prospectively.
14. False forecast alarm: evaluate calibration and decision threshold separately.
15. Impact-triggered landslide: link seismic event, slope failure and imagery as causal hypothesis with alternatives.
16. Cross-modal unresolved event: combine seismic, atmospheric, thermal and orbital evidence while retaining unknown.

## 17. Future validation strategy

No tests or audits are run for this document. Future implementation should include synthetic waveform recovery across source/noise/network geometries; blind location benchmarks and credible-region coverage; phase-pick timing coverage and false-pick rates; association precision/recall under overlap/clock error; moment-tensor recovery under noise, sparse geometry and 3D model perturbation; synthetic thresholds for defensible non-DC components; catalogue completeness by region/time/class/station health; rolling-origin forecast evaluation; deterministic reprocessing; provenance and ownership checks.

## 18. Implementation dependency order

1. Coordinate frames, time standards, station identity and waveform metadata.
2. Instrument response, orientation, clock and health.
3. Waveform archive and quality.
4. Detection and probabilistic phase picking.
5. Event association with unresolved candidates.
6. Body-specific velocity registry and posterior location.
7. Source taxonomy and independent evidence.
8. Magnitude calibration when calibration exists.
9. Moment-tensor inversion with synthetic recovery/identifiability gates.
10. Focal mechanisms/stress with nodal-plane ambiguity.
11. Immutable catalogue revisions and completeness.
12. Optional declustering and class-specific triggering.
13. Probabilistic forecasts and prospective evaluation.
14. Separate hazard decision policy.
15. Truth comparison strictly as scoring, never sensor input.

## 19. Further research pipeline

Next domains: planetary seismic tomography/full-waveform inversion; anisotropy and fracture fabrics; attenuation, scattering and coda-Q; source-time functions and finite-fault rupture; induced seismicity and fluid/thermal pressure; cryoseismicity and tidal fracture mechanics; impact coupling/global ringing; seismic hazard and infrastructure fragility; active/passive joint inversion; observability and mission design; seismic-acoustic coupling; long-term tectonic/cryosphere archives.

Integrate with Seedrift research on gravity, tectonics, impacts, ambient-noise interferometry, observatory geometry, rotational seismology, atmospheric acoustics, hydrology, cryosphere and cascading hazards. Avoid duplicate source ownership: impact systems own impact physics; tectonic/cryosphere systems own their physical source processes; observatories infer what sensors can resolve.

## 20. Selected references

1. Kim et al. (2026), “Locating Moonquakes With Single-Station Seismology,” *Geophysical Research Letters*, DOI 10.1029/2026GL122962.
2. “New Impacts on Mars: Systematic Identification and Association With InSight Seismic Events” (2025), *Geophysical Research Letters*, DOI 10.1029/2024GL109133.
3. “Mapping the Seismicity of Mars With InSight” (2023), *Journal of Geophysical Research: Planets*, DOI 10.1029/2023JE007826.
4. InSight Mars Seismic Catalogue v13 documentation, PDS Geosciences Node (2023).
5. “Which Global Moment Tensor Catalog Provides the Most Precise Non-Double-Couple Components?” (2024), *Seismological Research Letters*, DOI 10.1785/0220230372.
6. “Towards a New Standard for Seismic Moment Tensor Inversion Containing 3-D Earth Structure Uncertainty” (2024), *Geophysical Journal International*, DOI 10.1093/gji/ggae256.
7. “Developing, Testing, and Communicating Earthquake Forecasts” (2024), *Reviews of Geophysics*, DOI 10.1029/2023RG000823.
8. “Bayesian ISOLA: New Tool for Automated Centroid Moment Tensor Inversion” (2017), *Geophysical Journal International*.
9. “A Bayesian Method for Microseismic Source Inversion” (2016), *Geophysical Journal International*.
10. “Monitoring Volcanic and Geothermal Areas by Full Seismic Moment Tensor Inversion” (2000), *Geophysical Journal International*.

## 21. Final design decisions

- Detection, association, location, mechanism, catalogue and forecast are separate products with separate uncertainty.
- Hidden simulation truth remains separate from sensor observations.
- Use body-specific structures, calibration and source taxonomy.
- Sparse solutions may remain broad or unresolved.
- Tensor complexity must be justified by geometry, bandwidth and synthetic recovery.
- Catalogue completeness varies by time, place, magnitude, class and station state.
- Declustering is a derived view, not destructive editing.
- Forecasts are calibrated probabilities, not deterministic predictions.
- Every result is reproducible from immutable waveforms, picks, models and processing versions.
- Research only; no runtime implementation, tests, audits or validation claimed.
