# Seedrift research: evolutionary development, major transitions in individuality, and ecosystem engineering across deep time

**Date:** 2026-12-02  
**Scope:** Complete cross-scale research synthesis linking developmental mechanisms, the origin and integration of new biological individuals, endosymbiosis, multicellularity, macroevolutionary radiations, and organism-driven planetary change.  
**Repository target:** `feature/biome-ground-cover-instancing`  
**Status:** Research and architecture proposal only. No gameplay implementation, tests, parser checks, audits, or runtime validation are claimed.

---

## 1. Executive synthesis

Evolution does not simply accumulate increasingly complicated organisms. It changes the organization of heredity, development, cooperation, ecological interaction, and the physical environments in which selection operates. Several important transitions involved formerly semi-autonomous entities becoming parts of a new reproducing whole: replicating molecules within protocellular systems; bacterial and archaeal partners within eukaryotic cells; cells within multicellular bodies; and, in some lineages, organisms within eusocial colonies. These transitions are not equivalent, inevitable, or uniformly progressive. They share a recurring problem: how can a collective reproduce with enough fidelity that selection can act on the collective while variation and conflict among its components do not dissolve it?

Development supplies one family of solutions. Gene-regulatory networks, cell adhesion, signaling, extracellular matrices, polarity, morphogenetic mechanics, programmed cell death, reproductive bottlenecks, and division of labor coordinate component cells. Developmental systems also constrain and enable future evolution: modularity can permit one structure to change without destabilizing all others; gene duplication can provide material for divergence; co-option can recruit an existing pathway into a new context; heterochrony changes the timing of developmental events; plasticity can expose phenotypes to selection; and canalization can stabilize useful developmental outcomes. None is a universal recipe for novelty. Network architecture, pleiotropy, ecology, population size, mutation supply, and historical contingency determine what changes are accessible.

Endosymbiosis demonstrates that major evolutionary novelty can arise by integration rather than by gradual enlargement of one lineage's internal toolkit. Mitochondria and plastids are descendants of bacterial endosymbionts whose genomes were reduced and whose functions became interdependent with host cells. Protein import, gene transfer, coordinated replication, metabolic exchange, and host control are key aspects of organelle integration. Yet contemporary endosymbioses range from facultative partnerships to obligate associations; not every intracellular symbiont is an organelle, and organellogenesis should not be modeled as a simple one-step event.

Multicellularity evolved repeatedly in distinct lineages. The initial formation of cell groups is not the same as the emergence of a new evolutionary individual. A stable multicellular individual needs reliable group reproduction, sufficient cooperation, coordinated development, and mechanisms that reduce destructive within-group conflict. Clonal development can reduce genetic conflict among cells, but mutation, cell-lineage selection, resource competition, and developmental errors remain. Somatic policing, apoptosis, immune surveillance, tissue architecture, stem-cell regulation, and organism-level life cycles are among the ways complex multicellular lineages constrain cell-level selection. Cancer is one important manifestation of the continuing tension between cell-level and organism-level fitness, but it should not be reduced to a simplistic evolutionary “return to unicellularity.”

Ecosystem engineering extends the story beyond organisms. Plants, microbes, animals, reefs, microbial mats, forests, soils, and burrowing communities alter substrate, water flow, sediment, atmospheric chemistry, nutrient availability, and habitat structure. Those environmental modifications can create new niches, change selection pressures, and feed back into diversification. The Cambrian record illustrates the importance of interactions: movement, burrowing, predation, defensive structures, reefs, and increasingly structured communities changed the ecological opportunities and constraints faced by animals. The colonization of land by plants altered weathering, soil development, carbon storage, hydrology, and terrestrial habitats. Reef-building organisms can create long-lived three-dimensional habitat and carbonate frameworks, but whether a reef persists depends on the balance between construction and erosion under changing environmental conditions.

For Seedrift, the central design implication is to represent evolution as a coupled hierarchy of **heritable developmental programs, organismal life cycles, interaction networks, and ecosystem engineering**, not as a linear upgrade ladder or a single “complexity” statistic. The simulation should distinguish a cell aggregate from a reproducing multicellular individual; a symbiont from an integrated organelle; a developmental capacity from an expressed trait; and an ecosystem engineer from an organism that merely occupies a habitat. These distinctions are necessary for causal coherence and prevent overclaiming.

## 2. Scope, terminology, and evidence discipline

### 2.1 Evolutionary transitions in individuality

A transition in individuality occurs when entities that previously reproduced or evolved relatively independently become integrated into a higher-level entity that itself exhibits Darwinian properties. The most useful questions are not simply “did cooperation occur?” but:

- What are the component entities and what can each reproduce independently?
- What reproduces at the collective level?
- How faithfully are collective traits transmitted between generations?
- How much heritable variation exists among collectives?
- How strong is selection among collectives relative to selection among components?
- What mechanisms align the fitness interests of components?
- What ecological conditions make integration beneficial or stable?
- Can the collective persist if a component loses autonomy, or does the system remain dependent on an external partner?

The classic framework separates the formation of a cooperative group from its transformation into a new evolutionary individual. Cooperation, communication, division of labor, mutual dependence, and low within-group conflict recur in successful transitions, but their relative importance varies. Ecological scaffolding can stabilize an association before the group has become a fully integrated reproducing unit. A collective can therefore be ecologically cohesive without being a new Darwinian individual.

### 2.2 Developmental evolution

Evolutionary developmental biology (evo-devo) investigates how changes in developmental systems generate phenotypic evolution. It does not claim that development replaces natural selection. Development determines how genetic and environmental variation is translated into phenotypes; selection, drift, mutation, recombination, demography, and ecological context determine which variants persist and spread.

Developmental novelty may arise through:
- changes in gene expression timing, location, amplitude, or cell-specific context;
- changes in regulatory interactions among transcription factors and regulatory RNAs;
- duplication and divergence of genes or regulatory elements;
- co-option of an existing pathway into a new tissue, stage, or function;
- changes in cell-cell adhesion, signaling, extracellular matrix, or mechanical coupling;
- changes in developmental rate, sequence, thresholds, or environmental sensitivity;
- altered life-cycle transitions and allocation among growth, maintenance, and reproduction.

These mechanisms are related but not interchangeable. A new regulatory enhancer is not the same as a new cell type; a new cell type is not automatically a new organ; and a new morphology is not automatically an adaptation.

### 2.3 Evidence levels

This synthesis distinguishes four levels:
1. **Established comparative evidence:** directly observed across living organisms, fossils, genomes, or experimental systems.
2. **Strong mechanistic inference:** supported by convergent molecular, developmental, phylogenetic, or ecological evidence, but with unresolved historical details.
3. **Active scientific debate:** plausible competing explanations remain, or the evidence does not yet discriminate among them.
4. **Seedrift proposal:** a simulation abstraction inspired by evidence, not a claim that a real organism or planetary process has been reproduced.

The origin of life, the exact sequence of early eukaryogenesis, the precise causes of major radiations, and many deep-time environmental feedbacks remain uncertain. Avoid presenting one proposed pathway as settled history.

