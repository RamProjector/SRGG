# Cellular Mechanochemistry, Cytoskeletal Force Transmission, Adhesion and Matrix Coupling

**Date:** 2026-12-02  
**Project:** Seedrift (Godot 4.3)  
**Scope:** Scientific research synthesis and architecture recommendations only  
**Implementation status:** No cell mechanics, adhesion, cytoskeletal, tissue mechanics, or mechanochemical runtime system is implemented or claimed by this document.

## Executive synthesis

Cells are active mechanical systems. Actin filaments, microtubules, intermediate filaments, myosin and other motors, adhesion complexes, membranes, and extracellular matrices form a multiscale force-transmission network. Cells generate forces, sense resistance, remodel their attachments, and change internal biochemical state in response. Their surroundings in turn change as cells deposit, degrade, align, compact, or contract extracellular material.

The important concept is **mechanochemical feedback**: mechanical loading changes molecular binding, conformation, localization, and signaling; biochemical regulation changes motor activity, polymer assembly, adhesion, and matrix remodeling; those changes alter the forces and material environment experienced next.

Several distinctions are essential:
- Cytoskeletal filaments have different mechanical and dynamical roles; actin, microtubules, and intermediate filaments are not interchangeable.
- Adhesion is not a binary attached/detached flag. Bonds bind and unbind, load is shared among molecular links, and adhesion complexes assemble and turn over.
- Extracellular matrix (ECM) is not simply a static elastic scaffold. It can be viscoelastic, poroelastic, anisotropic, remodelable, and chemically active.
- Stiffness alone does not describe a material. Stress relaxation, creep, hysteresis, permeability, fiber alignment, nonlinear strain stiffening, and failure may matter as much or more.
- Cells do not passively read stiffness. They apply forces and infer mechanical properties through time-dependent feedback.
- Nuclear deformation and force-sensitive signaling can alter gene expression, but a mechanical cue does not deterministically dictate cell fate.

**Seedrift conclusion:** A future model should treat cells or multicellular organisms as bounded active agents coupled to deformable, remodelable substrates. Use coarse descriptors for most ecology; resolve force-bearing links, adhesion turnover, and active material remodeling only when local behavior requires them. The model must account for energy expenditure, force balance, material conservation, and uncertainty.

## 1. Cytoskeleton as a composite active material

The cytoskeleton is a dynamic network of protein polymers and associated proteins. Its components have distinct roles.

### Actin filaments

Actin filaments are polar, semi-flexible polymers. They assemble and disassemble through nucleotide-dependent dynamics and are organized into networks and bundles. Myosin motors interact with actin to generate contractile or transport forces. Actin networks support:
- cell cortex and shape;
- protrusion and crawling;
- contractile rings and cytokinesis;
- adhesion force transmission;
- intracellular transport and local remodeling.

Actin networks can exhibit nonlinear elasticity, strain stiffening, active contraction, fluidization, and network rearrangement. Their response depends on filament length, branching, cross-linking, filament turnover, motor density, and loading rate.

### Microtubules

Microtubules are comparatively stiff, hollow polymers assembled from tubulin. They resist compression, organize intracellular transport through motor proteins, and contribute to polarity, mitosis, cilia, and flagella. Their dynamic instability—stochastic switching between growth and shrinkage—allows rapid reorganization. They can buckle under compression, bear load, and interact with actin and intermediate filaments.

### Intermediate filaments

Intermediate filaments are generally more extensible and mechanically resilient than actin or microtubules. Their composition varies by cell type. They contribute to tensile integrity, distribute stress, connect to junctions and the nucleus, and can dissipate mechanical energy. They are not simply passive cables: assembly, cross-linking, and post-translational modification tune their mechanics.

### Cross-linkers and motors

Cross-linking proteins connect filaments into networks and bundles. Motor proteins generate active stresses by converting chemical energy—often ATP hydrolysis—into movement and force. The same filament network can therefore be a passive elastic structure, a viscoelastic material, or an active contractile system depending on its composition and state.

