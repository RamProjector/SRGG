# Seedrift Active Matter, Mechanochemistry and Cellular Fluid Dynamics Research — 2026-12-01

**Scope:** Living matter as a driven, dissipative physical system; active gels; viscoelastic and poroelastic cell mechanics; mechanotransduction; collective migration; active nematics and polar order; topological defects; multiphase-field tissue models; ciliary and flagellar fluid dynamics; mechanochemical pattern formation; and energy-aware self-assembly.

**Status:** Research and architecture guidance only. This document does not claim that Seedrift currently simulates cells, tissues, active gels, cilia, or developmental morphogenesis.

## 1. Living matter is not an equilibrium material

Cells and tissues consume chemical energy and convert it into mechanical work, transport, signaling, and heat. They are active, nonequilibrium materials. Passive equilibrium assumptions—such as detailed balance and a single free-energy minimum—cannot generally describe systems that continually consume ATP or other chemical fuel.

Separate bookkeeping for stored chemical free energy, active mechanical work, reversible elastic energy, viscous/internal dissipation, transported energy and matter, and exported heat. Energy input can generate coherent motion, fluctuations, contractile stresses, flows, and instabilities; it does not guarantee efficient or directed motion.

The 2025 motile-active-matter roadmap emphasizes that persistent energy consumption changes the statistical mechanics of autonomous agents, and that interactions can be non-additive and non-reciprocal.

## 2. Active gels and cytoskeletal mechanics

The cytoskeleton can be treated at coarse scale as a network of filaments coupled to molecular motors and a viscous fluid. Motors generate internal stresses by consuming chemical energy. Filament alignment, cross-linking, turnover, and motor activity jointly determine whether the material behaves more like a fluid, elastic solid, or viscoelastic gel.

A schematic active stress is:
\[
\boldsymbol{\sigma}_{\mathrm{active}}=-\zeta\mathbf{Q}
\]
where \(\mathbf{Q}\) is an orientational order tensor and \(\zeta\) represents activity. The sign convention distinguishes contractile and extensile activity. This is a continuum abstraction, not a molecularly complete constitutive law.

In a low-Reynolds-number regime, force balance is often approximated by:
\[
\nabla\cdot\boldsymbol{\sigma}+\mathbf{f}_{\mathrm{external}}=0
\]
where total stress includes viscous, elastic, pressure, and active contributions. Inertia is often negligible at cellular scales, but this must be reconsidered for larger organisms, fast impacts, or high-speed flows.

A 2024 review of active viscoelastic cell/tissue models describes how active tension and remodeling of elastic elements extend passive constitutive models. A 2025 review of intracellular active mechanics highlights that the cytosol itself is mechanically active and spatially heterogeneous, rather than a simple passive liquid.

## 3. Viscoelasticity: memory matters

Living cells do not respond to force as ideal springs or ideal fluids. Their response depends on deformation history, frequency, and timescale. A Kelvin–Voigt model combines a spring and dashpot in parallel:
\[
\sigma=E\epsilon+\eta\dot{\epsilon}
\]
A Maxwell model combines them in series:
\[
\dot{\epsilon}=\frac{\dot{\sigma}}{E}+\frac{\sigma}{\eta}
\]
These are useful limiting models, not universal cell laws. Real cells can show power-law rheology, nonlinear stiffening/softening, active remodeling, yielding, and spatial heterogeneity.

The relaxation time \(\tau=\eta/E\) helps determine whether a structure behaves elastically or fluid-like over a chosen observation window. Do not assign one fixed cell stiffness independent of loading rate, geometry, cytoskeletal state, and environment.

## 4. Mechanotransduction: force changes biological state

Mechanotransduction converts mechanical cues into biochemical and regulatory responses. Cells sense substrate stiffness, stretch, compression, shear, confinement, membrane tension, and forces transmitted through cell-cell or cell-matrix adhesions.

A minimal feedback loop is: force deforms a cell or matrix; mechanosensors and adhesion complexes respond; signaling/regulatory state changes; cytoskeletal organization, adhesion, secretion, or gene expression changes; the changed cell generates a new mechanical field.

