# Planetary Seismic Array Geometry, Adaptive Observatory Placement, Rotational Seismology and Six-Component Sensing Research

**Date:** 2026-12-02  
**Project:** Seedrift  
**Status:** Research and architecture guidance only; no runtime implementation  
**Scope:** Seismic network geometry, optimal station placement, adaptive observatories, rotational seismology, six-degree-of-freedom sensing, array-derived gradients, mission deployment, uncertainty and network operations.

---

## Executive synthesis

A planetary seismic network is not simply a set of seismometers distributed as evenly as possible. Its purpose is to constrain specified geological and geophysical quantities: event location and mechanism, crustal thickness, interface geometry, elastic velocities, anisotropy, attenuation, ice-shell structure, tidal response, shallow voids, active faults or time-varying damage. The optimal network depends on the target quantity, expected source distribution, wave propagation, station noise, instrument response, deployment cost, communication and power constraints, and the uncertainty in the prior planetary model.

Modern Bayesian optimal experimental design (OED) formalizes this as choosing station locations, sensor types and fidelity to maximize expected information gain about quantities of interest. A 2025 *Geophysical Journal International* study provides a framework for source-location network optimization and explicitly considers sensor fidelity, model uncertainty, correlated travel-time errors and prior distributions [1]. A 2026 field/synthetic benchmark using 95 controlled explosions and 878 sensors reports median source-location improvements of roughly 25% for optimized versus non-optimized layouts in its real-data case; it also shows that prior source distribution, velocity-model uncertainty and attenuation assumptions materially affect the design [2]. Those percentages are site-specific, not a universal promise for planetary missions.

Rotational seismology adds a complementary measurement. Conventional three-component seismometers measure translational ground motion along three axes. Rotational sensors add three angular-motion components, producing six-degree-of-freedom (6DoF) observations. Joint translation and rotation can improve wavefield characterization, wave-type separation, local velocity estimation, source characterization and inversion constraints. A 2020 open review describes the theory, sensors, processing and array-derived rotation methods [3]. A 2024 review surveys measurement technologies and applications [4].

Planetary applications are emerging. The PIONEERS project is developing 6DoF sensor concepts for planetary geophysics, including rotation and tides. Its high-performance concept combines a very-broadband seismometer with an optical readout and a large fiber-optic loop; a compact concept targets a different sensitivity/frequency envelope [5]. The paper explicitly describes the instruments as under development. Seedrift must not treat these as flight-qualified or already deployed planetary hardware.

The 2026 lunar lava-tube ambient-noise study describes a useful bridge between these domains: 6DoF point measurements can provide local wavefield-gradient information and act like a small-scale array, while conventional 3C stations can estimate rotation indirectly from spatial gradients if geometry and wavefield assumptions are satisfied [6]. This makes rotational sensing particularly interesting where a full array is difficult to deploy, but size, mass, power, sensitivity, thermal stability and calibration remain major constraints.

**Core recommendation:** design networks around the information needed, not geometric symmetry or station count. Treat station placement as a robust, multi-objective, uncertainty-aware design problem. Treat 6DoF sensors as complementary instruments, not replacements for conventional arrays. Preserve direct rotation measurements, array-derived rotation estimates, calibration, source coverage and station-coupling uncertainty as distinct evidence types.

## 1. Mission questions and target quantities

Before optimizing station placement, define the scientific objective. Different questions require different network geometries.

- **Event detection:** maximize detection probability over an event population, depth range and magnitude/energy distribution.
- **Event localization:** reduce posterior uncertainty in latitude/longitude, depth and origin time.
- **Source mechanism:** constrain moment tensor or source orientation; azimuthal coverage becomes important.
- **Crustal structure:** constrain layer thickness, P/S velocity, interfaces and lateral heterogeneity.
- **Deep interior:** improve long-period phase coverage, global path diversity and modal constraints.
- **Shallow hazards:** resolve faults, voids, landslide source regions, ice fractures and local damage.
- **Passive interferometry:** obtain station-pair path coverage and adequate ambient-source illumination.
- **Rotational/tidal science:** measure angular ground motion, tilt, strain-related effects and long-period tidal deformation.
- **Time-lapse monitoring:** distinguish actual medium changes from source, station and environmental changes.

A design optimized for event location may be poor for 3-D tomography. A design optimized for a local lava tube may be inadequate for global normal modes. Every network design record must state its target quantities and accepted blind spots.

## 2. Geometry fundamentals