**Modeling rule:** Keep passive stiffness, viscous dissipation, active motor stress, filament turnover, and failure/reassembly as separate mechanisms. A single “cytoskeleton strength” scalar loses the distinction between a rigid but brittle network, a compliant dissipative network, and an actively contractile one.

## 2. Active stress and force generation

Cells generate force through molecular motors, polymerization, osmotic pressure, and interactions with external structures. For a continuum approximation, force balance at low Reynolds number is often quasi-static:

\[
\nabla\cdot\boldsymbol{\sigma}+\mathbf{f}_{ext}=0,
\]

where \(\boldsymbol{\sigma}\) is the total stress tensor and \(\mathbf{f}_{ext}\) is external force density. In active matter descriptions, stress may be decomposed into passive and active components:

\[
\boldsymbol{\sigma}=\boldsymbol{\sigma}_{passive}
+\boldsymbol{\sigma}_{active}
+\boldsymbol{\sigma}_{viscous}.
\]

A simple active-gel approximation may write an isotropic contractile contribution as:

\[
\boldsymbol{\sigma}_{active}=-\zeta\,\Delta\mu\,\mathbf{I},
\]

where \(\zeta\) is an activity coefficient and \(\Delta\mu\) represents a chemical driving potential such as ATP hydrolysis. This is a coarse constitutive form, not a universal cell law. Real active stress is anisotropic, spatially heterogeneous, and coupled to motor kinetics and filament organization.

At cellular scales in aqueous environments, inertia is often negligible compared with viscous and elastic forces. This means movement is strongly constrained by drag, adhesion, and the surrounding material. A cell cannot simply “coast” after applying a force as a macroscopic vehicle can.

## 3. Molecular force transmission through adhesion complexes

Many animal cells connect actin cytoskeleton to ECM through integrin-based adhesions. Integrins bind extracellular ligands and connect intracellularly to adaptor and signaling proteins, including talin, vinculin, kindlin, paxillin, focal adhesion kinase (FAK), and others. The precise composition and dynamics depend on cell type and context.

A simplified force path is:

1. ECM ligand or neighboring cell presents an attachment site.
2. A transmembrane adhesion receptor binds the external ligand.
3. Intracellular adaptors couple the receptor to cytoskeletal filaments.
4. Actomyosin contraction loads the linkage.
5. Force-sensitive molecular conformations and binding interactions change.
6. Signaling pathways modify adhesion growth, cytoskeletal organization, gene regulation, or migration.
7. Adhesion assembly and disassembly redistribute load.

Talin is a key force-bearing adaptor in many integrin adhesions. Under load, its structure can extend and expose binding sites that recruit proteins such as vinculin. This creates force-dependent reinforcement, but not an unlimited strengthening process. Loading rate, force direction, molecular unfolding/refolding, ligand density, and turnover all matter.

### Molecular clutch

The molecular-clutch concept describes how transient bonds couple a moving actin network to an external substrate. If coupling is too weak, actin slips past adhesions and little traction is transmitted. If coupling is stronger, traction can rise; excessive or persistent coupling can slow protrusion or impede detachment. Optimal migration depends on cell type and substrate properties, not one universal adhesion strength.

A minimal stochastic bond model may use force-dependent dissociation. A Bell-like relation is:

\[
k_{off}(F)=k_{off}^{0}
\exp\left(\frac{F x_b}{k_BT}\right),
\]

where \(x_b\) is an effective distance to the transition state. This is a simplified slip-bond model. Some molecular bonds show catch-bond behavior over a force range, where moderate load can prolong bond lifetime; those require a different rate law and cannot be represented by the same monotonic expression.

Adhesion complexes also show collective behavior: many bonds share load, adapt to force, and exchange components. A single-bond law does not directly predict whole-cell traction without a network model.

## 4. Cell–cell adhesion and tissue force transmission

Cell–cell junctions connect neighboring cells mechanically and chemically. Cadherins form calcium-dependent adhesion systems that link to actin through catenins and associated proteins. Desmosomes connect intermediate filaments and provide tensile integrity in many tissues. Tight junctions regulate paracellular permeability while also participating in mechanical organization.