This feedback can stabilize shape, amplify deformation, alter migration, influence differentiation, or produce instability. The 2025 Nature Cell Biology review on measuring and manipulating forces during development describes force generation and tissue deformation as active parts of developmental organization. A 2026 mechanobiology perspective emphasizes coupling across molecular, cellular, tissue, and organ scales, including adhesion, tension, stiffness, viscoelasticity, shear, plasticity, pressure, and confinement.

For Seedrift, mechanics must be allowed to change cell behavior, and cell behavior must be allowed to change mechanics. One-way visual deformation is not mechanobiology.

## 5. Active matter: self-propelled agents and collective motion

A minimal overdamped particle model is:
\[
\dot{\mathbf{x}}_i=v_0\mathbf{p}_i+\mu\mathbf{F}_i+\sqrt{2D_t}\boldsymbol{\xi}_i
\]
where \(v_0\) is self-propulsion speed, \(\mathbf{p}_i\) orientation, \(\mu\) mobility, \(\mathbf{F}_i\) interaction force, and \(\boldsymbol{\xi}_i\) noise. Orientation can relax, diffuse, align with neighbors, or respond to chemical/mechanical cues.

This can represent coarse microbial swimming or collective motility, but does not resolve flagella, cilia, cell shape, or hydrodynamic interactions. At low Reynolds number, propulsion is governed by viscous flow and a non-reciprocal stroke cycle rather than inertial coasting.

Collective states may include disordered active gas, polar flocks, nematic alignment, vortices, rotating swarms, bands, traveling density waves, jams, arrested states, and active turbulence. The 2025 active-matter roadmap surveys agents from molecular motors and cells through insects and fish, emphasizing environmental sensing and emergent swarming. Active interactions are not always pairwise additive or reciprocal.

## 6. Polar and nematic order

Polar order distinguishes forward from backward orientation. Nematic order describes alignment of axes without distinguishing head from tail. These are different symmetries.

For orientations \(\theta_i\), a polar order parameter is:
\[
P=\left|\frac{1}{N}\sum_i e^{i\theta_i}\right|
\]
A two-dimensional nematic order parameter can be written:
\[
S=\left|\frac{1}{N}\sum_i e^{2i\theta_i}\right|
\]
These summarize alignment but discard spatial structure. Field-based order tensors are needed to identify defects and gradients.

A 2026 review of polar active-matter defects links topological defects to collective migration and tissue patterning. A 2026 comparative preprint on cellular monolayers reports common nematic signatures but also defect dynamics that differ from some idealized hydrodynamic predictions. Theoretical defect motion is not a universal biological law.

## 7. Topological defects as organization, not decoration

In a continuous orientation field, defects occur where orientation becomes undefined or the order parameter amplitude falls. Their winding number describes how orientation changes around a closed loop. Defects can organize flows and stress concentrations, influencing tissue rearrangement or shape changes.

A defect should be computed from the field, not painted as an effect. For a 2D nematic field, the director is equivalent under a rotation of pi; winding must account for this symmetry. Defect creation and annihilation should preserve topology allowed by boundaries and field singularities.

An October 2026 review on active topology and morphology emphasizes that sustained energy input can create robust topological structures and large-scale morphological transformations. A July 2026 Nature Communications study reports that internal dissipation and defect-generated stresses can contribute to spontaneous holes in cell monolayers. These are system-specific mechanisms, not proof that every defect causes a hole.

## 8. Multiphase-field models of cells and tissues

A phase-field model represents a cell boundary implicitly through a continuous field rather than explicitly tracking a deforming mesh. A multiphase-field model assigns one field per cell, allowing shape change, adhesion, overlap penalties, and neighbor rearrangement.

A generic free-energy functional may include:
\[
F=\int\left[\sum_i\left(\frac{\kappa_i}{2}|\nabla\phi_i|^2+W(\phi_i)\right)+\sum_{i<j}J_{ij}\phi_i\phi_j\right]dV
\]
where \(\phi_i\) represents cell occupancy, \(\kappa_i\) interface cost, \(W\) a double-well potential, and \(J_{ij}\) effective interaction/adhesion. Active migration, contractility, and mechanosensing add nonequilibrium terms; the system is no longer simply minimizing \(F\).

The 2026 Annual Review *Multiphase-Field Models of Tissues* discusses these methods for dense soft tissues, collective migration, heterogeneous populations, confinement, long-range force transmission, and active-matter behavior. They offer a middle ground between point agents and fully resolved deformable-cell mechanics.