## 3. Developmental architecture: how genotype becomes organized form

### 3.1 Gene-regulatory networks as dynamic systems

A gene-regulatory network (GRN) can be represented as a directed, weighted graph. Nodes represent genes, transcription factors, regulatory RNAs, signaling components, or regulatory elements; edges represent activation, repression, or context-dependent modulation. The network does not directly encode a finished body plan. It produces spatially and temporally varying expression states that interact with cell identity, tissue mechanics, metabolism, and environmental inputs.

A simple regulatory state model is:

\[
\frac{dx_i}{dt}=f_i(\mathbf{x},\mathbf{s},\mathbf{e})-\lambda_i x_i
\]

where:
- \(x_i\) is the expression or activity of component \(i\);
- \(\mathbf{x}\) is the vector of regulatory states;
- \(\mathbf{s}\) represents signals from neighboring cells or tissues;
- \(\mathbf{e}\) represents environmental and physiological inputs;
- \(f_i\) is the regulatory production function;
- \(\lambda_i\) is degradation or relaxation.

This is a conceptual dynamical model, not a universal gene-expression law. Real regulation includes stochastic transcription, chromatin state, molecular binding kinetics, feedback, nonlinearity, spatial diffusion, and cell-cycle effects. For simulation, the equation is useful because it makes clear that developmental identity is a state trajectory, not a static label.

Network topology shapes evolvability. Highly connected networks may coordinate many processes but can also create pleiotropic constraints: changing one component may perturb multiple traits. Modularity can localize changes, although modules are not perfectly independent. Redundant pathways can buffer perturbations; redundancy can also permit divergence after duplication. Robustness and evolvability are not simple opposites: a robust system may preserve function under many perturbations while still allowing accessible variation in other dimensions.

The 2026 review on GRN evolvability emphasizes the gap between theoretical network principles and empirical tests, while noting opportunities from single-cell omics, network inference, and perturbation experiments. Seedrift should therefore avoid assuming that a graph metric such as node count, modularity, or connectivity directly predicts evolutionary success. Such metrics are hypotheses to be tested against developmental outcomes, not universal fitness functions.

### 3.2 Cis-regulatory evolution and gene expression

Cis-regulatory elements, including promoters and enhancers, influence where, when, and how strongly genes are expressed. Regulatory evolution can alter expression without changing a protein's biochemical function. This is particularly important when a gene is used in several tissues or developmental stages: changing a coding sequence may disrupt all functions, whereas a context-specific regulatory change can alter one expression domain.

A useful conceptual expression model is:

\[
E_g(t,\mathbf{r})=F_g(\text{TF concentrations},\text{chromatin},\text{CRE sequence},\text{signals})
\]

where expression depends on transcription-factor concentrations, chromatin accessibility, cis-regulatory sequence, and signaling context at time \(t\) and position \(\mathbf{r}\). The model should not assume that regulatory sequence changes always produce predictable phenotypes; binding affinities, cooperative interactions, enhancer grammar, and genomic context can create nonlinear effects.

Recent work on long-term regulatory-sequence evolution frames genotype-phenotype mapping as a major open problem: how accessible are regulatory functions in sequence space, how quickly can new functions arise, and how do epistasis, robustness, tunability, plasticity, and bet-hedging affect trajectories? These questions matter for Seedrift because evolution should not be a random independent roll for every trait. Trait changes should be constrained by inherited regulatory context and by the developmental consequences of mutations.

### 3.3 Co-option, duplication, and reuse

Evolution frequently modifies and reuses existing biological components. A pathway that originally functions in one context may be recruited into another; duplicated genes may diverge; a structural protein may acquire a new role; a signaling system may be redeployed in a new tissue.

Co-option is not evidence that a structure was “designed” for its later function. It is a historical process in which an existing component becomes useful in a new context. Its success depends on expression control, interaction partners, dosage, timing, and compatibility with other systems.

Gene duplication can create redundancy, but duplication is not automatically innovation. Copies may be lost, remain redundant, partition ancestral functions, or acquire new functions. In simulation, a duplication event should create a candidate for divergence, not guarantee a novel trait.

### 3.4 Modularity, pleiotropy, and developmental constraint

Modularity is the partial independence of developmental components. It can permit one body region or process to evolve without requiring every other region to change. Pleiotropy is the influence of one gene or pathway on multiple traits. These properties jointly shape the cost and accessibility of phenotypic variation.

A developmental module should be represented by:
- its component regulatory processes;
- the tissues or life stages in which it operates;
- its upstream and downstream dependencies;
- the range of perturbations it can tolerate;
- its coupling to other modules;
- its developmental timing and environmental sensitivity.

A modularity score alone is insufficient. Two systems with identical graph modularity can differ greatly in developmental stability if one module controls a vital early embryonic process and the other controls a replaceable adult structure. A more useful simulation abstraction combines network structure with functional dependency and developmental criticality.

### 3.5 Heterochrony and developmental timing

Heterochrony is evolutionary change in the relative timing or rate of developmental events. It can alter the size, proportions, maturity, or persistence of structures. Changes may involve:
- onset timing (earlier or later initiation);
- offset timing (earlier or later termination);
- rate (faster or slower progression);
- duration (shorter or longer expression);
- sequence (one event occurring before or after another).

Heterochrony must be distinguished from environmentally induced plasticity in developmental timing. A genotype may express different timing under different temperatures, food availability, oxygen levels, photoperiods, or stress conditions. The 2026 discussion of heterokairy explicitly foregrounds environmentally modulated timing as a distinct eco-evo-devo question. For Seedrift, store both heritable timing parameters and condition-dependent reaction norms; do not turn every environmentally induced shift into a genetic evolutionary change.

### 3.6 Canalization, plasticity, and bet-hedging

Canalization reduces phenotypic variation under perturbation. Plasticity allows one genotype to produce different phenotypes in different environments. Bet-hedging spreads risk across offspring or life-history states when future conditions are uncertain. They can coexist:
- a trait may be canalized within a stable environment;
- a developmental switch may be plastic across environmental thresholds;
- offspring may vary in dormancy or timing as a risk-spreading strategy.

Plasticity may expose otherwise hidden variation to selection, but it can also buffer selection and slow genetic change. Whether plasticity is adaptive depends on environmental predictability, costs, developmental limits, and the relationship between cues and future conditions.

For Seedrift, plasticity should be represented as a reaction norm rather than a binary adaptation flag:

\[
z = \beta_0 + \beta_1 E + \beta_2 E^2 + \epsilon
\]

where phenotype \(z\) responds to environment \(E\), and coefficients describe inherited response. Nonlinear thresholds and developmental windows may be necessary for specific traits. The model should include costs, imperfect cues, and limits to acclimation where relevant.

## 4. Cell differentiation, morphogenesis, and the construction of bodies

### 4.1 Cell types are stable but context-dependent states

Cell differentiation involves coordinated changes in gene expression, chromatin, metabolism, morphology, and functional behavior. A cell type is not simply a species of cell with one marker; it is a reproducible state embedded in a tissue and life cycle. Cell identity can be stable while remaining responsive to signals, damage, and developmental context.

