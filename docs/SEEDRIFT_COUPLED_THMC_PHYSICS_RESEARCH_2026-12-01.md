# Seedrift Coupled THMC Physics Research — 2026-12-01

**Date:** 2026-12-01  
**Repository:** `RamProjector/SRGG`  
**Target branch:** `feature/biome-ground-cover-instancing` (existing PR #97)  
**Companion documents:** `SEEDRIFT_PHYSICAL_SIMULATION_AND_COLLISION_RESEARCH_2026-12-01.md`; `SEEDRIFT_ADVANCED_PHYSICS_RESEARCH_2026-12-01.md`  
**Status:** research and design guidance only.

## 1. Research objective: move from adjacent systems to coupled physics

The next step beyond individual models for heat, water, stress, and chemistry is a coupled thermo-hydro-mechanical-chemical (THMC) model. In fractured porous material, these processes influence one another in both directions:

- temperature changes fluid viscosity, reaction rates, thermal strain, and phase state;
- fluid pressure changes effective stress and can open or close fractures;
- deformation changes porosity, fracture aperture, and permeability;
- flow transports heat and dissolved species;
- chemical dissolution/precipitation changes solid mass, pore space, and permeability;
- changing permeability redirects future flow and heat transport.

Research on fractured rock describes these feedbacks and the numerical difficulty of coupling matrix and fracture domains. A 2021 model couples balance laws for momentum, mass, and energy with fracture contact and Coulomb friction; a 2026 thermodynamics-based study integrates heat, flow, deformation, and sorptive reactive transport. [1][2][3]

For Seedrift, the objective is not a full subsurface engineering simulator. It is a compact set of causally connected regional state variables that can produce consistent outcomes without solving every pore or crack.

## 2. Core equations and physical meaning

### 2.1 Effective stress and poroelasticity

For a saturated porous solid, a common effective-stress form is:

\[
\boldsymbol{\sigma}'=\boldsymbol{\sigma}-\alpha_B p\mathbf I
\]

where σ is total stress, p is pore pressure, α_B is the Biot coefficient, and I is the identity tensor. The simplified expression σ' = σ - pI assumes α_B approximately 1. Effective stress governs how pore pressure changes the load carried by the solid skeleton.

A simplified linear poroelastic constitutive relationship is:

\[
\boldsymbol{\sigma}'=\mathsf C:\left(\boldsymbol{\varepsilon}-\boldsymbol{\varepsilon}_{th}-\boldsymbol{\varepsilon}_{ch}\right)
\]

where C is the elastic stiffness tensor, ε is strain, and the subtracted terms represent thermal and chemical eigenstrains. This is a conceptual extension: real constitutive laws depend on material, saturation, damage, and deformation range.

USGS work shows that groundwater flow and pore pressure affect effective stress and slope-failure potential, with spatial flow and boundary conditions important to the result. [4]

### 2.2 Fluid flow through porous material

Darcy flow:

\[
\mathbf q=-\frac{k}{\mu}(\nabla p-\rho\mathbf g)
\]

where k is intrinsic permeability, μ fluid dynamic viscosity, p pressure, and ρg gravity. For variably saturated material, relative permeability and capillary pressure are required; a single constant k is insufficient.

### 2.3 Heat transport

A reduced porous-medium energy equation can be written:

\[
(\rho c)_{eff}\frac{\partial T}{\partial t}
+\rho_f c_f\mathbf q\cdot\nabla T
=\nabla\cdot(k_T\nabla T)+Q
\]

where effective volumetric heat capacity includes solid and fluid contributions, the second term advects heat with water, k_T is effective thermal conductivity, and Q collects sources/sinks such as geothermal heat, reaction heat, or phase change.

### 2.4 Reactive transport

For a dissolved species concentration c:

\[
\frac{\partial(\phi S c)}{\partial t}
+\nabla\cdot(\mathbf q c)
=\nabla\cdot(\phi S D\nabla c)+R(c,T,pH,\mathcal M)
\]

where φ is porosity, S is water saturation, D is dispersion/diffusion, and R is the net reaction term. ℳ represents the reactive mineral assemblage.

### 2.5 The essential coupling

The equations are not independent because properties such as k, φ, S, and R may depend on pressure, strain, temperature, and mineral mass. The system is nonlinear: changing one field changes coefficients in other equations. Coupled-process reviews identify thermal-hydraulic, hydro-mechanical, thermo-mechanical, thermo-hydro-chemical, and full THMC interactions as distinct levels of coupling. [2][5]

## 3. Fracture aperture is a high-leverage state variable

A fracture's hydraulic aperture controls its flow capacity. For ideal laminar flow between smooth parallel plates, the cubic law gives transmissivity proportional to the cube of aperture:

\[
T_f\propto\frac{b^3}{12\mu}
\]

where b is hydraulic aperture. This idealization is sensitive to roughness, contact patches, tortuosity, and non-laminar flow; it is not an exact law for every natural fracture.

The important game-design implication is that a modest aperture change can produce a large flow change. For example, doubling idealized aperture increases the cubic-law transmissivity by a factor of eight.

A compact fracture state can include:
- hydraulic aperture;
- normal contact/closure;
- shear displacement;
- roughness or effective flow factor;
- mineral coating/fill fraction;
- damage/fatigue;
- local pressure and temperature;
- connectivity to adjacent fracture segments.

### 3.1 Opening and closure

A reduced model can update aperture from normal effective stress, thermal strain, and damage:

\[
b=b_0+\Delta b_{stress}+\Delta b_{thermal}+\Delta b_{damage}-b_{precipitate}
\]

Use bounded constitutive curves, not a globally linear formula that permits infinite opening or negative aperture. Contact closure should have a lower bound and may exhibit hysteresis.

### 3.2 Shear dilation

When rough fracture surfaces slide, asperities may force the fracture to dilate. A simplified shear-dilation increment can depend on shear displacement and roughness, but it should be bounded and material-specific. The 2021 coupled THM/fracture-contact work explicitly considers Coulomb contact and fracture dilation feeding back into the balance equations. [1]

### 3.3 Dissolution and precipitation

Mineral dissolution can enlarge flow paths; precipitation can narrow or clog them. This creates competing feedback:
- increased flow may deliver more reactant and accelerate alteration;
- increased flow may also flush products away and limit local saturation;
- precipitation can reduce flow and trap further reactants;
- stress may compact pores and alter reactive surface area.

Research reviews identify evolving porosity, fracture propagation, and clogging as major modeling challenges in fractured porous media. [5][6]

## 4. Freeze-thaw as a complete coupled example

Freeze-thaw is a particularly useful demonstration because it links thermal, hydraulic, mechanical, and material processes in one visible phenomenon.

### 4.1 Phase equilibrium and latent heat

Water freezing releases latent heat. During phase change, temperature can remain near the local phase boundary while energy is removed. A model must account for latent heat rather than instantly switching liquid water to ice without an energy budget.

A simplified enthalpy representation is:

\[
H(T,f_i)=\int c_p(T)\,dT+L_f f_i
\]

where f_i is ice fraction and L_f is latent heat of fusion per unit mass. The exact enthalpy reference and phase relation must be defined consistently.

### 4.2 Hydraulic redistribution and ice formation

As temperature falls, liquid water and ice coexist over a range depending on pore size, salinity, and pressure. Water can migrate toward freezing fronts, while ice formation changes available pore space and hydraulic conductivity.

A single “temperature below zero = all water freezes” rule is not physically adequate for porous ground. A reduced game model can use a temperature-dependent unfrozen-water curve and an ice saturation variable.

### 4.3 Frost heave and damage

Ice growth can generate pressure and displace soil/rock. Repeated freeze-thaw cycles can widen cracks and degrade strength. A 2024 review summarizes TH, TM, HM, THM, THC, and THMC approaches for frozen soils; a 2026 study develops a fully coupled THM model for freeze-thaw damage in fractured rock. [7][8]

For Seedrift, a useful coarse model is:
1. soil/rock has a pore-water and ice fraction;
2. freezing transfers liquid water to ice and consumes/releases latent heat;
3. local ice expansion or migration generates bounded frost pressure;
4. frost pressure and thermal cycling increment damage;
5. damage changes cohesion, permeability, and fracture aperture;
6. thaw returns meltwater, changes pore pressure, and may weaken slopes.

This can create frost cracking, unstable slopes, seasonal cave hazards, and changing water availability without simulating individual ice crystals.

## 5. Coupled failure: from rain to landslide

A physically motivated landslide event can be represented as a sequence, not a random probability roll:

1. rainfall supplies water at the surface;
2. infiltration raises soil moisture and may increase pore pressure;
3. pore pressure reduces effective normal stress;
4. reduced effective stress lowers available shear resistance;
5. gravity and slope geometry create driving shear stress;
6. failure occurs when the selected stability criterion is crossed;
7. the failed mass moves downslope and redistributes sediment;
8. the new slope geometry changes runoff and future infiltration.

A Mohr-Coulomb shear-strength approximation is:

\[
\tau_f=c'+(\sigma_n-u)\tan\phi'
\]

where c' is effective cohesion, σ_n total normal stress, u pore pressure, and φ' effective friction angle. A simple factor of safety compares resisting to driving forces, but the exact calculation depends on failure geometry and the chosen limit-equilibrium or continuum model.

USGS research demonstrates that groundwater flow affects both normal and shear stresses and that failure potential is spatially dependent. [4]

For a game, use regional slope units and a small set of failure surfaces. Do not attempt a full 3D geotechnical solver for every terrain triangle.

## 6. Fracture-network versus porous-matrix representation

A useful conceptual model separates:
- **matrix:** low-permeability porous rock/soil storing fluid and heat;
- **fractures:** high-permeability pathways with lower-dimensional geometry;
- **exchange:** flow and heat between matrix and fracture;
- **intersections:** locations where pathways connect or terminate.

Dual-continuum and discrete-fracture models make different tradeoffs. Dual-continuum methods are efficient but can hide individual pathways. Explicit discrete-fracture models represent connectivity more directly but cost more and require careful matrix-fracture exchange. Reviews discuss these conceptual models and the unresolved challenge of coupling changing apertures and propagating fractures. [5][6]

### Seedrift recommendation

Use a hybrid:
- regional porous matrix values for moisture, heat, and dissolved material;
- sparse explicit fracture segments near caves, vents, cliffs, and player-relevant geology;
- a graph for fracture connectivity;
- bounded exchange between graph segments and regional cells;
- procedural visual cracks as a representation of the physical fracture state.

A fracture graph node should contain only the state needed for the relevant gameplay. Do not generate an unbounded graph from every visible crack decal.

## 7. Numerical coupling: sequential versus fully coupled

Two broad solver strategies matter.

### 7.1 Sequential/partitioned coupling

Solve one process, then pass its updated state to the next:
1. flow;
2. heat;
3. mechanics;
4. chemistry;
5. update material properties.

Advantages: modular, easier to budget, easier to debug. Risks: splitting error, delayed feedback, and possible instability when coupling is strong.

### 7.2 Monolithic/fully coupled solving

Solve the interacting unknowns together in one nonlinear system. This can improve consistency for strongly coupled problems but requires more complex solvers, Jacobians, preconditioning, and convergence management.

Research on THM fractured porous media uses coupled balance laws and specialized contact solvers; reactive-transport literature also investigates operator-splitting schemes and their numerical sensitivity. [1][9]

### 7.3 Recommended game-scale compromise

Use a bounded predictor-corrector or two-pass regional update:
- predict pressure/temperature/water transport using current material properties;
- update deformation, phase fraction, and chemistry with bounded substeps;
- recompute permeability/porosity from the updated state;
- correct fluxes once if the property change exceeds a threshold;
- cap iterations and retain a deterministic fallback.

This is not a replacement for a converged scientific solver. It is a practical way to reduce one-way coupling artifacts while retaining a predictable frame budget.

## 8. Conservation across the coupled loop

The coupled model needs more than per-system correctness. It needs a global budget across state conversions.

### Water
Track liquid, ice, vapor, cloud water, surface water, soil water, and groundwater as distinct but transferable pools. Evaporation, condensation, freezing, melting, infiltration, and runoff must be explicit transfers.

### Mineral mass
Dissolution removes solid mineral mass and adds dissolved constituents in stoichiometric proportions. Precipitation performs the reverse. Adsorption moves material between dissolved and sorbed pools; it does not destroy it.

### Heat
Track conductive and advective energy, latent heat, geothermal/solar sources, and reaction heat. Avoid adding phase-change heat twice when liquid and ice are updated in separate systems.

### Solid deformation
Deformation changes volume and pore space. If the model tracks porosity, solid and fluid volume must remain geometrically compatible.

### Damage
Damage is generally an internal state variable, not a conserved mass. Its evolution should still have a defined energy or failure interpretation and should not spontaneously heal unless a recovery process is explicitly modeled.

## 9. Proposed Seedrift scenario experiments

These are design/research scenarios, not implemented tests.

### A. Hydrothermal fracture
A warm vent heats groundwater. Thermal expansion and pressure alter fracture aperture. Flow transports dissolved minerals. Precipitation gradually narrows one branch while dissolution opens another. Surface mineral deposits reflect the changed flow path.

### B. Rain-triggered slope failure
A prolonged storm saturates a porous slope. Pore pressure rises, effective stress falls, and a shallow failure occurs. Sediment blocks a stream, redirecting runoff and creating a new wetland.

### C. Freeze-thaw cliff
Water enters a cliff fracture. Seasonal freezing increases ice fraction and damage; thawing releases water and weakens the slope. Repeated cycles widen the fracture and eventually detach a rock mass.

### D. Seismic-fluid interaction
A seismic event increases fracture shear displacement. Aperture and connectivity change. A nearby spring changes discharge or a vent changes gas release. Only apply this causal effect where the model explicitly connects the event to the fracture network.

### E. Mineral clogging
Dissolved mineral-rich water cools or evaporates. Precipitation narrows a conduit, reduces discharge, and diverts flow to a neighboring path. The system retains the deposited mineral mass.

## 10. Implementation hierarchy

| Tier | Physical detail | Intended use |
|---|---|---|
| 0 | Static authored material and geology parameters | Entire planet baseline |
| 1 | Regional coupled scalar state: water, heat, chemistry, damage | Broad world simulation |
| 2 | Sparse fracture graph with aperture/permeability state | Caves, vents, cliffs, hydrothermal zones |
| 3 | Local contact and deformation approximation | Player-visible collapse, rockfall, interactive structures |
| 4 | Offline research/high-fidelity solver | Calibration and reference only, not runtime |

Start with one or two coupled regional feedbacks. Do not implement every equation in this document at once.

## 11. Priority and dependency recommendation

1. Define units and canonical state ownership for water, heat, pressure, mineral mass, porosity, and damage.
2. Add a shared material constitutive profile for porosity, permeability, thermal conductivity, heat capacity, cohesion, friction, and reaction class.
3. Implement a regional TH coupling first: soil/rock water content, temperature, pressure proxy, and permeability.
4. Add phase fraction and latent heat only for biomes/materials where freezing matters.
5. Add a sparse fracture graph in selected locations, not across all terrain.
6. Add one reactive mineral family and stoichiometric mass transfer.
7. Add bounded fracture aperture feedback and verify mass/energy budgets analytically or in isolated model experiments when implementation is authorized.
8. Add slope/rock failure from stress, pore pressure, and damage.
9. Only then consider more complex multi-phase flow or fully coupled local solvers.

## 12. What not to do

- Do not use pore pressure as an arbitrary danger meter; it has a defined mechanical role.
- Do not treat all rock as equally porous or permeable.
- Do not let fracture aperture change without bounds or a material/contact rule.
- Do not use the cubic law as exact for rough, contacting, branching fractures.
- Do not create or destroy mineral mass during visual precipitation/dissolution.
- Do not freeze every water pool instantly at 0 °C.
- Do not make every rainstorm trigger landslides; geometry, saturation, drainage, and strength matter.
- Do not use a global high-resolution THMC solver in the game loop.
- Do not claim any of these systems are implemented or validated.

## 13. References

1. Stefansson, Berre & Keilegavlen (2021), **A fully coupled numerical model of thermo-hydro-mechanical processes and fracture contact mechanics in porous media**: https://doi.org/10.1016/j.cma.2021.114122
2. Wiley/AGU (2021), **From Fluid Flow to Coupled Processes in Fractured Rock: Recent Advances and New Frontiers**: https://doi.org/10.1029/2021RG000744
3. (2026), **Thermodynamics-Based THMC Model for Solute Transport in Sorptive Fractured Rock**: https://doi.org/10.1029/2026GL122578
4. Iverson & Reid (1992), USGS, **Gravity-driven groundwater flow and slope failure potential: 1. Elastic effective-stress model**: https://pubs.usgs.gov/publication/70186710
5. Li & Yin (2024/2025), **State of the Art of Coupled Thermo–hydro-Mechanical–Chemical Modelling for Frozen Soils**: https://doi.org/10.1007/s11831-024-10164-w
6. **Flow in Fractured Porous Media: A Review of Conceptual Models and Discretization Approaches**: https://doi.org/10.1007/s11242-018-1171-6
7. Gao et al. (2026), **A fully coupled thermo-hydro-mechanical model for freeze-thaw damage in fractured rock**: https://doi.org/10.1016/j.ijmst.2026.06.003
8. USGS / frozen-soil THMC review, see reference 5.
9. (2022), **A new operator-splitting finite element scheme for reactive transport modeling in saturated porous media**: https://doi.org/10.1016/j.cageo.2022.105106

## 14. Change and verification record

- This document adds deeper coupled-physics research, focusing on feedback among pressure, temperature, deformation, fracture aperture, permeability, and reactive transport.
- It adds freeze-thaw damage, rain-triggered failure, matrix-fracture exchange, and sequential versus fully coupled numerical strategies.
- No gameplay code, scene, project setting, or runtime system is changed.
- No tests, parser checks, gameplay checks, benchmarks, or audits were run.