A station's value depends on its position relative to likely sources, propagation paths, geology and other stations. Important geometry properties include:
- Azimuthal gap around a source.
- Source-receiver distance and depth sensitivity.
- Network aperture and baseline length.
- Station spacing relative to target wavelength.
- Distribution of crossing paths through target volumes.
- Elevation, terrain accessibility and local geology.
- Whether stations surround or lie predominantly on one side of likely sources.
- Whether stations sample distinct tectonic provinces or only repeat one environment.
- Whether geometry supports robust clock/orientation/coupling calibration.

A globally distributed array can be valuable for deep structure and long-period waves; a compact dense array is better for local gradients, shallow imaging and small event localization. A hierarchical network can combine both.

Avoid treating uniform spacing as optimal by default. Uniform grids are useful baselines and can improve coverage, but they do not account for event priors, attenuation, access, noise, source anisotropy or target-specific sensitivity.

## 3. Triangulation, azimuthal coverage and source localization

For a source location, travel-time observations constrain distance and direction through the velocity model. Stations clustered on one side of the source may constrain range but leave large cross-range uncertainty. Wider azimuthal coverage reduces geometric ambiguity. Depth resolution requires suitable phase arrivals, source-receiver geometry and a credible velocity model; surface-only stations may have weak depth leverage for some source configurations.

The posterior uncertainty should be evaluated directly, not inferred only from a simple geometric dilution metric. Include:
- Phase-pick uncertainty.
- Station timing and location error.
- Velocity-model uncertainty.
- Correlated travel-time errors.
- Attenuation and detection probability.
- Source depth and mechanism priors.
- Uncertain source radiation patterns.
- Missing or misidentified phases.

The 2026 network-design benchmark found the prior source distribution and velocity-model uncertainty to be especially important, and recommends at least a 1-D velocity model where possible while avoiding underestimation of uncertainty [2]. This is directly transferable as a methodology, not as a numerical station count for another planet.

## 4. Array aperture, spacing and spatial aliasing

Array aperture determines the scale of wavefield gradients and long wavelengths that can be observed. Station spacing controls the highest spatial wavenumbers that can be resolved without aliasing. The usable range depends on wave speed, frequency, incidence angle, irregular geometry and noise.

For a plane wave with wavelength lambda, station spacing that is too large can alias apparent slowness and create false propagation directions. Very tight arrays have limited aperture and may be insensitive to long wavelengths. There is no single spacing rule suitable for all planetary targets; use synthetic wavefield experiments over the expected velocity/frequency/azimuth range.

Design should include:
- Minimum and maximum pair distances.
- Directional coverage of baselines.
- Redundant baselines for robustness.
- Multiple apertures or nested arrays.
- Irregular terrain constraints and station height differences.
- Target-band spatial sampling.
- Calibration lines or local reference arrays where needed.

A nested design combines a small aperture for high-frequency gradients with a larger aperture for lower-frequency regional structure.

## 5. Network topology and complementary roles

A robust network can contain several station classes:

1. **Global anchor stations:** long-period, high-stability stations used for planetary modes, deep structure and reference timing.
2. **Regional arrays:** several stations with crossing paths for event localization and regional tomography.
3. **Local dense arrays:** compact deployments around targets such as faults, lava tubes, vents, ice fractures or impact structures.
4. **Mobile stations:** rover-carried or deployable units that extend coverage after reconnaissance.
5. **Reference stations:** stable, well-characterized sites used to detect environmental or instrument drift.
6. **Multi-phenomenology nodes:** seismic plus pressure, wind, thermal, tilt, magnetic, acoustic or geodetic sensors where common timing and context provide additional information.
7. **Rotational/6DoF nodes:** stations where angular motion, local gradients or tidal signals are high-value targets.

The topology should be explicit in the mission plan. A global anchor should not be expected to provide the high-frequency local imaging of a dense array, and a mobile station should not be treated as a stable long-term reference until its installation and coupling are characterized.

## 6. Bayesian optimal experimental design

Bayesian OED chooses a design to maximize expected information gain (EIG) about a target parameter set. The expected information gain can be expressed as an expectation of the Kullback–Leibler divergence between prior and posterior distributions over possible observations.

A design candidate may include:
- Station locations.
- Sensor types and component count.
- Sensor fidelity/noise level.
- Deployment sequence.
- Sampling rates and observation duration.
- Calibration strategy.
- Communication and power budgets.
- Event-triggered acquisition policy.

The objective can be single-target or multi-objective. For example, a network might optimize a weighted combination of source location, crustal thickness, fault geometry and global mode detection. Weights must be explicit; otherwise the optimizer may sacrifice an important but weakly weighted scientific objective.

