# Seedrift Planetary Impact-Induced Seismicity, Global Oscillations, Acoustic Phenomena and Seismic Wave Propagation Research — 2026-12-02

**Date:** 2026-12-02  
**Repository:** `RamProjector/SRGG`  
**Target branch:** `feature/biome-ground-cover-instancing`  
**Status:** research and architecture guidance only; no runtime implementation claimed.

## 1. Scope and central conclusion

This research examines how an impactor transfers momentum and energy into a planetary body, how that disturbance propagates through heterogeneous interiors and surfaces, how it couples into atmospheres and oceans, and how the resulting observations can constrain planetary structure. It covers:

- impact source mechanics and seismic energy coupling;
- elastic, anelastic, poroelastic, granular and fractured-medium wave propagation;
- P, S, Rayleigh, Love, guided, converted, interface and body-wave phases;
- crust, lithosphere, mantle, core, regolith and layered ice-shell effects;
- normal modes, free oscillations and global reverberation;
- attenuation, scattering, dispersion, anisotropy and waveguides;
- fault activation, triggered seismicity, aftershocks, landslides and basin collapse;
- atmospheric acoustic waves, infrasound, ocean acoustics and seismo-acoustic coupling;
- airless bodies, Mars-like planets, ocean worlds and differentiated icy bodies;
- instrumentation, networks, waveform processing, source inversion and uncertainty;
- geological archives, seismic tomography, event lineage and simulation architecture.

**Central design conclusion:** an impact is a coupled source event, not a scalar magnitude. The impact source, near-field excavation, seismic radiation, material response, acoustic coupling and observation process must remain distinct. The same impact can produce radically different records on a dry regolith-covered airless body, a fractured basaltic planet, a water-rich world, or an icy moon with a global ocean.

The new systems proposed here are not assumed to exist in Seedrift. Existing impact, geology, regional simulation, material and hazard foundations are described as integration points, not proof of a working planetary seismology engine.

## 2. Impact loading and the seismic source

### 2.1 Momentum, energy and coupling

For an impactor of mass m and pre-impact speed v, the incident kinetic energy and momentum are:

\[
E_k=\frac{1}{2}mv^2, \qquad p=mv
\]

Only a fraction of incident energy becomes seismic energy. Other energy goes into excavation, fragmentation, heating, melting, vaporization, ejecta kinetic energy, atmospheric radiation, deformation, crushing, pore collapse and chemical change. The seismic coupling efficiency is therefore an event- and target-dependent fraction:

\[
\eta_s=\frac{E_s}{E_k}
\]

where E_s is radiated seismic energy. It must not be treated as a universal constant. It depends on impact velocity and angle, projectile properties, target porosity, strength, layering, gravity, atmosphere, water/ice content, crater regime and the frequency band being counted.

A useful event ledger partitions energy into mutually exclusive destinations and records unresolved energy explicitly. Do not infer seismic energy by subtracting only visible crater excavation from the incident energy.

### 2.2 Source-time function and impulse

The source is not always an instantaneous point impulse. Contact, shock compression, projectile breakup, excavation, ejecta acceleration, crater collapse and secondary impacts occur over finite intervals and at different spatial scales. A reduced source-time function can represent the time history of force or moment release. Its duration and spectrum influence which seismic frequencies are excited.

For sufficiently distant receivers, a compact source approximation may be useful. Close to the crater, finite-source geometry, permanent displacement, nonlinear damage, ejecta and near-field terms dominate. A model that applies a far-field magnitude formula directly at the crater will miss the excavation zone and permanent deformation.

### 2.3 Source tensor and impact mechanism

Tectonic earthquakes are commonly approximated by double-couple shear sources. A near-vertical impact into a surface can instead be approximated, under suitable assumptions, by an isotropic or explosion-like source with strong compressional radiation. Real impact sources are more complicated: oblique incidence, asymmetric target structure, fragmentation, slope geometry, layered materials and directional ejecta can introduce non-isotropic components.

The source representation should therefore allow:
- isotropic volume-change components;
- deviatoric components where asymmetry or shear deformation warrants them;
- finite source dimensions and duration;
- depth and surface-boundary effects;
- uncertainty in coupling and source orientation.

Do not classify every impact waveform as an ordinary tectonic double-couple event.

### 2.4 Atmospheric entry and airburst versus ground impact

An atmospheric body can fragment, ablate and deposit energy over a path before any remnant reaches the surface. An airburst can couple strongly to atmospheric pressure waves while producing a weaker or spatially distributed ground source. A surviving fragment can then create a distinct impact source. Multiple fragments can create a sequence of nearby craters and seismic arrivals.

Keep separate event records for:
1. atmospheric entry and fragmentation;
2. airburst pressure pulse;
3. individual ground impacts;
4. secondary ejecta impacts;
5. delayed slope failure or collapse.

The causal relationship can be shared through one parent impact-event identity, but the source locations, time histories and coupling media differ.

### 2.5 Target material and porosity

Porous regolith and fractured rock dissipate and scatter energy differently from competent crystalline rock. Pore collapse and grain rearrangement absorb energy and can alter the source spectrum. Layering can trap or guide energy. Saturated sediments and ice may introduce additional compressibility, fluid motion and frequency-dependent response.

The target model should carry at least:
- density;
- elastic moduli or P- and S-wave speeds;
- attenuation descriptors;
- porosity and saturation;
- fracture/damage state;
- layering and interface geometry;
- anisotropy where supported;
- temperature and phase state.

These are physical state descriptors, not decorative surface-material tags.

## 3. Seismic wave families

### 3.1 P waves

Compressional or primary waves involve particle motion predominantly parallel to propagation. They can travel through solids and fluids. Their speed in an isotropic elastic solid is:

\[
V_P=\sqrt{\frac{K+\frac{4}{3}\mu}{\rho}}
\]

where K is bulk modulus, μ is shear modulus and ρ is density. In a fluid, shear modulus is zero, so compressional waves remain possible but S waves do not propagate through the ideal fluid.

### 3.2 S waves

Shear or secondary waves involve particle motion transverse to propagation. In an isotropic elastic solid:

