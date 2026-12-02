# Integrated Planetary Biospheres: Origin, Evolution, Ecology and Life Detection
**Research date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Scope:** Cross-disciplinary research synthesis and proposed simulation architecture  
**Status:** Research only. No gameplay or runtime implementation is claimed.

## Executive synthesis

A planetary biosphere is not merely a collection of organisms. It is a coupled, historically contingent system in which geochemistry supplies reactants and energy gradients; chemical networks transform and concentrate matter; compartments establish local reaction environments; heredity makes some chemical organization reproducible; selection changes the distribution of replicating systems; cells create bounded metabolic units; ecological interactions connect lineages; and organisms collectively alter atmosphere, ocean, rock, soil and climate. The resulting feedbacks can make a planet more or less habitable, while also creating observable traces that may outlast the organisms that produced them.

For Seedrift, the useful conceptual shift is from “spawn creatures into biomes” to a hierarchy of causal processes with explicit interfaces:
1. planetary boundary conditions and geochemical disequilibria;
2. prebiotic reaction environments and chemical inventories;
3. compartments, autocatalysis and imperfect heredity;
4. evolving cellular lineages and metabolic strategies;
5. populations, communities and ecological networks;
6. organismal development, life histories and symbioses;
7. biosphere-scale biogeochemical feedback;
8. preservation, extinction, ecological memory and detectable traces.

This hierarchy is a research architecture, not a recommendation to simulate every molecule or gene. Most processes should be represented by coarse, conserved state variables and trait-based abstractions, with detailed chemistry reserved for selected local experiments or narrative-critical locations. The central design criterion is causal consistency: a lineage should not obtain energy without a source, reproduce without material and energy costs, persist without environmental tolerances, or alter planetary chemistry without corresponding fluxes.

## 1. Evidence discipline: what is known, inferred and unresolved

### 1.1 Distinguish origin, common ancestry and modern life

The origin of life is not a single observed event. It is a reconstruction problem spanning geochemistry, organic chemistry, physics, molecular biology, evolutionary theory and planetary history. No complete experimentally demonstrated pathway currently takes plausible early-planetary feedstocks through sustained, open-ended Darwinian evolution to a cell.

Three questions must not be conflated:
- **Abiogenesis:** how nonliving chemical systems became systems capable of sustained heredity and Darwinian evolution.
- **Early cellular evolution:** how the first evolving cellular populations diversified, acquired metabolism and exchanged genes.
- **LUCA reconstruction:** what features were present in the last universal common ancestor of extant cellular life.

LUCA is not the first life form, not necessarily the first cell, and not a directly observed individual. It is an inferred ancestral population or lineage node for the cellular life represented in the available phylogenetic record. It may have shared its environment with other lineages that left no surviving descendants.

A 2024 reconstruction places LUCA at roughly 4.2 billion years ago and infers a genome of at least approximately 2.5 Mb with around 2,600 proteins, describing an anaerobic acetogen embedded in an established ecosystem. This is a model-dependent phylogenetic reconstruction, not a settled direct measurement of a single organism. Alternative methods, calibrations, horizontal gene transfer assumptions and definitions of the ancestral node can change the result. See Donoghue et al. (2024), DOI: https://doi.org/10.1038/s41559-024-02461-1 and the associated research briefing https://doi.org/10.1038/s41559-024-02474-w.

### 1.2 Evidence categories for Seedrift research

Every claim and simulated mechanism should be tagged internally as one of:
- **Observed:** directly measured in modern organisms, geological materials or astronomical observations.
- **Experimental:** demonstrated in laboratory systems, with stated conditions and limits.
- **Inferred:** reconstructed from phylogenies, isotopes, fossils, geochemistry or models.
- **Plausible hypothesis:** physically/chemically reasonable but not demonstrated as a complete pathway.
- **Speculative worldbuilding:** a deliberate extrapolation for fictional planetary conditions.

Do not promote a hypothesis to a fact because it is popular, elegant or narratively convenient. Do not treat a laboratory reaction as proof that the same reaction occurred on early Earth. Conversely, lack of direct preservation is not proof that a pathway did not occur.

## 2. Planetary settings and chemical opportunity

### 2.1 Abiogenesis is a planetary systems problem

Candidate environments differ in their ability to supply:
- carbon, hydrogen, oxygen, nitrogen, phosphorus, sulfur and trace metals;
- redox couples and free-energy gradients;
- ultraviolet, geothermal, electrical, impact or radioactive energy;
- mineral catalysts and adsorption surfaces;
- concentration mechanisms that overcome dilution;
- cycling between hydration, drying, freezing, heating and illumination;
- protected microenvironments that reduce degradation;
- transport between reaction zones without dispersing all products.

A plausible origin setting may be a connected mosaic rather than one unique “primordial soup.” Atmospheric photochemistry, volcanic gases, impact-delivered organics, hydrothermal circulation, surface pools, porous minerals, ice eutectics and subsurface aquifers can supply different parts of a reaction network. Products may be transported and reprocessed in another environment.

### 2.2 Candidate environments and their trade-offs

**Alkaline hydrothermal systems.** Serpentinization can generate hydrogen-rich fluids and alkaline conditions. Mineral precipitates and porous structures can create steep pH and redox gradients. These gradients are conceptually attractive because modern cells exploit ion gradients and electron transfer. Challenges include high temperature degradation, phosphate availability, membrane compatibility across strong pH gradients, and the difficulty of coupling geochemical gradients to an autonomous hereditary system.