The 2025 GJI study demonstrates a flexible OED approach for station location, type and fidelity, incorporating model uncertainty and correlated errors [1]. A 2024 study applies Bayesian design to reduce uncertainty in seismic moment tensor inversion [7]. A 2026 study tests design sensitivity to prior distributions and criteria using a large controlled-source data set [2].

## 7. Greedy, global and robust optimization

Possible optimizers:
- Greedy sequential placement: add the next station with the largest marginal EIG.
- Bayesian optimization: use a surrogate to search expensive design spaces.
- Genetic algorithms: useful for discrete and mixed placement constraints.
- Simulated annealing or local search: useful for constrained layouts.
- Mixed-integer optimization: useful for fixed candidate sites and logistics.
- Robust/minimax design: optimize worst-case or lower-quantile performance over uncertain source and model scenarios.
- Multi-objective Pareto optimization: expose trade-offs among science, cost, risk, power and communications.

Greedy algorithms can be efficient, but their guarantees depend on utility structure such as submodularity. Do not claim universal optimality. Use multiple initializations, compare against uniform/random baselines, and estimate optimizer variability.

## 8. Prior distributions and model uncertainty

Network design is model-dependent. A station layout optimized for one assumed fault or source distribution may perform poorly if the real source region differs. The 2026 benchmark emphasizes accurate source priors and velocity-model uncertainty; it also reports that attenuation assumptions influence design quality [2].

Seedrift should use scenario ensembles:
- Broad prior over plausible source locations.
- Alternative velocity structures.
- Competing attenuation models.
- Directional source distributions.
- Station noise and coupling uncertainty.
- Missing-station and failure scenarios.
- Environmental and seasonal variation.

Report expected performance and robust performance. A network should not be considered successful solely because it performs well under the most optimistic model.

## 9. Information gain versus operational value

Expected information gain is not the only useful objective. A mission may value:
- Probability of detecting a hazardous event.
- Probability of locating it within a safety radius.
- Reduction in uncertainty about a specific resource target.
- Time to first useful observation.
- Network survival probability.
- Science return per kilogram, watt, communication bit or deployment hour.
- Resilience to a station loss.
- Ability to localize a source before it becomes dangerous.

A multi-objective objective may be:

`U(D)=w_1 I_{source}(D)+w_2 I_{structure}(D)+w_3 P_{detect}(D)-w_4 C_{mass}(D)-w_5 C_{power}(D)-w_6 R_{failure}(D)`

This is a design template, not a universal physical law. Weights and units must be declared; avoid adding incomparable metrics without normalization or decision analysis.

## 10. Rotational seismology fundamentals

A seismic wavefield produces both translational displacement/velocity/acceleration and rotational motion. For small rotations, angular velocity is related to the antisymmetric part of the displacement-gradient tensor. Rotational measurements are not simply a second copy of translational channels; they constrain spatial variation and local wavefield kinematics.

The six measured ground-motion degrees of freedom are:
- Three orthogonal translations (x, y, z).
- Three rotations about orthogonal axes.

A six-component sensor may report translation and rotation in different physical units and with distinct transfer functions, noise floors, bandwidths and calibration. Do not combine them into one untyped vector without preserving units and sensor response.

## 11. What rotational measurements add

Joint translation and rotation can:
- Improve characterization of wave propagation direction and polarization.
- Help distinguish wave types and separate surface/body-wave energy.
- Constrain local apparent phase velocity and wavefield gradients.
- Improve source characterization and some inverse problems.
- Support rotational ground-motion hazard studies for structures.
- Measure long-period rotational/tidal response where sensitivity permits.
- Provide local spatial-gradient information without a large array, subject to sensor sensitivity and coupling.
- Improve interpretation of complex wavefields near interfaces and heterogeneous terrain.

The 2020 six-DoF processing review discusses wavefield characterization, separation, reconstruction and inversion benefits [3]. A 2024 review summarizes rotational sensors and recorded applications [4]. A 2025 GJI article describes potential applications of single-station 6C observations including wavefield separation, reconstruction, ground-roll removal, localization and S-wave velocity inversion [8].

## 12. Direct rotational sensors

Technologies include:
- Ring laser gyroscopes.
- Fiber-optic gyroscopes.
- Mechanical rotational seismometers.
- Other optical interferometric rotation sensors.
- Specialized MEMS or emerging compact designs, subject to sensitivity and stability constraints.

Important performance parameters:
- Rotation-rate self-noise and bandwidth.
- Scale factor and linearity.
- Bias stability and drift.
- Cross-axis sensitivity.
- Thermal sensitivity.
- Dynamic range and clipping.
- Shock and vibration survival.
- Power and warm-up requirements.
- Size, mass and deployment complexity.
- Calibration and orientation knowledge.