Developmental programs coordinate:
- spatial pattern formation;
- cell fate decisions;
- cell proliferation and differentiation;
- tissue boundaries;
- cell migration and rearrangement;
- extracellular matrix production;
- programmed cell death;
- organ and body-axis formation.

In Seedrift, cell-type diversity should not be treated as a direct proxy for organism complexity. A lineage with many unstable or redundant cell states may be less integrated than one with fewer, highly coordinated states.

### 4.2 Pattern formation and positional information

Morphogens and signaling fields can establish spatial differences in cell fate. Cells may interpret signal concentration, duration, combinations, and competence state. Reaction-diffusion systems can generate spatial patterns through local activation and longer-range inhibition, but not all biological patterning is reaction-diffusion. Mechanical feedback, cell lineage, tissue geometry, and gene-regulatory networks also matter.

A generic reaction-diffusion representation is:

\[
\frac{\partial u}{\partial t}=D_u\nabla^2u+f(u,v),\qquad
\frac{\partial v}{\partial t}=D_v\nabla^2v+g(u,v)
\]

This can illustrate pattern formation but should not be used as a universal developmental engine. Seedrift may use coarse spatial fields and rule-based developmental modules for low fidelity, then add mechanistic local interactions only where visible or ecological outcomes justify the cost.

### 4.3 Morphogenesis is a mechanical process

Tissues change shape through cell division, cell rearrangement, adhesion, contractility, extracellular matrix deposition, fluid pressure, growth, and mechanical boundary conditions. Gene regulation changes cell behavior; cell behavior changes tissue geometry; geometry changes mechanical stress and signaling. Development is therefore a coupled biochemical-mechanical system.

For a continuum approximation, tissue force balance can be written:

\[
\nabla\cdot\boldsymbol{\sigma}+\mathbf{f}=0
\]

where \(\boldsymbol{\sigma}\) is tissue stress and \(\mathbf{f}\) is body force per volume. Constitutive behavior depends on tissue composition, active contractility, viscoelasticity, and growth. A full finite-element embryology simulation would be expensive and unnecessary for most gameplay. A hierarchical approximation can represent developmental outcomes using constrained body-plan templates, growth fields, and trait modules while reserving detailed mechanics for rare, visible processes.

### 4.4 Body axes, segmentation, symmetry, and appendages

Major body-plan features arise through interacting developmental systems. Axis specification, regional identity, segmentation, appendage patterning, and left-right asymmetry can evolve through changes in regulatory networks and tissue interactions. Similar structures can arise through different developmental routes, while homologous structures can diverge greatly in form and function.

The existence of shared developmental genes does not mean all animals share identical body plans or that a single master gene determines a whole structure. Hox and other selector genes participate in positional identity within larger networks. Their effects depend on regulatory context, interactions, timing, and tissue competence.

For procedural organism generation, use archetypes as constrained priors rather than immutable templates. A body-plan archetype defines feasible developmental relationships (axis, segment organization, appendage placement, tissue layout); lineage-specific mutations and ecological selection can modify parameters within viable regions. Avoid unconstrained random mesh deformation: it produces visual novelty without coherent physiology or evolutionary inheritance.

## 5. The origin and evolution of eukaryotic cells

### 5.1 Eukaryogenesis as a major transition

Eukaryotic cells combine features of archaeal and bacterial ancestry, but the exact sequence of events that produced the first eukaryote remains an active research area. The origin of mitochondria through endosymbiosis is central to current explanations. The host lineage, the bacterial partner, the timing of endomembrane and cytoskeletal innovations, and the order of events are still debated.

A simulation should not portray eukaryogenesis as a simple engulfment button. A more faithful abstraction treats it as a sequence of ecological and cellular opportunities:
1. persistent physical association between distinct cells;
2. metabolic exchange that provides reciprocal or asymmetric benefits;
3. mechanisms that reduce partner loss or exploitation;
4. increasing dependence and specialization;
5. transfer or integration of genetic functions;
6. host control of partner division and resource allocation;
7. reliable transmission through the life cycle.

Not every step is necessarily linear, and some may overlap. The path can fail or remain a stable symbiosis without becoming an organelle.

### 5.2 Mitochondria and energy metabolism

Mitochondria descend from bacterial endosymbionts and became integrated into eukaryotic cell physiology. They retain genomes and replication machinery, but most ancestral genes were lost or transferred to the host nuclear genome. Nuclear-encoded proteins are imported into mitochondria, and organelle function is coordinated with host metabolism.

Mitochondrial evolution should not be reduced to a simplistic statement that mitochondria merely “gave cells more energy.” Energy metabolism, oxygen availability, cell size, membrane systems, gene regulation, and ecological context interact. Mitochondria also participate in signaling, biosynthesis, ion handling, and programmed cell death. Eukaryotic origins cannot be explained by ATP supply alone.

### 5.3 Plastids and photosynthetic endosymbiosis

Plastids evolved from bacterial endosymbionts, with primary and later secondary/tertiary endosymbioses contributing to the diversity of photosynthetic eukaryotes. Plastid integration involves genome reduction, gene transfer, protein import, membrane remodeling, host regulation, and metabolic exchange. Some modern endosymbioses display intermediate or unusual forms of integration.

A robust Seedrift model should distinguish:
- free-living phototrophic cells;
- extracellular or surface-associated symbionts;
- intracellular but partly autonomous symbionts;
- obligate endosymbionts;
- fully integrated organelles.

The state transition should depend on inherited compatibility, transmission route, partner dependence, host control, and ecological benefit. Do not assume every symbiosis evolves toward organelle status.

### 5.4 Horizontal gene transfer and genomic mosaics

Horizontal gene transfer (HGT) can move genes across lineages, especially among microbes. It can spread metabolic capabilities, resistance, and other functions, but transfer does not guarantee stable expression or ecological advantage. Regulatory compatibility, genomic integration, protein interactions, and selection determine whether transferred genes persist.

For Seedrift, HGT is most valuable as a microbial and symbiotic process. A simplified model can transfer functional modules with compatibility costs, expression uncertainty, and population-level selection. Avoid making HGT an unrestricted menu of arbitrary traits.

## 6. The transition to multicellularity

### 6.1 Repeated origins and different solutions

Multicellularity has evolved independently many times, including in animals, land plants, fungi, red algae, brown algae, and several microbial lineages. These origins differ in developmental mechanisms, life cycles, cell adhesion, reproductive organization, and degrees of cell specialization. There is no single universal path from a unicellular ancestor to a complex body.

The 2026 Nature review on multicellularity emphasizes that many challenges can be overcome by repurposing ancestral unicellular traits or by emergent properties of collectives. This is important: cell adhesion, extracellular matrix production, stress responses, cell-cycle regulation, signaling, and coordinated growth need not all originate as entirely new systems.

### 6.2 From groups to individuals

