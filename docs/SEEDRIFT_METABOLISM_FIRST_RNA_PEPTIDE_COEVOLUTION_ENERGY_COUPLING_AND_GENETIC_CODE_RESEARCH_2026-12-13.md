# Seedrift Research: Metabolism-First, RNA–Peptide Co-Evolution, Energy Coupling, and the Emergence of the Genetic Code

**Research date:** 2026-12-13  
**Status:** Literature synthesis and simulation-design proposal; not an implementation and not a solved historical reconstruction.

## Executive finding

The transition from geochemistry to life cannot be explained by the appearance of a single molecule. A viable early evolving system had to couple at least four capabilities:

1. **Energy capture:** access to environmental free-energy gradients and couple them to otherwise unfavorable chemistry.
2. **Chemical organization:** maintain a reaction network with finite feedstocks, useful products, transport, and controlled losses.
3. **Heredity:** preserve molecular or compartment-level differences across generations.
4. **Functional coupling:** connect inherited information to chemical effects that improve persistence, resource acquisition, replication, or compartment reproduction.

The order in which these capabilities appeared is unresolved. Metabolism-first, RNA-first, compartment-first, and co-evolutionary models each explain some parts and leave important gaps. The most useful working framework for Seedrift is therefore a **competition among coupled pathway hypotheses**, not a single hard-coded origin scenario.

No cited experiment demonstrates the complete emergence of an autonomous, self-maintaining, heritable, evolving cell from plausible planetary geochemistry.

---

## 1. The competing origin models

### 1.1 Metabolism-first

Metabolism-first approaches investigate whether non-enzymatic reaction networks, driven by environmental disequilibria and aided by minerals or metal ions, could produce and recycle biologically useful intermediates before accurate genetic replication existed.

Potential strengths:
- It begins with physical energy sources and geochemical feedstocks rather than assuming an informational polymer appears first.
- Mineral surfaces and metal centers can catalyze selected transformations.
- Some reaction sequences resemble portions of modern central metabolism.
- Reaction networks can create chemical organization without requiring a fully developed genetic code.

Unresolved problems:
- A set of related reactions is not automatically a closed or self-maintaining metabolic system.
- Modern pathways may be misleading guides: early chemistry need not have followed the same sequence or used the same intermediates.
- Thermodynamic favorability does not guarantee a useful rate. Kinetic barriers and side reactions can block a pathway.
- The system must couple energy release to synthesis, retain useful products, regenerate catalysts or active surfaces, and avoid exhausting its feedstocks.
- Without heredity, it is difficult to explain cumulative selection of increasingly effective network organization.

### 1.2 RNA-first

RNA-world models propose that RNA-like polymers could eventually combine sequence-based information storage with catalytic activity.

Potential strengths:
- RNA can carry sequence information.
- Some RNA molecules are catalytic.
- Template-directed copying provides a possible route to heredity and variation.
- Modern ribosomes retain a catalytic RNA core, consistent with a deep evolutionary role for RNA.

Unresolved problems:
- Plausible synthesis and activation of the required monomers.
- Polymerization under aqueous conditions without rapid hydrolysis.
- Sequence lengths and structures capable of useful catalysis.
- Template accessibility, strand separation, copying speed, processivity, and fidelity.
- Sustained copying without modern protein enzymes.
- Competition from short parasitic templates and degradation.
- Coupling molecular replication to energy capture, metabolism, and compartment reproduction.

RNA-first does not mean metabolism was absent. Any RNA population would still depend on environmental chemistry, feedstocks, energy, and product retention.

### 1.3 Compartment-first

Compartment-first models emphasize physical organization: mineral pores, vesicles, coacervates, or other microenvironments can concentrate reactants, retain products, and create local chemical conditions.

Potential strengths:
- Compartments can reduce dilution and spatially separate competing reaction networks.
- They can retain catalysts and reaction intermediates.
- They may create population-level selection if compartments grow, divide, and differ in composition.

Unresolved problems:
- A boundary must permit useful exchange while preventing excessive loss.
- Growth and division must be coupled to internal chemistry and material availability.
- Encapsulated molecules must be inherited with sufficient continuity.
- A dividing compartment is not a living system if its contents do not reproduce or maintain it.
- Compartments can trap useless or parasitic chemistry as easily as productive chemistry.

### 1.4 Co-evolution

Co-evolutionary models allow metabolic chemistry, RNA-like heredity, peptides, and compartments to improve one another over time.

A possible feedback loop is:

- Environmental chemistry supplies small molecules and energy gradients.
- Mineral or organic interfaces concentrate reactants and promote selected reactions.
- Short peptides alter reaction rates, binding, or structural stability.
- RNA-like polymers retain sequence differences and may catalyze or template reactions.
- Compartments retain combinations of molecules and create differential persistence.
- Better chemical function improves the survival or reproduction of the compartment.
- Compartment reproduction creates selection among molecular communities.

This is a useful research framework, not a confirmed historical sequence. The major challenge is demonstrating that all the links can operate together under mutually compatible conditions.

Sources: the protometabolism review distinguishes proto-metabolisms from more integrated minimal metabolisms; 2024 work reviews co-evolutionary accounts of the genetic code; 2025 experiments examine RNA–peptide coacervates. [1–3]

---

## 2. Protometabolism: reaction sequences are not yet metabolism

A reaction network should be described by its species, stoichiometry, rates, environmental conditions, and transport boundaries.

For a network with species vector n, stoichiometric matrix S, reaction-rate vector v, inflow F_in, outflow F_out, and phase-transfer term Q_phase:

```
dn/dt = S v(n, T, P, activities, catalysts)
        + F_in - F_out + Q_phase
```

This inventory equation is necessary but insufficient. A model must also account for:

- Elemental composition and charge of every species.
- Reaction free-energy changes and chemical activities.
- Activation barriers and finite reaction rates.
- Competing and degrading reactions.
- Catalyst and mineral-site availability.
- Product inhibition and precipitation.
- Spatial transport and dilution.
- Environmental energy and matter fluxes.

For a closed reaction, elemental balance requires A S = 0, where A maps each species to its elemental inventory. Charge must also balance. Open systems can change local inventories only through explicit boundary fluxes or exchanges with modeled reservoirs.

**Thermodynamics and kinetics must remain separate.** A reaction may be energetically favorable but too slow to matter. A catalyst can lower an activation barrier and change rates, but it does not change the equilibrium constant of the uncoupled reaction.

### Experimental evidence: non-enzymatic metabolic analogues

- A 2023 review summarizes experiments reconstructing subsets of central metabolic pathways without enzymes. It reports iron-rich aqueous chemistry producing several intermediates associated with the citric-acid cycle, and discusses mineral-catalyzed analogues of carbon-fixation chemistry. These are partial networks, not a complete self-sustaining metabolism. [1]
- A 2024 *Chem* study reports a hydrogen-driven, non-enzymatic Krebs-cycle analogue over nickel or ground meteorites, under relatively mild conditions, producing keto-acid-related products and amino acids. This supports a possible abiotic route to metabolic building blocks; it does not demonstrate an autonomous metabolic cycle. [4]
- A 2023 *Nature Ecology & Evolution* study reports that aqueous microdroplets promote carbon–carbon bond formation and sequences of reactions related to the reverse tricarboxylic acid cycle. The experiments include selected two- and four-reaction sequences, not the entire biological cycle. [5]
- A 2026 study reports pyruvate carboxylation with carbon dioxide in water microdroplets and formation of several reverse-TCA-related intermediates under its experimental conditions. This is a specific microenvironment result, not evidence that atmospheric droplets alone produced a complete protometabolism. [6]

The simulation must preserve the difference between:
- an isolated reaction,
- a linked reaction sequence,
- a network with recycling,
- a network with energy coupling,
- a network that maintains its own organization,
- and a heritable population of such networks.

These are different scientific milestones.

---

## 3. Energy coupling: where chemical possibility becomes sustained organization

### 3.1 Environmental disequilibria

Candidate sources of usable free energy include:
- Redox couples with spatially or temporally separated electron donors and acceptors.
- Hydrogen generated by water–rock reactions.
- Carbon dioxide and other carbon-bearing feedstocks.
- pH and ion gradients across mineral barriers or membranes.
- Thermal gradients and cyclic heating/cooling.
- Photochemical energy at exposed surfaces.
- Chemical activation stored in reactive intermediates.

An energy source is not equivalent to a usable energy-coupling mechanism. A favorable gradient can dissipate without driving synthesis. A reaction that releases free energy may be chemically disconnected from the reaction that needs it.

### 3.2 Proton and ion gradients

Modern cells use electrochemical ion gradients to couple energy transformations to cellular work. The conservation of chemiosmotic mechanisms across life motivates hypotheses that geochemical gradients may have contributed early.

