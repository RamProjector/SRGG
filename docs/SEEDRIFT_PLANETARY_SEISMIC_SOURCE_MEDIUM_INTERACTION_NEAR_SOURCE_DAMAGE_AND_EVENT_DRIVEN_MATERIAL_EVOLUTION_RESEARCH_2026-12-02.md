# Planetary Seismic Source–Medium Interaction, Near-Source Damage and Event-Driven Material Evolution
## Seedrift research and systems-design study — 2026-12-02

**Status:** Research and proposed architecture. No runtime implementation, tests, audits or validation are claimed.

## Executive synthesis

A seismic source is not simply a point that emits a waveform into a passive medium. Impacts, tectonic rupture, volcanic fluid movement, thermal cracking, tidal icequakes and granular rearrangements create stress transients and irreversible changes in the material around them. The source process and its near field can involve shock compression, plastic deformation, frictional slip, tensile opening, grain crushing, pore-pressure change, melt/vapor production, damage localization and residual stress. These processes determine how much energy is radiated, at what frequencies, in which directions, and how the medium will transmit later events.

The most important architecture decision is to couple source generation to a versioned near-source material update, then hand off a physically consistent wavefield to the regional propagation system. Do not represent an impact as both a full shock simulation and an independently invented seismic pulse: that double-counts energy. Do not let a far-field elastic solver receive shock-dominated states outside its constitutive validity. Do not let the inferred seismic model overwrite the authoritative physical damage state.

Recent work provides especially useful evidence for this architecture. A 2026 impact study couples an iSALE shock-physics calculation to a conventional elastic wave solver, transferring the field once the shock has attenuated and the elastic wave dominates. A 2026 SPH study simulates cratering and seismic signals in sand targets, linking granular target structure, crater scaling and measured surface acceleration. Dynamic-rupture research shows that off-fault damage changes rupture speed, energy dissipation, source-time functions and high-frequency radiation; a 2025 soft-sediment study reports that off-fault damage can be a major part of fracture-energy expenditure. These findings support explicit energy accounting and a source-to-propagation handoff, not a single undifferentiated earthquake event.

## 1. Scope and conceptual boundaries

This study covers:
- impact shock, crater formation and impact-generated seismic radiation;
- tectonic rupture nucleation, propagation, arrest and off-fault damage;
- fracture mechanics, damage-breakage, frictional heating and residual stress;
- volcanic and hydrothermal fluid-driven sources;
- thermal, tidal and cryogenic cracking;
- pore-pressure transients, fluid migration and poroelastic source effects;
- granular compaction, grain crushing and rubble-pile rearrangement;
- source-time functions, moment tensors, force couples and volumetric sources;
- near-field to far-field handoff, energy conservation and event lineage;
- post-event damage evolution, healing and subsequent event susceptibility.

Keep the following separate:
1. **Triggering condition:** impact, stress change, pressure increase, thermal gradient, tidal loading or fluid injection.
2. **Source process:** slip, crack opening/closure, collapse, grain rearrangement, explosion/implosion or distributed deformation.
3. **Near-source zone:** nonlinear deformation, shock, damage, friction, compaction, melt, fluid flow and residual stress.
4. **Seismic radiation:** the propagating elastic/acoustic component leaving the nonlinear source region.
5. **Regional propagation:** the wavefield travelling through the surrounding heterogeneous medium.
6. **Observation:** sensor/platform coupling, instrument response, noise and sampling.
7. **Inference:** source location, mechanism, magnitude, material properties and uncertainty.

A source model can be deterministic physical truth in the simulation while its observational reconstruction remains uncertain. The two must not share mutable state.

## 2. Seismic source as a space-time boundary-value problem

A source should be represented by a finite spatial support and time history whenever its size or duration is relevant to the wavelengths being modeled. A point-source approximation is useful when the source dimension is small relative to wavelength and the receiver is sufficiently far away. Near-field observations, high frequencies, extended rupture and impact processes often violate that approximation.

Source representations include:
- force or body-force history;
- moment tensor history;
- finite fault slip and rupture-front evolution;
- tensile crack opening/closure;
- volumetric expansion/collapse;
- distributed impact pressure and momentum deposition;
- granular impulse/contact-network rearrangement;
- fluid pressure or mass injection into a compliant cavity;
- coupled source combinations.

A moment tensor is a compact representation of seismic radiation, not a complete record of source physics. A non-double-couple component may be consistent with volumetric deformation or complex force systems, but it is not a unique diagnosis of magma, fluid, explosion or crack geometry. Preserve the full source model when available and derive reduced representations with explicit approximation metadata.

## 3. Energy partition and event ledger

