# Seedrift research: life-history evolution, reproduction, dispersal, dormancy, senescence, and ecological succession

**Date:** 2026-12-02  
**Scope:** Integrated synthesis of life-history theory from reproductive systems and offspring investment through dispersal, dormancy, development, survival, ageing, death, population persistence, disturbance response, regeneration, and ecosystem succession.  
**Repository target:** `feature/biome-ground-cover-instancing`  
**Status:** Research and architecture proposal only. No runtime implementation, tests, parser checks, audits, or gameplay validation are claimed.

---

## 1. Executive synthesis

An organism's life history is not a collection of independent traits. It is an interdependent schedule of survival, growth, maturation, reproduction, offspring provisioning, dispersal, dormancy, and death. Each stage changes the number and condition of individuals entering later stages. The environment changes the value of each schedule, and the organisms produced by those schedules change the environment through consumption, competition, engineering, and nutrient return. Life history therefore connects evolutionary genetics, physiology, demography, behavior, landscape ecology, disturbance, and ecosystem succession.

The familiar fast–slow life-history continuum is useful as a broad comparative heuristic, but it is not a universal axis or a reliable substitute for mechanism. Growth, survival, age at maturity, fecundity, body size, offspring size, parental care, lifespan, dispersal, and dormancy can covary differently across taxa and environments. A 2023 meta-analysis of genetic correlations among life-history traits found that expected genetic trade-offs were not consistently supported: survival showed positive genetic correlations with other traits overall, and many non-survival trait pairs lacked detectable correlations. Seedrift should not hard-code a universal “reproduction versus longevity” slider. Trade-offs need to emerge from resource budgets, physiological constraints, age-specific selection, ecological conditions, and inherited architecture.

Reproductive systems are diverse. Asexual reproduction can be effective in stable or colonizing contexts, while sex and recombination can help break down linkage disequilibria, reduce selective interference, and increase the efficacy of selection. But recombination can also disrupt favorable gene combinations. Mating systems, sex allocation, sex ratios, sexual selection, parental care, and offspring survival form demographic feedbacks. The 2026 demographic-feedback review of adult sex ratio emphasizes that survival, maturation, mating opportunities, care, and population structure recursively influence one another. A mating system is not just a fixed species attribute; it can be a state-dependent population strategy.

Reproduction does not end when offspring are produced. Propagules must be transported, encounter suitable habitat, survive establishment, and eventually reproduce. Dispersal is a sequence of stages: departure, transport, deposition, post-dispersal movement, establishment, and recruitment. A 2025 synthesis reframes seed dispersal as a multiphase process involving both abiotic and biotic vectors. Animals that move seeds can be critical ecosystem functions; their decline can reduce plant gene flow, colonization, biodiversity, and ecosystem recovery. Dispersal distance alone is not enough: direction, vector reliability, habitat filtering, density dependence, and post-arrival survival matter.

Dormancy is a reversible state of reduced activity or delayed development that allows organisms or propagules to persist through unfavorable conditions. It occurs across the tree of life and can buffer environmental variability, preserve lineages through disturbance, facilitate dispersal, and alter the tempo of evolution. It is not equivalent to death, low activity, or mere absence from the active simulation. Dormancy has entry cues, maintenance costs, survival hazards, exit cues, and stage-specific consequences. Bet-hedging can distribute reproductive effort across time or conditions, but not every form of dormancy is adaptive risk spreading.

Ageing and senescence are also diverse. Classical evolutionary explanations include mutation accumulation, antagonistic pleiotropy, and disposable soma; their relative importance and physiological expression vary by taxon and ecological context. Natural selection often weakens with age, allowing late-acting deleterious effects to persist and early-life benefits to be favored despite later costs. But ageing is not uniform across all organisms: some lineages show negligible or unusual senescence, modular organisms can replace parts, and survival schedules differ radically. Seedrift should model age-specific survival and reproduction rather than force every lineage through the same ageing curve.

After death or disturbance, ecosystems do not simply reset. Succession is a contingent trajectory shaped by disturbance severity, surviving organisms, propagule supply, soil and sediment legacies, nutrient availability, climate, herbivory, facilitation, competition, and dispersal. Disturbance theory distinguishes functional response direction, thresholds, disturbance–succession interactions, and diversity–stability relationships. Fire is a particularly clear example: resprouting, serotiny, seed banks, bark traits, and recruitment windows are shaped by fire frequency and other environmental conditions. If fire regimes change faster than plant populations can adapt or disperse, trait–environment mismatches can grow.

For Seedrift, the central design principle is to simulate **life-cycle transitions and cohort demography as causal processes**, not as isolated stats or one-off reproduction events. The system should connect lineage inheritance to age/stage structure, reproduction, propagule fate, dormancy, dispersal, establishment, mortality, disturbance, and succession. It should support multiple reproductive modes, variable life cycles, failed recruitment, delayed recovery, ecological memory, and alternative post-disturbance states. It must not assume that all species maximize offspring number, that every population follows a fast–slow axis, or that ecosystems inevitably return to a prior state.

## 2. Scope and conceptual foundations

### 2.1 Life history as a schedule of vital rates

A life history is the timing and allocation of events that affect survival and reproduction. Core traits include:
- age or size at maturation;
- growth and development rates;
- age- or stage-specific survival;
- fecundity and reproductive frequency;
- offspring size, number, and provisioning;
- parental care and social investment;
- dispersal timing and distance;
- dormancy, diapause, and seasonal arrest;
- senescence and post-reproductive survival;
- life-cycle complexity and alternation among forms.

These traits interact through physiology and ecology. A large propagule may have better establishment prospects but cost the parent more resources. Early maturation may increase the chance of reproducing before mortality but reduce adult size or later fecundity. Parental care can improve offspring survival while reducing future reproduction or increasing adult exposure. Dormancy can survive bad years but delay reproduction and incur maintenance or lost-opportunity costs.

### 2.2 Demography versus evolutionary mechanism

Demography describes population change through births, deaths, maturation, and movement. Evolution changes heritable trait distributions across generations. These are coupled but not interchangeable.

A population can change its age structure without genetic evolution. A lineage can evolve a new maturation schedule even if current population growth is temporarily negative. Plastic responses can change phenotype within an individual's lifetime without changing allele frequencies. Seedrift must maintain separate state for:
- current population structure;
- individual or cohort phenotype;
- inherited trait distributions;
- environmental response norms;
- evolutionary change across generations.

### 2.3 Evidence and model discipline

This document distinguishes established comparative patterns, mechanistic hypotheses, unresolved debates, and proposed simulation abstractions. A model that reproduces a qualitative pattern is not automatically a validated biological model. The system should track parameter provenance and avoid false precision where data are sparse.

## 3. Life-history theory: allocation, trade-offs, and heterogeneity

### 3.1 The resource-allocation problem

