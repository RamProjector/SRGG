# Seedrift Research: Cooperation, Competition, Symbiosis and Major Transitions in Biological Individuality

**Research date:** 2026-12-02  
**Scope:** evolutionary ecology, social evolution, symbiosis, conflict mediation, and the emergence or loss of higher-level biological individuality.  
**Status:** research and architecture proposal only. This document does not claim that Seedrift implements evolutionary game theory, group selection, organism-level conflict regulation, endosymbiotic integration, or multicellular development.

## Executive synthesis

Cooperation is not a single trait and does not arise from a universal rule that organisms benefit by helping one another. It can emerge through by-product benefits, shared interests, kin structure, repeated interaction, partner choice, spatial assortment, reciprocal exchange, policing, and ecological dependence. These mechanisms differ in the conditions they require and in how robust they remain when environments, population structure, or partner behavior change.

A second distinction is essential: **cooperation is not the same as a transition in individuality**. A colony, biofilm, mutualism, or temporary aggregation may coordinate behavior while its members remain independently reproducing evolutionary units. A stronger transition occurs when formerly independent units become integrated into a collective with heritable group-level variation, coordinated reproduction, division of labor, and mechanisms that constrain internal competition. Recent work emphasizes both the diversity of intermediate states and the possibility of reversals in individuality.

For Seedrift, the most useful abstraction is not a universal “cooperation score.” It is a set of typed relationships with explicit benefits, costs, dependence, transmission, conflict, and failure conditions. Simulated collectives should earn higher-level status only when the relevant evidence is present.

## 1. Cooperation has multiple evolutionary mechanisms

A cooperative act is a behavior or trait that provides a benefit to another individual. The evolutionary explanation depends on who pays the cost, who receives the benefit, and how those individuals are related or likely to interact again.

### 1.1 By-product mutual benefit

An actor performs an activity that benefits itself and incidentally benefits another. No special altruistic adaptation is required. Examples include organisms feeding near one another and incidentally changing local conditions, or group members gaining safety from shared habitat use.

Model implication: do not charge a cooperation cost unless the actor actually incurs one. A shared benefit can arise from overlapping resource use or a common environmental modification.

### 1.2 Kin selection and inclusive fitness

A costly behavior can spread when it increases the reproductive success of sufficiently related recipients. A common simplified condition is Hamilton's rule:

\[
rB > C
\]

where \(r\) is relatedness between actor and recipient, \(B\) is the recipient's fitness benefit, and \(C\) is the actor's fitness cost. This is a useful conceptual condition, not a universal plug-in formula: definitions, demographic assumptions, and the causal accounting of effects matter.

Relatedness is not simply family labels. It depends on population structure, reproductive variance, dispersal, and the probability that interacting individuals share inherited variants. Local clustering can increase assortment, but it can also increase competition among relatives for the same limiting resources.

### 1.3 Direct and indirect reciprocity

Direct reciprocity is favored when individuals interact repeatedly and can condition future behavior on past partner behavior. Indirect reciprocity depends on information about reputation or third-party behavior. Both require assumptions about recognition, memory, interaction probability, and information reliability.

A simulation should not assume perfect memory or omniscient reputation. Signals can be noisy, identities can be misrecognized, and records can become stale. Cooperation may collapse when encounters are too rare or when defection cannot be attributed reliably.

### 1.4 Spatial assortment and population viscosity

Limited dispersal can cause cooperators to interact more often with other cooperators. But limited dispersal also intensifies local resource competition. The net effect depends on the balance between assortment and competition, not on proximity alone.

For Seedrift's cyclic world, local neighborhoods and wrapped distance can shape interaction probabilities, but spatial proximity must not be treated as proof of kinship or shared interests.

### 1.5 Group augmentation and public goods

A larger or more productive group can improve the survival or reproduction of its members even if no individual intends to cooperate. Shared defense, collective thermoregulation, habitat engineering, and microbial extracellular matrices can create benefits that increase with group size.

Public goods create a vulnerability: individuals may receive benefits while contributing less. The benefit may be nonlinear, threshold-dependent, or congestible. A group that becomes too large can exceed local carrying capacity or suffer increased disease transmission.