A cluster of cells is not automatically a multicellular individual. The transition requires reliable group-level reproduction and heritable variation among groups. The collective becomes a stronger unit of selection when component cells lose some independent reproductive capacity and the group has a repeatable life cycle.

Relevant properties include:
- a bottleneck or other mechanism that limits within-group genetic variation;
- clonal or otherwise compatible group formation;
- coordinated growth and reproduction;
- division of labor among cell types;
- communication and resource allocation;
- mechanisms for limiting selfish cell proliferation;
- group-level fitness differences and heritability.

A bottleneck can reduce conflict by ensuring that cells in an offspring group share a recent ancestor. It can also reduce genetic diversity and make the lineage vulnerable to demographic or mutational risks. The strength and form of the bottleneck vary among lineages.

### 6.3 Adhesion, extracellular matrix, and tissue integration

Cell adhesion allows cells to remain physically associated. Extracellular matrices provide structural support, biochemical signals, and mechanical context. Adhesion and matrix systems can be co-opted from ancestral roles in unicellular organisms. Their evolution can create new collective properties, such as stable colonies, directional growth, tissue layers, and coordinated movement.

The simulation should distinguish:
- transient aggregation;
- persistent clonal clusters;
- mechanically integrated colonies;
- differentiated multicellular bodies;
- life-cycle integrated organisms.

Each level has different requirements for reproduction, development, and conflict control. Visual grouping alone is not sufficient evidence of biological individuality.

### 6.4 Division of labor and cell specialization

Division of labor can increase collective efficiency when tasks require incompatible cell states or when specialization improves performance. But specialization creates dependence: a cell type that loses independent reproduction or metabolism may require other cells to survive. The collective becomes more integrated as tasks, resources, and reproduction are coordinated.

A minimal allocation model can represent cell classes \(i\) with resource allocation \(a_i\), contribution \(b_i\), and maintenance cost \(c_i\):

\[
W_{group}=F\left(\sum_i b_i(a_i),\;\text{coordination},\;\text{survival},\;\text{reproduction}\right)-\sum_i c_i(a_i)
\]

This is only a framework. Real group fitness is context-specific and may include nonlinear thresholds, spatial organization, environmental dependence, and conflict. Seedrift should model a few ecologically meaningful functional roles rather than simulate every cell.

### 6.5 Conflict suppression, cheaters, and cancer

Multicellular organisms face conflict between cell-level and organism-level selection. Mutations can create cell lineages that proliferate at the expense of tissue function. Organisms constrain this through cell-cycle regulation, apoptosis, immune surveillance, tissue architecture, stem-cell niches, DNA repair, and resource control. These mechanisms are imperfect and have costs.

Cancer is not simply “cells becoming unicellular again.” It is a heterogeneous set of diseases involving somatic evolution, tissue context, altered signaling, immune interactions, metabolism, and selection among cell lineages. The evolutionary analogy is useful when carefully bounded: cancer can reveal how multicellular cooperation is maintained and how it can fail.

For Seedrift, conflict-control capacity should be an evolved and costly trait bundle, not a single “policing” statistic. A lineage with strong suppression may pay costs in development, repair, immune investment, or reduced regenerative flexibility. High mutation rates, chronic stress, tissue damage, or long-lived somatic lineages can change the risk profile. These are proposed abstractions, not a cancer simulator requirement.

### 6.6 Life cycles and reproductive bottlenecks

Life cycles determine how multicellular groups form, grow, reproduce, disperse, and reset. A unicellular propagule can create a strong developmental bottleneck; fragmentation can create multiple propagules; budding can transmit subsets of a colony; alternation of generations can distribute reproduction across different forms.

A life-cycle model should include:
- propagule type and number;
- parental investment;
- dispersal stage;
- juvenile development;
- adult maintenance;
- reproductive timing;
- dormancy or resting stages;
- environmental triggers;
- mortality and failure modes.

Life-cycle architecture affects dispersal, population genetics, local adaptation, ecological connectivity, and the scale at which selection acts. It should connect to the spatial-genomics and biodiversity research already documented in the master plan.

## 7. Eusociality and other transitions above the organism

Eusociality represents a further reorganization of reproductive and cooperative roles in some animal lineages. Reproductive division of labor, kin structure, colony growth, communication, and ecological context influence the stability of social groups. However, not every cooperative group is a superorganism, and not every colony has the same degree of integration.

The transition framework should not be stretched indiscriminately to human societies or every ecological network. A recent critical discussion of sociocultural transitions argues that many social systems do not satisfy the core criterion of group-level reproduction needed for a strict transition in individuality. For Seedrift's biological scope, use the framework where component entities and collective reproduction can be defined. Social behavior can be modeled separately without assuming that every society is a new biological individual.

A generic hierarchy of integration is:
- association: entities interact but remain reproductively independent;
- cooperation: interactions increase joint success;
- persistent collective: group structure is repeatedly maintained;
- division of labor: component roles become specialized;
- interdependence: components lose some independent viability;
- collective reproduction: the group transmits its organization;
- collective individuality: group-level heredity and selection become consequential.

This is a conceptual ladder, not an inevitable evolutionary sequence. Lineages can remain at any level, reverse, fragment, or become extinct.

## 8. Macroevolution, radiations, and the Cambrian ecological transformation

### 8.1 Developmental possibility meets ecological opportunity

Macroevolutionary radiations arise from interactions among innovation, ecological opportunity, environmental change, geography, extinction, and historical contingency. Developmental changes can make new forms possible, but ecology determines whether those forms can persist and diversify. Ecological opportunity can arise when resources, habitats, or interaction roles become available; it can also be created by organisms themselves.

A useful causal chain is:

\[
\text{developmental variation}
\rightarrow \text{phenotypic differences}
\rightarrow \text{ecological interactions}
\rightarrow \text{differential reproduction}
\rightarrow \text{lineage diversification}
\]

The chain is reciprocal: ecological interactions alter selection, developmental constraints change accessible variation, and lineage diversification changes ecosystem structure.

### 8.2 Ediacaran-Cambrian transition

The Ediacaran-Cambrian transition (roughly 575–500 million years ago) records the emergence and diversification of animals, changes in movement and feeding, burrowing, predation, reefs, and increasingly structured communities. The fossil record is uneven, and the timing and causes of the radiation remain subjects of research. It should not be reduced to a single trigger or a sudden appearance of all modern body plans.

A 2025 ecological synthesis describes a broad shift from early communities with more stochastic dynamics and generalist taxa toward increasingly structured, niche-driven specialist communities by Cambrian Epoch 2. A 2025 Current Biology study uses a large ichnologic dataset to distinguish environmental and evolutionary influences on animal-sediment interactions, identifying multiple ecological stages in shallow-water settings. These results reinforce the importance of ecological interactions and sediment engineering rather than a purely morphology-first account.

### 8.3 Predation, defense, and escalation

Predation can generate reciprocal selection: prey defenses alter predator success, and predator adaptations alter the value of prey defenses. Cambrian fossils provide evidence of changing shell reinforcement and predator responses. This does not imply that all lineages engage in a continuous arms race. Predation intensity, ecological context, energy budgets, and alternative defenses affect the trajectory.

