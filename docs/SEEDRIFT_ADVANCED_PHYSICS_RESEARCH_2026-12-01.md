# Seedrift Advanced Physics Research — Waves, Radiation, Reactive Geology, and Irreversible Processes

**Date:** 2026-12-01  
**Repository:** `RamProjector/SRGG`  
**Target:** existing `feature/biome-ground-cover-instancing` branch / PR #97  
**Relationship:** companion research to `SEEDRIFT_PHYSICAL_SIMULATION_AND_COLLISION_RESEARCH_2026-12-01.md`  
**Status:** research and design guidance only; no gameplay implementation is asserted.

## 1. What this research adds

The previous physical-simulation synthesis covered the main continuum equations and broad system couplings. This companion goes deeper into physical processes that were only briefly mentioned:

1. irreversible thermodynamics and entropy production;
2. elastic waves, seismic events, and wave-medium coupling;
3. reactive transport and mineral saturation rather than simple mineral tags;
4. radiation transport, shielding, and deposited energy;
5. magnetosphere, plasma, and space-weather forcing;
6. tidal deformation and dissipation;
7. phase-field concepts for moving material boundaries;
8. fracture, fatigue, and damage accumulation;
9. uncertainty, calibration, and physically meaningful parameter ranges.

The unifying theme is **irreversibility and history**. Real systems retain consequences of past fluxes: heat spreads, materials fatigue, minerals dissolve or precipitate, radiation deposits energy, faults accumulate stress, and ecological pools change composition. A simulation that stores only the current visual state cannot reproduce these effects.

## 2. Irreversible thermodynamics: energy quality and entropy

The first law accounts for energy quantity, but not its usefulness or the direction of spontaneous processes. Entropy production provides a consistency lens for diffusion, heat transfer, viscous flow, chemical reactions, and friction.

For a closed system, the entropy balance can be written schematically as:

\[
\frac{dS}{dt}=\dot S_{in}-\dot S_{out}+\dot S_{gen},
\qquad \dot S_{gen}\geq 0
\]

The nonnegative internal production condition is a key constraint for ordinary irreversible processes. In a continuum, entropy is transported by fluxes and produced by dissipative mechanisms. The exact constitutive form depends on the material and local-equilibrium assumptions; this is not a universal one-line formula for every regime. [1][2]

### 2.1 Why this matters to Seedrift

- Heat conduction should smooth temperature gradients, not spontaneously amplify them.
- Diffusion should reduce concentration gradients in the absence of sources and boundary forcing.
- Friction should dissipate mechanical energy into heat or an explicit gameplay sink.
- Inelastic impacts should not create kinetic energy.
- Chemical reactions should obey stoichiometry and feasible reaction direction.
- Numerical approximations should not create negative concentrations or temperatures below model bounds.

A practical game does not need to calculate absolute entropy for every cell. Instead, use entropy production as a **design audit**: each dissipative process must have a physically sensible direction and a nonnegative loss budget. For example, a friction event can convert a bounded fraction of lost mechanical energy into surface heat; diffusion can be checked to reduce a quadratic gradient measure.

### 2.2 Avoid false thermodynamic precision

Entropy is not simply “randomness,” and a local entropy formula requires a defined state model. Do not add an arbitrary entropy stat to every object. Use it where it constrains irreversible transport or helps create gameplay such as thermal degradation, chemical aging, or energy storage limits.

## 3. Elastic waves and seismic physics

A seismic event is a mechanical disturbance traveling through an elastic or viscoelastic medium. It is not just a circular particle effect.

For an isotropic linear elastic solid, approximate body-wave speeds are:

\[
V_P=\sqrt{\frac{K+\frac{4}{3}\mu}{\rho}},
\qquad
V_S=\sqrt{\frac{\mu}{\rho}}
\]

where (K) is bulk modulus, (mu) is shear modulus, and (ho) is density. P-waves are compressional; S-waves are shear waves. S-waves do not propagate through fluids that cannot sustain static shear stress. Surface waves have different motion and often dominate damaging surface shaking. USGS educational materials describe P, S, and surface-wave arrival behavior and the use of arrival-time differences to estimate distance. [3][4]

### 3.1 Reduced simulation for Seedrift

Do not solve a full 3D elastic wave equation across the planet. Represent an event by:
- source position and origin time;
- event magnitude/energy budget;
- local material class and effective wave speeds;
- attenuation with distance and frequency band;
- terrain/strata interfaces that alter travel speed and reflection;
- separate arrival and intensity estimates for compressional, shear, and surface components.

