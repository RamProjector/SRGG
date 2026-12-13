# Seedrift Active-Source Planetary Geophysics, Controlled Seismic Calibration, Artificial Impactors, Seismic Profiling and Subsurface Exploration Research — 2026-12-02

**Date:** 2026-12-02  
**Repository:** `RamProjector/SRGG`  
**Target branch:** `feature/biome-ground-cover-instancing`  
**Status:** research and architecture guidance only; no runtime implementation claimed.

## 1. Scope and central conclusion

This research examines deliberate generation of seismic and elastic waves to investigate planetary surfaces, crusts, ice shells, buried interfaces, regolith, fractured rock, voids, aquifers, magma bodies and ocean boundaries. It covers controlled impulses, mechanical impacts, instrumented hammers, weight drops, vibratory sources, explosive sources as historical/scientific examples, artificial impactors, active reflection/refraction, surface-wave analysis, tomography, borehole and crosshole methods, calibration, robotic deployment, survey design, inversion, uncertainty and planetary mission constraints.

The core conclusion is that active-source geophysics is an experiment, not merely an effect. It requires a known source signature, accurately timed source and receiver positions, a characterized instrument response, an appropriate survey geometry, a physical propagation model and an inversion whose resolution is reported honestly. An artificial impact or hammer strike is useful only if its source coupling and repeatability are understood.

The proposed Seedrift architecture should separate:
1. experiment design and target hypotheses;
2. source actuator and source-ground coupling;
3. elastic wave propagation through the planetary body;
4. receiver deployment, coupling and calibration;
5. waveform acquisition and quality control;
6. processing, imaging and inversion;
7. geological interpretation and uncertainty;
8. mission operations, energy budgets and experiment safety.

No universal source or survey method is suitable for all planets. A hammer on compact regolith, a vibratory plate on competent rock, an impactor on an icy shell and an active seismic experiment inside a borehole produce different wavefields and have different operational limits.

## 2. Why controlled sources matter

Natural seismicity is valuable but intermittent, spatially biased and often poorly constrained in source time, location and mechanism. Controlled sources add known excitation times and approximate source locations, allowing travel times and waveforms to be compared across repeatable experiments.

Active methods can:
- estimate shallow layer thickness and elastic velocities;
- identify bedrock, regolith and sediment interfaces;
- map fractures, faults, voids and buried blocks;
- constrain ice-shell thickness and internal layering;
- estimate stiffness and mechanical competence;
- characterize site response and sensor coupling;
- calibrate or cross-check passive seismic instruments;
- test propagation models before interpreting natural events;
- support landing-site engineering and resource prospecting.

Active surveys generally trade operational effort and energy for improved control of the source. They do not automatically provide a unique subsurface image: many different velocity, density, attenuation and interface models can explain similar data.

## 3. Historical planetary precedent: Apollo active seismic experiments

### 3.1 Apollo 14 and 16 Active Seismic Experiment

Apollo 14 and 16 deployed linear arrays of three vertical geophones, with nominal separations of approximately 45.7 m. Astronauts used a thumper containing small initiator charges at a sequence of locations. Larger explosive charges could be launched from a mortar package and triggered after crew departure. The experiments were designed to investigate local lunar structure rather than the whole Moon.

The geometry, limited number of receivers, source failures and operational constraints are important design lessons. Apollo 14 did not successfully fire every planned thumper shot. A simulation must represent failed shots and incomplete acquisition rather than assume every scheduled source fires.

### 3.2 Apollo 17 Lunar Seismic Profiling Experiment

Apollo 17 used four geophones in a triangular arrangement and eight explosive packages at distances extending kilometres from the station. The geometry improved azimuthal sampling relative to the earlier linear arrays. After the active shots, the station continued operating as a passive seismic instrument.

This illustrates a powerful mission pattern: one deployment can support active characterization, then transition to passive monitoring. The source package should be treated as a finite mission resource, while receivers and archives persist.

### 3.3 What Apollo demonstrates—and does not

Apollo proves that controlled seismic excitation and geophone recording are feasible on an airless planetary surface. It does not provide a universally transferable source coupling model for all regoliths, nor does a sparse line array uniquely resolve arbitrary three-dimensional structure. Lunar scattering, low attenuation in some materials, regolith layering and instrument characteristics affect interpretation.

### 3.4 Legacy data as a research asset

Apollo active-seismic waveforms remain useful for modern reanalysis. Recent work has revisited Apollo ASE data using compressive-sensing ideas and lunar-analogue measurements. Seedrift should preserve experiment metadata and raw waveform lineage so future processing methods can reinterpret historical surveys without altering original observations.

## 4. Source families and their physical signatures

### 4.1 Instrumented hammer

A hammer or drop-hammer source produces a short impulse. Its actual force-time history depends on hammer mass, impact velocity, tip geometry, contact stiffness, substrate, operator/actuator consistency and rebound. The nominal hammer energy is not equal to seismic energy coupled into the ground.

Advantages:
- compact and relatively simple;
- repeatable with an instrumented actuator;
- useful for shallow surveys and calibration;
- no energetic consumable required.

Limitations:
- limited source energy and penetration;
- contact mechanics vary with substrate;
- high-frequency content can be attenuated rapidly;
- impulsive source signature may vary shot to shot.

A planetary robotic hammer should measure impact acceleration, contact force where possible, actuator state and source timing. A force sensor is preferable to assuming a fixed impulse from commanded motor motion.

### 4.2 Weight drop

A mass is lifted and released onto a plate or ground contact. Potential energy (mgh) is an upper bound on available mechanical energy before losses; the energy transmitted into seismic waves is smaller and site dependent.

A weight-drop source can be scaled by mass and height, but repeated impacts may compact or fracture the source patch. The ground state after each shot may therefore differ.

### 4.3 Vibratory source