Mechanical energy released by a source can be partitioned among:
- radiated seismic energy;
- frictional heat;
- fracture-surface creation and damage;
- irreversible plastic deformation and compaction;
- kinetic energy of ejecta, fragments or moving material;
- shock compression and residual strain energy;
- melt, vaporization and phase changes;
- fluid motion and pressure work;
- gravitational potential changes;
- acoustic, atmospheric or oceanic radiation;
- chemical or electromagnetic channels where physically justified.

The partition depends on source type, material, geometry, pressure, temperature, strain rate, porosity, saturation and scale. There is no universal seismic coupling efficiency that can be applied to all planets and events.

Use an event energy ledger:
\[
E_{\mathrm{available}} + W_{\mathrm{external}}
= E_{\mathrm{seismic}} + E_{\mathrm{fracture}} + E_{\mathrm{friction}}
+ E_{\mathrm{plastic}} + E_{\mathrm{thermal}} + E_{\mathrm{ejecta}}
+ E_{\mathrm{fluid}} + E_{\mathrm{other}} + E_{\mathrm{residual}}.
\]
The terms must be defined consistently for the model. Do not count the same dissipated energy as both fracture work and heat unless the model explicitly tracks the conversion sequence. Numerical residual is a diagnostic, not a physical sink to hide in an “other” category.

Track mass, momentum and energy transfers for impacts and fluid injection. For rupture, track elastic strain-energy release, fault frictional work, off-fault damage work, radiated energy and remaining kinetic/elastic energy. Preserve uncertainty where observational energy budgets cannot resolve every term.

## 4. Impact source mechanics

Hypervelocity impacts involve compression shocks, release waves, excavation flow, material strength, porosity compaction, fragmentation, melting and vaporization. The early source region is not adequately described by small-strain linear elasticity. The pressure and strain-rate fields vary rapidly, and material response depends on an equation of state and strength/damage model.

A physically grounded impact workflow:
1. Define impactor mass, velocity, density, shape, angle and composition.
2. Define target layering, porosity, strength, temperature, gravity and material equations of state.
3. Resolve shock propagation, compression, release, excavation and damage with a hydrocode or suitable continuum/particle method.
4. Track ejecta, crater growth, compaction, fracture, melt/vapor and residual deformation.
5. Identify the region/time where shock-dominated nonlinear behavior has decayed sufficiently for a seismic constitutive model to be valid.
6. Transfer displacement, velocity, stress/traction or equivalent boundary data to a regional wave solver.
7. Verify that the handoff preserves relevant wavefield content and energy flux.
8. Apply receiver/platform/instrument response separately.

A recent coupled impact-seismology method follows this broad pattern by using iSALE for the impact stage and an elastic wave solver after the shock has attenuated. This is an important architectural precedent: specialized solvers can exchange versioned fields rather than forcing one numerical method to handle every physical regime.

## 5. Impact coupling in granular and porous targets

Regolith and granular targets alter impact coupling through pore collapse, grain rearrangement, contact friction, fragmentation and compaction. A close-packed-sphere or SPH representation can capture some aspects of grain-scale response, but its calibration and scale transfer must be explicit. A 2026 sand-target SPH study reports agreement between modeled crater scaling and glass/quartz sand experiments, and compares surface acceleration against impact measurements.

For Seedrift, distinguish:
- loose, low-cohesion regolith;
- compacted regolith;
- fractured bedrock;
- porous sedimentary layers;
- blocky ejecta and breccia;
- cohesive/cemented granular material;
- rubble-pile interiors under weak gravity.

Porosity affects shock attenuation and compaction; grain-size distribution and contact stiffness affect seismic transmission after the impact; cohesion changes crater formation and damage. A single “soft ground” coefficient cannot reproduce these different regimes.

Use effective compaction laws at broad scale, with discrete-element or SPH calibration for selected local experiments. Record the regime and validity range of each law. For small bodies, low confining pressure may preserve voids and weak contacts; Earth-like regolith compaction assumptions are not transferable without adjustment.

## 6. Tectonic rupture nucleation and dynamic propagation

A tectonic earthquake begins when a fault patch becomes unstable under its stress, frictional state, fluid pressure and loading history. Rupture propagation is governed by frictional constitutive behavior, stress heterogeneity, fault geometry, normal stress, dynamic weakening and energy dissipation. Rupture may accelerate, decelerate, branch, arrest or transition between pulse-like and crack-like behavior.

The source model should represent:
- fault geometry and roughness;
- initial stress tensor and effective normal stress;
- friction law and parameterization;
- state variables and loading history;
- nucleation patch and perturbation;
- slip, slip rate and rupture-front evolution;
- off-fault constitutive response;
- boundary and neighboring-fault conditions.

