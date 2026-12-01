# Seedrift Extreme-Energy Physics Research — 2026-12-01

**Scope:** detonation and blast-wave physics, electrical breakdown and plasma, coupled radiation/ablation, hypervelocity impact and crater formation, and a practical multiscale architecture for representing these phenomena in Seedrift.

**Status:** research only. This document does not claim any of these systems are implemented, calibrated, or validated in the game. It is a physics and architecture reference, not an operational guide to constructing energetic devices.

## 1. Why extreme-energy events need separate models

Ordinary fire, atmospheric weather, rigid-body impacts, and extreme-energy events exchange energy and momentum through different dominant mechanisms. A detonation is a shock coupled to rapid chemical energy release; an electrical discharge is a propagating ionization structure; radiative heating transfers energy through photons; hypervelocity impact begins with intense compression and shock propagation before material strength, fracture, melting, and ejecta dominate.

A single generic explosion radius or damage number cannot represent all of these. A useful simulation should preserve the causal sequence and conserve the most important quantities, while using different reduced models for different physical regimes.

## 2. Detonation, deflagration, and blast waves

### 2.1 Distinguish the wave regimes

- **Deflagration:** a subsonic combustion front whose propagation is sustained primarily by heat and mass transport into unburned material.
- **Detonation:** a supersonic reactive front in which a leading shock compresses and heats material and chemical energy release sustains the wave.
- **Blast wave:** a pressure disturbance propagating into surrounding material after a rapid energy deposition. It can exist without a continuing detonation front.
- **Hydraulic bore:** a gravity/free-surface flow discontinuity; it is not a compressible gas shock and should not share the same propagation solver.

The distinction matters to gameplay: a fire can spread slowly with fuel and oxygen; a detonation front is a short-lived coupled shock/reaction event; a blast can continue after the initiating reaction has ended.

### 2.2 Conservation and wave selection

Across a thin shock front, mass, momentum, and total energy obey Rankine–Hugoniot jump conditions. In one-dimensional form, the mass flux is constant, momentum flux balances pressure and momentum transport, and energy flux includes enthalpy and kinetic energy. A real reactive front also requires an equation of state and a chemical energy-release model.

The Chapman–Jouguet (CJ) idealization selects a steady detonation state for which the reacted flow is sonic relative to the wave. The Zeldovich–von Neumann–Döring (ZND) structure adds a leading shock, induction region, and finite reaction zone. CJ is useful for a compact wave-speed/pressure closure; ZND explains why reaction progress is spatially and temporally delayed behind the shock. Neither should be treated as a universal model for every heterogeneous fuel or porous material.

### 2.3 Practical game-scale reduction

Seedrift does not need a molecular reactive-flow solver. A bounded event can carry:
- initial deposited energy and momentum;
- source radius and event duration;
- medium class and local density/temperature;
- a radial pressure-impulse profile;
- a propagation front with finite speed and attenuation;
- a separate thermal/radiative pulse;
- an optional chemically reactive source term.

The wave should transfer impulse to nearby bodies and structures, then decay as energy spreads and is dissipated. Terrain shielding and material impedance should alter transmission. The model must not create energy merely because more targets are queried.

Use a local event domain and fixed maximum number of affected regions. If the front reaches a region boundary, transfer its remaining energy/impulse ledger conservatively rather than duplicating the event.

## 3. Electrical breakdown and plasma formation

### 3.1 Breakdown is not simply “high voltage damage”

In a gas, an applied electric field accelerates seed electrons. Electron-impact ionization can produce an avalanche; under suitable conditions, space-charge fields intensify at the avalanche head and form a streamer. Streamers are propagating ionization fronts and can precede sparks or lightning-like channels. Their propagation depends on reduced electric field, gas number density, composition, humidity, pressure, photoionization, and geometry.

The familiar approximate breakdown field for ordinary air is only a rough engineering reference. It is not a universal constant: electrode geometry, gap length, pressure, humidity, waveform, surface condition, and gas composition change inception and propagation. At low pressure or in non-air atmospheres, the regime can be very different.

### 3.2 Minimal physical state

A reduced regional discharge model could track:
- electric potential or field magnitude on a coarse grid;
- gas density/composition and ionization susceptibility;
- local charge separation and conductivity;
- a seeded discharge channel with finite lifetime;
- deposited heat and chemically active species;
- surface charge on insulating boundaries.

