# Membrane Biophysics, Electrochemical Gradients and Bioelectric Signaling

**Date:** 2026-12-02  
**Project:** Seedrift (Godot 4.3)  
**Scope:** Research synthesis and architecture recommendations only  
**Implementation status:** No membrane, ion-channel, bioelectric, or proton-motive-force runtime system is implemented or claimed by this document.

## Executive synthesis

A biological membrane is simultaneously a selective barrier, a mechanical material, an electrical capacitor, a chemical interface, and a platform for molecular organization. Its properties emerge from lipid composition, proteins, sterols, surface charge, curvature, cytoskeletal attachments, and the ionic and chemical environments on both sides.

The most useful unifying concept is the **electrochemical gradient**. Ion concentrations differ across membranes, and charged particles respond to both concentration differences and electrical potential. Cells spend energy to maintain these gradients; channels and transporters allow controlled flux; and the resulting currents can drive metabolism, volume regulation, sensory transduction, motility, and signaling.

The proton-motive force (PMF) is especially important in bioenergetics. It combines a membrane-voltage component and a proton chemical-gradient component. ATP synthase is a major consumer, but not the only one: transport, ion homeostasis, redox balancing, and other processes also draw on the gradient. A change in membrane potential is therefore not a direct measurement of ATP output.

Mechanosensitive channels provide a bridge from mechanics to chemistry. Membrane tension, curvature, lipid composition, cytoskeletal tethers, and associated proteins influence channel gating. This enables cells to sense stretch, pressure, shear, osmotic swelling, and tissue stiffness. In bacteria, large- and small-conductance channels can act as emergency release valves during hypo-osmotic shock. In plants and animals, mechanosensitive families contribute to touch, proprioception, volume regulation, and development.

Bioelectricity also operates beyond neurons. Membrane potentials, ion fluxes, extracellular fields, and intercellular coupling can influence cell migration, wound responses, tissue organization, and developmental patterning. However, non-neural bioelectric signaling is heterogeneous and its causal roles vary by system. It must not be reduced to a universal electrical control language or equated with cognition.

**Seedrift conclusion:** Model the membrane as a bounded interface with a small number of explicit state variables and fluxes. Link mechanical stress, osmotic balance, ion gradients, membrane potential, metabolism, and sensory response through typed causal pathways. Use aggregate electrochemical state for most organisms; reserve detailed channel kinetics for a few nearby or player-relevant cases.

## 1. Membrane structure as a physical interface

Most cell membranes are lipid bilayers with hydrophilic head groups facing aqueous environments and hydrophobic tails forming an interior barrier. The bilayer is not a static sheet. Lipids diffuse laterally, rotate, flex, cluster, change packing, and reorganize under temperature, pressure, composition, curvature, and protein interactions.

Key properties include:
- **Selective permeability:** ions and polar molecules generally require channels, carriers, or transporters; small nonpolar molecules can cross more readily, depending on membrane composition.
- **Lateral mobility:** many lipids and proteins diffuse within the membrane plane, but diffusion can be constrained by cytoskeletal fences, domains, crowding, or binding.
- **Asymmetry:** the two leaflets can differ in lipid composition and charge. This influences curvature, protein recruitment, surface electrostatics, and signaling.
- **Elasticity:** bending, stretching, area expansion, and shear have energetic costs.
- **Curvature:** local curvature influences protein insertion, vesicle formation, fission, fusion, and mechanosensitive gating.
- **Permeability and defect formation:** packing defects, oxidation, pores, and phase transitions can change leakage and barrier function.

A useful coarse membrane state is not a single “integrity” score. At minimum, separate barrier permeability, tension, curvature/packing state, composition class, and protein-mediated transport capacity.

## 2. Lipid composition, phase behavior and thermal adaptation

Lipid tails, head groups, saturation, chain length, sterols, and other membrane components influence packing and phase behavior. Bilayers can occupy fluid-like, gel-like, and more complex ordered states. Temperature and pressure can shift transitions; composition changes the transition temperature and the width or topology of phase regions.