\[
V_S=\sqrt{\frac{\mu}{\rho}}
\]

A liquid ocean or fluid core cannot support ordinary propagating shear waves in the same way as a solid. This absence is diagnostically useful: fluid layers can block, reflect or convert wave energy and create characteristic travel-time gaps.

### 3.3 Surface waves

Rayleigh waves involve coupled vertical and radial particle motion near a free surface. Love waves are horizontally polarized shear waves guided by suitable layered structures. Their dispersion and amplitudes depend on near-surface velocity structure, layer thickness, frequency and attenuation.

Surface waves can dominate distant records in some settings, but their detectability is strongly affected by regolith, roughness, topography, crustal layering and source depth.

### 3.4 Guided and interface waves

Low-velocity layers can trap energy and guide waves over long distances. Interfaces between crustal layers, sediments, ice and ocean can support specialized modes. A slow crustal waveguide should not be assumed simply because a signal arrives late or has high amplitude; path modelling and independent source constraints are needed.

For layered icy worlds, classical Earth phase names can become inadequate. Wave types must be defined in relation to the ice shell, liquid ocean, high-pressure ice, rocky mantle and core.

### 3.5 Converted phases

At material boundaries, incident P energy can convert to S energy and vice versa when the relevant media support those modes. Refraction, reflection, mode conversion and interface waves produce complex arrival sequences. These arrivals encode layer boundaries but are easily confused in noisy or strongly scattering media.

### 3.6 Near-field and far-field motion

Near-field records include permanent displacement and terms that decay rapidly with distance. Far-field records are dominated by propagating waves. The transition depends on source size, frequency and medium structure, not on one universal distance threshold.

A simulation should maintain separate near-field deformation and far-field wave propagation representations. A single radial shake effect is not a physical substitute for either.

## 4. Interior structure and propagation paths

### 4.1 Crust and lithosphere

Crustal thickness, composition, porosity, temperature, fracture density and tectonic history govern near-surface propagation. A highly fractured megaregolith can scatter waves strongly and produce long coda. Competent crust can transmit sharper phases. Sedimentary basins and volcanic provinces create lateral contrasts and waveguides.

### 4.2 Mantle

Mantle velocity depends on composition, temperature, pressure, mineral phase, melt fraction, grain structure and anisotropy. Temperature and partial melt generally reduce seismic velocities and may increase attenuation, but the response is mineral- and frequency-dependent. Seismic paths can therefore constrain mantle thermal and compositional structure when source and receiver geometry are adequate.

Seedrift's mantle-convection and tectonic-regime research provides a natural source of slowly evolving interior fields. It does not currently establish a resolved mantle seismic velocity model.

### 4.3 Core and deep interfaces

A differentiated body may contain a solid inner core, liquid outer core, partially molten region or compositionally stratified layers. P waves can traverse fluids; S waves cannot propagate through ideal liquids. Core reflections, refractions and shadow zones can constrain radius and state, but only if the network and signal bandwidth support those phases.

Do not assume every planet has Earth's inner-core/outer-core structure. Interior configuration should be a generated planetary property consistent with mass, moment of inertia, thermal history and composition.

### 4.4 Temperature, pressure and phase transitions

Elastic properties vary with pressure and temperature. Mineral phase transitions can create sharp velocity contrasts, reflections and conversions. Partial melt, volatile content and damage can change attenuation. A seismic model should query the interior state or a cached material-property profile rather than assign one global wave speed.

### 4.5 Anisotropy

Aligned crystals, cracks, layering and tectonic fabrics can make wave speed depend on propagation direction and polarization. Anisotropy can reveal mantle flow, deformation and fracture orientation, but it complicates source location and tomography. A reduced model can use directional velocity tensors or a small set of orientation-dependent corrections where data justify them.

## 5. Global oscillations and planetary normal modes

### 5.1 Free oscillations

Large disturbances can excite whole-body normal modes. A planet behaves as a self-gravitating elastic system with discrete eigenfrequencies and mode shapes, modified by rotation, ellipticity, layering, attenuation and boundary conditions.

Modes are not simply a planet-wide repeated earthquake. They are coherent patterns of displacement and stress. A large impact can excite several modes, while smaller events may excite only local and regional wavefields.

### 5.2 Spheroidal and toroidal modes

Spheroidal modes involve radial and tangential motion and are sensitive to compressibility and gravity. Toroidal modes involve tangential shear motion and are sensitive to shear structure. Their eigenfrequencies and damping provide complementary constraints on the interior.

### 5.3 Frequency and damping

A mode's amplitude decays according to its damping. A simplified damped oscillator response is:

\[
\ddot q+2\gamma\dot q+\omega_0^2q=F(t)
\]

where q is modal amplitude, γ is damping, ω0 is natural angular frequency and F(t) is modal forcing. This is a reduced representation, not a full self-gravitating normal-mode solver.

Quality factor Q expresses the ratio of stored to dissipated energy per cycle under a standard convention. Low Q indicates stronger attenuation; high Q indicates longer-lived oscillations. Q varies with frequency, depth, temperature, composition and physical mechanism.

### 5.4 Resonance and repeated impacts

A sequence of impacts can arrive while prior modes are still decaying. Their responses can overlap or reinforce some frequencies. This is not automatically resonance: coherent phase and frequency alignment are required. A model should superpose bounded modal responses using deterministic event time, phase and damping rather than add arbitrary global shaking.

### 5.5 Gravity and rotation

Self-gravity couples deformation across the body. Rotation and oblateness split or shift modes and change eigenfunctions. For small game-scale effects, these may be represented by precomputed mode families indexed by planetary structure. High-fidelity normal-mode calculations should remain offline or be approximated by reduced-order bases.

## 6. Attenuation, scattering, dispersion and anisotropy

### 6.1 Intrinsic attenuation

Intrinsic attenuation converts organized wave energy into heat through anelastic processes, friction, grain-boundary motion, fluid movement and other mechanisms. It is often represented using a quality factor Q, but Q can vary with frequency and material state.

### 6.2 Scattering attenuation

