# Seedrift Research: Host–Parasite Coevolution, Immune Ecology, Pathogen Evolution and Disease Dynamics

**Research date:** 2026-12-02  
**Scope:** host defense, parasite strategies, immune evolution, microbiome-mediated resistance, infection ecology, transmission networks, disease-driven selection, and eco-evolutionary feedback.  
**Status:** research and architecture proposal only. No generalized immune system, pathogen evolution, infection transmission, or epidemic solver is claimed implemented in Seedrift.

## Executive synthesis

Host–parasite interactions are reciprocal evolutionary systems. Hosts evolve barriers, recognition, physiological defenses, behavior, and tolerance; parasites evolve entry strategies, resource acquisition, immune evasion, transmission, and persistence. These adaptations create changing selection pressures rather than a one-way arms race. Outcomes depend on host genotype, parasite genotype, environment, microbiome, contact networks, and infection history.

A crucial distinction is **resistance versus tolerance**. Resistance reduces pathogen burden or establishment; tolerance reduces the damage caused by a given burden. These can evolve independently and produce very different ecological outcomes. A tolerant host may remain infectious for longer, while a resistant host may reduce transmission but pay substantial immune costs.

The microbiome adds another ecological layer. Resident organisms can resist pathogen establishment through resource competition, niche occupation, inhibitory metabolites, and immune modulation. But microbiomes are not universally protective: some resident taxa facilitate infection, and perturbations can alter the balance.

For Seedrift, the strongest design is a multiscale infection ecology built from explicit exposure, establishment, within-host burden, host damage, shedding, transmission, and evolutionary feedback. Disease should emerge from ecological contact and environmental persistence, not from arbitrary random damage ticks.

## 1. Host–parasite coevolution

### 1.1 Reciprocal selection

A parasite's success depends on host traits such as receptor availability, barrier integrity, immune recognition, behavior, and physiology. Host fitness depends on parasite traits such as infectivity, replication, immune evasion, virulence, and transmission.

Selection is reciprocal:
- host defenses change which parasite variants can establish;
- parasite variation changes which host defenses are effective;
- environmental conditions change the relative costs and benefits of each strategy;
- transmission structure determines which adaptations spread.

A simple conceptual fitness representation is:

\[
W_H = W_0 - D(P,H,E) - C_{defense}(H,E)
\]

\[
W_P = R(P,H,E) - C_{evasion}(P,E) - C_{transmission}(P,E)
\]

where host damage and parasite reproduction depend on parasite phenotype P, host phenotype H, and environment E. These are bookkeeping abstractions, not universal empirical equations.

### 1.2 Genotype-by-genotype interactions

Infection success is often specific to combinations of host and parasite genotypes. A host genotype that resists one parasite genotype may be susceptible to another. Consequently, population averages can hide substantial interaction structure.

The 2026 synthesis by Graham and Chang van Oordt emphasizes genotype-dependent infection outcomes as a mechanism that can maintain variation in host and parasite populations. This argues against a single scalar “host resistance” or “pathogen strength” parameter.

Seedrift implication: if evolutionary variation is ever modeled, represent compatibility as an interaction between bounded host-defense and parasite-trait descriptors. Do not give every parasite a universal infectivity rating against every host.

### 1.3 Arms races and fluctuating selection

Two broad dynamics are useful:
- **Directional arms race:** one side evolves a countermeasure, the other evolves a counter-countermeasure, potentially escalating investment.
- **Fluctuating selection:** common host or parasite variants lose advantage as the opposing population adapts, allowing rare variants to recover.

These are not mutually exclusive, and real systems can show mosaics across traits and timescales. A model should not assume that every interaction produces ever-increasing virulence or defense.

### 1.4 Specificity, generalism and trade-offs

A parasite specialized on one host may exploit it efficiently but struggle on other hosts. A generalist may infect several species but perform less well on each. Host specialization can similarly trade broad defense for targeted recognition.

Trade-offs can arise from receptor use, replication speed, environmental survival, immune evasion, host damage, and transmission route. Their existence and strength are system-specific; do not hard-code a universal specialist-generalist law.