A dielectric barrier can accumulate surface charge that opposes the applied field and quenches a discharge. This gives a useful physical basis for self-limiting environmental arcs, rather than relying on a purely arbitrary timer.

### 3.3 Plasma chemistry and coupling

Non-thermal plasma can have energetic electrons while the bulk gas remains comparatively cool. Electron-impact reactions, excited states, dissociation, attachment, recombination, and photoionization can produce reactive species without heating the entire gas to the same temperature. Consequently, a plasma event should not automatically be represented as a uniformly hot fireball.

A Seedrift approximation should produce bounded changes to:
- local conductivity and ionization state;
- temperature and emitted light;
- selected atmospheric chemical species;
- nearby electronics/sensors or conductive structures;
- ozone/oxidant or other species only where the atmospheric composition model supports them.

Do not simulate individual electrons in the world-scale runtime. A particle-in-cell or kinetic electron model is a research/validation reference for specialized local experiments, not a general gameplay requirement.

## 4. Thermal radiation, shock heating, and ablation

### 4.1 Separate energy-transfer pathways

A severe event can heat a target through:
1. **Conduction** at direct contact;
2. **Convection** through hot gas or liquid;
3. **Thermal radiation** from hot surfaces, gas, or plasma;
4. **Shock compression**, which converts mechanical work into internal energy;
5. **Chemical heat release** inside the target or surrounding medium.

These pathways should be separately accounted for even if the visual presentation combines them.

For a gray diffuse surface, a simple net radiative exchange approximation is proportional to emissivity times the Stefan–Boltzmann constant times the difference of fourth powers of absolute temperatures. For a distant compact source, a view-factor/geometric attenuation term is also needed. Real gas radiation can be spectrally selective and optically thick; the gray approximation is only a low-cost gameplay tier.

### 4.2 Ablation and material response

Ablation occurs when incoming energy drives material loss through melting, vaporization, decomposition, or mechanical ejection. The energy budget must include sensible heating, latent heat, and the energy carried away by removed mass. A surface energy balance can be expressed as incoming radiative/convective/impact flux minus reradiation, conduction into the body, and ablation enthalpy flux.

For a game-scale material cell, store:
- temperature or enthalpy;
- remaining surface mass/thickness;
- melt or damage fraction;
- thermal conductivity and heat capacity class;
- emissivity and ablation threshold/enthalpy;
- accumulated thermal-cycle damage.

Do not remove material simply because a visual effect is bright. Material loss should follow an energy budget and a bounded rate. Removed mass should enter an ejecta/debris ledger or a vapor/atmosphere source, depending on the chosen regime.

## 5. Hypervelocity impact and crater formation

### 5.1 Impact stages

A hypervelocity impact differs from ordinary collision because the initial contact produces strong compression waves in both projectile and target. At sufficiently high velocities, shock pressures can exceed the strength of the materials; early behavior is then dominated by compressibility and shock physics rather than rigid-body restitution.

A useful conceptual sequence is:
1. Contact and compression: shock waves enter projectile and target.
2. Release: rarefaction waves unload compressed material.
3. Excavation: material accelerates outward and a transient cavity grows.
4. Modification: gravity, strength, collapse, fracture, and rebound reshape the cavity.
5. Ejecta and secondary effects: spall, fragments, melt/vapor, and ejecta blankets redistribute material.

The final crater depends on impactor mass, density, speed, target density, porosity, strength, gravity, and impact angle. The relative importance of strength and gravity changes with crater scale. A single universal crater-radius formula is therefore not defensible across all target materials and sizes.

### 5.2 Dimensionless controls and scaling

Important dimensionless groups include:
- Froude number, comparing impact inertia to gravity;
- Mach number, comparing impact speed to target sound speed;
- ratios of impactor/target density;
- strength-to-inertial stress ratio;
- porosity and compressibility descriptors.

Crater scaling laws use combinations of these parameters to estimate transient crater dimensions. They are empirical/theoretical regime reductions, not exact geometric guarantees. For Seedrift, choose the appropriate strength-dominated or gravity-dominated scaling regime and label the result as approximate.