Heterogeneity redistributes wave energy into other directions and modes. Scattering can reduce coherent direct arrivals while increasing coda duration. On highly fractured or regolith-rich bodies, a simple exponential amplitude loss can be misleading because energy is not necessarily destroyed; it is redistributed.

### 6.3 Geometric spreading

Wave amplitude decreases as energy spreads over a larger wavefront. The ideal spreading law depends on dimensionality and wave type. Real planetary structures add focusing, defocusing, reflections and attenuation. Do not hardcode one inverse-distance exponent for all phases and media.

### 6.4 Dispersion

In dispersive media, phase and group velocities vary with frequency. Layered surface waves are commonly dispersive. Ice shells, porous layers, sediments and frequency-dependent attenuation can reshape wave packets. This explains why high- and low-frequency components may arrive at different times.

### 6.5 Coda and reverberation

A long coda can result from repeated scattering, reverberation in layers, surface reflections and trapped modes. It is not automatically evidence of a long-duration source. The model should distinguish source duration from propagation-generated coda.

### 6.6 Fractures and fluid-filled cracks

Crack orientation, density, aperture and fluid content influence elastic anisotropy and attenuation. Fluid-filled cracks can support squirt-flow and poroelastic dissipation. As stress changes, crack closure or opening can alter seismic properties, creating a feedback between tectonic state and wave propagation.

## 7. Fault activation and triggered seismicity

### 7.1 Dynamic and static stress transfer

An impact can change stress around the source through permanent deformation and can launch transient dynamic stresses that propagate outward. Static stress changes persist after the waves pass; dynamic stresses are time-dependent. Either may influence a fault already close to failure, but triggering is conditional and not guaranteed.

### 7.2 Coulomb failure and effective stress

A simplified frictional failure function is:

\[
F=\tau-c-\mu(\sigma_n-p)
\]

where τ is shear stress, c cohesion, μ friction coefficient, σn normal stress and p pore pressure. A stress perturbation can move F toward or away from failure. Real fault behavior also depends on rate-and-state friction, geometry, temperature, fluids and prior slip.

### 7.3 Dynamic triggering

Transient waves can trigger remote seismicity in critically stressed regions. The relevant dynamic stress may be small compared with the total tectonic stress, yet still perturb a system near instability. Do not translate a wave reaching a fault into certain rupture.

### 7.4 Static triggering and stress shadows

Permanent deformation redistributes stress. Some fault patches may be promoted toward failure while others are inhibited. A model should preserve sign and orientation of stress transfer rather than apply a uniform radius-based “earthquake chance.”

### 7.5 Aftershocks and sequence models

Aftershocks can arise from stress redistribution, afterslip, fluid diffusion, viscoelastic relaxation and damage evolution. Empirical sequence laws can describe statistical patterns but do not predict individual events exactly. A reduced simulation may use bounded fault-segment state, stress thresholds, recovery and stochasticity seeded by event identity.

### 7.6 Induced versus triggered events

Induced seismicity typically refers to stress changes caused by human activity; triggered seismicity is a broader term for an external perturbation initiating an event in a system already near failure. For natural impact scenarios, use “impact-triggered” unless the causal classification is carefully defined.

### 7.7 Fault-network topology

Faults are connected structures with orientations, segment lengths, barriers, stepovers and intersections. Stress transfer follows elastic geometry and rupture dynamics, not simply nearest-neighbor distance. A gameplay abstraction can use a fault graph with explicit segment geometry and bounded interaction neighborhoods.

## 8. Impact-induced landslides, collapse and subsurface damage

### 8.1 Crater modification

Initial excavation is followed by modification: wall slumping, terraces, central uplift in larger complex craters, floor collapse and ejecta emplacement. Seismic shaking can contribute to slope failure beyond the immediate crater, but the dominant cause and scale depend on local stability and shaking intensity.

### 8.2 Slope stability

A reduced factor-of-safety concept compares resisting forces or shear strength with driving stress. Pore pressure, cohesion, friction, slope geometry, regolith thickness and shaking all matter. A transient shaking term should not replace the static slope condition.

### 8.3 Liquefaction and granular weakening

Saturated loose granular materials can lose effective strength under cyclic loading as pore pressure rises. Dry granular regolith instead responds through compaction, rearrangement, avalanching and ballistic motion. These are different mechanisms and must not be merged into one “liquefaction” effect.

### 8.4 Rockfalls and debris flows

Shaking can detach blocks, mobilize talus, destabilize cliffs and initiate debris flows where water or ice is present. The downstream hazard depends on terrain connectivity and available sediment/water. Integrate with the geomorphology and multi-hazard systems through material transfers, not visual-only debris.

### 8.5 Subsurface damage zone

Cracking, compaction, pore collapse, melt veins and permeability changes can extend beyond the final crater. Damage may influence later fluid flow, hydrothermal circulation, gas release and seismic velocity. A persistent damage field should be distinct from temporary vibration.

## 9. Acoustic, infrasound and seismo-acoustic coupling

### 9.1 Sound in atmospheres

Atmospheric sound is a pressure wave requiring a material medium. It does not propagate through vacuum. Speed depends on temperature, composition and thermodynamic state; winds advect the wave and create directional propagation differences.

### 9.2 Infrasound

Infrasound is low-frequency acoustic energy below the conventional human hearing range. Large explosions, bolides, volcanic eruptions, landslides and other rapid sources can generate infrasound. Atmospheric temperature and wind structure create ducts, shadow zones and long-range propagation paths.

### 9.3 Bolide and impact airwaves

Atmospheric entry and airburst can produce pressure waves that may be detected far from the source. Ground impact can also couple energy into the atmosphere through surface motion, ejecta and rapid heating. The relative contributions depend on the event and atmosphere.

### 9.4 Seismic-acoustic coupling

Ground motion can radiate acoustic waves into the atmosphere; atmospheric pressure fluctuations can load the ground and appear in seismic records. A seismometer may therefore record atmospheric disturbances as apparent ground signals. Sensor installation, local wind, thermal effects and instrument response matter.

### 9.5 Frequency-dependent propagation