A sensor that measures rotations well at high frequencies may not be appropriate for long-period planetary tides. Conversely, a very sensitive long-period sensor may saturate under impulsive impacts or require difficult thermal control.

## 13. Array-derived rotation and spatial gradients

Rotational motion can be estimated indirectly from a sufficiently dense array of conventional 3C seismometers by computing spatial derivatives of translational ground velocity. The six-DoF review details Taylor-expansion approaches and comparisons with direct ring-laser measurements [3].

The approximation requires the wavefield to vary smoothly over the array and the local subsurface to be sufficiently homogeneous for the spatial-gradient estimate. It is vulnerable to:
- Sparse or poorly shaped arrays.
- Near-receiver heterogeneity.
- Different sensor-ground coupling.
- Orientation and response mismatch.
- Timing error.
- Non-plane-wave arrivals.
- Strong curvature or rapidly varying wavefield.
- Strain-rotation coupling from local heterogeneity.

Array-derived rotation is an estimate with uncertainty, not a direct measurement. Preserve it as a separate product with the geometry and gradient-fit residuals.

## 14. Planetary 6DoF development and PIONEERS

The PIONEERS study describes development of a six-degree-of-freedom motion sensor for Solar System applications, with a high-performance prototype combining a very-broadband translational seismometer and fiber-optic rotation sensing [5]. The paper discusses target self-noise levels and frequency bands for high-performance and compact concepts, while making clear that the instruments are under development.

This is a strong planetary design precedent, but the project should not be represented as flight-qualified. Mission qualification must separately demonstrate:
- Launch vibration/shock survival.
- Landing/deployment survival.
- Thermal cycling.
- Vacuum and dust compatibility.
- Radiation tolerance.
- Long-duration drift.
- Calibration stability.
- Power and data budgets.
- Mechanical coupling to the planetary surface.

## 15. Rotational signals and planetary tides

Long-period tidal deformation can create translational tilt and rotational effects. A six-DoF station may jointly observe seismic waves and slow planetary deformation, but separating true rotation from tilt, thermal drift and platform motion is essential.

Potential targets include:
- Solid-body tidal deformation.
- Ice-shell flexure.
- Ocean loading and shell-ocean coupling.
- Fault-zone strain and stress changes.
- Local rotational effects near impacts or landslides.
- Planetary normal modes and long-period free oscillations.

The PIONEERS work explicitly targets rotation and tides in the Solar System [5]. A planetary model must calculate expected tidal forcing from ephemerides and interior response, while sensor interpretation retains uncertain coupling and local tilt.

## 16. Planet-specific network strategies

### Moon
A sparse global network can constrain deep interior and global modes, while local arrays and 6DoF instruments support lava-tube, fault and regolith studies. Thermal moonquakes provide recurring sources but have frequency limitations for deep shallow-structure imaging. Lunar dust, thermal cycling, long nights and deployment stability influence station design. The 2026 lava-tube study identifies 6DoF as promising but notes that current terrestrial sensor size, weight and sensitivity are unsuitable for celestial deployment; a dedicated planetary sensor is under development [6].

### Mars
InSight demonstrated the value and limitations of a single high-quality station. A multi-station network would improve event location and structural constraints, but lander deployment, wind/pressure coupling, thermal changes and station installation remain critical. A combination of one or more long-period anchors and regional/mobile units may be more realistic than a dense global array.

### Venus
Harsh thermal conditions and dense atmosphere constrain station lifetime and communication. A network may need a few highly survivable stations, short-duration synchronized deployments or relays. Atmospheric pressure/wind sensing is essential for seismic source and noise discrimination.

### Europa and Enceladus
A small number of well-coupled stations could monitor tidal crack activity, ice-shell structure and ocean coupling. Spatial coverage is likely limited; combine seismology with plume, thermal, gravity and orbital observations. Rotational/tidal sensors may add value but need long-term thermal and mechanical stability.

### Titan
A dense atmosphere and low gravity create unique atmospheric and surface coupling. Seismic stations may need to be distributed across geologic provinces, coastlines and cryovolcanic candidates. Mobility can improve access but creates coupling and timing problems.

### Small bodies
A conventional large array may be infeasible. Use multi-sensor landers, multiple penetrators, tethered nodes or mobile hopping units if mission design permits. 6DoF may be valuable where the sensor can be anchored and where rotational motion is large relative to noise. Granular contact, low gravity and body shape dominate coupling.

## 17. Adaptive deployment and mobile observatories