Organisms allocate finite resources among maintenance, growth, storage, defense, reproduction, parental investment, movement, and repair. Resource limitation is important but not sufficient to explain all life-history correlations. Physiological constraints, developmental architecture, ecological mortality, genetic covariance, and environmental variation can all shape trait combinations.

A conceptual energy budget is:

\[
A(t)=M(t)+G(t)+R(t)+D(t)+S(t)+P(t)
\]

where assimilated energy \(A\) is allocated to maintenance \(M\), growth \(G\), reproduction \(R\), defense/repair \(D\), storage \(S\), and parental investment \(P\). This is an accounting framework; the categories overlap physiologically and should be defined carefully in an implementation. Allocation fractions should sum to available energy after assimilation losses, not to gross food intake.

A trait may increase one allocation pathway without a simple one-for-one decrease in another if the organism changes foraging, assimilation efficiency, body size, or habitat use. Seedrift should not impose an arbitrary fixed pie unless the underlying resource budget supports it.

### 3.2 Fast–slow continua and their limits

Fast–slow descriptions often contrast early maturation, high reproductive output, short generation time, and shorter lifespan with delayed maturation, lower reproductive rate, and longer lifespan. This can be useful in comparative ecology, but empirical trait combinations are multidimensional. Survival, growth, body size, fertility, maturation, and behavior may not form one common axis across all clades.

The 2023 meta-analysis of genetic correlations across key life-history traits reported an overall positive genetic correlation between survival and several other traits, and no general evidence for genetic correlations among non-survival trait pairs. This cautions against assuming universal genetic trade-offs. In Seedrift, trade-offs should arise from explicit mechanisms or documented lineage constraints, not from a global fast/slow parameter.

### 3.3 Age-specific reproductive value

An individual's contribution to future generations depends on its age, survival prospects, and expected future reproduction. A young adult and an old adult with the same current fecundity may have different future reproductive value. Age-specific selection is central to the evolution of senescence and reproductive schedules.

A discrete age-structured population can be represented by a Leslie matrix:

\[
\mathbf{n}_{t+1}=\mathbf{L}\mathbf{n}_t
\]

where age-specific survival probabilities occupy the subdiagonal and fecundities occupy the first row. For stage-structured organisms, a Lefkovitch matrix allows transitions among stages without requiring a strict age sequence. These models are useful because many organisms are better described by size or stage than by chronological age.

### 3.4 Stage structure and size dependence

Plants, fungi, modular animals, and many invertebrates do not map cleanly onto a simple age sequence. Size, developmental stage, colony size, physiological condition, and environmental state can better predict reproduction and mortality.

A stage-structured model should track:
- stage identity and transition conditions;
- stage-specific survival;
- growth or size transition probabilities;
- stage-specific reproduction;
- environmental dependence;
- dormancy or resting states;
- reproductive maturity independent of chronological age where appropriate.

For Seedrift, stage structure is often preferable to exact individual age for distant populations. Individual age should be retained for nearby actors where visible aging, behavior, or reproduction matters.

## 4. Reproductive systems and genetic transmission

### 4.1 Asexual reproduction

Asexual reproduction can enable rapid population growth, preserve successful genotype combinations, and allow colonization from a single propagule. It can also reduce the generation of new combinations and increase vulnerability to accumulating deleterious mutations or rapidly changing environments, depending on population structure and genetic mechanisms.

Asexual reproduction is not synonymous with clonal identity forever. Mutation, gene conversion, horizontal gene transfer, and other processes can generate variation. Some lineages alternate sexual and asexual phases. Some plants reproduce vegetatively while also producing seeds.

Seedrift should represent reproductive mode as a life-cycle property that can be conditional or alternating, not as an immutable species-wide binary.

### 4.2 Sex and recombination

Sexual reproduction and recombination create new genetic combinations. Experimental evolution work reviewed in 2025 shows that meiosis and crossing-over can reduce selective interference and increase the efficacy of selection under particular conditions, while recombination can also disrupt favorable allelic combinations. The adaptive value depends on linkage, selection, population size, environmental change, and genetic architecture.

A simplified recombination operator should:
- preserve alleles according to a defined inheritance system;
- allow recombination to break linkage;
- avoid creating arbitrary novel alleles without mutation;
- model segregation and inheritance consistently;
- retain the possibility that recombination is neutral or harmful in some contexts.

For Seedrift's current scope, a trait-distribution model may be sufficient; a detailed chromosome simulator is not required unless genetics becomes a core gameplay feature.

### 4.3 Mating systems

Mating systems describe patterns of mating and fertilization: selfing, outcrossing, monogamy, polygyny, polyandry, promiscuity, sequential mating, and other systems. These terms do not apply identically to all plants, animals, fungi, and microbes. A coherent comparative framework must distinguish self-fertilization from partner pairing and from social organization.

The 2025 comparative perspectives review argues that plant and animal mating-system concepts have often been studied separately, limiting cross-taxon synthesis. Seedrift should model functional mechanisms (selfing rate, mate encounter, compatibility, fertilization success, partner retention, and reproductive investment) rather than force all lineages into an animal-style sex-role model.

### 4.4 Sex allocation and sex ratios

Sex allocation is the distribution of reproductive investment among sexual functions or offspring sex classes. Sex ratio can be influenced by genetics, environmental conditions, maternal effects, social context, differential survival, and mating systems. A sex ratio observed among adults is not necessarily the sex ratio at conception or birth.

A 2026 review links adult sex ratio to survival, maturation, mating opportunities, parental care, and sexual dimorphism through recursive demographic feedbacks. This suggests that reproductive strategies should respond to actual population composition and not only to inherited labels.

In simulation, distinguish:
- primary sex ratio at conception or propagule formation;
- sex ratio at birth or emergence;
- juvenile sex-specific survival;
- adult sex ratio;
- reproductive sex allocation;
- effective mating availability.

Do not use a single sex-ratio variable for all stages.

### 4.5 Sexual selection and mate choice

Sexual selection can arise from competition for mates, mate choice, sperm competition, gamete competition, or differential parental investment. Traits favored by sexual selection can have survival costs, but not always. Ornamentation, signals, courtship, weaponry, display behavior, and mate choice evolve in specific ecological and sensory contexts.

A useful simulation should only model sexual selection where reproductive interactions are visible or ecologically meaningful. It should connect display traits to sensory detection, resource costs, predation risk, mate availability, and reproductive success. Do not assume that all species have two sexes, conspicuous courtship, or strong sexual dimorphism.

### 4.6 Parental care and offspring investment

Parental care includes provisioning, protection, incubation, transport, teaching, grooming, and environmental modification. It has evolved repeatedly and can involve one parent, both parents, alloparents, or cooperative groups. A 2025/2026 review identifies a conserved molecular network associated with parenting and sociality across independent lineages, but shared molecular components do not imply identical social systems.

Care should be modeled as a conditional allocation:
- benefit to offspring survival, growth, or learning;
- cost to parent survival, future reproduction, or foraging;
- dependence on offspring vulnerability;
- ecological risk during care;
- availability of helpers or cooperative partners;
- mating system and sex-specific investment;
- environmental predictability and resource availability.