## 2. Resistance, tolerance and disease severity

These are distinct host strategies.

### 2.1 Resistance

Resistance reduces infection probability, pathogen replication, or pathogen burden. It may involve:
- physical barriers and surface chemistry;
- recognition of conserved microbial patterns;
- cellular engulfment or killing;
- antimicrobial peptides and reactive chemistry;
- adaptive immune recognition and memory in organisms that possess it;
- behavioral avoidance and grooming;
- microbiome-mediated exclusion.

Resistance can carry energetic, tissue-damage, and immunopathology costs.

### 2.2 Tolerance

Tolerance limits fitness loss at a given pathogen burden. It may involve tissue repair, damage control, metabolic compensation, antioxidant systems, and reduced inflammatory injury.

Tolerance is not the same as pathogen clearance. A tolerant host can remain infected and potentially transmit the parasite. A disease model must therefore track pathogen burden and host damage separately.

### 2.3 Virulence is context-dependent

Virulence is the harm caused to the host, measured relative to an explicit outcome. It is not identical to replication rate. Higher replication can increase transmission in some settings but can also shorten host survival, reduce host mobility, or impair transmission opportunities.

The relationship between virulence and transmission depends on the transmission route, host behavior, infection duration, and environmental persistence. There is no universal rule that pathogens evolve toward either maximum or minimum virulence.

### 2.4 Immunopathology and collateral damage

Host defense can itself damage tissues. Inflammation, oxidative attack, fever, clotting, and immune-cell activity can produce collateral effects. Defense investment should therefore have both protective benefits and physiological costs.

For game simulation, separate:
- pathogen-mediated damage;
- defense-mediated tissue damage;
- repair and recovery;
- persistent functional impairment.

This avoids attributing every illness effect directly to pathogen load.

## 3. Defense architectures across life

There is no single universal immune system. Plants, fungi, invertebrates, and vertebrates use overlapping principles but distinct mechanisms.

### 3.1 Constitutive and inducible defenses

Constitutive defenses are continuously present, such as physical barriers or baseline antimicrobial chemistry. Inducible defenses activate after detection or damage.

Inducible responses can save resources when threats are rare, but they have detection and activation delays. Constitutive defenses can provide immediate protection but impose ongoing costs.

### 3.2 Innate recognition and effector response

Many organisms detect conserved microbial features or signs of cellular damage. Recognition can trigger barriers, antimicrobial molecules, cellular responses, and signaling cascades.

Recognition is imperfect. Some harmless organisms share features with pathogens; some pathogens hide or modify recognizable features. A realistic abstraction needs false positives, false negatives, and response costs.

### 3.3 Adaptive immunity

Jawed vertebrates possess highly diversified adaptive immune systems involving B and T lymphocytes, antigen-specific receptors, clonal expansion, and memory. This architecture should not be projected onto all Seedrift species.

For non-vertebrate or fictional organisms, use distinct defense architectures: innate recognition, antimicrobial secretions, phagocytic cells, melanization-like cascades, symbiotic defenses, behavioral defenses, or other authored capabilities. Do not make all organisms miniature mammals.

### 3.4 Immune memory and priming

Immune memory is not one universal mechanism. Adaptive immune memory, trained innate responses, plant immune priming, and persistent physiological conditioning differ in molecular basis, duration, specificity, and inheritance.

A simulation should label memory by mechanism and persistence rather than storing one generic immunity flag. Prior exposure can change future response, but memory may decay, be costly, or fail against antigenically different variants.

## 4. Microbiome ecology and colonization resistance

Resident microbial communities can prevent or limit pathogen establishment. Current reviews emphasize that colonization resistance emerges from the interaction of microbial composition, metabolism, host immunity, and environmental conditions rather than from one protective taxonomic group.

### 4.1 Resource and niche competition

Resident microbes may consume limiting nutrients, occupy attachment sites, alter local pH or oxygen, and produce metabolites that constrain invaders. The outcome depends on local spatial structure and resource availability.

### 4.2 Inhibitory products and contact-dependent interference

Microbes can produce bacteriocins, acids, reactive metabolites, or other inhibitory compounds. Some interactions require close contact. These mechanisms have production costs and may harm non-target community members.

