# Seedrift Fracture Propagation, Induced Seismicity, Multiphase Flow and Cavitation Research — 2026-12-01

**Date:** 2026-12-01  
**Repository:** `RamProjector/SRGG`  
**Target branch:** `feature/biome-ground-cover-instancing` (existing PR #97)  
**Status:** research/design guidance only; no runtime implementation claimed.

## 1. Scope

This document extends the coupled THMC research into processes that can change geological topology and produce fast transients:

- fracture initiation, propagation, branching, and arrest;
- fluid-pressure-triggered fault slip and seismic sequences;
- liquid–gas multiphase flow, capillarity, and phase trapping;
- cavitation bubble growth and collapse;
- impact and fatigue damage from repeated pressure transients;
- practical reduced-order models suitable for a deterministic regional simulation.

The central architectural point is that **a fracture is not merely a visual crack**. It can be a changing hydraulic connection between regions. Its geometry affects flow; flow changes pressure and temperature; those fields can alter stress and propagate or close the fracture.

## 2. Fracture mechanics: when does a crack grow?

### 2.1 Stress intensity and fracture toughness

For a simple linear-elastic crack geometry, the mode-I stress intensity factor is often represented as:

\[
K_I=Y\sigma\sqrt{\pi a}
\]

where:
- Y is a dimensionless geometry factor;
- σ is the relevant tensile stress;
- a is a characteristic crack length.

Crack extension becomes energetically possible when the stress intensity reaches a material's fracture toughness K_IC under the assumptions of linear-elastic fracture mechanics:

\[
K_I\geq K_{IC}
\]

This is not a universal criterion for every rock mass. It assumes a suitable elastic regime and a defined crack geometry. Heterogeneous rock, frictional joints, mixed-mode loading, plasticity, and fluid pressure require richer criteria.

### 2.2 Energy release rate

An equivalent energy view uses the energy release rate G, the decrease in potential energy per unit new crack area:

\[
G=-\frac{\partial\Pi}{\partial A}
\]

where Π is the system potential energy and A is crack area. In ideal brittle fracture, propagation occurs when G reaches the critical fracture energy G_c. For isotropic linear elasticity, G and K are related through the elastic modulus and plane-stress/plane-strain condition.

**Design implication:** a game model should distinguish:
- stress loading;
- material resistance;
- existing crack geometry;
- energy available for new surface;
- whether the crack can connect to another weak plane.

A simple threshold on local stress alone will create cracks in the wrong places and ignore crack length and orientation.

### 2.3 Mixed-mode fracture and branching

Real cracks may experience:
- Mode I: opening;
- Mode II: in-plane shear;
- Mode III: out-of-plane shear.

Mixed-mode loading changes crack direction and propagation resistance. In a game-scale model, use a small set of candidate directions and a material-specific directional resistance rather than a full continuum crack solver.

Branching should be constrained by energy availability. One crack should not spawn unlimited branches. Each branch consumes a share of the available fracture energy and should reduce or redistribute the energy available to the parent front.

### 2.4 Hydraulic fracture coupling

Fluid pressure acting on crack faces reduces effective closing traction. A reduced propagation criterion can combine mechanical stress intensity with pressure contribution:

\[
K_I^{eff}=K_I^{remote}+K_I^{fluid}
\]

The pressure contribution depends on crack shape and pressure distribution; it is not simply pressure multiplied by a universal constant. Fluid viscosity and flow resistance also create pressure gradients along the crack, so the tip pressure may differ substantially from the inlet pressure.

The USGS review of hydraulic-fracturing-induced seismicity explains that pressurized fluid can propagate fractures and may also reactivate pre-existing faults. [1]

## 3. Fault slip and fluid-induced seismicity

### 3.1 Coulomb failure condition

A simplified frictional fault criterion is:

\[
\tau\geq c+\mu_f(\sigma_n-p)
\]

where τ is shear stress, c cohesion, μ_f friction coefficient, σ_n normal stress, and p pore pressure. This expresses the effective-normal-stress effect: higher pore pressure reduces frictional resistance when other terms are held fixed.

A Coulomb failure function can be represented as:

\[
F=\tau-\mu_f(\sigma_n-p)-c
\]

A positive F indicates the chosen simplified strength threshold has been exceeded. This is a local criterion, not a complete earthquake prediction model.

### 3.2 Multiple triggering mechanisms

Reviews identify several mechanisms that may operate together or sequentially:
1. pore-pressure diffusion;
2. poroelastic stress transfer;
3. static Coulomb stress transfer from prior slip;
4. aseismic slip and time-dependent stress redistribution;
5. in some settings, thermoelastic stress and chemical weakening.

Pore pressure is especially important near fluid injection, while poroelastic stress and aseismic slip can contribute farther away or after injection has ceased. [2][3]

### 3.3 Why fracture-network topology matters

A high-permeability fracture network can transmit pressure to a larger fault that is not directly intersected by the original injection point. A field study in Alberta found that pre-existing fracture systems provided pressure pathways to a larger fault capable of hosting a felt earthquake. [4]

For Seedrift, this makes graph connectivity a meaningful physical variable:
- isolated cracks may store pressure locally;
- connected cracks transmit pressure;
- a narrow bottleneck delays pressure propagation;
- a newly opened connection can activate a previously isolated fault segment.

Do not use straight-line distance alone as a proxy for pressure communication.

### 3.4 Pressure diffusion timescale

A simple diffusion estimate is:

\[
t_d\sim\frac{L^2}{D_h}
\]

where L is a characteristic distance and D_h is hydraulic diffusivity. This is an order-of-magnitude timescale, not an exact arrival-time solution. Heterogeneous permeability, storage, anisotropy, and fracture connectivity can make propagation non-radial and multi-rate.

### 3.5 Earthquake sequence model

A reduced fault-segment state could contain:
- orientation and area;
- normal and shear stress proxies;
- pore pressure;
- friction and cohesion;
- accumulated aseismic slip;
- last event time;
- stress transferred from nearby event segments;
- a bounded damage/roughness descriptor.

When the failure criterion is crossed, an event can:
1. release a bounded fraction of stored elastic energy;
2. produce a slip increment;
3. emit seismic waves;
4. transfer stress to connected fault segments;
5. alter fracture aperture and permeability;
6. generate afterslip or delayed pressure redistribution.

This is a stylized event model, not a validated earthquake forecast. Do not claim deterministic prediction of real earthquake magnitudes or timing.

## 4. Multiphase flow: liquid, gas, and capillary pressure

### 4.1 Saturation is a state variable

For two immiscible phases, liquid and gas saturations satisfy:

\[
S_l+S_g=1
\]

for a fully occupied pore volume in a two-phase model. If ice, non-aqueous liquids, or disconnected residual phases are represented, the saturation accounting must be extended.

### 4.2 Capillary pressure

The pressure difference between non-wetting and wetting phases is:

\[
p_c=p_g-p_l
\]

Capillary pressure depends on saturation and pore geometry. A common simplified retention relationship is a van Genuchten-type curve; its parameters are material-specific and must not be treated as universal constants.

### 4.3 Relative permeability

Each phase experiences reduced effective permeability as saturation changes:

\[
\mathbf q_\alpha=-\frac{k k_{r\alpha}(S)}{\mu_\alpha}
(\nabla p_\alpha-\rho_\alpha\mathbf g)
\]

where α identifies liquid or gas, k is intrinsic permeability, k_r is phase relative permeability, and μ is phase viscosity.

A phase can be present but poorly connected, so its relative permeability may be close to zero. This explains why gas can be trapped in wet pores or why liquid flow can collapse as gas saturation rises.

### 4.4 Hysteresis and trapping

Drainage (non-wetting phase enters) and imbibition (wetting phase returns) do not generally follow identical saturation curves. Residual trapping means a phase can remain disconnected after the main flow path retreats.

A game model should therefore consider:
- current saturation;
- previous drainage/imbibition direction;
- residual trapped fraction;
- capillary threshold;
- relative permeability.

Without hysteresis, liquid and gas may unrealistically reverse through the same states with no memory.

### 4.5 Gas dissolution and exsolution

Gas can dissolve into liquid or come out of solution when pressure, temperature, or composition changes. Henry's law is a useful dilute-solution approximation for equilibrium, but real multicomponent systems may need fugacity/activity corrections.

Gameplay examples:
- pressure drop releases dissolved gas bubbles in a spring;
- warming changes gas solubility and vent emissions;
- gas accumulation reduces liquid permeability;
- gas escape changes local pressure and creates a delayed discharge pulse.

Do not treat every gas pocket as water vapor: methane, CO2, and other gases have distinct chemistry and safety implications.

## 5. Cavitation and bubble dynamics

### 5.1 Cavitation threshold

Cavitation occurs when local liquid pressure falls sufficiently close to or below the vapor pressure for vapor cavities to form, with nucleation behavior influenced by dissolved gas, impurities, and available nuclei.

It is not simply “water boils at low pressure” in the same way as bulk boiling. Cavitation is a local pressure-driven phase-change phenomenon and may occur in flowing liquid at temperatures well below its normal boiling point.

### 5.2 Rayleigh–Plesset equation

For an idealized spherical bubble in an infinite liquid, a classical form is:

\[
R\ddot R+\frac{3}{2}\dot R^2=
\frac{1}{\rho_l}
\left(p_b-p_\infty-\frac{2\sigma}{R}
-\frac{4\mu_l\dot R}{R}\right)
\]

where R is bubble radius, ρ_l liquid density, p_b bubble internal pressure, p_∞ surrounding pressure, σ surface tension, and μ_l dynamic viscosity.

The equation has assumptions: spherical symmetry, an effectively infinite liquid domain, and simplified treatment of compressibility and thermal effects. It is useful for understanding single-bubble dynamics, not for directly simulating every bubble in a complex cave or river. [5][6]

### 5.3 Collapse and erosion

A collapsing cavity can create strong local pressure transients and microjets, especially near solid boundaries. Repeated collapse can pit and erode material. The magnitude depends on bubble dynamics, proximity to walls, liquid compressibility, and the surrounding flow.

For Seedrift, a reduced cavitation event can:
- spawn a short-lived bubble-cloud state when pressure falls below a material/fluid threshold;
- evolve a bounded bubble-volume proxy;
- collapse it when pressure recovers;
- apply a small local erosion/damage impulse;
- emit a sharp acoustic transient.

Do not apply a huge arbitrary explosion force. Cavitation damage is localized and cumulative; a game abstraction should preserve that character.

## 6. Pressure transients, fatigue, and subcritical crack growth

A rock or structure can fail after many cycles even if each cycle remains below the instantaneous failure threshold.

A Paris-law-style fatigue relation for a suitable crack-growth regime is:

\[
\frac{da}{dN}=C(\Delta K)^m
\]

where a is crack length, N cycle count, ΔK stress-intensity range, and C,m are material/environment parameters. This empirical relation applies only over a defined fatigue-growth regime; it should not be extrapolated to all stress levels or all rock types.

Other time-dependent crack-growth processes include stress corrosion and subcritical crack growth, where chemical interaction at the crack tip changes growth rates.

A compact simulation can accumulate fatigue damage from:
- pressure pulses;
- repeated thermal expansion/contraction;
- freeze-thaw cycles;
- repeated impacts;
- cyclic fluid loading.

Damage should depend on amplitude, cycle count, material, and environmental conditions. A single universal damage increment per event will produce poor material differentiation.

## 7. A causal example: geothermal reservoir to surface event

A plausible chain for a Seedrift hydrothermal region:

1. Geothermal heating changes liquid density, viscosity, and gas solubility.
2. Buoyancy and pressure gradients drive fluid circulation.
3. Dissolved gas exsolves in a pressure-drop zone.
4. Gas saturation changes relative permeability and redirects liquid flow.
5. Thermal and pore-pressure changes alter effective stress on a fault.
6. A critically stressed segment slips, emitting seismic waves.
7. Slip changes fracture aperture and pressure connectivity.
8. A new pathway redirects hot fluid toward the surface.
9. Rapid pressure reduction near an outlet produces bubble formation/cavitation-like transients.
10. Mineral precipitation and cooling alter the pathway over longer timescales.

This chain combines slow regional evolution with fast local events. It should not be collapsed into one synchronous update.

## 8. Numerical and simulation architecture

### 8.1 Separate time scales

Use distinct update tiers:
- **slow:** mineral alteration, fatigue accumulation, thermal diffusion;
- **medium:** groundwater pressure and multiphase saturation;
- **event-driven:** fracture propagation and fault slip;
- **fast transient:** bubble collapse, seismic wave propagation, impact response.

A regional simulation can update slow state on fixed steps, while fast transients are represented as bounded event records with analytic envelopes rather than integrating every microsecond.

### 8.2 Event records and causal ordering

An event record should include:
- stable event ID;
- source region/segment;
- event type;
- creation simulation time;
- affected graph nodes or spatial radius;
- energy/stress/pressure budget;
- decay or completion time;
- deterministic seed where procedural variation is needed.

Use a stable priority/order rule. Events should not recursively generate unbounded same-frame events. Enforce event caps, depth caps, and energy budgets.

### 8.3 Conservation and admissibility

At every phase transfer:
- liquid mass lost must equal vapor mass gained, within the modeled system;
- phase saturations must remain within [0,1];
- phase sum must match pore occupancy;
- pressure and temperature remain within material/model bounds;
- fracture aperture must not become negative;
- event energy released cannot exceed stored energy plus explicit sources;
- mass moved between connected fracture nodes must be removed from the source and added to the destination.

When a solver update violates bounds, use a conservative correction or reject/substep the update. Silent clamping can destroy mass or energy.

### 8.4 Deterministic reduced-order strategy

For Seedrift:
1. regional matrix fields store pressure, temperature, liquid/gas saturation, dissolved species, and damage;
2. sparse fracture/fault graphs store aperture, transmissivity, stress, and connectivity;
3. a bounded pressure-flow solve advances connected graph segments;
4. a regional exchange step couples matrix and fracture states;
5. threshold events trigger bounded slip or propagation;
6. visual/audio effects consume event records but do not own physical state.

This architecture can support causal interactions without a global high-resolution multiphase CFD or geomechanics solver.

## 9. Recommended implementation order (research only)

1. Define a fault/fracture graph schema and stable identity model.
2. Add pressure diffusion along connected graph edges with mass conservation.
3. Add a simple effective-stress/fault-strength calculation.
4. Add deterministic slip events with bounded stress transfer.
5. Connect slip to fracture aperture and acoustic/seismic event emission.
6. Add two-phase saturation only in selected hydrothermal or cave regions.
7. Add capillary and relative-permeability curves per material.
8. Add gas exsolution as a bounded transfer between dissolved and free-gas pools.
9. Add cavitation only where local pressure/flow conditions justify it.
10. Add fatigue accumulation and fracture growth after budgets and causal ordering are established.

Do not start with a full crack-front solver, full earthquake rupture dynamics, or a bubble-resolved cavitation solver.

## 10. Explicit caveats

- Fluid-induced seismicity is multi-mechanism and site-dependent; pressure diffusion alone is not a universal explanation.
- The existence of a fracture network does not guarantee that it is hydraulically connected or critically stressed.
- Coulomb failure is a threshold model, not a reliable standalone earthquake forecast.
- Linear-elastic fracture mechanics is not appropriate for every jointed, porous, damaged, or ductile material.
- The cubic law and ideal bubble equations have restrictive assumptions.
- Cavitation is not identical to bulk boiling.
- Multiphase relative permeability and capillary curves require material-specific calibration.
- No parameters in this document have been calibrated to Seedrift's fictional planet.
- This research does not establish that any of these mechanics currently exist in the codebase.

## 11. References

1. Schultz et al. (2020), USGS, **Hydraulic fracturing induced seismicity**: https://pubs.usgs.gov/publication/70214548
2. **The physical mechanisms of induced earthquakes** (Nature Reviews Earth & Environment, 2023): https://www.nature.com/articles/s43017-023-00497-8
3. **Review: Induced Seismicity During Geoenergy Development—A Hydromechanical Perspective** (2022): https://doi.org/10.1029/2021JB023141
4. **Large-Scale Fracture Systems Are Permeable Pathways for Fault Activation During Hydraulic Fracturing** (2021): https://doi.org/10.1029/2020JB020311
5. **Experimental evaluation of methodologies for single transient cavitation bubble generation in liquids** (2021): https://link.springer.com/article/10.1007/s00348-021-03260-1
6. **Cavitation review, Part I: Modeling of external cavitating flows with an emphasis on supercavitation** (2026): https://doi.org/10.1016/j.physrep.2026.06.004
7. **Numerical simulation and analysis of multi-scale cavitating flows** (Journal of Fluid Mechanics): https://www.cambridge.org/core/journals/journal-of-fluid-mechanics/article/numerical-simulation-and-analysis-of-multiscale-cavitating-flows/140035CEB3379D25EE6ABF3F55EC5CB6

## 12. Change and verification record

- Adds research on fracture initiation/propagation, fluid-induced seismicity, connected fault networks, multiphase flow, cavitation, and cyclic damage.
- Provides a reduced-order architecture and causal geothermal scenario.
- No gameplay code, scenes, project settings, or runtime systems were changed.
- No tests, parser checks, gameplay checks, benchmarks, or audits were run.
