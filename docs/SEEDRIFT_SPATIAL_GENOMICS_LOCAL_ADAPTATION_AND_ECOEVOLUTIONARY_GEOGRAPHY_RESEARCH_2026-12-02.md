# Seedrift research: spatial genomics, local adaptation and eco-evolutionary geography
**Date:** 2026-12-02  
**Scope:** population genetic structure, landscape genomics, adaptation, plasticity, gene flow, hybridization, phylogenetic assembly, coevolution and eco-evolutionary feedbacks  
**Branch:** feature/biome-ground-cover-instancing  
**Status:** research synthesis and proposed architecture only; no runtime implementation.

## 1. Executive synthesis

A species is not genetically or evolutionarily uniform across its range. Populations occupy different habitats, experience different selective pressures, exchange migrants unevenly, and carry different histories of drift, bottlenecks, mutation, recombination, hybridization and adaptation. These differences feed back into demography and community ecology. A corridor can move individuals and genes; the same corridor may expose populations to pathogens or maladaptive gene flow. Environmental heterogeneity can maintain locally adapted populations, while fragmentation can reduce effective population size and prevent adaptive variants from spreading. Conversely, high gene flow can homogenize populations or provide useful variation.

This batch extends the prior biogeography work from species and population distributions to **heritable variation and evolutionary processes across landscapes**. The core synthesis is:

1. Ecological connectivity and genetic connectivity are related but not identical.
2. Adaptation depends on genetic architecture, standing variation, mutation, recombination, selection, drift, demography and plasticity—not simply a scalar “adaptability” stat.
3. Gene flow can rescue diversity and adaptive potential, but can also swamp local adaptation or introduce maladapted alleles.
4. Hybridization and introgression can transfer useful variants, but the evidence for climate-relevant adaptive introgression remains uneven and requires functional validation.
5. Phylogenetic patterns can inform community assembly only when spatial structure, dispersal and null models are considered.
6. Interactions themselves evolve: mutualisms can become exploitative, partner choice changes selection, and eco-evolutionary feedbacks can alter population persistence and network structure.
7. Deep-time diversification is coupled to Earth history, but paleogeographic and phylogenetic uncertainty must be propagated rather than hidden.

Recent studies sharpen these conclusions. A 2026 global analysis of 4,673 range-shift estimates across 1,888 species found that genetic diversity interacted with climate velocity: greater diversity was associated with reduced trailing-edge contraction under rapid warming and faster leading-edge expansion under moderate warming. This is an association across taxa, not a guarantee for every species or a universal causal coefficient. [1] A 2026 PNAS study shows that eco-evolutionary feedback among selection, drift and demography can generate a tipping point where genetic variance is depleted and ranges contract or fragment. [2] A 2026 review of adaptive introgression finds a growing but still limited set of well-supported climate-adaptation examples and stresses the gap between theoretical expectation and functionally validated evidence. [3]

## 2. Distinguish the layers of biological variation

Do not collapse these distinct levels into one “genetic diversity” number.

- **Genotype:** inherited sequence or heritable state of an individual.
- **Allele frequency:** frequency of a variant in a population.
- **Haplotype/linkage structure:** combinations of variants inherited together.
- **Genomic architecture:** number, effect sizes, dominance, epistasis, linkage and recombination relationships of loci affecting a trait.
- **Quantitative genetic variation:** additive and other genetic components of phenotypic variance.
- **Phenotype:** expressed organismal properties after genotype, development and environment interact.
- **Phenotypic plasticity:** one genotype produces different phenotypes in different environments.
- **Epigenetic/developmental state:** regulatory or developmental state that can sometimes persist or be inherited, with mechanisms and timescales distinct from DNA sequence evolution.
- **Population structure:** distribution of ancestry and allele frequencies among populations.
- **Species relationships:** phylogenetic history among lineages; not equivalent to within-population genetic variation.
- **Community phylogenetic structure:** evolutionary relatedness among co-occurring species; not a direct measurement of ecological process.

A species can have high total genetic diversity but low diversity in a small peripheral population. Two populations can have similar average phenotypes but different genetic architecture. A plastic response can mask genetic divergence. A phylogenetically diverse community can still have low functional diversity if traits converge.

## 3. Population genetics foundations

### 3.1 Drift, effective population size and bottlenecks

Genetic drift is random change in allele frequencies due to finite reproduction. Its strength depends on effective population size (Ne), which is not simply census abundance. Unequal reproductive success, skewed sex ratios, overlapping generations, fluctuating population size and population structure can make Ne much smaller than the number of visible individuals.

