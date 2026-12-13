# Seedrift Research: Molecular Heredity, Replicator Ecology, Protocell Selection and the Emergence of Translation

**Research date:** 2026-12-13  
**Status:** Research synthesis and model-design specification; no molecular evolution runtime implemented  
**Scope:** Autocatalysis, RNA replication, copying fidelity, error thresholds, molecular parasites, compartments, multilevel selection, translation and the pre-LUCA evolutionary interval  
**Repository target:** Existing draft PR #97, branch `feature/biome-ground-cover-instancing`

## 1. Executive conclusion

The transition from abiotic chemistry to biological evolution is not a single event and should not be represented as one. Producing organic molecules, polymers, compartments or autocatalytic reactions does not by itself establish a living system. A key transition is the emergence of persistent heritable differences that affect the reproduction or persistence of systems across generations.

The central architectural conclusion is that Seedrift should model the emergence of evolvability as a sequence of coupled but separable processes:
- Molecular production and degradation.
- Autocatalytic or template-directed propagation.
- Heritable variation and copying errors.
- Competition for finite substrates and energy.
- Molecular parasites and cooperative networks.
- Compartment growth, permeability, division and inheritance.
- Selection among compartments or populations.
- Increasingly specific coupling between information and catalysis.
- Later emergence of translation, genetic coding and DNA-based information storage.

No complete historical pathway from early planetary chemistry to modern cellular life has been demonstrated. The RNA-world hypothesis is influential because RNA can both store sequence information and catalyze reactions, but the origin of RNA, sustained self-replication, strand separation, fidelity, compartment compatibility and the transition to modern translation remain unresolved.

Seedrift must model alternative pathways and allow failure. It must not assume that autocatalysis inevitably becomes RNA replication, that RNA inevitably becomes cells, or that every planet's chemistry is moving toward life.

## 2. Important conceptual distinction: prebiotic versus protobiotic

Wong, Christensen and Bartlett (2025), “Rethinking ‘Prebiotic Chemistry’,” argue that the term can conflate all chemistry occurring before life with chemistry that actually contributes to life's emergence. They propose the term **protobiotic processes** for processes hypothesized to contribute directly to life's emergence.

This distinction is useful for simulation design:
- **Abiotic chemistry:** all chemistry occurring without life, whether or not it is relevant to life's origin.
- **Candidate protobiotic process:** a process hypothesized to contribute to the emergence of living systems, with evidence and limitations explicitly stated.
- **Demonstrated biological process:** a process observed in existing organisms or engineered biological systems; it must not be assumed to have existed in the same form at life's origin.

A simulation must not classify a reaction as life-directed simply because it produces an amino acid, nucleotide or lipid. Relevance to an origin pathway is a hypothesis to test, not an intrinsic property of a molecule.

## 3. RNA is a plausible information-and-catalysis platform, not a solved origin

RNA is attractive to origin-of-life research because it can carry sequence information and some RNA molecules catalyze reactions (ribozymes). This dual role motivates the RNA-world hypothesis.

However, demonstrating RNA catalysis is not the same as demonstrating an abiotic route to a self-sustaining RNA replicator. The outstanding problems include:
- Plausible synthesis and activation of nucleotide building blocks.
- Selective polymerization into useful sequences.
- Copying of mixed-sequence templates.
- Sufficient copying fidelity and processivity.
- Separation of complementary strands after copying.
- Repeated copying without modern enzymes.
- Compatibility with realistic salts, minerals, temperature cycles and compartments.
- Avoiding degradation and competition from shorter parasitic sequences.

Nghe (2025), “A stepwise emergence of evolution in the RNA world,” notes that engineered polymerase ribozymes can copy some other RNA molecules but sustained continuous self-amplification remains an open challenge. It also discusses the difficulty of a replicase copying itself and its complement while avoiding parasites and error catastrophe.

Seedrift should therefore represent RNA replication as a set of independent processes and measured constraints, not as one boolean capability.

## 4. A proposed three-stage transition from autocatalysis to template replication

Nghe (2025) proposes a testable three-stage scenario. It is a perspective and hypothesis, not an established account of Earth's history.

### Stage 1: autocatalytic reproduction from oligomer substrates

Self-reproduction occurs through autocatalytic reactions using preformed oligomers. Structural interactions may provide heritable variation even before full sequence-templated replication.