Tissues are therefore networks of cells linked by junctions and embedded in ECM. Force can propagate across many cells, but it is filtered by:
- junction density and turnover;
- cell shape and polarity;
- cortical tension;
- tissue geometry;
- ECM attachment and boundary conditions;
- fluid pressure and friction;
- active remodeling and cell rearrangement.

Collective migration and morphogenesis can involve leader/follower organization, coordinated polarity, intercellular tension, neighbor exchange, and tissue-scale flows. These patterns are not reducible to every cell independently following the same vector.

**Seedrift implication:** For multicellular or colonial organisms, model junctional coupling and collective deformation as separate from individual locomotion. A group that is merely spatially clustered is not necessarily a mechanically integrated tissue.

## 5. Extracellular matrix: composition, architecture and mechanics

ECM is a composite extracellular material containing proteins, glycoproteins, proteoglycans, polysaccharides, and associated molecules. Depending on organism and tissue, major structural elements can include collagen-like fibers, elastin-like components, fibronectin-like adhesive glycoproteins, laminins, and hydrated proteoglycan networks.

ECM mechanics depend on:
- fiber concentration, diameter, length, and cross-linking;
- alignment and anisotropy;
- hydration and fixed charge;
- pore size and permeability;
- enzymatic cross-linking and degradation;
- prestress and deposition history;
- strain rate and loading duration;
- cell-mediated compaction and remodeling.

The matrix also provides biochemical binding sites and stores or presents signaling molecules. Mechanical and chemical functions are intertwined, but they should remain distinguishable in the model.

### Stiffness is not enough

Elastic modulus measures resistance to deformation under a specified loading mode and scale. It does not describe time dependence or failure. ECM may:
- **creep:** deform progressively under sustained stress;
- **stress-relax:** lose stress over time under fixed deformation;
- **hysterese:** dissipate energy differently during loading and unloading;
- **strain-stiffen:** become harder to deform as fibers align and recruit;
- **yield or fail:** undergo irreversible damage or fracture;
- **remodel:** change composition and architecture through cells.

The 2025 review by Courbot and Elosegui-Artola emphasizes that ECM viscoelasticity regulates collective cell dynamics and that purely elastic descriptions are incomplete. The 2026 review of cytoskeletal and ECM network models discusses how network architecture can produce nonlinear elasticity, rigidity transitions, and force transmission.

## 6. Viscoelasticity, poroelasticity and time-scale dependence

A Kelvin–Voigt material combines elastic and viscous stress:

\[
\sigma=E\epsilon+\eta\dot{\epsilon},
\]

where \(E\) is elastic modulus, \(\eta\) viscosity, and \(\epsilon\) strain. It captures creep under a constant stress but not all stress-relaxation behaviors.

A Maxwell model combines a spring and dashpot in series:

\[
\dot{\epsilon}=\frac{\dot{\sigma}}{E}+\frac{\sigma}{\eta}.
\]

It captures stress relaxation but has limitations for long-term elastic response. Standard-linear-solid and generalized Maxwell models combine multiple relaxation times. These are useful coarse constitutive families; parameter choice must be fitted to the relevant material and loading regime.

Hydrated ECM is also often poroelastic: deformation drives interstitial fluid flow through a porous solid network. A characteristic poroelastic relaxation time scales approximately as:

\[
\tau_p\sim\frac{L^2}{D_p},
\]

where \(L\) is a characteristic length and \(D_p\) an effective poroelastic diffusivity. Larger regions may relax much more slowly than small ones. Thus the same matrix can appear stiff or soft depending on the rate and scale of measurement.

### Biological consequence

Cells probe materials over finite times. If a matrix relaxes stress rapidly, a cell may experience declining resistance despite continued deformation. If it is elastic or slowly relaxing, tension can persist and support different adhesion maturation or migration behavior. Poroelastic fluid movement can also alter local pressure, solute transport, and cell–matrix friction.

**Seedrift rule:** Material response must depend on both deformation magnitude and timescale. Avoid treating “soft/hard” as the full environmental mechanical state.