Adaptive deployment changes the network after new observations. A rover or mobile platform can move a station to:
- Reduce a large source-location uncertainty region.
- Add a missing azimuth.
- Increase aperture for a target depth.
- Sample a suspected fault or geological boundary.
- Improve source illumination for passive interferometry.
- Separate competing structural hypotheses.
- Establish a reference station away from a noisy lander.

The deployment decision should be based on expected information gain after accounting for travel, anchoring, power, communications, risk and the loss of the previous station location. A mobile station is not a free additional sensor: moving it removes prior coverage, introduces downtime and changes coupling.

## 18. Sequential network planning

Use a staged mission:
1. Deploy a robust reference station.
2. Collect baseline noise and environmental climatology.
3. Estimate likely source regions and initial structure.
4. Identify the largest uncertainty that can be reduced with another station.
5. Simulate candidate deployments and compare EIG, robustness and operational cost.
6. Deploy the next station or sensor type.
7. Recalibrate and establish new station epoch.
8. Recompute network geometry and uncertainty.
9. Repeat only when expected benefit exceeds cost and risk.

This avoids precommitting all stations to a geometry based on a weak prior. It also supports exploration gameplay: the player discovers a region, gathers initial measurements and chooses a useful next deployment site.

## 19. Communications, clock synchronization and data architecture

A network requires common timing. Clock drift and synchronization errors can bias phase, beamforming, correlation and source location. Each station should preserve:
- Local clock source and epoch.
- Estimated offset/drift and uncertainty.
- Synchronization method and last successful sync.
- Holdover behavior during communication loss.
- Time correction history.
- Data packet sequence and missing intervals.

Planetary distances, relay orbits, power cycles and communication windows may prevent continuous synchronization. Use stable local clocks and post-hoc timing estimation where appropriate. Never rewrite raw timestamps without preserving the original clock record.

## 20. Reliability, redundancy and fault tolerance

Station failure may arise from power loss, thermal damage, dust, impact, communication failure, sensor saturation, burial, tilt or loss of coupling. Design should include:
- Redundant coverage for high-priority targets.
- Spare sensors or replaceable modules.
- Independent power and communication paths where feasible.
- Local storage and delayed transmission.
- Health telemetry and calibration checks.
- Graceful degradation when a station fails.
- Re-optimization after loss.
- A distinction between station offline, sensor degraded, data unavailable and station physically destroyed.

Redundancy should be evaluated by posterior degradation under station loss, not simply by duplicate station count.

## 21. Multi-phenomenology networks

Seismic stations gain interpretive value when paired with environmental and geophysical instruments:
- Barometers and wind sensors for atmospheric coupling.
- Thermometers and heat-flow probes for thermal cracking and drift.
- Tiltmeters and strainmeters for slow deformation.
- Magnetometers for magnetic transients and crustal context.
- Infrasound microphones for atmospheric sources.
- Hydrophones for ocean or subsurface liquid environments.
- Radar and gravimetry for complementary structure.
- Electrical/conductivity sensors for fluid/brine/melt constraints.
- Cameras and thermal imagers for surface context.

The 2025 OED framework explicitly considers diverse sensor modalities and uncertainty-aware monitoring [1]. Data fusion must model correlated errors and shared physical causes. A barometer and seismometer responding to the same storm are not independent evidence of a tectonic event.

## 22. Calibration, orientation and station coupling

A high-quality network requires station-level metadata:
- Axis orientation and uncertainty.
- Rotation-sensor alignment.
- Sensor response and calibration epochs.
- Coupling stiffness/damping and installation condition.
- Burial/anchoring depth and contact geometry.
- Temperature and thermal gradients.
- Local site response.
- Platform mechanical transfer function.
- Clock calibration and timing error.

Orientation errors mix components and can corrupt polarization, rotation and array-derived gradients. Coupling differences can mimic spatial wavefield gradients. Use repeated calibration events, known local excitations where safe, environmental sensors and cross-station consistency.

## 23. Data products and network quality metrics

Recommended metrics:
- Event detection probability by source class and location.
- Median and tail source-location error.
- Posterior uncertainty volume for source location.
- Azimuthal gap and depth resolution.
- Path coverage and crossing-angle distribution.
- Frequency-dependent station-pair coherence.
- EIG per station and per deployment cost.
- Robust EIG under prior/model scenarios.
- Network performance after station failure.
- 6DoF component self-noise and cross-axis leakage.
- Array-gradient residual and rotation-estimation uncertainty.
- Station uptime, clock uncertainty and data completeness.
- Long-term calibration drift.

Avoid one overall “network quality” score unless its components and weights remain inspectable.