A controlled vibrator applies a known time-varying force through a baseplate or coupling foot. A sweep (chirp) distributes energy over a selected frequency band. Cross-correlation or deconvolution compresses the long transmitted signal into an interpretable response.

Advantages include repeatability, controlled bandwidth, long-duration energy delivery and the ability to stack repeated sweeps. Limitations include actuator nonlinearity, baseplate slip, limited force, reaction-mass requirements and coupling difficulties on rough terrain.

### 4.4 Piezoelectric and electromagnetic actuators

Compact actuators can generate repeatable high-frequency excitation for instrument calibration or small-scale material tests. Their force and displacement ranges are limited; mechanical coupling and resonance can dominate the delivered waveform.

### 4.5 Explosive sources

Historical lunar experiments used explosive charges. They can generate strong impulsive wavefields but introduce safety, contamination, mass, mission-approval and irreversible site-disturbance concerns. This research treats them as scientific precedents and source-physics categories, not as a recommendation for hazardous operational design. For Seedrift's general-purpose exploration simulation, non-explosive controlled sources should be the default; any exceptional energetic source would require a separately authored mission constraint and risk model.

### 4.6 Artificial impactors

A released impactor converts kinetic energy into shock, excavation, heat, ejecta and seismic waves. Only a fraction becomes seismic energy, and the coupling efficiency depends on impact velocity, angle, projectile/target properties, porosity, gravity, atmosphere and impact regime.

An impactor is not a calibrated hammer. Its source-time function and effective seismic coupling are uncertain, and impact damage can alter the medium. Impact-generated seismic experiments should reuse the planetary impact physics and event lineage rather than create an unrelated energy source.

### 4.7 Natural and opportunistic sources

Rover wheel drops, robotic arm taps, lander deployment mechanisms, thermal-probe hammering and known spacecraft impacts can provide useful excitation. Their source signatures may be imperfect but can still constrain local structure if timing, geometry and mechanical state are recorded.

## 5. Source mechanics and source-ground coupling

### 5.1 Energy partition

For an actuator, distinguish electrical or chemical input energy, actuator mechanical work, source contact energy, elastic wave energy, frictional heating, plastic deformation, compaction, fracture and residual kinetic energy. These terms must not be conflated.

For a drop source:
\[
E_{potential}=mgh
\]
is the gravitational potential energy before release. It is not the seismic energy. A source coupling efficiency may be represented as a calibrated, condition-dependent fraction, but it should carry uncertainty and never be assumed constant across materials.

### 5.2 Impulse and force-time history

The source impulse is:
\[
J=\int_{t_0}^{t_1}F(t)\,dt
\]
where (F(t)) is contact force. Two sources with equal total impulse can have different frequency spectra because their force-time histories differ.

### 5.3 Contact mechanics

Contact stiffness, damping, tip shape, roughness, grain rearrangement, local slope and source-foot slip determine the actual wavelet. A rigid tip on bedrock is not equivalent to a plate resting on loose granular soil.

### 5.4 Source radiation pattern

The source geometry and force direction determine the wavefield radiation pattern. A vertical impact, horizontal shear actuator and expanding explosive source excite different combinations of P, S and surface waves. Source mechanism should be part of the experiment record.

### 5.5 Nonlinear and evolving source patches

Repeated shots can compact loose regolith, break crusts, loosen grains or change contact stiffness. Source repeatability therefore depends on the history of the source patch. The simulation should track source footprint state and avoid assuming identical wavelets after arbitrary repeated impacts.

## 6. Source signature, timing and calibration

### 6.1 Source signature

The source signature is the time-dependent force or equivalent excitation delivered to the medium. A commanded waveform is not necessarily the delivered waveform. Instrumented force, acceleration, actuator current, displacement and contact state provide estimates of the actual source.

### 6.2 Timing

Source and receiver clocks must share a common time base or have measured offsets. Timing uncertainty maps into travel-time uncertainty and can bias inferred velocity and depth. Record command time, actuator start, contact time, source peak, receiver sample time and clock uncertainty separately.

### 6.3 Repeatability

Repeat shots can be stacked to improve signal-to-noise only when the source signature, receiver coupling and subsurface state are sufficiently stable. If source amplitudes differ, normalize using measured source signatures rather than arbitrary trace scaling.

### 6.4 Calibration experiment

A calibration source should excite known frequency bands and amplitudes. Compare the commanded input, measured actuator output, near-source reference sensor and remote receivers. Calibration validates the entire source-to-ground-to-sensor chain, not just the electronics.

### 6.5 Instrument response separation

The recorded trace is the combination of source signature, propagation Green's function, site/coupling response, instrument transfer function and noise. Deconvolving an assumed source wavelet from a trace is unsafe if the source response is unknown or nonstationary.

### 6.6 Source monitor

Proposed source-monitor metadata:
- source identity and actuator version;
- source position and orientation;
- command waveform and command time;
- measured force/acceleration/displacement;
- contact duration and rebound;
- source energy budget;
- source-ground coupling estimate;
- local substrate state;
- calibration revision;
- timing uncertainty;
- shot success/failure and quality flags.

## 7. Elastic wave physics required for active surveys

### 7.1 P and S waves

P waves involve compressional deformation and generally arrive first in ordinary solid materials. S waves involve shear deformation and do not propagate through ideal fluids. Their velocities depend on density and elastic moduli:
\[
V_P=\sqrt{\frac{K+4\mu/3}{\rho}},\qquad
V_S=\sqrt{\frac{\mu}{\rho}}
\]
where (K) is bulk modulus, (mu) shear modulus and (ho) density.

### 7.2 Surface waves

Rayleigh and Love waves are sensitive to near-surface shear structure and can be used to estimate shear-wave velocity profiles. Their dispersion—the variation of phase/group velocity with frequency—contains depth information.

### 7.3 Reflection and transmission