A static source-time function or moment tensor is a reduced output from this process. It should not be treated as a substitute for dynamic rupture when studying near-fault ground motion, rupture arrest, branching, high-frequency radiation or damage evolution.

## 7. Off-fault damage and fracture energy

Rupture generates damage outside the principal slip surface. Distributed microcracking, tensile wing cracks, shear bands, pulverization, brecciation and granularization can absorb energy, reduce elastic moduli, change wave speeds and generate additional high-frequency radiation.

The 2024 dynamic-rupture study combining continuum damage-breakage with slip-weakening friction finds competition between localized fault slip and inelastic bulk deformation. A 2024 fully dynamic cycle-model study finds damage zones can alter rupture patterns, source-time functions and near-field ground motion, including back-propagating fronts and enhanced high-frequency radiation. A 2025 3D damage-breakage study reports enhanced radiation above 1 Hz and damage-regime transitions from distributed damage to localized shear bands. These results show that off-fault damage is part of the source physics, not just a static geological attribute.

A 2025 field/experimental study of soft sediments estimates off-fault damage may account for up to 85% of fracture energy for the studied approximately Mw 6 events and shows that this dissipation can slow or arrest shallow rupture. This value is site- and model-specific; it must not become a universal Seedrift constant.

Represent damage with physically interpretable state variables such as crack density, damage tensor, porosity increase, stiffness degradation, plastic strain, fracture energy consumption and granularization fraction. Avoid a single unbounded scalar that simultaneously means microcrack density, modulus loss, permeability increase and visual rubble.

## 8. Damage-breakage and solid-to-granular transition

At low damage, a continuum solid may remain a useful approximation with reduced stiffness and increased anisotropy. Beyond a failure threshold, localized bands and fragmented zones can form; the material may transition toward a granular or blocky response. A continuum damage model may capture the approach to failure but cannot always represent post-failure grain contacts and fragment motion accurately.

Use a regime transition:
- intact elastic or viscoelastic solid;
- distributed microdamage;
- localized fracture and shear bands;
- fragmented/brecciated material;
- granular/contact-dominated material.

Transition criteria should depend on constitutive state, not merely event magnitude. The transition should preserve mass and momentum and should not create or destroy material. The new regime may require different solvers and constitutive parameters.

Mesh objectivity is critical. Softening damage laws can localize into mesh-dependent bands unless regularized through nonlocal, gradient, phase-field, cohesive-zone or other appropriate approaches. Research results must identify the regularization length and resolution dependence. A visually narrow damage band is not evidence of a physically resolved fracture.

## 9. Fault-zone architecture and memory

Fault zones contain a fault core, principal slip zone, damage zone and surrounding host rock, with variable thickness, mineral fill, fluid pathways, roughness and inherited structures. Previous events leave residual stress, fractures, gouge, permeability changes, healing and altered stiffness. This geological memory can influence future nucleation and propagation.

Store separately:
- permanent fault geometry and mapped structures;
- event-generated damage;
- stress and strain state;
- frictional/state variables;
- pore pressure and fluid connectivity;
- healing/cementation state;
- thermal anomaly and frictional heat;
- uncertain or inferred damage from observations.

Do not erase old damage at the end of an event. Do not assume damage monotonically increases: healing, mineral precipitation, compaction and stress closure can reduce some effective properties while leaving structural memory. Different state variables evolve on different timescales.

## 10. Fluid-driven and volcanic seismic sources

Volcanic and hydrothermal systems generate seismic signals through brittle failure, crack inflation/deflation, fluid movement, conduit resonance, gas slug motion, collapse and pressure transients. Long-period and very-long-period signals may involve fluid-filled crack oscillations, cavity deformation, gas movement or low-cohesion material. The source mechanism is often non-unique.

A 2024 review of volcanic VLP signals discusses fluid movement, crack/chamber inflation and deflation, gas slugs and gravitational adjustment mechanisms. A 2025 controlled-source study describes the fluid-filled crack resonance model and alternative source mechanisms for long-period events. These studies argue against mapping one waveform class to one deterministic volcanic process.

Represent a volcanic source as coupled variables:
- fluid pressure and pressure rate;
- crack/cavity geometry and compliance;
- fluid density, viscosity, compressibility and phase;
- magma/host-rock properties;
- conduit geometry and boundary conditions;
- tensile/shear failure and crack growth;
- fluid mass transfer and thermal state.

Fluid pressure can both alter effective stress and change the source radiation. Crack opening and closure can produce volumetric components; shear failure may coexist. A moment tensor is an observation-derived summary, not an exact fluid-flow movie.

## 11. Pore pressure, effective stress and hydraulic transients