## 2. Competition and cooperation coexist

Competition does not disappear when cooperation evolves. It can occur:
- between individuals for food, mates, shelter, or reproductive opportunities;
- between lineages within a host or collective;
- between symbiotic partners over exchanged resources;
- between groups for territory or shared resources;
- between levels of selection, such as cell-lineage fitness versus organism fitness.

A mutualism can be beneficial on average and still contain conflicts over exchange rates, timing, partner fidelity, or reproductive allocation. Benefits are conditional on environmental context and partner state.

### 2.1 Ecological context changes interaction outcomes

A partner may be beneficial under one resource regime and costly under another. A photosynthetic symbiont may provide carbon under adequate light but consume host resources when light is scarce. A nitrogen-fixing partner may be valuable when nitrogen is limiting but less useful when nitrogen is abundant and carbon is scarce.

Model implication: relationship outcomes should be calculated from exchanged resources and environmental constraints, not fixed species labels such as “friendly” or “hostile.”

### 2.2 Mutualism breakdown

Mutualisms can become parasitic, exploitative, or neutral when:
- partner abundance changes;
- one partner can obtain the benefit without paying its cost;
- environmental conditions change the value of exchanged resources;
- sanctions or partner choice fail;
- partner transmission changes;
- a new competitor or pathogen alters the payoff structure.

Do not represent mutualism as permanently positive affinity. Store observed exchanges and realized effects over time.

## 3. Mechanisms that stabilize cooperation

No single mechanism is required in every system. Mechanisms can reinforce or undermine one another.

### 3.1 Partner choice

Individuals preferentially associate with partners that provide greater benefits. Choice requires variation among potential partners and some ability to assess quality. Assessment can be costly and imperfect.

### 3.2 Partner fidelity feedback

When partners remain associated, benefits produced by one partner can improve the condition of the other, which in turn improves the first partner's environment. Fidelity can stabilize cooperation without perfect policing, but it can also trap partners in a deteriorating association if exit is difficult.

### 3.3 Sanctions and policing

A host can reduce resources supplied to a poorly performing symbiont; group members can punish or exclude defectors; policing can suppress internal competition. Sanctions themselves cost energy and may be inaccurate. False punishment can destroy beneficial partnerships.

### 3.4 Reproductive alignment

A collective becomes more integrated when lower-level members reproduce in ways that preserve the collective, rather than independently maximizing their own propagation. Vertical transmission can align host and symbiont interests because partners are inherited together. It is not sufficient by itself: mutation, differential replication, and resource conflicts can still generate internal selection.

### 3.5 Bottlenecks and high relatedness

A narrow founding bottleneck can reduce genetic variation among members of a new collective and limit conflict. But bottlenecks can also reduce adaptive variation and create demographic fragility. The correct trade-off depends on mutation, population size, and environmental change.

## 4. Major transitions in individuality

Major transitions occur when formerly independent units become components of a higher-level individual. Examples commonly discussed include the emergence of chromosomes from replicating genetic elements, eukaryotic cells, multicellularity, and eusocial colonies. The details differ among transitions, and not every collective association qualifies.

A useful diagnostic separates several dimensions:

1. **Cohesion:** do lower-level units remain physically or functionally associated?
2. **Coordination:** do their activities become mutually regulated?
3. **Division of labor:** do members specialize in complementary roles?
4. **Conflict mediation:** are lower-level competitive interests constrained?
5. **Reproductive integration:** is collective reproduction coordinated?
6. **Heritable collective variation:** do collectives differ in traits that are transmitted across generations?
7. **Collective-level selection:** does differential reproduction among collectives contribute to adaptation?

These dimensions can emerge at different rates. A colony can have strong cohesion but weak reproductive integration. A mutualism can have high functional dependence but no shared inheritance. Avoid a binary “organism/not organism” switch for intermediate states.

### 4.1 Staying together and coming together

Two broad routes are useful:
- **Staying together:** descendants remain attached after cell division, potentially producing clonal groups with high within-group relatedness.
- **Coming together:** genetically distinct organisms associate, as in many symbioses and endosymbioses.