Care can change the population's age structure and adult sex ratio, which in turn changes mating opportunities and future care. This is a feedback, not a one-way trait effect.

## 5. Reproductive schedules: iteroparity, semelparity, and life-cycle diversity

### 5.1 Iteroparity and semelparity

Iteroparous organisms reproduce repeatedly across life; semelparous organisms reproduce once before death. These are endpoints of a continuum, and the timing and concentration of reproductive effort vary. Semelparity can be favored when future survival or future reproductive opportunities are low relative to current reproduction, but it is not universally advantageous.

A 2026 review of semelparity in animals synthesizes demographic and allocation explanations and reports that semelparity is recorded in a small fraction of named metazoan species, with explanations proposed for a subset. The lesson is not to treat semelparity as a default fast strategy. It is a specialized schedule associated with particular life-history and mortality conditions.

### 5.2 Reproductive frequency and clutch/litter size

The number of offspring per event interacts with offspring size, parental care, food availability, predation, and recruitment conditions. More offspring can increase the probability that at least some survive, but can also intensify sibling competition and reduce provisioning. Larger offspring may have greater reserves or competitive ability but cost more to produce.

A simple allocation model can define total reproductive investment \(R\), offspring number \(N\), and per-offspring investment \(m\):

\[
R=N\,m
\]

Real systems include nonlinear production costs and parental-care effects. Seedrift should make survival depend on offspring condition and environment, not simply on offspring count.

### 5.3 Reproductive timing and environmental cues

Reproduction may be seasonal, episodic, continuous, synchronized, or triggered by rainfall, temperature, photoperiod, food pulses, tides, or social cues. Environmental timing can synchronize populations and create recruitment pulses. It can also produce mismatches when climate cues shift.

A reproductive timing profile should distinguish:
- inherited seasonal sensitivity;
- current physiological readiness;
- environmental cue reliability;
- resource state;
- social or density cues;
- actual reproductive success.

This allows phenological mismatch to emerge when the timing of reproduction no longer aligns with food, pollinators, host species, or favorable conditions.

### 5.4 Alternation of generations and complex life cycles

Many organisms pass through distinct life stages with different morphology, habitat, diet, or reproductive mode. Plants can alternate gametophyte and sporophyte generations; cnidarians can alternate polyp and medusa forms; parasites may require multiple hosts; amphibians transform from aquatic larvae to terrestrial adults.

A complex life cycle can exploit different resources or habitats at different stages, but it creates dependencies and bottlenecks. The survival of one stage may determine population persistence even if another stage is abundant.

Seedrift should model stage-specific habitats and transition probabilities. A population should not be considered viable merely because its adult stage is present if it cannot reproduce or recruit the next generation.

## 6. Dispersal: from propagule production to successful recruitment

### 6.1 Dispersal is multiphase

Dispersal is not just a distance value. A propagule must be produced, released, transported, deposited, potentially moved again, survive local conditions, establish, and enter the reproducing population. The 2025 seed-dispersal review explicitly reframes dispersal as a multiphase process involving interacting abiotic and biotic vectors.

A useful chain is:

\[
\text{production}\rightarrow\text{release}\rightarrow\text{transport}\rightarrow\text{deposition}\rightarrow\text{establishment}\rightarrow\text{recruitment}
\]

Each transition can have distinct probabilities and environmental drivers. Wind dispersal may depend on seed morphology, height, turbulence, and canopy structure. Water dispersal depends on buoyancy, current, salinity, and shoreline deposition. Animal dispersal depends on encounter, ingestion or attachment, movement, retention time, and deposition location.

### 6.2 Dispersal kernels

A dispersal kernel describes the probability distribution of displacement from a source. It may be heavy-tailed, anisotropic, environment-dependent, and multi-modal. A Gaussian kernel is convenient but can underrepresent rare long-distance events that are important for colonization.

For a simplified isotropic kernel:

\[
K(r)=\frac{1}{2\pi\sigma^2}\exp\left(-\frac{r^2}{2\sigma^2}\right)
\]

This is only one option. Wind and water produce directional kernels; animal vectors create movement-linked deposition; ballistic dispersal can have bounded range; rare long-distance transport may require a mixture distribution.

Seedrift should parameterize dispersal by vector, trait, and habitat, not only by species identity. Use deterministic sampling keyed by lineage, propagule, and region to preserve reproducibility.

### 6.3 Dispersal versus establishment

Arrival does not guarantee colonization. Establishment depends on environmental suitability, competition, predation, mutualists, substrate, disturbance, propagule condition, and local population density. A habitat can be physically accessible but biologically unsuitable.

A useful recruitment expression is:

\[
R_{i,j}=P_{release}\,P_{transport,j}\,P_{deposit,j}\,P_{establish,j}\,P_{mature,j}
\]

for lineage \(i\) arriving in destination habitat \(j\). This product is a conceptual decomposition; dependencies among stages should be retained where important.

### 6.4 Biotic vectors and mutualistic networks

Animals disperse seeds and other propagules through ingestion, caching, external attachment, and transport. Dispersal mutualisms link animal movement to plant reproduction and landscape connectivity. The 2025 review of global seed-disperser decline finds that loss of disperser abundance and trait diversity can reduce dispersal functions and affect biodiversity, ecosystem functioning, and recovery.

For Seedrift, dispersal networks should represent vector specificity and redundancy:
- one animal may disperse many plant lineages;
- one plant may depend on several vectors;
- some vectors may provide long-distance transport while others provide local deposition;
- dispersal service can collapse when a key vector disappears;
- alternative vectors may partially compensate but not necessarily reproduce the same spatial pattern.

### 6.5 Landscape resistance and corridors

Dispersal occurs across heterogeneous landscapes. Barriers, corridors, stepping stones, currents, wind fields, topography, vegetation structure, and habitat patches alter movement. The same species may have different dispersal success across different terrain and biome configurations.

Link dispersal to the spatial-genomics research: ecological movement affects gene flow, but successful gene flow additionally requires survival and reproduction after movement. A dispersal corridor is not automatically a genetic corridor.

### 6.6 Dispersal syndromes and trade-offs

Dispersal traits can trade off with propagule reserves, defense, dormancy, and local retention. Small lightweight seeds may travel farther but have fewer reserves; large propagules may establish better locally; animal-dispersed fruits invest in rewards and structures; spores may be numerous and small but face strong deposition uncertainty.

Do not infer dispersal distance directly from visual morphology alone. Use functional trait combinations and environmental transport.

## 7. Dormancy, diapause, and bet-hedging

### 7.1 Definition and biological scope

Dormancy is a reversible state of reduced activity or delayed development that increases persistence under unfavorable conditions. It occurs in microbes, seeds, spores, cysts, eggs, larvae, adults, and other life stages. Diapause is a regulated developmental arrest, often cued by seasonal or predictable environmental signals; quiescence is more directly imposed by immediate unfavorable conditions. Definitions vary across taxa, so Seedrift should store mechanism and trigger rather than rely on one universal label.