A basic diploid neutral expectation for heterozygosity under idealized conditions is:

H(t) ≈ H(0) × (1 - 1/(2Ne))^t.

This is a conceptual approximation; real populations violate ideal assumptions. A severe bottleneck can reduce rare alleles and heterozygosity, increase inbreeding and expose deleterious recessive variants. Recovery of census numbers does not instantly restore lost variation.

Small isolated populations may experience an extinction spiral: reduced abundance lowers Ne; drift and inbreeding reduce fitness; lower fitness reduces recruitment; further decline strengthens drift. This is not inevitable: demographic rescue, immigration, environmental improvement or selection can interrupt it.

### 3.2 Mutation, recombination and standing variation

Mutation introduces new variation, but beneficial mutations are usually rare and may arise too slowly to rescue a rapidly declining population. Standing genetic variation can enable faster response because variants already exist before a new selective regime. Recombination can assemble beneficial combinations but also break apart coadapted complexes. Linkage and genomic architecture affect response speed and predictability.

A game simulation should not mutate arbitrary traits every tick. Use bounded evolutionary events at generation boundaries or long-horizon epochs. Trait change should have a traceable source: standing variation, mutation, recombination, gene flow, introgression or plasticity. The model may represent these as coarse distributions rather than literal DNA sequences.

### 3.3 Selection and fitness

Selection changes heritable variation when phenotypes differ in reproductive success. Fitness is relative to a specific environment, life stage and ecological context. A heat-tolerant phenotype may pay a growth or fecundity cost in cool conditions. A predator-resistant defense may be energetically expensive. A dispersal trait may improve colonization while reducing local competitive performance.

Selection can be directional, stabilizing, disruptive, frequency-dependent or temporally varying. Spatially varying selection can maintain polymorphism when different alleles are favored in different habitats and migration does not overwhelm local selection. Temporal variation can preserve variation if environmental states recur or different genotypes succeed in different years.

### 3.4 Genetic load and purifying selection

Deleterious mutations are continually introduced and removed by purifying selection, but the efficacy of selection depends on Ne, dominance, recombination, mutation and demography. Small populations can accumulate mildly deleterious variants through drift. A population may have high heterozygosity yet carry substantial genetic load; one diversity metric is not a health score.

A 2026 review of plant population genomics emphasizes pervasive purifying selection and its variable efficacy after demographic contractions, range expansions, shifts in mating systems and polyploid formation. [4] For Seedrift, the useful lesson is to separate variation, adaptive potential and genetic load conceptually, while only modeling the subset that changes ecological outcomes.

## 4. Landscape genomics and the geography of gene flow

### 4.1 Ecological versus genetic connectivity

Ecological connectivity asks whether organisms can move among habitat patches. Genetic connectivity asks whether migrants reproduce and contribute genes. A disperser can cross a corridor but fail to breed; a few successful migrants can have a disproportionate genetic effect. A physical barrier may be permeable to one life stage but not another.

Represent at least three probabilities:
1. movement/arrival;
2. survival and establishment;
3. reproduction and gene contribution.

The effective gene-flow rate depends on successful reproduction, not simply the number of movement events.

### 4.2 Resistance surfaces and graph models

A landscape can be represented as a resistance surface or graph. Costs may depend on slope, water, temperature, vegetation, substrate, roads, predation risk, salinity, oxygen, current velocity and behavioral preference. Different taxa require different resistance models.

A graph edge should be typed:
- movement permeability;
- successful dispersal probability;
- reproductive connectivity;
- seasonal route;
- gene-flow estimate or uncertainty.

Do not infer a universal corridor graph from Euclidean distance. Landscape-genetic analyses are sensitive to spatial replication, sampling design, alternative resistance hypotheses and scale. A 2026 review specifically emphasizes the importance and rarity of spatial replication in landscape genetics, warning against broad extrapolation from a single study area. [5] A 2026 review of 385 tetrapod landscape-genetics studies also identifies strong geographic and taxonomic sampling biases. [6]

### 4.3 Isolation by distance and isolation by environment

Isolation by distance occurs when gene flow decreases with geographic separation. Isolation by environment occurs when populations in different environments are genetically differentiated beyond simple distance effects. Both can coexist, and historical barriers, demographic history and selection can mimic or obscure either pattern.

Do not equate genetic distance with physical distance. A mountain range, ocean current or unsuitable valley may be more important than straight-line separation. Conversely, wind- or water-borne propagules can cross large distances.

### 4.4 Spatial replication and uncertainty