At an interface, incident energy is partitioned into reflected and transmitted waves according to impedance contrast, incidence angle, mode conversion and interface properties. Strong contrast does not guarantee a simple reflector: roughness, fractures, gradational boundaries and scattering can broaden or obscure arrivals.

### 7.4 Attenuation and dispersion

Intrinsic attenuation converts wave energy into heat; scattering redistributes energy. Frequency-dependent attenuation changes waveform shape and limits depth/resolution. An inversion that assumes a lossless medium can misinterpret amplitude decay as geometry or material contrast.

### 7.5 Anisotropy and fractures

Layering, aligned cracks, crystal fabrics and stress fields can make velocities direction-dependent. A single isotropic velocity model can bias depth and orientation estimates. Multi-azimuth acquisition is valuable where feasible.

### 7.6 Porous and granular media

Regolith and sediments exhibit contact stiffness, compaction, porosity, grain-size and pressure dependence. Effective elastic properties may vary with confining stress, temperature, ice content and fluid saturation. A single fixed velocity per biome is not adequate for detailed exploration.

## 8. Survey geometries

### 8.1 Common-source gather

One source excites the medium while many receivers record the wavefield. Useful for comparing arrival times and amplitudes across offset.

### 8.2 Common-receiver gather

Multiple sources illuminate one receiver from different positions. This helps evaluate source repeatability, directional sensitivity and lateral changes.

### 8.3 Linear profile

A line of receivers and multiple source offsets supports refraction, reflection and surface-wave methods. It is operationally simple but has limited cross-line resolution and can miss three-dimensional structure.

### 8.4 Split-spread and end-on layouts

Sources placed at both ends or around a receiver array improve offset coverage and can help constrain velocity and geometry. Survey design should include enough near and far offsets for the intended depth range.

### 8.5 2D and 3D arrays

Cross-line receiver geometry improves azimuthal sampling and can reduce ambiguity from out-of-plane structures. A 3D survey costs more deployment time, power and data volume.

### 8.6 Sparse and irregular arrays

Planetary terrain, boulders, slopes, cliffs and rover access constrain regular spacing. Randomized or compressive-sensing acquisition can recover useful information with fewer source/receiver positions under suitable sparsity and model assumptions. It does not guarantee success for arbitrary geology.

### 8.7 Borehole and crosshole layouts

A source or receiver in a borehole can improve coupling and access deeper structures. Crosshole travel times constrain velocity between boreholes; vertical seismic profiling records waves along a borehole. These methods require drilling, borehole stability, thermal control and contamination management.

## 9. Seismic refraction and first-arrival tomography

### 9.1 Principle

Refraction surveys use travel times of direct and critically refracted arrivals. A fast layer beneath a slower layer can support head waves that travel along the interface and radiate energy back to the surface.

### 9.2 First-arrival picking

Arrival picking estimates the onset of a wave at each receiver. Low signal-to-noise, overlapping phases, source uncertainty and scattering create pick uncertainty. Automated picks must retain confidence and allow manual review.

### 9.3 Travel-time inversion

A simplified travel-time prediction is:
\[
t=\int_{path}\frac{ds}{v(\mathbf{x})}
\]
where (v(\mathbf{x})) is spatially varying wave speed. Tomography adjusts a velocity model to reduce travel-time residuals, subject to regularization and data coverage.

### 9.4 Depth and velocity ambiguity

A long travel time can reflect a slower path, a longer path, a deeper interface or source/receiver timing error. Multiple source offsets and independent constraints are needed to separate these possibilities.

### 9.5 Hidden low-velocity layers

Conventional refraction can fail to detect a low-velocity layer beneath a faster layer because first arrivals may bypass it. This is a major limitation in layered regolith, sediment and weathered crust. Reflection, surface waves, borehole measurements or complementary geophysical methods can help.

### 9.6 Planetary applications

Refraction can map regolith-bedrock transitions, sediment thickness, ice layering and shallow velocity contrasts. It should be interpreted with local gravity, thermal, radar, imagery and geological context.

## 10. Reflection seismology

### 10.1 Principle

Reflection methods record energy returned from impedance contrasts. Two-way travel time and source-receiver offset constrain reflector depth and geometry.

### 10.2 Normal moveout

For a simple horizontal reflector and constant velocity, travel time increases with source-receiver offset. Normal-moveout correction and stacking can enhance coherent reflectors, but incorrect velocity assumptions smear or misposition events.

### 10.3 Resolution

Vertical resolution depends on dominant wavelength and bandwidth; a common conceptual scale is a fraction of wavelength, not an arbitrarily fine voxel size. Lateral resolution depends on Fresnel-zone size, aperture and migration method.

### 10.4 Near-surface challenges

Strong lateral velocity changes, scattering, topography, source coupling and surface waves can overwhelm shallow reflections. Survey design must adapt to rough terrain and heterogeneous planetary regolith.

### 10.5 Planetary applications

Potential targets include buried lava flows, regolith boundaries, sedimentary layers, ice-shell interfaces, buried fractures, shallow magma intrusions and impact-related structures. Reflection imaging cannot directly identify composition without additional constraints.

## 11. Surface-wave methods and MASW

### 11.1 Dispersion

Surface-wave phase velocity varies with frequency because different wavelengths sample different depth ranges. Lower frequencies generally sample deeper structure than higher frequencies for a given velocity profile.

### 11.2 Multichannel analysis

MASW records surface waves on a receiver array, transforms the wavefield into frequency-velocity or frequency-wavenumber space, identifies dispersion ridges and inverts them for a shear-wave velocity profile.

### 11.3 Active and passive methods

Active sources provide controlled high-frequency energy and are useful for shallow profiling. Passive ambient noise can extend lower-frequency coverage but depends on source distribution and station geometry.

### 11.4 Higher modes and mode identification