For Seedrift, model interaction-specific selection pressures rather than global “evolution speed.” Predation may favor armor, camouflage, sensory detection, escape performance, burrowing, chemical defense, or group behavior. Each defense has costs and trade-offs. An armored slow grazer and a fast unarmored grazer may coexist in different habitats.

### 8.4 Fossil and proxy interpretation

Fossils record only a biased sample of life. Preservation favors some body sizes, mineralized tissues, depositional environments, and rapid burial conditions. Trace fossils reveal behavior and substrate interaction even when body fossils are absent, but interpretation can be ambiguous. Absence of evidence is not always evidence of absence.

A simulation archive should therefore separate:
- actual simulated organisms and events;
- preserved remains and traces;
- observation and sampling effort;
- inferred lineage relationships;
- confidence and alternative explanations.

This is especially important if Seedrift later exposes a planetary natural-history archive or scientific discovery system. The archive should not report complete knowledge of extinct life when preservation is incomplete.

## 9. Ecosystem engineering and niche construction

### 9.1 Organisms modify their environments

Ecosystem engineers alter the physical structure or resource conditions of habitats. Examples include:
- reef builders that produce carbonate frameworks;
- plants that create canopy, litter, roots, and soil structure;
- microbial mats that bind sediment and alter redox microenvironments;
- burrowing animals that mix sediment and change oxygen penetration;
- beavers and other dam-building animals that alter hydrology;
- fungi and microbes that decompose organic matter and mobilize nutrients;
- calcifiers and shell-forming organisms that move carbon and alkalinity between reservoirs.

Engineering effects can be local or planetary. A local burrow changes porewater exchange; a reef changes wave energy and habitat complexity; vegetation changes evapotranspiration, roughness, erosion, and carbon storage; microbial metabolism changes local and sometimes global redox conditions.

### 9.2 Niche construction is not always beneficial

Organisms modify selection pressures through their activities. These changes may benefit the engineer, benefit other species, harm competitors, or create delayed costs. Niche construction can produce feedback loops, but not every environmental modification is adaptive or stable.

A general feedback representation is:

\[
\frac{dE}{dt}=F_{abiotic}(E)+\sum_i N_i\,q_i(T_i,E)-L(E)
\]

where \(E\) is an environmental state, \(N_i\) is the abundance of engineer type \(i\), \(q_i\) is its per-capita engineering flux, and \(L\) represents losses or relaxation. The function must be reservoir-specific: sediment, water, carbon, nutrients, and habitat structure cannot be merged into one generic “environment impact” variable.

The evolutionary feedback is:

\[
E \rightarrow \text{selection on traits} \rightarrow \text{engineer abundance and behavior} \rightarrow E'
\]

This loop can generate positive feedback, negative feedback, delayed responses, or regime shifts. It should not automatically stabilize itself.

### 9.3 Microbial mats and early biosphere engineering

Microbial mats can create steep chemical gradients over millimeters, bind sediment, trap particles, and influence mineral precipitation. Photosynthesis, respiration, sulfate reduction, methanogenesis, and other metabolisms generate spatially structured redox conditions. Stromatolites and related structures preserve evidence of microbial activity, though interpretation of ancient structures requires care.

Seedrift's regional atmosphere and ecology systems are not yet a microbial-mat or sediment biogeochemistry simulator. A low-cost approximation could use layered benthic functional communities that modify local oxygen, carbon, sulfur, and sediment cohesion. A higher-fidelity version would require coupled porewater transport, microbial reaction kinetics, sedimentation, and mineral precipitation.

### 9.4 Plants, soils, and terrestrialization

The colonization of land by plants transformed terrestrial ecosystems. Plant structures alter surface roughness, water interception, root reinforcement, soil formation, organic carbon input, weathering, nutrient retention, and habitat availability. Fungal and microbial partnerships further influence nutrient acquisition and mineral weathering.

Pedogenic carbonate records and participates in terrestrial carbon cycling. A 2025 Earth-Science Reviews synthesis connects plant terrestrialization with changes in atmospheric conditions, chemical weathering, and pedogenic carbonate formation, while noting that the systemic role of these carbonates in global carbon cycling remains incompletely characterized.

For Seedrift, vegetation should influence soil and hydrology through explicit fluxes:
- litter and root inputs to organic matter;
- evapotranspiration and interception;
- root effects on infiltration and erosion;
- nutrient uptake and return;
- microbial decomposition;
- weathering and soil development;
- habitat structure and microclimate.

A simple biome tag should not be used as a substitute for these causal pathways. Nor should every plant species individually update global climate. Use aggregated functional guilds and regional fluxes with conservation constraints.

### 9.5 Reefs as biogenic structures

Reefs are ecosystems and physical structures. Calcifying organisms contribute carbonate; bioeroders, dissolution, storms, and physical breakage remove it. Reef persistence depends on the balance between construction and erosion, as well as temperature, carbonate chemistry, water quality, recruitment, and species composition.

A 2026 review of coral reef persistence emphasizes that warming and acidification reduce net carbonate production, and that loss of coral cover under marine heatwaves and bleaching may dominate future reef carbonate budgets. Thermally adapted populations may retain positive production in some conditions, but this is not a universal guarantee.

For Seedrift, reef-building should be a regional geomorphic feedback, not merely a decorative biome. A reef state can include:
- live calcifier cover and functional composition;
- carbonate production;
- bioerosion and dissolution;
- framework porosity and structural integrity;
- recruitment and disturbance history;
- water temperature and chemistry;
- habitat complexity and associated species.

A reef may persist as a dead framework after living cover declines; the framework may later erode. The timescale of structural persistence can differ from the timescale of organismal decline.

### 9.6 Burrowing, bioturbation, and sediment engineering

Bioturbation mixes sediment, changes grain distribution, creates burrows, transports organic matter, and modifies oxygen and nutrient penetration. It can increase sediment-water exchange and alter microbial habitat. Its effects depend on organism size, behavior, sediment grain size, oxygenation, and hydrodynamic setting.

The Cambrian expansion of burrowing changed seafloor structure and likely altered the ecological environment experienced by other organisms. A 2025 study of animal-sediment interactions shows how trace fossils can distinguish environmental and evolutionary signals. Seedrift could represent bioturbation as a depth-dependent sediment-mixing and porewater-exchange flux, rather than as a single “burrowed ground” flag.

## 10. Planetary feedbacks: from local engineering to global change

### 10.1 Scale transitions

Local ecosystem engineering becomes planetary only when spatial extent, duration, and flux are sufficiently large relative to reservoir size and turnover. A forest patch can alter local humidity; continental-scale vegetation can affect regional hydrology and carbon cycling. A microbial mat can alter millimeter-scale chemistry; globally distributed microbial metabolisms can alter atmospheric redox over geological time.

The model must distinguish:
- local physical modification;
- regional ecosystem feedback;
- biome-scale change;
- global biogeochemical flux;
- geological accumulation and preservation.