## 24. Proposed Seedrift architecture

These are proposed contracts, not existing runtime classes.

### SeismicNetworkDesignService
Defines target quantities, candidate station sites, constraints, priors and design objective.

### SeismicArrayGeometryModel
Stores station coordinates, baseline vectors, aperture, spacing, azimuthal gaps and path coverage.

### SeismicInformationGainEstimator
Predicts posterior uncertainty reduction for candidate network designs and sensor types.

### AdaptiveObservatoryPlanner
Selects the next station deployment or relocation under science, cost, risk and power constraints.

### SeismicStationRoleRegistry
Assigns anchor, regional, local, mobile, reference and multi-phenomenology roles.

### SeismicStationHealthService
Tracks station uptime, calibration, clock, coupling, thermal state, communication and fault status.

### RotationalSeismologyService
Processes direct rotational channels, calibrates angular response and estimates rotational ground motion.

### SixComponentObservationService
Combines typed three-axis translation and three-axis rotation records with independent units, response and quality.

### ArrayGradientEstimator
Estimates spatial wavefield gradients and array-derived rotations with geometry and model-error diagnostics.

### PlanetaryTidalDeformationService
Predicts tide-related forcing and expected deformation using ephemerides and interior response models.

### NetworkResilienceAnalyzer
Evaluates coverage and uncertainty after station failure, data loss or communication interruption.

### ObservatoryDeploymentCoordinator
Coordinates robotic site selection, deployment, anchoring, calibration and station epoch transitions.

### SeismicNetworkArchive
Stores design alternatives, objective values, deployment history, calibration, network topology and observation provenance.

## 25. Data contracts

**StationCandidate:** candidate_id, coordinate_frame, position, terrain_access, site_noise_prior, coupling_prior, hazard_exposure, power_cost, communication_cost, deployment_cost, allowed_sensor_types.

**NetworkDesign:** design_id, target_quantities, prior_model_id, candidate_sites, selected_stations, station_types, sensor_fidelity, objective_definition, constraints, expected_information_gain, robustness_score, optimizer_version.

**ArrayGeometry:** network_id, station_ids, baseline_matrix, aperture, spacing_distribution, azimuthal_coverage, path_coverage, wavelength_band, geometry_quality.

**SixComponentRecord:** station_id, epoch, translation_xyz, rotation_xyz, translation_units, rotation_units, response_ids, orientation, clock_uncertainty, calibration_epoch, quality_flags.

**RotationEstimate:** source_type (direct or array-derived), rotation_xyz, uncertainty, array_geometry_id, gradient_fit_residual, plane_wave_assumption, coupling_correction, processing_recipe.

**DeploymentEvent:** station_id, prior_position, new_position, relocation_reason, deployment_time, anchoring_state, calibration_state, downtime, risk and mission resource use.

**NetworkHealthSnapshot:** network_id, online stations, degraded stations, failed stations, clock quality, coverage, current posterior uncertainty and recommended action.

## 26. Integrated experiment scenarios

1. **Lunar global anchor network:** a small set of long-period stations constrains global structure and normal modes; regional uncertainties remain visible.
2. **Lunar lava-tube local array:** a compact dense array and 6DoF node jointly constrain shallow S-wave structure and roof thickness.
3. **Mars multi-station deployment:** a reference station plus mobile units improves event localization while wind and lander noise are modeled.
4. **Europa tidal observatory:** 6DoF and tilt/strain instruments monitor tidal flexure and ice-shell cracking.
5. **Enceladus plume region:** adaptive placement shifts a station toward the region with greatest expected information about plume-associated seismicity.
6. **Titan coastal transect:** stations span shoreline, sedimentary basin and upland geology to distinguish local structure from atmospheric forcing.
7. **Venus short-lifetime network:** station placement maximizes robust science return under uncertain survivability and narrow communication windows.
8. **Small-body multi-lander array:** several landers provide sparse baselines; local 6DoF measurements help compensate for limited aperture.
9. **Source-location ambiguity:** an optimizer places a new station where it most reduces a two-lobed posterior, not at the nearest convenient site.
10. **Station loss:** network resilience analysis recomputes coverage and recommends a replacement or mobile relocation.
11. **Rotational sensor drift:** direct rotation appears inconsistent with array-derived estimates; calibration and coupling uncertainty prevent false geology updates.
12. **Array-gradient failure:** near-station heterogeneity violates plane-wave assumptions; the system flags array-derived rotation as unreliable.
13. **Clock synchronization outage:** stations retain local time and uncertainty; post-hoc timing estimation preserves data usability.
14. **Correlated sensor errors:** two nearby stations share platform vibration; OED discounts redundant information.
15. **Adaptive deployment after discovery:** initial seismic data reveal a likely fault; a rover moves a station to improve cross-fault ray coverage.
16. **Multi-objective trade-off:** the best design for source localization differs from the best for deep structure; the mission selects a Pareto compromise.
17. **Tidal versus seismic signal:** long-period rotation is compared with predicted ephemeris forcing and local thermal drift.
18. **Active/passive hybrid array:** a controlled source calibrates local structure; passive stations continue long-term monitoring.