A 2025 review argues that dormancy is widespread across life's history and may have contributed to persistence through early planetary instability, stochastic population dynamics, dispersal, and adaptive radiations. These broad evolutionary implications remain partly hypothesis-driven, but dormancy's ecological importance is well established.

### 7.2 Entry, maintenance, and exit

A dormancy profile should include:
- entry cues and developmental windows;
- minimum induction threshold;
- metabolic suppression and maintenance costs;
- stored energy or protective structures;
- environmental hazard tolerance;
- time-dependent viability loss;
- exit cues and response delay;
- post-dormancy recovery costs;
- effects on reproduction and developmental state.

Dormancy is not free storage. Some propagules remain viable for long periods, while others lose viability quickly. Exit may require a cue sequence; premature germination or emergence can be lethal.

### 7.3 Seed banks and propagule banks

Soil seed banks store viable seeds across time. Similar propagule banks occur in aquatic systems and microbial communities. Banks can buffer populations against unfavorable years and create delayed recruitment after disturbance. They also alter community assembly: species with persistent banks may reappear after aboveground populations disappear.

A seed-bank model should track:
- viable propagule abundance by age or condition class;
- burial depth and substrate;
- dormancy status;
- germination cues;
- mortality and decay;
- predation and pathogens;
- disturbance exposure;
- seedling establishment probability.

A single “seed bank present” flag loses the dynamics that make the bank ecologically important.

### 7.4 Bet-hedging

Bet-hedging reduces variance in reproductive success across uncertain environments, potentially at the cost of lower expected success in any one favorable environment. Temporal bet-hedging can spread germination or reproduction across years; spatial bet-hedging can distribute propagules across habitats; diversified offspring phenotypes can reduce correlated failure.

Bet-hedging is not identical to plasticity. Plasticity responds to cues; bet-hedging may maintain variation when cues are unreliable or future conditions are unpredictable. A model should include cue reliability and environmental autocorrelation.

### 7.5 Dormancy and disturbance survival

Dormant propagules can survive fire, drought, freezing, flooding, anoxia, or resource scarcity, but tolerance is mechanism- and intensity-dependent. Fire can destroy shallow seeds while stimulating germination in others; flooding can transport or bury propagules; drought can preserve some seeds while killing others. Dormancy should not grant blanket immunity to disturbance.

### 7.6 Dormancy and Seedrift's active/dormant simulation

The repository already has dormant-fauna records and regional coarse physiology. These are not equivalent to biological dormancy. Dormant simulation means the engine reduces active-agent processing while preserving a coarse representation of an entity. Biological dormancy is a physiological/developmental state with entry cues, costs, viability, and reactivation effects.

The architecture should keep separate fields for:
- simulation residency: active actor, dormant proxy, aggregate cohort;
- biological state: active, quiescent, diapause, resting propagule, hibernating, aestivating, etc.

Conflating them would cause false biological effects when an actor is merely unloaded or far from the player.

## 8. Growth, maturation, survival, and mortality

### 8.1 Growth trajectories

Growth can be determinate or indeterminate, continuous or pulsed, seasonal or resource-triggered. Growth depends on assimilation, temperature, water, oxygen, nutrients, competition, and developmental constraints. Body size influences metabolism, predation risk, movement, fecundity, and habitat use.

A simple von Bertalanffy growth curve can describe some size trajectories:

\[
L(t)=L_{\infty}\left(1-e^{-k(t-t_0)}\right)
\]

It is not universal and should not be used for all organisms. Plants, modular colonies, fungi, and organisms with metamorphosis need different models.

### 8.2 Maturation and reproductive onset

Maturation may depend on age, size, energy reserves, social status, seasonal cues, or developmental thresholds. A size threshold can be more realistic than fixed age for some taxa; other taxa have strong age-dependent maturation.

The simulation should distinguish:
- physiological maturity;
- reproductive opportunity;
- successful mating/fertilization;
- realized fecundity;
- viable offspring production.

A mature individual may fail to reproduce because of mate limitation, incompatible gametes, environmental stress, or lack of resources.

### 8.3 Mortality as a hazard function

Mortality varies by age, stage, condition, environment, and cause. A hazard function \(h(a)\) describes instantaneous mortality risk conditional on survival to age \(a\). It can be constant, increasing, decreasing, or non-monotonic.

\[
S(a)=\exp\left(-\int_0^a h(u)\,du\right)
\]

where \(S(a)\) is survival probability to age \(a\). This makes clear that survival curves and mortality schedules should be represented explicitly rather than inferred from a single lifespan number.

Causes can include predation, starvation, disease, environmental extremes, accidents, competition, senescence, and reproductive costs. Cause-specific mortality is useful when it drives different selection pressures or ecosystem consequences.

## 9. Senescence and the evolution of ageing

### 9.1 Mutation accumulation

Mutation accumulation theory proposes that deleterious mutations with effects late in life can persist because selection is weaker at older ages, when fewer individuals survive and future reproductive value is reduced. This does not mean all late-life mutations are neutral or that senescence is always inevitable in the same form.

### 9.2 Antagonistic pleiotropy

Antagonistic pleiotropy occurs when genetic variants have beneficial effects early in life but harmful effects later. Such variants can be favored if early benefits outweigh later costs in the relevant environment and age structure. This connects ageing to developmental networks and physiological integration: a pathway that promotes early growth or reproduction may have late-life consequences.

### 9.3 Disposable soma and maintenance allocation

Disposable soma theory emphasizes resource allocation between reproduction and bodily maintenance. Organisms cannot invest unlimited resources in repair, defense, and longevity while also maximizing growth and reproduction. The strength of this constraint varies with ecology and physiology; it is not a universal fixed trade-off.

A unified 2024 framework connects genetic theories with physiological models, showing why genetic causes and physiological mechanisms should be studied together. Seedrift should therefore not model senescence as a generic timer. It should connect age-specific genetic effects, repair capacity, physiological damage, resource allocation, and environmental hazard.

### 9.4 Variation in ageing across life

Some organisms show strong age-related increases in mortality and declines in fertility; others show weak, negligible, or unusual senescence. Modular organisms can replace parts or continue growth; clonal colonies can distribute risk across modules; some organisms have life cycles in which reproductive death is common; others can reproduce repeatedly.

A lineage-specific ageing profile should include:
- age- or stage-specific mortality;
- age-specific fecundity;
- maintenance and repair capacity;
- damage accumulation and recovery;
- reproductive senescence;
- modular renewal or regeneration;
- environmental effects on hazard;
- post-reproductive survival and care where relevant.

### 9.5 Ageing and ecological context

Extrinsic mortality can alter the strength of selection on late-life survival, but the relationship is not always simple. Food availability, population density, mortality source, age-specific risk, reproductive costs, and life-history architecture interact. Comparative studies include exceptions to classical predictions.