The key distinction is that reproduction need not initially mean copying a long sequence one monomer at a time. Catalytic networks may amplify structured molecular assemblies from supplied fragments.

### Stage 2: coexistence of autocatalysis and template-directed ligation

Autocatalytic reproduction coexists with ligation of external substrates guided by templates. Limited diffusion and local enrichment may support cooperative replicators and reduce the spread of parasites.

This hybrid stage is important because it provides a possible bridge between fragment-based autocatalysis and more conventional sequence copying.

### Stage 3: template-based replication

Template-directed copying becomes increasingly important. Improved catalytic properties, copying fidelity and compartmentalization may allow the use of smaller substrates and more reliable replication.

The proposed sequence makes catalytic complexity, metabolic efficiency, compartmentalization and replication co-evolve rather than appear simultaneously.

**Modeling caution:** Each stage must have explicit viability conditions and alternative failure outcomes. The proposed scenario should be one hypothesis among multiple competing pathways.

## 5. Copying fidelity and the error-threshold problem

For a simplified sequence of length L with independent per-position copying error probability epsilon, the probability of an entirely correct copy is:

[
Q=(1-epsilon)^L
]

For small epsilon:

[
Qapprox e^{-epsilon L}
]

This is an idealized calculation. Real copying errors can be sequence-dependent, correlated, biased, context-dependent and affected by chemical conditions.

The qualitative implication remains: longer sequences generally require better copying fidelity to preserve an intact functional sequence.

This creates a bootstrap problem:
- Short sequences may be easier to copy accurately but encode fewer catalytic functions.
- Longer sequences can potentially support more complex functions but are more vulnerable to copying errors.
- Better catalysts may improve replication, but those catalysts themselves need to be produced and inherited.
- Compartmentalization may help maintain cooperative molecular sets but adds constraints on permeability, growth and division.

Seedrift must not impose one universal fixed error threshold. The effective threshold depends on replication dynamics, sequence fitness, population size, selection, mutation structure, resource supply and compartment organization.

## 6. Molecular parasites and replicator ecology

A molecular parasite can exploit the replication machinery or substrates of a cooperative system without contributing equivalent catalytic function. Shorter or faster-copying sequences may outcompete longer functional sequences.

This creates a conflict between:
- Replication speed.
- Functional complexity.
- Resource consumption.
- Copying fidelity.
- Cooperative catalytic support.
- Spatial localization.

A replicator that maximizes its own short-term amplification can undermine the network required for continued reproduction. This is an early form of ecological conflict.

Possible mitigating mechanisms include:
- Spatially limited diffusion.
- Compartmentalization.
- Cooperative catalytic networks.
- Coupling of replicator success to compartment reproduction.
- Resource and substrate specificity.
- Differential degradation or retention.

None is a universal solution. A compartment may exclude useful substrates, fail to divide, leak its contents or be dominated by parasites inside it.

### Seedrift model requirement

Represent replicator ecology with finite resources, explicit interactions and spatial structure. A replicator should not receive an abstract fitness bonus. Its success must emerge from measured or parameterized rates of production, copying, degradation, competition and inheritance.

## 7. Compartments and multilevel selection

Compartments can keep interacting molecules together, limit diffusion, retain catalysts and couple molecular activity to the fate of a bounded system.

But compartment formation is not equivalent to life. Model the following separately:
- Boundary formation and stability.
- Permeability and selective exchange.
- Uptake and retention of substrates.
- Internal reaction dynamics.
- Osmotic and mechanical constraints.
- Growth and material acquisition.
- Division or fragmentation.
- Partitioning of molecules and information between descendants.
- Persistence across repeated generations.

A useful conceptual distinction is between selection among molecules inside a compartment and selection among compartments themselves. A molecular parasite may have an advantage within one compartment while reducing the long-term reproductive success of that compartment. A compartment containing a cooperative network may reproduce more successfully even if some of its individual molecules are not the fastest replicators.

This is a multilevel selection problem. The model should record which entity is reproducing, which heritable state is transmitted and at which level differential success occurs.

## 8. From molecular information to translation

Modern translation links nucleic-acid information to protein synthesis through ribosomes, transfer RNAs, messenger RNA, aminoacyl-tRNA synthetases, translation factors, amino acids and energy-coupled reactions.

