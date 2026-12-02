# Sensory Ecology, Behavioral Immunity, and Ecological Disease-Defense Networks

**Date:** 2026-12-02  
**Scope:** Scientific research and proposed Seedrift abstractions; no runtime implementation  
**Repository context:** Godot 4.3, deterministic regional ecology, explicit and dormant fauna, fungal ecology, atmospheric and hydrological systems, spatial indexes, and bounded simulation

## Executive synthesis

Host–parasite ecology is a coupled information-and-risk problem. Parasites must detect, approach, enter, and persist in hosts; hosts can alter exposure before infection, remove or suppress parasites after contact, tolerate damage, and recruit partners or environmental structures into defense. Predators, scavengers, cleaners, symbionts, and competitors change these processes indirectly as well as directly.

The central design insight is that **disease defense is distributed across sensory systems, behavior, physiology, social organization, trophic interactions, and environmental modification**. A single “immune strength” statistic cannot represent this. A more faithful model separates:
1. cue production and transport;
2. sensory detection and uncertainty;
3. host-finding or host-avoidance decisions;
4. contact and exposure;
5. establishment and within-host burden;
6. damage, resistance, and tolerance;
7. shedding and transmission;
8. predation, cleaning, symbiosis, and environmental reservoirs;
9. the costs and evolutionary feedbacks of all defenses.

This document is a research synthesis and design proposal. It does not claim that these systems have been implemented in Seedrift.

## 1. Parasite sensory ecology: finding a host is a sequence

### 1.1 Multimodal host detection

Host-seeking organisms rarely depend on one universal “host scent.” Detection can combine:
- volatile chemicals and odor blends;
- carbon dioxide and other respiratory or metabolic products;
- temperature gradients and thermal radiation;
- humidity and water-vapor gradients;
- visual contrast, color, movement, and silhouette;
- vibration, substrate motion, sound, and airflow;
- contact chemoreception and taste;
- host-associated microbial odors and environmental context.

The importance of each modality changes with distance, life stage, habitat, wind, background noise, and sensory condition. Mosquito host seeking is a clear example: CO2 and host odors can gate the use of thermal infrared cues at intermediate range, while convection heat, humidity, and contact taste become important at close range. This is a sequence of conditional cues, not a single detection radius. Parasitic nematodes also use life-stage-specific CO2 responses; attraction and repulsion can serve different phases of dispersal and host entry.

### 1.2 Sequential search and cue reliability

A plausible search pipeline is:
1. **Habitat activation:** environmental conditions place the parasite in a searching state.
2. **Long-range orientation:** broad chemical or visual cues bias movement.
3. **Intermediate localization:** cue gradients and wind or substrate transport refine direction.
4. **Close-range confirmation:** heat, humidity, contact chemistry, or mechanical cues confirm a potential host.
5. **Host acceptance:** suitability, defense, host species, and parasite life stage affect whether contact proceeds.
6. **Entry or attachment:** specialized behaviors operate at the host surface or entry site.

A cue can be detectable but unreliable. CO2 may indicate an animal, microbial respiration, decomposing material, or a cave pocket. Heat may indicate a host, sun-warmed stone, or geothermal vent. Odor plumes are turbulent and intermittent; the strongest instantaneous concentration need not point directly to the source. Sensory decisions should therefore depend on temporal sampling, plume intermittency, cross-modal agreement, and prior experience.

### 1.3 Sensory trade-offs and compensation

Sensory systems are costly to develop and maintain. Selection can favor sensitivity to a relevant cue, but greater sensitivity may increase false alarms, distraction, or attraction to non-host sources. Loss or impairment in one modality can sometimes produce compensatory changes in another. Such compensation should be treated as a possible evolved or plastic response, not as a guaranteed rule.

Parasite sensory systems can also change across developmental stages. A dispersal stage may avoid a cue associated with its current source, while an infective stage is attracted to the same cue when it signals a host entry route. The meaning of a cue is therefore conditional on internal state.