General trends are conditional rather than universal:
- Longer saturated tails often pack more tightly and increase ordering.
- Cis-unsaturated tails tend to disrupt packing and increase fluidity at a given temperature.
- Sterols can order fluid membranes while disrupting tightly packed gel phases, buffering some physical properties across conditions.
- Head-group charge and hydration alter interfacial interactions.
- Lipid mixtures can phase-separate laterally, creating domains with different compositions and protein environments.

A 2026 review frames phospholipid phase behavior through temperature–pressure diagrams and modular lipid architecture, showing why membrane adaptation cannot be represented by a single universal fluidity response. Research on membrane phase separation also connects lateral lipid domains with protein/nucleic-acid condensates and cellular organization.

### Adaptive consequences

Organisms can alter lipid composition over time to preserve membrane function across temperature or pressure regimes. This is a form of homeoviscous adaptation, but the optimum is not “maximum fluidity.” Excessive fluidity can increase permeability, disrupt protein organization, or reduce mechanical stability; excessive order can impede transport, protein conformational change, and membrane remodeling.

**Seedrift implication:** A species membrane phenotype could describe lipid-chain class, unsaturation, sterol-like fraction, and permeability/elasticity tendencies. Temperature adaptation should involve resource and biosynthetic costs, not instantaneous magical resistance. The effects should feed into transport, leakage, channel sensitivity, and mechanical resilience.

## 3. Electrochemical potential and ion gradients

For an ion of charge number (z), the electrochemical potential can be written:

\[
\tilde{\mu} = \mu^\circ + RT\ln a + zF\psi,
\]

where (a) is activity, (\psi) is electric potential, (R) is the gas constant, (T) is absolute temperature, and (F) is Faraday's constant.

The electrochemical difference across a membrane combines the concentration/activity gradient and electrical potential difference. For a single ion at equilibrium, the Nernst potential is:

\[
E_{ion} = \frac{RT}{zF}\ln\left(\frac{a_{out}}{a_{in}}\right).
\]

The sign convention depends on the defined inside/outside orientation; the expression above assumes the potential difference is inside relative to outside and the usual electrochemical equilibrium condition.

For a membrane permeable to multiple ions, the Goldman–Hodgkin–Katz voltage equation provides a simplified steady-state estimate under assumptions such as constant-field behavior and independent ion permeabilities. It is not a universal exact law for all membranes, especially when channels are voltage-dependent, transport is active, or local gradients are strongly nonuniform.

The membrane potential is an emergent consequence of:
- ionic concentration gradients;
- relative membrane permeabilities;
- active pumps and exchangers;
- membrane capacitance;
- cell geometry and surface-to-volume ratio;
- transient channel opening and local ionic microdomains.

A membrane potential is not itself an energy source independent of the gradients and pumps that establish it. It is one component of stored electrochemical free energy.

## 4. Membrane capacitance and electrical dynamics

A lipid bilayer separates conductive aqueous solutions and behaves approximately as a capacitor. The charge stored on the membrane is related to voltage by:

\[
Q = C_m V_m,
\]

where (C_m) is membrane capacitance and (V_m) is transmembrane potential. Ion channels provide conductances that change over time, while pumps and transporters contribute active currents.

A simplified membrane current balance is:

\[
C_m\frac{dV_m}{dt} =
-\sum_i I_i + I_{active} + I_{external},
\]

with sign convention and current definitions chosen consistently. Each ionic current can be approximated in a simple conductance model as:

\[
I_i = g_i(V_m-E_i),
\]

where (g_i) is conductance and (E_i) the ion's reversal potential. Real channels have voltage-, ligand-, mechanical-, and time-dependent gating, and ionic concentration changes can feed back on reversal potentials.

This provides the physical foundation for action potentials, graded potentials, slow bioelectric waves, and local membrane responses. Not all cells generate action potentials; many use graded voltage changes or local ionic signals.

## 5. Ion channels, carriers, pumps and exchangers

These protein classes must be kept distinct:

- **Ion channels** provide selective pathways down electrochemical gradients. Their gating can depend on voltage, ligands, temperature, mechanical force, or other signals.
- **Carriers/transporters** bind substrates and undergo conformational cycles. They may mediate facilitated diffusion or active/secondary active transport.
- **Primary active pumps** directly couple transport to energy sources such as ATP hydrolysis, light, or redox reactions.
- **Exchangers** couple movement of one species to another, often using an existing gradient.
- **Symporters and antiporters** move substrates in the same or opposite directions, respectively.