A robust landscape-genetic inference compares multiple independent landscapes or replicated gradients, tests alternative resistance hypotheses and accounts for sampling geometry. A single best-fitting resistance map is not proof of mechanism. In Seedrift, generated resistance and connectivity should be labeled as modeled hypotheses unless supported by a defined physical rule.

## 5. Local adaptation, clines and genotype–environment relationships

Local adaptation occurs when populations have higher fitness in their home environment than foreign populations, often tested through reciprocal transplants or common gardens. It is not demonstrated merely by a correlation between allele frequency and climate.

Potential mechanisms:
- temperature, moisture, salinity, oxygen, pH and nutrient tolerance;
- phenology and seasonal timing;
- body size, insulation, pigmentation and water balance;
- immune response and pathogen resistance;
- resource acquisition and metabolic efficiency;
- dispersal and dormancy;
- reproductive timing and mate choice.

A cline is a spatial gradient in trait or allele frequency. It may reflect selection, dispersal, hybridization, historical expansion, drift or environmental gradients. A central–marginal pattern in genetic diversity is not universal: a 2026 global herptile analysis reports no general rule that genetic diversity peaks at geographic or climatic centers. [7]

A 2026 study of spatially structured populations found environmental heterogeneity can amplify natural selection in graph-structured populations, highlighting that partially isolated subpopulations and environmental gradients interact in ways that differ from well-mixed populations. [8]

### 5.1 Local adaptation versus gene swamping

Migration can introduce adaptive alleles, but high gene flow can dilute locally favored variants. The balance depends on selection strength, migration, habitat patch size, genetic architecture and spatial covariance of environments. A corridor may benefit a species at one scale while eroding local differentiation at another.

### 5.2 Adaptive landscapes and trade-offs

A phenotype's fitness landscape is multidimensional. There may be multiple local optima, rugged landscapes, pleiotropic trade-offs and changing optima. Do not model every environmental change as a direct trait bonus/penalty. A population may be poorly adapted to one stressor but well adapted to another; combined stressors can reorder trade-offs.

## 6. Phenotypic plasticity and developmental effects

Plasticity allows organisms to alter physiology, morphology, behavior or life history in response to environmental cues without waiting for allele-frequency change. Examples include acclimation, seasonal morphs, dormancy, developmental temperature effects, inducible defenses, stress proteins, changes in root allocation and behavioral thermoregulation.

Plasticity can:
- buffer short-term stress;
- expose or mask genetic variation;
- alter selection gradients;
- incur energetic or developmental costs;
- create maladaptive responses when cues become unreliable;
- influence dispersal and colonization.

Distinguish reversible acclimation from developmental plasticity and transgenerational effects. A developmental change may persist through an individual's life but not be genetically inherited. Epigenetic inheritance is mechanism- and taxon-dependent; do not treat all acquired traits as indefinitely heritable.

A useful coarse model stores reaction norms: phenotype = baseline genetic value + environmental response function + developmental state + residual variation. The slope and shape of the reaction norm can evolve. Plasticity itself can be selected.

## 7. Evolutionary rescue and three kinds of rescue

A 2026 review distinguishes:
- **Demographic rescue:** immigration increases abundance.
- **Genetic rescue:** gene flow introduces variation and improves genetic condition.
- **Evolutionary rescue:** adaptive evolution increases growth rate enough to overcome the stressor.

These processes can occur together but are not interchangeable. [9]

Evolutionary rescue requires:
- heritable variation affecting the limiting trait;
- sufficient population size and reproduction;
- selection that favors variants under the new conditions;
- response fast enough relative to demographic decline;
- no overwhelming correlated fitness cost;
- persistence of habitat/resources long enough for the response.

Evolutionary rescue can fail due to low variation, small Ne, strong linkage, maladaptive gene flow, high mutation load, rapid environmental change or demographic collapse before adaptation occurs.

A 2025 study on habitat loss and changing environments emphasizes that non-random spatial habitat loss can alter both connectivity and the range of environments available to populations, with consequences for local adaptation and evolutionary rescue. [10]

## 8. Hybridization, introgression and reticulate evolution

### 8.1 Species boundaries are not always impermeable

Hybridization can occur when previously isolated lineages meet. Outcomes range from transient hybrids to stable hybrid zones, hybrid speciation, introgression or genetic swamping. Reproductive isolation may be incomplete, asymmetric or dependent on environmental conditions.