Multiple dispersion modes may coexist. Selecting only the fundamental mode when higher modes dominate can produce incorrect velocity profiles. Inversion should preserve mode uncertainty.

### 11.5 Planetary use

Surface-wave methods can characterize regolith stiffness, shallow ice-shell mechanical structure and site response. They are particularly useful when shear-wave velocity is a target but direct S-wave generation is difficult.

## 12. Shear-wave and converted-wave experiments

### 12.1 Why S waves matter

Shear-wave velocity is sensitive to rigidity and fracture/contact structure. It complements P-wave velocity, which is also influenced by bulk compressibility and fluids.

### 12.2 Source design

Horizontal force sources, polarized impacts and specialized shear plates can generate SH or SV energy. Source orientation and contact stability are critical.

### 12.3 Mode conversion

P-to-S and S-to-P conversions at interfaces contain information about incidence angle and elastic contrasts. Converted waves can be weak and require three-component sensors and careful polarization analysis.

### 12.4 Fluid interfaces

S waves do not propagate through an ideal liquid ocean, but solid-fluid boundaries generate reflections and converted pressure waves. An ocean-world experiment must model elastic ice, fluid acoustics and rocky substrate as coupled media.

## 13. Active seismic experiments in ice and ocean worlds

### 13.1 Ice-shell structure

Ice is an elastic, temperature-dependent, potentially fractured medium. Porosity, brine inclusions, grain structure, temperature, pressure and crystal fabric alter wave speed and attenuation.

### 13.2 Artificial impactor concept

A proposed Europa/Ganymede experiment has considered using an impactor, potentially a spacecraft or spent stage, to generate seismic waves that probe an icy crust above a subsurface ocean. Such concepts are highly model-dependent and require careful distinction between a proposed experiment and a flown mission.

### 13.3 Ice-ocean boundary

The ice-ocean interface creates a strong change in mechanical properties and can reflect or convert seismic energy. Detectability depends on ice thickness, attenuation, roughness, ocean properties, source spectrum and receiver geometry.

### 13.4 Ocean coupling

Elastic waves in ice couple to acoustic waves in liquid water and potentially to solid-body waves in the rocky interior. The fluid layer can attenuate or filter some paths. It is not correct to model the entire ocean world as a homogeneous solid.

### 13.5 Radar is complementary, not seismic

Active radar sounders such as Europa Clipper's REASON transmit radio waves and measure dielectric interfaces. They are not seismic sources. Radar and seismic methods constrain different physical properties; combining them can reduce ambiguity in ice-shell interpretation.

### 13.6 Cryogenic source engineering

Actuators, batteries, lubricants, contact materials and electronics must function at low temperatures and under radiation. Thermal contraction can change source coupling and sensor response. A calibration conducted warm may not describe cold in-situ behavior.

## 14. Artificial impactors as controlled experiments

### 14.1 Source uncertainty

Impactor mass, velocity, angle, shape, strength, porosity and target properties determine the source. The event also changes the surface and can create a crater, ejecta and damage zone. This is a coupled impact-mechanics and seismology problem.

### 14.2 Seismic efficiency

A model may use an empirical or physics-derived seismic coupling efficiency, but it must be calibrated for impact regime and material. It should not be a universal constant. Uncertainty in coupling should propagate into predicted waveform amplitude.

### 14.3 Source location and timing

An impactor provides a well-defined nominal target location and arrival time if navigation and timing are known. Actual impact location, angle and velocity have uncertainties that must be recorded.

### 14.4 Mission design

A controlled impact can be scientifically valuable but is irreversible and may contaminate or damage a target site. It should be an explicitly authorized experiment, not an arbitrary player action that silently consumes a planet-scale resource.

### 14.5 Multi-observable experiment

Combine seismic recordings with imaging, thermal sensing, ejecta observations, gravimetry and electromagnetic measurements where appropriate. Different observables constrain source physics and subsurface response independently.

## 15. Calibration experiments and system identification

### 15.1 End-to-end calibration

Calibration should test the complete chain: command, actuator, source contact, ground propagation, receiver coupling, instrument response, clock and processing. A laboratory calibration of the seismometer alone does not validate the field survey.

### 15.2 Known mechanical input

An instrumented hammer, piezoelectric actuator or calibrated shaker can deliver a repeatable signal. Measure the actual force or acceleration rather than trusting the command signal.

### 15.3 Reciprocal and repeated experiments

Repeated shots at the same source-receiver geometry test repeatability. Reciprocal source-receiver arrangements can reveal timing, coupling or path asymmetries, subject to reciprocity assumptions and medium stationarity.

### 15.4 Calibration across temperature

Planetary instruments operate across large thermal ranges. Calibrate response at relevant temperatures or characterize the temperature dependence. Track thermal state at every shot.

### 15.5 Known-distance test

A source and receiver separated by a surveyed baseline can test timing and approximate apparent velocity in a known near-surface environment. Topography and layered material still affect travel time.

### 15.6 Health monitoring

Calibration results should update sensor/source health state. A failed calibration should lower confidence in subsequent inversions and not be hidden by automatic normalization.

## 16. Acquisition design and experiment planning

### 16.1 Define the target before choosing a source

Specify the desired output: layer depth, P velocity, S velocity, bedrock geometry, fracture orientation, ice thickness, void detection or calibration. Different targets require different bandwidths, offsets, receiver components and inversion methods.

### 16.2 Wavelength and target scale

A feature much smaller than the dominant wavelength is difficult to resolve reliably. Source frequency, material velocity, attenuation and array aperture jointly constrain resolution and depth.

### 16.3 Offset and aperture

Larger offsets can increase depth sensitivity but reduce amplitude and complicate phase association. The survey must balance source strength, receiver sensitivity, geometry and attenuation.

### 16.4 Sampling