Pore pressure reduces effective normal stress on faults and fractures, potentially promoting slip or opening. Fluid injection, thermal pressurization, dilatancy, compaction and fracture connectivity can cause transient pressure redistribution. Pressure diffusion and mechanical wave propagation operate on different timescales; a seismic event can be rapid while subsequent pressure equilibration is slower.

The source/medium model should exchange pressure and permeability with hydrology or hydrothermal domains through explicit contracts. Do not duplicate water mass or let the seismic system become the owner of fluid inventory. A source can create a pressure perturbation; the fluid system owns the conserved fluid transfer and later redistribution.

Distinguish:
- dynamic pore-pressure perturbation during wave passage;
- coseismic undrained response;
- postseismic diffusion;
- sustained fluid injection/withdrawal;
- fluid phase change and exsolution;
- permeability changes from damage.

If pressure is held fixed in a dynamic rupture calculation, label that approximation. If a fully coupled poroelastic calculation is used, record the fluid boundary conditions and mass balance.

## 12. Thermal cracking and thermoelastic sources

Thermal gradients and rapid temperature changes produce differential expansion/contraction, thermal stress and cracking. Sources may occur near lava flows, intrusions, impact melt, cryogenic surfaces, day-night thermal cycles, volcanic edifices and spacecraft/lander hardware. Thermal cracking may be episodic, clustered and dependent on material flaws, anisotropy and pre-existing damage.

A simple thermal stress scale depends on elastic modulus, thermal expansion coefficient and temperature change, but actual failure depends on geometry, constraints, fracture toughness, flaw population and rate. A deterministic threshold model is useful for coarse simulation but should preserve stochastic flaw sensitivity where crack timing and locations matter.

Thermal evolution and fracture mechanics should be coupled through state snapshots and explicit heat/energy transfers. Do not instantaneously convert a temperature gradient into a seismic event without a failure criterion. Do not double count thermal contraction energy as both elastic strain release and an external seismic source.

## 13. Tidal icequakes and cryogenic fracture

Icy worlds experience tidal deformation, thermal stresses, shell flexure, fracture opening/closure, basal coupling and potentially fluid-pressure changes. Ice rheology and attenuation depend strongly on temperature, grain size, fabric, impurities, pressure and frequency. A tidal stress cycle can load and unload pre-existing fractures; local geometry and friction determine whether an event occurs.

A 2026 Titan detectability study evaluates body-wave observability from tidal ice-cracking events for a proposed short-period seismometer, using source geometry, attenuation scenarios, noise and 1D interior models. Its main architectural lesson is that source size alone does not determine detectability: source mechanism, attenuation, receiver, instrument band and noise must be considered together.

Represent icequake sources with:
- tidal stress history and phase;
- local shell thickness and curvature;
- fracture orientation, length and compliance;
- ice temperature and fabric;
- ocean/basal boundary conditions;
- tensile/shear failure criteria;
- source-time function and event uncertainty.

Do not assume terrestrial rock friction laws apply unchanged to cold ice. Treat uncertain ice mechanics and shell structure as ensembles.

## 14. Near-field versus far-field physics

Near the source, deformation may be nonlinear, high amplitude and dominated by shock, friction, damage, compaction, phase change or fluid flow. Farther away, the propagating signal may be approximated by linear elastic, viscoelastic or poroelastic wave equations. The transition is not defined by a fixed distance alone: it depends on source energy, material, frequency, geometry and attenuation.

A robust handoff requires:
- a physically justified transition surface or time;
- continuity of displacement/velocity and traction or equivalent flux;
- compatible coordinate frames and units;
- source-time and phase information preserved;
- sufficient spatial and temporal bandwidth;
- energy-flux accounting;
- treatment of residual stress and changed material properties;
- validation against overlap-region calculations where feasible.

For impact events, transfer from shock physics to elastic propagation after the shock-dominated region has decayed. For rupture, the dynamic rupture solver may directly radiate waves into an elastic/viscoelastic far field, while updating the damage state. For volcanic sources, a reduced crack/fluid source may drive a regional solver if the detailed conduit physics is outside scope.

## 15. Source bandwidth, duration and finite dimensions

The radiated spectrum depends on source-time function, rupture duration, spatial extent, rupture speed, heterogeneity and source mechanism. A sudden impulse can contain broad high-frequency energy; a slow fluid or crack resonance can emphasize long periods. Finite source dimensions introduce directivity, interference and frequency-dependent radiation patterns.

Do not assign a universal source spectrum from event magnitude alone. Store:
- source geometry and spatial support;
- duration and rise/fall time;
- rupture or crack propagation speed;
- slip/opening/force history;
- frequency validity and numerical bandwidth;
- source directivity;
- uncertainty and alternative source models.