A basic travel-time approximation along a path is:

\[
t=\int_{path}\frac{ds}{v(s)}
\]

For piecewise-uniform regions, sum segment length divided by local speed. Use this to create physically motivated delays: a distant outpost receives an early low-amplitude compressional warning, then stronger shear/surface shaking later.

### 3.2 Wave energy and attenuation

A simplified amplitude model may use geometric spreading and material attenuation:

\[
A(r,f)=A_0\,G(r)\,e^{-\alpha(f)r}
\]

where (G(r)) represents geometric spreading and (alpha(f)) is frequency-dependent attenuation. This is a tunable reduced model, not a universal earthquake law.

### 3.3 Gameplay consequences

- delayed warnings and seismic sensors;
- different responses for loose sediment, competent rock, ice, and saturated soil;
- rockfall and landslide triggers based on local acceleration/thresholds;
- structural damage accumulated from shaking cycles;
- cave-in risk linked to geology and support state;
- seismic activity can perturb gas vents or groundwater only when the modeled causal link exists.

Keep seismic propagation distinct from acoustics: both are waves, but their media, speeds, modes, and gameplay consequences differ. Reuse event scheduling and spatial routing infrastructure, not the same material constants.

## 4. Reactive transport and mineral-water chemistry

A mineral deposit should not be only a static resource node if the world is meant to respond to water, heat, and atmospheric chemistry. Real geochemical systems combine aqueous speciation, mineral equilibrium constraints, finite reaction rates, and transport.

### 4.1 Saturation state

For a mineral dissolution/precipitation reaction, define an ion activity product (Q) and equilibrium constant (K). A common saturation index is:

\[
SI=\log_{10}\left(\frac{Q}{K}\right)
\]

- (SI<0): undersaturated; dissolution is thermodynamically favored.
- (SI=0): equilibrium saturation.
- (SI>0): supersaturated; precipitation may be favored.

This does **not** mean a mineral instantly dissolves or precipitates at the sign change. Nucleation barriers, surface area, temperature, pH, transport, and reaction kinetics matter. USGS PHREEQC supports aqueous speciation, saturation-index calculations, equilibrium and kinetic reactions, gas/mineral interactions, and transport. USGS also publishes mineral-water kinetic rate parameters. [5][6]

### 4.2 Kinetic rate model

A reduced dissolution rate can be written:

\[
R=A_s\,k(T)\,f(pH)\,g(1-Q/K)
\]

where (A_s) is reactive surface area, (k(T)) is a temperature-dependent rate coefficient, and the final factors represent chemical conditions and affinity. The exact rate law is mineral-specific. Arrhenius temperature dependence may be used:

\[
k(T)=k_0\exp\left[-\frac{E_a}{R_g}\left(\frac{1}{T}-\frac{1}{T_0}\right)\right]
\]

A game-scale model should use a small curated mineral catalog with authored rate classes, not attempt all aqueous chemistry.

### 4.3 Reactive transport

For a dissolved species (c):

\[
\frac{\partial(\theta c)}{\partial t}
=\nabla\cdot(\theta D\nabla c)-\nabla\cdot(\mathbf q c)+R
\]

Here (	heta) is water content/porosity factor, (D) dispersion/diffusion, (mathbf q) water flux, and (R) net chemical reaction. This couples hydrology to mineral chemistry.

### 4.4 Seedrift applications

- acidic or sulfur-rich vents weather nearby rock;
- groundwater dissolves soluble minerals and transports ions;
- evaporation concentrates dissolved species and can precipitate salts;
- hydrothermal zones create mineral alteration halos;
- mineral scan results depend on formation conditions rather than arbitrary rarity;
- water chemistry influences toxicity, plant availability, and resource extraction.

Keep dissolved species and solid mineral mass in separate pools. Precipitation must remove dissolved constituents; dissolution must add them. Do not generate mineral mass from a visual effect.

## 5. Radiation transport and shielding

If Seedrift includes hazardous radiation, model energy deposition rather than only a distance-based damage aura.

For a narrow monoenergetic photon beam, attenuation through material can be approximated by:

\[
I=I_0e^{-(\mu/\rho)\rho x}
\]

where (mu/ho) is the mass attenuation coefficient, (ho) material density, and (x) thickness. NIST publishes photon attenuation and energy-absorption coefficients for elements and materials, used to estimate penetration and energy deposition. [7][8]

### 5.1 Why one shielding number is insufficient