Spatial receiver spacing must avoid aliasing of the wavefield; temporal sampling must capture the highest relevant frequency with appropriate anti-alias filtering. The Nyquist limit is necessary but not sufficient: sensor bandwidth and waveform shape matter.

### 16.5 Source spacing

Dense source sampling improves spatial illumination and repeatability analysis but costs time and power. Sparse randomized sampling may be effective under compressive-sensing assumptions, yet reconstruction quality depends on sparsity, noise and model mismatch.

### 16.6 Survey duration

Account for source setup, actuator recharge, receiver deployment, clock synchronization, thermal stabilization, repeated shots, listen windows, data transfer and recovery. A nominal shot count is not a full operations plan.

### 16.7 Adaptive survey design

Use early measurements to update velocity estimates and choose later offsets or source locations. Adaptive decisions should be logged, deterministic given the same observations and policy, and bounded by mission resources.

## 17. Processing pipeline

1. Verify source/receiver clocks and position metadata.
2. Check channel health, clipping, gaps and calibration state.
3. Apply instrument response while retaining raw counts.
4. Estimate or measure source signature.
5. Identify direct arrivals, reflections, refractions and surface-wave energy.
6. Apply geometry and topography corrections.
7. Build travel-time picks and uncertainty.
8. Estimate dispersion curves and mode assignments where relevant.
9. Invert for velocity, attenuation or interface parameters.
10. Evaluate residuals, resolution, covariance and alternative models.
11. Compare with independent radar, gravity, thermal, imagery or borehole constraints.
12. Archive raw data, processed data, parameters, model version and interpretation lineage.

No processing stage should overwrite the original waveforms.

## 18. Inversion, resolution and non-uniqueness

### 18.1 Forward model first

An inversion requires a forward model that predicts measurements from a proposed subsurface. For travel-time tomography, solve ray paths or wave equations; for waveform inversion, simulate the full wavefield with appropriate source and boundary conditions.

### 18.2 Regularization

Sparse and noisy data do not uniquely determine a detailed 3D model. Regularization encodes smoothness, sparsity, geological boundaries or prior information. The prior must be disclosed because it influences the result.

### 18.3 Resolution matrix and sensitivity

Not every cell or parameter is equally constrained. Report which depths and spatial regions are illuminated by the survey. A visually detailed voxel model can be misleading if most cells are unsupported by data.

### 18.4 Model trade-offs

Velocity, density, attenuation, anisotropy, interface roughness and source amplitude can trade off. Multi-physics constraints help, but should not be fused as though they measured the same quantity.

### 18.5 Bayesian uncertainty

A posterior distribution can represent multiple plausible models rather than one best-fit image. Seedrift should support confidence ranges, alternative hypotheses and explicit unresolved regions.

### 18.6 Synthetic recovery tests

Generate known synthetic structures, simulate acquisition and processing, then test whether the inversion recovers the known target under realistic noise and geometry. These are proposed validation activities, not tests performed in this research-only update.

## 19. Subsurface targets and interpretation

### 19.1 Regolith thickness and layering

Changes in velocity and attenuation can identify compacted layers, ejecta blankets, weathered horizons and bedrock. Grain size and compaction can produce similar signatures, so composition should not be inferred from velocity alone.

### 19.2 Fractures and faults

Fractures may lower effective stiffness, increase scattering and produce anisotropy. Orientation and connectivity are difficult to recover from sparse arrays; multi-azimuth and multi-component data are preferable.

### 19.3 Voids and caves

Cavities create impedance contrasts and complex scattering. Detectability depends on size relative to wavelength, depth, shape and surrounding material. A small void cannot be reliably resolved by a low-frequency survey simply because a strong source is used.

### 19.4 Ice and brine

Ice temperature, porosity, brine content and fabric alter elastic properties. Seismic data may constrain mechanical structure but cannot uniquely determine chemistry without complementary measurements.

### 19.5 Fluids and aquifers

P-wave velocity and attenuation can respond to fluid saturation and pore pressure. S-wave response provides complementary stiffness constraints. Planetary fluids may be brines, hydrocarbons, supercritical fluids or water; interpretation must use body-specific phase conditions.

### 19.6 Magma and hydrothermal systems

Melt, partial melt and hot fractured rock can change velocity and attenuation. Active surveys may help map shallow structure, but thermal and chemical context is needed to distinguish magma from other low-velocity zones.

### 19.7 Resource exploration

Seismic structure can support identification of mechanically competent bedrock, ice-rich layers, buried voids, sediment thickness and potential fluid-bearing structures. It does not directly certify resource grade, purity, accessibility or economic recoverability.

## 20. Integration with other geophysical methods

- **Ground-penetrating radar:** dielectric contrasts and shallow interfaces; attenuation depends on conductivity and composition.
- **Active radar sounding:** radio-wave propagation through ice; distinct from elastic seismic waves.
- **Gravimetry:** mass distribution and density contrasts, with non-unique inversion.
- **Magnetometry:** magnetic minerals, crustal magnetization and conductive structures.
- **Electrical resistivity/induced polarization:** conductivity and chargeability, sensitive to fluids, salts, temperature and mineralogy.
- **Thermal probes:** conductivity, diffusivity and temperature gradients.
- **Borehole logging:** direct local constraints on velocity, density, temperature and material properties.
- **Imaging and topography:** surface geology, crater morphology, fractures and terrain context.
- **Passive seismology:** natural events and ambient wavefields, complementary to controlled sources.

Data fusion should retain each sensor's physical measurement operator and uncertainty. A radar boundary and seismic reflector may correspond to the same interface, but their amplitudes and contrast mechanisms are not interchangeable.

## 21. Robotic deployment and planetary operations

### 21.1 Rover-deployed arrays

Rovers can place receivers along accessible transects, but wheel vibration and rover motion contaminate measurements. Record deployment position, wheel state, chassis motion and stabilization time.