The regional solver must not receive a source waveform whose bandwidth exceeds what the near-field simulation resolved. Resampling cannot recreate missing physical frequencies.

## 16. Source uncertainty and identifiability

The same observed waveform can be explained by different combinations of source mechanism, source duration, near-source damage, propagation structure and receiver coupling. Inversion is often non-unique. Preserve alternative source models and joint uncertainty rather than reporting one precise mechanism from incomplete observations.

Separate uncertainty in:
- trigger time and location;
- source geometry and orientation;
- constitutive law;
- initial stress/pressure/temperature;
- energy partition;
- damage-zone dimensions;
- source-time function;
- handoff field;
- regional propagation;
- receiver coupling and instrument response.

Synthetic recovery experiments should vary these factors independently and jointly. A source parameter should not be declared identifiable merely because an optimizer converges.

## 17. Planetary comparative regimes

| Body/environment | Source and near-field processes | Principal uncertainty |
|---|---|---|
| Moon | impacts, shallow moonquakes, regolith compaction, fractured crust, thermal cycling | sparse station geometry, source calibration and layered regolith |
| Mars | impacts, tectonic/thermal events, volcanic legacy, atmospheric impact acoustics | source/atmosphere coupling, near-surface structure and sparse observations |
| Venus | tectonic/volcanic sources under high temperature and dense atmosphere | material rheology and observation constraints |
| Europa | tidal ice fracture, shell flexure, possible ocean coupling | shell thickness, ice rheology, fracture geometry |
| Enceladus | active polar fractures, tidal stress, fluid/thermal processes | extreme lateral thermal contrasts and unknown subsurface geometry |
| Titan | tidal icequakes, cryogenic cracking, atmospheric coupling | source size, attenuation and instrument detectability |
| Asteroids | impacts, granular rearrangement, boulder contacts, weakly confined fracture | continuum validity and low-gravity contact mechanics |

These are modeling targets and hypotheses, not claims that every source type has been observed on each body.

## 18. Numerical methods and solver coupling

No single numerical method spans all source regimes:
- **Hydrocodes:** shock compression, equation-of-state response, strength, melt/vapor and crater excavation.
- **SPH and particle methods:** large deformation, free surfaces, granular targets and fragmentation; require resolution and constitutive calibration.
- **Finite-volume methods:** conservation-focused shock and fluid dynamics.
- **Finite elements/spectral elements:** elastic/viscoelastic propagation and complex geometry.
- **Finite differences:** efficient wave propagation on structured grids.
- **Cohesive-zone/phase-field methods:** fracture nucleation and propagation with regularization.
- **Dynamic rupture solvers:** frictional slip, rupture-front evolution and seismic radiation.
- **Discrete element methods:** grain contacts, granularization and rubble piles.
- **Poroelastic solvers:** coupled solid/fluid pressure and motion.

Coupling can be sequential, one-way or fully coupled. Sequential handoff is efficient when timescales and domains separate; two-way coupling is necessary when wave-induced changes feed back strongly into the source or fluid. Record the coupling assumption and test energy/momentum consistency.

## 19. Damage-state constitutive representation

A proposed material state separates:
- elastic stiffness tensor;
- crack-density/damage tensor;
- plastic strain and compaction;
- porosity and permeability;
- fracture aperture and connectivity;
- residual stress;
- temperature and phase fractions;
- granularization/contact state;
- healing/cementation;
- fluid saturation and pressure.

Not all fields should update at the same timestep. Dynamic rupture and impact may require sub-second or finer integration; thermal healing and fluid diffusion may evolve much more slowly. Use domain-owned update clocks and immutable snapshots at event boundaries.

Damage may alter multiple properties, but those changes should be connected through constitutive rules rather than independent arbitrary multipliers. For example, crack growth can reduce stiffness, increase permeability in some orientations, and increase scattering; subsequent closure or mineralization can partly reverse some effects. The sign and magnitude depend on geometry, stress and fill.

## 20. Post-event evolution and healing

After an event, the medium may continue to evolve:
- stress redistribution and afterslip;
- pore-pressure diffusion;
- thermal relaxation and cooling;
- crack closure under confining pressure;
- mineral precipitation/cementation;
- compaction and granular settling;
- ice creep and fracture refreezing;
- fluid drainage or recharge;
- secondary failure and delayed triggering.

These processes have distinct timescales. Use event-triggered state transitions plus slower continuous or scheduled domain updates. A damage field should not disappear simply because the seismic waveform ended. Conversely, persistent damage should not be treated as permanent if a physical healing mechanism is active.

Maintain both physical truth and observational knowledge: the simulation may know a fracture exists while the observatory only infers a probability distribution for it.

## 21. Coupling to Seedrift systems