Shielding depends on:
- radiation type and energy spectrum;
- material composition and density;
- thickness and geometry;
- secondary particles generated in interactions;
- whether the quantity of interest is intensity, absorbed dose, or biological effect.

A thin high-density shield and a thick hydrogen-rich shield can behave differently for different radiation fields. A single generic “radiation resistance” property is only a gameplay abstraction.

### 5.2 Game-scale model

Represent a radiation field as event/region source intensity plus energy band. Each material class provides a response table or approximate attenuation coefficient. Accumulate exposure as a time integral:

\[
D\propto\int \dot E_{abs}(t)\,dt
\]

Use separate state for external field intensity, shielding transmission, absorbed dose rate, and accumulated exposure. Include recovery/repair only if supported by the chosen biological model; do not assume radiation exposure simply decays to zero immediately.

### 5.3 Physical and gameplay boundaries

Radiation should be introduced only if the world design contains a source (stellar particle events, radioactive deposits, reactor, or cosmic background) and a meaningful player response. Do not confuse ultraviolet light, ionizing radiation, thermal radiation, and visible light.

## 6. Plasma, magnetospheres, and space weather

Plasma is an ionized gas whose charged particles respond collectively to electromagnetic fields. A planetary magnetosphere is shaped by the planet's magnetic field and external charged-particle flow. NASA describes magnetospheres as interacting with solar wind and helping shield planetary atmospheres from charged particles and atmospheric erosion. [9][10]

### 6.1 MHD foundation

In the ideal magnetohydrodynamic approximation, a conducting fluid couples momentum to magnetic forces. The Lorentz force density is:

\[
\mathbf f_L=\mathbf J\times\mathbf B
\]

and the induction equation in ideal MHD is:

\[
\frac{\partial\mathbf B}{\partial t}
=\nabla\times(\mathbf u\times\mathbf B),
\qquad \nabla\cdot\mathbf B=0
\]

Full MHD is far beyond Seedrift's current needs. It involves coupled plasma, fluid, and electromagnetic scales and can become numerically demanding.

### 6.2 Credible reduced model

A believable planet-scale feature can use:
- authored or seeded magnetic dipole/field topology;
- stellar wind intensity and direction as external forcing;
- magnetic shielding factor by latitude/region;
- upper-atmosphere particle precipitation events;
- energy deposition and atmospheric excitation;
- delayed auroral intensity and radio-interference events.

NASA's descriptions of solar wind and magnetospheres show that particle input, magnetic fields, and atmospheric interactions form a coupled system; auroral emissions are one visible consequence. [9][10][11]

### 6.3 Couplings

Space-weather forcing can affect:
- radiation exposure and shielding;
- ionization and upper-atmosphere chemistry;
- auroral light and electromagnetic audio/visual cues;
- communications/navigation interference;
- high-altitude atmospheric heating.

Keep this as a low-frequency planetary event system until a specific gameplay mechanic justifies more detail.

## 7. Tidal deformation and internal heating

A moon or nearby massive body can deform a planet through differential gravity. If the orbit is eccentric or the body rotates asynchronously, the deformation varies over time and can dissipate mechanical energy as heat. NASA-supported work examines how tidal forcing deforms planetary and moon interiors, including bodies with non-spherical internal structure. [12]

A simplified tide-raising potential scales with:

\[
U\sim\frac{GM_sR^2}{a^3}
\]

where (M_s) is the perturbing body's mass, (R) the planet radius, and (a) orbital separation. The actual deformation and dissipation depend on internal structure, rheology, orbit, and rotation.

### Seedrift use

- moon-driven ocean tides;
- tidal heating in icy crusts or subsurface oceans;
- cyclic stress around faults;
- periodic venting or cryovolcanism;
- coastal habitat and resource variation.

For a reduced game model, precompute or analytically evaluate a periodic forcing signal from orbital phase, then apply bounded regional response. Do not infer a precise heating rate from the scaling relation alone.

## 8. Moving interfaces and phase-field concepts

Many environmental features involve a boundary that moves as material changes phase or composition: freezing fronts, melting ice, mineral precipitation fronts, corrosion fronts, and solidification.

A classical sharp-interface model tracks a moving boundary and imposes conservation/latent-heat conditions at that interface. Phase-field methods instead represent the interface with a smooth order parameter (phi), often transitioning between 0 and 1 over a narrow band. The order parameter evolves according to a free-energy functional and kinetic law.

A schematic Allen–Cahn form is:

\[
\frac{\partial\phi}{\partial t}
=-L\frac{\delta F}{\delta\phi}
\]