Atmospheric absorption, molecular relaxation, wind shear, temperature gradients, turbulence and topography alter the signal. Different frequencies can arrive at different times and over different paths. The Mars InSight impact “bloop” illustrates that atmospheric propagation can alter the audible character of a signal relative to the nearby source.

### 9.6 Acoustic emissions from impacts

Impact flashes, plasma and ejecta can produce electromagnetic and optical signals, but these are not sound. Keep seismic, acoustic, electromagnetic and optical observation channels separate while associating them with a shared event identity.

## 10. Oceans, lakes and seafloor coupling

### 10.1 Acoustic propagation in water

Water supports compressional acoustic waves but not ordinary bulk shear waves. Sound speed depends on temperature, pressure, salinity and composition. Stratification bends acoustic paths; boundaries at the surface and seafloor reflect and convert energy.

### 10.2 Seismic coupling at the seafloor

Seafloor motion can radiate pressure waves into the water column. Conversely, water loading and pressure waves can affect seafloor instruments. Sediment thickness, porosity and bathymetry influence coupling.

### 10.3 Impacts into oceans

An impact into an ocean can generate shock, cavitation, water displacement, surface waves, atmospheric pressure waves and seafloor loading. The fraction reaching the solid interior depends on water depth, impact energy, bathymetry, sediment and crust structure. Do not assume a water impact creates the same seismic source as a direct rock impact.

### 10.4 Tsunami distinction

A tsunami is a long-wavelength water-wave response driven by rapid water displacement, not simply any acoustic pressure pulse. Seismic waves, acoustic waves and tsunami waves have different propagation speeds, frequencies and physical mechanisms. An impact may generate all three, but each requires its own model and event record.

### 10.5 Hydroacoustic networks

Underwater sensors can detect pressure waves and help constrain source timing and location. A future simulation can represent a sparse hydrophone network with detection thresholds and propagation uncertainty rather than omniscient event knowledge.

## 11. Airless bodies and lunar-style seismology

### 11.1 No atmospheric sound propagation

An airless surface has no ordinary atmospheric acoustic channel. Impacts still generate seismic waves in the solid body and can produce electromagnetic, optical and ejecta observations. A player or sensor cannot hear a distant impact through vacuum unless an explicit mechanical coupling path exists.

### 11.2 Regolith and megaregolith

Lunar regolith and fractured megaregolith strongly scatter seismic energy. Impact waveforms can have gradual onset and long coda. The same scattering that complicates event location can reveal the structure and thickness of near-surface layers.

### 11.3 Apollo impact records

Apollo seismic records attributed many events to meteoroid impacts and artificial impacts. Their known or constrained source locations make them valuable calibration cases. Their waveforms differ from fault-generated moonquakes because impact source mechanisms and near-surface paths differ.

### 11.4 Thermal moonquakes and tidal activity

Airless bodies can experience thermal cracking, tidal stresses and other endogenous seismic sources. A seismic event catalog should distinguish impacts from moonquakes using waveform, timing, location, periodicity and external observations. Classification should retain uncertainty.

### 11.5 Long-lived reverberation

Low attenuation in some lunar interior models and strong near-surface scattering can yield unusually persistent signals. Do not assume Earth-like coda durations or attenuation. Use body-specific calibrated profiles.

## 12. Mars-like planets and atmospheric effects

### 12.1 InSight impact detections

NASA's InSight mission detected seismic waves from meteoroid impacts and linked them with newly imaged craters. This provided a direct connection between impact source, seismic record and orbital confirmation. The 2021 events showed that impacts can be located and used to investigate the crust.

### 12.2 Source-depth and propagation constraints

Subsequent analysis associated additional impacts with seismic signals and showed that some impact-generated waves can sample deeper structures than initially expected. In 2025, systematic work expanded the catalog and refined the understanding of seismic propagation paths. This is important evidence that impact events can act as natural calibration sources.

### 12.3 Atmospheric acoustic observations

Mars's thin atmosphere still supports acoustic propagation, but its density, temperature profile, wind and composition alter signal strength and spectral arrival. Atmospheric acoustic and seismic observations should be coupled but not conflated.

### 12.4 Dust and seasonal effects

Dust, seasonal temperature gradients and atmospheric circulation can alter sensor noise and acoustic propagation. Surface dust can also affect lander coupling and local thermal behavior. These are observation-system effects, not changes in the impact's original source.

## 13. Icy moons and ocean worlds

### 13.1 Ice is not simply rock

Ice has elastic properties, temperature-dependent rheology, fractures, porosity, brine inclusions, grain boundaries and possible anisotropy. Near-surface thermal gradients and tidal stresses can produce cracking and seismic sources. Attenuation and wave speeds differ from silicate rock.

### 13.2 Ice shell over liquid ocean

A global liquid ocean changes the wavefield fundamentally. The ocean cannot carry ordinary shear waves, partially decouples ice-shell motion from the rocky interior, and creates specialized interface and guided phases. Classical Earth phase labels may be insufficient.

### 13.3 High-pressure ice layers

On sufficiently large icy bodies, high-pressure ice phases may occur between the ocean and rocky mantle. Seismic travel times and converted phases could constrain these layers, ocean depth and composition.

### 13.4 Enceladus and 3D ice geometry

Recent seismic wavefield modelling of Enceladus emphasizes the importance of three-dimensional ice-shell thickness and realistic thermal structure. The study finds candidate instrument detectability for modelled signals, while demonstrating that source and receiver location affect inversion capability. This is a strong reason not to approximate all icy shells as flat, uniform layers.

### 13.5 Tidal cracking and cryoseismicity

Tidal deformation can load faults and fractures cyclically. Icequake sources may be tensile, shear, or mixed mode and can occur at different depths. Their temporal relation to orbital phase can help distinguish tidal sources from impacts.

### 13.6 Ocean habitability constraints

Seismic observations may constrain ocean depth, salinity, ice-shell thickness, basal interfaces and the structure of high-pressure ice. These properties influence chemical exchange between water and rock and therefore potential habitability. A game model should not infer life from a seismic signature; seismology constrains physical conditions, not biology directly.