Introgression transfers genetic material through repeated backcrossing. It can provide adaptive variants, but most hybridization events are not automatically adaptive. The fitness effect depends on genomic region, genetic background, linkage, dominance and recipient environment.

### 8.2 Adaptive introgression: evidence and caution

A 2026 review identifies roughly 20 published examples with at least partial support for climate-related adaptive introgression, but stresses that many examples are inferred and lack functional/ecological validation; many concern Pleistocene climate oscillations rather than contemporary warming. [3] A 2025 study of mountainous birds found hybrid populations had reduced modeled climate vulnerability, with gene flow at contact zones potentially buffering risk over several generations. [11] A 2026 correspondence argues hybridization deserves consideration in climate biodiversity research and cites examples of drought, thermal and climate-associated advantages, while not claiming hybridization is universally beneficial. [12]

Model hybridization as a conditional event requiring:
- overlapping ranges and breeding opportunity;
- compatible reproductive timing/behavior;
- partial reproductive compatibility;
- offspring viability/fertility;
- selection and backcrossing;
- population sizes and directionality.

Possible outcomes: neutral admixture, beneficial introgression, reduced fitness, breakdown of local adaptation, lineage fusion or formation of a new lineage. Keep probabilities and evidence uncertain.

### 8.3 Hybrid zones as dynamic geographic features

Hybrid zones can move, widen, narrow or remain stable. Environmental gradients, dispersal, selection against hybrids, mate choice and habitat change influence them. A moving climate envelope may shift contact zones and change gene exchange. These zones can be important for adaptation and lineage persistence.

## 9. Speciation and lineage divergence

Speciation is a process, not a one-frame event. It may involve geographic isolation, ecological divergence, sexual selection, chromosomal change, polyploidy, host shifts, reinforcement or hybridization. Reproductive isolation accumulates through multiple barriers: habitat, timing, behavior, mechanical compatibility, gametic compatibility, hybrid inviability or sterility.

Spatially explicit mechanisms:
- **Allopatric:** geographic barrier interrupts gene flow.
- **Peripatric:** small peripheral isolate diverges under drift and selection.
- **Parapatric:** adjacent populations diverge across an environmental gradient despite some gene flow.
- **Sympatric:** divergence occurs without geographic separation, requiring strong ecological or reproductive structuring.

Adaptive radiation can follow ecological opportunity, key innovations, mass extinction or colonization of isolated habitats. But empty niches do not guarantee radiation: ecological opportunity, heritable variation, evolvability, ecological interactions and time all matter.

For game-scale macroevolution, use lineage-level events at long epochs with explicit prerequisites and uncertainty. Do not spawn species simply because a biome has been isolated for a fixed number of days.

## 10. Phylogenetic diversity and community assembly

Phylogenetic diversity summarizes evolutionary history represented by co-occurring taxa. Common measures include Faith's PD (sum of branch lengths), mean pairwise distance, mean nearest-taxon distance and abundance-weighted variants. These metrics are sensitive to sampling, tree uncertainty, taxonomic completeness and spatial scale.

Phylogenetic clustering may arise from environmental filtering, dispersal limitation, historical contingency or shared evolutionary constraints. Phylogenetic overdispersion may arise from competitive exclusion among close relatives, but also from other processes. Trait convergence and phylogenetic conservatism complicate interpretation.

A 2026 critical reappraisal used spatially explicit simulations with limited dispersal, drift, trait selection and competition. It found that spatial effects can blur phylogenetic signals; several common alpha metrics performed poorly for detecting overdispersion, and some metrics could recover misleading clustering. It recommends appropriate inter-habitat comparisons and metrics matched to abundance or occurrence data. [13]

Seedrift should therefore:
- store a lineage tree or directed ancestry graph only if it serves a purpose;
- distinguish phylogenetic distance from functional trait distance;
- compare communities against spatially and environmentally matched null models;
- report uncertainty in inferred process;
- avoid interpreting one metric as proof of competition or filtering.

## 11. Coevolution: interactions alter evolutionary trajectories

Species evolve in the context of interacting species. Predators select for prey defenses; prey select for predator sensory and hunting strategies; hosts and parasites engage in reciprocal adaptation; plants and pollinators shape each other's traits; microbes exchange metabolites and resistance mechanisms.

Coevolution may be pairwise or diffuse across networks. Indirect effects matter: evolution in one species changes the selective environment of other species through shared predators, resources, mutualists or habitat modification.

### 11.1 Mutualism–antagonism continuum

An interaction is not always permanently beneficial or harmful. A mutualist may exploit a host under resource stress; a commensal can become pathogenic; a pollinator can damage reproductive structures; a defensive symbiont may impose costs when threats disappear.