Channels are not pumps. Opening a channel usually dissipates an existing gradient; it does not create that gradient. Pumps and coupled transporters consume free energy to establish or maintain gradients.

### Selectivity and reversal

Ion selectivity depends on pore geometry, charge distribution, hydration-shell energetics, coordination sites, and conformational dynamics. A channel's permeability is not simply a static hole diameter. Different ions may pass at different rates even when their bare radii are similar, because dehydration and coordination costs matter.

### Regulation

Channel activity can be controlled by voltage, ligand binding, phosphorylation, membrane lipids, cytoskeletal coupling, temperature, pH, and mechanical forces. The same channel family can be tuned by cellular context, so channel sensitivity should not be treated as an invariant species constant.

## 6. Proton-motive force and chemiosmotic energy conversion

The proton-motive force is an electrochemical potential difference for protons across a membrane. It has two components:
- an electrical component, membrane potential difference (\Delta\psi);
- a chemical component, pH difference (\Delta pH).

A common magnitude convention is:

\[
\Delta p = \Delta\psi - \frac{2.303RT}{F}\Delta pH,
\]

though sign depends on which side is designated positive and on the definition of (\Delta pH). The important point is that voltage and proton concentration difference both contribute to the available electrochemical driving force.

Respiratory and photosynthetic electron-transfer chains can pump protons across membranes. ATP synthase allows protons (or, in some systems, other coupling ions such as sodium) to return through a rotary molecular machine. Ion flow drives rotation of membrane components and conformational changes in catalytic subunits, producing ATP from ADP and phosphate.

### PMF is a shared resource

The PMF is consumed by more than ATP synthase. It can support:
- ATP production;
- nutrient uptake and metabolite export;
- flagellar or other rotary motors;
- ion homeostasis and pH regulation;
- protein translocation and membrane maintenance;
- redox and transport coupling.

A 2026 review of mitochondrial proton-motive force emphasizes that the theoretical ATP yield is not realized in vivo because the gradient is shared among multiple consumers and coupling is incomplete. Therefore, a membrane-potential change cannot be interpreted as a direct change in ATP synthesis. A separate 2025 analysis emphasizes that both electrical and chemical components matter, and that proton motive force should not be collapsed into voltage alone.

**Seedrift implication:** Track a coarse PMF reserve or electrochemical driving potential with explicit source and sink fluxes. ATP synthesis, transport, motility, and homeostasis should compete for the same resource. Do not count the same proton flux twice, and do not equate membrane voltage with total energy.

## 7. Osmosis, cell volume and membrane tension

Water movement is driven by water chemical potential, which depends on solute concentration, pressure, and other interactions. A simplified osmotic-pressure estimate for dilute ideal solutions is:

\[
\Pi \approx RT\,\Delta C,
\]

where (\Delta C) is the effective difference in osmotically active solute concentration. Real cells require activity corrections, permeant solutes, nonideal solutions, and mechanical constraints.

When external osmolarity changes:
- water enters or leaves;
- cell volume changes;
- membrane tension and curvature can change;
- cytoskeletal and wall stresses change;
- mechanosensitive channels may open;
- ion and osmolyte fluxes can restore or further destabilize volume.

Bacteria can experience rapid swelling after transfer to a low-osmolarity environment. Large-conductance mechanosensitive channels can release cytoplasmic solutes quickly, reducing the risk of lysis. This is an emergency response with a cost: valuable osmolytes and metabolites are lost.

Volume regulation is a coupled mechanical-electrical-chemical problem, not a single hydration meter. A 2026 review on mechano-electrical coupling specifically links osmotic/hydrostatic pressure, myosin contraction, membrane tension, ion fluxes, cytoskeletal dynamics, and membrane potential.

## 8. Mechanosensitive channels: force-to-ion transduction