**Submarine hydrothermal vents.** Mixing hot reduced fluids with oxidized seawater can generate chemical disequilibria, mineral surfaces and metal catalysts. Vent systems can sustain modern chemosynthetic ecosystems, establishing that geochemical energy can support dense life without sunlight. This does not prove that life originated at vents. High dilution, temperature instability, polymer hydrolysis and the origin of a sufficiently selective compartment remain challenges.

**Subaerial geothermal fields and hot springs.** Wet-dry cycles can concentrate solutes and promote condensation reactions that are disfavored in bulk water. Mineral surfaces, UV exposure and fluctuating pH can drive diverse reaction pathways. Risks include destructive UV, hydrolysis during wet phases, and the need for sustained replenishment of precursors.

**Impact-generated hydrothermal systems.** Impacts can create transient heat, fractured rock, hydrothermal circulation and chemical gradients. They can also sterilize or destroy local products. Their importance depends on impact size, frequency, crustal permeability, water inventory and the timescale over which habitable niches recover.

**Ice and freeze-thaw environments.** Eutectic brines and liquid veins can concentrate solutes as water freezes, while low temperatures can stabilize some molecules. Low temperature slows many reaction rates; salts and freeze concentration may also destabilize or segregate reactants. Ice is a concentrating and preserving medium, not automatically a universal cradle.

**Atmospheric and photochemical settings.** UV-driven chemistry and lightning can synthesize reactive organics. Atmospheric production can deliver products to land, ocean or ice. The outcome depends strongly on atmospheric composition, UV spectrum, aerosols, ocean sinks and photochemical destruction.

**Mineral and porous-rock microenvironments.** Surfaces can adsorb and concentrate reactants, catalyze reactions, orient polymers and provide compartments. But adsorption may be too strong, trapping reactants or products; minerals may vary in availability and surface chemistry; and catalysis is highly context-dependent.