### 1.4 Sensory ecology as information theory

A useful abstraction distinguishes:
- **signal:** a measurable physical or chemical field;
- **cue:** a signal correlated with a relevant ecological state;
- **receptor response:** the organism's noisy sensory measurement;
- **belief or estimate:** inferred host presence, direction, or suitability;
- **decision:** movement, approach, rejection, attachment, or waiting;
- **outcome:** actual encounter and infection opportunity.

A sensory estimate is not ground truth. Model false positives and false negatives explicitly. If the cue source is ambiguous, confidence should remain low even when the signal is strong.

## 2. Host behavioral immunity: defense begins before infection

### 2.1 Avoidance

Hosts may reduce contact with infectious stages, contaminated substrates, infected conspecifics, or high-risk habitats. Strategies include:
- avoiding contaminated food and water;
- choosing nesting, resting, or breeding sites with lower parasite pressure;
- changing foraging time or route;
- reducing movement through parasite-rich microhabitats;
- altering aggregation or contact rates;
- avoiding visibly or chemically abnormal individuals;
- avoiding vectors or vector-associated cues.

Avoidance is not always behavioral. Morphology, chemical secretions, phenology, habitat construction, and life-cycle timing can reduce contact. The relevant functional quantity is the change in exposure probability, not whether the defense looks like a conscious choice.

### 2.2 Removal and grooming

After parasites attach, hosts can groom, preen, scratch, rub, bathe, shake, or recruit social partners to remove them. Grooming can reduce ectoparasite load but consumes time and energy, can create wounds, and may expose the host to additional risk. Social grooming can combine parasite removal with bonding and coalition maintenance, making the net effect context-dependent.

Removal is distinct from resistance that prevents parasite establishment or replication. It is also distinct from tolerance, which reduces damage without necessarily reducing parasite burden.

### 2.3 Self-medication and environmental medicine

Some animals alter diet or use environmental materials in ways that can reduce infection or its costs. Examples studied include ingestion of plant secondary compounds, use of antimicrobial materials in nests, and selective exposure to substances with medicinal effects. These behaviors can be dose-dependent: a compound that suppresses parasites at one dose can be toxic or nutritionally costly at another.

For simulation, do not assign a universal “medicinal plant” property. The effect should depend on pathogen identity, host physiology, dose, route, timing, and side effects. Evidence for self-medication is strongest when behavior changes with infection or parasite risk and improves host fitness relative to plausible alternatives.

### 2.4 Sickness behavior and motivational trade-offs

Infection can alter activity, feeding, exploration, social contact, thermoregulation, and risk-taking. These changes may be:
- host-regulated sickness responses that conserve energy or support defense;
- consequences of tissue damage, fever, or metabolic disruption;
- parasite-induced changes that affect transmission;
- interactions among all three.

Reduced movement may lower contact with vectors but also reduce food acquisition. Increased drinking may support hydration but increase contact with contaminated water. Isolation may reduce transmission but remove social protection. The same behavior can be adaptive in one ecological setting and costly in another.

### 2.5 Neural, endocrine, and immune integration

Behavioral and physiological defenses are not separate modules in real organisms. Immune signaling can influence neural and endocrine pathways; stress and reproductive state can alter immune allocation; sensory threat can change behavior before infection. A game model can represent this with a shared condition and resource budget, but should avoid implying that a single cytokine-like signal directly controls all behavior.

## 3. Parasite-induced behavioral change: causal discipline

Parasites may alter host movement, risk-taking, habitat choice, feeding, coloration, or predator susceptibility. Some changes plausibly increase transmission to the next host. Others may be incidental consequences of tissue damage, energy depletion, inflammation, or neurological disruption.