## 7. Cell-generated matrix remodeling

Cells remodel ECM through secretion, assembly, cross-linking, contraction, proteolysis, and uptake. Matrix metalloproteinases and other enzymes can cleave components; lysyl oxidase-family enzymes can cross-link some structural proteins; cells can align and compact fibers through traction. Remodeling changes both mechanics and chemical accessibility.

Feedback can become self-reinforcing:
- cells sense a resistant matrix;
- signaling changes contractility and matrix production;
- cells deposit or cross-link additional material;
- local stiffness, anisotropy, and ligand presentation change;
- new matrix mechanics alter cell behavior again.

This feedback can support normal development and repair, but chronic remodeling may produce fibrosis-like states or pathological stiffening. A 2026 review of ECM regulation of YAP/TAZ describes reciprocal matrix–integrin–cytoskeleton–nuclear signaling and pathological feedback loops. This is a context-dependent pathway, not a universal “stiff matrix switches on growth” rule.

Matrix degradation can also be constructive: it opens migration paths, releases bound signals, and enables tissue reorganization. Excessive degradation weakens structural support and can increase leakage or collapse.

## 8. Nuclear mechanics and force-sensitive gene regulation

The nucleus is mechanically coupled to the cytoskeleton through the LINC complex and associated structures. Cytoskeletal forces can deform the nuclear envelope, alter nuclear shape, influence nuclear pore transport, and change chromatin organization. Mechanosensitive transcriptional regulators such as YAP/TAZ and MRTF-family proteins respond to a network of biochemical and mechanical cues.

The causal chain is not a simple wire. Integrin adhesions, actomyosin tension, microtubules, intermediate filaments, nuclear lamina, nuclear pores, and signaling pathways can act in parallel or interact. The magnitude and direction of response depend on cell type, geometry, substrate mechanics, and biochemical state.

A 2026 review on structural biophysics of cytoskeletal force transduction describes force-sensitive protein interactions and network behavior across molecular to cellular scales. A recent review on extracellular biophysical cues and nuclear mechanosensing describes the integration of integrin adhesions, cytoskeletal tension, membrane channels, organelles, and nuclear responses.

**Seedrift implication:** A future developmental model may use mechanical history as one input to gene-regulatory state, but it should not deterministically map stiffness to phenotype. Nutrient status, lineage, signaling, damage, and developmental competence remain necessary context.

## 9. Mechanochemical feedback and cell migration

Cell crawling typically involves coordinated protrusion, adhesion, traction, and rear release:
1. actin polymerization and membrane dynamics generate protrusions;
2. new adhesions couple the protrusion to the substrate;
3. actomyosin generates traction and moves the cell body;
4. rear adhesions release and cytoskeletal structures reorganize.

The details vary widely. Amoeboid migration may use less stable integrin adhesion and more cortical contractility; mesenchymal migration often relies on stronger matrix attachment and proteolytic remodeling; cells can switch modes in response to confinement and matrix architecture.

Migration depends on:
- substrate stiffness and viscoelasticity;
- pore size and fiber alignment;
- adhesion ligand density;
- cell contractility and polarity;
- confinement and hydraulic resistance;
- chemical gradients and receptor state;
- energy and ATP availability.

There is no universal rule that cells move faster on stiffer substrates. The relationship can be biphasic, monotonic, or absent depending on cell type and assay.

## 10. Active matter, collective flows and tissue self-organization

A population of force-generating cells can behave as an active material. Local polarity, contractility, adhesion, and density can produce collective flows, vortices, streams, clusters, or jamming/unjamming transitions. These are emergent network-level outcomes, not necessarily centrally coordinated behavior.

Active nematic descriptions can capture aligned force-generating units and topological defects, but they are specialized continuum models and should not be used as a generic cell simulator. Discrete cell-based, vertex, cellular Potts, and off-lattice models answer different questions:
- vertex models emphasize cell shape and junctional tension in confluent tissues;
- cellular Potts models emphasize energy-based cell rearrangement and adhesion;
- off-lattice agent models emphasize individual cell positions, polarity, and force interactions;
- continuum active-gel models emphasize collective stress and flow.