A 2026 review of early-Earth redox chemistry emphasizes the diversity of proposed settings—vents, volcanic lakes, hot springs and geysers—and the roles of energy, mineralogy, transition metals, light-dark cycles and wet-dry cycles (Moldogazieva et al., 2026, https://doi.org/10.1038/s42004-026-01969-w). A recent Hadean timeline study maps persistent thermal stability windows and hydrothermal oases, but its timeline is a model of physical preconditions, not a direct date for abiogenesis (https://doi.org/10.1038/s41467-026-76978-3).

### 2.3 Chemical disequilibrium is necessary but insufficient

A system can contain abundant free energy yet fail to develop life. Energy must be captured through reaction pathways that are kinetically accessible, coupled to useful work, and sufficiently selective to maintain organization. For a reaction with Gibbs free-energy change:
\[
\Delta G = \Delta G^\circ + RT\ln Q
\]
the actual driving force depends on concentrations and environmental conditions, not only standard-state chemistry. A favorable reaction may still be too slow without a catalyst, or may be outcompeted by side reactions.

For simulation, track usable energy flux rather than a vague “energy richness” score. Distinguish:
- thermodynamic potential;
- kinetic accessibility;
- catalyst/mineral availability;
- reactant concentration;
- transport and replenishment;
- competing sinks and degradation.

## 3. Prebiotic chemistry as reaction networks

### 3.1 Building blocks and network context

Relevant molecular families include amino acids, nucleobases, nucleotide precursors, sugars, amphiphilic lipids, simple organic acids, thioesters and cofactor-like compounds. Their synthesis, concentration, activation and assembly are separate problems. The presence of one building block does not guarantee the availability of a complete polymerization pathway.

The historically influential “clean pathway” approach isolates reactions and optimizes yields. Early planetary chemistry was likely heterogeneous: multiple feedstocks, salts, minerals, UV fluxes, temperature cycles and side reactions coexist. This messiness can destroy desired intermediates, but it can also produce parallel routes, shared intermediates and environmental filtering. A 2026 review argues that such heterogeneous mixtures should be treated as the native context rather than merely experimental noise, while emphasizing that the emergence of functional sequence information remains unresolved (Vázquez-Salazar, 2026, https://doi.org/10.3390/life16020240).

### 3.2 Concentration and activation

Bulk oceans dilute reactants. Plausible concentration mechanisms include:
- evaporation in ponds and pore spaces;
- adsorption/desorption on mineral surfaces;
- capillary flow through porous rock;
- freeze concentration in eutectic brines;
- thermal gradients and thermophoresis;
- phase separation and coacervate-like droplets;
- repeated wetting and drying;
- geochemical circulation through connected pores.

Polymer formation in water is difficult because hydrolysis competes with condensation. Activation chemistry, mineral catalysis, dehydration cycles and local concentration can alter this balance. Phosphate chemistry is especially important because modern biology uses phosphate extensively, yet the availability and reactivity of suitable phosphorus species in early environments is highly setting-dependent.

### 3.3 Environmental selection before biological evolution

Even without genes, environments can differentially preserve or enrich compounds. A molecule that adsorbs strongly to a mineral may persist; another may degrade under UV. Repeated cycling can amplify some reaction products and eliminate others. This is **chemical selection**, but it is not yet Darwinian evolution unless there is heritable variation in the reproduction of chemical systems.

The distinction is fundamental:
- environmental filtering changes chemical composition;
- autocatalysis can amplify a reaction product;
- templating can bias the production of related sequences;
- heredity requires a sufficiently reliable mapping from parent state to descendant state;
- Darwinian evolution requires heritable variation that causes differential propagation.

A plausible pathway must explain how these stages become coupled rather than assuming that any autocatalytic reaction is already alive.

## 4. Competing and complementary origin-of-life frameworks

### 4.1 RNA-world family

RNA can store sequence information and catalyze reactions through folded structures. Ribozymes demonstrate that RNA is not merely a passive information carrier. The RNA-world hypothesis therefore offers a route by which heredity and catalysis could be linked in one molecular class.

Challenges include:
- plausible prebiotic synthesis of ribose and nucleobases;
- nucleotide activation and polymerization;
- nonenzymatic copying with useful fidelity and processivity;
- strand separation and product inhibition;
- sequence length limits under realistic error rates;
- competition from side reactions and degradation;
- the transition to DNA genomes, protein enzymes and modern translation.

RNA-world proposals need not imply an RNA-only world. Minerals, metal ions, peptides, lipids, small-molecule cofactors and environmental cycling may all be essential. Recent work emphasizes the need to study one-pot chemistry, byproducts, compartments and environmental cycles together rather than treating each reaction as isolated (Vázquez-Salazar, 2026, https://doi.org/10.1016/j.tibs.2026.07.002).

### 4.2 Metabolism-first and geochemical-network models

Metabolism-first models emphasize autocatalytic reaction networks powered by geochemical redox gradients. They offer an intuitive continuity between rock chemistry and modern autotrophic metabolism. Their central difficulty is explaining the emergence of a bounded, heritable system whose reaction network can evolve rather than merely persist as long as the environment supplies the same catalysts and reactants.

A network that consumes a gradient is not necessarily self-reproducing. The model must explain:
- how catalysts and intermediates are regenerated;
- how the network survives environmental fluctuations;
- how its organization is copied;
- how variants arise;
- how compartments retain useful catalysts;
- how selection operates on whole networks.

### 4.3 Lipid/protocell-first models

Amphiphilic molecules can self-assemble into vesicles. Compartments can retain catalysts, concentrate solutes and create local chemical conditions. Growth and division can couple compartment properties to reproduction. However, vesicle formation alone is not life: the compartment must be linked to internal chemistry and heredity. Membranes can also block nutrient uptake or leak essential molecules.

### 4.4 Hybrid and coevolutionary models

A realistic pathway may combine:
- geochemical energy and catalytic mineral surfaces;
- autocatalytic small-molecule networks;
- RNA-like informational polymers;
- peptide or cofactor catalysis;
- lipid compartments;
- environmental cycling that concentrates and sorts components.

The critical transition is not the appearance of a single “magic molecule,” but the emergence of a coupled system in which compartment growth, metabolic activity and heritable information reinforce one another. A robust research model should therefore compare families of pathways rather than selecting one origin story as established fact.

## 5. From chemical propagation to Darwinian evolution

### 5.1 Minimal requirements

A system becomes capable of Darwinian evolution when:
1. entities or lineages reproduce;
2. descendants resemble parents more than unrelated entities;
3. heritable variation exists;
4. variants differ in reproductive success;
5. the process continues over generations.

Replication fidelity creates a trade-off. Too many errors destroy useful information; too few errors reduce the supply of variation. In simplified form, the probability of an error-free copy across a sequence of length \(L\), per-site error probability \(\mu\), is:
\[
Q=(1-\mu)^L
\]
This is not a complete model of real replication, but it illustrates why longer genomes require better fidelity or error-correction. The error threshold depends on the distribution of fitness, genome organization, recombination and population dynamics.

### 5.2 Replicator dynamics

For types with frequency \(x_i\) and fitness \(f_i\), a basic replicator equation is:
\[
\dot{x_i}=x_i(f_i-\bar f),\qquad \bar f=\sum_j x_jf_j
\]
Real prebiotic systems require mutation, resource limitation, spatial structure, parasitism and changing environmental conditions. A parasite that exploits a replicator’s products can outcompete cooperative replicators in a well-mixed environment. Spatial compartmentalization can protect cooperative groups and make group-level selection possible.

### 5.3 The origin of individuality

The earliest evolving entities may not have resembled modern cells. They could have been populations of replicating molecules, compartments or loosely associated chemical systems. The transition to a stable individual requires tighter coupling between:
- inheritance;
- metabolism;
- boundary maintenance;
- reproduction;
- conflict suppression;
- resource acquisition.

This is part of a broader pattern of evolutionary transitions in individuality: entities that previously replicated independently become integrated into a higher-level unit that itself reproduces and evolves.

## 6. Genetic information and cellular organization

### 6.1 Information is physical

A genome is not an abstract string floating outside physics. It is a chemical polymer that must be synthesized, copied, repaired, stored and expressed. Information has energetic and material costs. Sequence alone does not specify phenotype independently of cellular machinery, environment, regulation and developmental context.

A useful abstraction separates:
- genotype: inherited sequence or heritable state;
- expression system: machinery that interprets the genotype;
- phenotype: functional traits expressed under environmental conditions;
- environment: resource, stress and interaction context;
- inheritance channel: vertical transmission, recombination, horizontal transfer or epigenetic inheritance.

### 6.2 Replication, transcription and translation

Modern cellular life uses DNA as a stable information store, RNA as messenger/regulator/catalyst, and ribosomes to translate nucleotide sequences into proteins. This system is deeply integrated. The origin and coevolution of the genetic code, tRNA, aminoacylation, ribosomal RNA and peptide synthesis remain major research problems.

For Seedrift, full molecular simulation is unnecessary. A lineage-level model can represent:
- heritable trait loci or compact trait vectors;
- mutation rates and effect distributions;
- recombination or gene transfer rates;
- expression plasticity;
- regulatory complexity;
- genotype-to-phenotype mapping with explicit trade-offs.

Do not use random trait mutation without heritability and selection. That produces changing creatures, not evolution.

### 6.3 Horizontal gene transfer and mobile elements

Microbes exchange genes through transformation, transduction and conjugation. Gene transfer can spread metabolic pathways, resistance, symbiosis factors and virulence traits across lineages. Viruses and mobile genetic elements can move genetic material, reshape genomes and create selective pressures. The tree of life is therefore not a perfectly bifurcating tree; deep evolution contains reticulate histories.

A simulation should distinguish:
- vertical inheritance;
- homologous recombination;
- plasmid-like transfer;
- virus-mediated transfer;
- endosymbiotic gene transfer;
- introgression in sexually reproducing populations.

Transfer must have ecological and mechanistic constraints. It should not act as arbitrary trait teleportation.

### 6.4 LUCA and early cellular complexity

The 2024 LUCA reconstruction suggests that the ancestor of extant cellular life may already have had a substantial genome, anaerobic acetogenic metabolism and ecological partners. That result supports a long pre-LUCA history of evolution and community interactions. It does not tell us the exact first cell, the origin environment or whether early life was based on a single simple lineage. The ancestral node may represent a population with gene exchange.

## 7. Bioenergetics: the bridge between geochemistry and ecology

### 7.1 Energy conservation and metabolic work

Organisms maintain nonequilibrium states by coupling exergonic reactions to endergonic processes. Energy can be conserved in ion gradients, ATP, reduced cofactors and other activated intermediates. ATP is central in known life, but alien life need not use ATP or the same molecular currency.

Chemiosmosis uses an electrochemical gradient across a membrane. The electrochemical potential for an ion depends on concentration and electrical potential:
\[
\Delta \mu = RT\ln\left(\frac{c_2}{c_1}\right)+zF\Delta\psi
\]
ATP synthase and related molecular machines couple ion movement to chemical work. The origin and evolution of membrane bioenergetics are tightly linked to the evolution of cells and their boundaries.

### 7.2 Metabolic guilds

Known life includes many strategies:
- oxygenic photosynthesis;
- anoxygenic photosynthesis using alternative electron donors;
- aerobic respiration;
- anaerobic respiration using nitrate, sulfate, metals or other acceptors;
- fermentation;
- methanogenesis;
- acetogenesis;
- sulfur oxidation/reduction;
- iron oxidation/reduction;
- hydrogen metabolism;
- chemolithotrophy;
- chemoorganotrophy.

These strategies are not interchangeable labels. Each requires donor, acceptor, pathway, environmental availability and energy yield. An ecosystem model should represent reaction stoichiometry and limiting substrates.

### 7.3 Thermodynamic feasibility and kinetic constraints

For a metabolic reaction, energy yield depends on the actual activities of reactants and products. A pathway can be thermodynamically favorable but kinetically inaccessible, or energetically possible but too slow to support maintenance. At low energy flux, organisms may survive with extremely slow turnover or dormancy.

A metabolic trait profile should include:
- electron donor and acceptor;
- carbon source;
- nitrogen/phosphorus/sulfur requirements;
- energy yield range;
- maintenance energy;
- temperature, pH, pressure and salinity tolerance;
- oxygen or toxin sensitivity;
- growth yield and rate;
- byproducts and ecological effects.

### 7.4 Metabolism changes the planet

The evolution of oxygenic photosynthesis transformed Earth's atmosphere and oceans, but oxygen accumulation depended on geological sinks, reduced volcanic gases, organic carbon burial, nutrient supply and ocean redox structure. Life can change its own planetary environment, sometimes making conditions more favorable for descendants and sometimes creating extinction pressures.

This feedback is essential to a planetary biosphere model. Oxygen should not rise simply because photosynthetic organisms exist; production must exceed sinks over relevant reservoirs and timescales.

## 8. Microbial ecosystems, symbiosis and the emergence of complex cells

### 8.1 Microbial communities are structured systems

Microbes form biofilms, consortia and spatially organized communities. Metabolic products of one lineage may be resources for another. Syntrophy can make otherwise unfavorable reactions viable when partners rapidly consume products. Competition, cross-feeding, facilitation, predation, phage infection and horizontal gene transfer shape community structure.

Community composition depends on both traits and transport. Diffusion gradients in biofilms create microniches; oxygen, pH, nutrients and waste products can vary sharply over short distances. A homogeneous “microbe count per biome” misses this organization.

### 8.2 Endosymbiosis and eukaryotic complexity

The origin of mitochondria through endosymbiosis transformed the energetic and evolutionary possibilities of eukaryotic cells. Plastids later enabled photosynthetic eukaryotes. Endosymbiosis is not simply two species living nearby; it involves stable integration, inheritance, gene transfer, coordination and conflict management.

A simulation should only invoke an endosymbiotic transition when ecological association, engulfment/entry, persistence, metabolic complementarity and heritable transmission can be represented. Do not assume that high energy availability automatically creates eukaryotes.

## 9. Multicellularity, development and major evolutionary transitions

### 9.1 Repeated origins, multiple solutions

Multicellularity evolved independently in multiple lineages. Routes include clonal cell division with incomplete separation, aggregation of independent cells, filament formation and complex symbiosis. These routes differ in relatedness, developmental control and conflict risk.

A 2026 Nature review synthesizes how ancestral unicellular traits and emergent properties of collectives can help overcome hurdles in the transition to complex multicellularity. It highlights group cohesion, group-level adaptation, cell differentiation and developmental patterning as linked challenges (Bozdag et al., 2026, https://doi.org/10.1038/s41586-026-11038-w).

### 9.2 Conditions for stable multicellular individuality

Key requirements include:
- reliable group formation;
- adhesion and communication;
- coordinated growth and reproduction;
- division of labor;
- cell differentiation;
- controlled cell death or removal;
- developmental regulation;
- high enough relatedness or conflict suppression;
- a life cycle that reproduces the group as a unit.

Group formation alone is not a new individual. The group must become a heritable evolutionary unit.

### 9.3 Cooperation and conflict

Somatic cells may gain short-term fitness by proliferating at the expense of the organism. Cancer illustrates the persistent conflict between cell-level selection and organism-level function. Multicellular organisms evolve mechanisms that suppress conflict: bottlenecks at reproduction, germline-soma separation, immune surveillance, cell-cycle regulation, apoptosis and tissue architecture.

Seedrift should not model multicellular evolution as an unconditional complexity ladder. Complexity is costly and often selected against when ecological conditions favor small, fast, robust forms.

### 9.4 Development as a genotype-environment process

Development converts inherited information into spatially organized form through gene regulation, cell signaling, mechanics, morphogen gradients, adhesion, extracellular matrices and environmental cues. Body plans emerge through developmental systems that are constrained by history and physical feasibility.

Existing Seedrift developmental/morphogenesis research provides a conceptual basis, but this does not establish a runtime developmental-genetics engine. Any future organism development system should use trait and developmental-rule abstractions before attempting cell-by-cell simulation.

## 10. Evolutionary ecology and biosphere dynamics

### 10.1 Ecological interactions alter evolutionary trajectories

Competition changes resource use and niche occupation. Predation selects for defense, escape and sensory adaptations. Mutualism can create reciprocal dependence. Parasitism selects for immune defenses and host manipulation. Disease can regulate populations and reshape community composition. Ecosystem engineering changes habitat structure and resource availability.

These are feedback loops, not separate feature checkboxes. A trait may be advantageous in one community and costly in another.

### 10.2 Population genetics and ecological selection

A useful minimal model tracks allele or trait frequencies, population size, mutation, inheritance, migration, selection and drift. In finite populations, drift can overwhelm weak selection. Bottlenecks and founder events can cause rapid shifts. Gene flow may rescue small populations or erase local adaptation.

For a diploid locus under simple selection, allele-frequency change depends on genotype fitness and current frequency; real models must include dominance, linkage, mutation, recombination and demography. Seedrift should not add a “fitness” scalar that ignores ecological resource constraints.

### 10.3 Speciation and extinction

Speciation may arise through geographic isolation, ecological divergence, sexual selection, polyploidy, hybridization or other lineage-specific mechanisms. Extinction may result from environmental change, competition, disease, catastrophic disturbance, demographic stochasticity or loss of critical mutualists.

A simulation can represent lineage splitting when persistent reproductive isolation or trait divergence crosses a defined criterion. Extinction should be a population process with thresholds and stochasticity, not a random timer.

### 10.4 Regime shifts and ecological memory

Ecosystems can show alternative states, hysteresis and abrupt transitions. Slow pressure accumulation can cause rapid collapse once a threshold is crossed. Recovery may be delayed because propagules, soil structure, nutrient pools, mutualists or hydrological conditions have been lost.

Seedrift already has regional ecological state and dormant-fauna persistence concepts. The broader research documents on ecological networks, regime shifts, environmental DNA and ecological memory provide related abstractions. However, no claim is made that the current runtime implements full evolutionary dynamics, lineage tracking, speciation or extinction mechanisms.

## 11. Biosphere-scale feedbacks with planetary systems

### 11.1 Carbon and climate

Photosynthesis fixes carbon; respiration and decomposition return it; burial can sequester it over geological timescales. Weathering, volcanism, ocean carbonate chemistry and sedimentation influence long-term atmospheric CO2. Biological effects depend on nutrient supply, ocean circulation, burial efficiency and geological sinks.

### 11.2 Oxygen and redox

Oxygenic photosynthesis produces oxygen, but net atmospheric accumulation requires burial of reduced carbon or other mechanisms that prevent immediate reoxidation. Reduced minerals, volcanic gases and ocean chemistry act as sinks. Oxygenation is therefore a coupled biological-geological transition.

### 11.3 Nitrogen, phosphorus, sulfur and iron

Nitrogen fixation can introduce biologically available nitrogen; denitrification returns nitrogen to the atmosphere. Phosphorus availability can limit productivity and is controlled by weathering, sedimentation and recycling. Sulfur and iron cycles connect redox state, mineral formation and microbial metabolism. Nutrient limitation can constrain primary productivity even where light and carbon are abundant.

### 11.4 Biomineralization and landscape engineering

Organisms precipitate carbonate, silica, phosphate and iron minerals, construct reefs, stabilize sediments, alter soil structure and influence erosion. Biological structures can persist as fossils and geological formations, becoming part of the planetary record.

### 11.5 Biosphere feedbacks can destabilize as well as stabilize

Life does not guarantee planetary homeostasis. Organisms may amplify warming, deplete oxygen, acidify local waters, mobilize toxins, alter fire regimes or trigger food-web collapse. Planetary feedbacks are contingent and may have long delays.

## 12. Extremophiles, dormancy and the limits of habitability

### 12.1 Multiple independent constraints

Life is constrained by temperature, pressure, pH, salinity, water activity, radiation, desiccation, solvent chemistry, nutrient supply and energy flux. These variables interact. A temperature tolerated at high water activity may not be tolerated under extreme salinity; pressure can alter membrane behavior; pH tolerance depends on ion homeostasis and cellular structure.

Do not define a single universal “habitability score” as a product of independent multipliers. Use mechanistic or empirically bounded response surfaces with uncertainty.

### 12.2 Energy limitation

The lower boundary for life may be set by maintenance energy and repair costs rather than a simple temperature threshold. Cells may remain viable with extremely low metabolic rates. Dormancy can reduce expenditure, but damage continues through some physical and chemical processes. Reactivation requires resources and compatible conditions.

### 12.3 Dormancy and persistence

Spores, cysts, seeds, dormant microbial states and deep subsurface communities illustrate strategies for surviving adverse intervals. Dormancy should preserve lineage identity and accumulated damage/repair state; it should not freeze an organism in perfect condition indefinitely.

### 12.4 Alien biochemistry

Terrestrial life defines one proven example, not the universal limit of possible life. Alternative solvents, membranes, information polymers or energy currencies are speculative and must be judged against planetary chemistry and physical constraints. Seedrift can support fictional biochemistries through generic interfaces, but should clearly label them as speculative.

## 13. Astrobiology: habitability, inhabited worlds and detectable life

### 13.1 Three distinct questions

- **Habitable:** the environment could support some form of life.
- **Inhabited:** life is actually present or was present.
- **Detectable:** life produces signals that survive, reach the instrument and can be distinguished from abiotic processes.

A habitable environment may be sterile. An inhabited environment may be difficult to detect. A biosignature may be produced abiotically.

### 13.2 Biosignature families

Potential indicators include:
- atmospheric gas combinations and disequilibria;
- spectral surface pigments or mineral alteration;
- isotopic fractionation;
- organic molecular distributions and chirality;
- cell-like morphology and microstructures;
- spatial or temporal patterns inconsistent with known abiotic processes;
- metabolic products and chemical gradients;
- fossilized structures and sedimentary fabrics.

No single indicator should be treated as proof without context. Oxygen and methane are particularly interesting as a possible disequilibrium pair, but each has abiotic production and destruction pathways. Atmospheric interpretation requires stellar spectrum, UV photochemistry, volcanic outgassing, ocean sinks, atmospheric escape and geological context.

### 13.3 False positives and false negatives

False positives occur when abiotic processes mimic biological signals. False negatives occur when life is present but its signals are too weak, spatially inaccessible, chemically degraded, buried, transient or outside the instrument's detection window.

A 2026 Nature Astronomy perspective emphasizes that false negatives deserve deliberate treatment, including abundance, activity, location, preservation and instrument limitations (Postberg et al., 2026, https://doi.org/10.1038/s41550-026-02863-0). The Life Detection Knowledge Base provides a structured assessment framework for evaluating potential biosignatures and their false-positive/false-negative risks (2025, https://pubmed.ncbi.nlm.nih.gov/40633109/).

A 2025 probability-based analysis argues that biosignatures must be interpreted in planetary context and that some signals are more informative when found in environments where abiotic explanations are less likely (https://doi.org/10.1093/mnras/staf1204).

### 13.4 Sampling and preservation bias

The accessible sample is not necessarily representative of the biosphere. Surface samples favor active and recently deposited material. Subsurface life may be missed. Organic molecules may be destroyed by radiation, oxidation or water-rock alteration. Fossilization selectively preserves some structures and environments. A mission should therefore model both the probability that life exists and the probability that its traces are preserved and detected.

For Seedrift, a fossil or environmental archive should encode formation conditions, preservation probability, alteration and sampling bias. “No detected biosignature” must not automatically mean “no life.”

## 14. Quantitative modeling toolkit

The following are model families, not a requirement to run them all in real time.

### 14.1 Reaction-network models

Represent chemical species as concentrations and reactions as stoichiometric transformations:
\[
\frac{d\mathbf{c}}{dt}=S\mathbf{v}(\mathbf{c},T,pH,\mathrm{minerals},\ldots)+\mathbf{J}_{in}-\mathbf{J}_{out}
\]
where \(S\) is the stoichiometric matrix and \(\mathbf{v}\) contains reaction rates. Rates should be bounded by substrate availability, kinetics and energy.

### 14.2 Resource-limited population growth

A simple chemostat or Monod-style growth term:
\[
\mu(S)=\mu_{max}\frac{S}{K_S+S}
\]
can be combined with maintenance, mortality, resource uptake and product inhibition. This is useful for microbial guilds but should not be mistaken for a universal law of all life.

### 14.3 Trait evolution

Trait distributions can evolve through mutation, selection, drift and migration. Use explicit heritability and effect distributions. A trait change should affect measurable ecological functions such as uptake rate, tolerance, mobility, defense, reproduction or interaction strength.

### 14.4 Metabolic flux and stoichiometry

For each guild, define resource uptake and product release vectors. Ensure elemental mass balance across carbon, nitrogen, phosphorus, sulfur, iron and other tracked elements. Energy yield should be linked to redox conditions and reaction free energy.

### 14.5 Spatial ecology

Use patches or regions with dispersal, local interactions and environmental gradients. Local competition and cross-feeding can generate coexistence and spatial structure. Avoid global instantaneous mixing unless the simulated environment genuinely justifies it.

### 14.6 Multilevel selection

Where groups reproduce as units, compare individual-level and group-level variation and fitness. Track group formation, group persistence, group reproduction and conflict. Do not assume group selection whenever individuals cooperate.

### 14.7 Uncertainty and sensitivity

Use parameter intervals or distributions where evidence is weak. Run sensitivity analysis offline to identify which assumptions dominate outcomes. Keep model outputs interpretable: a complex simulator whose outcomes cannot be attributed to mechanisms is not automatically more realistic.

## 15. Proposed Seedrift architecture

### 15.1 Existing systems versus proposed systems

**Existing, based on project context:**
- seeded planetary climate/moisture/elevation/biome sampling;
- regional ecological and hydrological state;
- simplified atmosphere, weather and cloud-water behavior;
- fungal ecology and fungal atmospheric emissions;
- dormant-fauna storage and coarse physiology for selected fauna;
- creature scheduling, acoustics and sensory behavior;
- environmental persistence and snapshot/restore concepts.

These are useful foundations, but they are not a complete biosphere or evolutionary simulator.

**Not established as implemented:**
- prebiotic chemistry or abiogenesis;
- genetic sequence inheritance and mutation;
- genotype-to-phenotype development;
- metabolic flux networks across species;
- population genetics;
- speciation and lineage phylogeny;
- ecosystem-wide microbial guild dynamics;
- multicellular developmental evolution;
- biosphere-scale oxygenation and geological evolution;
- fossilization and mission-grade biosignature detection.

Do not infer implementation from the existence of a research document or conceptual design.

### 15.2 Suggested causal layers

**Layer A — Planetary boundary conditions**
- planetary mass, gravity, rotation, stellar spectrum and orbital forcing;
- atmosphere/ocean/rock inventories;
- geothermal and radiogenic heat;
- tectonic and volcanic activity;
- water availability, pressure, temperature and redox context.

**Layer B — Geochemical opportunity fields**
- electron donors and acceptors;
- pH, salinity, mineral surfaces and trace metals;
- nutrient availability and chemical disequilibrium;
- transport, concentration and degradation rates;
- spatially connected reaction habitats.

**Layer C — Prebiotic chemistry (optional, coarse)**
- precursor pools and reaction-network state;
- polymer/compartment formation probabilities;
- autocatalytic motifs and imperfect copying;
- stochastic origin events with provenance and uncertainty.

**Layer D — Cellular lineages**
- inherited traits and genome abstraction;
- energy metabolism and resource requirements;
- maintenance, growth, reproduction and dormancy;
- environmental tolerances and stress response;
- mutation, selection, drift and transfer.

**Layer E — Populations and communities**
- abundance, age/stage structure and spatial distribution;
- competition, predation, facilitation, parasitism and disease;
- symbiosis and cross-feeding;
- dispersal, local extinction and recolonization.

**Layer F — Organisms and development**
- body plans and functional traits;
- developmental rules and plasticity;
- reproduction, life history and parental investment;
- sensory, locomotor and physiological systems;
- multicellular integration and internal conflict.

**Layer G — Planetary biosphere feedback**
- carbon, oxygen, nitrogen, phosphorus, sulfur and iron fluxes;
- weathering, sedimentation, mineralization and burial;
- atmosphere/ocean redox and climate effects;
- ecosystem engineering and disturbance.

**Layer H — Archive and observability**
- fossils, biominerals and preserved organics;
- environmental DNA-like traces and chemical residues;
- preservation/alteration probabilities;
- sampling strategy and instrument detection limits.

### 15.3 State contracts

A future lineage record should contain stable identity, parent lineage(s), origin region/time, inherited trait vector or genome abstraction, metabolic guild, tolerance envelope, reproduction mode, mutation/transfer parameters, population references and provenance.

A population record should contain region, abundance, stage structure where relevant, resource demand, growth/mortality, dispersal, interaction links, dormancy fraction and confidence.

A metabolic guild record should contain reaction stoichiometry, donor/acceptor, energy yield interval, substrate affinity, maintenance demand, biomass yield, environmental envelope and byproducts.

A biosphere-region record should contain environmental state, resource pools, guild abundance, interaction network summary, elemental fluxes, disturbance history and ecological memory.

An archive record should contain trace type, producer lineage or uncertainty, formation time, burial environment, preservation conditions, alteration, detectability and sampling provenance.

All records require versioning, deterministic seeds where appropriate, bounded sizes, validation of finite values, and explicit handling of missing/unknown state. Avoid serializing every organism's full molecular history.

### 15.4 Fidelity tiers

**Tier 0 — Current regional ecology.** Existing biome, hydrology, atmosphere, fungal and fauna approximations. Do not relabel these as evolution.

**Tier 1 — Trait-based biosphere.** Add a small number of metabolic guilds, population abundance, resource budgets and interaction types. No genetic sequences.

**Tier 2 — Heritable trait evolution.** Add lineage identity, mutation, selection, drift, dispersal and speciation criteria. Trait changes remain bounded and interpretable.

**Tier 3 — Coupled planetary biogeochemistry.** Add long-timescale carbon, oxygen, nutrient, sulfur and iron feedbacks with geology, atmosphere and hydrology.

**Tier 4 — Selected developmental and origin experiments.** Use localized, optional reaction-network or developmental models for special regions, origins or narrative systems. Do not run universal atomistic chemistry.

### 15.5 Integration order

1. Define conserved elemental/resource ledgers and stable data contracts.
2. Add trait-based metabolic guilds and local resource limitation.
3. Couple guild fluxes to existing regional atmosphere, hydrology and fungal state through bounded exchange APIs.
4. Add population dynamics and ecological interaction networks.
5. Add lineage inheritance and trait evolution only after population state is stable.
6. Add dispersal, local extinction, recolonization and speciation.
7. Add slow planetary biogeochemical feedbacks.
8. Add archive formation and detection as a separate observation layer.
9. Consider optional prebiotic and developmental experiments only after their boundary conditions and computational scope are explicit.

## 16. Numerical and simulation safeguards

- **Elemental conservation:** all uptake, growth, death, decomposition, export and burial must balance tracked elements.
- **Energy accounting:** no free biomass growth; maintenance and conversion efficiencies must be explicit.
- **Positivity:** concentrations and populations cannot become negative due to numerical overshoot.
- **Bounded update work:** regional updates must remain deterministic and budgeted.
- **Timescale separation:** molecular reactions, microbial growth, population change, evolution and geological feedback require different update rates.
- **Stochastic reproducibility:** random events should be seeded by stable region/lineage identifiers and simulation time.
- **No silent teleportation:** dispersal and gene transfer require spatial and ecological pathways.
- **No magical adaptation:** traits change through inheritance, mutation, selection, plasticity or symbiosis with explicit costs.
- **No automatic complexity escalation:** complexity should emerge only where benefits outweigh costs.
- **Uncertainty retention:** weakly constrained parameters remain intervals or scenarios, not hidden constants.
- **Save compatibility:** new state requires versioned migrations and safe defaults; do not overwrite unknown legacy data.
- **Graceful dormancy:** dormant populations retain identity, resource/damage constraints and wake-up conditions.
- **Observation separation:** player knowledge and detected traces must not expose hidden biological state automatically.

## 17. Research gaps and high-value experiments

1. **Integrated prebiotic chemistry:** how can realistic mixed feedstocks produce and maintain activated polymers in one-pot environments with minerals, salts and cycles?
2. **Compartment-heredity coupling:** what mechanisms couple vesicle growth/division to internal replicator inheritance?
3. **Error correction emergence:** how do replicators cross from low-fidelity short templates to longer functional information?
4. **Energy coupling:** how do geochemical gradients become internally maintained electrochemical gradients?
5. **Early community ecology:** how did cross-feeding and parasitism affect the transition from chemical networks to cellular populations?
6. **LUCA uncertainty:** how sensitive are ancestral reconstructions to horizontal transfer, gene loss, calibration and ancestral population structure?
7. **Evolutionary transitions:** under what conditions do collectives become new units of selection?
8. **Planetary feedbacks:** which biological fluxes dominate atmospheric and ocean redox under different tectonic and nutrient regimes?
9. **Extremophile constraints:** how do combined energy, water activity, pressure, temperature and repair limits define viable niches?
10. **Life detection:** how should mission design balance false positives, false negatives, preservation and sampling bias?

## 18. Synthesis for Seedrift

The strongest design is a layered, trait-based biosphere with explicit mass, energy and inheritance contracts. Begin with a limited number of metabolic guilds and population dynamics; let them alter regional resources and chemistry through conserved fluxes. Only then introduce heritable trait evolution. Keep abiogenesis as an optional, localized world-generation or research system rather than a mandatory simulation running continuously across the planet.

This yields meaningful ecological consequences without pretending to simulate molecular life in full. It also creates a path from geology to metabolism, from metabolism to ecology, from ecology to planetary feedback and from planetary history to preserved traces. The world can contain unknown lineages and uncertain origins without requiring the engine to fabricate certainty.

## References and further reading

1. Donoghue, P. C. J. et al. (2024). The nature of the last universal common ancestor and its impact on the early Earth system. *Nature Ecology & Evolution*. https://doi.org/10.1038/s41559-024-02461-1
2. Research briefing (2024). Metabolism, genome and age of the last universal common ancestor. *Nature Ecology & Evolution*. https://doi.org/10.1038/s41559-024-02474-w
3. Moldogazieva, N. T. et al. (2026). Redox chemistry of early Earth and the origin of life. *Communications Chemistry*. https://doi.org/10.1038/s42004-026-01969-w
4. Vázquez-Salazar, A. (2026). Complex and Messy Prebiotic Chemistry: Obstacles and Opportunities for an RNA World. *Life*. https://doi.org/10.3390/life16020240
5. Vázquez-Salazar, A. (2026). Inside the RNA world, 40 years on. *Trends in Biochemical Sciences*. https://doi.org/10.1016/j.tibs.2026.07.002
6. (2026). A Hadean timeline for the emergence of the RNA World. *Nature Communications*. https://doi.org/10.1038/s41467-026-76978-3
7. Bozdag, G. O. et al. (2026). Overcoming key challenges in the evolutionary transition to multicellularity. *Nature*. https://doi.org/10.1038/s41586-026-11038-w
8. Parker, J. (2024). Organ Evolution: Emergence of Multicellular Function. *Annual Review of Cell and Developmental Biology*. https://doi.org/10.1146/annurev-cellbio-111822-121620
9. Postberg, F. et al. (2026). False negatives in the search for extraterrestrial life. *Nature Astronomy*. https://doi.org/10.1038/s41550-026-02863-0
10. Life Detection Knowledge Base assessment criteria (2025). https://pubmed.ncbi.nlm.nih.gov/40633109/
11. (2025). Life on the edge: using planetary context to enhance biosignatures and avoid false positives. *Monthly Notices of the Royal Astronomical Society*. https://doi.org/10.1093/mnras/staf1204
12. Forterre, P. (2024). The Last Universal Common Ancestor of Ribosome-Encoding Organisms: Portrait of LUCA. *Journal of Molecular Evolution*. https://doi.org/10.1007/s00239-024-10186-9

---
**Implementation status:** This document is research and architectural guidance only. No runtime code, gameplay systems, tests, audits, parser checks or performance validation were changed or performed as part of this research batch.