A 2025 model of coevolution along the mutualism–antagonism continuum found that strong ecological changes, including host shifts or colonization of new environments, can trigger transitions in either direction. It also identified a threshold beyond which a stable mutualism could collapse into antagonism and not recover simply by reversing the cost change. [14]

### 11.2 Partner choice and sanctions

Partner discrimination, reward, sanctions and partner fidelity can stabilize mutualism, but these mechanisms have costs and may fail when partners are scarce or environmental conditions change. Do not implement “mutualism” as a permanent positive edge. Model service, cost, partner choice and context.

### 11.3 Coevolution and network robustness

A 2025 study found coevolution increased robustness to extinctions in mutualistic but not exploitative communities. [15] This is a specific model result, not a universal guarantee. Coevolution can create specialization and dependence as well as resilience. A highly specialized partner can become a single point of failure.

## 12. Eco-evolutionary feedbacks and range dynamics

Ecological change affects selection; evolution changes ecological interactions; those interactions change population dynamics and environmental conditions. Feedback can operate over a few generations in microbes or insects, or much longer in large vertebrates and long-lived plants.

Examples:
- Drought reduces plant recruitment; selection favors deeper roots; changed root architecture alters soil moisture and carbon.
- Predator pressure selects faster escape behavior; prey movement changes grazing distribution; vegetation mosaics shift.
- Host resistance evolves; pathogen virulence and transmission respond; disease alters population density and selection.
- Dispersal traits evolve at expanding range edges; spatial sorting changes trait distributions and colonization dynamics.
- A foundation species modifies habitat and creates new niches, changing community assembly and selection on dependent species.

A 2026 PNAS study demonstrates a potential eco-evolutionary tipping point: selection, genetic drift and population decline can reinforce one another, depleting genetic variance and fragmenting or contracting species ranges. [2] This means evolutionary capacity is not fixed while a population declines; demographic decline can erode the very variation needed for adaptation.

## 13. Evolutionary rescue, assisted gene flow and risks

Moving individuals or genes between populations can restore variation or introduce adaptive alleles, but outcomes depend on genetic divergence, local adaptation, chromosomal compatibility, pathogen transfer and demographic context. Genetic rescue is not synonymous with moving any individuals.

Distinguish:
- demographic supplementation (more individuals);
- genetic rescue (gene flow improves fitness);
- assisted gene flow (deliberate movement of adaptive variants);
- assisted colonization (moving a species beyond current range);
- translocation/reintroduction (restoring a population to former range);
- evolutionary rescue (adaptation within the threatened population).

Risks include outbreeding depression, genetic swamping, disease transfer, loss of local adaptations, mismatch to future climates and creating dependence on repeated introductions. A 2024 review of gene flow across spatial scales emphasizes both adaptive benefits and concerns about outbreeding depression, particularly for small or stressed populations. [16]

## 14. Deep-time diversification and Earth history

Macroevolutionary rates depend on lineage age, geography, climate, tectonics, sea level, ocean circulation, nutrient regimes, extinction and ecological opportunity. Continental breakup can isolate lineages; land bridges reconnect ranges; mountain uplift creates gradients and barriers; ocean currents transport larvae; sea-level change creates or removes shelf habitat.

A 2026 review argues that new paleogeographic and biodiversity datasets, combined with likelihood- and simulation-based diversification models, can integrate Earth history more explicitly. It also warns that uncertainty in geological and biological data must be propagated across disciplines. [17]

Potential processes:
- vicariance after barrier formation;
- dispersal across new corridors;
- adaptive radiation in isolated habitats;
- extinction during environmental crises;
- recolonization and secondary contact;
- hybridization after range overlap;
- changes in diversification rates across lineages and epochs.

Do not use present-day climate envelopes to infer deep-time distributions without accounting for paleoclimate, continental configuration, ocean circulation, and lineage-specific tolerances.

## 15. Quantitative model toolkit

### 15.1 Allele frequency under selection and migration

For a simplified allele frequency p, selection changes p according to genotype fitnesses; migration then mixes populations. A one-locus deterministic model may use:

p' = (p × w_A) / (p × w_A + (1-p) × w_a)

for a simplified haploid or allele-level case, followed by migration:

p_i(t+1) = (1-m_i)p_i^local + Σ_j m_ji p_j.

These equations are schematic. Diploid dominance, linkage, recombination, mutation and genotype fitness must be included where necessary. Migration should be weighted by successful reproductive contribution, not raw movement.

