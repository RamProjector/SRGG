# Seedrift: Host–Parasite Coevolution, Parasitoids, Host Manipulation and Biological Control

**Research date:** 2026-12-02  
**Branch:** `feature/biome-ground-cover-instancing`  
**Status:** Research synthesis and proposed architecture only. No runtime implementation is included or implied.

## Executive synthesis

Parasitism is an ecological relationship in which one organism exploits another host for resources, habitat, reproduction, transmission or some combination of these. Unlike predation, exploitation often depends on maintaining the host for a period of time. But this is not a universal rule: parasitoids typically kill or irreversibly disable their hosts, trophically transmitted parasites may benefit from host predation at a specific life stage, and some pathogens cause rapid host death when transmission conditions favor it.

Host–parasite interactions are not simply "infection reduces health." They involve a multi-stage contest over access, establishment, resource acquisition, immune evasion, host damage, transmission and persistence. Hosts can resist infection, tolerate damage, avoid exposure, repair tissue, alter behavior, recruit symbionts or change reproduction. Parasites can evade recognition, suppress or redirect immunity, exploit host physiology, alter behavior, manipulate reproduction, change transmission routes and compete with other parasites.

The most important architecture conclusion for Seedrift is to distinguish:
- **Exposure:** a host encounters an infectious stage.
- **Entry and establishment:** the parasite penetrates or colonizes a suitable niche.
- **Within-host persistence:** the parasite survives host defenses and resource constraints.
- **Pathology:** host function is impaired or tissue is damaged.
- **Transmission:** infectious stages leave or reach a new host.
- **Host outcome:** resistance, tolerance, recovery, chronic infection, reproductive cost or death.
- **Evolutionary outcome:** host and parasite trait frequencies change under ecological constraints.

This synthesis integrates parasite ecology, host immunity, tolerance and resistance, parasitoid biology, host behavioral manipulation, endosymbionts, microbiome-mediated defense, co-infection, disease networks, transmission ecology, biological control, and proposed Seedrift simulation contracts.

## 1. Parasitism is not a single life-history strategy

### 1.1 Parasites, parasitoids, pathogens and symbionts

These categories overlap in everyday language but should not be collapsed in a simulation.

- **Parasites** exploit hosts for resources or habitat and commonly persist while the host remains alive, at least for some period.
- **Parasitoids** develop in or on a host and ultimately kill or consume it; many parasitoid wasps and flies have highly specialized host-stage relationships.
- **Pathogens** cause disease and can include viruses, bacteria, fungi, protists, helminths and other agents. Not every pathogen has the same transmission or host-damage strategy.
- **Ectoparasites** exploit external surfaces or appendages.
- **Endoparasites** occupy internal tissues, organs, body cavities or digestive tracts.
- **Microparasites** are often modeled through infection and replication dynamics at population level.
- **Macroparasites** are often represented by burdens or counts of individual worms, arthropods or other relatively large parasites.
- **Parasitoid-associated symbionts** can supply virulence factors, alter host physiology or influence parasite development.
- **Endosymbionts** can be mutualistic, commensal, parasitic or context-dependent. Some manipulate host reproduction to spread.

The label alone does not determine whether the host survives, whether infection is visible, or whether the parasite transmits horizontally, vertically or through an intermediate host.

### 1.2 Exploitation strategies vary in host dependence

A parasite can:
- Feed from host tissues or fluids.
- Occupy a protected internal niche.
- Use host cells for replication.
- Consume host resources indirectly.
- Redirect host behavior to improve transmission.
- Use the host as a developmental chamber.
- Alter host reproduction to increase vertical transmission.
- Require a sequence of hosts for different developmental stages.

Some parasites need a living host; others can persist in the environment or alternate between free-living and host-associated stages. A simulation should represent the life cycle rather than assuming all infectious agents die immediately when the host dies.

### 1.3 Host death is not a universal parasite objective

Parasite fitness may depend on:
- Duration of infectiousness.
- Number of propagules produced.
- Probability of reaching the next host.
- Host movement and contact behavior.
- Host density and susceptibility.
- Environmental survival outside hosts.
- Availability of alternate hosts.
- Timing of host death relative to transmission.

A parasite that kills too quickly may reduce its own transmission, but high virulence can be favored when transmission occurs before death, when host death releases propagules, or when environmental persistence is high. Do not hard-code a rule that parasites always evolve toward low virulence.

## 2. Host–parasite interaction as a multi-stage process

A general encounter pipeline is:

1. **Environmental presence:** infectious stages exist in a habitat, vector, host or substrate.
2. **Exposure:** a host contacts or ingests the infectious stage, or a vector delivers it.
3. **Entry:** the parasite crosses physical, chemical or behavioral barriers.
4. **Recognition:** host defenses detect parasite-associated molecular or cellular cues.
5. **Establishment:** parasite survives early defenses and occupies a compatible niche.
6. **Replication or growth:** parasite burden changes through reproduction, development, feeding or persistence.
7. **Host response:** immunity, repair, tolerance, behavior and symbionts modify infection.
8. **Pathology:** tissue damage, resource drain or altered physiology emerges.
9. **Transmission preparation:** parasite reaches a transmissible stage or modifies host behavior.
10. **Transmission:** parasite passes to a new host, vector or environment.
11. **Resolution or persistence:** infection clears, becomes chronic, enters latency, causes host death or remains at low burden.

Each stage can be a bottleneck. Exposure does not guarantee infection. Infection does not guarantee disease. Disease does not guarantee transmission. A host can be infected but remain functional; a host can experience severe pathology without transmitting efficiently.

### 2.1 Infection, disease and infectiousness are distinct

- **Infection** means the parasite is present and established.
- **Disease** means the infection produces measurable impairment or pathology.
- **Infectiousness** is the capacity to transmit to another host.
- **Susceptibility** is the probability of becoming infected under exposure.
- **Resistance** is the capacity to prevent, reduce or clear infection.
- **Tolerance** is the capacity to limit damage at a given parasite burden.

These distinctions are foundational for believable ecology and meaningful player observation.

## 3. Host resistance, tolerance, avoidance and repair

### 3.1 Resistance

Resistance reduces parasite establishment, replication, burden or persistence. Mechanisms include:
- Physical barriers such as cuticle, skin, mucus, cell walls and epithelial surfaces.
- Chemical barriers such as acidity, antimicrobial peptides and toxic metabolites.
- Innate immune recognition and effector responses.
- Adaptive immune responses in lineages that possess them.
- Encapsulation, melanization and cellular attack in many invertebrates.
- Complement-like systems, phagocytosis and antimicrobial proteins.
- Symbiont-produced defensive compounds.
- Behavioral removal or grooming.
- Changes in diet or habitat that reduce parasite exposure.

Resistance can impose costs. Immune activation consumes energy and materials, can damage host tissues, and can interfere with growth or reproduction.

### 3.2 Tolerance

Tolerance reduces the fitness cost of infection without necessarily reducing parasite burden. A tolerant host may carry many parasites while maintaining function. Mechanisms can include:
- Tissue repair and regeneration.
- Antioxidant protection.
- Metabolic compensation.
- Damage containment.
- Behavioral compensation.
- Reduced inflammatory or damaging immune responses.
- Resource reallocation.
- Redundant organ function.

Resistance and tolerance are not synonyms. A host can be resistant but poorly tolerant of the few parasites that remain, or highly tolerant while carrying a large parasite burden.

### 3.3 Avoidance and behavioral defense

Hosts can reduce exposure through:
- Grooming and self-cleaning.
- Avoiding contaminated substrates, water or food.
- Avoiding infected conspecifics.
- Nest sanitation and removal of infected brood.
- Altered mating or social contact.
- Temporal activity shifts.
- Habitat selection.
- Group-level hygiene or social immunity.

Avoidance may be costly if it reduces feeding, mating, movement or access to shelter. It may also fail when infectious stages are widespread or environmental cues are unreliable.

### 3.4 Repair and resilience

Repair restores function after damage. It differs from tolerance because tolerance may reduce the impact of damage while it occurs, whereas repair can restore lost tissue or function after injury. Repair can be energetically expensive and may be incomplete.

### 3.5 Immunopathology

Host defenses can cause collateral damage. Excessive inflammation, oxidative responses, melanization, clotting or tissue encapsulation can impair host function. Therefore, more immune activity is not always better. Host strategy can balance pathogen control against self-damage.

## 4. Parasite immune evasion and manipulation

### 4.1 Avoiding recognition

Parasites can:
- Conceal or alter recognizable surface molecules.
- Change antigen expression across life stages.
- Occupy immune-privileged or difficult-to-access niches.
- Mimic host molecules.
- Interfere with host recognition pathways.
- Form protective coverings or biofilms.
- Enter host cells where extracellular defenses are less effective.

Different parasite groups use different mechanisms. Do not generalize a mechanism from one taxon to all parasites.

### 4.2 Immune suppression and immune redirection

Parasites may suppress host responses, redirect them toward less effective pathways, or manipulate the timing and location of immune activation. This can improve parasite persistence but can also produce pathology or incidental host dysfunction.

### 4.3 Parasitoid virulence factors

Parasitoid wasps provide especially well-studied examples of host physiological manipulation. Their factors can include:
- Venom components.
- Polydnaviruses associated with particular parasitoid lineages.
- Teratocytes released from embryonic tissues.
- Venom-associated proteins and enzymes.
- Other secreted effectors.