A strong adaptive-manipulation claim should ask:
1. Does the behavioral effect occur at the parasite life stage when it could improve transmission?
2. Is the effect independent of host compensatory responses and generalized sickness?
3. Does the altered behavior produce a net parasite fitness advantage, rather than merely correlate with transmission?
4. Is there evidence for a causal mechanism linking parasite activity to the host phenotype?

The 2026 causal framework emphasizes that many famous examples remain less firmly established than popular accounts suggest. A 2026 phylogenetic meta-analysis of trophically transmitted helminths found stage-specific effects: mature parasites more consistently increased host susceptibility to predation than immature stages, with stronger effects when the relevant predator was present. These results support stage-aware models, not a universal “mind control” mechanic.

For Seedrift, represent observed phenotype change separately from the hypothesis that the parasite caused it adaptively. Store evidence level, stage, candidate mechanism, and transmission effect. A disease state should not automatically grant a parasite a deliberate behavior-control ability.

## 4. Predator-mediated disease ecology

### 4.1 Healthy-herd effect

Predators may preferentially capture infected, weakened, slow, or conspicuous prey. If consumed prey and their infectious stages are removed from the transmission system, predation can reduce host density and disease prevalence. This is the classic healthy-herd mechanism.

### 4.2 Predator-spreader and amplification

Predation can instead increase transmission:
- partial attacks create wounds that facilitate infection;
- parasites or infectious material can be transferred mechanically between prey;
- predators can transport viable stages in gut contents or feces;
- prey change habitat use or aggregation under predation risk;
- predator-induced stress can alter host susceptibility;
- predators may remove healthy individuals more often, increasing the infected fraction among survivors.

A predator that eats an infected host is not automatically a disease-control agent. The infectious stage may survive digestion, be deposited elsewhere, or be transferred during an incomplete attack.

### 4.3 Selectivity is multidimensional

Predator choice can depend on size, age, movement, visibility, habitat, handling cost, nutritional value, defense, and infection-associated phenotype. Infection status may correlate with these traits without being directly detected. Predators can also avoid infected prey because of odor, taste, toxins, or reduced food quality.

Consequently, a model should not use a single parameter called “predators target sick prey.” It should separate:
- encounter probability;
- detection probability;
- attack decision;
- capture success;
- handling and consumption;
- infectious-stage survival;
- deposition or transfer;
- prey demographic class and infection state.

### 4.4 Trophic cascades and indirect effects

Predators alter prey abundance, behavior, and spatial distribution. These changes can alter vector abundance, host contact networks, habitat contamination, and the abundance of alternative hosts. Removing one host species may reduce a pathogen reservoir, or it may redirect vectors toward a more competent host. Predator effects can therefore reverse across spatial and temporal scales.

The proper outcome is a measured change in incidence, prevalence, burden, or transmission—not an assumed “biodiversity dilution” benefit.

## 5. Ecological defense networks

### 5.1 Social immunity

Group-living organisms can defend one another through grooming, hygienic removal, nest sanitation, corpse removal, quarantine-like avoidance, collective nest maintenance, and coordinated changes in contact. These actions may protect the group while imposing costs on the individual performing them.

Social immunity requires explicit social context: recognition, repeated contact, group membership, role, and the cost of excluding or treating a partner. It should not be represented as a free group-wide disease-resistance bonus.

### 5.2 Cleaner mutualisms

Cleaner-client interactions can reduce ectoparasites or damaged tissue, but are not automatically stable or perfectly mutualistic. Cleaners may consume preferred client tissue or mucus instead of parasites; clients may punish or avoid poor service; cleaner availability and client density affect encounter rates. The interaction can range from mutualistic to exploitative depending on context.

### 5.3 Defensive symbionts and microbiomes

Microbial partners can inhibit pathogen establishment through resource competition, chemical inhibition, host immune priming, or occupation of attachment sites. Yet microbiomes can also facilitate infection, alter host susceptibility, or become harmful under changed conditions. The effect depends on strain, community composition, host genotype, diet, and environment.