A Cahn–Hilliard form conserves the integrated order parameter:

\[
\frac{\partial\phi}{\partial t}
=\nabla\cdot\left(M\nabla\frac{\delta F}{\delta\phi}\right)
\]

These are advanced numerical frameworks, not drop-in game equations. Their value to Seedrift is conceptual: distinguish non-conserved transformation variables (phase identity) from conserved composition variables (mass fractions).

### Reduced implementation options

- use cell fractions for snow/ice/water/soil mixtures;
- track a subcell phase fraction and latent heat;
- move a surface boundary only when a threshold is crossed;
- conserve material volume/mass when converting phase;
- use a visual transition mesh/shader driven by the same authoritative fraction.

This is preferable to independently animating a visual melt effect while leaving the underlying water and terrain state unchanged.

## 9. Fracture, fatigue, and accumulated damage

A single impact threshold is not enough for repeated loading. Real materials can accumulate fatigue damage under stress cycles even when each cycle is below the one-time fracture threshold.

A reduced damage state (D\in[0,1]) can accumulate with stress amplitude and cycle count:

\[
\frac{dD}{dN}=C(\Delta\sigma)^m
\]

This is a schematic fatigue relation; coefficients and exponents are material-specific and must be calibrated. A separate overload criterion can represent immediate failure when stress or stress intensity exceeds a material threshold.

### Seedrift use

- repeated seismic shaking weakens a cave support;
- repeated thermal cycling damages brittle rock;
- a structure under wind/impact load accumulates wear;
- a cliff edge progressively fails after wetting and freeze-thaw;
- equipment or armor can degrade under cyclic stress.

Keep the state compact: damage fraction, material class, dominant load history summary, and last update time. Do not store every stress cycle.

## 10. Numerical safeguards for physical state

A simulation may use plausible equations and still become physically impossible because of discretization or coupling errors.

### 10.1 Positivity and admissibility

Physical state often has hard admissible bounds:
- density (>0);
- absolute temperature (>0);
- species concentration (geq0);
- water saturation within porosity limits;
- mass fractions sum to one;
- pressure and energy remain in defined ranges.

Clamping after an unstable update can hide conservation errors. Prefer a time-step limiter, flux limiter, bounded reaction update, or conservative redistribution of numerical overshoot. Recent numerical research on finite-volume methods explicitly treats positivity of density and pressure as a constraint during implicit integration. [13]

### 10.2 Conservation across changing resolution

When a region changes from coarse proxy to fine active simulation, transfer *integrated quantities*, not point samples:
- total water mass;
- total species mass;
- total biomass/energy pools;
- total sediment mass;
- momentum only where the model tracks it.

For a parent cell split into children, child quantities should sum to the parent's quantity. When children merge, sum them before deriving intensive values such as concentration or temperature.

### 10.3 Operator splitting

If transport, chemistry, and heat are updated separately, the order can change the result. For example, transporting dissolved material before precipitation differs from precipitating before transport. Use a documented operator order and compare it with a symmetric/Strang split where coupling error matters:

\[
e^{\Delta t(A+B)}
\approx e^{\frac{\Delta t}{2}A}
e^{\Delta t B}
e^{\frac{\Delta t}{2}A}
\]

This does not remove all error, but can improve temporal accuracy for suitable operators. Keep a single authoritative update order for deterministic regional simulation.

### 10.4 Numerical budgets

For each conserved pool, track:
\[
\text{residual}=M_{start}+M_{sources}-M_{sinks}-M_{end}
\]
The residual should be explainable by documented boundary fluxes and numerical tolerance. This is a diagnostic principle, not a request to run an audit now.

## 11. Research-to-architecture implications

The new physics suggests several reusable services rather than isolated systems:

### A. Material response registry
Material properties should be shared across collision, acoustics, thermal response, fracture, permeability, erosion, and radiation shielding where applicable. Do not create unrelated per-system material tables that contradict each other.

### B. Physical event scheduler
A common event record can support seismic events, vent bursts, radiation storms, impacts, and thermal failures. The payload must remain domain-specific: wave speed is not sound speed; radiation dose is not heat; seismic intensity is not a collision impulse.

### C. Conservative regional transfer layer
A shared transfer mechanism should handle water, sediment, dissolved species, biomass, and energy across cell boundaries and simulation tiers. It must avoid double application when a cell changes residency.