Model choice should follow the phenomenon, not fashion.

## 11. Tissue growth, folding, branching and mechanical instability

Tissue morphogenesis involves growth, differential expansion, active contraction, adhesion, fluid transport, and boundary constraints. Mechanical instabilities can generate folds, buckles, branches, and patterns when growth or stress is heterogeneous.

A simple thin-sheet buckling intuition compares bending resistance and in-plane compression. A dimensionless control parameter can be constructed from compressive stress, length scale, bending rigidity, and geometry; the threshold depends strongly on boundary conditions and material law. Real tissues are active, growing, anisotropic, and remodeled, so classical elastic buckling is a starting point rather than a complete explanation.

Branching morphogenesis can combine biochemical patterning with mechanical constraints and ECM remodeling. Tissue folding is not simply “high pressure causes wrinkles”; growth gradients, stiffness gradients, active contractility, fluid pressure, and attachment topology matter.

## 12. Wound repair and mechanical memory

Wound repair commonly involves clot or barrier formation, immune-cell recruitment, cell migration, proliferation, matrix deposition, contraction, and remodeling. Mechanical forces contribute to wound closure, but closure is not equivalent to restoration of original architecture or function.

Cells can retain a history-dependent response to prior mechanical environments. This may arise through persistent cytoskeletal organization, adhesion signaling, chromatin state, or matrix remodeling. Such “mechanical memory” is not a single storage mechanism and can decay or be overwritten.

For Seedrift, repair should be staged:
- acute barrier stabilization;
- inflammatory/cleanup response;
- migration and provisional matrix formation;
- tissue replacement and contraction;
- long-term remodeling and functional recovery.

Each stage has material and energy costs, and may leave scars or altered mechanical properties.

## 13. Coupling to fluids, pressure and transport

ECM and tissues are hydrated porous materials. Mechanical loading can drive interstitial flow; flow can transport nutrients, waste, signaling molecules, and cells. Fluid shear and pressure can activate mechanosensors. Conversely, cellular contraction and matrix remodeling alter permeability and fluid pathways.

This creates feedback:
- matrix compaction reduces pore space and can lower permeability;
- lower permeability slows fluid drainage and changes pressure relaxation;
- fluid pressure changes effective stress carried by the solid matrix;
- altered stress changes cell adhesion, contraction, and remodeling.

A simplified Darcy relation is:

\[
\mathbf{q}=-\frac{k}{\mu}\nabla p,
\]

where \(\mathbf{q}\) is volumetric flux per area, \(k\) permeability, \(\mu\) fluid viscosity, and \(p\) pressure. This is a porous-medium approximation; living tissues can require poroelastic and active transport models.

## 14. Organelle mechanics and intracellular force paths

Mechanical force is not confined to the cell surface. The nucleus, endoplasmic reticulum, Golgi, mitochondria, and endolysosomal system interact with cytoskeletal structures and may change morphology under load. These organelles can participate in mechanotransduction, membrane trafficking, calcium handling, energy supply, and stress responses.

A 2026 review on organelles as mechanotransducers surveys force sensing and adaptation by organelles, cytoskeletal contacts, ER–mitochondria interactions, and methods such as tension probes and optical manipulation. These findings expand the mechanobiology picture but do not imply that every organelle acts as a universal force sensor.

For simulation, organelle-scale detail is a specialized cellular-fidelity layer. Most ecology can represent its aggregate consequences through energy, stress, repair, and transport costs.

## 15. Quantitative building blocks and cautions

Useful physical quantities include:
- stress (Pa), strain (dimensionless), strain rate (s⁻¹);
- elastic modulus (Pa), viscosity (Pa·s), bending rigidity (energy);
- adhesion force and bond lifetime;
- active motor stress and ATP consumption;
- matrix permeability (m²) and fluid viscosity (Pa·s);
- cell speed, traction, and energy per distance;
- remodeling and degradation rates.