## 27. Failure modes and safeguards

- **Uniform-spacing fallacy:** compare against target-specific information gain.
- **Prior overconfidence:** include alternative source and velocity models.
- **Geometry-only score:** include noise, attenuation, response and clock uncertainty.
- **False station independence:** model correlated measurement errors.
- **Overlapping coverage:** quantify marginal information, not station count.
- **Rotational sensor drift:** preserve bias and thermal calibration.
- **Axis misalignment:** calibrate orientation and cross-axis response.
- **Array-derived rotation overclaim:** store plane-wave/homogeneity assumptions and fit residuals.
- **Incompatible units:** type translational and rotational channels separately.
- **Mission relocation optimism:** account for downtime and loss of previous geometry.
- **Over-optimization:** test robustness under plausible model misspecification.
- **Single metric collapse:** retain Pareto alternatives and individual metrics.
- **Network fragility:** evaluate station-loss scenarios.
- **Tidal/tilt confusion:** model gravity, tilt and thermal effects explicitly.
- **False certainty from dense local array:** local aperture does not guarantee global depth coverage.

## 28. Deterministic scheduling and performance

Network design and OED can be expensive. Do not optimize all possible station layouts every frame. Use:
- Precomputed candidate sites and geometry.
- Incremental marginal-information estimates.
- Cached travel-time and sensitivity kernels.
- Bounded source ensembles.
- Hierarchical candidate filtering.
- Fixed maximum optimizer iterations.
- Stable deterministic tie-breaking.
- Explicit mission triggers for redesign.
- Background batch processing with work budgets.
- Separate operational station scheduling from scientific inversion.

For gameplay-scale fidelity, Tier 0 can show planned stations and static coverage; Tier 1 can evaluate geometric metrics; Tier 2 can estimate source-location uncertainty with reduced travel-time models; Tier 3 can use Bayesian EIG for local missions; Tier 4 can model rotational and full-waveform products offline or in mission-resolution windows.

## 29. Validation strategy for future implementation

This is a proposed validation plan, not a claim that tests were run.

1. Compare uniform, random and optimized networks on identical synthetic source distributions.
2. Verify EIG improves the declared target quantity, not unrelated metrics.
3. Perturb prior source distributions and velocity models; quantify robustness.
4. Inject correlated station timing/noise errors.
5. Simulate station loss and measure posterior degradation.
6. Test azimuthal gaps, depth resolution and crossing-ray coverage.
7. Verify station spacing against wavelength and aliasing tests.
8. Compare direct 6DoF rotation with array-derived rotation in a homogeneous plane-wave field.
9. Add heterogeneity, coupling differences and orientation errors; confirm uncertainty expands.
10. Verify translational and rotational channels preserve physical units and independent response.
11. Test tidal signals against tilt and thermal drift confounders.
12. Verify adaptive deployment includes relocation downtime and previous-coverage loss.
13. Reproduce identical design from saved priors, candidate sites and algorithm versions.
14. Benchmark optimizer cost and station-pair growth under maximum network size.

## 30. Implementation dependency order

1. Define target quantities, priors and network objective contracts.
2. Establish station candidate, coordinate, clock, calibration and health records.
3. Build baseline geometry metrics and uniform/random comparison designs.
4. Add reduced travel-time and detection likelihood models.
5. Add expected information gain for source location.
6. Add robust scenario ensembles and station-failure analysis.
7. Add multi-objective constraints for mass, power, communication and deployment.
8. Add adaptive station placement and relocation records.
9. Add direct rotational sensor response and calibration records.
10. Add six-component typed observations.
11. Add array-gradient and array-derived rotation estimates with uncertainty.
12. Integrate tides, active/passive surveys and planetary interior models.
13. Add mission-level network optimization and long-term archive visualization.

Do not begin by implementing a complex global optimizer or high-fidelity 6DoF sensor simulation before station records, priors, target metrics and uncertainty are explicit.

## 31. Further research pipeline