### 4.3 Host-mediated microbiome shaping

Host barriers, secretions, antimicrobial peptides, immune signaling, mucus properties, and nutrient allocation shape microbial communities. In turn, resident microbes can affect host immune development and response.

This is a feedback system, not a one-directional “good bacteria protect host” rule.

### 4.4 Facilitation and dysbiosis

Some resident microbes can facilitate pathogen establishment by releasing nutrients, damaging barriers, changing local conditions, or suppressing competing taxa. Disturbance can remove colonization resistance, but a community shift is not automatically pathological.

For Seedrift, preserve the distinction between:
- microbiome composition;
- microbial functional activity;
- host immune state;
- pathogen abundance;
- tissue damage;
- environmental exposure.

## 5. Parasite strategies and counter-defense

Parasites can alter the host environment and exploit host physiology. Mechanisms vary widely across viruses, bacteria, fungi, protists, helminths, and ectoparasites.

### 5.1 Entry and tissue tropism

Entry depends on compatible receptors, physical barriers, local chemistry, temperature, and tissue state. Tissue tropism is not merely a species-level label; it can vary with developmental stage, host condition, and parasite genotype.

### 5.2 Immune evasion

Strategies include:
- antigenic variation;
- molecular mimicry;
- masking or shielding recognizable structures;
- interference with host signaling;
- intracellular persistence;
- suppression or redirection of host responses;
- redundant invasion routes;
- timing replication to exploit immune gaps.

No single parasite uses all strategies. Evasion has costs and may create trade-offs in replication, transmission, or environmental survival.

### 5.3 Latency, dormancy and persistence

Some parasites persist with low activity, occupy protected tissues, form durable environmental stages, or reactivate when conditions change. These states must be distinguished from death and from ordinary low abundance.

A latent state can preserve future transmission potential while reducing current detectability. It can also incur maintenance costs or be vulnerable to environmental stress.

### 5.4 Transmission-stage specialization

Some parasites produce distinct stages adapted for within-host growth, environmental persistence, or host-to-host transmission. These stages can have different resource needs and survival limits.

Seedrift implication: separate within-host burden from infectious environmental propagules. A host with high internal burden is not necessarily shedding a high infectious dose at every moment.

## 6. Transmission ecology

Transmission is an encounter-and-establishment process. It depends on infectious output, contact structure, route, environmental survival, and recipient susceptibility.

### 6.1 Direct transmission

Direct transmission can occur through contact, grooming, bites, mating, or close-range droplets. Contact networks depend on movement, social structure, territoriality, and seasonal behavior.

### 6.2 Environmental transmission

Environmental stages can persist in soil, water, surfaces, detritus, or aerosols. Persistence depends on temperature, moisture, radiation, pH, salinity, chemistry, and material properties.

Environmental concentration is not automatically infectious dose. Viability and infectivity may decay at different rates.

### 6.3 Vector-borne transmission

A vector can acquire, maintain, and transmit a pathogen through a distinct life cycle. Vector abundance, biting behavior, competence, development, and climate suitability all matter. A vector is not merely a passive contact event.

### 6.4 Density, frequency and network dependence

Transmission may depend on host density, contact frequency, network degree, or specific behaviors. Density-dependent and frequency-dependent transmission can produce different outcomes.

A well-mixed population approximation can fail when contacts are clustered, seasonal, directional, or separated by habitat barriers.

### 6.5 Basic reproduction number and effective reproduction

The basic reproduction number R0 is a threshold concept defined under specified conditions for a susceptible population and a particular model. It is not a fixed property of a pathogen independent of host ecology.

The effective reproduction number changes with immunity, behavior, environment, and population composition. Avoid presenting a single R value as universal across biomes or seasons.

## 7. Environmental disease ecology and spillover

Disease emergence is a system-level process involving pathogen traits, host network architecture, environmental persistence, and ecological change. Recent 2026 work proposes a pathogen-agnostic framework in which spillover emerges from interacting ecological and evolutionary drivers rather than a single event.

