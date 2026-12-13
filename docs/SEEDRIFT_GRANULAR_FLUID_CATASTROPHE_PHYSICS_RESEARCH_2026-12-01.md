# Seedrift Granular-Fluid Catastrophes, Non-Newtonian Rheology, Shock Waves and Fluid-Structure Interaction — 2026-12-01

**Date:** 2026-12-01  
**Repository:** `RamProjector/SRGG`  
**Target branch:** `feature/biome-ground-cover-instancing` (existing PR #97)  
**Status:** research and architecture guidance only.

## 1. Research objective

This research extends the existing physics documents into the mechanics of catastrophic terrain events and fast fluid transients:

- dense granular flow and grain-fluid mixtures;
- non-Newtonian mud and debris rheology;
- entrainment, segregation, and deposition;
- dam-break and flash-flood bores;
- compressible shock waves and pressure fronts;
- fluid-structure interaction (FSI);
- erosion, scour, and structural failure;
- reduced-order simulation suitable for a deterministic open world.

The central result is that catastrophic flows are **state-changing mixtures**. Their behavior changes with solid concentration, pore pressure, grain agitation, sorting, and fluid content. A single fixed viscosity or friction coefficient cannot represent the entire event from initiation through runout to deposition. USGS research explicitly describes debris flows that transition between nearly rigid, friction-dominated masses and highly mobile, fluid-supported mixtures. [1][2][3]

## 2. Granular-fluid mixture mechanics

### 2.1 Two interacting phases

Represent a debris mass as:
- a solid granular phase: gravel, sand, soil aggregates, boulders;
- a fluid phase: water, mud, dissolved material, and possibly entrained gas.

The phases exchange momentum and affect one another's resistance. The solid phase has enduring frictional contacts and collisions; the fluid phase transports momentum through pressure and viscous stresses.

A mixture density can be approximated by:

\[
\rho_m=\phi_s\rho_s+(1-\phi_s)\rho_f
\]

where φ_s is solid volume fraction, ρ_s solid density, and ρ_f fluid density. This assumes a two-phase saturated mixture with volume fractions summing to one; pore gas or multiple fluid phases require more terms.

### 2.2 Effective granular stress

Pore pressure supports part of the normal load. A simplified effective normal stress is:

\[
\sigma'_n=\sigma_n-p
\]

and frictional resistance is:

\[
\tau_f=c+\mu_g\sigma'_n
\]

where c is cohesion and μ_g is an effective grain friction coefficient. If pore pressure rises, effective contact stress and frictional resistance can decrease. The fluid then carries a larger fraction of the load and the mixture can become more mobile.

This is a physical feedback, not an arbitrary “mud mode” toggle. The USGS mixture model explicitly partitions resistance between solid and fluid phases according to evolving pore-fluid pressure. [1][2]

### 2.3 Why one rheology fails

Observed debris surges can have:
- coarse, high-friction fronts;
- fluid-rich, lower-resistance tails;
- internal zones with different grain sizes and pore pressures;
- changing behavior as particles are entrained, sorted, crushed, or deposited.

A fixed Bingham or Herschel–Bulkley fluid can be useful for a particular material regime, but cannot universally represent a granular mass that changes from a nearly rigid slide into a grain-fluid surge and then a deposit. USGS critiques fixed-rheology approaches for this reason. [3]

## 3. Non-Newtonian rheology

### 3.1 Newtonian baseline

For a Newtonian fluid:

\[
\tau=\mu\dot\gamma
\]

where τ is shear stress, μ dynamic viscosity, and γ-dot shear rate.

### 3.2 Bingham plastic

A Bingham model has a yield stress:

\[
\tau=\tau_y+\mu_p\dot\gamma
\]

after the material yields. Below τ_y, an ideal Bingham material does not flow. This is useful for some mud-like materials but is not a universal debris-flow law.

### 3.3 Herschel–Bulkley

A generalized yield-stress model is:

\[
\tau=\tau_y+K\dot\gamma^n
\]

where K is consistency and n is the flow index:
- n<1: shear-thinning;
- n=1: Bingham-like linear post-yield behavior;
- n>1: shear-thickening.

This can model some mud suspensions and slurries. It does not explicitly represent enduring grain contacts, pore-pressure evolution, or coarse-particle collisions.

### 3.4 Granular μ(I) rheology

Dense dry granular flow can be described using an inertial number:

\[
I=\frac{d\dot\gamma}{\sqrt{P/\rho_s}}
\]

where d is grain diameter, P granular pressure, and ρ_s grain density.

A common constitutive form is:

\[
\mu(I)=\mu_s+\frac{\mu_2-\mu_s}{I_0/I+1}
\]

where μ_s is the quasi-static friction limit, μ_2 the high-inertial limit, and I_0 a transition parameter. This links effective friction to grain-scale deformation rate relative to pressure confinement.

The μ(I) framework is a major advance for dense granular flow, but it has limitations for polydisperse, irregular, cohesive, nonlocal, or fluid-saturated mixtures. A 2024 review discusses extensions for nonlocality, grain-size effects, shape, and segregation. [4]

### 3.5 Seedrift material-regime model

Rather than choosing one global rheology, use a material-regime selector based on measurable state:
- solid volume fraction;
- pore pressure ratio;
- grain-size distribution;
- agitation/inertial proxy;
- fluid viscosity;
- cohesion and friction;
- saturation.

Use this to blend resistance contributions, not to abruptly swap unrelated equations. A stable blend must remain monotonic and bounded over the supported state range.

## 4. Entrainment, segregation, and deposition

### 4.1 Entrainment

A moving flow can erode and incorporate material from its bed. This increases its mass and changes its composition. Entrainment may increase momentum and runout, but it can also increase friction and reduce mobility depending on the material incorporated.

A simple depth-averaged mass balance is:

\[
\frac{\partial h}{\partial t}+\nabla\cdot(h\mathbf u)=E-D
\]

where h is flow depth, u depth-averaged velocity, E entrainment rate, and D deposition rate. The exact source terms must use consistent units and account for solid and fluid mass separately if mixture composition changes.

### 4.2 Grain-size segregation

Different grain sizes can migrate to different parts of a flow. Coarse particles may rise or concentrate near the surface/front, while fine particles and fluid occupy other regions. This changes local permeability, friction, collision behavior, and deposit structure.

The 2024 granular-media review highlights polydispersity, segregation, grain shape, and nonlocal effects as important beyond simple monodisperse μ(I) models. [4]

### 4.3 Deposition and stopping

A flow deposits when its driving stresses can no longer overcome resistance, or when geometry and drainage cause it to lose mobility. Deposition should depend on:
- slope and curvature;
- basal friction and roughness;
- pore pressure dissipation;
- solid concentration and grain sorting;
- fluid drainage;
- material cohesion.

Avoid using only a fixed travel distance or arbitrary timer.

### 4.4 Topography feedback

The flow changes the terrain:
- erosion lowers or widens the bed;
- deposition raises the bed and creates levees or lobes;
- channel blockage diverts later flow;
- a new deposit can alter drainage and vegetation substrate.

The 2025 review of debris-flow modeling emphasizes rheological, morphological, and entrainment dynamics along the hazard chain. [5]

## 5. Depth-averaged mixture flow

A practical runtime model can use depth-averaged mass and momentum rather than resolving every grain.

A generic shallow mixture mass balance:

\[
\frac{\partial h}{\partial t}+\nabla\cdot(h\mathbf u)=E-D
\]

A schematic momentum balance:

\[
\frac{\partial(h\mathbf u)}{\partial t}
+\nabla\cdot\left(h\mathbf u\otimes\mathbf u
+\frac12 gh^2\mathbf I\right)
=gh\mathbf S_b-\frac{\boldsymbol\tau_b}{\rho_m}
+\mathbf S_{exchange}
\]

where S_b represents bed slope, τ_b basal resistance, and S_exchange collects phase exchange and other modeled forces. This schematic form omits several terms needed for a specific validated solver, including variable density, non-hydrostatic pressure, pore-pressure partition, and detailed interphase drag.

USGS developed depth-integrated Coulomb-mixture equations for three-dimensional terrain, with explicit solid/fluid interactions and pore-pressure evolution. [1][6]

### Recommended game-scale representation

- use a height/depth field over coarse terrain cells;
- store mixture velocity and solid fraction;
- store pore-pressure ratio or fluid-support fraction;
- use material-specific basal friction and rheology;
- add bounded entrainment/deposition;
- update terrain only in the affected region;
- preserve total solid and fluid mass.

This gives believable runout, channelization, and deposition without per-grain simulation.

## 6. Flash floods, dam-break bores, and shock-like fronts

### 6.1 Shallow-water bores

A rapid flood front is often a hydraulic bore: a moving discontinuity or steep transition in depth and velocity. It can exert strong impact loads even when the fluid is treated as incompressible.

The shallow-water equations conserve mass and momentum across a moving front. The Rankine–Hugoniot jump conditions relate upstream and downstream states. Do not confuse a hydraulic bore with a high-Mach gas-dynamic shock wave; the governing assumptions and wave speeds differ.

### 6.2 Compressible shock waves

For a compressible fluid, shocks are thin regions with rapid changes in pressure, density, temperature, and velocity. Conservation of mass, momentum, and energy across the shock gives the Rankine–Hugoniot relations.

For a normal shock in a calorically perfect gas, with upstream Mach number M1 and ratio of specific heats γ:

\[
\frac{p_2}{p_1}=1+\frac{2\gamma}{\gamma+1}(M_1^2-1)
\]

\[
\frac{\rho_2}{\rho_1}
=\frac{(\gamma+1)M_1^2}{(\gamma-1)M_1^2+2}
\]

These equations apply to idealized normal shocks in a perfect gas, not water bores, granular fronts, or arbitrary multiphase mixtures. The entropy condition requires nondecreasing entropy across a physical shock. NASA's compressible-flow reference gives the energy, entropy, and Rankine–Hugoniot relations. [7]

### 6.3 Practical event types

Keep distinct:
- hydraulic bore: fast free-surface water front;
- compressible pressure wave: acoustic or blast-like disturbance in a compressible medium;
- granular surge front: frictional grain-fluid mass;
- elastic seismic wave: stress wave through solid material.

They have different propagation speeds, attenuation, and loading mechanisms. A shared generic “shock” object would lose important physical distinctions.

## 7. Fluid-structure interaction (FSI)

### 7.1 Two-way coupling

A fluid applies pressure and shear to a structure. The structure deforms, changing the fluid boundary and therefore changing the flow. Two-way coupling is important when deformation is large enough to affect the flow field or when structural motion changes impact loading.

A one-way approximation is adequate when the structure is rigid and its motion/deformation has negligible effect on the fluid. A two-way model is needed for flexible barriers, gates, bridges, floating debris, and structures near failure.

### 7.2 Pressure and force

For pressure acting on a surface:

\[
\mathbf F_p=-\int_A p\mathbf n\,dA
\]

Viscous shear contributes an additional surface traction. For a coarse game model, approximate pressure distribution over a small number of surface patches and integrate force and moment.

### 7.3 Momentum transfer and impulse

The impulse imparted over a collision interval is:

\[
\mathbf J=\int_{t_0}^{t_1}\mathbf F(t)\,dt
\]

Impulse is often more robust than applying an arbitrary instantaneous force. It helps distinguish a brief high-pressure impact from a sustained lower-pressure load.

### 7.4 Flash-flood impact

A 2019 open-access study used three-dimensional incompressible CFD-based FSI to estimate initial dam-break wave impact on structural components, validating against experimental datasets. It notes that peak initial dynamic impact can be decisive before later scour or sliding failure. [8]

### 7.5 Structural failure modes

Model separately:
- sliding: horizontal force exceeds basal resistance;
- overturning: moment about the support exceeds restoring moment;
- uplift: fluid pressure reduces effective foundation contact;
- scour: erosion removes support material;
- bending/fatigue: repeated loads accumulate damage;
- fracture: local stress exceeds material strength.

A structure should not fail merely because water depth exceeds a magic threshold. Its geometry, mass, foundation, material, and load history matter.

## 8. Catastrophic event chain

A physically connected Seedrift event can proceed as follows:

1. Intense rainfall saturates a slope.
2. Pore pressure rises and effective stress falls.
3. A shallow failure releases granular material.
4. The mass entrains loose sediment and water downslope.
5. Solid concentration and pore pressure evolve, changing rheology.
6. A coarse front and fluid-rich tail develop different resistance.
7. The flow enters a channel, producing a rapid surge.
8. The surge impacts a bridge or barrier, transferring impulse and moment.
9. The structure slides or overturns if its resistance is exceeded.
10. Debris blocks the channel; upstream water backs up.
11. The blockage fails, generating a new flood bore.
12. Deposition changes terrain and future drainage.

Each step should be caused by state changes and threshold crossings, not scripted as an unconditional cinematic sequence.

## 9. Numerical architecture and stability

### 9.1 Conservation laws

For mixture simulation, track:
- solid mass;
- liquid mass;
- gas mass if modeled;
- momentum;
- energy where thermal coupling is active.

Entrainment transfers material from bed to flow. Deposition transfers it back. Erosion/deposition must not create mass.

### 9.2 Positivity and admissibility

Constrain:
- flow depth h >= 0;
- solid fraction within physical bounds;
- fluid saturation within [0,1];
- pore pressure within supported model bounds;
- density and viscosity positive;
- deposited mass nonnegative.

A numerical update that produces negative depth or impossible composition must be rejected, substepped, or conservatively corrected.

### 9.3 CFL condition

For explicit shallow-flow updates, timestep must respect the fastest relevant wave speed and cell size:

\[
\Delta t\leq C_{CFL}\frac{\Delta x}{|u|+c}
\]

where c is the relevant gravity-wave speed for a shallow-water model, and C_CFL depends on the numerical scheme. For a two-dimensional grid, the actual multidimensional stability bound depends on both directions and discretization.

### 9.4 Wetting and drying

Flow fronts expose dry cells. Numerical methods must handle near-zero depth without dividing by zero or generating negative depth. A small wetting threshold, conservative flux treatment, and dry-state rules are required.

### 9.5 Local simulation domains

Use a bounded event domain:
- activate cells near the failure and connected drainage paths;
- expand only if the flow reaches a boundary;
- retain a coarse event summary after the flow settles;
- update terrain patches and hydrology only where mass moved;
- limit active cells and substeps per frame.

Do not run a planet-wide high-resolution debris solver continuously.

## 10. Recommended implementation hierarchy

| Tier | Model | Use |
|---|---|---|
| 0 | Material resistance and terrain metadata | Global baseline |
| 1 | Regional slope stability and rainfall saturation | Failure initiation |
| 2 | Depth-averaged shallow-water flow | Clear-water floods and bores |
| 3 | Depth-averaged granular-fluid mixture | Debris flows and avalanches |
| 4 | Entrainment, deposition, segregation proxies | Terrain evolution |
| 5 | Structure impact impulse and failure modes | Bridges, barriers, shelters |
| 6 | Local high-fidelity CFD/DEM/FSI | Offline reference or limited set pieces |

Start with tier 1 and a simple conservative tier 2. Add mixture rheology only when the state variables and mass transfers are well-defined.

## 11. Architecture recommendations for Seedrift

1. Extend the material registry with grain-size class, cohesion, friction, density, porosity, erodibility, and saturated strength.
2. Represent bed sediment as conserved mass by size class in regional terrain cells.
3. Define a local event-grid abstraction that can be activated for flood/debris events.
4. Separate clear-water flow from granular-fluid mixture flow.
5. Use pore pressure and solid fraction to evolve resistance.
6. Track entrainment/deposition as conservative transfers.
7. Let flow alter terrain elevation and channel capacity.
8. Represent structural loads as force/impulse records with contact patches.
9. Give structures explicit mass, support geometry, foundation resistance, and failure state.
10. Feed the settled deposit back into hydrology, soil, ecology, and collision geometry.

## 12. What not to do

- Do not model debris flow as ordinary water with a high fixed viscosity.
- Do not use one rheology for initiation, runout, and deposition.
- Do not confuse hydraulic bores with compressible gas shocks.
- Do not apply gas-dynamic shock equations directly to water or granular mixtures.
- Do not let entrainment add mass without removing it from the bed.
- Do not assume more sediment always means more mobility; concentration and pore pressure interact.
- Do not apply structural failure based on water depth alone.
- Do not simulate every grain or every structural fluid boundary in the global game loop.
- Do not claim these models are already implemented or calibrated.

## 13. References

1. Iverson & Denlinger (2001), USGS, **Mechanics of debris flows and debris-laden flash floods**: https://www.usgs.gov/publications/mechanics-debris-flows-and-debris-laden-flash-floods
2. Iverson & Vallance (2001), **New views of granular mass flows**: https://pubs.usgs.gov/publication/70023647
3. Iverson (2003), USGS, **The debris-flow rheology myth**: https://pubs.usgs.gov/publication/70024614
4. Kamrin et al. (2024), **Advances in Modeling Dense Granular Media**, Annual Review of Fluid Mechanics: https://doi.org/10.1146/annurev-fluid-121021-022045
5. Bilal & Kumar (2025), **Physical modelling to map the rheological and morphological dynamics along with entrainment mechanics of debris flow**: https://doi.org/10.1186/s40677-025-00349-1
6. Iverson et al. (2001), USGS, **Flow of variably fluidized granular masses across three-dimensional terrain I. Coulomb mixture theory**: https://www.usgs.gov/publications/flow-variably-fluidized-granular-masses-across-three-dimensional-terrain-i-coulomb
7. NASA Glenn, **Equations, Tables, and Charts for Compressible Flow (NACA Report 1135)**: https://www.grc.nasa.gov/WWW/K-12/airplane/Images/naca1135.pdf
8. **Use of fluid structure interaction technique for flash flood impact assessment of structural components** (2019): https://doi.org/10.1111/jfr3.12581
9. USACE HEC-RAS, **Introduction: Taxonomy and Rheology of Debris Flows**: https://www.hec.usace.army.mil/confluence/rasdocs/rasmuddebris/non-newtonian-user-s-manual/introduction-taxonomy-and-rheology-of-debris-flows

## 14. Change and verification record

- Adds research on non-Newtonian rheology, dense granular flow, phase interaction, entrainment, segregation, deposition, hydraulic bores, compressible shocks, and fluid-structure interaction.
- Provides a causal catastrophic event chain and a bounded local simulation architecture.
- No gameplay code, scenes, project settings, or runtime systems were changed.
- No tests, parser checks, gameplay checks, benchmarks, or audits were run.