Mechanosensitive channels convert mechanical stress into changes in ion conductance. Important families include:
- bacterial MscL and MscS-like channels;
- eukaryotic PIEZO channels;
- TRP-family channels with mechanical or thermal sensitivity in particular contexts;
- K2P channels responsive to membrane tension and lipid environment;
- plant OSCA/TMEM63 channels involved in osmotic and mechanical sensing.

### Force-from-lipid and force-through-tether

Two broad mechanistic routes are useful:
1. **Force-from-lipid:** membrane tension or changes in the bilayer lateral-pressure profile alter the energetic balance between closed and open channel conformations.
2. **Force-through-tether:** extracellular matrix, cytoskeleton, or accessory proteins transmit force to the channel or alter its local mechanical environment.

These are not mutually exclusive. PIEZO channel sensitivity can be altered by interacting proteins that reshape local membrane stiffness/curvature, provide mechanical tethers, or change channel gating energetics. Lipids such as cholesterol, phospholipids, sphingolipids, and fatty acids can tune channel sensitivity by changing bilayer tension, curvature, stiffness, and protein–lipid interactions.

### Bacterial emergency valves

MscS-like channels protect cells from hypo-osmotic shock by opening under increased membrane tension and allowing osmolytes to leave. Recent structural work shows diverse gating mechanisms among MscS-like proteins; one should not assume every family member uses exactly the same lipid-coupled mechanism.

### Seedrift application

Mechanosensation should be driven by physical state:
- external pressure and osmolarity;
- membrane tension and curvature;
- cell-wall stiffness or extracellular support;
- lipid composition;
- channel abundance and gating threshold;
- ion gradient and available electrochemical driving force.

A pressure-adapted microorganism may differ from a touch-sensitive multicellular cell. The same “mechanosense” ability should not be applied identically across species.

## 9. Membrane mechanics and curvature

A simple continuum model for bending energy is the Helfrich form:

\[
E_{bend}=\int_A \left[
\frac{\kappa}{2}(2H-C_0)^2+\bar{\kappa}K
\right]dA,
\]

where (\kappa) is bending rigidity, (H) is mean curvature, (C_0) is spontaneous curvature, (K) is Gaussian curvature, and (\bar{\kappa}) is Gaussian bending modulus. This model is useful for vesicles and membrane shape changes but omits many protein, active, and compositional effects.

Membrane tension resists area expansion. Curvature and local lipid composition influence budding, tubulation, fusion, fission, and protein insertion. Membrane proteins can generate curvature, sense curvature, or stabilize curved regions. Cytoskeletal forces and membrane reservoirs can buffer tension.

Membrane deformation can therefore influence:
- vesicle and organelle formation;
- secretion and uptake;
- cell migration;
- mechanosensitive gating;
- organelle contact and intracellular transport;
- cell shape and division.

For Seedrift, this suggests a future link between cellular material traits, environmental pressure, tissue mechanics, and cell migration. Full membrane-shape simulation is unnecessary for most ecological-scale agents.

## 10. Membrane domains and phase separation

Membranes can contain lateral domains with different lipid and protein compositions. These domains are dynamic, composition-dependent, and often small or transient. They can influence receptor clustering, signaling, protein sorting, curvature, and membrane trafficking.

The “raft” concept should not be treated as a set of permanent rigid platforms. Domain size, lifetime, composition, and function depend on the system and measurement scale. Phase separation can also occur at membrane interfaces and interact with liquid-like protein or nucleic-acid condensates in the cytoplasm.

A 2026 Nature Reviews article surveys the interplay between membrane lipid domains and biomolecular condensates. This supports a view of cell organization as coupled two-dimensional membrane interfaces and three-dimensional intracellular phases, not isolated compartments.

**Seedrift implication:** If subcellular organization becomes relevant, use dynamic domain occupancy or protein-cluster descriptors, not permanent fixed rafts. This is a high-fidelity research feature, not a prerequisite for ordinary cell metabolism.

## 11. Bioelectricity beyond neurons

Bioelectricity includes membrane potentials, ionic currents, endogenous electric fields, surface charge, and electrical coupling between cells. Neurons are only one specialized use.

Potential non-neural roles include:
- cell migration and electrotaxis;
- wound responses and tissue repair;
- developmental patterning and morphogenesis;
- epithelial coordination;
- cell proliferation and differentiation;
- ion-dependent regulation of gene expression and metabolism.