### 21.2 Autonomous source actuator

A robotic hammer or vibrator needs reaction force management, contact verification, thermal control, actuator health, power budgeting and a safe retraction procedure.

### 21.3 Terrain constraints

Boulders, slopes, dust, loose regolith, ice crusts, cliffs and hazardous zones constrain source/receiver placement. A survey planner should optimize feasible geometry, not assume a flat unobstructed grid.

### 21.4 Synchronization

Distributed stations may have independent clocks and intermittent communications. Use synchronized mission time, clock correction records and source event markers. Do not assume telemetry arrival time equals acquisition time.

### 21.5 Power and thermal budgets

Vibratory sources may consume more energy than an impulse source but provide repeatable controlled bandwidth. The correct choice depends on target depth, source coupling, thermal constraints and available power.

### 21.6 Data handling

High-rate waveform acquisition can exceed communication capacity. Use local storage, quality summaries and event prioritization, while retaining raw records until confirmed transfer and archive integrity.

### 21.7 Contamination and planetary protection

Drilling, energetic sources and contact materials can contaminate scientifically sensitive locations. Icy ocean-world missions require planetary-protection constraints. Survey plans must track material provenance and disturbance footprints.

## 22. Comparative planetary experiment design

### 22.1 Airless rocky bodies

No atmospheric wind or pressure loading simplifies some surface measurements, but thermal cycling, regolith scattering, electrostatic dust and low-gravity anchoring complicate source coupling. Apollo provides direct precedent.

### 22.2 Mars-like bodies

Atmospheric wind and pressure can contaminate instruments; dust, thermal cycling and regolith layering affect deployment. Active surveys should include environmental sensors and source/receiver shielding without assuming shielding eliminates platform coupling.

### 22.3 Dense-atmosphere worlds

Atmospheric loading and acoustic coupling can be substantial. Surface temperature/pressure and material state may demand different source actuators and sensor housings.

### 22.4 Ocean worlds

The source and receiver may be in ice, on ice, underwater or on the seafloor. Each placement creates a different coupled elastic-acoustic problem. Ocean currents and pressure fluctuations require separate treatment.

### 22.5 Small bodies and comets

Low gravity, weak cohesion and porous material make source coupling unusual. A hammer can move or rebound the lander rather than efficiently excite the ground. Anchoring and reaction-mass design become central.

### 22.6 High-gravity rocky planets

Greater gravitational loading changes regolith compaction and contact mechanics. Source energy and structural loads differ from lunar conditions.

## 23. Proposed Seedrift architecture

These are proposed design boundaries, not existing runtime classes.

### 23.1 ActiveGeophysicsExperimentPlanner

Defines target hypotheses, desired resolution, source family, array geometry, survey sequence, resource budget and constraints.

### 23.2 ControlledSeismicSourceRegistry

Stores source identity, actuator type, source signature, energy, orientation, calibration, thermal state and shot history.

### 23.3 SourceGroundCouplingModel

Estimates contact mechanics, transmitted force, coupling efficiency, compaction and source-patch evolution using material properties and uncertainty.

### 23.4 ActiveWavefieldSolver

Generates elastic wave propagation through the authoritative planetary material structure. It should use bounded approximations and body-specific layered models before considering full waveform simulation.

### 23.5 SeismicReceiverArrayRegistry

Stores receiver position, orientation, response, coupling, clock, health and sampling configuration.

### 23.6 SurveyAcquisitionScheduler

Schedules source shots, listen windows, synchronization, repeated shots, adaptive offsets and resource consumption deterministically.

### 23.7 ActiveSeismicProcessingService

Handles source-signature correction, first-arrival picking, reflection processing, dispersion estimation, polarization and data quality.

### 23.8 SubsurfaceInversionService

Produces velocity, attenuation and interface models with resolution diagnostics, regularization provenance and alternative hypotheses.

### 23.9 GeophysicalCalibrationManager

Runs known-input experiments, monitors response drift and records end-to-end calibration state.

### 23.10 SubsurfaceInterpretationRegistry

Links supported interpretations—layer, fracture, void, ice interface, bedrock or fluid-bearing zone—to evidence and confidence. It must not convert a geophysical anomaly into certain material identity.

### 23.11 GeophysicalExperimentArchive

Stores raw waveform, source record, geometry, environmental context, instrument response, processing lineage and inversion products.

### 23.12 ImpactExperimentBridge

Connects authorized impactor experiments to existing impact event physics and seismic wave generation, preserving shared energy accounting and event identity.

## 24. Conservation, ownership and deterministic contracts

- Source actuator owns its input energy and mechanical work.
- Impact physics owns impact kinetic energy and partitions it into excavation, heat, ejecta, deformation and seismic energy.
- Planetary geology owns authoritative material, density, elastic properties, porosity, fracture and layer state.
- Wave propagation reads those properties and does not independently mutate geology except through explicitly modeled damage pathways.
- Damage and compaction systems own persistent changes caused by experiments.
- Receivers own measurement conversion, not ground-motion truth.
- Processing owns derived waveforms and images, not physical state.
- Interpretation stores hypotheses and uncertainty, not authoritative composition.
- Every shot has stable identity, source position, timestamp, calibration revision and success/failure state.
- Re-running the same experiment with identical world state, configuration and seed should reproduce the same modeled observations within the declared deterministic numerical scheme.
- If stochastic noise is used, record its seed and model version.
- Experiment resource consumption must be atomic: failed shots still record consumed resources and failure cause where physically appropriate.
- Raw measurements are immutable; corrections and inversions create derived products.

## 25. Performance and multiscale strategy

A fully resolved 3D elastic wave solver at planetary scale is too expensive for routine gameplay. Use a hierarchy:

1. analytic travel-time approximations for early planning and distant regions;
2. layered 1D or 2D solvers for reconnaissance and broad subsurface constraints;
3. local 2D/3D finite-difference or spectral-element patches for selected detailed experiments;
4. reduced-order wavefield surrogates for repeated surveys;
5. event-triggered refinement around high-value sources and receivers.

Bound grid dimensions, time steps, active frequency bands, receiver counts, waveform buffers and inversion iterations. Simulation detail should follow scientific question and instrument coverage, not camera distance alone.

A wave solver must satisfy stability constraints for spatial grid, time step and maximum wave speed. Coarse temporal sampling can alias high-frequency signals; overly fine global grids waste resources. Use adaptive local refinement with explicit boundary treatment.

## 26. Integrated scenarios

1. **Lunar regolith thickness:** a robotic hammer and a short geophone line estimate shallow layer velocity and depth; compaction from repeated impacts is tracked.
2. **Apollo legacy reanalysis:** Seedrift reconstructs a historical source/receiver geometry and compares alternative processing methods without altering raw data.
3. **Mars bedrock survey:** a rover places a receiver line and uses instrumented impacts; wind and platform noise are included in detectability.
4. **Shallow buried fracture:** multi-azimuth sources illuminate a fracture zone; the inversion reports orientation ambiguity.
5. **Subsurface void:** a compact array detects anomalous scattering but reports a range of cavity sizes rather than a definitive cave label.
6. **Ice-shell thickness:** a controlled impactor excites an icy shell; receivers measure reflected and converted waves while the ocean is modeled as a fluid layer.
7. **Ocean-floor source:** a mechanical source excites the seafloor; hydrophones and seismometers distinguish acoustic and elastic arrivals.
8. **Vibratory calibration:** a frequency sweep tests instrument response, source-ground coupling and clock synchronization.
9. **Cometary weak-gravity deployment:** the actuator reaction force moves the lander; the experiment is flagged as poor coupling rather than misinterpreted as a strong ground signal.
10. **Sparse randomized array:** compressive sensing reconstructs a shallow model from fewer acquisition positions, with uncertainty increased in poorly sampled regions.
11. **Borehole crosshole test:** two boreholes constrain local velocity and anisotropy, but drilling disturbance is included.
12. **Thermal probe opportunistic source:** repeated probe hammering generates useful signals; actual source timing and actuator state are used in inversion.
13. **Impact source versus hammer source:** identical nominal input energies produce different seismic signatures due to source duration, geometry and coupling.
14. **Survey detects hidden low-velocity layer poorly:** refraction-only inversion misses it; surface-wave and reflection data expose the ambiguity.
15. **Resource prospecting:** seismic anomalies identify a potentially ice-rich layer; radar and thermal data are required before any resource classification.
16. **Mission resource failure:** battery limits reduce shot count; the planner reallocates offsets and records degraded resolution rather than fabricating missing data.

## 27. Validation strategy for a future authorized implementation

No implementation or runtime tests are claimed in this research document. If implementation is later authorized, validation should include:

- source force-time history integrates to the expected impulse;
- commanded actuator energy is not equated with seismic energy;
- source-ground coupling varies with substrate, contact geometry and compaction;
- repeated shots are identical only when source and medium state justify it;
- P/S velocities agree with declared elastic moduli and density;
- travel-time predictions converge with spatial/time resolution;
- refraction inversion identifies known layered synthetic models and exposes hidden low-velocity-layer failure;
- reflection processing recovers known interface geometry within declared resolution;
- MASW recovers synthetic shear-velocity profiles and handles higher-mode ambiguity;
- source and receiver timing errors propagate into model uncertainty;
- array geometry controls resolution and location uncertainty as expected;
- instrument response and source signature are not conflated;
- ocean/ice/rock interfaces use correct elastic-acoustic boundary conditions;
- energy accounting closes across source, wavefield, heat and damage pathways;
- failed shots and incomplete surveys persist without corrupting previous records;
- raw data remain immutable through processing and inversion;
- deterministic replay reproduces experiment records and derived products;
- performance limits prevent unbounded global wave simulation.

## 28. Scientific limitations and uncertainty

- Source-ground coupling is highly site-specific and often poorly known before deployment.
- Apollo active seismic data are sparse and reflect specific lunar sites and instruments.
- Sparse arrays can have severe non-uniqueness and out-of-plane ambiguity.
- Refraction methods can miss hidden low-velocity layers.
- Reflection imaging depends on bandwidth, aperture, velocity model and interface roughness.
- Surface-wave inversion can confuse higher modes or lateral structure with vertical layering.
- Impact seismic efficiency is uncertain and depends on material and impact regime.
- Icy-world seismic sounding is largely prospective; direct in-situ datasets are limited.
- Ocean layers can attenuate and convert waves, obscuring deep sources.
- Temperature and pressure alter elastic properties and actuator performance.
- A seismic anomaly does not uniquely identify composition or resource value.
- Machine-learning and compressive reconstruction methods can fail under distribution shift and model mismatch.

Every inferred subsurface property should include method, resolution, data coverage, uncertainty, regularization and competing interpretations.

## 29. Further research topics exposed

- planetary seismic source actuator engineering and reaction-mass control;
- robotic hammer and vibratory source design for regolith, rock and ice;
- full-waveform inversion and adjoint methods for planetary-scale heterogeneous media;
- compressive sensing and optimal experimental design for sparse planetary arrays;
- planetary borehole seismology and downhole source/receiver systems;
- seismic anisotropy, fracture networks and stress inversion;
- elastic-acoustic coupling at ocean/ice/rock interfaces;
- impactor source calibration and seismic efficiency across material regimes;
- active electromagnetic and radar sounding integration;
- seismic resource prospecting and uncertainty-aware geological classification;
- planetary protection and contamination-aware geophysical experiments;
- autonomous adaptive surveys and multi-rover distributed arrays;
- controlled calibration of long-duration seismic observatories;
- joint active/passive seismic imaging and ambient-noise interferometry;
- laboratory analogue experiments for low gravity, vacuum, cryogenic ice and granular regolith.