### 15.2 Quantitative trait response

The breeder's equation R = h²S links response R to narrow-sense heritability h² and selection differential S under restrictive assumptions. For multivariate traits:

Δz = Gβ,

where G is the additive genetic variance-covariance matrix and β is the selection gradient. Correlated traits can respond together; genetic correlations can constrain or redirect adaptation.

### 15.3 Plasticity and reaction norms

z = a + bE + cE² + ε,

where a is baseline, b/c describe environmental response and ε residual variation. Genetic variation can exist in a, b and c. The model should not assume linear plasticity across lethal environmental extremes.

### 15.4 Genetic drift

For a neutral diploid population, allele-frequency variance per generation is approximately p(1-p)/(2Ne), under ideal assumptions. Small Ne increases stochasticity. Use bounded stochastic updates and reproducible random streams.

### 15.5 Migration-selection balance

A rough heuristic compares migration rate m with selection strength s. When migration overwhelms local selection, differentiation can be reduced; when selection is strong relative to migration, local adaptation may persist. The threshold depends on dominance, life history, spatial structure, linkage and demography; do not encode one universal m/s cutoff.

### 15.6 Diversification

Lineage birth–death models use speciation rate λ and extinction rate μ. Net diversification is λ-μ, but rates may vary among lineages, environments and time. State-dependent diversification models risk confusing correlation with causation and can be sensitive to incomplete sampling. Include fossil/paleogeographic uncertainty where possible.

### 15.7 Phylogenetic and functional community metrics

Faith's PD = sum of branch lengths connecting community taxa. Mean pairwise distance and nearest-taxon distance describe different scales of relatedness. Functional diversity should be calculated from explicit trait spaces and weighted by abundance or occurrence. Compare to null communities that preserve relevant constraints such as species pool, habitat, abundance and spatial structure.

## 16. Proposed Seedrift architecture

### 16.1 Existing foundations and boundary

Existing project foundations documented in earlier research include seeded planetary environmental sampling, regional ecology, dormant fauna state, fungal ecology, regional atmosphere/hydrology, weather approximation, deterministic bounded stepping and persistence. The previous biogeography document proposes habitat patches, population ledgers, species traits and interaction networks.

There is no verified basis here to claim a full population-genomic, allele-frequency, local-adaptation, speciation or coevolution simulation already exists. Everything below is proposed architecture, not implemented functionality.

### 16.2 Fidelity tiers

**Tier A — no explicit genetics:** use species/guild-level trait envelopes and fixed dispersal/adaptation classes. Appropriate for most distant background populations.

**Tier B — population variation summary:** store adaptive-potential index, trait mean/variance, inbreeding/load proxy and population structure. Update at generation/epoch intervals.

**Tier C — selected quantitative traits:** explicit trait distributions and covariance for focal populations; plasticity and local selection; gene-flow summaries among patches.

**Tier D — focal lineage genetics:** simplified allele/haplotype loci for a small number of important species, including selection, drift, migration and hybridization. Only for player-relevant or research-critical lineages.

Do not simulate nucleotide-level genomes for every organism. That would add enormous state and computational cost without meaningful ecological fidelity.

### 16.3 Proposed data contracts

**PopulationGeneticSummary**
- population_id, taxon_id, patch_id, epoch;
- effective_size_estimate and uncertainty;
- neutral_diversity_summary;
- adaptive_trait_means and variances;
- genetic_covariance summary for modeled traits;
- inbreeding/load proxy where justified;
- migration/gene-flow summary;
- ancestry/admixture proportions where modeled;
- evidence class, confidence and schema version.

**TraitReactionNorm**
- taxon/lineage/population ID;
- trait ID and units;
- baseline distribution;
- environmental cue variables;
- response function and limits;
- energetic/developmental costs;
- heritability/evolvability proxy;
- evidence/provenance.

**GeneFlowEdge**
- source/destination population IDs;
- movement, establishment and reproductive-contribution rates separately;
- environmental resistance and seasonality;
- directionality and asymmetry;
- uncertainty and last-updated epoch.

**LineageRecord**
- stable lineage ID and parent lineage(s);
- origin epoch and geographic region;
- reproductive-isolation status/proxy;
- trait distribution and ecological niche;
- hybridization/introgression events;
- extinction/survival status;
- evidence class and uncertainty.

**HybridizationEvent**
- parental lineage/population IDs;
- geographic overlap and compatibility conditions;
- direction and ancestry fraction;
- offspring viability/fertility proxy;
- backcrossing/introgression state;
- ecological outcome and confidence.