For Seedrift, defensive symbionts should be modeled as a functional relationship with costs and transmission routes, not a permanent species trait that guarantees protection.

### 5.4 Ecosystem engineers and protective habitats

Organisms that build burrows, nests, biofilms, canopy structures, or modified soils can change pathogen survival and host exposure. A wet refuge may protect from desiccation but preserve infectious stages. A ventilated nest may reduce humidity-dependent pathogens but increase thermal stress. Habitat modification can thus create disease refuges or disease traps.

### 5.5 Defense networks are multiplex networks

The ecological defense system is not one social graph. It includes overlapping networks:
- host contact and transmission;
- grooming and cleaning;
- predator-prey interactions;
- vector-host contact;
- symbiont transmission;
- resource exchange;
- environmental transport through water, soil, air, and surfaces.

An edge can reduce one disease pathway while increasing another. For example, aggregation may improve collective defense but increase contact transmission. A cleaner can remove ectoparasites while moving among many clients and potentially transferring other agents.

## 6. A causal sequence for disease defense

A robust causal chain is:

\[
\text{environmental reservoir}
\rightarrow \text{cue field}
\rightarrow \text{sensing}
\rightarrow \text{decision}
\rightarrow \text{contact}
\rightarrow \text{exposure}
\rightarrow \text{establishment}
\rightarrow \text{burden}
\rightarrow \text{damage}
\rightarrow \text{shedding}
\]

Defense mechanisms act at different points:
- avoidance reduces contact or exposure;
- barriers reduce establishment;
- grooming removes attached parasites;
- resistance reduces establishment or burden;
- tolerance reduces damage at a given burden;
- social immunity changes group-level contact or removal;
- predation changes host and pathogen abundance and may remove or redistribute infectious stages;
- environmental engineering changes reservoir persistence and transport.

Do not collapse these into one infection probability. A host can be exposed without infection, infected without severe damage, or damaged while shedding little pathogen. A predator can reduce host prevalence while increasing environmental contamination.

## 7. Quantitative abstractions for research and simulation

These equations are candidate abstractions, not universal biological laws.

### 7.1 Multimodal detection

For cue modality \(m\), let \(s_m\) be signal strength, \(b_m\) background noise, and \(q_m\) sensory condition. A bounded modality score can be:

\[
d_m = \sigma\left(\alpha_m\frac{s_m}{b_m+\epsilon}+\beta_m q_m-\theta_m\right)
\]

where \(\sigma\) is a logistic function and \(\theta_m\) is a threshold. Cross-modal integration should account for conditional dependence; multiplying all scores as if independent can exaggerate confidence.

### 7.2 Exposure

A simple exposure hazard over interval \(\Delta t\):

\[
H_{exp}=\int_t^{t+\Delta t} \lambda(x(\tau),\tau)\,a(\tau)\,d\tau
\]

where \(\lambda\) is local infectious pressure and \(a\) is host contact/availability. The probability of at least one exposure under a Poisson approximation is \(1-e^{-H_{exp}}\). This is not infection probability.

### 7.3 Behavioral avoidance payoff

\[
U_{avoid}=C_{infection\ avoided}-C_{foraging}-C_{travel}-C_{missed\ social\ benefit}
\]

Avoidance should occur only when expected benefit exceeds its opportunity cost, with imperfect information and species-specific decision rules.

### 7.4 Resistance and tolerance

Resistance changes pathogen burden dynamics, for example:

\[
\frac{dP}{dt}=rP-k_{host}P
\]

Tolerance changes damage at a given burden, for example:

\[
\frac{dD}{dt}=\alpha P-\tau_{host}
\]

These are schematic. A more realistic model may include saturating damage, tissue repair, immune pathology, and stage-specific parasite growth. Resistance and tolerance must remain separately observable.

### 7.5 Predator–host–pathogen coupling

For susceptible \(S\), infected \(I\), predator \(R\), and infectious environmental reservoir \(E\), a minimal model can include:

\[
\frac{dI}{dt}=\beta S I + \beta_E S E - \gamma I - \mu_I I - c_I(R)I
\]

where \(c_I(R)\) is selective removal of infected hosts. Add a separate environmental transfer term if predators deposit viable infectious stages. This makes clear why predator effects can change sign.

### 7.6 Social defense

A group defense term should depend on participation, contact structure, recognition accuracy, and resource cost:

\[
D_g=f(n_{helpers},p_{recognition},p_{contact},c_{action},\text{group topology})
\]

A group with many helpers can still be vulnerable if helpers contact the wrong individuals, cannot identify infectious material, or exhaust their energy budget.

## 8. Proposed Seedrift architecture

### 8.1 Keep disease state decomposed

A future pathogen record could distinguish:
- pathogen or parasite identity and life stage;
- host compatibility;
- exposure count or cumulative exposure hazard;
- establishment state;
- within-host burden;
- tissue damage and physiological cost;
- resistance and tolerance traits;
- shedding rate and infectiousness;
- recovery, latency, chronic carriage, and death;
- uncertainty and evidence provenance.

Do not make every exposure create infection. Do not make burden, damage, and shedding interchangeable.

### 8.2 Sensory cue fields

Use existing atmosphere, hydrology, fungal ecology, and regional resource systems as possible cue-field sources. Candidate cue channels include volatile chemicals, CO2, heat, moisture, vibration, visual contrast, and contaminated substrate markers. These should have distinct units, decay, transport, and persistence. An odor plume should not be represented as a generic “scent radius” if wind and terrain matter.

The current atmosphere system is a bounded regional approximation; it is not a high-resolution turbulent plume solver. A future sensory layer must respect that fidelity and avoid claiming exact near-field gradients from coarse regional values.

### 8.3 Host behavioral policy

A host policy can evaluate:
- current hunger, thirst, energy, reproductive state, and stress;
- perceived infection cues and confidence;
- recent exposure and learned/innate avoidance;
- available alternative food, water, shelter, and social partners;
- predator risk and habitat quality;
- grooming or self-medication opportunity and cost.

Policy should be species-specific and deterministic under identical state, seed, and event ordering. Do not assume every creature can identify infection status; many should respond only to coarse cues.

### 8.4 Parasite host-finding profile

A parasite profile can define:
- active life stages;
- cue modalities and attraction/repulsion sign by stage;
- sensory threshold and noise;
- host species compatibility;
- habitat constraints;
- movement/attachment strategy;
- environmental survival window;
- transmission route and infectious-stage persistence.

The same cue may reverse sign across stages. Host specificity should arise from a combination of cues and compatibility, not a universal species-name lookup.

### 8.5 Predator disease interaction

A future predator profile can distinguish:
- prey preference by size, condition, movement, and habitat;
- infection cue response (attraction, avoidance, indifference, unknown);
- capture probability and partial-attack probability;
- pathogen survival through handling/digestion;
- contamination and deposition routes;
- scavenging and carcass contact.

Do not let predators infer hidden infection state unless they possess a modeled cue or detection mechanism.

### 8.6 Social and symbiotic defense

Potential future records include cleaner-client service events, grooming events, nest sanitation, defensive symbiont associations, group quarantine/avoidance, and environmental modification. Store who performed the action, who benefited, resource costs, pathogen class affected, and confidence in the outcome.

### 8.7 Fidelity tiers

- **Near:** explicit individuals, cue sampling, behavior decisions, contact events, grooming, predator selection, and disease progression.
- **Mid:** cohort-level exposure, avoidance, predator selectivity, and social-defense rates; preserve explicit identities for consequential actors.
- **Far:** regional pathogen pressure, reservoir persistence, host density, defense prevalence, and trophic flux.
- **Dormant:** deterministic advancement of stored host burden, condition, and aggregate interaction ledgers; no invented sensory encounters or individual decisions.