Alkaline hydrothermal-vent models propose that natural pH gradients across mineral structures could have helped drive carbon assimilation and the emergence of early membrane bioenergetics. This is an influential hypothesis, but the historical role of natural vent gradients remains debated. A gradient's existence does not prove that it could power the necessary prebiotic reactions or persist across the transition to free-living cells. [7, 8]

Seedrift should represent:
- local pH, ion concentrations, temperature, and redox state;
- geometry and permeability of barriers;
- gradient generation and dissipation;
- transport of charged species;
- electrochemical work available under specified conditions;
- coupling efficiency and losses;
- the evolution of barriers and transport mechanisms.

Do not assign a generic energy value to a habitat. Energy availability depends on actual gradients, transport, reaction partners, and coupling pathways.

### 3.3 Activated chemical intermediates

A second possible route is chemical activation: energy is stored in reactive compounds and released selectively during synthesis. Work on aqueous origins of condensation polymers discusses how prebiotic nitriles and other activated precursors could help avoid the difficulty of forming polymers directly from fully hydrolyzed monomers in water. The broader problem remains how activation, selectivity, and replenishment could operate in realistic connected environments. [9]

For Seedrift, activated compounds must have:
- explicit synthesis pathways and feedstock requirements;
- finite lifetimes and degradation rates;
- defined reaction partners and product distributions;
- explicit energy provenance;
- competition with hydrolysis and side reactions.

A free energy field or unlimited ATP-like currency would hide the central problem and is not an acceptable origin-of-life model.

---

## 4. RNA–peptide co-evolution and primitive catalytic function

RNA and peptides offer complementary chemical properties.

- Nucleic-acid polymers can encode sequence information and form structured catalysts.
- Peptides provide chemically diverse side chains and can bind, stabilize, or catalyze reactions.
- Their interactions can change local concentration, conformation, stability, and reaction accessibility.

A 2025 *Nature Communications* study reports spontaneous formation of coacervates from heterogeneous mixtures of prebiotic oligonucleotides and peptides. It investigates their stability and dynamics and their effects on non-enzymatic RNA chemistry. This supports the plausibility of RNA–peptide co-localization in model compartments; it does not establish that such coacervates were present on early Earth or that they were living protocells. [2]

The co-evolution hypothesis has a serious chicken-and-egg problem:
- How do useful peptides appear before a translation system?
- How do RNA sequences gain reproducible catalytic or templating function?
- How can both polymer classes be synthesized and retained under compatible conditions?
- How does molecular association become heritable rather than transient?
- How do beneficial interactions outcompete parasites and nonproductive aggregation?

Seedrift should therefore permit non-coded peptides and RNA-like polymers to interact before any canonical genetic code exists. Their functions must arise from explicit chemistry and molecular properties, not from a hidden mapping between sequence and a predefined biological role.

---

## 5. How a genetic code might emerge

The modern genetic code connects nucleotide sequences to amino-acid sequences through a complex translation system involving tRNAs, aminoacyl-tRNA synthetases, ribosomes, messenger RNA, and energy-dependent factors.

It is not scientifically defensible to place the modern translation apparatus at the beginning of a simulated biosphere.

Possible evolutionary stages include:
1. Chemical affinity or stereochemical interactions between some RNA features and amino acids.
2. Short peptides associated with RNA structures and simple amino-acid activation or transfer chemistry.
3. Primitive adaptors that associate particular molecular patterns with particular amino acids.
4. More reliable aminoacylation and peptide synthesis.
5. Selection for improved correspondence between sequence information and peptide function.
6. Expansion and stabilization of the coding alphabet and translation machinery.

These are conceptual possibilities, not an established chronological reconstruction.

A 2024 review discusses triphasic development of the genetic code, distinguishing amino acids proposed to have been environmentally available early from others that may have entered the code through later biosynthetic innovations. This is one model for code expansion, not a settled timeline. [10]

A 2026 phylogenomic study analyzes dipeptide distributions across 1,561 proteomes and interprets the patterns as supporting an early operational RNA code and later development of the canonical code. Such deep-time reconstructions infer ancient history from modern molecular data and depend on phylogenetic and evolutionary assumptions; they are not direct observations of prebiotic chemistry. [11]

A 2026 review presents a proteome-driven view in which peptides and proteins may have actively shaped the emergence of coding rules rather than merely being passive products of a pre-existing code. This is an important co-evolutionary perspective, but it remains a historical model under investigation. [12]

### Seedrift implications

The code should not be a preloaded dictionary from codons to the standard twenty amino acids.