## 14. Acoustic and seismic behavior across planetary classes

| Planetary setting | Dominant propagation considerations | Distinctive observation implications |
|---|---|---|
| Airless rocky body | Regolith scattering, fractured crust, no atmospheric sound | Long coda; seismic and optical/ejecta channels |
| Thin-atmosphere rocky planet | Crust/mantle phases plus weak atmospheric acoustics | Seismic-acoustic joint detections possible |
| Dense-atmosphere rocky planet | Strong atmospheric pressure-wave channel and ground coupling | Airbursts may dominate remote acoustic records |
| Ocean-covered world | Water acoustics, seafloor coupling, tsunami generation | Hydroacoustic and seismic channels differ |
| Icy ocean world | Ice-shell waves, ocean decoupling, high-pressure ice | Specialized phases; ocean properties potentially inferable |
| Small differentiated body | Global curvature and short path lengths strongly affect phases | Whole-body reverberation may occur at distinctive times |
| Highly porous primitive body | Compaction and granular dissipation dominate | Low seismic efficiency and strong local damage possible |

These are broad physical regimes, not fixed templates. Each generated world should derive behavior from its own structure.

## 15. Seismic instrumentation and observation networks

### 15.1 Instrument types

- broadband seismometers for broad frequency ranges and long-period motion;
- short-period seismometers for higher-frequency events;
- geophones for selected higher-frequency ground motion;
- accelerometers for strong local motion;
- pressure sensors and hydrophones for acoustic channels;
- infrasound microphones for atmospheric pressure waves;
- strainmeters and tiltmeters for deformation;
- orbital imaging for crater confirmation and surface change;
- magnetometers and plasma instruments for other impact channels.

No single instrument observes the complete event.

### 15.2 Instrument coupling and installation

A seismometer's contact with the ground, thermal stability, wind shielding, tilt, leveling and local substrate affect the record. A poorly coupled instrument may miss real signals or record local artifacts. Instrument noise and self-noise establish detection limits.

### 15.3 Network geometry

Multiple stations improve source location and distinguish source mechanism from path effects. Sparse single-station deployments need polarization, phase timing, known event catalogs and prior structure models. Network design must account for terrain, power, communications, survivability and expected source distribution.

### 15.4 Sampling and dynamic range

Sampling rate must capture the target frequency band without aliasing. Dynamic range must accommodate weak distant events and strong local transients. Saturation, clipping, timing drift and data gaps can corrupt source estimates.

### 15.5 Clock synchronization

Precise event timing is essential for travel-time analysis and multi-sensor association. A simulation archive should preserve a monotonic authoritative event time plus sensor clock offset, drift and uncertainty. Sensor-local timestamps should never silently replace world time.

## 16. Waveform processing and event association

### 16.1 Preprocessing

Typical processing may include instrument-response correction, detrending, demeaning, filtering, resampling, orientation correction and quality control. Each operation changes the waveform and must be recorded as provenance.

### 16.2 Detection

Short-term/long-term average ratios, energy detectors, polarization, matched filters and machine-learning classifiers can identify candidate events. Thresholds must adapt to instrument noise and environmental conditions. A detection is not yet a confirmed impact.

### 16.3 Phase picking

P and S arrival picks, surface-wave packets, acoustic arrivals and coda boundaries carry uncertainty. Automated picks should preserve confidence intervals rather than one falsely exact time.

### 16.4 Event association

A candidate seismic event can be associated with:
- a newly observed crater;
- an atmospheric entry or airburst;
- a known artificial impact;
- a tectonic or cryoseismic event;
- a landslide or collapse;
- a sensor artifact.

Association should use timing, location, waveform, source physics and independent observations. Retain alternative hypotheses and confidence scores.

### 16.5 Source inversion

Inversion estimates source location, depth, origin time, mechanism and size from observations. Results depend on the assumed velocity model, attenuation, station geometry and noise. Source and structure trade off: a wrong interior model can bias event location or magnitude.

### 16.6 Magnitude and energy

Magnitude scales are calibrated to specific source and frequency conventions. A magnitude value should not be treated as a direct universal measure of total impact kinetic energy. For Seedrift, retain raw physical event quantities and observation-derived magnitude estimates as separate fields.

## 17. Seismic tomography and planetary interior inference

### 17.1 Travel-time tomography

Travel times from many source-receiver paths can constrain velocity anomalies. Coverage, ray geometry, source location and regularization determine resolution. Sparse planetary networks yield broad constraints, not arbitrary high-resolution maps.

### 17.2 Waveform tomography

Full-waveform approaches use amplitude, phase and waveform shape. They are more information-rich but computationally expensive and sensitive to model error.

### 17.3 Attenuation tomography

Amplitude and spectral decay can constrain Q structure, but source strength, scattering and instrument response must be separated from intrinsic attenuation.

### 17.4 Receiver functions and converted phases

Converted phases can constrain interfaces such as crust-mantle boundaries or ice-ocean boundaries. Their interpretation depends on source geometry, polarization and velocity structure.

### 17.5 Joint inversion

Seismic data can be combined with gravity, topography, moment of inertia, magnetic fields, heat flow, orbital observations and geochemistry. Joint inference reduces ambiguity but requires consistent uncertainty and physical priors.

### 17.6 Geological interpretation limits

A seismic anomaly does not uniquely identify a material or process. Temperature, composition, melt, fluids, porosity and anisotropy can produce overlapping effects. Seedrift should store the inferred parameter and its uncertainty, not convert it into an unsupported definitive material label.

## 18. Geological and environmental archives

### 18.1 Crater-seismic catalogs

Known craters paired with waveform records can calibrate impact source scaling and path models. The catalog should preserve crater diameter, morphology, ejecta, impact angle constraints, location uncertainty and image provenance.

### 18.2 Permanent deformation

Fault offsets, landslide deposits, liquefaction structures, fracture networks and crater modification preserve evidence of strong shaking. These are geological archives, not direct waveform records.

### 18.3 Sedimentary and ecological records