A 2025 Annual Review of Cell and Developmental Biology describes bioelectric contributions to morphogenesis and the ways cells generate, perceive, and translate bioelectrical inputs. A 2026 review surveys channels, transporters, pumps, ionic gradients, endogenous fields, and intercellular coupling across physiological contexts. A 2026 study in *Xenopus tropicalis* reports germ-layer-specific interactions of channels and transporters controlling membrane potential and left–right patterning.

### Evidence boundary

Bioelectric phenomena are well established. The causal importance of a specific voltage pattern in a particular developmental or repair process must still be demonstrated. A correlation between membrane voltage and cell fate does not alone establish that voltage is the instructive signal; ion-specific effects, pH, calcium signaling, metabolism, and transporter activity can be intertwined.

Bioelectricity is not a substitute for chemical signaling, gene regulation, mechanics, or neural signaling. It is another coupled layer.

## 12. Calcium, pH and ionic signaling

Calcium is a powerful intracellular signal because cells maintain large differences between cytosolic free calcium and extracellular or intracellular-store concentrations. Channel opening, store release, pumps, and exchangers generate transient calcium signals. Their timing, amplitude, frequency, and spatial localization can encode different responses.

Calcium signals can regulate:
- secretion and contraction;
- motility and cytoskeletal remodeling;
- gene expression;
- metabolic enzyme activity;
- stress responses and cell death.

The same calcium rise can be beneficial or damaging depending on location, duration, and amplitude. Calcium is not simply a generic activation meter.

Proton and pH gradients also regulate transport, enzyme activity, organelle function, and membrane potential. Organelles can maintain distinct pH and voltage states. A 2026 review of stem-cell fate highlights the coupling of plasma-membrane and organelle potentials, lysosomal pH, mitochondrial membrane potential, and ER–mitochondrial calcium handling. These relationships are complex and cell-context dependent.

**Seedrift implication:** A coarse ionic signaling layer should preserve ion identity and signal timing. Do not collapse calcium, protons, sodium, potassium, and chloride into one generic “charge” pool.

## 13. Bioelectric fields and collective cell behavior

Cells can generate local extracellular electric fields through polarized transport and tissue geometry. Neighboring cells may detect or respond to these fields, but field strength, conductivity, geometry, and tissue organization matter. A tissue-scale signal is not guaranteed by a single cell's membrane potential.

Relevant physical controls include:
- source and sink distribution of ionic currents;
- extracellular conductivity and geometry;
- epithelial barrier integrity;
- cell orientation and polarity;
- gap-junction or other intercellular coupling;
- receptor/channel sensitivity;
- noise and competing chemical/mechanical cues.

Electrotaxis is a directional migration response to an electric field. It should be modeled as a biased response under conditions where the cell has the relevant transduction machinery, not as direct remote control.

## 14. Coupled membrane–mechanics–metabolism feedbacks

Membrane state and metabolism influence one another:
- lipid synthesis and remodeling consume carbon, energy, and reducing power;
- ATP-dependent pumps maintain gradients;
- gradients power transport and motility;
- mechanical stress changes channel opening and ion flux;
- ionic signals regulate metabolism, cytoskeleton, and gene expression;
- temperature changes membrane phase behavior and reaction kinetics;
- oxidative stress modifies lipids and proteins, changing permeability and channel behavior;
- membrane damage increases leakage, forcing costly repair and ion pumping.

This creates feedback loops and possible nonlinear thresholds. A cell under heat stress may first alter membrane composition, then experience changed permeability and channel behavior, then spend more ATP on ion homeostasis. If repair and pumping costs exceed energy supply, ionic gradients collapse and viability falls.

A coherent model must track both the energy cost of maintaining gradients and the physiological benefit of using them.

## 15. Quantitative building blocks

These equations are candidate foundations, not a requirement to solve detailed electrophysiology for every organism.

### Nernst equilibrium

\[
E_i = \frac{RT}{z_iF}\ln\frac{a_{out}}{a_{in}}.
\]

Use for the equilibrium potential of one ion under a consistent sign convention.