Promotion from aggregate to explicit simulation must reconstruct from saved state and deterministic rules without creating exposures, pathogens, or resource transfers for free.

## 9. Integration with Seedrift's existing systems

The repository context includes deterministic regional ecology, dormant fauna physiology and predation, spatial indexes, fungal ecology, hydrology, atmospheric gas transport, acoustic events, and persistence. These systems provide plausible integration points, not evidence that the proposed disease-defense network already exists.

Potential links:
- regional moisture and standing water can affect environmental survival of some infectious stages;
- atmospheric transport can move selected airborne cues or propagules at regional fidelity;
- fungal and microbial ecology can compete with or facilitate pathogens;
- dormant fauna records can carry burden, damage, shedding, and recovery state;
- predator encounters can change host density and potentially transfer infectious material;
- acoustic and visual cues can contribute to avoidance only where the creature's sensory capability supports them;
- ecological archives could record observed outbreaks, but observations must not be confused with true hidden state.

Do not force all pathogen classes into one environmental transport model. Waterborne, airborne, contact, vector-borne, trophic, and soil-associated transmission require different transport and survival assumptions.

## 10. Conservation, causality, and numerical safeguards

1. Exposure is not infection; infection is not disease; disease is not necessarily transmission.
2. Keep burden, damage, shedding, and infectiousness separate.
3. Do not count the same pathogen transfer both as host-to-host contact and environmental deposition.
4. Predation removes a host but may transfer or release infectious stages; account for both pathways exactly once.
5. Grooming and cleaning remove parasites only if the parasite stage is actually removable.
6. Self-medication has dose, toxicity, and opportunity costs.
7. Social defense consumes time, energy, and sometimes increases contact.
8. Cue detection is uncertain; never grant perfect knowledge of hidden infection.
9. Deterministic tie-breaking and stable IDs are required for reproducible regional simulation.
10. Bound cue queries, contact checks, and interaction events per simulation step.
11. Preserve population and pathogen ledgers through migration, death, predation, and region transfer.
12. Do not infer adaptation from correlation; store hypotheses and evidence levels.
13. Do not assume predators always reduce disease or biodiversity always dilutes it.
14. Do not assume all host behavioral changes are adaptive or parasite-directed.
15. Ensure dormant and aggregate models do not invent detailed behavior that was never simulated.

## 11. Research questions and future experiments

- How does cue reliability change host-finding success under turbulent or spatially heterogeneous conditions?
- When does multimodal sensing outperform a single highly sensitive modality?
- How do stage-specific sensory preferences alter parasite dispersal and host specificity?
- When does avoidance reduce infection enough to compensate for lost food or social opportunities?
- How do grooming, self-medication, and physiological immunity compete for energy?
- When does social defense lower transmission, and when does it amplify contact?
- Under what conditions do predators remove infectious stages versus redistribute them?
- How do selective predation on infected and uninfected prey alter prevalence, host density, and pathogen persistence?
- How do cleaner mutualisms change when client density, alternative food, or parasite abundance shifts?
- Which defense-network properties are robust to species turnover and environmental change?

A useful controlled comparison would hold pathogen biology constant while varying cue reliability, host sensory capacity, avoidance cost, predator selectivity, and environmental persistence. Track incidence, prevalence, burden, damage, shedding, host survival, and regional pathogen load separately.

## 12. Evidence boundaries and design risks

Strongly supported general findings:
- host-seeking parasites and vectors use multiple sensory modalities;
- sensory cue value can depend on life stage and distance;
- hosts use avoidance and other behavioral defenses before and after exposure;
- behavioral defenses have ecological and energetic trade-offs;
- predators can reduce or increase disease depending on selectivity and transmission mode;
- social, symbiotic, and cleaning interactions can modify parasite loads;
- parasite-induced host behavior requires careful causal interpretation.