Earthquakes and impacts can leave sedimentary event beds, disturbance horizons, ecological mortality or succession signals. Interpretation must distinguish impact effects from storms, floods, volcanic eruptions and ordinary landscape evolution.

### 18.4 Regolith memory

Compaction, grain-size sorting, fracture density and altered permeability can preserve cumulative disturbance. This memory can affect future impacts and biological colonization.

### 18.5 Archive provenance

Each observation should retain the event identity, sensor identity, processing chain, calibration state, location and time uncertainty, and interpretation version. Never overwrite raw observations with derived classifications.

## 19. Numerical methods and model hierarchy

### 19.1 Full elastodynamics

Continuum elastodynamic solvers can represent wave propagation in heterogeneous media but require fine spatial and temporal resolution, especially at high frequencies. Global, high-resolution, real-time simulation is not a practical default for a game-scale planetary world.

### 19.2 Finite difference and finite element methods

Finite-difference methods are efficient on structured grids; finite-element methods handle complex geometry and material interfaces. Spectral-element methods are useful for large-scale wave propagation with curved geometry. Each has numerical dispersion, stability and mesh-resolution constraints.

### 19.3 Discontinuous and particle methods

Discontinuous Galerkin, discrete-element and particle approaches can represent discontinuities, granular motion or complex local source zones, but are computationally expensive. Use them selectively for offline research or local high-detail scenarios.

### 19.4 Reduced-order and ray methods

Travel-time rays, phase tables, modal bases, transfer functions and calibrated impulse responses can provide bounded approximations. Rays are less reliable near caustics, strong heterogeneity, diffraction and complex waveguides. Reduced models must expose their valid range.

### 19.5 Multiscale split

A practical hierarchy:
1. **Impact source:** event-level energy/momentum partition and source-time function.
2. **Near field:** crater excavation, permanent displacement, compaction and damage.
3. **Regional wavefield:** bounded phase propagation and attenuation through material layers.
4. **Global response:** selected normal modes and long-period oscillation envelopes.
5. **Triggered response:** fault-segment and slope-stability event logic.
6. **Acoustic response:** atmosphere/ocean propagation in their own media.
7. **Observation:** sensor response, detection thresholds and uncertainty.

The layers communicate through explicit energy, stress, displacement and event interfaces.

## 20. Proposed Seedrift architecture

These are proposed design boundaries, not existing runtime classes.

### 20.1 ImpactSeismicSourceModel

Consumes the impact event's mass, velocity, angle, target state and source geometry. Produces a source-time function, source tensor approximation, seismic energy estimate and uncertainty. It must reconcile with the existing impact energy ledger and never duplicate the full impact energy as seismic energy.

### 20.2 PlanetarySeismicStructureService

Provides layered density, P/S velocities, attenuation, anisotropy, interfaces, porosity and phase state. It derives these from generated interior and crust models or from explicitly authored reduced profiles.

### 20.3 SeismicWavePropagationService

Propagates bounded regional phase packets or reduced wavefield responses. It handles travel times, geometric spreading, attenuation, scattering, conversion and waveguide behavior within a documented approximation domain.

### 20.4 PlanetaryNormalModeService

Stores or evaluates a bounded set of body-specific normal modes. It receives source projections and emits deterministic modal responses with damping. Avoid computing a full eigenproblem during gameplay.

### 20.5 FaultAndTriggeredSeismicityService

Maintains explicit fault-segment state and evaluates dynamic/static stress perturbations, failure proximity, delayed response and bounded aftershock sequences. Domain-owned tectonic state remains authoritative.

### 20.6 SeismicSlopeFailureCoupler

Consumes local shaking intensity and duration together with geomorphology-owned slope stability. Emits landslide or rockfall events through the hazard orchestrator. It does not directly rewrite terrain outside the geomorphology owner.

### 20.7 AtmosphericAcousticPropagationService

Handles pressure-wave sources, wind/temperature propagation, infrasound and acoustic arrivals. It is distinct from the existing local creature/player acoustics system.

### 20.8 OceanAcousticAndSeafloorCoupler

Handles water-column acoustic propagation, seafloor loading and hydrophone observation. It integrates with marine and hydrological systems without duplicating water mass.

### 20.9 SeismicObservationNetwork

Stores station location, orientation, instrument response, noise, clock error, sampling, coupling quality, health and data availability.

### 20.10 SeismicEventAssociationService

Associates candidate detections with impact, tectonic, cryoseismic, collapse or atmospheric events. It preserves competing hypotheses and confidence.

### 20.11 PlanetarySeismicArchive

Persists raw waveform summaries, event catalogs, crater links, derived source estimates, uncertainty, processing provenance and geological observations.

## 21. Data contracts and conservation

### 21.1 Impact energy partition

Each impact event should have a single energy ledger. Seismic radiation is one destination. Near-field deformation, heat, ejecta, melt, vapor, acoustic radiation and unresolved energy must not be double-counted.

### 21.2 Wave energy

Propagation should account for geometric redistribution, reflection/transmission, scattering and intrinsic dissipation. Scattered energy is not automatically destroyed. If a reduced model removes it from coherent phases, record a scattered-energy budget or bounded coda representation.

### 21.3 Mechanical work and heat

Attenuation converts mechanical energy to heat. If the thermal model consumes this contribution, it must be delivered as a bounded heat transfer with provenance. Do not add the full source energy again to the regional thermal store.

### 21.4 Material transfer

Landslides, ejecta and crater collapse transfer mass between geological stores. Seismicity itself does not create or destroy rock. Connect with the geomorphology sediment ledger and impact ejecta ledger.

### 21.5 Water and ice

Pore pressure, ocean loading and ice-shell deformation alter mechanical response, but water and ice inventories remain owned by hydrology, ocean and cryosphere systems. Seismic solvers read physical state and emit explicit transfers only when a process actually moves mass.

## 22. Deterministic scheduling and performance