The source-medium system should integrate with existing research domains without taking ownership of their inventories:
- **Impact mechanics:** supplies impactor state, shock/strength calculations, ejecta, melt, crater geometry and damage.
- **Tectonics/geodynamics:** supplies stress loading, fault geometry, long-term deformation and thermal evolution.
- **Fracture/seismicity:** supplies damage, rupture, crack and event-source mechanisms.
- **Hydrology/hydrothermal systems:** own fluid mass, saturation, pressure diffusion and permeability-mediated transfer.
- **Cryosphere:** owns ice mass, temperature, fabric, shell geometry and ocean boundary.
- **Atmosphere/ocean:** receive acoustic or pressure disturbances through explicit coupling.
- **Wave propagation:** consumes the near-field handoff and updated medium snapshot.
- **Observatories/noise:** convert physical wavefields into sensor observations.
- **Source catalogues/tomography:** infer events and material properties; never mutate physical truth.

The source system should publish event and material-change messages with stable IDs and causal parent links.

## 22. Proposed Seedrift architecture

These are design proposals, not verified runtime classes.

### Source and trigger
- **SeismicTriggerRegistry:** external trigger conditions and source eligibility.
- **PlanetarySourceEventCoordinator:** deterministic event lifecycle and causal lineage.
- **ImpactSourcePhysicsAdapter:** impact shock, excavation and energy partition.
- **DynamicRuptureService:** fault nucleation, slip, rupture-front evolution and arrest.
- **VolcanicFluidSourceModel:** crack/cavity pressure, fluid motion and resonant sources.
- **ThermalFractureSourceModel:** thermal stress and crack activation.
- **TidalIcequakeSourceModel:** tidal loading and cryogenic fracture.
- **GranularRearrangementSourceModel:** grain/contact impulses and compaction.

### Damage and medium evolution
- **NearSourceDamageField:** spatially resolved damage and residual strain.
- **FractureEnergyLedger:** fracture, frictional, plastic and radiated energy accounting.
- **DamageBreakageConstitutiveModel:** continuum-to-granular transition.
- **FaultZoneMemoryService:** inherited fault structure, stress and healing state.
- **PorePressureTransientService:** source-induced pressure changes coordinated with hydrology.
- **PostEventHealingScheduler:** compaction, closure, cementation and thermal relaxation.
- **MaterialStateRevisionArchive:** immutable pre-event/post-event medium snapshots.

### Handoff and observation
- **NearFieldWavefieldHandoff:** source-to-regional propagation interface.
- **SourceTimeFunctionBuilder:** reduced source representations with validity metadata.
- **SourceUncertaintyEnsemble:** alternate source and damage hypotheses.
- **SeismicEnergyBudgetAuditor:** runtime accounting diagnostics (proposed; not run).
- **EventPropagationLinker:** connects source event, medium revision, propagation and observations.

## 23. Data contracts

**Source event** fields:
- event ID, parent trigger ID and revision;
- body/region coordinate frame;
- event type and physical mechanism;
- start/end time and source support;
- initial conditions and material snapshot;
- source geometry, stress/pressure/temperature;
- constitutive law and solver version;
- energy and mass budget;
- uncertainty and alternative hypotheses.

**Damage update** fields:
- event ID and before/after medium snapshot IDs;
- spatial support and coordinate frame;
- damage tensor/scalar fields with units;
- plastic strain, porosity, permeability and stiffness changes;
- residual stress and thermal state;
- transition/regularization method;
- energy consumed and uncertainty.

**Wavefield handoff** fields:
- source and medium revision IDs;
- handoff surface/domain/time;
- displacement/velocity/stress or flux data;
- sample interval, bandwidth and units;
- boundary conditions and coordinate frame;
- energy flux and numerical residual;
- interpolation/resampling method;
- solver and validity metadata.

**Observation link** fields:
- propagated waveform ID;
- station and instrument configuration;
- local site/platform coupling;
- instrument response and noise model;
- observed components and data quality;
- relation to source and medium revisions.

## 24. Failure safeguards

1. Do not represent one impact with two independent energy-generating solvers.
2. Do not hand shock-dominated fields to a linear elastic solver without a validity criterion.
3. Do not hide impact energy partition in an arbitrary seismic efficiency constant.
4. Do not count off-fault damage as both fracture energy and heat without conversion accounting.
5. Do not use a single damage scalar to stand for all mechanical, hydraulic and thermal changes.
6. Do not assume damage always increases or never heals.
7. Do not apply one terrestrial friction or fracture law to all planetary materials.
8. Do not infer a unique volcanic source from a long-period waveform alone.
9. Do not assume pore pressure and seismic waves share one timescale.
10. Do not let seismic source logic duplicate hydrological or cryospheric mass inventories.
11. Do not ignore mesh regularization in strain-softening damage models.
12. Do not use source magnitude as a substitute for source duration, geometry and mechanism.
13. Do not hand off a waveform with frequencies unresolved by the source solver.
14. Do not overwrite old medium states after post-event changes.
15. Do not treat an inferred source mechanism as authoritative physical truth.
16. Do not schedule unbounded high-resolution source simulations during interactive frames.
17. Do not equate a delayed triggered event with direct dynamic triggering without mechanism evidence.
18. Do not claim numerical energy conservation without a defined control volume and measured residual.