## 9. Poroelasticity and extracellular fluid transport

Tissues are often biphasic: a deformable solid-like cell/ECM network coexists with interstitial fluid. Deformation changes pore pressure and fluid flow; fluid flow transports nutrients and signals and can in turn alter deformation.

A simplified Darcy relation is:
\[
\mathbf{q}=-\frac{k}{\mu}\nabla p
\]
where \(k\) is permeability, \(\mu\) fluid viscosity, and \(p\) pore pressure. The solid matrix also carries stress. A poroelastic model couples fluid mass conservation with matrix deformation.

This coupling can generate patterning mechanisms beyond classical reaction-diffusion. A mechanochemical theory of biphasic tissue demonstrates that mechanically induced cross-diffusion and extracellular advection can generate patterns even when conventional Turing conditions are not met. Pattern formation need not be caused by chemical diffusion alone.

This offers a bridge between Seedrift's existing hydrology/porous-media research and biological tissue transport. Tissue permeability, extracellular matrix, and regional soil permeability are different parameter domains and should not share uncalibrated constants.

## 10. Cilia, flagella and low-Reynolds-number fluid dynamics

Cilia and flagella generate fluid flow through coordinated periodic beating. At microscopic scales, viscous forces dominate inertia. A reciprocal back-and-forth stroke cannot generally produce net propulsion in a Newtonian fluid at zero Reynolds number; effective propulsion requires a non-reciprocal stroke cycle, elastic waveform, metachronal coordination, or interaction with boundaries.

Cilia support swimming, feeding currents, pumping, local chemical transport, and mechanosensation. The 2025 *Physical Review Fluids* review on ciliary fluid dynamics describes these functions and notes substantial dissipation within ciliary layers. Multiciliated cells coordinate arrays, making phase relationships and waveform coordination important.

A practical simulation should not instantiate thousands of explicit cilia unless close-up fidelity demands it. Use boundary forcing or an effective slip-velocity field for regional fluid coupling, with an optional detailed local model near the camera.

## 11. Morphogen transport in moving tissues

A concentration field in a moving medium is governed by reaction, diffusion, and advection:
\[
\frac{\partial c}{\partial t}+\nabla\cdot(c\mathbf{u})=\nabla\cdot(D\nabla c)+R(c,\mathbf{x},t)
\]
where \(\mathbf{u}\) is tissue/interstitial velocity, \(D\) diffusivity, and \(R\) net production, degradation, or binding. If tissue itself grows or deforms, the formulation must account for changing volume and moving boundaries.

Ignoring advection can be wrong when extracellular fluid moves. Ignoring binding and uptake can overestimate signal range. A morphogen field should include source geometry, degradation, receptor binding or uptake, and boundary conditions when these materially affect its gradient.

A 2025 review of force-driven cell competition and morphogen gradients highlights that mechanical forces can perturb and help correct patterning signals. Chemical and mechanical gradients may co-regulate fate.

## 12. Hydrostatic pressure, lumen inflation and fluid-driven shape change

Internal fluid pressure can deform cell groups and tissues. Fluid-filled lumens, osmotic gradients, active ion transport, and extracellular gel swelling can generate pressure that competes with or complements active cellular contraction.

A simplified pressure traction on a boundary is:
\[
\mathbf{t}=-p\mathbf{n}
\]
where \(p\) is pressure and \(\mathbf{n}\) the outward normal. This traction can stretch, buckle, or inflate structures depending on geometry and material properties.

Pressure-driven morphogenesis means a tissue may change shape without every cell actively pulling in the same direction. A reduced model should couple fluid volume, permeability, osmotic/active pumping, and boundary mechanics.

## 13. Self-assembly and energy-driven morphology

Self-assembly is not necessarily passive. Active systems continually consume energy to maintain structures far from equilibrium. Shape can emerge through competing surface tension, adhesion, active stress, elastic resistance, fluid pressure, and boundary constraints.

Useful dimensionless ratios compare active stress to elastic stress, viscous to elastic response times, advection to diffusion (Péclet number), inertia to viscosity (Reynolds number), active forcing to interfacial tension, and growth timescale to mechanical relaxation.