A future model should distinguish:
- polymer sequence and folding;
- molecular binding and catalytic activity;
- amino-acid availability and synthesis;
- adaptor-like molecule formation;
- aminoacylation-like reactions;
- peptide-bond formation;
- sequence-to-product mapping;
- translation fidelity and energy cost;
- selection on the resulting chemical function.

The modern code can be used as a comparative endpoint, not as a required starting condition.

---

## 6. A coupled-system model for Seedrift

The appropriate future abstraction is a collection of spatially connected chemical compartments and environmental reactors.

### 6.1 State ownership

Each reactor or compartment owns:
- species inventories and concentrations;
- elemental and charge inventories;
- temperature, pressure, pH, redox state, and solvent conditions;
- mineral surface states and available catalytic sites;
- energy reservoirs and boundary fluxes;
- polymer populations and sequence classes;
- compartment boundary composition, permeability, and integrity;
- reaction and transport history;
- uncertainty and evidence provenance.

### 6.2 Coupled processes

The simulation must couple:
- geochemical feedstock generation;
- transport and concentration;
- reaction networks and side reactions;
- energy capture and chemical activation;
- polymer synthesis and degradation;
- autocatalysis and template-directed copying where supported;
- peptide synthesis and RNA–peptide interactions;
- compartment growth, division, and inheritance;
- molecular and compartment-level selection.

No single scalar “life score” can substitute for these processes.

### 6.3 Multi-level population dynamics

A simplified replicator population model may be written:

```
dN_i/dt = sum_j(M_ij r_j N_j)
          - d_i N_i
          - c_i(N, substrates, energy) N_i
```

where:
- N_i is the abundance of replicator or sequence class i;
- M_ij represents copying and mutation from class j into class i;
- r_j is a context-dependent replication or production rate;
- d_i is degradation or loss;
- c_i represents resource, energy, and ecological constraints.

This equation is only a population-level approximation. Its rates must be linked to molecular copying mechanisms, substrate inventories, energy coupling, compartment conditions, and physical transport. It must not create copies without consuming the required material and energy.

Selection may operate at multiple levels:
- molecules compete within a compartment;
- molecular cooperation can benefit a compartment;
- compartments compete for environmental resources;
- compartment division determines which molecular combinations persist.

A sequence that replicates rapidly can still damage the compartment that supports it. This creates a real conflict between molecular-level and compartment-level success.

---

## 7. Numerical and computational requirements

### 7.1 Solver hierarchy

- Stiff deterministic ODE solvers for high-copy chemical networks when a continuum approximation is valid.
- Stochastic simulation algorithms or tau-leaping for low-copy reactions where discrete events and fluctuations matter.
- Conservative transport methods for diffusion, advection, and exchange between reactors.
- Explicit surface-site inventories for mineral catalysis.
- Population-level approximations only after comparing them with detailed stochastic or molecular models in overlapping validity ranges.

### 7.2 Conservation and stability

Every subsystem boundary must declare:
- elemental mass balance;
- charge balance;
- energy and free-energy accounting;
- substrate and product fluxes;
- catalyst and surface-site availability;
- compartment material balance;
- polymer copy and degradation balance.

Numerical tests should include:
- non-negative species inventories;
- stoichiometric balance;
- closed-system conservation;
- open-system flux accounting;
- timestep and solver-tolerance refinement;
- stiffness and reaction-order benchmarks;
- stochastic ensemble reproducibility;
- copy/mutation normalization;
- substrate and energy consumption per product;
- compartment inheritance and partitioning;
- parasite invasion and loss;
- sensitivity to uncertain rates and environmental conditions.

### 7.3 Adaptive fidelity

Do not represent every molecule in every planetary environment.

- Low fidelity: bulk species inventories, environmental gradients, and statistical reaction populations.
- Medium fidelity: explicit connected reaction networks and transport between reactors.
- High fidelity: selected mineral surfaces, small compartments, low-copy stochastic chemistry, and explicit polymer sequences.
- Very high fidelity: molecular-scale interactions or quantum-chemical calculations for selected reactions, used as parameter sources or research benchmarks.

Switching representations must preserve the relevant inventories, distributions, energy, uncertainty, and causal history.

---

## 8. Evidence grading and falsifiability

Each reaction or proposed transition should carry an evidence record:

| Evidence class | Meaning |
|---|---|
| Observed planetary process | Measured in a natural environment; applicability to early Earth still needs justification |
| Laboratory abiotic reaction | Demonstrated without biological machinery under stated experimental conditions |
| Linked reaction sequence | Multiple reactions shown to operate in sequence under compatible conditions |
| Model-dependent pathway | Supported by theoretical or numerical analysis, not yet experimentally established as a full pathway |
| Hypothesis | Plausible proposal with significant unresolved mechanisms |
| Unknown | Required mechanism or historical transition not currently explained |