A 2026 review of evolutionary genetics of ageing highlights the weakening of selection across adulthood and the broad genetic basis of lifespan variation. Seedrift should allow ecological changes to shift age-specific selection without forcing a monotonic inverse relationship between external mortality and lifespan.

### 9.6 Death, decomposition, and nutrient return

Death is an ecological transition. Biomass enters detrital pathways, scavengers, decomposers, pathogens, and nutrient cycles. Decomposition depends on tissue chemistry, body size, temperature, moisture, oxygen, substrate, scavenger access, and microbial communities.

A death event should therefore create a detrital input or transfer biomass to an existing decomposition pool, rather than simply delete an entity. For performance, distant deaths can be aggregated by region and functional class. Nutrient return should be conserved and delayed according to decomposition dynamics.

## 10. Disturbance ecology and succession

### 10.1 Disturbance as a regime

A disturbance regime includes type, frequency, intensity, severity, spatial extent, seasonality, predictability, and interactions with other disturbances. Fire, drought, flood, storms, volcanism, grazing, disease, landslides, and human-like resource extraction can produce very different ecological outcomes.

Disturbance should not be modeled as a single damage percentage. The same event can kill aboveground biomass while leaving roots, seed banks, soil structure, microbial communities, or refugia intact.

### 10.2 Functional responses and thresholds

The 2024 disturbance-theory primer emphasizes directionality of ecosystem functional response, functional thresholds, disturbance–succession interactions, and diversity–functional stability relationships. These concepts caution against assuming that all ecosystems recover along a single linear path.

A disturbance can:
- reduce biomass but preserve function;
- change species composition without major functional loss;
- alter nutrient cycling or hydrology disproportionately;
- push a system past a recruitment or structural threshold;
- trigger a transition to a different stable or persistent state.

### 10.3 Primary and secondary succession

Primary succession begins where soil or established biological communities are absent or severely limited, such as new lava or newly exposed substrate. Secondary succession follows disturbance where some biological and soil legacies remain. The distinction is not absolute; disturbances create gradients of surviving legacies.

Succession depends on:
- surviving organisms and propagules;
- soil or sediment development;
- nutrient availability;
- physical substrate and microclimate;
- colonization and dispersal;
- facilitation, competition, and inhibition;
- herbivory and pathogens;
- disturbance recurrence;
- climate and hydrology.

### 10.4 Facilitation, inhibition, and tolerance

Classical succession models distinguish facilitation (early colonists improve conditions for later species), inhibition (early colonists prevent later establishment), and tolerance (later species can establish and persist under conditions created by earlier species without requiring facilitation). Real ecosystems combine these mechanisms.

For Seedrift, species should alter establishment probabilities through specific mechanisms: shade, soil stabilization, nitrogen fixation, water retention, allelopathy, resource depletion, structural refuge, or substrate modification. Do not assign each species a generic succession role.

### 10.5 Ecological memory and legacies

Ecological memory is carried by living organisms, dormant propagules, soil organic matter, nutrients, microbial communities, hydrological structure, deadwood, reef frameworks, sediment layers, and landscape configuration. These legacies affect recovery after disturbance.

Represent memory in multiple state variables:
- viable seed/propagule banks;
- surviving roots and resprouting organs;
- soil organic matter and nutrient pools;
- microbial community functional capacity;
- structural habitat and dead biomass;
- hydrological pathways;
- refugia and nearby source populations.

A single “recovery memory” scalar cannot represent all these mechanisms.

### 10.6 Alternative stable states and hysteresis

Some ecosystems can persist in alternative configurations under similar external conditions because feedbacks reinforce each state. A tropical ecosystem literature review in 2025 documents the use of alternative stable states, tipping points, hysteresis, and alternative pathways, while also illustrating the need for careful definitions and empirical support.

A model should not label every abrupt transition a tipping point. Evidence for alternative stable states requires more than a sudden change; persistent feedbacks and path dependence must be demonstrated or explicitly assumed. Seedrift can implement candidate state transitions only where a mechanistic feedback is defined.

## 11. Fire ecology as an integrated case study

### 11.1 Fire regime and plant traits

Fire response depends on frequency, intensity, severity, season, and spatial pattern. Plant traits include bark thickness, resprouting ability, bud protection, serotiny, seed-bank persistence, germination cues, growth rate, and reproductive maturity. Trait variation within species can provide raw material for adaptation.

A 2025 continental-scale analysis of roughly 10,000 Australian plant species found different relationships between fire frequency and resprouting across woody and herbaceous plants. A 2025 review argues that rapid shifts in fire regimes can create mismatches between plant traits and their environments, while existing intraspecific variation may enable adaptation. These results caution against a single universal fire-response syndrome.

### 11.2 Resprouting versus reseeding

Resprouters survive disturbance through protected buds, roots, lignotubers, or other structures. Reseeders rely on post-disturbance recruitment from seed banks or new seed production. These strategies have different costs and vulnerabilities. Resprouting may require investment in protected structures and reserves; reseeding may require sufficient seed production, dormancy, and favorable recruitment windows.

The strategies can coexist within species and communities. Some plants resprout and seed; some are obligate seeders; some depend on disturbance intervals that are neither too short nor too long.

### 11.3 Serotiny and delayed release

Serotiny stores seeds in structures that release them after environmental cues such as heat or drying. It can synchronize recruitment after fire, but only if the post-fire environment supports establishment and the interval between fires allows sufficient seed accumulation and maturation.

Seedrift should represent serotiny as a release mechanism with cue thresholds, storage capacity, viability decay, and dependence on fire regime—not as a generic “fire adaptation” trait.

### 11.4 Fire intervals and population failure

If fire recurs before plants reach reproductive maturity or replenish seed banks, populations can decline. If fire is too infrequent, some fire-dependent recruitment or habitat conditions may be lost. The relationship is species-specific and depends on fire severity, patchiness, refugia, and climate.

### 11.5 Fire and ecosystem feedback

Vegetation affects fuel amount and continuity; fuel influences fire behavior; fire changes vegetation composition and soil properties; post-fire recovery alters future fuel. This feedback can produce regime shifts. However, fuel accumulation is not the only determinant of fire: weather, ignition, topography, moisture, and suppression/management also matter.

A Seedrift fire system should connect fuel moisture and structure, weather, topography, ignition, spread, combustion, mortality, seed release, resprouting, erosion, and post-fire succession. It should not use fire as a purely visual event.

## 12. Other disturbance regimes and recovery pathways

### 12.1 Drought and heat extremes

Drought affects survival through water balance, hydraulic failure, carbon starvation, reproduction, and interactions with pests and fire. Heat can increase evaporative demand and alter developmental timing. Drought legacies may persist in damaged roots, reduced reserves, altered soil moisture, and changed community composition.

### 12.2 Flooding and hydrological disturbance