A model should identify its physical regime. Low Reynolds number does not imply negligible advection; an inertia-free flow can still transport morphogens effectively.

## 14. Energy, matter and entropy accounting

Active systems are open. Their local energy can increase because chemical fuel is consumed and work is performed, while entropy is exported to the environment. Do not force every local state toward equilibrium or conserve mechanical energy in isolation.

Maintain separate ledgers for chemical fuel consumed, active work generated, elastic energy stored/released, viscous/internal dissipation, heat transfer, fluid/solute flux, and biomass/matrix synthesis/degradation.

If molecular pathways cannot be resolved, use an explicitly defined effective fuel budget. Activity must decline when fuel or required substrate is unavailable unless stored reserves are represented.

## 15. Numerical methods and stability

Candidate methods include multiphase-field/phase-field for deformable cell boundaries; finite-volume advection-diffusion for conserved morphogen and nutrient fields; finite-element or finite-volume poroelasticity for matrix-fluid coupling; particle/agent models for sparse motile cells; immersed-boundary or lattice-Boltzmann methods for resolved fluid-structure interaction; and reduced active-nematic/polar fields for dense collectives.

Coupled models are stiff and multiscale. Use operator splitting only when coupling error is understood. Explicit diffusion schemes require timestep restrictions; advection needs a CFL condition; phase-field interface widths must be resolved by the grid. Positivity-preserving updates matter for concentrations and fuel.

Do not solve full fluid-structure interaction every gameplay frame. Use offline/low-frequency regional evolution, reduced-order fields, and high-detail local simulation only when needed.

## 16. Seedrift architecture proposal

Separate systems:
- **ActiveMatterField:** coarse velocity/orientation/order fields and activity budget.
- **CellMechanics:** viscoelastic response, adhesion, contractility, deformation.
- **Mechanotransduction:** mechanical cues mapped to regulatory-state changes.
- **MultiphaseTissue:** cell occupancy fields, neighbor interactions, rearrangements.
- **InterstitialFlow:** pressure, permeability, fluid and solute transport.
- **MorphogenTransport:** sources, uptake, degradation, advection and diffusion.
- **CiliaryFlow:** effective boundary forcing and metachronal coordination.
- **DefectTracker:** computed topological charge and defect lifecycle.
- **MorphogenesisController:** growth, shape change, branching, folding, and lumen mechanics.
- **EnergyLedger:** fuel use, active work, storage, dissipation, and heat.
- **ScaleBridge:** convert local tissue fluxes into regional ecological/atmospheric/hydrological effects.

Do not merge these directly into the existing regional ecology or atmosphere systems without explicit interface design. The current regional simulation is a coarse ecology/hydrology layer, not a cell-scale mechanics engine.

## 17. Implementation tiers

**Tier 0 — physical descriptors:** store activity, stiffness/viscoelastic response class, adhesion, permeability, and fuel budget as organism traits. No cell fields.

**Tier 1 — active agents:** coarse self-propelled agents with persistence, sensing, and pair/group interactions.

**Tier 2 — collective order:** local polar/nematic fields, flocking/vortices, and computed defects.

**Tier 3 — mechanochemical coupling:** mechanical stress modifies signal production, uptake, differentiation, and motility; biological activity modifies stress.

**Tier 4 — deformable cell groups:** multiphase-field or reduced vertex/agent mechanics with adhesion and rearrangement.

**Tier 5 — fluid-coupled tissues:** poroelastic matrix, pressure, interstitial transport, and ciliary/flagellar flow forcing.

**Tier 6 — energy-driven morphogenesis:** growth, folding, branching, lumen formation, self-assembly, and evolutionary adaptation of mechanical traits.

These are optional research tiers, not a claim of implementation or a required universal progression.

## 18. Validation scenarios

If implementation is later authorized:
- compare passive viscoelastic response with analytic Kelvin–Voigt/Maxwell cases;
- verify active work is bounded by modeled fuel supply;
- test polar/nematic order parameters against aligned/random configurations;
- create and annihilate defects while checking winding and boundary conditions;
- verify multiphase cell fields preserve bounded occupancy and avoid uncontrolled overlap;
- test poroelastic pressure relaxation and Darcy flow against analytic cases;
- compare advection-diffusion against manufactured solutions;
- verify ciliary forcing produces net flow only with a non-reciprocal effective stroke;
- test morphogen gradients with and without uptake, advection, and moving boundaries;
- test pressure-driven deformation and mechanical equilibrium;
- compare coupled mechanochemical patterns against uncoupled reaction-diffusion baselines;
- measure numerical mass, fuel, and energy-ledger residuals;
- test timestep convergence and resolution dependence;
- ensure regional simulation cost remains bounded under large populations.