## 25. Integrated scenarios

1. **Hypervelocity impact in porous regolith:** hydrocode resolves shock and compaction; regional solver receives the elastic wavefield after a justified transition; energy and damage remain linked to one event.
2. **Impact in competent basalt:** shock and tensile release create fractures, melt and a damaged crater zone; subsequent seismic events propagate through revised material properties.
3. **Impact in a rubble-pile asteroid:** discrete contacts and low confinement dominate; a continuum approximation is compared with a local particle model.
4. **Dynamic fault rupture:** slip weakening drives rupture; off-fault damage absorbs energy and radiates additional high-frequency motion.
5. **Shallow rupture in soft sediment:** damage and granularization increase fracture work and may slow or arrest the rupture near the surface.
6. **Multi-fault delayed triggering:** residual stress and damage-induced stiffness changes alter neighboring fault stability; causal link and delay are recorded without asserting deterministic prediction.
7. **Volcanic crack inflation:** fluid pressure opens a compliant crack; crack oscillation radiates a long-period signal; fluid mass remains owned by hydrothermal systems.
8. **Dike intrusion:** tensile and shear events occur in heterogeneous crust; volumetric moment-tensor components are observations, not direct source labels.
9. **Hydrothermal pressure pulse:** fluid injection changes effective stress and fracture state; pressure diffusion continues after the seismic source ends.
10. **Thermal cracking near a lava flow:** cooling gradient produces stress; stochastic flaws determine crack locations; thermal and fracture energy are accounted separately.
11. **Europa tidal icequake:** tidal phase loads a pre-existing fracture; ice rheology and basal boundary shape the source and wavefield.
12. **Titan tidal cracking:** candidate icequake sources are propagated through attenuation and instrument/noise models to estimate detectability.
13. **Enceladus active fracture zone:** warm fractured ice and cold shell create strong contrasts; damage and thermal state evolve after events.
14. **Post-impact healing:** compaction, closure and thermal relaxation change the medium gradually; old waveform records retain their original medium revision.
15. **Source model disagreement:** point moment tensor, finite crack and fluid-resonance models explain overlapping waveforms; alternatives remain archived.
16. **Solver handoff failure:** overlap-region comparison detects mismatch in traction or energy flux; event is marked invalid for high-fidelity inference rather than silently corrected.

## 26. Resource and execution policy

Source complexity is expensive because it combines high gradients, short timescales, nonlinear constitutive laws and changing geometry. Use:
- interactive tier: reduced source models, event templates and precomputed response libraries;
- regional tier: selected dynamic rupture or impact-to-wave handoff for important events;
- research tier: high-resolution hydrocode, SPH, phase-field, dynamic rupture and coupled poroelastic ensembles;
- microphysics tier: laboratory-scale grain/contact/fracture calibration.

Schedule high-resolution work as bounded event jobs. Cache results using source configuration, material snapshot, solver build, mesh, constitutive law, boundary conditions and random seed. A change to any of these invalidates the cache. Do not attempt to backfill every small crack as a full 3D seismic event during long time acceleration.

## 27. Verification and future validation plan

Future implementation should be evaluated against:
- analytic elastic sources and known moment-tensor radiation;
- fracture-mechanics energy-release and cohesive-zone benchmarks;
- dynamic-rupture benchmarks with and without off-fault damage;
- shock and crater laboratory experiments;
- sand/glass/quartz impact measurements;
- source-to-wave solver overlap and energy-flux continuity;
- poroelastic pressure and mass-balance benchmarks;
- thermal crack initiation experiments;
- ice rheology and fracture laboratory data;
- mesh/time convergence and regularization sensitivity;
- blind synthetic source recovery under uncertain propagation and station coupling.

No such verification or validation was performed for this research document. The list is a proposed future acceptance framework.

## 28. Implementation dependency order