Important drivers include:
- host range and compatibility;
- host abundance and movement;
- contact between species;
- habitat fragmentation and disturbance;
- climate and seasonal conditions;
- environmental pathogen persistence;
- vector ecology;
- host stress and nutritional condition;
- microbiome and immune state;
- pathogen evolvability.

Spillover should be a low-frequency, evidence-driven event in a model, not an arbitrary random event whenever two species occupy one region. Exposure, establishment, onward transmission, and sustained circulation are separate stages.

## 8. Eco-evolutionary feedbacks

Disease changes population sizes, age structure, movement, behavior, and community composition. Those changes feed back into transmission and selection.

Examples:
- mortality reduces host density but may increase dispersal or alter contact networks;
- sublethal infection changes foraging, migration, mating, or predator avoidance;
- tolerant hosts may maintain pathogen circulation;
- resistant genotypes may become common, changing parasite selection;
- parasite pressure can alter host diversity and species interactions;
- microbiome disruption can change host susceptibility;
- climate shifts can alter both host range and pathogen persistence.

Disease can regulate populations, but strong outbreaks do not automatically stabilize ecosystems. They may cause local extinction, community reorganization, or long-lived ecological legacies.

## 9. Quantitative abstractions

These equations are candidate engineering abstractions. Their parameters require calibration or transparent design assumptions.

### 9.1 Exposure pressure

For host i:

\[
\lambda_i(t)=\sum_j c_{ij}(t)\,q_j(t)\,\beta_{ij}(E)
\]

where c is contact intensity with source j, q is infectious output, and beta is route- and environment-dependent transmission efficiency.

### 9.2 Establishment probability

\[
P_{est}=f(D_{received}, S_{host}, B_{barrier}, M_{resident}, V_{pathogen})
\]

where received dose, host susceptibility, barrier state, resident microbiome function, and pathogen traits jointly determine establishment. Do not assume a linear dose-response without evidence.

### 9.3 Burden and clearance

A simplified within-host balance could be:

\[
\frac{dP}{dt}=G(P,E,H)-K(P,I,H)-L(P)
\]

where G is pathogen growth, K is immune/microbiome-mediated suppression, and L is other loss or clearance. Growth may saturate; resource limitation and spatial compartments can matter.

### 9.4 Damage and tolerance

\[
\frac{dD}{dt}=aP+bI-cR
\]

where D is accumulated damage, P pathogen burden, I defense-associated collateral injury, and R repair. Coefficients are phenotype- and tissue-specific. This formulation makes explicit that pathogen and immune activity can both contribute to harm.

### 9.5 Infectious shedding

\[
Q_{shed}=g(P, stage, host\_state, route)
\]

Internal burden and shedding are not interchangeable. Stage-specific shedding and environmental viability need separate state variables.

## 10. Proposed Seedrift architecture

The current project research context includes regional ecology, deterministic simulation, dormant individual fauna records, atmospheric and hydrological systems, fungal ecology, biological communication, ecological archives, and resource indexing. These are possible integration points, not evidence that a disease system exists.

### 10.1 Typed entities

A future disease ecology system should distinguish:
- pathogen species/strain descriptor;
- infectious stage and viability;
- host susceptibility profile;
- host resistance profile;
- host tolerance and repair profile;
- immune response state;
- microbiome functional profile;
- infection episode;
- environmental reservoir;
- transmission event;
- pathogen lineage and mutation history.

### 10.2 Infection episode lifecycle

A candidate state progression:

1. **Unexposed:** no recorded exposure.
2. **Exposed:** infectious material contacted host; establishment unresolved.
3. **Incubating:** establishment occurred, burden may be below detection.
4. **Active:** burden and shedding can rise or fall.
5. **Controlled:** host defenses suppress burden; residual infection may remain.
6. **Latent/persistent:** low activity with possible reactivation, if the pathogen supports it.
7. **Cleared:** viable pathogen is no longer present in the host under model resolution.
8. **Dead host / archived reservoir:** infection material may persist in the environment or detritus if biologically viable.

These are not universal disease stages; individual pathogen profiles should define valid transitions.

### 10.3 Integration points