## 19. Research findings and limits

Living systems are active, driven materials; equilibrium-only models omit essential energy input and dissipation. Cell mechanics are viscoelastic, spatially heterogeneous, and history-dependent. Mechanical cues can change biochemical state, while cell activity changes the mechanical environment. Collective motion has distinct polar and nematic symmetries. Topological defects can organize stress and flow, but their dynamics are model- and tissue-dependent. Multiphase-field models bridge individual cell shape and tissue-scale mechanics. Extracellular fluid flow can transport signals and create patterning mechanisms beyond classical Turing instability. Cilia and flagella are fluid actuators as well as sensory structures. Pressure and fluid transport can drive morphogenesis alongside cellular contractility.

The strongest design implication for Seedrift is to treat living structures as coupled active material, chemical transport, and regulatory systems—not as static meshes with decorative procedural patterns.

## 20. Source notes

- Gompper et al. (2025), *The 2025 motile active matter roadmap*, Journal of Physics: Condensed Matter — active agents, nonequilibrium physics, collective behavior, and motility.
- *Active viscoelastic models for cell and tissue mechanics* (2024), PMC — active stresses and viscoelastic descriptions of living matter.
- Eskandari et al. (2025), *Active intracellular mechanics - a key to cellular function and organization*, Journal of Cell Science — active cytosol, cytoskeletal forces, transport, and intracellular organization.
- Zhou et al. (2025), *Viscoelastic mechanics of living cells*, Physics of Life Reviews — time- and length-dependent viscoelastic response.
- Villeneuve, McCreery & Wickström (2025), *Measuring and manipulating mechanical forces during development*, Nature Cell Biology — forces and tissue deformation during development.
- Kasuba et al. (2026), *Advancing mechanobiology from single molecules to complex cellular systems*, Nature Nanotechnology — mechanical cues across scales and cellular systems.
- Monfared, Ardaševa & Doostmohammadi (2026), *Multiphase-Field Models of Tissues*, Annual Review of Condensed Matter Physics — phase-field modeling of dense tissue, active matter, migration, and force transmission.
- Angheluta et al. (2026), *Full-Integer Topological Defects in Polar Active Matter: From Collective Migration to Tissue Patterning*, Annual Review of Condensed Matter Physics — polar active-matter defects and collective patterning.
- Pinto, Rozman & Yeomans (2026), *Multi-phase field model reveals internal dissipation is crucial for spontaneous hole formation in cell monolayers*, Nature Communications — internal dissipation and defect-associated tissue-scale hole formation.
- *Active topology and morphology emerging in living systems* (2026), Applied Physics Reviews — nonequilibrium topology, defects, and morphology.
- Omori & Ishikawa (2025), *Ciliary fluid dynamics of swimming, feeding, pumping, and sensing*, Physical Review Fluids — ciliary flow and biological functions.
- *Theory of mechanochemical patterning in biphasic biological tissues* (2019), PNAS — poroelasticity, fluid advection, and non-Turing patterning mechanisms.
- *Mechanical force-driven cell competition ensures robust morphogen gradient formation* (2025), Seminars in Cell & Developmental Biology — mechanical effects on morphogen gradients.
- *Pattern Formation in Cell Cultures* (2026), review indexed in PubMed — biochemical gradients, reaction-diffusion, mechanochemical feedback, and self-organization.

## 21. Integration with prior Seedrift research

This document connects evolutionary-individuality and morphogenesis work to active material physics. It also connects to Seedrift studies of fluid mechanics, porous media, atmospheric transport, energy budgets, phase transitions, numerical stability, and multirate simulation. The intended hierarchy is molecular/active forces → cell mechanics and transport → tissue-scale pattern and movement → organism-level traits → regional ecological fluxes. Each boundary requires explicit aggregation and conservation rules. Existing regional systems should not be assumed to resolve smaller scales directly.