Every experiment record should preserve:
- reactants and concentrations;
- mineral/catalyst identity and state;
- temperature, pressure, pH, salinity, solvent and atmosphere;
- energy source and boundary conditions;
- measured products, yields, selectivity and uncertainty;
- controls and competing reactions;
- reaction duration and degradation;
- replication and independent confirmation.

A proposed pathway should be rejected or downgraded if its steps require incompatible conditions without a plausible transport or environmental transition.

---

## 9. Recommended implementation sequence

This is a research-to-engineering sequence, not a claim that these systems already exist in the Rust engine.

1. Define typed chemical species, elemental composition, charge, units, and reaction records.
2. Implement stoichiometric validation and closed/open inventory accounting.
3. Add equilibrium and kinetic separation, with explicit reaction-rate laws.
4. Build a small experimental benchmark network from one published non-enzymatic reaction system.
5. Add finite environmental reservoirs, mineral sites, and spatial transport.
6. Add energy accounting and explicitly coupled reactions.
7. Compare deterministic and stochastic representations at low copy number.
8. Add generic polymer inventories and sequence-level copying only after the chemistry and energy layers are validated.
9. Add compartments, growth, division, and molecular inheritance.
10. Add competing RNA–peptide and metabolic pathway hypotheses without guaranteeing a transition to life.

The first prototype should reproduce a published experiment within its reported conditions and uncertainty. It should not attempt to simulate the origin of life in one step.

---

## 10. Conclusions

Metabolism-first research explains why energy and reaction networks matter before cells. RNA-first research explains how sequence-based heredity and catalysis might become possible. Compartment-first research explains spatial retention and multilevel selection. Co-evolutionary research explores how these functions might reinforce one another.

None currently provides a complete, experimentally verified path from geochemistry to the first living system.

For Seedrift, the correct scientific direction is a physically constrained, evidence-graded, multi-scale model in which chemical networks can emerge and disappear, energy must be captured and coupled, molecular information must acquire functional consequences, and compartments must earn their persistence through actual reproduction and inheritance. Life must remain a possible outcome of the simulated history—not a scheduled event or a predefined content category.

---

## References

1. **The protometabolic nature of prebiotic chemistry** (2023), *Chemical Society Reviews*. https://pubs.rsc.org/en/content/articlehtml/2023/cs/d3cs00594a
2. **Differential stability and dynamics of DNA-based and RNA-based coacervates affect non-enzymatic RNA chemistry** (2025), *Nature Communications*. https://doi.org/10.1038/s41467-025-64335-9
3. **Theories of the origin of the genetic code: Strong corroboration for the coevolution theory** (2024), *BioSystems*. https://doi.org/10.1016/j.biosystems.2024.105217
4. **A prebiotic Krebs cycle analog generates amino acids with H2 and NH3 over nickel** (2024), *Chem*. https://doi.org/10.1016/j.chempr.2024.02.001
5. **Aqueous microdroplets promote C–C bond formation and sequences in the reverse tricarboxylic acid cycle** (2023), *Nature Ecology & Evolution*. https://doi.org/10.1038/s41559-023-02193-8
6. **Carboxylation of pyruvate with CO2 into the reverse tricarboxylic acid cycle promoted by water microdroplets** (2026), *Colloids and Surfaces A*. https://doi.org/10.1016/j.colsurfa.2025.138671
7. **The origin of membrane bioenergetics** (2012), *Cell*. https://doi.org/10.1016/j.cell.2012.11.050
8. **Proton gradients at the origin of life** (2017), *BioEssays*. https://doi.org/10.1002/bies.201600217
9. **On the aqueous origins of the condensation polymers of life** (2024), *Nature Reviews Chemistry*. https://doi.org/10.1038/s41570-024-00648-5
10. **Triphasic Development of the Genetic Code** (2024), *Chemical Reviews*. https://doi.org/10.1021/acs.chemrev.3c00915
11. **Tracing the Origin of the Genetic Code and Thermostability to Dipeptide Sequences in Proteomes** (2026), *Journal of Molecular Biology*. https://doi.org/10.1016/j.jmb.2025.169396
12. **The proteomic origin of the genetic code** (2026), *Expert Review of Proteomics*. https://doi.org/10.1080/14789450.2026.2646677