**CoevolutionaryInteraction**
- source/target taxa and interaction layer;
- trait dimensions under reciprocal selection;
- service, cost and exploitation terms;
- partner-choice/sanction rule;
- environmental dependence;
- coevolutionary epoch and outcome uncertainty.

### 16.4 Evolutionary update cadence

Do not update genetics every rendered frame or every one-second ecology step. Use generation or epoch boundaries based on life history. Fast microbes can evolve over short in-world intervals; long-lived megafauna require much slower changes. The regional engine can carry population summaries between evolutionary updates.

Keep demographic and genetic bookkeeping coupled:
1. demographic event changes breeding population;
2. effective-size estimate and reproductive skew update;
3. migration adds successful breeders/genes;
4. selection changes trait/allele distributions;
5. drift and mutation update variation;
6. resulting traits modify survival, fecundity, dispersal or interactions;
7. ecological changes feed back into next generation.

### 16.5 Active/dormant and lineage identity

Active actors should never own an independent, duplicated genome pool disconnected from the regional population. Individual actors may carry a compact inherited trait/ancestry sample, while regional cohorts retain aggregate allele/trait distributions. Promotion/demotion must conserve population counts and ancestry accounting. If an individual reproduces locally, the regional population ledger and genetic summary must both update atomically.

## 17. Numerical, causal and persistence safeguards

1. Use deterministic random streams keyed by population, lineage, generation and process.
2. Bound allele frequencies to [0,1] and normalize ancestry fractions.
3. Keep effective population size distinct from census abundance.
4. Do not infer adaptation from survival alone; require heritable trait variation and differential reproduction.
5. Distinguish plasticity from genetic change.
6. Separate migration from successful gene flow.
7. Prevent hybridization unless geography, timing and reproductive compatibility permit it.
8. Do not assume hybrid offspring are fertile or adaptive.
9. Propagate uncertainty from demographic estimates, spatial sampling and genomic inference.
10. Keep lineage ancestry acyclic except where explicit reticulation/hybridization is represented.
11. Use stable lineage/population IDs across saves and region streaming.
12. Do not double-count individual actor ancestry and regional cohort variation.
13. Use coarse summaries for background populations and reserve explicit loci for focal species.
14. Avoid false precision in species-wide adaptive capacity.
15. Version schemas and preserve old-save defaults.
16. Keep observations and inferred genetic state separate from true simulated state.

## 18. Validation and calibration plan (not executed)

A future implementation should test:
- neutral drift against expected variance across effective sizes;
- mutation and selection trajectories under simple controlled conditions;
- migration-selection balance across multiple spatial structures;
- trait response under known heritability/covariance;
- plasticity reversibility and maladaptive cue scenarios;
- demographic/genetic rescue distinctions;
- hybridization outcomes with neutral, beneficial and deleterious introgression;
- range expansion with and without standing variation;
- local adaptation under replicated environmental gradients;
- lineage divergence under barriers and secondary contact;
- coevolutionary transitions along mutualism–antagonism gradients;
- community phylogenetic metrics against spatial null models;
- deterministic reproducibility under different update order and streaming;
- conservation of population totals and ancestry through active/dormant transitions.

Calibration should compare distributions and uncertainty, not one idealized trajectory. Real genomic data are unevenly sampled and often taxonomically biased. A fictional ecosystem can use Earth-informed constraints without reproducing Earth's exact genomic histories.

## 19. Research limits and unresolved questions

- The global relationship between genetic diversity and range shifts is taxon- and climate-velocity-dependent.
- Central–marginal genetic diversity patterns are not universal.
- Landscape-genetic inference can be confounded by spatial sampling and history.
- Adaptive introgression is plausible but functionally validated climate examples remain limited.
- Phylogenetic metrics alone cannot reliably identify community assembly mechanisms.
- Plasticity and epigenetic inheritance differ greatly among taxa and require careful timescale assumptions.
- Evolutionary rescue is limited by demographic collapse, genetic architecture and environmental change rate.
- Coevolution can stabilize, destabilize or redirect interactions depending on network context.
- Macroevolutionary models must propagate uncertainty in paleogeography, fossils and phylogenies.
- Explicit genome simulation is not justified for every species in a real-time game.

## 20. Sources