This elaborate system should not be assumed to have appeared in one step. Fer et al. (2025), “The origins and evolution of translation factors,” emphasize that an extended interval of evolutionary innovation preceded LUCA and that ancient translation-related protein families can provide evidence about this history.

For Seedrift, distinguish:
- Catalytic RNA networks.
- RNA–peptide interactions.
- Amino-acid activation and coupling chemistry.
- Molecular recognition between polymers and substrates.
- Increasingly specific relationships between sequences and catalytic functions.
- Translation-like mechanisms.
- Mature ribosomal translation.
- DNA-based long-term information storage.

The exact sequence, timing and mechanisms remain uncertain. Modern translation is an evolved endpoint, not a direct reconstruction of the first living system.

LUCA must not be treated as the first life. It was already a complex ancestral biological population, and a substantial pre-LUCA evolutionary history is required to explain the shared machinery of modern organisms.

## 9. The emergence of Darwinian evolution: operational model criteria

A candidate system should be evaluated through observable properties rather than a single life score.

Potential operational measurements:
1. **Propagation:** descendants or successor systems are produced.
2. **Variation:** descendants differ in molecular or organizational state.
3. **Inheritance:** some differences persist across propagation events.
4. **Differential success:** inherited differences correlate with persistence or reproduction.
5. **Repeated generations:** the process continues long enough for population-level change.
6. **Resource coupling:** reproduction depends on matter and usable energy.
7. **Population dynamics:** mutation, drift, selection, competition and extinction can be measured.
8. **Ecological interactions:** cooperation, parasites and resource competition affect outcomes.
9. **Open-endedness:** the system can continue generating heritable novelty and functional change; this is a difficult property to demonstrate and should not be assumed from short-term amplification.

These are modeling criteria, not a universally agreed checklist that identifies the first living system.

## 10. Seedrift mathematical and computational model

### 10.1 Molecular state and reaction dynamics

A local reactor can contain species inventories n, reaction stoichiometry S and reaction-rate vector v:

[
rac{dn}{dt}=Sv(n,T,P,mathrm{activities})+F_{mathrm{in}}-F_{mathrm{out}}-D(n)
]

Here D represents explicit degradation or removal processes. This chemical model must preserve elemental and charge balances.

### 10.2 Replicator populations

For replicator type i, a simple population model can begin with:

[
rac{dN_i}{dt}=
sum_j M_{ij}r_jN_j
-d_iN_i-c_i(mathbf{N},mathbf{s})N_i
]

Where:
- N_i is the abundance of replicator type i.
- r_j is the reproduction rate of parent type j.
- M_ij is the mutation or copying-transition probability from j to i.
- d_i is degradation or loss.
- c_i represents resource competition or other density-dependent losses.
- s represents available substrates and resources.

This is only a starting abstraction. It must be coupled to finite chemical inventories, actual copying reactions, compartments and transport. A population equation must not create copies without consuming the corresponding molecular substrates and energy.

### 10.3 Sequence-level fidelity

For explicit sequences, model position-specific copying probabilities, mutation spectra, insertions/deletions where supported, strand complementarity, template accessibility and sequence-dependent degradation. Avoid a single global error parameter when the experimental model supplies more detail.

### 10.4 Compartment-level reproduction

Each compartment needs a state describing its boundary, volume, permeability, internal species, catalysts, replicators, resources and damage. Growth consumes material; division partitions contents. Daughter compartments inherit imperfect subsets of the parent state.

A division event that creates two compartments must conserve the parent’s material inventory except for explicitly modeled exchange, reaction, degradation or energy-driven transport.

### 10.5 Spatial and environmental coupling

Compartments and molecular populations should exist in the previously proposed planetary reactor graph. Their conditions are inherited from the local environment: temperature, solvent, mineral interfaces, pH, ionic strength, radiation, chemical feedstock and transport.

A replicator can migrate or be transported to another reactor, but it may fail under the new conditions. Environmental changes can alter both reaction rates and population survival.

## 11. Numerical methods and computational cost

- Deterministic reaction networks: stiff ODE solvers when molecule counts are large enough for a continuum approximation.
- Low-copy-number molecular events: stochastic simulation, such as Gillespie's direct method, or validated tau-leaping where applicable.
- Spatial transport: conservative finite-volume or other validated transport schemes.
- Population dynamics: deterministic or stochastic birth–death and mutation models according to population size and event discreteness.
- Sequence models: explicit strings only for selected detailed reactors; statistical sequence classes or reduced representations for large ensembles.
- Compartments: event-driven growth, division, fusion, rupture and exchange with mass/energy accounting.