These factors can interfere with host cellular immunity, encapsulation, melanization, endocrine signaling, development, metabolism and behavior. The specific repertoire is lineage-dependent.

The 2026 *Annual Review of Entomology* synthesis by Huang, Chen and Zhan reviews parasitoid-derived effectors and their roles in immune, developmental, metabolic and behavioral manipulation. It emphasizes that molecular mechanisms and ecological adaptations are interconnected. [Review](https://doi.org/10.1146/annurev-ento-121423-013603).

### 4.4 Immune evasion has costs and constraints

Producing effectors, maintaining protective structures and evolving host-specific compatibility can be costly. A parasite that suppresses immunity may also expose itself to other infections or disrupt the host in ways that reduce transmission. Host immune variation can make a successful strategy unreliable across populations.

## 5. Parasitoids: hosts as nurseries, food and developmental environments

### 5.1 Parasitoid life cycle

Many parasitoids locate a host at a particular developmental stage, deposit eggs or larvae, and exploit host tissues or resources. The parasitoid offspring must develop while avoiding or suppressing host defenses.

### 5.2 Host suitability is stage-specific

A host can be suitable at one life stage and unsuitable at another because of:
- Body size and resource reserves.
- Immune maturity.
- Developmental hormones.
- Tissue composition.
- Molting or metamorphic schedule.
- Existing infections.
- Nutritional state.

Parasitoids can alter host development to extend the period in which the host is suitable. This is not universal and should be modeled only for relevant taxa.

### 5.3 Host immune defenses

In insects, cellular defenses can include hemocyte-mediated encapsulation and melanization of foreign objects. Hosts can also use behavioral defenses such as grooming, avoidance, dropping from vegetation, hiding or seeking protective substrates.

A 2025 *Annual Review of Genetics* review of dipteran defenses against parasitoid wasps surveys immune and behavioral defenses, with *Drosophila melanogaster* as a well-studied system. [Review](https://doi.org/10.1146/annurev-genet-032425-100252).

### 5.4 Superparasitism and multiparasitism

- **Superparasitism:** repeated oviposition by the same parasitoid species into a host.
- **Multiparasitism:** multiple parasitoid species exploit the same host.
- **Hyperparasitism:** a parasitoid attacks another parasitoid.
- **Intraguild predation:** species that compete for resources also consume one another.

These interactions can create within-host competition, priority effects, immune conflicts and developmental outcomes. A host is not simply a passive resource container.

### 5.5 Priority effects

The first parasite can alter host immunity, resource availability or tissue state, changing the success of later parasites. Early establishment may provide an advantage, but an early infection can also trigger defenses that block later invaders.

### 5.6 Host regulation

Some parasitoids keep hosts alive but suppress feeding, movement or development while their offspring grow. This can preserve a suitable resource environment. The timing and degree of host regulation are species-specific.

## 6. Host behavioral manipulation: adaptive strategy or side effect?

### 6.1 The central causal problem

An infected host may behave differently because:
1. The parasite adaptively manipulates it to increase parasite transmission.
2. Infection damages the nervous system or muscles.
3. The host changes behavior as a defensive response.
4. The host is energetically depleted or physiologically impaired.
5. A third organism or environmental condition causes the change.
6. The behavior is a nonadaptive by-product that happens to affect transmission.

Observing an unusual behavior does not prove adaptive manipulation.

A 2026 review proposes four useful criteria for evaluating adaptive manipulation:
- Stage-specific temporal alignment with the parasite's transmission needs.
- Independence from host compensatory responses.
- Demonstration of a net parasite fitness advantage.
- Mechanistic causal evidence connecting parasite action to host phenotype.

This is an important evidence standard for Seedrift: a species description can label a behavior as suspected manipulation, but the simulation should not treat the hypothesis as established without supporting evidence. [Review framework](https://pubmed.ncbi.nlm.nih.gov/43046731/).

### 6.2 Neural mechanisms

Parasites may influence host behavior through:
- Neural tissue invasion or mechanical disruption.
- Neuromodulator alteration.
- Receptor interference.
- Neurotransmitter synthesis or degradation.
- Changes in neural gene expression.
- Endocrine and immune-to-neural signaling.
- Altered sensory processing or motor output.

A 2025 review emphasizes that unrelated parasite groups can converge on neural pathways, while also cautioning that some behavioral changes may be incidental pathology rather than adaptive manipulation. [Neural strategies in parasitic manipulation](https://doi.org/10.1016/j.pt.2025.07.007).

### 6.3 Endocrine and metabolic manipulation

Parasites may alter:
- Growth and molting hormones.
- Reproductive hormones.
- Stress responses.
- Feeding signals.
- Energy allocation.
- Lipid and carbohydrate metabolism.
- Host developmental timing.

These changes can support parasite development or transmission, but can also arise from host stress and resource depletion.

### 6.4 Trophic transmission manipulation

Some parasites require an intermediate host to be eaten by a definitive host. They can alter intermediate-host behavior, habitat choice, activity, coloration or risk-taking in ways that may increase predation by the correct definitive host.

The 2026 meta-analysis across 207 studies, 1,635 observations, 82 parasite taxa and 80 host taxa found stage-specific patterns: mature trophically transmitted helminths more consistently increased host susceptibility to predation, while immature stages showed little or inconsistent effect. Manipulation was stronger when the relevant predator was present in the system. [Meta-analysis](https://doi.org/10.1111/ele.70340).

### 6.5 Manipulation should be stage-specific

A parasite should not impose the same host behavior throughout infection. A plausible sequence may include:
- Early stage: concealment, low activity or immune evasion.
- Growth stage: host resource acquisition and survival.
- Transmission-ready stage: altered movement, exposure or predator susceptibility.
- Post-transmission: no further host manipulation required.

This is a conceptual template, not a universal parasite life cycle.

## 7. Reproductive manipulation by endosymbionts

Some maternally transmitted bacterial endosymbionts alter host reproduction in ways that increase the frequency of infected maternal lineages. Known strategies include:
- **Male killing:** reducing survival of male offspring in particular host systems.
- **Feminization:** altering genetic males into functional females.
- **Cytoplasmic incompatibility:** reducing reproductive success in crosses between infected and uninfected or differently infected individuals.
- **Parthenogenesis induction:** enabling reproduction without fertilization in certain hosts.
- **Sex-allocation distortion:** changing the proportion of male and female offspring.

These mechanisms differ in their effects on host reproduction and infection spread. They should not be represented as one generic fertility penalty.

A 2025 review synthesizes infection dynamics across these reproductive-manipulation strategies and identifies different minimal model components for their spread. [Review](https://doi.org/10.1111/brv.70024).

### 7.1 Vertical transmission

A parasite or symbiont passes from parent to offspring. This can favor host survival and reproduction because parasite transmission depends on host reproductive success. But conflict remains possible: the symbiont's interests can diverge from host fitness.

### 7.2 Horizontal transmission

Transmission occurs between unrelated hosts, directly or indirectly. It can favor traits that increase contact, shedding, environmental persistence or vector exposure. The evolutionary optimum depends on host demography and transmission ecology.

### 7.3 Mixed transmission

Some symbionts use both vertical and horizontal routes. The balance can influence virulence, host dependence and population spread.

## 8. Microbiomes and defensive symbiosis

### 8.1 Microbes can change infection outcomes

Host-associated microbial communities can:
- Compete with parasites for nutrients or attachment sites.
- Produce antimicrobial or antiparasitic compounds.
- Modify host immune development.
- Alter epithelial barriers.
- Change host metabolism.
- Influence parasite development.
- Facilitate infection under some conditions.

Microbiomes are not automatically protective. Their effects depend on community composition, diet, host genotype, environment and parasite species.

### 8.2 Defensive symbionts

Some hosts harbor microbes that provide protection against pathogens or parasitoids. Protection can be direct through toxic compounds, indirect through immune priming, or ecological through resource competition.

### 8.3 Symbiont trade-offs

A defensive symbiont may impose costs:
- Nutritional demand.
- Reduced host fertility.
- Altered growth.
- Dependence on a particular environment.
- Competition with beneficial microbes.
- Transmission bottlenecks.
- Susceptibility to environmental stress.

### 8.4 Host–parasite–microbiome triads

A parasite may suppress or alter microbiota. Microbiota may inhibit parasite establishment. Host immunity can affect both. These three-way interactions can generate outcomes that cannot be predicted from host–parasite traits alone.

A 2026 review of insect parasites, hosts and gut microbiota emphasizes microbial mediation of host development, reproduction, immunity and behavior, and the role of microbial-host-parasite crosstalk in coevolution. [Review](https://pubmed.ncbi.nlm.nih.gov/41503922/).

## 9. Co-infection, competition and facilitation

### 9.1 Within-host parasite competition

Parasites can compete for:
- Nutrients.
- Attachment sites.
- Host cells.
- Immune access.
- Developmental windows.
- Transmission opportunities.

Competition may be direct or mediated through host responses.

### 9.2 Facilitation

One infection can make a host more susceptible to another by suppressing immunity, damaging barriers or changing microbiota. A parasite may indirectly benefit from another parasite's manipulation.

### 9.3 Cross-immunity and immune trade-offs

An immune response against one parasite can provide partial protection against another, or it can redirect resources away from defenses against a different parasite. Cross-protection is context-dependent.

### 9.4 Priority and order effects

The order of infection can determine which parasite establishes, how severe pathology becomes and whether the host survives. A simulation should preserve infection timing rather than aggregating all infections into a single burden number.

### 9.5 Hyperparasites and natural enemies of parasites

Parasites themselves can be exploited by hyperparasites, pathogens or predators. This creates nested food webs and additional population regulation. The parasite is not necessarily at the top of its interaction network.

## 10. Transmission ecology and environmental reservoirs

### 10.1 Direct transmission

Host-to-host contact can transmit parasites through skin contact, bodily fluids, grooming, mating, social behavior or other routes. Contact networks and host movement matter.

### 10.2 Environmental transmission

Infectious stages may persist in soil, water, vegetation, carcasses, nests or other substrates. Environmental survival depends on temperature, moisture, UV exposure, pH, oxygen, chemistry and microbial competition.

### 10.3 Vector-borne transmission

A vector can transport a parasite between hosts. Vector competence, feeding behavior, lifespan, host preference, environmental conditions and pathogen development all influence transmission.

### 10.4 Trophic transmission

A parasite passes through food webs when one host consumes another. Predator–prey behavior, prey abundance, parasite developmental stage and predator identity determine whether the next host is suitable.

### 10.5 Vertical transmission

Transmission through reproduction can couple parasite spread to host population growth and inheritance. It may create strong selection for host compatibility and reproductive manipulation.

### 10.6 Environmental persistence and reservoirs

Some parasites persist outside hosts or in alternate host species. This can maintain infection even when the primary host becomes rare. A disease system should therefore distinguish host prevalence from environmental infectious-stage abundance.

### 10.7 Transmission trade-offs

A parasite may allocate resources to within-host growth, transmission stages, immune evasion, host manipulation or environmental persistence. Investment in one component can reduce another.

## 11. Virulence evolution and host population dynamics

### 11.1 Virulence is not a fixed species attribute

Virulence depends on host genotype, parasite genotype, coinfection, environment, host condition, parasite dose and transmission route. A parasite can be mild in one host and severe in another.

### 11.2 Transmission–virulence trade-offs

Greater within-host replication can increase shedding or transmission but also damage the host and shorten infectious duration. The shape of this trade-off determines evolutionary outcomes. It is not universal or necessarily monotonic.

### 11.3 Host density and contact structure

High host density can increase transmission for directly transmitted parasites. But environmental reservoirs, vectors and spatial clustering can change this relationship. Host movement can connect isolated populations or create local transmission hotspots.

### 11.4 Frequency-dependent selection

Resistance alleles can become common and reduce parasite success; parasite genotypes can then shift toward exploiting alternative host genotypes. This can maintain genetic diversity and generate local adaptation.

### 11.5 Local adaptation and gene flow

Hosts and parasites can adapt to local counterparts, but migration can introduce new genotypes and break local adaptation. The direction of adaptation depends on relative generation times, gene flow, genetic variation and environmental heterogeneity.

### 11.6 Epidemic and endemic states

Infection can produce:
- Local extinction.
- Endemic persistence.
- Recurrent outbreaks.
- Spatial waves.
- Seasonal cycles.
- Reservoir-driven re-emergence.
- Coexistence among host and parasite genotypes.

A single disease-state flag cannot represent these dynamics.

## 12. Biological control and ecological consequences

### 12.1 Natural enemies as population regulators

Parasitoids, pathogens and predators can regulate herbivore or host populations. Their impact depends on host specificity, life-cycle synchronization, environmental suitability and community interactions.

### 12.2 Host specificity

A biological-control agent may target a narrow set of hosts or a broader group. Specificity can change with host availability, developmental stage and environmental context. Never assume that a parasite affects only one species unless the species evidence supports it.

### 12.3 Indirect food-web effects

Reducing one host species can release its food resources, affect competitors, change predator diets or alter plant communities. Biological control can therefore cascade through ecosystems.

### 12.4 Non-target effects

A control agent may infect non-target hosts, compete with native parasitoids or alter mutualistic networks. A realistic simulation should account for uncertainty and possible ecological side effects.

### 12.5 Biological control is not equivalent to eradication

Control can reduce abundance or damage without eliminating the target. Persistent low-level populations, refugia and seasonal recruitment may maintain the system.

## 13. Quantitative model families

### 13.1 Susceptible–infected–recovered models

SIR-like models can represent population-level infection states, but need adaptation for chronic infection, latent stages, multiple parasite species, environmental reservoirs and host life stages.

### 13.2 Macroparasite burden models

Track parasite count or burden per host, aggregation among hosts, parasite establishment and host damage. Burden distributions often matter more than mean burden.

### 13.3 Within-host resource and immune models

Represent parasite growth, host resources, immune response, tissue damage and repair. Use coarse compartments rather than molecular-scale simulation unless the gameplay requires it.

### 13.4 Host resistance and tolerance models

Resistance changes parasite burden; tolerance changes the host damage or fitness effect at a given burden. They should be independent parameters or trait axes.

### 13.5 Transmission models

Represent direct, environmental, vector, trophic and vertical routes as distinct processes with different contact and survival dependencies.

### 13.6 Host manipulation models

A manipulation model should include:
- Parasite developmental stage.
- Host phenotype being altered.
- Timing of the change.
- Relevant transmission target.
- Magnitude and duration.
- Host compensatory response.
- Mechanistic confidence.
- Demonstrated or hypothesized parasite fitness benefit.

### 13.7 Evolutionary models

Adaptive dynamics, quantitative genetics, multi-locus models and evolutionary games can examine resistance, tolerance, virulence, host manipulation and transmission allocation. They should not be conflated with short-term individual infection updates.

### 13.8 Stochasticity and superspreading

Infection events are often overdispersed: a small number of hosts can account for a large share of transmission. A deterministic mean-field model may erase these patterns. Seedrift can approximate this with bounded stochastic transmission events or aggregated heterogeneity.

## 14. Proposed Seedrift architecture

These are proposed contracts, not existing runtime features.

### 14.1 Parasite species profile

`ParasiteProfile`:
- Taxon and ecological strategy.
- Host range and host-stage compatibility.
- Transmission routes.
- Infectious-stage requirements.
- Environmental persistence.
- Within-host niche.
- Growth or replication rate.
- Resource demand.
- Virulence and pathology profile.
- Immune evasion and manipulation mechanisms.
- Transmission stage and shedding.
- Dormancy or environmental survival.
- Evidence level and uncertainty.

### 14.2 Host susceptibility and defense profile

`HostDefenseProfile`:
- Exposure avoidance.
- Physical barrier strength.
- Innate recognition and response.
- Adaptive response where biologically supported.
- Resistance capacity.
- Tolerance capacity.
- Tissue repair.
- Behavioral defense.
- Microbiome-mediated defense.
- Immunopathology risk.
- Energetic and reproductive costs.

### 14.3 Infection instance

`HostInfectionState`:
- Host ID or regional population cohort.
- Parasite profile ID.
- Infection stage and elapsed stage time.
- Parasite burden.
- Tissue or niche location.
- Host immune state.
- Pathology and functional impairment.
- Infectiousness and shedding.
- Resistance/tolerance modifiers.
- Coinfection relationships.
- Recovery, latency or terminal outcome.
- Deterministic random state or stable event seed.

### 14.4 Parasite life-cycle state

`ParasiteLifeCycleState`:
- Egg, spore, larva, juvenile, adult or other taxon-specific stages.
- Environmental or host-associated location.
- Developmental requirements.
- Stage-specific infectivity.
- Stage-specific host manipulation.
- Transmission window.
- Survival and mortality.
- Host transition conditions.

Do not force all taxa into one universal list of stages. Use a species-specific state machine.

### 14.5 Transmission event

`TransmissionEvent`:
- Source host or reservoir.
- Destination host or environmental compartment.
- Route.
- Infectious stage.
- Exposure dose.
- Environmental conditions.
- Contact context.
- Establishment probability.
- Outcome and failure reason.

### 14.6 Host manipulation record

`HostManipulationState`:
- Candidate phenotype.
- Parasite stage.
- Onset and duration.
- Target neural, endocrine, immune, metabolic or behavioral process.
- Effect magnitude and reversibility.
- Host compensatory response.
- Transmission benefit hypothesis.
- Evidence confidence: established, supported, plausible, speculative or unknown.

This contract should prevent a suspected manipulation from becoming a deterministic universal behavior.

### 14.7 Microbiome and symbiont state

`HostMicrobiomeState`:
- Coarse community guilds.
- Defensive symbiont presence.
- Nutrient competition.
- Protective metabolite capability.
- Immune modulation.
- Parasite susceptibility modifier.
- Host cost and transmission mode.
- Environmental dependence.

Avoid simulating every microbial species as an individual. Functional guilds and a small number of named symbionts are likely sufficient.

### 14.8 Regional disease ecology

`RegionalInfectionReservoir`:
- Infectious-stage density.
- Environmental survival.
- Moisture/temperature/chemistry modifiers.
- Host cohort prevalence.
- Shedding and decay.
- Vector or intermediate-host availability.
- Seasonal state.
- Regional transfer and persistence.

This can connect to the existing regional ecology, atmosphere, hydrology and dormant-fauna systems.

## 15. Integration with current Seedrift foundations

### 15.1 Regional ecology and hydrology

Soil moisture, water availability, temperature, substrate chemistry and habitat structure can affect environmental survival, contact and exposure. The existing regional simulation provides a suitable bounded framework for coarse reservoirs and population prevalence.

### 15.2 Atmosphere and weather

Wind and atmospheric transport may matter for airborne spores, aerosols or volatile cues, but only for taxa with an appropriate transmission route. Rain can wash, redistribute or dilute environmental stages; humidity and temperature can alter survival. Current atmospheric systems are regional approximations, so parasite transport must be calibrated to that fidelity.

### 15.3 Fauna residency

Dormant fauna can carry infection states and experience coarse infection progression. Do not simulate every dormant animal as an active scene node. Use cohort or regional state, then reconstruct individual infection when the actor becomes active if necessary.

### 15.4 Acoustics and behavior

Parasite manipulation can change activity, calling, movement or risk-taking, but only species-specific supported traits should affect the existing acoustic and behavior systems. A parasite should not automatically make a host suicidal or conspicuous.

### 15.5 Biomaterials and cellular biology

Host barriers, mucus, cuticle, shells, tissue repair, microbial biofilms and parasite attachment can connect to existing biomaterial and cellular research. But a full molecular immune simulation is unnecessary for ordinary gameplay.

### 15.6 Predator–prey coupling

Trophically transmitted parasites can alter predation risk only when the parasite is at a stage that benefits from the correct predator consuming the intermediate host. This directly extends the staged predator–prey pipeline from the preceding research document.

### 15.7 Save and restore

Infection state, parasite stage, reservoir state, immune state and manipulation timers must be serializable. Snapshots should preserve deterministic progression without duplicating infection during actor dormancy transitions.

## 16. Bounded simulation strategy

1. Track regional environmental reservoirs at coarse fixed intervals.
2. Track infection prevalence and burden distributions by species and life stage.
3. Promote to individual infection state only for active, important or nearby fauna.
4. Use event-driven transmission when host contact or environmental exposure occurs.
5. Aggregate within-host growth for distant cohorts.
6. Resolve host resistance, tolerance and pathology on bounded schedules.
7. Advance parasite life-cycle stages using deterministic seeded updates.
8. Use separate route-specific transmission calculations.
9. Limit coinfection interactions to a bounded set of relevant parasite guilds.
10. Avoid duplicate progression when entities move between active and dormant simulation.

The regional model should conserve counts and avoid double counting when hosts cross region boundaries. An infected animal that becomes dormant must not be counted once as an individual and again as a cohort member.

## 17. Fidelity tiers

**Tier 0 — disease ecology:** regional prevalence, exposure risk, broad host impact and environmental reservoirs.

**Tier 1 — host outcomes:** infection burden, resistance, tolerance, pathology and recovery.

**Tier 2 — parasite life cycles:** infectious stages, host compatibility, environmental survival and transmission routes.

**Tier 3 — ecological interactions:** coinfection, parasitoid pressure, symbiont protection and trophic transmission.

**Tier 4 — host manipulation:** stage-specific behavior and physiological effects with explicit evidence confidence.

**Tier 5 — eco-evolutionary dynamics:** resistance/tolerance variation, virulence trade-offs, host specificity, local adaptation and coevolution.

Do not activate all tiers for all organisms. A common environmental fungus may need only Tier 0–2; a specialized trophically transmitted parasite may need Tier 3–5.

## 18. Calibration and validation questions

- Is exposure distinguished from successful infection?
- Are infection, disease and infectiousness separate?
- Can a host carry infection without obvious disease?
- Can tolerance preserve function without reducing parasite burden?
- Do immune responses have energetic and self-damage costs?
- Does resistance reduce parasite burden rather than simply lowering a health bar?
- Are parasite stages and host developmental compatibility represented?
- Does each transmission route use appropriate ecological conditions?
- Are environmental reservoirs persistent or decaying according to plausible conditions?
- Are host manipulation claims supported by stage timing and transmission benefit?
- Can behavioral changes be incidental pathology or host defense?
- Are parasitoid hosts eventually killed where the life cycle requires it?
- Can multiple parasites compete or facilitate one another?
- Do microbiomes have context-dependent effects?
- Are vertical and horizontal transmission distinguished?
- Can parasites persist in alternate hosts or environmental reservoirs?
- Do infection states survive active/dormant transitions without duplication?
- Are host death and parasite transmission causally ordered?
- Are aggregate cohort dynamics consistent with individual-level outcomes?

## 19. Common modeling errors

1. Treating every parasite as a pathogen with identical infection mechanics.
2. Treating all infections as immediately harmful.
3. Equating infection with disease.
4. Equating resistance with tolerance.
5. Assuming all parasites benefit from keeping hosts alive.
6. Assuming virulence always decreases with evolution.
7. Treating host manipulation as proven from behavioral correlation.
8. Making manipulation permanent and independent of parasite stage.
9. Giving all parasites the same immune evasion mechanisms.
10. Ignoring host developmental stage and compatibility.
11. Treating parasitoids as ordinary chronic parasites.
12. Ignoring within-host competition and priority effects.
13. Treating the microbiome as universally protective.
14. Ignoring environmental reservoirs and vectors.
15. Assuming transmission is proportional to host density in every route.
16. Omitting costs of immune activation, tolerance and repair.
17. Treating host death as equivalent to parasite transmission.
18. Modeling all microbes individually when guild-level state is sufficient.
19. Allowing dormant and active systems to double-count infection progression.
20. Presenting proposed disease simulation as already implemented.

## 20. Recommended research-to-implementation sequence

This is an architectural order for future consideration, not authorization to change runtime code.

1. Define parasite guilds and host compatibility from the actual fauna roster.
2. Separate exposure, establishment, infection, pathology and infectiousness.
3. Add host resistance and tolerance as independent axes.
4. Add environmental reservoirs for the most relevant transmission routes.
5. Model a small number of complete parasite life cycles.
6. Integrate host and parasite state with active/dormant fauna transitions.
7. Add parasitoid interactions only for species with suitable host-stage ecology.
8. Add microbiome or defensive symbiont guilds where they materially alter outcomes.
9. Add stage-specific manipulation only where the transmission pathway supports it.
10. Add evolutionary dynamics only after the ecological process is stable and evidence-supported.

## 21. Research conclusions

Host–parasite systems are best understood as nested ecological and physiological processes. Infection depends on exposure, host compatibility and establishment. Disease depends on pathology and host tolerance. Transmission depends on parasite life stage, host behavior, contact networks, vectors, environmental persistence and food-web structure. Evolution changes these processes through resistance, tolerance, virulence, manipulation and symbiotic relationships.

For Seedrift, the strongest practical design is a **multi-scale, stage-aware host–parasite ecology**. Regional reservoirs and cohort prevalence should handle distant populations; individual infection states should be reserved for active or important creatures. Resistance and tolerance must remain distinct. Parasite manipulation must be tied to developmental stage and evidence strength. Microbiomes and symbionts should be functional modifiers rather than an unbounded simulation of every microbe.

This work extends the previous predator–prey research: trophically transmitted parasites can connect host behavior to predator identity and timing, but that effect must be tied to parasite fitness and stage. It also connects to Seedrift's microbial ecology, biofilms, cellular biology, atmospheric transport, hydrology, regional simulation, fauna dormancy and evolutionary game theory.

**Existing systems:** regional ecology, atmosphere, hydrology, acoustic events, fauna residency and persistence foundations.  
**Proposed systems:** parasite life-cycle simulation, host resistance/tolerance, infection reservoirs, parasitoid development, microbiome-mediated defense, manipulation states and coevolutionary disease dynamics.  
These proposed systems are not represented as implemented.

## Selected references

- Huang, J., Chen, X.-X., & Zhan, S. (2026). **Molecular Mechanisms Underlying Parasitoid-Derived Host Manipulation Strategies.** *Annual Review of Entomology*, 71, 51–68. https://doi.org/10.1146/annurev-ento-121423-013603
- Mortimer, N. T., & Schlenke, T. A. (2025). **Multifaceted Defenses Against Parasitoid Wasps in Diptera.** *Annual Review of Genetics*. https://doi.org/10.1146/annurev-genet-032425-100252
- Miroliubov, A., Lianguzova, A., & Libersat, F. (2025). **Neural strategies in parasitic manipulation.** *Trends in Parasitology*, 41(9), 806–819. https://doi.org/10.1016/j.pt.2025.07.007
- Li, C.-H., & Poulin, R. (2025). **Alteration of host gene and protein expression by manipulative parasites.** *Trends in Parasitology*, 41(2), 83–86. https://doi.org/10.1016/j.pt.2024.11.014
- Hafer-Hahmann, N. (2026). **The Evolution and Ecology of Host Manipulation in Helminth Parasites: A Phylogenetic Meta-Analysis.** *Ecology Letters*, 29(2), e70340. https://doi.org/10.1111/ele.70340
- **Adaptive host manipulation by parasites: From phenomena to a causal framework.** (2026). https://pubmed.ncbi.nlm.nih.gov/43046731/
- **Interaction and co-evolution among parasites, host insects, and gut microbiota.** (2026). https://pubmed.ncbi.nlm.nih.gov/41503922/
- **Infection dynamics of endosymbionts that manipulate arthropod reproduction.** (2025). *Biological Reviews*, 100(5), 1787–1812. https://doi.org/10.1111/brv.70024
- **Invasion of the four kingdoms: the parasite journey across plant and non-plant hosts.** (2025). https://pubmed.ncbi.nlm.nih.gov/39616537/
- **Parasite evolution of host manipulation strategies with fluctuating ecological dynamics.** (2024). *Journal of Evolutionary Biology*. https://doi.org/10.1093/jeb/voae016

---
**Research status:** Synthesis only. No runtime code, gameplay implementation, tests, audits, performance benchmarks or validation results are claimed.