### 5.3 Material and terrain consequences

A physically coherent impact can produce:
- local compaction and porosity change;
- fractured/spalled rock;
- ejecta deposition and secondary impacts;
- transient melt or vapor for extreme events;
- seismic energy radiating through the crust;
- altered drainage, slope stability, and exposed strata.

The effects should feed existing systems through shared material and geology contracts. For example, impact compaction can lower porosity and permeability; fractures can raise permeability locally; ejecta changes surface grain size and slope; thermal energy can alter phase state. These are coupled consequences, not independent decorative effects.

## 6. Cratering in liquid, ice, porous soil, and rock

The same impact energy produces different outcomes in different media:
- **Water:** a cavity, splash/ejecta curtain, pressure wave, and potentially vaporization; free-surface dynamics matter.
- **Ice:** brittle fracture, compaction, melting, and phase-change energy compete.
- **Porous regolith:** pore collapse and compaction absorb energy; ejecta and crater scaling differ from competent rock.
- **Fractured rock:** strength anisotropy, joints, spall, and pre-existing damage control failure.
- **Magma or melt:** compressibility, viscosity, and phase equilibration can alter crater growth.

A material-aware event should sample the target's existing physical profile and select a calibrated regime class. It should not assume that one rock-like equation applies to all biomes.

## 7. Coupled extreme-event chain

A single event can connect several Seedrift systems:

1. An impactor deposits kinetic energy and momentum.
2. A shock front propagates through terrain and surrounding fluid.
3. Near-field compression causes compaction, fracture, and heating.
4. The crater excavation phase ejects material and redistributes sediment.
5. Fractures and compaction modify permeability and groundwater pathways.
6. Thermal radiation and hot ejecta alter surface temperature and phase state.
7. Dust, vapor, and reactive gases enter the atmosphere as bounded sources.
8. Seismic energy propagates outward and can trigger secondary slope failures.
9. The environment relaxes through cooling, settling, drainage, and chemical reactions.

This is a causal event graph. Each subsystem consumes the previous subsystem's bounded output; no system should independently reapply the full impact energy.

## 8. Numerical and architectural requirements

### 8.1 Multi-regime solver hierarchy

Recommended tiers:
- **Tier 0 — event descriptor:** deterministic source, energy, impulse, duration, and affected radius.
- **Tier 1 — gameplay propagation:** bounded radial front, material attenuation, terrain occlusion, and impulse delivery.
- **Tier 2 — regional continuum response:** pressure/thermal fields, crater scaling, compaction, fracture intensity, and ejecta budget.
- **Tier 3 — offline/local high-fidelity reference:** compressible reactive flow, shock hydrocodes, plasma kinetics, or detailed radiative transfer for selected scenarios.

The runtime should not attempt Tier 3 globally. Higher-fidelity offline calculations can calibrate lookup tables and validate the lower tiers.

### 8.2 Conservation ledgers

Each event should maintain explicit budgets:
- initial energy;
- mechanical work and kinetic energy delivered;
- internal/thermal energy deposited;
- chemical energy released or consumed;
- radiated energy;
- energy carried by ejecta, vapor, or debris;
- residual energy and numerical loss.

Likewise track momentum/impulse and transferred mass. Any transfer between terrain, atmosphere, hydrology, and regional stores must have a source and destination. Diagnostic residuals should reveal missing or duplicated transfers.

### 8.3 Stability and bounded work

- Use adaptive substeps only inside a small local event domain.
- Respect CFL-like limits for wave propagation and transport.
- Keep positive density, pressure, temperature, and species concentrations.
- Use monotone/positivity-preserving fluxes near steep fronts.
- Do not use an ordinary diffusion step to propagate a shock; diffusion smears discontinuities and changes wave speed.
- Avoid global all-pairs damage queries; use spatial indexes and event-region budgets.
- Persist event identity, epoch, and remaining budgets so save/load cannot replay the same event.
- Make event advancement deterministic with fixed-step state transitions and explicit catch-up caps.

## 9. Suggested Seedrift scenario studies