1. “Genetic Diversity Impacts Climate-Induced Species Range Shifts” (2026), Ecology Letters. https://doi.org/10.1111/ele.70345
2. “Evolution of species’ range and niche in changing environments” (2026), PNAS. https://pmc.ncbi.nlm.nih.gov/articles/PMC13167760/
3. Leroy & Heuertz (2026), “Adaptive Introgression in the Context of Climate Adaptation,” Molecular Ecology. https://doi.org/10.1111/mec.70333
4. “What has population genomics told us about the dynamics of selection and plant adaptation?” (2026), Molecular Biology and Evolution. https://doi.org/10.1093/molbev/msag171
5. Wade & Carter (2026), “The Importance and Rarity of Spatial Replication in Landscape Genetics.” https://doi.org/10.1007/s40823-026-00113-7
6. “Twenty-Year Progress in Landscape Genetics of Tetrapods” (2026). https://doi.org/10.1002/ece3.74145
7. “Spatial Patterns of Intraspecific Genetic Diversity Follow no General Rule Across Climatic and Geographic Gradients” (2026), Molecular Ecology. https://doi.org/10.1111/mec.70321
8. Fruet et al. (2026), “Environment heterogeneity creates fast amplifiers of natural selection in graph-structured populations,” Nature Communications. https://doi.org/10.1038/s41467-026-72784-z
9. Christie, Fitzpatrick & Searle (2026), “Which rescue to the rescue? Disentangling demographic, evolutionary, and genetic rescue,” Trends in Ecology & Evolution. https://doi.org/10.1016/j.tree.2026.08.010
10. Baiotto & Guzman (2025), “Maintaining Local Adaptation Is Key for Evolutionary Rescue and Long-Term Persistence of Populations Experiencing Habitat Loss and a Changing Environment,” Evolutionary Applications. https://doi.org/10.1111/eva.70081
11. “Hybridization mitigates climate change risk in mountainous birds” (2025), Nature Climate Change. https://www.nature.com/articles/s41558-025-02485-w
12. Marques (2026), “Species hybridization belongs on the climate change agenda,” Nature Climate Change. https://www.nature.com/articles/s41558-026-02780-0
13. Kasprzyk et al. (2026), “Mechanisms of Community Assembly through the Lens of Phylogenetic Diversity: A Critical Reappraisal,” Systematic Biology. https://doi.org/10.1093/sysbio/syaf062
14. Jäger, Schurr & Allhoff (2025), “From friend to foe and back: coevolutionary transitions in the mutualism-antagonism continuum,” Proceedings of the Royal Society B. https://doi.org/10.1098/rspb.2024.2326
15. Pedraza, Gawecka & Bascompte (2025), “Coevolution increases robustness to extinctions in mutualistic but not exploitative communities,” Ecology. https://doi.org/10.1002/ecy.70044
16. “Patterns and effects of gene flow on adaptation across spatial scales: implications for management” (2024), Journal of Evolutionary Biology. https://doi.org/10.1093/jeb/voae064
17. “Integrating Earth history into phylogenetic diversification models” (2026), Trends in Ecology & Evolution. https://doi.org/10.1016/j.tree.2026.04.019
18. McPeek (2025), “The Evolutionary Ecology of Species Interactions: Shared Mechanisms of Natural Selection and Population Regulation,” Annual Review of Ecology, Evolution, and Systematics. https://doi.org/10.1146/annurev-ecolsys-102723-044137
19. Aitken, Jordan & Tumas (2024), “Conserving Evolutionary Potential: Combining Landscape Genomics with Established Methods to Inform Plant Conservation,” Annual Review of Plant Biology. https://doi.org/10.1146/annurev-arplant-070523-044239
20. “Phylogenetic Insights into Diversification” (2024), Annual Review of Ecology, Evolution, and Systematics. https://doi.org/10.1146/annurev-ecolsys-102722-020508

## 21. Seedrift-specific conclusion

The biogeography system should eventually represent not just which species occupy a region, but how populations differ, exchange successful breeders, adapt to local conditions and alter their ecological partners. The most defensible progression is to begin with trait distributions and population-level variation summaries, then add local adaptation and plasticity for selected taxa, and only later introduce explicit loci, hybridization and lineage splitting for focal species.

This preserves the causal chain:

**landscape and climate → dispersal and gene flow → population variation → selection and plasticity → demographic performance → ecological interactions → habitat feedback → future landscape and evolutionary opportunity.**

That chain can produce persistent regional differences, range-edge adaptation, corridor-dependent rescue, maladaptive gene swamping, hybrid zones, coevolutionary shifts and long-term lineage divergence. It should be implemented only after spatial identity, population accounting and active/dormant reconciliation are reliable. This is a research document, not evidence that these systems have been implemented or tested.