- Planetary seismic station coupling, anchoring, burial and deployment mechanics.
- Planetary seismometer thermal design, radiation tolerance and long-term calibration.
- Rotational seismology for ice-shell flexure, tidal deformation and planetary normal modes.
- Six-component source inversion and wavefield separation.
- Seismic network topology under relay, power and communication constraints.
- Autonomous event-triggered station scheduling and adaptive duty cycling.
- Multi-sensor Bayesian fusion across seismic, infrasound, pressure, gravity, magnetic and thermal data.
- Global normal-mode network design for planetary interior structure.
- Seismic source localization under sparse arrays and uncertain velocity models.
- Robotic station relocation and penetrator/lander cooperative networks.
- Network design for impact monitoring, volcanic activity and cryoseismic hazards.
- Joint active/passive survey design using expected information gain.

## 32. Selected scientific references

1. Callahan, J. et al. (2025). “Analysis and optimization of seismic monitoring networks with Bayesian optimal experimental design.” *Geophysical Journal International*, 240(3), 1802–1824. https://doi.org/10.1093/gji/ggae458
2. “The influence of variations in prior information and design criteria on optimal designs of seismic source location surveys.” *Geophysical Journal International* (2026), 247(1), ggag301. https://doi.org/10.1093/gji/ggag301
3. Sollberger, D. et al. (2020). “Seismological Processing of Six Degree-of-Freedom Ground-Motion Data.” *Sensors*, 20(23), 6904. https://doi.org/10.3390/s20236904
4. Kurzych, A. T. & Jaroszewicz, L. R. (2024). “A Review of Rotational Seismology Area of Interest from a Recording and Rotational Sensors Point of View.” *Sensors*, 24(21), 7003. https://doi.org/10.3390/s24217003
5. “PIONEERS: a 6DoF motion sensor to measure rotation and tides in the Solar System.” *Earth, Planets and Space* (2023). https://doi.org/10.1186/s40623-023-01951-z
6. Keil, S. et al. (2026). “Evaluating Seismic Ambient Noise Techniques for Imaging Lava Tubes on the Moon.” *Journal of Geophysical Research: Planets*, 131(4), e2025JE009576. https://doi.org/10.1029/2025JE009576
7. Dia, B. M. et al. (2024). “Greedy selection of optimal location of sensors for uncertainty reduction in seismic moment tensor inversion.” *Journal of Computational Physics*, 519, 113431. https://doi.org/10.1016/j.jcp.2024.113431
8. “A wavefield separation method using single-station six-component seismic measurements.” *Geophysical Journal International* (2025), 246(1), ggag185. https://doi.org/10.1093/gji/ggag185
9. “Advances in 6C seismology: Applications of combined translational and rotational motion measurements in global and exploration seismology.” *Geophysics* (2018). https://doi.org/10.1190/geo2017-0570.1
10. Long, Q., Motamed, M. & Tempone, R. (2015). “Fast Bayesian optimal experimental design for seismic source inversion.” *Computer Methods in Applied Mechanics and Engineering*, 291, 123–145. https://doi.org/10.1016/j.cma.2015.03.021
11. Strutz, D. & Curtis, A. (2025). “Near-real-time design of experiments for seismic monitoring of volcanoes.” *Seismica*, 4(1). https://doi.org/10.26443/seismica.v4i1.1391

## 33. Conclusions and Seedrift design decisions

1. Network geometry must be optimized for explicit target quantities, not assumed universal uniform coverage.
2. Expected information gain provides a principled way to compare station locations, sensor types and fidelity under uncertainty.
3. Priors, velocity-model uncertainty, attenuation and correlated errors can materially change optimal layouts.
4. A hierarchical network of global anchors, regional arrays, local dense arrays, mobile nodes and reference stations is more adaptable than a single uniform pattern.
5. Direct rotational sensors add three angular components to conventional three-axis translation; 6DoF can improve local wavefield information but brings sensitivity, calibration and deployment costs.
6. Array-derived rotation is useful but depends on spatial sampling, wavefield smoothness, homogeneity and coupling correction.
7. PIONEERS demonstrates planetary 6DoF development, not flight-qualified hardware.
8. Adaptive deployment must include relocation downtime, power, communication, anchoring risk and loss of prior coverage.
9. Network health, station failure and timing uncertainty belong in the scientific model.
10. Research/design guidance only; no runtime code, gameplay systems, tests, audits or validation were changed or run.

**Core recommendation:** treat a planetary observatory as an adaptive information-gathering network. Optimize geometry and sensor diversity against explicit geological questions, use six-component sensing where its added information justifies its engineering cost, and preserve uncertainty, calibration and network history throughout the mission.