### Electrochemical work

For moving one mole of ion across a membrane:

\[
\Delta G = RT\ln\frac{a_2}{a_1}+zF\Delta\psi.
\]

The sign determines whether transport is energetically favorable in the chosen direction.

### Membrane capacitance

\[
Q=C_mV_m.
\]

### Conductance-based current

\[
I_i=g_i(V_m-E_i).
\]

### Osmotic pressure (ideal dilute approximation)

\[
\Pi\approx RT\Delta C.
\]

### Membrane bending

Use the Helfrich energy expression in Section 9 for continuum membrane shape models.

### Proton-motive force

Represent electrical and chemical contributions separately; avoid assuming a universal sign convention or treating (\Delta\psi) alone as the complete PMF.

## 16. Proposed Seedrift state and data contracts (research only)

A future implementation should separate physical membrane state from organism-level consequences.

### Membrane material profile
- lipid composition class;
- unsaturation/chain-length descriptor;
- sterol-like fraction, if biologically relevant;
- permeability by solute class;
- bending/tension response class;
- temperature and pressure operating range;
- repair and remodeling costs;
- evidence/provenance and uncertainty.

### Ion-gradient ledger
- ion species (at least H+, Na+, K+, Ca2+, Cl− where relevant);
- inside/outside concentration or activity bins;
- membrane potential;
- membrane capacitance or coarse electrical response parameter;
- channel conductance and gating state;
- pump/exchanger flux;
- active-energy cost;
- storage epoch and bounded integration interval.

### Proton-motive-force ledger
- electrical component;
- chemical pH component;
- proton-pumping sources;
- ATP synthase sink;
- transport/motility/homeostasis sinks;
- leak and uncoupling flux;
- coupling efficiency range;
- proton or alternative coupling-ion identity.

### Mechanosensory descriptor
- mechanical stimulus type;
- membrane tension/strain proxy;
- force-from-lipid or force-through-tether mechanism class;
- channel family/functional analogue;
- threshold, adaptation, inactivation and recovery;
- ion selectivity;
- downstream response and energetic cost.

### Bioelectric tissue signal
- source cells and spatial extent;
- extracellular conductivity class;
- ionic current or field proxy;
- receiving cell sensitivity;
- propagation/coupling mechanism;
- response delay and adaptation;
- competing chemical/mechanical cues;
- uncertainty and causal-evidence tier.

These are proposed contracts, not existing Seedrift schemas.

## 17. Simulation fidelity and performance

A detailed membrane solver for every dormant organism would be wasteful and unnecessary.

- **Near / observed:** simulate only relevant channels, mechanical stimuli, or ionic signals; use bounded local updates and precomputed response curves.
- **Mid-range:** use organism-level membrane phenotype and aggregate PMF/ion-homeostasis reserves.
- **Far-range:** advance species-level energy and stress outcomes with coarse membrane resilience and transport costs.
- **Dormant:** retain bounded energy/ion-balance summaries; do not simulate individual channel gating or electrical waves.

Use adaptive time steps for fast electrical events and slower metabolic/repair processes. Do not use one global timestep for millisecond channel gating and multi-hour membrane remodeling. Precompute species response curves where possible, and preserve conservation of ions, charge, and energy within the chosen abstraction.

## 18. Failure modes and safeguards

Avoid:
- treating membrane potential as a direct ATP meter;
- treating channels as pumps;
- treating all ion flux as beneficial;
- collapsing all ions into a generic charge variable;
- assuming all cells have neuronal action potentials;
- modeling membrane domains as permanent rigid rafts;
- assuming maximum membrane fluidity is always optimal;
- treating mechanosensitivity as a fixed species-wide threshold independent of lipid/protein context;
- assuming bioelectric fields provide long-range coordination without a physical source, conducting path, and receiver;
- interpreting every voltage–fate correlation as causal instruction;
- allowing a membrane gradient to create energy without a pump or coupled energy source;
- counting proton flux twice in ATP and transport ledgers.

Require:
- explicit inside/outside orientation and sign conventions;
- separate concentration and voltage contributions;
- ion identity and stoichiometry;
- energy costs for active pumps and repair;
- bounded permeability and channel selectivity;
- mechanical and osmotic coupling;
- defined spatial/temporal scale;
- evidence tier and uncertainty;
- stable fallback to coarse organism physiology.