- **RegionSimulation:** coarse regional prevalence, environmental reservoirs, and population-level disease effects.
- **Ecosystem:** host encounter structure, species susceptibility, population consequences.
- **AtmosphereController / hydrology:** only pathogens with supported airborne or waterborne stages should use those transport channels.
- **Fungal ecology and microbiome:** resident microbial competition and facilitation, using explicit functional effects.
- **Creature physiology:** resistance, tolerance, behavior, energetic costs, and recovery.
- **Biological communication:** infection cues and alarm signals only where a species has an authored sensory/communication mechanism.
- **Ecological archives:** environmental persistence and imperfect historical evidence, without treating DNA detection as proof of viable infection.
- **SaveManager:** versioned infection and reservoir snapshots with deterministic identity.

### 10.4 Species-specific defense profiles

Do not assign vertebrate-like adaptive immunity to every creature. A profile can declare capabilities such as:
- physical barrier;
- constitutive antimicrobial chemistry;
- inducible innate response;
- phagocytic or encapsulation-like defense;
- adaptive recognition and memory;
- microbiome-mediated resistance;
- behavioral avoidance;
- tissue repair and tolerance.

Capabilities should be species-authored and bounded.

## 11. Fidelity tiers and computational budgets

- **Near:** explicit infection episodes, exposure events, host response, shedding, and local transmission.
- **Mid:** cohort-level prevalence and burden distributions, with explicit records for consequential individuals.
- **Far:** regional incidence, reservoir viability, host population effects, and broad evolutionary frequencies.
- **Dormant:** deterministic advancement of infection stage, burden, damage, and recovery using saved state; no invented unobserved contacts.

Pathogen mutation and host evolution should run on slower generation timescales than within-host physiology. A single global update frequency would conflate incompatible processes.

## 12. Conservation, causality and safety of the simulation model

1. **Viability accounting:** pathogen particles or propagules are created, transferred, degraded, or destroyed explicitly.
2. **Stage accounting:** a transition between within-host and environmental stages must not duplicate infectious material.
3. **Transmission provenance:** every infection has an exposure route or an explicit seeded initial condition.
4. **No omniscient diagnosis:** hosts respond to sensed cues, not hidden pathogen variables.
5. **Resistance/tolerance separation:** lowering damage must not silently imply lower pathogen burden.
6. **Immune cost:** defense activity consumes bounded resources and can cause collateral damage.
7. **Microbiome context:** resident organisms can protect, facilitate, or have neutral effects.
8. **Evolutionary trade-offs:** mutation does not provide free improvements to all pathogen traits.
9. **Population reconciliation:** births, deaths, migration, and disease prevalence must remain consistent.
10. **Determinism:** stable event order, seeded variation, and bounded mutation ensure reproducible simulation.
11. **Uncertainty:** unknown exposure and infection state must remain uncertain until resolved by modeled evidence.
12. **No disease sensationalism:** use fictional ecological abstractions; do not turn this into real-world pathogen engineering guidance.

## 13. Future validation scenarios

Design scenarios only; none have been run.

- **Resistance versus tolerance:** two host profiles with equal exposure show distinct burden and damage trajectories.
- **Genotype compatibility:** host resistance varies across parasite genotypes, preserving interaction-specific outcomes.
- **Immune cost:** a constitutive defense trades baseline energy for reduced establishment.
- **Inducible delay:** delayed response permits early burden growth before control.
- **Immunopathology:** stronger defense reduces pathogen burden but increases collateral damage under a specified parameter regime.
- **Microbiome colonization resistance:** nutrient competition and inhibitory metabolites reduce establishment only when local resources and transport permit.
- **Microbiome facilitation:** a resident community can create a resource niche that benefits a pathogen.
- **Environmental decay:** pathogen viability changes with temperature, moisture, radiation, and substrate.
- **Shedding distinction:** high internal burden does not guarantee high infectious shedding.
- **Contact network:** equal population sizes but different contact structures produce different transmission outcomes.
- **Spillover stages:** exposure does not guarantee establishment, and establishment does not guarantee sustained onward transmission.
- **Evolutionary trade-off:** a strain with improved host entry pays a cost in environmental survival or another explicit trait.
- **Dormant simulation:** offline disease progression matches a deterministic fine-grained reference within declared approximation bounds.
- **Population accounting:** infection, death, recovery, and migration preserve regional population totals.