- Use stable event IDs derived from world seed, source identity and event sequence.
- Separate authoritative simulation time from sensor-local time.
- Use fixed-step or event-time integration for state changes; avoid frame-rate-dependent wave propagation.
- Represent far-field propagation as scheduled arrivals or bounded packets rather than updating every cell globally.
- Limit active regional wave packets, triggered fault evaluations, modal responses and observation records.
- Aggregate distant low-energy events into statistical archives only when individual identity is no longer required.
- Preserve deterministic ordering for simultaneous arrivals and competing triggers.
- Use seeded uncertainty sampling with recorded seed and model version.
- Persist event lineage so a secondary landslide or triggered quake can be traced to the parent impact.
- Use local detail near the player and progressively coarser propagation at distance, while preserving arrival timing and energy envelopes.
- Do not let visual camera shake define physical seismic intensity; presentation is a consumer of physical event state.

## 23. Integration with existing Seedrift research and foundations

### 23.1 Existing foundations that can inform this work

- Planetary impacts research defines impact populations, atmospheric entry, cratering, ejecta and aftermath.
- Tectonics and mantle-convection research defines long-term interior evolution and tectonic regimes.
- Fracture/seismicity research covers fracture growth, fault activation, multiphase flow and pressure-triggered sequences.
- Natural-hazards research provides cascading-event lineage and recovery concepts.
- Geomorphology research provides slope processes, sediment transport and landscape memory.
- Cryosphere research provides ice mechanics, glaciers, sea ice and permafrost.
- Ocean and freshwater research provide water-column, seafloor and hydrological contexts.
- Atmospheric research provides circulation, weather, pressure and acoustic propagation context.
- Geodesy research provides planetary reference frames and spatial localization.
- Impact-generated plasma/electrical research provides independent electromagnetic observations.

### 23.2 Runtime facts and limits

The feature branch has a deterministic regional fixed-step simulation, seeded planetary sampling, a simplified tectonic plate-boundary model, a shared physical surface-material contract, regional hydrology, atmosphere/weather approximations, and bounded hazard/ecology systems. The current tectonic model is not a time-evolving mantle-convection solver. The physical surface contract does not yet constitute a full elastodynamic material model. The existing acoustics system is bounded local creature/player sound propagation and does not provide planetary seismic or infrasound propagation.

Therefore none of the proposed planetary seismic services should be described as implemented merely because related foundations exist.

### 23.3 Ownership boundaries

- Impact system owns source event and incident energy.
- Interior/geology owns material and structural state.
- Seismic propagation owns wave transport and mechanical energy redistribution.
- Tectonics owns fault state and tectonic stress history.
- Geomorphology owns slope failure and sediment movement.
- Atmosphere owns atmospheric pressure-wave propagation.
- Ocean owns water-column acoustics and hydrodynamic response.
- Cryosphere owns ice fracture and ice deformation.
- Hazard orchestrator owns causal event sequencing, not the physical state of every domain.
- Observation network owns sensor records and uncertainty, not world truth.

## 24. Integrated scenarios for design and future implementation

1. **Airless regolith impact:** a small impact creates an isotropic-like source, compacts local regolith, launches scattered body waves and a long coda, and produces no atmospheric sound.
2. **Mars-like fragmenting bolide:** atmospheric fragmentation produces a pressure wave; several fragments impact and create separate seismic sources; orbital imaging later confirms crater locations.
3. **Large basin-forming impact:** near-field excavation and collapse dominate locally, while regional waves and selected global modes produce a long-lived planetary response.
4. **Impact near a critically stressed fault:** transient dynamic stress perturbs a fault segment; it may or may not rupture depending on its pre-event state.
5. **Impact-triggered slope failure:** shaking exceeds a local stability threshold, producing a rockfall or landslide that transfers sediment downslope.
6. **Ocean impact:** water-column acoustic waves, seafloor loading, tsunami generation and atmospheric pressure waves occur as distinct coupled responses.
7. **Thin-shell ocean world:** impact waves travel through ice, interact with a liquid ocean and may produce distinctive guided/interface arrivals.
8. **Tidal icequake versus impact:** periodic source timing and waveform characteristics help classify an ice-shell event while retaining uncertainty.
9. **Repeated impacts:** modal responses overlap; the simulation preserves phase and damping rather than summing arbitrary global shake.
10. **Sparse single-station observation:** a sensor detects an event but location remains uncertain; crater imagery and polarization narrow the candidate source region.
11. **Hydrothermal damage zone:** impact fractures alter permeability; fluid pressure and thermal changes modify later fault stability and hydrothermal flow.
12. **Geological memory:** repeated shaking compacts regolith, increases fracture connectivity and changes future seismic attenuation and slope stability.

## 25. Validation strategy for a future implementation

No validation or runtime test is claimed by this research document. When implementation is explicitly authorized, validation should include:

- energy partition never exceeds incident impact energy;
- no S-wave propagation through ideal fluid layers;
- atmospheric sound is absent in vacuum;
- travel times remain causal and consistent with configured velocities;
- attenuation and geometric spreading do not create energy;
- scattering transfers coherent energy into bounded scattered/coda energy rather than silently destroying it;
- source and receiver coordinate frames are consistent on a sphere;
- event ordering is deterministic under time acceleration and save/restore;
- fault triggering is conditional on pre-event stress and orientation;
- seismic shaking does not automatically trigger every nearby fault;
- slope failure transfers mass through the authoritative geomorphology ledger;
- water/ice state remains owned by the hydrology/ocean/cryosphere systems;
- sensor response and noise can produce missed detections and false positives;
- event association preserves uncertainty and competing hypotheses;
- distant event aggregation does not erase causality required by player-visible outcomes.

## 26. Open scientific uncertainties and model limitations

- Impact seismic coupling efficiency remains highly dependent on source and target conditions.
- Extrapolation from laboratory impacts to natural planetary scales is uncertain.
- Source duration and tensor may be poorly constrained for fragmented or oblique impacts.
- Strong scattering can make source location non-unique.
- Attenuation and scattering are difficult to separate with sparse station geometry.
- Planetary interior models trade off temperature, composition, melt, porosity and anisotropy.
- Fault triggering depends on pre-existing stress, which is rarely known precisely.
- Icy-world seismic behavior is modelled but has not yet been directly measured by a deployed seismometer on an ocean world.
- Atmosphere and ocean coupling can contaminate or complicate seismic records.
- Sensor installation and clock quality can dominate small-signal detectability.
- A game-scale reduced model cannot claim predictive earthquake forecasting or high-resolution seismic tomography.