## 19. Research conclusions and priorities

1. **Highest priority:** treat membranes as coupled barriers, capacitors, and mechanical interfaces.
2. **Bioenergetics:** represent PMF as a shared electrochemical resource consumed by ATP synthesis, transport, and homeostasis.
3. **Mechanosensation:** connect membrane tension and lipid/protein context to selective ion flux, especially for osmotic stress and environmental sensing.
4. **Physiological integration:** couple membrane potential, calcium/pH dynamics, volume regulation, and metabolic state without collapsing distinct ions.
5. **Collective biology:** treat non-neural bioelectric signaling as a potentially important, context-dependent layer for migration, repair, and morphogenesis.
6. **Performance:** use aggregate descriptors for distant organisms; detailed channel and field dynamics only when a local question requires them.

The next research frontier is **cellular mechanochemistry and membrane–cytoskeleton–extracellular matrix coupling**: how cells convert force into biochemical remodeling, how adhesion complexes transmit load, how tissues store and release mechanical energy, and how active cellular forces reshape habitats and multicellular structures.

## 20. Selected research sources

- Nunes, C. O. & Barriga, E. H. (2025). “Bioelectricity in Morphogenesis.” *Annual Review of Cell and Developmental Biology* 41:187–208. https://doi.org/10.1146/annurev-cellbio-101323-032747
- Desoyer et al. (2026). “Bioelectric signalling: mechanisms, biological functions, diseases, diagnosis and therapy.” *Signal Transduction and Targeted Therapy*. https://doi.org/10.1038/s41392-026-03124-2
- “Bioelectric regulation of stem cell fate: From the plasma membrane to organelles” (2026). *Current Opinion in Cell Biology*. https://doi.org/10.1016/j.ceb.2026.102687
- “Beyond ATP Synthesis: The Proton Motive Force as a Shared Energetic Resource in Mammalian Mitochondria” (2026). Review of PMF allocation and multiple gradient consumers. https://pubmed.ncbi.nlm.nih.gov/42992959/
- Gnaiger, E. (2025). “Protonmotive force - from motive protons to membrane potential.” *Bioenergetics Communications*. https://doi.org/10.26124/bec.2025-0007
- Wu et al. (2026). “Mechano-electrical coupling in cell volume regulation: physical mechanisms, physiological functions, and challenges.” *npj Biological Physics and Mechanics*. https://doi.org/10.1038/s43441-026-00052-8
- Hiotis, G. et al. (2026). “The diverse gating mechanisms of bacterial MscS-like ion channels.” *Biochemical Society Transactions* 54:1279–1288. https://doi.org/10.1042/BST20261105
- Bavi et al. (2026). “Interacting partners regulate PIEZO channel force sensing.” *npj Biological Physics and Mechanics* 3:14. https://doi.org/10.1038/s44341-026-00047-5
- Cai, Y., Bauer, C. & Shi, J. (2026). “Lipid Regulation of Mechanosensitive Ion Channels.” *International Journal of Molecular Sciences* 27(4):1984. https://doi.org/10.3390/ijms27041984
- Tamai, N., Goto, M. & Matsuki, H. (2026). “Thermotropic and barotropic phase behavior of phospholipid bilayers.” *BBA - Biomembranes*. https://doi.org/10.1016/j.bbamem.2026.184540
- Mangiarotti, A. & Dimova, R. (2026). “Phase separation across membranes and condensates in cell organization and function.” *Nature Reviews Molecular Cell Biology* 27:564–580. https://doi.org/10.1038/s41580-026-00961-5
- Tyan et al. (2026). “Germ layer-specific interaction of ion channels and transporters controls membrane potential and left-right patterning in Xenopus tropicalis.” *Communications Biology*. https://www.nature.com/articles/s42003-026-10039-9

---
**Status:** Research synthesis only. No membrane solver, ion-channel system, bioelectric runtime, PMF engine, gameplay code, tests, audits, runtime validation, pull request creation, merge, or main-branch modification is included or claimed.