Scaling should use area-weighted fluxes and explicit reservoir accounting. It must not multiply a local effect by planetary area without considering biome coverage, heterogeneity, saturation, and transport.

### 10.2 Coupled carbon, oxygen, sulfur, and nutrient cycles

Photosynthesis, respiration, decomposition, burial, weathering, volcanism, and ocean-atmosphere exchange couple carbon and oxygen. Sulfur cycling and nutrient availability influence microbial metabolisms and redox conditions. Phosphorus and other limiting nutrients can constrain productivity and therefore oxygen production. These cycles have different reservoirs and response times.

A simplified carbon balance is:

\[
\frac{dC_k}{dt}=\sum_j F_{j\rightarrow k}-\sum_j F_{k\rightarrow j}
\]

for reservoir \(k\). Each flux should have a physical or biological driver and a consistent sign convention. Oxygen should not be increased by gross photosynthesis alone; respiration, oxidation of reduced materials, burial of organic carbon, and geological sinks matter.

The same principle applies to nitrogen, phosphorus, sulfur, iron, and trace elements. A global nutrient variable with no source/sink accounting will create implausible productivity and oxygen feedbacks.

### 10.3 Delays, thresholds, and hysteresis

Ecosystem engineering may create delayed effects. Soil formation takes time; reef framework erosion may lag coral mortality; carbon burial affects oxygen over geological intervals; habitat recovery may lag disturbance. Thresholds can arise from recruitment failure, loss of structural complexity, oxygen depletion, or changes in dominant functional groups.

Hysteresis means the path back may differ from the path into a degraded state. A reef may not recover simply because temperature returns to a previous value if key builders, recruitment sources, or structural complexity have been lost. Similar path dependence can occur in soils, forests, lakes, and microbial mats.

Seedrift should use explicit memory states where evidence supports them: disturbance legacies, seed banks, dormant propagules, soil organic matter, reef framework, and persistent chemical reservoirs. Do not represent all ecological memory as one scalar.

### 10.4 Coevolution of organisms and landscapes

Landscape engineering changes dispersal, habitat connectivity, and selection. Organisms can create habitat islands, corridors, barriers, and resource patches. These changes feed into the population-genetic geography documented in the previous research batch. The direction of feedback is not fixed: ecosystem engineering can increase connectivity for some species while reducing it for others.

Examples:
- forests create canopy corridors for arboreal species but can impede open-habitat taxa;
- reefs create structural habitat but may fragment with sea-level or thermal change;
- burrowing changes sediment suitability for other benthic species;
- soil formation increases terrestrial habitat diversity but can also change hydrology and fire regimes.

The same engineered landscape should therefore be evaluated by species-specific movement and resource requirements, not by a universal habitat-quality score.

## 11. Integrated causal model for Seedrift

### 11.1 Four coupled layers

A coherent evolutionary-developmental system can be organized into four layers:

**A. Heritable lineage architecture**
- lineage identity and ancestry;
- mutation and recombination context;
- regulatory modules and inherited developmental parameters;
- symbiotic partners and genomic dependencies;
- life-cycle architecture;
- population-genetic state and effective population size.

**B. Organismal development and physiology**
- developmental stage and timing;
- cell/tissue functional modules;
- body-plan constraints;
- growth and resource allocation;
- physiological tolerances;
- reproductive and dispersal state.

**C. Ecological interactions**
- feeding and trophic relationships;
- competition, facilitation, parasitism, mutualism;
- predation and defense;
- symbiosis and host dependence;
- group formation and cooperation;
- species-specific dispersal and habitat use.

**D. Ecosystem engineering and planetary feedback**
- vegetation, soil, reef, mat, and sediment structure;
- hydrological and atmospheric fluxes;
- nutrient and redox transformations;
- habitat complexity and connectivity;
- disturbance memory and geological preservation.

Information should flow in both directions. Environment influences development and selection; organisms alter the environment; the altered environment changes population structure and future evolutionary opportunity.

### 11.2 Suggested data contracts

These are design proposals, not existing runtime structures.

**LineageDevelopmentProfile**
- stable lineage identifier and ancestry references;
- developmental modules and dependency graph;
- regulatory timing and expression-context parameters;
- body-plan archetype and allowed variation envelope;
- plasticity/reaction-norm parameters;
- developmental failure and viability constraints;
- evidence/confidence metadata for generated traits.

**LifeCycleProfile**
- propagule type and count range;
- developmental stages and transitions;
- reproduction mode and timing;
- dispersal stage and dispersal kernel;
- dormancy and environmental triggers;
- parental investment and survival probabilities.

**SymbiosisIntegrationProfile**
- host and partner lineage identifiers;
- association type and location;
- exchange fluxes and dependency;
- transmission route and fidelity;
- partner autonomy and host control;
- gene/function transfer state;
- compatibility costs and failure modes.

**MulticellularIntegrationProfile**
- group formation mode;
- cell/tissue functional roles;
- adhesion and matrix dependence;
- group reproduction mechanism;
- bottleneck strength;
- within-group conflict risk;
- coordination and communication;
- repair, policing, and regenerative capacity.

**EcosystemEngineerProfile**
- engineering category and affected reservoirs;
- per-capita flux functions;
- spatial footprint and persistence;
- environmental conditions and limiting factors;
- positive and negative externalities;
- interactions with other engineers;
- recovery and degradation rates.

**DevelopmentalObservationRecord**
- observed phenotype and developmental stage;
- environmental context;
- sampling method and coverage;
- confidence and alternative interpretations;
- whether the record is direct, inferred, or simulated.

### 11.3 Evolutionary update loop

A conservative update sequence:

1. Advance environmental and resource fields.
2. Update organismal physiology and survival.
3. Update development only for active transitions or scheduled stage events.
4. Apply reproduction, propagule production, and dispersal.
5. Update population and lineage demography.
6. Apply mutation, recombination, HGT, and symbiotic inheritance at bounded events.
7. Evaluate selection at cell, organism, group, and lineage levels where appropriate.
8. Update ecosystem-engineering fluxes from abundance and functional traits.
9. Integrate regional environmental reservoirs.
10. Persist lineage, life-cycle, ecological-memory, and observation state.

Do not run genome-like evolution every render frame. Use event-driven or coarse-generation updates. Maintain deterministic seeds and bounded work. Active organisms can use detailed behavior; distant populations can use aggregate demographic and trait distributions. The aggregate state must reconcile with active actors so the same individual is not counted twice.

### 11.4 Selection across levels

Selection may act at multiple levels simultaneously:
- gene or replicator;
- cell lineage;
- multicellular organism;
- social colony;
- population;
- species or clade.

A multilevel accounting framework can use the Price equation:

\[
\Delta\bar z = \frac{\mathrm{Cov}(w_i,z_i)}{\bar w}
+ \frac{\mathbb{E}[w_i\Delta z_i]}{\bar w}
\]

The first term captures covariance between fitness and trait among units; the second captures within-unit change. Its value here is conceptual: selection among groups and selection within groups can oppose each other. Seedrift should avoid assigning a single fitness score to a lineage without identifying the level of selection and the trait being evaluated.