The next adjacent research should investigate **planetary ambient-noise interferometry, passive seismic imaging and geophysical data assimilation**, completing the bridge between controlled surveys and long-term observatory science.

## 30. Selected scientific and institutional references

1. NASA, *Lunar Surface Experiments*, Apollo active seismic and lunar seismic profiling overview. https://www.nasa.gov/wp-content/uploads/static/history/SP-4029/Apollo_18-33_Lunar_Surface_Experiments.htm
2. NASA History, *ALSEP: Lunar Active Seismic Experiment*. Describes thumper and mortar sources and the Apollo 14/16 experiment geometry. https://history.nasa.gov/wp-content/uploads/static/history/alsj/HamishALSEP.html
3. NASA History, *Lunar Seismic Profiling Experiment*. Apollo 17 four-geophone triangular array and eight remote explosive packages. https://www.nasa.gov/wp-content/uploads/static/history/alsj/HamishALSEP.html
4. Nunn, C. et al. (2020), *Lunar Seismology: A Data and Instrumentation Review*, Space Science Reviews 216. https://doi.org/10.1007/s11214-020-00709-3
5. *Active Seismic Exploration of Planetary Subsurfaces via Compressive Sensing* (2025), Earth and Space Science. Reanalysis of Apollo ASE data and sparse acquisition for planetary surveys. https://doi.org/10.1029/2024EA003828
6. *Ground-based geophysics on the Moon*, Lunar and Planetary Institute contribution. Apollo active seismic survey details and analogue context. https://www.lpi.usra.edu/lpi/contribution_docs/LPI-001530.pdf
7. *Natural and Anthropogenic Sources of Seismic, Hydroacoustic, and Infrasonic Waves: Waveforms and Spectral Characteristics (and Their Applicability for Sensor Calibration)* (2022), Surveys in Geophysics. https://doi.org/10.1007/s10712-022-09713-4
8. U.S. EPA, *Seismic Refraction*. Controlled-source travel-time principles and near-surface applications. https://www.epa.gov/environmental-geophysics/seismic-refraction
9. Park, C. B., Miller, R. D. and Xia, J. (2007), *Multichannel Analysis of Surface Waves (MASW)—Active and Passive Methods*, The Leading Edge. https://doi.org/10.1190/1.2431832
10. *Multiscale Geophysical Imaging of the Critical Zone* (2015), Reviews of Geophysics. Review of active reflection/refraction, surface waves and near-surface imaging. https://doi.org/10.1002/2014RG000465
11. *Active-Source Environmental Seismology* (2026), Seismological Research Letters. Near-surface controlled sources, geophones and travel-time tomography. https://pubs.geoscienceworld.org/ssa/srl/article/97/4/2240/730981/Active-Source-Environmental-Seismology
12. Ziolkowski, A. (2010), *Review of Vibroseis Data Acquisition and Processing for Better Amplitudes*. Source signature, ground force and sweep processing. https://doi.org/10.1111/j.1365-2478.2009.00841.x
13. *Wireless Geophone Networks for Land Seismic Data Acquisition: A Survey, Tutorial and Performance Evaluation* (2021), Sensors. Source/receiver acquisition and vibratory source characteristics. https://doi.org/10.3390/s21155171
14. *Seismic Investigation of Icy Crust Covering Subsurface Oceans of Europa and Ganymede: Preliminary Assessment of Hypothetical Experiment Using Impactor* (2019), Acta Astronautica. https://doi.org/10.1016/j.actaastro.2018.11.047
15. *Radar for Europa Assessment and Sounding: Ocean to Near-Surface (REASON)* (2024), Space Science Reviews. Active radar sounding as a complementary, non-seismic method. https://doi.org/10.1007/s11214-024-01072-3
16. *Seismic Detection of Euroquakes Originating From Europa's Silicate Interior* (2022), Earth and Space Science. Explores ocean/ice attenuation and event detectability. https://doi.org/10.1029/2021EA002041
17. *Active Seismic Refraction, Reflection, and Surface-Wave Surveys in Thick Debris-Covered Glacial Environments* (2024), Journal of Geophysical Research: Earth Surface. https://doi.org/10.1029/2023JF007304
18. *Rock Physics of the Critical Zone: Models, Inversion, and Interpretation* (2026), Reviews of Geophysics. P/S velocity, refraction and surface-wave constraints. https://doi.org/10.1029/2025RG000912

## 31. Final design principles

1. Treat every active survey as a designed experiment with explicit target, source, geometry and resolution.
2. Measure or estimate the delivered source signature; never equate actuator command with ground force.
3. Model source-ground coupling and its evolution with repeated shots.
4. Use multiple source families and receiver geometries when the scientific target justifies them.
5. Combine P-wave, S-wave, reflection, refraction and surface-wave information where possible.
6. Report survey illumination, resolution, uncertainty and non-uniqueness.
7. Treat impactors as uncertain, irreversible coupled impact experiments—not calibrated hammers.
8. Distinguish seismic sounding from radar sounding and other geophysical measurements.
9. Preserve raw data, calibration, geometry and processing provenance.
10. Make robotic operations, power, thermal state, terrain and planetary protection part of experiment feasibility.
11. Reuse authoritative planetary material and impact physics rather than duplicate physical state.
12. Keep all proposed systems clearly separated from verified Seedrift runtime capabilities.

**Bottom line:** active-source planetary geophysics gives Seedrift a path from passive observation to deliberate subsurface investigation. Its scientific credibility depends on modelling the entire experiment—from actuator command through source coupling and wave propagation to imperfect measurements and uncertain inversion—rather than rendering an impact and declaring that the ground beneath it has been mapped.