## 14. Evidence boundaries and common errors

Well-supported foundations:
- host and parasite traits reciprocally shape selection;
- resistance and tolerance are distinct;
- infection outcomes can depend on genotype combinations;
- microbiome-mediated colonization resistance is context-dependent and involves both microbial and host mechanisms;
- transmission depends on contact, environment, host state, and pathogen traits;
- ecological and evolutionary processes can feed back across scales.

Active research:
- how best to bridge within-host immune mechanisms with population-level pathogen evolution;
- how microbiome effects generalize across wild host taxa and changing environments;
- how to infer causal mechanisms from field co-occurrence and metagenomic observations;
- how to predict spillover from interacting ecological and evolutionary indicators.

Game-design extrapolations:
- the proposed infection episode states;
- typed resistance/tolerance profiles;
- regional disease ledgers;
- multiscale pathogen lineage descriptors;
- the specific fidelity tiers and validation scenarios.

Avoid:
- treating every parasite as a virus or bacterium;
- treating every host as having vertebrate adaptive immunity;
- equating resistance with tolerance;
- equating pathogen burden with virulence or shedding;
- assuming all microbiome members are protective;
- assuming infection always produces symptoms;
- assuming every exposure establishes infection;
- assuming more virulence always means more transmission;
- treating environmental DNA as proof of viable pathogen;
- treating spillover as a single contact event;
- assuming disease automatically stabilizes population dynamics.

## 15. Selected scientific sources

1. Graham, A. L. & Chang van Oordt, D. A. (2026). “Dynamism under the hood: Coevolutionary maintenance of variation in hosts and parasites.” *PLOS Biology* 24(10): e3004045. https://doi.org/10.1371/journal.pbio.3004045
2. Jamaleddine, H. et al. (2026). “From host to population: Bridging the viral immuno-evolutionary gap.” *Immunity* 59(1), 17–28. https://doi.org/10.1016/j.immuni.2025.12.001
3. Li, N. & Guo, X. (2026). “The gut microbiota and host immunity synergistically orchestrate colonization resistance.” *Gut Microbes* 18(1): 2611545. https://doi.org/10.1080/19490976.2025.2611545
4. Liang, L., Yang, Z. & Fu, X. (2026). “Ecology of the gut microbiota and colonization resistance: mechanisms and therapeutic implications.” *FEMS Microbiology Ecology* 102(1): fiaf124. https://doi.org/10.1093/femsec/fiaf124
5. Woelfel, S., Salvado Silva, M. & Stecher, B. (2024). “Intestinal colonization resistance in the context of environmental, host, and microbial determinants.” *Cell Host & Microbe* 32(6), 820–836. https://doi.org/10.1016/j.chom.2024.05.002
6. “Integrating the Microbiome Into Infection Ecology and Evolution in Wild Animals.” (2026). *Molecular Ecology* 35(5): e70281. https://doi.org/10.1111/mec.70281
7. Olowu, B. I. et al. (2026). “A testable eco-evolutionary framework for zoonotic emergence.” *Infection, Genetics and Evolution* 144: 106001. https://doi.org/10.1016/j.meegid.2026.106001
8. Shang, J. et al. (2026). “Bacteriophage-bacteria coevolution: from molecular arms races to ecological and applied perspectives.” *Archives of Microbiology* 208(12). https://doi.org/10.1007/s00203-026-05221-w
9. Feronato, S. G. & Silveira, G. F. (2026). “From Darwinism to the modern age: How current evolutionary paradigms could change the understanding of host-virus coevolutionary processes – a comprehensive review.” *Next Research* 11: 102069. https://doi.org/10.1016/j.nexres.2026.102069
10. Yang, Y. et al. (2026). “Molecular dialogue between parasites and hosts: Interactions and coevolution.” *Molecular and Biochemical Parasitology* 268: 111791. https://doi.org/10.1016/j.molbiopara.2026.111791