Do not compare values across different geometries or measurement modes without normalization. A stiffness measured by indentation is not automatically equivalent to shear modulus from rheology. Cell-scale effective properties can differ from bulk material properties.

### Minimal constitutive architecture

A useful coarse substrate state could include:
- elastic resistance by direction;
- relaxation-time class;
- viscosity/dissipation;
- porosity/permeability;
- fiber alignment;
- adhesion ligand density;
- damage and yield threshold;
- active remodeling rate.

A cell state could include:
- contractile activity;
- protrusive polarity;
- adhesion density/turnover;
- cytoskeletal integrity;
- mechanical adaptation state;
- available energy;
- damage and repair burden.

The interaction update should enforce force balance, bounded displacement, finite energy expenditure, and material mass balance.

## 16. Proposed Seedrift architecture (research only)

### A. Material mechanics profile
- material_id and composition class;
- elastic response by loading direction;
- viscoelastic relaxation class;
- porosity and permeability;
- fiber alignment and anisotropy;
- adhesion ligand / binding-site density;
- strain-stiffening and yield/failure limits;
- damage, degradation, and repair rates;
- moisture/temperature dependencies;
- evidence tier and parameter provenance.

### B. Active cell mechanics profile
- cell morphology and size class;
- actin-like polymerization capacity;
- contractile motor activity;
- cytoskeletal tensile/compressive resilience;
- protrusion and polarity state;
- adhesion receptor and linker classes;
- energy available for force generation;
- mechanosensory thresholds and adaptation;
- mechanical damage and repair budget.

### C. Adhesion link record
- cell and substrate endpoints;
- bond/cluster type;
- ligand density and affinity class;
- force load and orientation;
- on/off rates or coarse lifetime;
- slip/catch behavior class;
- adhesion maturation and turnover;
- signaling output;
- uncertainty and provenance.

### D. Matrix remodeling ledger
- deposited mass by component;
- cross-linking and alignment;
- proteolysis/degradation;
- compaction and displaced volume;
- released or bound signaling molecules;
- energy and precursor costs;
- resulting mechanical-property deltas.

### E. Tissue integration record
- cell–cell junction density and strength class;
- collective polarity and contractility;
- tissue boundary constraints;
- fluid permeability and pressure;
- damage/wound state;
- remodeling epoch and mechanical history.

These are proposed contracts, not existing Seedrift schemas.

## 17. Fidelity and performance strategy

- **Near / observed:** resolve a small set of active cell or tissue interactions, local force transmission, adhesion turnover, and substrate deformation. Use bounded local neighborhoods and stable integration.
- **Mid-range:** use coarse contractility, adhesion, substrate compliance, and remodeling summaries.
- **Far-range:** update material deposition/degradation, tissue integrity, and population-level movement costs without molecular bonds.
- **Dormant:** retain bounded mechanical state and accumulated remodeling; do not simulate filament dynamics, individual adhesions, or continuous stress fields.

Use multirate updates. Fast motor/adhesion events should not force the entire planet ecology to run at subsecond cadence. Accumulate bounded mechanical work and remodeling over regional fixed steps. Use deterministic seeds for stochastic adhesion turnover and preserve material/energy ledgers.

## 18. Validation concepts for a future implementation

No validation was run for this research document. If implementation is later requested, suitable isolated tests would include:
- force balance and bounded displacement under static loading;
- viscoelastic stress relaxation and creep against analytical test cases;
- energy cost proportional to active work and motor activity;
- adhesion turnover response to load, including slip/catch distinctions;
- matrix mass conservation during deposition, compaction, and degradation;
- permeability/pressure response to porosity changes;
- stable cell migration under different adhesion and substrate regimes;
- deterministic results for fixed seeds and fixed time steps;
- graceful fallback from local detailed mechanics to aggregate distant state.

A passing unit model would not prove biological fidelity; parameters and constitutive assumptions would still require evidence and calibration.

## 19. Failure modes and safeguards