### D. History summaries
Some processes depend on history, but full histories are too expensive. Store sufficient summaries: cumulative dose, fatigue damage, integrated heat exposure, last reaction update, mineral alteration state, and event cooldown.

### E. Visual authority
Rendering should consume physical state, not invent it. Snow cover, aurora, mineral crust, heat shimmer, rock fracture, and seismic dust should be visualized from authoritative state or explicit presentation-only events.

## 12. Priority recommendations

| Priority | Research-to-implementation target | Why |
|---|---|---|
| 1 | Conservation residuals and admissible state bounds | Prevents hidden mass/energy creation and unstable state |
| 2 | Shared material response definitions | Makes collision, sound, heat, erosion, and fracture coherent |
| 3 | Seismic event propagation | Reuses event architecture and makes geology observable |
| 4 | Reactive water-rock chemistry | Connects existing hydrology, atmosphere, geology, and resources |
| 5 | Phase-change accounting | Strengthens snow/ice/cloud/water and thermal systems |
| 6 | Fatigue/damage history | Adds persistent consequences without full structural FEM |
| 7 | Radiation and shielding | Valuable only if hazards are part of intended survival gameplay |
| 8 | Magnetosphere/space weather | Strong planetary identity, but broader feature dependency |
| 9 | Tidal forcing | Depends on defined moon/orbit/ocean design |
| 10 | Full phase-field/MHD/elastic solvers | Research reference only; not justified as global gameplay solvers |

## 13. Boundaries and caveats

- This is a research synthesis, not a validated physical model for Seedrift's fictional planet.
- Earth's measured coefficients and material data cannot be copied directly into a fictional world without authored assumptions.
- Equations are schematic where stated; real constitutive laws can be more complex.
- Do not add radiation, tides, plasma, or seismic mechanics without matching world design and gameplay purpose.
- Do not run full MHD, particle radiation transport, 3D elasticity, or phase-field simulation planet-wide.
- Do not claim a feature is implemented because a design or equation exists.
- No gameplay code, scene, project setting, or physics resource is changed by this document.

## 14. References

1. Taye, **Entropy Production from Macroscopic Balances** (2026): https://www.mdpi.com/3042-5034/2/1/1
2. Lucia et al., **Time, Irreversibility and Entropy Production in Nonequilibrium Systems** (2020): https://www.mdpi.com/1099-4300/22/8/887
3. USGS, **The Science of Earthquakes**: https://www.usgs.gov/programs/earthquake-hazards/science-earthquakes
4. USGS, **Seismographs — Keeping Track of Earthquakes**: https://www.usgs.gov/programs/earthquake-hazards/seismographs-keeping-track-earthquakes
5. USGS, **PHREEQC User's Guide**: https://pubs.usgs.gov/publication/wri994259
6. Palandri & Kharaka, USGS, **A Compilation of Rate Parameters of Water-Mineral Interaction Kinetics**: https://pubs.usgs.gov/of/2004/1068/
7. NIST, **X-Ray and Gamma-Ray Data / XCOM**: https://www.nist.gov/pml/x-ray-and-gamma-ray-data
8. NIST, **X-Ray Mass Attenuation Coefficients**: https://physics.nist.gov/PhysRefData/XrayMassCoef/intro.html
9. NASA, **Magnetospheres**: https://science.nasa.gov/heliophysics/focus-areas/magnetosphere-ionosphere/
10. NASA, **What Drives the Changes in the Space Environment?**: https://science.nasa.gov/heliophysics/science-questions/what-are-the-fundamental-physical-processes-of-the-space-environment/
11. NASA, **The Solar Wind**: https://science.nasa.gov/sun/what-is-the-solar-wind/
12. NASA, **Tidal Effects on Planet and Moon Interiors**: https://science.nasa.gov/science-research/planetary-science/astrobiology/studying-how-tides-affect-the-interiors-of-planets-and-moons/
13. Zhou & Wang, **Positivity-Preserving Implicit Finite Volume Methods on Unstructured Grids** (2026): https://www.sciencedirect.com/science/article/abs/pii/S0021999126003670

## 15. Change and verification record

- Research extends the 2026-12-01 physical simulation and collision synthesis with deeper treatment of irreversible thermodynamics, seismic wave propagation, reactive geochemistry, radiation transport, plasma/magnetosphere physics, tidal deformation, phase-field methods, fatigue, and numerical admissibility.
- Repository-specific implementation statements are intentionally avoided unless identified as previously inspected context.
- No gameplay implementation, tests, parser checks, gameplay checks, benchmarks, or audits were performed for this research document.