These routes have different conflict structures. Clonal groups can still experience mutation-driven cell-lineage conflict. Mixed-origin collectives face additional problems of partner recognition, transmission, and alignment.

### 4.2 Endosymbiosis and integration

Endosymbiosis is more than one organism living inside another. Long-term integration can involve metabolic complementarity, dependence, synchronized reproduction, reduced autonomy, host control, and inheritance of the association. The evolutionary path is contingent; most symbioses do not necessarily become organelles.

A useful model should distinguish:
- temporary ingestion or occupancy;
- facultative intracellular symbiosis;
- persistent obligate endosymbiosis;
- highly integrated organelle-like dependence.

Do not infer organelle-level integration from proximity, resource exchange, or host benefit alone.

### 4.3 Multicellularity and division of labor

Multicellularity can evolve through cell adhesion, clonal development, aggregation, or other routes. Functional differentiation can emerge from gene regulation, developmental timing, spatial gradients, mechanical constraints, and ecological specialization.

Differentiation introduces a trade-off: specialized cells may improve collective performance while losing independent reproductive capacity. A stable multicellular system requires mechanisms that preserve collective function while limiting selfish cell-lineage expansion.

### 4.4 Eusociality and reproductive division of labor

Social insect colonies demonstrate high levels of coordination and reproductive specialization, but colony organization varies. Worker reproduction, queen replacement, policing, caste flexibility, and colony fission all shape the degree of collective integration. Social groups should not be assumed to be perfectly unified superorganisms.

## 5. Conflict within collectives and evolutionary reversals

Conflict suppression is not a one-time event. It is an ongoing property of integrated systems.

Potential sources include:
- selfish genetic elements;
- cell lineages that replicate faster than the collective can tolerate;
- reproductive cheating;
- unequal resource allocation;
- symbiont overgrowth or partner exploitation;
- conflict over collective fission or reproduction;
- ecological changes that make member interests diverge.

Mechanisms include bottlenecks, policing, reproductive suppression, compartmentalization, immune recognition, programmed cell death, partner sanctions, and transmission control. Each mechanism has costs and failure modes.

Recent conceptual work distinguishes loss of physical organization from loss of the level at which adaptation occurs. A multicellular body can remain physically multicellular while internal lineages increasingly dominate evolutionary change. This is an important warning against treating visible organization as proof of stable organismality.

## 6. A compact quantitative framework

The following are candidate simulation abstractions, not universal biological laws.

### 6.1 Net partner payoff

For individual \(i\) interacting with partner \(j\):

\[
\Pi_i = B_{j\rightarrow i} - C_i + E_i - R_i
\]

where \(B\) is received benefit, \(C\) is contribution cost, \(E\) is ecological externality, and \(R\) is risk (e.g., infection, exploitation, or resource depletion). Track the terms separately so a positive net payoff does not hide a damaging exchange pathway.

### 6.2 Interaction reliability

A relationship's realized benefit depends on encounter probability, recognition accuracy, exchange success, and persistence. A simple bounded factorization is:

\[
Q_{ij}=p_{encounter}\,p_{recognition}\,p_{exchange}\,p_{persistence}
\]

This is an implementation convenience, not an empirical universal. Correlated failures mean the factors may not be independent.

### 6.3 Collective integration profile

Represent integration as a vector, not a scalar:

\[
\mathbf{I}=(c, k, d, m, r, h, s)
\]

where components represent cohesion, coordination, division of labor, conflict mediation, reproductive integration, heritable collective variation, and collective-level selection evidence. Each component should have an evidence source and confidence.

### 6.4 Conflict pressure

A conceptual conflict-pressure term can combine divergence in reproductive interests, within-group variation, and unequal resource access:

\[
P_{conflict}=f(\Delta W, V_{within}, A_{resource}, T_{transmission})
\]

Do not use this as a direct biological measurement. It is a diagnostic variable whose terms require species- and system-specific definitions.

## 7. Implications for Seedrift's existing systems