Do not run a full stochastic molecular simulation for every planetary pore. Use screening and reduced models to identify candidate environments, then allocate detailed simulation to selected regions. Every reduction needs a documented validity range and error estimate.

## 12. Verification, validation and uncertainty

Required tests:
- Elemental and charge conservation through reactions and copying.
- Substrate and energy consumption for every replication event.
- Copying probabilities sum to one, including explicit loss channels.
- Correct sequence inheritance and mutation statistics against analytical cases.
- Error accumulation matches simplified theoretical expectations in benchmark regimes.
- Population models reproduce known mutation–selection and birth–death limits.
- Parasite invasion and cooperative-network collapse are possible outcomes.
- Compartment division conserves inventories and correctly partitions inherited state.
- Stochastic ensembles are reproducible with recorded seeds and report uncertainty.
- Timestep and solver refinement do not change conclusions beyond documented tolerances.
- No automatic transition from molecular complexity to life.

Validation must distinguish engineered laboratory systems from plausible prebiotic environments. An engineered RNA system demonstrates a mechanism under its experimental conditions; it does not establish that the same mechanism operated on early Earth.

## 13. Evidence status

| Finding | Evidence status | Modeling treatment |
|---|---|---|
| RNA can catalyze reactions | Experimentally established for particular ribozymes | Specific catalytic pathways |
| RNA can store sequence information | Established molecular property | Sequence state |
| Nonenzymatic template copying | Demonstrated for selected systems and conditions | Condition-dependent kinetics and fidelity |
| Sustained self-replicating RNA polymerase | Unresolved | Do not assume |
| Autocatalytic RNA ligation systems | Demonstrated in engineered systems | Experimental model with provenance |
| Gradual transition from autocatalysis to template replication | Proposed theoretical scenario | One competing hypothesis |
| Error catastrophe and parasite competition | Established theoretical concerns in replicator models | Explicit population dynamics |
| Compartmentalization can alter selection | Supported by theory and experiments in model systems | Explicit compartments and multilevel selection |
| Origins of translation | Active reconstruction from comparative and molecular evidence | Uncertain evolutionary pathways |
| LUCA was the first life | Incorrect | Model a pre-LUCA history |
| Complete origin of life pathway | Not demonstrated | No canonical pathway or guaranteed emergence |

## 14. Research references

1. Nghe, P. (2025), “A stepwise emergence of evolution in the RNA world,” *FEBS Letters*. https://doi.org/10.1002/1873-3468.70065
2. Wong, M. L., Christensen, M. & Bartlett, S. (2025), “Rethinking ‘Prebiotic Chemistry’,” *Perspectives of Earth and Space Scientists*. https://doi.org/10.1029/2025CN000275
3. Fer, E. et al. (2025), “The origins and evolution of translation factors,” *Trends in Genetics*. https://doi.org/10.1016/j.tig.2025.02.004
4. Pianowski, Z. L. (2026), “Approaching life in a test tube with prebiotic chemistry,” *Communications Chemistry*. https://www.nature.com/articles/s42004-026-02257-3
5. “Origin & influence of autocatalytic reaction networks at the advent of the RNA world” (2024). https://doi.org/10.1080/15476286.2024.2405757
6. “The Origin of Life and Cellular Systems: A Continuum from Prebiotic Chemistry to Biodiversity” (2025). https://pmc.ncbi.nlm.nih.gov/articles/PMC12653978/
7. “The Origin of Life in the Light of Evolution” (2026 research synthesis/preprint). https://pmc.ncbi.nlm.nih.gov/articles/PMC13317645/
8. Deamer, D. (2024), “Perspective: Protocells and the Path to Minimal Life,” *Journal of Molecular Evolution*. https://doi.org/10.1007/s00239-024-10197-6

## 15. Implementation boundary

This document is research and architecture guidance only. It does not implement RNA chemistry, replication, molecular evolution, translation, protocells or abiogenesis in the Rust engine. Those require separate scientific models, data provenance, numerical methods, tests, benchmarks and validation. The current Rust core remains foundational infrastructure, not a completed planetary chemistry or life simulator.