Floods can drown terrestrial organisms, transport propagules, deposit sediment, scour substrate, create wetlands, and alter nutrient cycles. The same flood may benefit flood-adapted species and damage others. Flood duration, depth, velocity, sediment load, season, and recurrence matter.

### 12.3 Storms and windthrow

Storms can remove canopy, create gaps, redistribute woody debris, alter light and microclimate, and change succession. Structural traits such as rooting depth, stem flexibility, crown architecture, and growth form influence vulnerability.

### 12.4 Volcanism and substrate reset

Volcanic disturbance ranges from ash deposition and gas exposure to lava burial and landscape creation. It can remove organisms, alter soil chemistry, create new substrate, and produce strong spatial gradients in recovery. This connects to Seedrift's planetary geology and hydrology research. Not every volcanic event resets the entire region; severity and refugia vary spatially.

### 12.5 Disease and consumer outbreaks

Disease and herbivore outbreaks can act as disturbances that selectively remove host or plant functional groups. Their effects depend on host density, genetic diversity, transmission, climate, and community composition. Disease can interact with drought, heat, and fragmentation to produce compound disturbance.

### 12.6 Compound and repeated disturbances

Repeated disturbances can have non-additive effects. A drought followed by fire may be more damaging than either alone; storms can increase fuel; fire can alter hydrology and erosion; disease can weaken plants before heat stress. Recovery from one event changes vulnerability to the next.

Seedrift should retain disturbance history and event intervals, not only current damage. Event sequences can be more important than individual event magnitude.

## 13. Succession, biodiversity, and ecosystem function

### 13.1 Species composition and functional recovery

Recovery of species richness does not guarantee recovery of ecosystem function. Different species can perform similar functions, and a small number of dominant species can maintain some fluxes while biodiversity remains reduced. Conversely, species with unique functions may be lost even when richness recovers.

Track:
- taxonomic composition;
- functional traits and guilds;
- trophic interactions;
- ecosystem fluxes;
- habitat structure;
- resilience and recovery time;
- lineage and genetic diversity where relevant.

### 13.2 Functional redundancy and response diversity

Functional redundancy describes overlap in ecological roles; response diversity describes differences in how species performing similar functions respond to disturbance. Both can contribute to resilience, but neither guarantees stability. A system with redundant species that all respond similarly to drought may still lose the function under severe drought.

### 13.3 Successional trade-offs

Early colonists may grow rapidly, disperse effectively, tolerate harsh conditions, and reproduce quickly. Later species may be better competitors under developed soils or shaded conditions. These are tendencies, not universal stages. Some ecosystems are maintained by recurrent disturbance, and late-successional species may not dominate under all climate regimes.

### 13.4 Recovery metrics

Resilience should be operationalized rather than treated as a vague label. Possible metrics include:
- resistance: magnitude of change during disturbance;
- recovery rate: speed of return toward a reference state;
- recovery completeness: degree of return;
- persistence: probability of avoiding collapse;
- functional recovery: restoration of selected ecosystem processes;
- compositional recovery: similarity to prior community;
- adaptive capacity: ability to reorganize under novel conditions.

A 2024 review/meta-analysis on disturbance resilience emphasizes the need for clearer metrics and notes relationships with connectivity, nutrients, and key ecosystem components. Seedrift should declare which metric is used in each system.

## 14. Integrated mathematical and computational abstractions

### 14.1 Stage-structured population model

For stage vector \(\mathbf{n}\):

\[
\mathbf{n}_{t+1}=\mathbf{A}(E_t,\mathbf{z})\mathbf{n}_t
\]

where \(E_t\) is environment and \(\mathbf{z}\) is inherited trait state. Matrix entries represent survival, growth, maturation, and reproduction. This supports life cycles with juvenile, adult, dormant, and reproductive stages.

### 14.2 Density dependence and recruitment

A simple recruitment function:

\[
B_t=\frac{b(E_t)N_t}{1+\alpha N_t}
\]

is a starting point, not a universal law. Resource limitation, mate limitation, Allee effects, predation, and habitat availability may produce different forms. Include Allee effects only when a mechanism such as mate-finding, cooperative defense, or pollination limitation is represented.

### 14.3 Dormancy transition

Let active and dormant cohorts be \(A_t\) and \(D_t\):

\[
A_{t+1}=s_A(E_t)(1-p_{in})A_t+p_{out}(E_t)s_D(E_t)D_t+R_t
\]

\[
D_{t+1}=s_A(E_t)p_{in}A_t+s_D(E_t)(1-p_{out})D_t
\]

where entry and exit probabilities depend on cues and physiological state. This is a cohort model; individual dormancy may need more detailed stage transitions.

### 14.4 Dispersal and spatial recruitment

For source region \(i\) and destination \(j\):

\[
N_{j,t+1}=\sum_i K_{ij}(E,\mathbf{z})B_{i,t}P_{establish,j}+S_{j,t}
\]

where \(K_{ij}\) is a dispersal kernel and \(S\) is local recruitment or vegetative spread. Ensure total propagule mass is accounted for: propagules that fail transport, are eaten, or land in unsuitable habitat should be assigned to explicit loss pathways.

### 14.5 Disturbance and succession state

Let ecosystem state vector \(\mathbf{x}\) include biomass, propagule banks, soil pools, habitat structure, and functional guilds:

\[
\frac{d\mathbf{x}}{dt}=\mathbf{F}(\mathbf{x},E,\mathbf{n})+\mathbf{D}(t)
\]

where \(\mathbf{D}(t)\) is a disturbance impulse or time-varying forcing. A disturbance should change different components by different mechanisms; it should not simply multiply all state variables by the same survival factor.

### 14.6 Evolutionary response

Heritable trait distribution changes through selection, drift, mutation, recombination, and migration. Demographic collapse reduces effective population size and can change the balance among these processes. Dispersal can rescue populations demographically or genetically, but the two forms of rescue should remain distinct.

## 15. Proposed Seedrift architecture

### 15.1 LifeHistoryProfile

Proposed fields:
- lineage identifier;
- stage definitions and transition rules;
- maturation thresholds;
- growth parameters;
- age/stage-specific survival and fecundity;
- reproductive mode and schedule;
- offspring number and investment;
- parental care and helper dependence;
- dormancy/diapause mechanisms;
- senescence and repair profile;
- uncertainty and provenance metadata.

### 15.2 ReproductiveStrategyProfile

- fertilization and compatibility system;
- selfing/outcrossing or asexual mode;
- mating encounter and success;
- sex allocation where relevant;
- mating-system parameters;
- reproductive timing cues;
- gamete/propagule investment;
- parental-care allocation;
- reproductive failure modes.

### 15.3 PropaguleProfile

- propagule type and developmental stage;
- reserve mass and protective structure;
- release mechanism;
- vector type and transport properties;
- dormancy and viability;
- germination/emergence cues;
- establishment requirements;
- mortality and predation susceptibility.