1. Define event identity, coordinate frames, units and immutable material snapshot contracts.
2. Define energy/mass/momentum accounting conventions for each source class.
3. Implement reduced source-time and moment-tensor representations as observation products, not full source truth.
4. Establish analytic elastic source and receiver reference cases.
5. Add event-driven damage snapshots for impacts and rupture.
6. Add a bounded impact solver adapter and a documented shock-to-elastic handoff.
7. Add dynamic rupture with off-fault damage and regularization.
8. Add fluid-driven crack and volcanic source models.
9. Add thermal and tidal icequake triggers with material-specific constitutive laws.
10. Add post-event healing and fluid/thermal state evolution.
11. Connect to regional propagation, observatory response and source catalogues.
12. Add ensembles and observability analysis before claiming unique source recovery.

This is a proposed order, not implementation status.

## 29. Open research questions

- What is the most robust handoff criterion between shock physics and elastic wave propagation across different target materials?
- Which damage state variables are both physically meaningful and computationally tractable at planetary scale?
- How can off-fault damage be represented without mesh-dependent localization or excessive cost?
- How should granularization transition from continuum damage to discrete contact physics?
- How much of impact seismic radiation can be predicted from target porosity and strength without resolving grain-scale contacts?
- Which source mechanisms are identifiable with single-station or sparse planetary arrays?
- How should uncertain fluid pressure, crack compliance and permeability be jointly inferred?
- How do ice fabric, temperature and tidal stress interact to control fracture nucleation and seismic radiation?
- How should healing and post-event permeability evolution affect future event probabilities?
- How can energy budgets remain consistent when source solvers, propagation solvers and hydrology/thermal systems operate at different time steps?
- Which reduced-order source models preserve the frequency content needed for downstream tomography and event classification?

## 30. Selected scientific references

1. Kurosaki, K. & Arakawa, M. (2026). *Numerical simulation of impact cratering and induced seismic waves in sand targets*. Icarus 446, 116874. https://doi.org/10.1016/j.icarus.2025.116874
2. *Numerical Simulation of Impact-Induced Seismic Wave Generation and Propagation Using a Coupled Approach* (2026). Journal of Geophysical Research: Planets. https://doi.org/10.1029/2025JE009088
3. *Dynamic rupture modeling in a complex fault zone with distributed and localized damage* (2024). Mechanics of Materials 198, 105139. https://doi.org/10.1016/j.mechmat.2024.105139
4. *Mechanisms and Seismological Signatures of Rupture Complexity Induced by Fault Damage Zones in Fully-Dynamic Earthquake Cycle Models* (2024). Geophysical Research Letters 51, e2024GL108792. https://doi.org/10.1029/2024GL108792
5. *Delayed Dynamic Triggering and Enhanced High-Frequency Seismic Radiation From Brittle Rock Damage in 3D Dynamic Rupture Simulations* (2025). Journal of Geophysical Research: Solid Earth. https://doi.org/10.1029/2025JB031632
6. De Paola, N. et al. (2025). *Off-fault damage controls near-surface rupture behaviour in soft sediments*. Nature Communications 16, 11295. https://doi.org/10.1038/s41467-025-66467-4
7. Kammer, D. S. et al. (2024). *Earthquake energy dissipation in a fracture mechanics framework*. Nature Communications. https://doi.org/10.1038/s41467-024-47970-6
8. Konstantinou, K. I. (2024). *A Review of the Source Characteristics and Physical Mechanisms of Very Long Period (VLP) Seismic Signals at Active Volcanoes*. Surveys in Geophysics 45, 117–149. https://doi.org/10.1007/s10712-023-09800-0
9. *A controlled-source physical model for long period seismic events* (2025). Geophysical Journal International 241(3), 1947–1961. https://doi.org/10.1093/gji/ggaf142
10. *Stress variations and non-shear earthquakes before the 2021 Iceland eruption trace magmatic fluid flow* (2025). Communications Earth & Environment. https://doi.org/10.1038/s43247-025-02533-5
11. *Investigating the Detectability of Body Wave Phases From Tidal Ice Cracking Events on Titan With the Dragonfly Short-Period Seismometer* (2026). Journal of Geophysical Research: Planets. https://doi.org/10.1029/2025JE009432
12. *Hydrocode Simulation of Lonar Impact Event: Insights Into Brittle Deformation and Formation of Simple Craters in Basalt* (2026). Journal of Geophysical Research: Planets. https://doi.org/10.1029/2026JE009739

## Conclusion

Planetary seismic sources must be modeled as physical processes that transform both energy and material state. Impacts, ruptures, fluid-driven cracks and thermal/tidal failures have different source physics, but all require explicit energy accounting, near-source damage representation, and a controlled handoff to regional propagation. Persistent damage, residual stress, pore pressure and healing provide geological memory that affects later events. Seedrift should preserve this causal chain while keeping source truth, wave propagation, sensor observation and scientific inference distinct.

**Implementation status:** Research/design only. No runtime code changed. No tests, audits or validation were run.