These are research/authoring scenarios, not claims of existing gameplay:
1. A small impact into porous soil versus competent basalt: compare crater volume, compaction, and ejecta.
2. A larger impact into shallow water: compare water-column pressure, free-surface cavity, and shoreline inundation without confusing it with a gas blast.
3. A lightning-like streamer through humid versus dry atmosphere: compare inception likelihood, channel lifetime, chemical products, and deposited heat.
4. A plasma arc near a conductive structure versus an insulating surface: compare current path, surface charge, and thermal damage.
5. A thermal pulse on layered rock: compare radiative heating, conduction depth, spall, and ablation mass.
6. A shock-triggered slope failure: transfer only the physically available impulse and pore-pressure change into the existing slope/THMC model.

For each scenario, define initial conditions, conservation expectations, material regime, timestep, expected outputs, and uncertainty bounds before implementation.

## 10. Recommended implementation order

1. Define a shared **ExtremeEvent** descriptor and energy/momentum/mass ledger.
2. Add a bounded pressure-impulse propagation tier for gameplay-scale blast events, distinct from hydraulic bores and seismic waves.
3. Add material-aware impact classification and approximate crater/ejecta response using the shared physical-material profiles.
4. Connect compaction/fracture/thermal outputs to the existing THMC, hydrology, geology, and atmosphere contracts through explicit transfers.
5. Add a radiation/ablation surface-energy model for a small number of authored materials.
6. Add a coarse discharge/streamer model only after atmospheric composition, conductivity, and electrical material properties have explicit contracts.
7. Calibrate reduced models against published experimental data and offline reference simulations before treating their outputs as predictive.

## 11. Limitations and safeguards

- CJ/ZND detonation theory assumes idealized reactive media and does not automatically describe heterogeneous porous or condensed materials.
- Streamer and plasma chemistry are strongly dependent on gas composition, reduced field, geometry, and electron kinetics.
- Gray radiation and lumped ablation are approximations; spectral gas radiation and detailed material response are much more complex.
- Crater scaling is regime-dependent and uncertain when extrapolated outside its calibration range.
- Shock, seismic, hydraulic, and acoustic waves are distinct phenomena; share infrastructure only where the governing conservation structure genuinely matches.
- Visual effects must remain downstream of the physical event state, not serve as its authority.
- Extreme-event simulation should be opt-in and spatially bounded; routine world simulation must remain inexpensive and deterministic.

## 12. References

- Nijdam, Teunissen & Ebert (2020), *The physics of streamer discharge phenomena*, Plasma Sources Science and Technology. https://doi.org/10.1088/1361-6595/abaa05
- Komuro (2025), *A review of streamer discharge-induced plasma chemistry at atmospheric pressure*. https://doi.org/10.1016/j.elstat.2025.104087
- Ionikh (2020), *Electric Breakdown in Long Discharge Tubes at Low Pressure*. https://link.springer.com/article/10.1134/S1063780X20100049
- *Detonation Waves on Enhancing Aerospace Propulsion Systems Performances: A Review* (2026). https://www.mdpi.com/2226-4310/13/3/259
- *A Review of Convective Schemes Used for Detonation Simulations in OpenFOAM After a Decade of Development* (2026). https://www.mdpi.com/2075-1680/15/4/282
- NASA Technical Reports Server (2025), *Hydrocode Simulations of Micrometeorite Impacts*. https://ntrs.nasa.gov/api/citations/20250008402/downloads/Paper%20-%20Heat%20Shield%20Impacts%202025-08-06.pdf
- *Planetary Impacts: Scaling of Crater Depth From Subsonic to Supersonic Conditions* (2023), Journal of Geophysical Research: Planets. https://doi.org/10.1029/2023JE007823
- *Experimental hypervelocity impact of sedimentary and metamorphic rocks: Reconstruction of crater shapes and volumes* (2024), International Journal of Impact Engineering. https://doi.org/10.1016/j.ijimpeng.2024.104965
- *Determining Peak Shock Pressure and Cratering due to Hypervelocity Meteoroid Impact on Lunar Structures for Engineering Design* (2024). https://ascelibrary.com/doi/10.1061/JAEEEZ.ASENG-5326

---
**Research conclusion:** Seedrift's next physics architecture should unify event identity, conservation ledgers, and bounded regional transfers, while keeping detonation, electrical discharge, radiative ablation, hypervelocity impact, seismic propagation, and hydraulic flow as distinct physical models.