Every output should expose model scope, uncertainty and provenance. Scientific uncertainty is part of the simulated observation, not a defect to conceal.

## 27. Implementation dependency order

If implementation is later authorized, the recommended order is:

1. Define shared impact event and energy-partition contract.
2. Define planetary layered seismic material profiles from existing generated world state.
3. Implement source-time and source-mechanism approximations with uncertainty.
4. Implement bounded regional P/S/surface phase travel and attenuation.
5. Add near-field damage and persistent regolith/fracture changes through domain-owned interfaces.
6. Add observation stations and instrument response before claiming detectable events.
7. Add event detection, phase picking and source association.
8. Integrate fault triggering and slope failure through tectonics and geomorphology ownership.
9. Add atmospheric and ocean acoustic propagation as separate media.
10. Add selected normal-mode response for large events.
11. Add icy-world-specific wave families and high-pressure ice layers.
12. Add inversion and archive-derived interior constraints only after synthetic and observational provenance is reliable.

Do not start with a global finite-element solver or a universal magnitude-to-shake radius.

## 28. Further research topics exposed

The completed scope exposes several additional domains that deserve their own full research documents:

- planetary seismic noise, instrument self-noise and environmental noise climatology;
- earthquake source physics, rupture dynamics, friction laws and fault-network evolution;
- planetary gravity waves, atmospheric tides and acoustic-gravity wave coupling;
- tsunami generation, propagation, coastal run-up and impact-generated ocean waves;
- granular regolith mechanics, compaction, seismic velocity evolution and impact gardening;
- cryoseismicity, tidal fracture mechanics and ice-shell fault networks;
- seismic constraints on ocean chemistry, high-pressure ice and ocean-rock exchange;
- planetary geophysical data assimilation, Bayesian inversion and uncertainty propagation;
- impact-generated thermal anomalies, hydrothermal circulation and long-lived alteration;
- coupled seismic, electromagnetic, optical, acoustic and orbital event observatories;
- planetary interior reference models and comparative seismology across body classes;
- seismic effects on ecosystems, subterranean habitats and microbial refugia;
- seismic risk, infrastructure response and long-term settlement planning;
- computational wave propagation on spherical meshes and deterministic reduced-order solvers.

These should be treated as connected but distinct research topics. In particular, earthquake rupture physics is not identical to impact-source physics; tsunami hydrodynamics is not identical to acoustic propagation; and seismic observation/inversion is not identical to the physical wavefield.

## 29. Selected scientific and institutional references

1. Daubar, I. J. et al. (2018), *Impact-Seismic Investigations of the InSight Mission*, Space Science Reviews. Review of impact detection and seismic source expectations for Mars.
2. Garcia, R. F. et al. (2020), *Lunar Seismology: A Data and Instrumentation Review*, Space Science Reviews. Apollo seismic network, impact records, instrumentation and lunar wave propagation.
3. Lognonné, P. et al. (2022), *Newly formed craters on Mars located using seismic and acoustic wave data from InSight*, Nature Geoscience. Direct association of impact craters with seismic and acoustic observations.
4. NASA/JPL (2022), *NASA's InSight 'Hears' Its First Meteoroid Impacts on Mars*. Mission account of four impact detections and orbital crater confirmation.
5. NASA/JPL (2022), *InSight Detects an Impact for the First Time*. Seismic and imaging confirmation of a Martian impact.
6. NASA/JPL (2022), *NASA's InSight Lander Detects Stunning Meteoroid Impact on Mars*. Large impact, seismic magnitude and exposed subsurface ice.
7. Panning et al. (2018), *Seismic Wave Propagation in Icy Ocean Worlds*, Journal of Geophysical Research: Planets. Wave families and seismic propagation in ice-ocean interiors.
8. Dapré et al. (2025), *Seismic Wavefield Modeling of Enceladus: Challenges and Opportunities Presented by a 3D Ice Shell*, Journal of Geophysical Research: Planets. Three-dimensional ice-shell structure and candidate instrument detectability.
9. NASA/JPL (2025), *NASA's InSight Finds Marsquakes From Meteoroids Go Deeper Than Expected*. New impact associations and implications for Martian interior sampling.
10. (2025), *New Impacts on Mars: Systematic Identification and Association With InSight Seismic Events*, Geophysical Research Letters. Expanded crater catalog and candidate seismic associations.
11. (2025), *New Impacts on Mars: Unraveling Seismic Propagation Paths Through a Cerberus Fossae Impact Detection*, Geophysical Research Letters. Propagation-path constraints from a new impact association.
12. (2026), *Investigating the Detectability of Body Wave Phases From Tidal Ice Cracking Events on Titan With the Dragonfly Short-Period Seismometer*, Journal of Geophysical Research: Planets. Modelled icequake detectability and instrument limitations.

## 30. Final design principles

1. Treat impact seismicity as a multi-stage, multi-medium event.
2. Keep impact source physics distinct from wave propagation and sensor observation.
3. Partition energy once and preserve mechanical, thermal and material accounting.
4. Use body-specific interior structure; do not impose Earth assumptions on all worlds.
5. Represent uncertainty in coupling, propagation, source location and event association.
6. Distinguish intrinsic attenuation from scattering and geometric spreading.
7. Treat triggered faulting and landslides as conditional domain-owned responses.
8. Keep seismic, atmospheric acoustic, ocean acoustic, electromagnetic and optical channels distinct.
9. Use reduced-order deterministic models for real-time simulation and reserve high-fidelity solvers for offline work.
10. Preserve raw observations, derived interpretations and geological memory as separate records.

**Bottom line:** Seedrift can eventually make impacts geologically consequential at planetary scale without simulating every elastic wave in real time. The credible route is a layered deterministic model: physically grounded source partition, body-specific propagation profiles, bounded regional wave packets and normal modes, conditional domain-owned consequences, and imperfect sensor observations with explicit uncertainty.