### 11.5 Trade-offs and constraints

Trait evolution should involve trade-offs:
- cell specialization versus developmental flexibility;
- high repair investment versus growth/reproduction;
- strong policing versus regenerative capacity;
- armor versus mobility and energy cost;
- large body size versus generation time and resource demand;
- high plasticity versus developmental cost and cue error;
- symbiont dependence versus metabolic efficiency;
- rapid growth versus structural durability;
- engineering benefits versus environmental feedback risk.

Trade-offs should be trait-specific and environment-dependent. Avoid a universal complexity tax or universal benefit for multicellularity.

## 12. Fidelity tiers and practical simulation boundaries

### Tier 0 — Existing Seedrift foundations

The repository already has seeded planet sampling, regional ecological and hydrological state, dormant fauna records, simplified fungal ecology, regional atmosphere/weather, acoustic propagation, and other bounded simulation systems described in prior research. These provide useful integration points but do not constitute genetic evolution, developmental biology, organelle evolution, or planetary ecosystem engineering.

### Tier 1 — Functional lineage and life-cycle abstractions

Recommended first evolutionary layer:
- lineage records with heritable trait distributions;
- explicit life-cycle stages;
- developmentally constrained trait bundles;
- environmental reaction norms;
- symbiosis categories and dependency;
- aggregate population and dispersal;
- lineage-level extinction and diversification records.

This tier can create visible evolutionary consequences without a simulated genome or cell-by-cell embryology.

### Tier 2 — Developmental and interaction mechanisms

Add:
- modular developmental dependency graphs;
- event-driven developmental timing;
- plasticity and canalization;
- multicellular integration levels;
- group reproduction and bottlenecks;
- cell-level conflict risk as an abstract process;
- symbiotic transmission and metabolic exchange;
- ecosystem-engineering fluxes for selected functional guilds.

### Tier 3 — Spatial eco-evolutionary feedback

Add:
- population-genetic structure and gene flow;
- local adaptation and trait-environment covariance;
- species-specific landscape resistance;
- engineer-created habitat changes;
- regional sediment, soil, reef, and vegetation memory;
- regional nutrient and redox budgets;
- delayed feedbacks and regime shifts.

### Tier 4 — High-fidelity specialist simulation

Only if required by a specific gameplay or research feature:
- explicit GRN dynamics;
- detailed morphogenesis and tissue mechanics;
- cell lineage simulation;
- mechanistic endosymbiont/organelle integration;
- detailed microbial mats and porewater chemistry;
- calibrated reef carbonate budgets;
- coupled geological and planetary biogeochemical evolution.

This tier is computationally expensive and would require careful calibration. It should not be the default simulation mode.

## 13. Numerical, determinism, and performance safeguards

1. **Separate timescales.** Developmental events, organismal physiology, population demography, and geological feedbacks run at different rates.
2. **Conserve reservoirs.** Carbon, oxygen, nutrients, water, sediment, and carbonate fluxes must have explicit sources and sinks.
3. **Use bounded populations.** Aggregate distant populations and reserve individual agents for relevant local interactions.
4. **Preserve lineage identity.** Avoid unstable IDs or accidental merging of unrelated populations.
5. **Make reproduction explicit.** New groups and organisms should be generated through life-cycle rules, not inferred from density alone.
6. **Prevent double counting.** Active actors, dormant records, and aggregate populations must have exclusive accounting rules.
7. **Use deterministic event ordering.** Randomness should be seeded by lineage, region, and event identity rather than frame order.
8. **Keep observation separate from reality.** Fossil and discovery records are incomplete samples, not the underlying world state.
9. **Avoid arbitrary trait jumps.** Developmental constraints should shape accessible variation.
10. **Track uncertainty.** Distinguish empirical parameter ranges from speculative values.
11. **Bound catch-up work.** Long offline intervals should not trigger unbounded per-individual simulation.
12. **Persist compact summaries.** Save lineage histories and aggregate ecological states rather than every transient developmental calculation.

## 14. Integration with existing Seedrift systems

### 14.1 Regional ecology

The existing regional simulation can host coarse population and engineer summaries, but its fixed-step limits and region caps mean that evolutionary processes should use slower scheduled events. Do not overload the existing one-second ecological step with genome or developmental calculations.

### 14.2 Dormant fauna

Dormant entities are a natural bridge to population-level simulation. However, a dormant individual is not equivalent to an aggregate population. Preserve individual identity when later reactivation is expected; use population cohorts for distant lineages where individual identity is not gameplay-relevant.

### 14.3 Atmosphere and hydrology

Ecosystem engineering can eventually contribute to regional gas, moisture, and nutrient fluxes. The current atmosphere is a bounded regional approximation with simplified reactions, not a planetary climate or carbon-cycle engine. Add flux adapters rather than allowing evolutionary code to mutate atmospheric state directly. Each adapter should declare units, sign, rate limits, and persistence.

### 14.4 Biomes and terrain

Biome classification can supply environmental context, but it should not determine lineage traits directly. Developmental plasticity and selection respond to measurable environmental variables such as temperature, moisture, oxygen, salinity, substrate, food, and disturbance. Terrain and biome should constrain habitat geometry and resources; they should not be a universal evolutionary oracle.

### 14.5 Save compatibility

Any future lineage, symbiosis, or engineer persistence must be versioned and tolerant of older saves. Use compact, validated snapshots with stable identifiers and explicit defaults. No destructive production or save migration should be inferred from this research document.

## 15. Calibration and validation strategy for a future implementation

This section proposes future validation; it does not claim tests were run.

**Developmental systems**
- test that a mutation affects only the modules and stages it is allowed to affect;
- verify that plastic changes reverse when environmental cues reverse, unless genetic assimilation is explicitly modeled;
- verify that developmental constraints prevent impossible combinations;
- compare reaction-norm outputs against selected empirical examples.

**Major transitions**
- test that group formation does not automatically create a new individual;
- test group-level reproduction and heritability;
- test that within-group conflict can prevent or destabilize integration;
- test alternative life cycles and bottleneck strengths;
- test symbioses that remain facultative rather than progressing to organelles.

**Macroevolution**
- verify that diversification can occur without a complexity increase;
- verify that extinction can remove highly specialized lineages;
- test that ecological opportunity and innovation interact without guaranteeing radiation;
- test fossil observation bias separately from true lineage abundance.

**Ecosystem engineering**
- verify reservoir conservation and bounded fluxes;
- test positive and negative feedbacks;
- test delayed response and hysteresis;
- compare soil, reef, vegetation, and sediment outputs to empirical ranges where parameterized;
- verify that engineering effects vary by species and environmental context.

**Performance**
- profile event-driven updates at different population sizes;
- test determinism across frame rates and save/restore;
- verify active/dormant/aggregate reconciliation;
- ensure no unbounded work after long offline intervals.

## 16. Open questions and uncertainty register