Source context from the current research program includes deterministic regional ecology, dormant individual fauna records, species population indexes, resource spatial indexes, fungal ecology, hydrology, atmospheric chemistry, biological communication, and ecological archives. These provide potential integration points, not proof that the proposed evolutionary systems already exist.

### 7.1 Relationship records

A future relationship record could contain:
- participant IDs and relationship type;
- start time, persistence, and spatial context;
- resource or service exchanged, with units;
- actor contribution and recipient benefit;
- dependency strength and alternative partner availability;
- transmission mode (vertical, horizontal, environmental reacquisition);
- observed reliability and uncertainty;
- conflict events, sanctions, partner switching, and termination cause.

Keep this separate from species identity and individual physiology.

### 7.2 Interaction ecology

Use existing regional resources, atmospheric and hydrological conditions, fungal ecology, and communication channels as constraints on relationship formation. An exchange should be physically and ecologically possible. Chemical signals, nutrient movement, and organism presence must remain distinct data types.

### 7.3 Lineage and collective identity

A future lineage model should distinguish:
- genetic or heritable lineage identity;
- individual organism identity;
- persistent association identity;
- collective reproductive event;
- environmental reacquisition of partners.

Do not conflate a group ID with a heritable collective lineage. A biofilm that disassembles and reassembles from unrelated cells may have ecological continuity without continuous collective inheritance.

### 7.4 Dormant and distant simulation

Near-field interactions can use explicit individuals and detailed events. Mid/far simulation can use relationship cohorts, interaction rates, and resource exchange ledgers. Dormant records should preserve only state that can be advanced consistently at the chosen fidelity. Do not fabricate individual-level partner decisions from aggregate averages.

## 8. Conservation, causality and numerical safeguards

1. **Resource conservation:** every exchanged resource has a donor, receiver, transformation, or explicit environmental sink/source.
2. **No double counting:** a benefit already represented as transferred biomass or energy must not be added again as an abstract payoff resource.
3. **Reproduction accounting:** offspring or new collective units must be created once and assigned to a defined parentage/transmission pathway.
4. **Population consistency:** member counts, collective membership, and regional species totals must reconcile after association, fission, death, and migration.
5. **Bounded event work:** partner evaluation, sanctioning, and relationship updates need explicit per-step budgets.
6. **Deterministic ordering:** stable IDs and seeded tie-breaking prevent traversal order from changing outcomes.
7. **Uncertainty:** unknown kinship, partner quality, and environmental effects should remain unknown or probabilistic, not be silently converted to certainty.
8. **Causal attribution:** correlation between partner presence and improved fitness does not prove the partner caused the improvement.
9. **No monotonic complexity:** evolution does not guarantee increasing cooperation, intelligence, or individuality.
10. **Reversibility:** relationships can dissolve; collectives can lose integration; former partners can become competitors.

## 9. Simulation fidelity tiers

- **Near:** explicit individuals, partner choice, interaction observations, resource exchanges, and conflict events.
- **Mid:** persistent relationship records and cohort-level exchange rates; retain explicit identities only for consequential actors.
- **Far:** regional frequencies of interaction types, net resource fluxes, association persistence, and approximate conflict pressure.
- **Dormant:** deterministic advancement of stored relationship state and aggregate ledgers; no unobserved detailed conversations or invented individual encounters.

Promotion from aggregate to explicit simulation must reconstruct from saved state and seeded rules without creating free resources or duplicate reproduction.

## 10. Proposed research-to-implementation sequence

1. Define typed interaction and relationship vocabulary; no behavior changes.
2. Identify measurable resource exchanges already supported by regional ecology.
3. Add read-only relationship diagnostics to a research prototype only after source-level architecture review.
4. Model one simple interaction class with explicit costs, benefits, and failure conditions.
5. Add uncertainty and partner switching before sanctions or group-level selection.
6. Introduce collective identity only when persistence, membership, transmission, and reproduction are represented.
7. Add conflict suppression and reversal mechanisms only with clear causal contracts.
8. Compare individual-based and aggregate approximations under identical deterministic scenarios.

This is a proposed order, not an approved implementation plan.

## 11. Validation scenarios for a future implementation

These are design scenarios only; they have not been run.