### 15.4 DispersalProfile

- vector-specific kernel;
- directional and environmental dependence;
- departure probability;
- transport survival;
- deposition distribution;
- post-deposition movement;
- establishment and recruitment filters;
- dependence on mutualistic dispersers.

### 15.5 DormancyProfile

- biological dormancy type;
- entry and exit cues;
- minimum and maximum duration;
- maintenance cost;
- survival hazard;
- viability decay;
- environmental tolerance;
- reactivation cost and delay;
- distinction from simulation residency.

### 15.6 SenescenceProfile

- age/stage-specific hazard;
- age-specific fecundity;
- repair and maintenance allocation;
- damage accumulation and recovery;
- reproductive senescence;
- modular renewal or regeneration;
- environmental modulation;
- post-reproductive survival/care.

### 15.7 DisturbanceRegimeProfile

- event types and recurrence;
- intensity, severity, extent, seasonality;
- spatial pattern and refugia;
- effects on aboveground and belowground components;
- effects on propagule banks and soil/sediment;
- interaction with prior disturbance;
- recovery and feedback parameters.

### 15.8 SuccessionMemoryProfile

- seed and propagule bank;
- surviving roots, spores, cysts, and dormant fauna;
- soil organic matter and nutrient pools;
- microbial functional groups;
- deadwood, reef, sediment, and substrate legacies;
- hydrological structure;
- nearby source populations;
- confidence and observation metadata.

## 16. Integration with existing Seedrift systems

### 16.1 RegionSimulation

Existing regional simulation has bounded fixed-step processing and coarse ecology. Life-history updates should be event-driven or generation/stage scheduled, not performed as detailed per-agent calculations every second. Regional cohorts should be updated within strict budgets.

### 16.2 Dormant fauna and active actors

Existing dormant-fauna storage is a simulation residency mechanism. Biological dormancy must be represented separately. A living dormant propagule may be stored as a biological cohort while the actor is not resident; an active actor may be physiologically dormant. These dimensions should not overwrite one another.

### 16.3 Atmosphere and hydrology

Reproduction, dormancy, and succession respond to temperature, water, oxygen, gases, and resource conditions. The current atmosphere and hydrology are approximations; integrate via bounded environment samples and explicit flux adapters. Do not let life-history code directly rewrite atmospheric concentrations.

### 16.4 Fauna, acoustics, and predation

Reproductive calls, courtship, parental defense, juvenile vulnerability, and dispersal movement may interact with acoustic and creature systems. These should be modeled only where gameplay or ecological effects justify them. Distant cohorts can use demographic rates rather than detailed mating and parenting agents.

### 16.5 Terrain, biomes, and fire

Terrain and biome fields define substrate and environmental context. Disturbance and succession need finer spatial memory than a biome label. Fire response should depend on vegetation functional traits, fuel, moisture, weather, topography, and post-fire recruitment—not just the current biome.

### 16.6 Save and persistence boundaries

Future life-history and succession state should be versioned, bounded, and deterministic. Save compact cohorts and event history summaries. Preserve backward compatibility and avoid destructive migrations. No save changes are made by this research.

## 17. Fidelity tiers and implementation order

**Tier 0 — Existing foundations:** seeded planet/environment sampling, bounded regional ecology/hydrology, dormant fauna records, simplified fungal ecology, weather/atmosphere, and creature scheduling. These are not a complete life-history or succession engine.

**Tier 1 — Demographic life cycles:** stage-structured cohorts, maturation, fecundity, survival, dispersal and recruitment, with a small set of lineage-specific parameters. Avoid genome-level simulation.

**Tier 2 — Reproductive and dormancy mechanisms:** multiple reproductive modes, offspring investment, parental care abstractions, seed/propagule banks, diapause and dormancy transitions, explicit establishment filters.

**Tier 3 — Disturbance and succession:** spatial disturbance events, refugia, ecological legacies, resprouting/reseeding, succession trajectories, nutrient and biomass transfer, alternative persistent states where mechanisms justify them.

**Tier 4 — Eco-evolutionary feedback:** inherited variation in life-history traits, selection and drift, disperser networks, mating/demographic feedbacks, trait adaptation to disturbance regimes, and landscape connectivity.

**Tier 5 — Specialist fidelity:** mechanistic physiology of dormancy, detailed ageing pathways, individual-based mating and parental care, calibrated fire behavior, soil/seed-bank biophysics, and fine-grained successional dynamics where required.

Recommended order:
1. Establish stage and cohort data contracts.
2. Implement deterministic demographic accounting and conservation of individuals/propagules.
3. Add reproduction and recruitment as separate transitions.
4. Add dispersal kernels and destination suitability.
5. Add biological dormancy and propagule banks separately from actor residency.
6. Add disturbance memory and post-disturbance recovery.
7. Add trait inheritance and eco-evolutionary response.
8. Add more detailed mating, parental care, ageing, and succession only where justified.

## 18. Validation strategy for future implementation

No tests were run for this research document. Future validation should include:

**Demography**
- population accounting across births, deaths, maturation, and dispersal;
- stage transitions and life-cycle closure;
- no recruitment without viable propagules;
- no reproduction from immature or physiologically unavailable individuals unless the life cycle permits it.

**Reproduction**
- inheritance and recombination preserve valid distributions;
- reproductive modes have distinct, testable consequences;
- mating failure and mate limitation are possible where relevant;
- parental care costs and offspring benefits are both represented.

**Dispersal**
- propagule mass is conserved across transport and loss;
- directional vectors produce directional kernels;
- establishment depends on destination conditions;
- long-distance dispersal is rare but possible where supported.

**Dormancy**
- entry and exit cues are respected;
- viability decays according to profile;
- dormancy does not grant universal immunity;
- simulation residency changes do not alter biological state.

**Senescence**
- age/stage-specific hazards behave as specified;
- not all taxa are forced into the same ageing pattern;
- repair, reproduction, and damage accounting remain bounded.

**Disturbance and succession**
- disturbance severity affects components through different mechanisms;
- refugia and legacy pools persist where expected;
- repeated disturbances can differ from isolated events;
- recovery metrics are explicit;
- alternative states are not asserted without feedback mechanisms.

**Performance and persistence**
- cohort updates remain bounded;
- deterministic results survive save/restore;
- active actors and regional cohorts do not double count;
- long offline intervals do not cause unbounded catch-up;
- versioned saves tolerate older data.

## 19. Uncertainty and evidence limitations