- The precise sequence and ecological context of eukaryogenesis remain debated.
- The origin of animals likely involved gradual co-option and elaboration of ancestral cellular toolkits; the degree and timing of regulatory innovation remain active research questions.
- Multicellularity has many independent origins, so one universal developmental pathway is not supported.
- The relative roles of kin structure, ecological scaffolding, bottlenecks, and active conflict suppression vary among transitions.
- The evolutionary interpretation of cancer is useful but should not collapse diverse diseases into a single origin story.
- The role of developmental modularity in evolvability is context-dependent; simple network statistics are insufficient.
- Plasticity, canalization, and genetic assimilation depend on environmental predictability and population-genetic context.
- The drivers and tempo of the Ediacaran-Cambrian transition are multi-causal and vary across environments.
- Reef persistence depends on carbonate budgets, ecological composition, adaptation, and structural legacies; projections remain uncertain at local scales.
- The global geochemical effects of terrestrialization and soil carbonates remain incompletely quantified.
- Deep-time ecosystem engineering is difficult to infer from incomplete fossil and geochemical archives.
- No evidence supports a universal progression toward greater complexity or intelligence.

## 17. Recommended implementation order

1. Define lineage, life-cycle, and developmental-trait data contracts without changing runtime code yet.
2. Establish a deterministic, bounded population-cohort model that reconciles with active and dormant fauna.
3. Add heritable trait distributions and environment-dependent reaction norms.
4. Add simple life-cycle stages, propagule production, dispersal, and lineage persistence.
5. Add symbiosis as explicit partner exchange and transmission, with facultative and obligate states.
6. Add multicellular integration levels only where group reproduction and developmental coordination can be represented.
7. Add selected ecosystem-engineering fluxes (vegetation, soil, reef, sediment) with reservoir conservation.
8. Connect regional engineering fluxes to existing atmosphere/hydrology through adapters.
9. Add observation and fossil/archive layers that preserve uncertainty and sampling bias.
10. Increase fidelity only for systems that produce visible, testable, or strategically meaningful gameplay consequences.

This order is intentionally conservative. It avoids implementing a speculative full genome or embryology simulator before the game has a stable lineage and population model.

## 18. Research conclusions

The deepest connection across evo-devo, major transitions, and ecosystem engineering is the emergence of new causal organization. Regulatory networks organize cell behavior; developmental programs organize tissues; life cycles organize reproduction; symbioses organize formerly distinct lineages; multicellular bodies organize cells into a new evolutionary unit; and ecosystem engineers organize physical habitats that reshape the selection environment.

These are not merely larger versions of the same process. Each level introduces new state variables, new forms of memory, new failure modes, and new scales of selection. A robust Seedrift design should therefore preserve the distinctions between:
- genetic potential and expressed phenotype;
- developmental plasticity and heritable evolutionary change;
- aggregation and collective individuality;
- symbiosis and organelle integration;
- organismal traits and ecosystem engineering;
- local modification and planetary feedback;
- true biological history and incomplete observation.

The research supports a coherent direction: build a layered, deterministic, multirate eco-evolutionary system in which lineages inherit constrained developmental possibilities, organisms pass through explicit life cycles, interactions shape selection, and selected functional groups modify the environments that future generations encounter. The system should allow innovation, stasis, simplification, extinction, failed transitions, and ecological collapse. Complexity is one possible outcome—not the goal or guaranteed direction of evolution.

## 19. Selected literature and evidence links

1. Bozdag et al. (2026), **Overcoming key challenges in the evolutionary transition to multicellularity**, *Nature* 658, 327–336. https://www.nature.com/articles/s41586-026-11038-w
2. Coyle & King (2025), **The evolutionary foundations of transcriptional regulation in animals**, *Nature Reviews Genetics* 26, 812–827. https://www.nature.com/articles/s41576-025-00864-9
3. Jorritsma et al. (2026), **The study of evolvability in gene regulatory networks**, *Trends in Genetics*. https://www.sciencedirect.com/science/article/pii/S0168952526001976
4. Mascolo et al. (2026), **Long-term evolution of regulatory DNA sequences. Part 2: theory and future challenges**. https://www.sciencedirect.com/science/article/pii/S0959437X26000390
5. Wedell (2025), **Harnessing lateral gene transfer and endosymbiosis for adaptation**, *Nature Reviews Genetics*. https://www.nature.com/articles/s41576-025-00872-9
6. Sørensen, Stiller & Kröninger (2024), **Protein import into bacterial endosymbionts and evolving organelles**. https://febs.onlinelibrary.wiley.com/doi/10.1111/febs.17356
7. **Molecular and biochemical insights from natural and engineered photosynthetic endosymbiotic systems** (2025). https://www.sciencedirect.com/science/article/pii/S1367593125000304
8. **Adaptive radiation during the evolution of complex multicellularity** (2024), *Evolutionary Journal of the Linnean Society*. https://academic.oup.com/evolinnean/article/3/1/kzae008/7700200
9. **The evolution of multicellularity and cancer: views and paradigms**. https://pubmed.ncbi.nlm.nih.gov/32677677/
10. **Conflict and conflict resolution in the major transitions**. https://pmc.ncbi.nlm.nih.gov/articles/PMC10565403/
11. **Stability of ecologically scaffolded traits during evolutionary transitions in individuality** (2024), *Nature Communications*. https://www.nature.com/articles/s41467-024-50625-1
12. **From organisms to biodiversity: the ecology of the Ediacaran/Cambrian transition** (2025), *Paleobiology*. https://pubs.geoscienceworld.org/paleosoc/paleobiol/article/51/1/150/654928/From-organisms-to-biodiversity-the-ecology-of-the
13. **Environmental and evolutionary controls in animal-sediment interactions at the onset of the Cambrian explosion** (2025), *Current Biology*. https://www.sciencedirect.com/science/article/pii/S0960982224015690
14. **Adaptive responses in Cambrian predator and prey highlight the arms race during the rise of animals** (2025), *Current Biology*. https://www.sciencedirect.com/science/article/pii/S0960982224016476
15. **Persistence of coral reef structures into the twenty-first century** (2026), *Nature Reviews Earth & Environment*. https://www.nature.com/articles/s43017-026-00764-4
16. Ning et al. (2025), **Pedogenic carbonates in deep time: Characteristics, geological significance, and co-evolution with plant terrestrialization**, *Earth-Science Reviews*. https://www.sciencedirect.com/science/article/pii/S0012825225002752
17. **Heterokairic Genes and the Eco-Evo-Devo of Timing** (2026). https://onlinelibrary.wiley.com/doi/full/10.1111/ede.70036
18. **Major evolutionary transitions before cells: A journey from molecules to organisms** (2024), *Progress in Biophysics and Molecular Biology*. https://www.sciencedirect.com/science/article/pii/S0079610724000592
19. **Evolvability: progress and key questions** (2025), *BioScience*. https://academic.oup.com/bioscience/article/75/12/1042/8249477

---

**Scope statement:** This document is a research synthesis and proposed architecture. It does not assert that the described evolutionary, developmental, endosymbiotic, geological, or ecosystem-engineering systems are implemented in Seedrift. No runtime files were changed and no tests or validation were run.