- **By-product benefit:** both species benefit from shared habitat modification without an artificial cooperation cost.
- **Kin assortment:** increasing relatedness changes the success of a costly helping trait only under the stated model assumptions.
- **Local competition:** increased relatedness does not automatically increase cooperation when resource competition rises proportionally.
- **Partner choice:** poor partners lose associations only when assessment is possible and alternatives exist.
- **Reciprocity:** cooperation declines when repeated interaction probability or identity recognition becomes too low.
- **Mutualism breakdown:** a resource regime shift can turn a positive exchange into a net cost.
- **Vertical versus horizontal transmission:** vertically inherited partnerships show different persistence and conflict dynamics from reacquired partnerships.
- **Collective reproduction:** group-level selection is not inferred when groups merely persist but do not reproduce as units.
- **Cheater invasion:** a selfish lineage can expand when policing or bottlenecks weaken.
- **Reversal:** a collective can lose functional integration while retaining physical cohesion.
- **Fission and fusion:** population counts and resource ledgers remain conserved as groups split or merge.
- **Determinism:** identical seeds, initial state, and event order produce identical relationship outcomes.

## 12. Evidence boundaries and unresolved questions

Well-supported foundations include the diversity of cooperation mechanisms, the role of relatedness and population structure, the importance of conflict in transitions, and the distinction between association and higher-level individuality.

Active research questions include how to compare degrees of organismality across systems, how cooperation changes long-term ecological diversification, and how different theoretical formulations illuminate rather than merely redescribe the same process. Kin-selection and multilevel-selection formulations can be mathematically related under specified assumptions, but formal equivalence does not make every explanatory question identical.

Game-design extrapolations include the proposed relationship record, integration vector, interaction budgets, and simulation tiers. They are engineering abstractions and must not be presented as direct biological measurements.

Avoid these common errors:
- treating all cooperation as altruism;
- assuming all mutualisms are stable or beneficial in every environment;
- equating proximity with kinship;
- equating a colony or biofilm with a new evolutionary individual;
- assuming vertical transmission eliminates conflict;
- treating policing as cost-free or perfectly accurate;
- assuming group selection is always independent of individual-level selection;
- interpreting physical multicellularity as proof that selection acts only at the organism level;
- assuming evolution inevitably moves toward complexity.

## 13. Selected scientific sources

1. Bozdag, G. O. et al. (2026). “Overcoming key challenges in the evolutionary transition to multicellularity.” *Nature* 658, 327–336. https://www.nature.com/articles/s41586-026-11038-w
2. Schenkel, M. A., Ågren, J. A. & Patten, M. M. (2026). “Evolutionary transitions and reversions in individuality.” *Journal of Evolutionary Biology* 39, 423–436. https://doi.org/10.1093/jeb/voag007
3. Athreya, G. S., Czuppon, P. & Gokhale, C. S. (2025). “The Evolution of Dependence and Cohesion in Incipient Endosymbioses.” *The American Naturalist* 206(5), 435–451. https://pubmed.ncbi.nlm.nih.gov/41172333/
4. West, S. A. et al. (2026). “The Evolutionary and Ecological Consequences of Cooperation.” *The American Naturalist* 207(4), 467–482. https://pubmed.ncbi.nlm.nih.gov/41855522/
5. “Conflict and conflict resolution in the major transitions.” (2023). Review article. https://pmc.ncbi.nlm.nih.gov/articles/PMC10565403/
6. Lohmar, S. et al. (2026). “A unifying framework for the evolution of metazoa and social insects, two major evolutionary transitions.” *PNAS* 123(32), e2530125123. https://pubmed.ncbi.nlm.nih.gov/42566465/
7. “A New Classification Framework to Understand Evolutionary Transitions in Individuality.” (2026). *BioEssays*. https://onlinelibrary.wiley.com/doi/full/10.1002/bies.70098
8. Martins, P. H. & Nomura, F. (2026). “Beyond formal equivalence: research questions and explanatory function in group and multilevel selection theory.” *Theory in Biosciences* 145, 46. https://link.springer.com/article/10.1007/s12064-026-00495-6