Context-specific or unresolved:
- whether a particular behavior is adaptive manipulation;
- whether a predator removes or spreads a particular pathogen;
- the net disease effect of a cleaner or defensive symbiont;
- the degree to which animals identify infection versus respond to correlated cues;
- how much learning contributes relative to innate avoidance in a given host-parasite system.

Game-design extrapolations:
- the proposed cue-field API, behavioral policy, defense-network records, and fidelity tiers;
- any simplified detection equation or predator–pathogen coupling;
- using existing regional atmosphere/hydrology as proxies for pathogen transport.

Avoid anthropomorphic claims that parasites “want” to control hosts, predators “clean” populations, or social groups consciously quarantine infectious members unless the modeled species has a supported mechanism.

## 13. Selected scientific sources

1. Zhou, S.-Q. et al. (2026). “Adaptive host manipulation by parasites: From phenomena to a causal framework.” *Zoological Research*. https://pubmed.ncbi.nlm.nih.gov/43046731/
2. Hafer-Hahmann, N. (2026). “The Evolution and Ecology of Host Manipulation in Helminth Parasites: A Phylogenetic Meta-Analysis.” *Ecology Letters* 29(2), e70340. https://pubmed.ncbi.nlm.nih.gov/41707071/
3. “The sensory arsenal mosquitoes use to find us.” (2025). *Trends in Parasitology*. https://doi.org/10.1016/j.pt.2025.05.004
4. “Sensory behaviors of parasitic nematodes.” (2026). *Current Opinion in Neurobiology* 99, 103216. https://doi.org/10.1016/j.conb.2026.103216
5. Doherty, J.-F. et al. (2024). “An update and review of arthropod vector sensory systems: Potential targets for behavioural manipulation by parasites and other disease agents.” *Advances in Parasitology* 124, 57–89. https://doi.org/10.1016/bs.apar.2024.02.003
6. Gibson, A. K. & Amoroso, C. R. (2022). “Evolution and Ecology of Parasite Avoidance.” *Annual Review of Ecology, Evolution, and Systematics* 53, 47–67. https://doi.org/10.1146/annurev-ecolsys-102220-020636
7. “Integrating concepts of physiological and behavioral resistance to parasites.” (2023). https://pmc.ncbi.nlm.nih.gov/articles/PMC10266709/
8. “Avoidance of infection.” (2025). https://pmc.ncbi.nlm.nih.gov/articles/PMC12158420/
9. “Unhealthy herds and the predator–spreader: Understanding when predation increases disease incidence and prevalence.” (2023). *Ecology and Evolution*. https://doi.org/10.1002/ece3.9918
10. “Impacts of Selective Predation on Infection Prevalence and Host Susceptibility.” (2024). *Ecology and Evolution*. https://doi.org/10.1002/ece3.70778
11. Lopez, L. K. & Duffy, M. A. (2021). “Mechanisms by which predators mediate host–parasite interactions in aquatic systems.” *Trends in Parasitology* 37(10), 890–906. https://doi.org/10.1016/j.pt.2021.06.006
12. Caves, E. M. (2021). “The behavioural ecology of marine cleaning mutualisms.” *Biological Reviews* 96(6), 2584–2601. https://doi.org/10.1111/brv.12770
13. “Evolution of pathogen and parasite avoidance behaviours.” (2018). *Philosophical Transactions of the Royal Society B*. https://pmc.ncbi.nlm.nih.gov/articles/PMC6000144/
14. “Neural strategies in parasitic manipulation.” (2025). *Trends in Parasitology* 41(9), 806–819. https://doi.org/10.1016/j.pt.2025.07.007
15. “Insect self-medication: exploring nature's pharmacy and its role in insect well-being.” (2026). *Journal of Invertebrate Pathology*. https://doi.org/10.1016/j.jip.2026.108684

---
**Status:** Research synthesis and proposed architecture only. No gameplay code, tests, audits, validation runs, or PR/merge actions are included.