- Fast–slow life-history continua are useful but not universal; trait covariance varies across taxa and environments.
- Genetic trade-offs among survival, growth, maturation, and fertility are not uniformly supported by comparative meta-analysis.
- The adaptive benefits of sex and recombination depend on genetic architecture, linkage, selection, and ecological change.
- Mating-system concepts need careful cross-taxon translation.
- Adult sex ratio is an important demographic variable but not a complete explanation of mating behavior.
- Parental care has evolved repeatedly, but conserved molecular components do not imply one universal origin or social system.
- Semelparity is uncommon among named animal species and should not be treated as a default strategy.
- Dispersal kernels and vector effectiveness are difficult to estimate; rare long-distance events can be under-sampled.
- Seed banks and dormancy vary widely in viability, cueing, and ecological role.
- The origin and early evolution of dormancy remain partly hypothetical.
- Ageing mechanisms differ across taxa; classical evolutionary theories explain important patterns but not every exceptional life history.
- Extrinsic mortality and lifespan are not linked by a simple universal inverse relationship.
- Succession can be directional, stochastic, arrested, cyclic, or redirected by repeated disturbance.
- Alternative stable states require evidence for persistent feedbacks and hysteresis, not just abrupt change.
- Fire responses depend on multiple interacting traits and local fire regimes; results from one biome cannot be generalized globally.
- Recovery of species richness does not guarantee recovery of ecosystem function or genetic diversity.

## 20. Research conclusions

Life history is the bridge between individual biology and planetary ecology. Reproductive mode determines how variation is transmitted; mating and parental care shape demographic structure; offspring traits and dispersal determine where populations can establish; dormancy preserves lineages through environmental gaps; maturation and senescence shape age-specific survival and reproduction; death transfers biomass into detrital and nutrient cycles; and disturbance and succession determine how communities reorganize afterward.

The integrated Seedrift model should therefore preserve the full causal sequence:

\[
\text{inheritance}\rightarrow\text{development}\rightarrow\text{reproduction}\rightarrow\text{propagules}\rightarrow\text{dispersal}\rightarrow\text{establishment}\rightarrow\text{population structure}\rightarrow\text{disturbance and succession}
\]

Feedbacks run in both directions. Population structure changes mating and care; dispersal changes gene flow; dormancy changes the timing of recruitment; vegetation changes fire and hydrology; disturbance changes selection; succession changes resource availability and habitat; and these environmental changes alter the next generation's life-history outcomes.

The correct simulation target is not an all-purpose biological realism engine. It is a layered, bounded, deterministic system with enough mechanistic structure to produce coherent differences among lineages and environments. Start with stage-structured demography and propagule accounting; add reproductive, dormancy, and disturbance mechanisms; then introduce evolutionary feedback only when the underlying population model is sound. This approach permits persistence, rapid colonization, delayed recruitment, local extinction, recovery, regime shifts, and evolutionary mismatch without assuming one universal strategy.

---

## 21. Selected literature and evidence links

1. Webster & Lennon (2025), **Dormancy in the origin, evolution and persistence of life on Earth**, *Proceedings of the Royal Society B*. https://pubmed.ncbi.nlm.nih.gov/39772956/
2. Experimental tests on the evolution of sex and recombination and their adaptive significance (2025), *Journal of Evolutionary Biology*. https://academic.oup.com/jeb/article/38/7/798/8115572
3. Perspectives on mating-system evolution: comparing concepts in plants and animals (2025), *Journal of Evolutionary Biology*. https://academic.oup.com/jeb/article/38/6/673/8046103
4. Székely & Miranda (2026), **Adult Sex Ratio as a Demographic Feedback Linking Mating Systems, Parental Care, and Evolution**, *Advanced Science*. https://pmc.ncbi.nlm.nih.gov/articles/PMC13325649/
5. Kay, Piekarski & Kronauer (2025/2026), **Convergent evolution of a conserved molecular network underlies parenting and sociality**, *Nature Reviews Genetics*. https://www.nature.com/articles/s41576-025-00903-5
6. **Evidence for adaptive explanations of semelparity in animals** (2026), *Biological Reviews*. https://onlinelibrary.wiley.com/doi/full/10.1002/brv.70197
7. **What is the meta-analytic evidence for life-history trade-offs at the genetic level?**, *Ecology Letters*. https://onlinelibrary.wiley.com/doi/full/10.1111/ele.14354
8. **Seed Dispersal as a Multiphase Process: Integrating Abiotic and Biotic Vectors Across Ecological Gradients** (2025), *Ecology and Evolution*. https://onlinelibrary.wiley.com/doi/10.1002/ece3.72564
9. **Drivers and impacts of global seed disperser decline** (2025), *Nature Reviews Biodiversity*. https://www.nature.com/articles/s44358-025-00053-w
10. Bezodis & Penfield (2024), **Maternal environmental control of progeny seed physiology: a review of concepts, evidence and mechanism**, *Seed Science Research*. https://www.cambridge.org/core/services/aop-cambridge-core/content/view/0D35A959BD2F554A787628FF1D631CE2/S0960258524000151a.pdf
11. **Regeneration Strategies in Seed Plants: A Continuum Shaping Survival** (2026), *Ecology and Evolution*. https://pubmed.ncbi.nlm.nih.gov/42416326/
12. Lemaître et al. (2024), **A unified framework for evolutionary genetic and physiological theories of aging**, *PLOS Biology*. https://journals.plos.org/plosbiology/article?id=10.1371/journal.pbio.3002513
13. Mc Auley (2024/2025), **The evolution of ageing: classic theories and emerging ideas**, *Biogerontology*. https://link.springer.com/article/10.1007/s10522-024-10143-5
14. Dönertaş & Partridge (2026), **Evolutionary genetics of ageing**, *Nature Reviews Genetics*. https://www.nature.com/articles/s41576-026-00959-x
15. **Ecological Perspectives on Aging** (2025/2026). https://pmc.ncbi.nlm.nih.gov/articles/PMC12740110/
16. **Disturbance theory for ecosystem ecologists: A primer** (2024). https://pmc.ncbi.nlm.nih.gov/articles/PMC11139967/
17. **Measuring and predicting disturbance resilience in ecosystems, with emphasis on fire: A review and meta-analysis** (2024), *Journal of Environmental Management*. https://www.sciencedirect.com/science/article/pii/S0301479724033395
18. **Use of the Alternative Stable States Concept in Tropical Terrestrial Ecosystem Research—A Systematic Literature Review** (2025). https://onlinelibrary.wiley.com/doi/full/10.1111/btp.70025
19. Kelly et al. (2025), **Can plants keep up with fire regime changes through evolution?**, *Trends in Ecology & Evolution*. https://www.sciencedirect.com/science/article/pii/S0169534725000989
20. Yang et al. (2025), **Continental-scale empirical evidence for relationships between fire response strategies and fire frequency**, *New Phytologist*. https://nph.onlinelibrary.wiley.com/doi/10.1111/nph.20464
21. **Trade-offs between Winter Survival and Reproduction in Female Insects** (2024), *Integrative and Comparative Biology*. https://academic.oup.com/icb/article/64/6/1667/7658444

---

**Scope statement:** This document is a research synthesis and proposed architecture. It does not assert that the described life-history, reproductive, dispersal, dormancy, senescence, disturbance, or succession systems are implemented in Seedrift. No runtime files were changed and no tests, audits, or validation were run.