Avoid:
- representing all cytoskeletal components as one stiffness value;
- treating all adhesion bonds as identical slip bonds;
- assuming stronger adhesion always increases migration;
- treating ECM as purely elastic or isotropic;
- assuming matrix stiffness alone determines cell fate;
- making every cell follow the same mechanosensing pathway;
- allowing active force generation without energy consumption;
- treating cell clusters as mechanically integrated tissues without junctions;
- assuming wound closure equals full regeneration;
- confusing a mechanical correlation with causal gene regulation;
- simulating detailed cell mechanics at global ecological scale;
- changing material properties without conserving deposited/degraded mass and accounting for fluid displacement.

Require:
- explicit scale and loading regime;
- distinct stress, strain, stiffness, viscosity, and relaxation;
- finite active work and energy supply;
- adhesion kinetics and force sharing;
- matrix architecture and remodeling;
- cell–cell versus cell–matrix links;
- material and fluid conservation;
- uncertainty and evidence provenance;
- clear distinction between measured biology and game abstraction.

## 20. Research conclusions and priority

1. **Highest priority:** model cell–environment interaction as active force transmission through dynamic adhesion, not simple collision or static attachment.
2. **Material realism:** represent ECM/substrate viscoelasticity, porosity, anisotropy, and remodeling in addition to stiffness.
3. **Mechanochemical feedback:** connect force to signaling and gene regulation only through explicit, context-dependent pathways.
4. **Energy realism:** contractility, adhesion maintenance, matrix synthesis, and repair consume finite energy and precursors.
5. **Collective behavior:** multicellular integration requires junctions and force-sharing, not merely proximity.
6. **Performance:** use coarse material/organism descriptors at distance and detailed local mechanics only when required.

The next frontier is **developmental morphogenesis and tissue-scale pattern formation under growth, stress, fluid flow, and chemical reaction–diffusion**. This will connect cell mechanics to larger organism architecture while retaining explicit conservation, material properties, and evidence boundaries.

## 21. Selected research sources

- Alushin, G. M., Connolly, S. M. & Njoku, B. C. (2026). “Structural Biophysics of Cytoskeletal Force Transduction.” *Annual Review of Cell and Developmental Biology* 42:31–58. https://doi.org/10.1146/annurev-cellbio-101223-022717
- Courbot, O. & Elosegui-Artola, A. (2025). “The role of extracellular matrix viscoelasticity in development and disease.” *npj Biological Physics and Mechanics* 2:10. https://doi.org/10.1038/s44341-025-00014-6
- Das, M. et al. (2026). “Network models of cytoskeletal and extracellular matrix mechanics.” *npj Biological Physics and Mechanics* 3:16. https://www.nature.com/articles/s44341-026-00045-7
- Katoh, K. (2026). “Mechanostimulation-Induced Cell Adhesion and Interaction with the Extracellular Matrix.” *Biomolecules* 16(1):60. https://doi.org/10.3390/biom16010060
- Sutanto, H. & Rachma, B. (2026). “Extracellular matrix regulation of YAP and TAZ signaling: mechanobiology and therapeutic opportunities.” *npj Biological Physics and Mechanics* 3:21. https://doi.org/10.1038/s44341-026-00056-4
- “Extracellular biophysical cues regulate cellular mechanotransduction through nuclear mechanosensing” (2026). *Experimental & Molecular Medicine*. https://doi.org/10.1038/s12276-026-01893-y
- “The role of organelles as mechanotransducers” (2026). *FEBS Journal*. https://doi.org/10.1111/febs.70739
- “Cell mechanosensing at focal adhesions: Emerging insights from phase separation” (2026). *BBA - Molecular Cell Research* 1873(7):120180. https://doi.org/10.1016/j.bbamcr.2026.120180
- Eslami, H. & Darvishi, A. (2025). “Extracellular Matrix Viscoelasticity: A Dynamic Regulator of Cellular Behavior.” *Annals of Biomedical Engineering* 53:2029–2046. https://doi.org/10.1007/s10439-025-03767-2

---
**Status:** Research only. No cell mechanics, adhesion, cytoskeletal, ECM remodeling, tissue mechanics, gameplay code, tests, audits, runtime validation, pull request creation, merge, or main-branch modification is included or claimed.
