# Seedrift: Plant–Herbivore Coevolution, Plant Immunity, Chemical Ecology, Root Networks and Pollination

**Research date:** 2026-12-02  
**Branch:** `feature/biome-ground-cover-instancing`  
**Status:** Research synthesis and proposed architecture only. No runtime implementation is included or implied.

## Executive synthesis

Plants are not passive scenery. They are organisms that detect damage and microbial cues, allocate resources, alter growth, construct physical and chemical defenses, recruit mutualists, communicate with pollinators and seed dispersers, and reshape soil and atmospheric environments. They cannot usually escape an attacker by locomotion, but they can change tissue chemistry, architecture, phenology, symbiotic relationships and the ecological context in which herbivores feed.

Plant–herbivore interactions are reciprocal evolutionary systems. Plants evolve barriers, toxins, inducible defenses, tolerance and recruitment signals. Herbivores evolve detoxification, sequestration, behavioral avoidance, specialized feeding structures, microbial partnerships and ways to suppress or redirect plant immunity. The interaction is embedded in a wider community of predators, parasitoids, pathogens, pollinators, decomposers, mycorrhizal fungi and neighboring plants.

The most important design conclusion for Seedrift is that **plant defense should be a spatially localized, time-dependent allocation and signaling system, not a single plant-health or toxicity value**. Wounding, herbivore-associated cues and microbial attack can activate overlapping but distinct pathways. Responses can remain local, spread systemically through vascular or electrical/chemical signaling, alter future readiness through priming, or change the plant's interactions with other species. The costs and benefits depend on plant tissue, developmental stage, water and nutrient status, attacker identity, community context and environmental conditions.

This synthesis integrates:
1. Plant–herbivore coevolution and the plant defense/counter-defense interface.
2. Plant perception, damage signals, pattern recognition and effector-triggered responses.
3. Hormonal signaling, jasmonate, salicylate, ethylene, calcium, ROS and electrical signals.
4. Physical, chemical, nutritional and developmental defenses.
5. Herbivore counter-adaptations, detoxification, sequestration and symbiotic assistance.
6. Volatile organic compounds, plant–plant signaling and recruitment of natural enemies.
7. Root exudates, rhizosphere ecology, allelopathy and soil-mediated interactions.
8. Mycorrhizal symbioses and common mycorrhizal networks, with evidence limitations.
9. Pollination, floral rewards, deception, phenology and sensory ecology.
10. Seed dispersal, fruit traits and plant–animal mutualisms.
11. Plant microbiomes, phyllosphere communication and defensive symbioses.
12. Ecosystem engineering, succession, disturbance and plant community feedback.
13. Quantitative models, proposed Seedrift contracts, bounded simulation and calibration.

## 1. Plants are active ecological agents

### 1.1 A plant's body is a spatially structured system

A plant is not one homogeneous health pool. Roots, root tips, stems, leaves, meristems, flowers, fruits, seeds and storage organs have different functions, vulnerabilities and defense capabilities.

Damage to a leaf may reduce photosynthesis but leave the meristem intact. Root herbivory can disrupt water and nutrient uptake. Damage to reproductive structures can reduce seed production disproportionately. A plant may sacrifice or shed a damaged leaf while preserving growth points or reproductive tissue.

A plant model should therefore distinguish at least:
- Root system and absorptive surface.
- Vascular transport and storage.
- Photosynthetic canopy.
- Growing points and meristems.
- Reproductive structures.
- Protective tissues and barriers.
- Local damage and repair state.

A fully resolved anatomical plant is unnecessary for every species. A coarse functional compartment model can capture much of the ecological behavior.

### 1.2 Plants respond at multiple time scales

- Seconds to minutes: ion flux, membrane depolarization, calcium waves, ROS, electrical changes and early signaling.
- Minutes to hours: hormone changes, gene expression, volatile release and local defense activation.
- Hours to days: secondary metabolite production, tissue remodeling, priming, wound sealing and altered feeding deterrence.
- Days to seasons: growth allocation, leaf turnover, root architecture, flowering time, seed production and induced community effects.
- Generations: heritable resistance, tolerance, phenology, chemical traits and coevolution.

Seedrift should not simulate molecular events at the same cadence as population growth. Use fast local signals as bounded events and slower physiology as regional or organism-level updates.

### 1.3 Defense, tolerance and compensation

Plant resistance reduces herbivore performance or damage. Tolerance allows a plant to maintain growth or reproduction despite damage. Compensation can replace lost tissue or increase growth elsewhere. These are distinct strategies.

A plant can be highly defended but grow slowly. Another can be palatable yet tolerate substantial leaf loss. A third can compensate after early-season damage but fail under drought. Do not rank plants using a single universal defense score.

## 2. Plant–herbivore coevolution and the molecular interface

### 2.1 Reciprocal adaptation

Herbivores impose selection on plant traits such as:
- Leaf toughness and thickness.
- Trichomes, spines and other surface structures.
- Nutrient composition and digestibility.
- Defensive metabolites.
- Inducible signaling.
- Phenology and tissue accessibility.
- Regrowth and tolerance.
- Recruitment of predators or parasitoids.

Plants impose selection on herbivore traits such as:
- Feeding morphology and behavior.
- Salivary and oral effectors.
- Detoxification enzymes.
- Gut physiology and microbiota.
- Behavioral choice and oviposition.
- Toxin sequestration.
- Resistance to plant defensive compounds.
- Ability to exploit particular plant tissues or developmental stages.

### 2.2 A molecular zig-zag, not a universal linear pathway

A useful conceptual model is a recurring sequence:
1. Plant recognizes damage-associated or herbivore-associated cues.
2. Plant activates early signaling and defense pathways.
3. Herbivore-derived effectors suppress, redirect or evade plant responses.
4. Plant genotype-specific recognition or downstream responses restore defense.
5. Herbivore populations evolve counter-adaptations.

A 2026 review of the plant–herbivore molecular zig-zag model describes the role of damage- and herbivore-derived cues, plant receptors, calcium, ROS, membrane depolarization, MAP kinase signaling and hormone crosstalk, alongside insect salivary effectors that suppress or redirect defenses. This is a useful synthesis, but the molecular details differ substantially among plant and herbivore lineages. [Review](https://pubmed.ncbi.nlm.nih.gov/42570115/).

### 2.3 Damage-associated and herbivore-associated cues

Plants can respond to:
- Mechanical tissue damage.
- Molecules released from damaged cells.
- Herbivore oral secretions.
- Salivary enzymes and effectors.
- Egg deposition and oviposition-associated compounds.
- Microbial molecules associated with herbivores.
- Signals from damaged neighboring tissues.

Mechanical damage and herbivore feeding are not always equivalent. A plant may distinguish chewing, piercing-sucking, mining, galling, boring and egg-laying through different combinations of cues.

### 2.4 Recognition is context-dependent

A cue is not automatically a signal. It must be produced, encountered, perceived by a receiver and linked to a response that changes an ecological outcome. A plant may detect a generic wound but fail to identify the attacker. A specific herbivore-associated molecule can modify the response, but receptor compatibility and genetic variation matter.

## 3. Plant immune and defense signaling

### 3.1 Pattern-triggered immunity

Cell-surface receptors can recognize conserved microbial patterns or damage-associated signals and activate early defense responses. These include ion flux, calcium signaling, ROS production, kinase cascades, transcriptional changes and local defense.

### 3.2 Effector-triggered immunity

Some plant intracellular receptors recognize pathogen effectors or their effects on host targets. Recognition can activate stronger defense responses, including localized cell death in some interactions. This is best established in plant–pathogen systems and should not be indiscriminately applied to all herbivores.

### 3.3 Jasmonate, salicylate and ethylene

The major hormone networks interact rather than operating as isolated switches:
- Jasmonate (JA) is strongly associated with responses to chewing herbivores, necrotrophic pathogens and certain wound signals.
- Salicylic acid (SA) is prominent in many defenses against biotrophic pathogens and systemic acquired resistance.
- Ethylene (ET) interacts with both pathways and can alter defense, growth, senescence and stress responses.

The direction and strength of crosstalk depend on species, tissue, timing, hormone concentration, attacker identity and environmental context. JA and SA can antagonize one another in some systems and cooperate in others. Avoid hard-coded universal rules such as "JA always suppresses SA."

A 2025 review summarizes SA/JA pathway crosstalk and their roles in plant immunity, while a 2026 review integrates insect and microorganism responses with hormone interactions and adaptive plasticity. [SA/JA review](https://pmc.ncbi.nlm.nih.gov/articles/PMC12058309/) [2026 immunity review](https://link.springer.com/article/10.1186/s40538-026-00990-4).

### 3.4 Calcium, ROS and membrane/electrical signals

Early plant responses can include:
- Calcium influx and intracellular calcium waves.
- Reactive oxygen species production.
- Membrane potential changes.
- MAP kinase cascades.
- Local and systemic electrical signals.
- Hydraulic and chemical signaling.

These are fast coordination mechanisms. Their presence does not mean plants have animal-like nerves or brains. Plant electrical signaling is physiological signal propagation in excitable tissues, not evidence of centralized cognition.

### 3.5 Systemic acquired resistance and systemic defense

A local attack can prime distal tissues. Mobile chemical signals, hormone pathways, vascular transport, electrical activity and other processes can coordinate plant-wide defense. Systemic acquired resistance is classically associated with pathogen defense; induced systemic resistance often involves beneficial microbes and overlapping pathways.

A 2026 review describes the emerging role of jasmonates in the initiation, movement and distal decoding of systemic acquired resistance signals, alongside SA, N-hydroxypipecolic acid, calcium, ROS and electrical signaling. [Review](https://doi.org/10.1111/nph.71405).

### 3.6 Priming and memory

Priming is a state in which prior exposure changes the speed or magnitude of a later response. It is not necessarily continuous high defense. A primed plant can respond more strongly when attacked again while avoiding some costs of permanent activation.

Possible mechanisms include chromatin state, transcriptional readiness, hormone metabolism, signaling thresholds and persistent metabolites. The duration and inheritance of priming vary by system. Distinguish within-lifetime physiological memory from transgenerational effects.

## 4. Physical and structural plant defenses

### 4.1 Surface barriers

- Cuticle and wax layers reduce water loss and can alter insect attachment or feeding.
- Trichomes can obstruct movement, feeding and oviposition.
- Spines and prickles deter larger herbivores.
- Epidermal thickness and cell-wall structure affect penetration and digestion.
- Silica and mineral deposits can increase abrasion or toughness in some plants.

These traits carry costs in construction, growth, photosynthesis, water relations and tissue flexibility.

### 4.2 Toughness and mechanical resistance

Leaf toughness, tensile strength, fracture behavior, fiber arrangement and cell-wall chemistry influence feeding effort. A herbivore's mandibles or rasping apparatus may be adapted to specific tissue properties.

Seedrift's biomaterial and fracture research can support a simplified plant tissue response: toughness, puncture resistance, bending stiffness and regrowth cost. It should not simulate every cell wall as a detailed finite-element mesh.

### 4.3 Architecture and access control

Branching, leaf arrangement, rosette form, canopy height, thorns, leaf angle and tissue placement can influence herbivore access and predator access. Plant architecture also shapes microclimate, light interception, humidity and habitat for other organisms.

### 4.4 Induced structural defenses

Some plants alter trichome density, leaf thickness, tissue chemistry or growth pattern after attack. These changes take time and have developmental constraints. Do not treat structural defenses as instant responses.

## 5. Chemical defenses and herbivore counter-adaptations

### 5.1 Secondary metabolites

Plants produce chemically diverse compounds that can deter feeding, impair digestion, interfere with physiology, attract natural enemies or alter microbial communities. Examples include alkaloids, terpenoids, phenolics, glucosinolates, cyanogenic compounds, tannins and protease inhibitors.

These are not interchangeable toxins. They have different targets, storage mechanisms, activation requirements, costs and ecological effects.

### 5.2 Constitutive versus induced defense

- Constitutive defenses are present before attack.
- Induced defenses increase or change after damage or cue perception.

Constitutive defense can be costly but provide immediate protection. Induced defense can reduce costs when attacks are rare, but it has a delay and may be too late for rapidly damaging herbivores.

### 5.3 Herbivore detoxification

Herbivores can evolve:
- Detoxification enzymes.
- Transporters and excretion mechanisms.
- Gut pH or microbiome changes.
- Behavioral avoidance of highly defended tissues.
- Feeding specialization.
- Sequestration of plant toxins.
- Altered target sensitivity.
- Salivary effectors that alter plant defense.

These adaptations can be costly and trade off against processing other foods or defending against pathogens.

### 5.4 Sequestration and weaponization

Some herbivores store plant compounds and use them in their own defense. The plant's chemical defense can therefore become an ecological resource for the herbivore. Sequestration requires tolerance, transport and storage mechanisms and may constrain host plant range.

### 5.5 Nutritional ecology

Herbivore performance depends on protein, carbohydrates, minerals, water, essential nutrients and defensive compounds. A plant with high total biomass may still be poor food. Herbivores may mix diets to balance nutrients or dilute toxins.

### 5.6 Salivary effectors and microbial partners

Herbivore saliva can contain compounds that activate or suppress plant defense. Insect-associated microbes can also alter host plant signaling. A 2026 review describes insect-associated symbionts and microbial effectors that modulate JA/SA/ET pathways and plant immunity, including cases where the microbial partner changes the herbivore's interaction with the plant. [Review](https://pmc.ncbi.nlm.nih.gov/articles/PMC13352285/).

## 6. Plant volatile organic compounds and ecological information

### 6.1 Herbivore-induced plant volatiles

Damaged plants can release volatile organic compounds (VOCs) that affect:
- Herbivore behavior.
- Parasitoid and predator attraction.
- Neighboring plant physiology.
- Pollinator behavior.
- Microbial communities.
- Plant–plant interactions.

The ecological effect depends on compound blend, concentration, wind, humidity, temperature, canopy structure, background odors and receiver sensory capabilities.

### 6.2 Indirect defense

A plant may recruit herbivore enemies through volatile cues or other signals. The recruited predator or parasitoid can reduce herbivore pressure. This is an indirect defense and can create a multi-trophic interaction:
plant → herbivore → natural enemy.

The signal may be emitted by damaged tissue, induced over time or released from specific organs. A volatile blend is not automatically an intentional message; its function should be inferred from receiver response and ecological outcome.

### 6.3 Plant–plant signaling

Volatiles or other cues from damaged plants can alter neighboring plant defenses. The strength and reliability of this effect depend on distance, wind, concentration, receiver sensitivity and plant compatibility.

A neighboring plant can respond to a cue without the sender having evolved specifically to warn it. Distinguish an ecological cue from a selected communication signal.

### 6.4 Chemical signal transport

Wind and turbulence create irregular plumes, not uniform expanding spheres. Volatiles can adsorb to surfaces, react chemically, degrade under light or be absorbed by vegetation. Seedrift should use a bounded plume approximation linked to atmosphere and weather, not a global scent radius.

### 6.5 Phyllosphere chemical ecology

Leaves host diverse microbial communities. Plant metabolites, hormones and microbial products shape microbial assembly and function. A 2025 review highlights the bidirectional chemical exchange between plants and phyllosphere microbes, including primary metabolites, secondary metabolites, phytohormones, volatiles and antimicrobial compounds. [Review](https://doi.org/10.1111/pce.70314).

## 7. Roots, exudates and the rhizosphere

### 7.1 Roots are active interfaces

Roots do more than absorb water and minerals. They release exudates, respond to microbial metabolites, alter architecture, interact with fungi and bacteria, detect nutrient patches and participate in defense against belowground herbivores and pathogens.

### 7.2 Root exudates

Exudates can include sugars, amino acids, organic acids, phenolics, mucilage, enzymes, hormones and other metabolites. Their composition changes with:
- Plant species and genotype.
- Root age and developmental zone.
- Nutrient status.
- Water stress.
- Herbivory and infection.
- Microbiome composition.
- Soil pH, mineralogy and moisture.
- Temperature and oxygen availability.

Exudates influence nutrient mobilization, microbial recruitment, signaling, soil aggregation and chemical competition.

### 7.3 Rhizosphere is a reaction–transport system

Root exudates diffuse, advect with soil water, sorb to mineral surfaces, degrade, transform microbially and react with soil chemistry. A concentration at the root surface can differ greatly from concentration a few centimeters away.

A 2026 review of in situ allelopathy monitoring highlights a central evidence problem: root exudates have many ecological functions, and only a subset should be classified as allelopathic. The chemical release must reach a receiver at a biologically effective exposure and produce a reproducible response. [Review](https://www.sciencedirect.com/science/article/pii/S2452219826002090).

### 7.4 Allelopathy

Allelopathy refers to chemical effects of one plant or organism on another, often through released compounds. It can influence germination, root growth, nutrient uptake or microbial interactions. But not every inhibitory root exudate is allelopathy. Apparent effects can arise from nutrient depletion, pH shifts, osmotic stress, microbial transformation or resource competition.

To support an allelopathy claim, distinguish:
1. A candidate compound is produced and released.
2. It reaches the receiver in a realistic environment.
3. The receiver is exposed at a relevant dose.
4. The observed effect is not explained by ordinary resource competition or confounding soil chemistry.
5. The effect changes ecological performance.

### 7.5 Root herbivory and belowground defense

Root feeders can trigger chemical, hormonal and architectural responses. Microbial volatile organic compounds can alter root defense and plant hormone networks. A 2026 review links microbial volatiles with JA, SA, ethylene, auxin and ROS pathways in belowground herbivore defense, while noting major gaps in soil diffusion and perception mechanisms. [Review](https://www.sciencedirect.com/science/article/pii/S221466282600006X).

### 7.6 Root architecture as a strategic response

Plants can change root branching, depth, root hair production, exudation and allocation to exploit nutrient patches or avoid unfavorable soil. These changes affect microbial partners, neighboring plants and soil structure.

## 8. Mycorrhizal symbiosis and common mycorrhizal networks

### 8.1 Mycorrhizal exchange

Mycorrhizal fungi associate with plant roots and can extend nutrient and water acquisition beyond root depletion zones. Plants provide carbon to fungi; fungi can improve access to phosphorus, nitrogen, water and micronutrients. The balance depends on fungal identity, plant identity, soil fertility, climate and competing organisms.

### 8.2 Arbuscular and ectomycorrhizal systems

Different mycorrhizal guilds form different structures and exchange relationships. Do not assume all plants form the same fungal association. Some plant lineages are non-mycorrhizal, and some relationships vary with environment.

### 8.3 Common mycorrhizal networks

Fungal hyphae can connect roots of multiple plants. These networks can provide pathways for nutrient transfer and signaling. But the existence of a physical connection does not prove that a particular plant-to-plant signal is transferred, that transfer is adaptive, or that resources are allocated altruistically.

A 2026 review discusses common mycorrhizal networks as possible channels for inter-plant signaling and defense, while identifying the molecular mechanisms and functional significance as an emerging research area. [Review](https://doi.org/10.1093/jxb/erag159).

### 8.4 Evidence and interpretation cautions

Claims that plants "talk" or "help relatives" through fungal networks can overstate the evidence. Demonstrating transfer requires controls for shared soil, water, volatiles, root contact, fungal pathways and microbial effects. Resource transfer does not automatically imply intentional sharing or benefit to the recipient.

Seedrift should model mycorrhizal networks as fungal-mediated transport and interaction structures with measurable resource and signal fluxes, not as a magical forest internet.

### 8.5 Network ecology

Fungal networks can connect plants unevenly. The topology depends on root overlap, fungal growth, soil moisture, host compatibility and network turnover. Networks may be nested, modular, fragmented or highly localized.

### 8.6 Costs and trade-offs

Mycorrhizal associations consume plant carbon. Under high soil nutrient availability, the symbiosis may provide little benefit or become costly. Fungi also compete for carbon and resources and may not deliver equal benefits to all hosts.

## 9. Pollination: plant reproduction as an information and reward system

### 9.1 Pollination is not simply a flower attraction radius

Pollination depends on:
- Flower phenology and availability.
- Pollinator sensory systems.
- Visual patterns and color.
- Odor and volatile blends.
- Nectar and pollen rewards.
- Floral morphology and access.
- Pollinator learning and memory.
- Weather and time of day.
- Spatial arrangement and competition.
- Compatibility of pollen and reproductive structures.

### 9.2 Floral signals and rewards

Flowers can provide nectar, pollen, oils, resins, fragrances or other rewards. Signals can be visual, olfactory, tactile and spatial. Reward quantity and quality influence pollinator behavior and repeat visitation.

### 9.3 Deceptive pollination

Some plants attract pollinators without providing the expected reward. Sexual deception can mimic insect pheromones and visual cues, especially in specialized orchid systems. Other deception strategies mimic food resources, brood sites or mates.

A 2025 review of plant semiochemicals describes sexual deception in orchids, where floral signals mimic female insect pheromones and visual cues to attract males without reward. This can contribute to pollinator specialization and reproductive isolation. [Review](https://doi.org/10.1111/pce.15670).

### 9.4 Pollinator learning and fidelity

Pollinators can learn floral cues and develop preferences. Floral constancy can improve pollen transfer between conspecific plants but may reduce visitation to alternative species. Learning, memory and reward schedules should shape the pollination network.

### 9.5 Plant–pollinator coevolution

Floral morphology, reward chemistry, scent, phenology and pollinator anatomy can evolve reciprocally. Specialization can increase efficiency but create vulnerability if the pollinator declines or climate shifts flowering time.

### 9.6 Phenological mismatch

Climate and weather can alter flowering and pollinator activity at different rates. A plant can flower before pollinators emerge or after their peak activity. Such mismatch can reduce reproduction without directly killing the plant.

## 10. Seed dispersal and plant–animal mutualisms

### 10.1 Dispersal vectors

Seeds can be dispersed by:
- Wind.
- Water.
- Gravity.
- Animals that consume fruits.
- Animals that carry or cache seeds.
- Adhesive structures that attach to fur or feathers.
- Explosive or ballistic release.

Different vectors create distinct dispersal kernels and establishment conditions.

### 10.2 Fruit and seed traits

Fruit color, scent, nutrient content, size, hardness, protective chemistry and timing can influence disperser behavior. Seeds may resist digestion or require scarification, but effects vary across plant species and animal digestive systems.

### 10.3 Scatter-hoarding and forgotten caches

Animals may cache seeds and fail to recover all of them. This can create mutualistic dispersal, but seed survival depends on predation, moisture, burial depth, soil conditions and competition.

### 10.4 Dispersal is not establishment

A seed transported far away may land in unsuitable habitat. Effective dispersal requires arrival at a site where germination and survival are possible. Model dispersal distance, deposition habitat, dormancy, germination cues and seedling survival separately.

### 10.5 Recruitment feedback

Dispersers can shape plant community composition and spatial patterns. Plants can influence animal movement and diet. Loss of a disperser can reduce regeneration and alter succession.

## 11. Plant microbiomes and defensive symbioses

### 11.1 Root and leaf microbiomes

Microbial communities can affect:
- Nutrient acquisition.
- Hormone signaling.
- Pathogen resistance.
- Herbivore defense.
- Stress tolerance.
- Plant growth and development.
- Soil aggregation and decomposition.

### 11.2 Microbial recruitment

Plants can alter exudates or tissue chemistry to favor some microbial partners. Microbes can in turn change plant metabolism, defense and growth. The interaction is dynamic and can shift from mutualism to parasitism under changing conditions.

### 11.3 Endophytes and defensive microbes

Some microbes live within plant tissues and produce compounds that deter herbivores or pathogens. Others alter plant hormone networks or compete with pathogens. Defensive effects can depend on host genotype, environment and microbial strain.

### 11.4 Microbiome stability and disturbance

Drought, heat, soil chemistry, pesticides, fire and host developmental stage can alter microbial communities. A beneficial symbiont may be lost under disturbance or replaced by a different guild.

## 12. Plant ecosystem engineering and community-level feedback

### 12.1 Plants change their abiotic environment

Vegetation alters:
- Light and shading.
- Wind speed and turbulence.
- Surface temperature.
- Humidity.
- Soil moisture.
- Infiltration and runoff.
- Erosion and sediment retention.
- Organic matter inputs.
- Soil structure and nutrient cycling.
- Habitat complexity and refuge availability.

### 12.2 Plant–soil feedback

Plants change soil chemistry and microbial communities, which can influence later plant recruitment. Feedback can be positive or negative and can contribute to succession, coexistence or dominance.

### 12.3 Facilitation and competition

Plants compete for light, water, nutrients and space, but can also facilitate neighbors by shading, stabilizing soil, improving microclimate, providing nurse structures or supporting mycorrhizal fungi. Facilitation can turn into competition as conditions or plant size change.

### 12.4 Disturbance and succession

Fire, herbivory, drought, flood, storms and soil disturbance change plant recruitment and competitive balance. Some species are early colonizers; others require established canopy or soil conditions. Seed banks and vegetative resprouting preserve ecological memory.

### 12.5 Herbivory cascades

Herbivores can alter plant dominance and vegetation structure. Predators that suppress herbivores can indirectly change plant communities. This links plant defense to trophic cascades and ecosystem regime shifts.

## 13. Quantitative model families

### 13.1 Plant resource allocation

Represent carbon, nitrogen, water and nutrient budgets allocated to growth, reproduction, roots, storage, repair and defense. Defense should have explicit costs and depend on resource availability.

### 13.2 Induced-defense dynamics

Use local damage, cue detection, hormone state, response latency, defense production and decay. Separate constitutive defense from inducible response and priming.

### 13.3 Herbivore functional response

Herbivore intake can depend on plant density, tissue quality, handling time, defensive chemistry and alternative food. A plant's defense may reduce feeding rate, survival or reproduction, not necessarily all three equally.

### 13.4 Plant–herbivore evolutionary games

Plant defense investment and herbivore counter-adaptation can be modeled as state-dependent strategies. Include genetic variation, costs, environmental heterogeneity and multiple herbivore guilds.

### 13.5 Chemical transport

Volatile and root-exudate concentrations can be approximated using bounded advection–diffusion, degradation, sorption and uptake. Different media require different transport assumptions: air, water films, soil porewater and solid surfaces.

### 13.6 Rhizosphere network models

Represent plants, fungal partners and microbial guilds as nodes with typed edges for carbon, nutrients, water, signals and infection. Edge strength should depend on physical connection, compatibility and environmental conditions.

### 13.7 Pollination and dispersal networks

Use bipartite networks connecting plant species to pollinator or disperser species. Interaction weights depend on phenology, reward, signal, morphology, activity and local abundance.

### 13.8 Plant population and seed-bank dynamics

Track seed production, dispersal, dormancy, germination, seedling survival, vegetative reproduction and adult mortality. Distinguish seed rain from successful recruitment.

## 14. Proposed Seedrift architecture

These are proposed data contracts and system boundaries, not existing runtime features.

### 14.1 Plant functional profile

`PlantFunctionalProfile`:
- Species and functional type.
- Growth form and canopy architecture.
- Root depth and branching.
- Photosynthetic and resource acquisition traits.
- Tissue compartments and vulnerabilities.
- Phenology and life-history stage.
- Reproductive mode.
- Defense strategy and costs.
- Herbivore compatibility.
- Pollination and dispersal partners.
- Microbial and mycorrhizal associations.
- Environmental tolerances.
- Evidence level and uncertainty.

### 14.2 Tissue and damage state

`PlantTissueState`:
- Tissue type and location.
- Biomass and resource content.
- Damage fraction and damage type.
- Toughness and barrier state.
- Local defense activation.
- Repair and regrowth.
- Reproductive importance.
- Current photosynthetic or uptake function.

### 14.3 Plant defense state

`PlantDefenseState`:
- Constitutive structural defenses.
- Constitutive chemical defenses.
- Local induced defense.
- Systemic defense readiness.
- Hormone signaling summary.
- Priming state and decay.
- Defense resource allocation.
- Herbivore-specific response modifiers.
- Microbial modulation.
- Current defense cost and recovery.

### 14.4 Herbivore feeding interaction

`HerbivoryEvent`:
- Plant and herbivore IDs.
- Tissue targeted.
- Feeding mode.
- Damage amount and rate.
- Herbivore-associated cues.
- Plant recognition confidence.
- Herbivore counter-adaptation.
- Feeding interruption or deterrence.
- Resulting plant and herbivore states.

### 14.5 Chemical signal field

`PlantChemicalSignal`:
- Source organism and tissue.
- Compound or functional blend.
- Signal category: defense, attraction, deterrence, pollination, root exudate or other.
- Emission rate and lifetime.
- Transport medium.
- Environmental transport parameters.
- Receiver guild and sensory capability.
- Detection and response thresholds.
- Evidence confidence.

### 14.6 Root and rhizosphere state

`RhizosphereState`:
- Root-zone moisture, oxygen and temperature.
- Nutrient availability.
- Soil pH and mineral context.
- Exudate guild concentrations.
- Microbial functional guilds.
- Root herbivore and pathogen pressure.
- Mycorrhizal association state.
- Sorption, degradation and transport modifiers.

### 14.7 Mycorrhizal network

`MycorrhizalNetworkState`:
- Fungal guild or species.
- Connected plant root zones.
- Connection strength and persistence.
- Carbon allocation from hosts.
- Nutrient and water exchange.
- Signal transport where supported.
- Fungal growth and mortality.
- Host compatibility and costs.

Do not create an edge merely because two plants are nearby. A physical fungal connection or an explicit coarse probabilistic association must exist.

### 14.8 Pollination event and reproductive state

`PollinationInteraction`:
- Plant and pollinator IDs.
- Flower stage and availability.
- Pollinator sensory profile.
- Floral signal and reward.
- Visitation outcome.
- Pollen pickup and deposition.
- Compatibility and fertilization probability.
- Weather and phenology context.

`SeedDispersalEvent`:
- Parent plant and disperser.
- Seed quantity and viability.
- Dispersal vector and distance.
- Deposition site.
- Predation or caching outcome.
- Dormancy and germination conditions.
- Establishment result.

## 15. Integration with existing Seedrift foundations

### 15.1 Regional ecology and hydrology

Root-zone moisture, precipitation, soil chemistry and nutrient cycling can influence plant growth, exudate transport, microbial activity and herbivore pressure. Existing regional hydrology is a natural substrate for coarse root-zone state, but does not currently represent full soil porewater chemistry.

### 15.2 Atmosphere and weather

Wind and weather can transport plant volatiles and alter pollinator activity, evaporation, photosynthesis and plant stress. Current atmospheric transport is regional and simplified. Use bounded signal fields rather than claiming detailed canopy turbulence or molecular chemistry.

### 15.3 Microbial ecology and biofilms

Existing microbial ecology research can inform root and leaf microbiomes, rhizosphere guilds, endophytes and defensive symbionts. The runtime should use a small number of functional guilds unless a specific microbe is a focal organism.

### 15.4 Biomaterials and fracture

Plant cuticle, cell walls, lignified tissues, silica deposition, spines and fibers can connect to material resistance and fracture models. Use simplified tissue properties for gameplay-relevant interactions.

### 15.5 Fauna, predator–prey and host–parasite systems

Herbivores consume plant tissue; plant volatiles can recruit predators and parasitoids; pollinators and dispersers interact with flowers and fruit; pathogens and symbionts alter plant and insect health. These systems should share event contracts rather than implement separate incompatible ecology.

### 15.6 Acoustics and sensory research

Plant acoustic/vibrational responses remain a less mature ecological evidence area than chemical and visual signaling. Do not add plant sound communication as a default system. Mechanical vibration can be considered as a physical stimulus only when a supported response is specified.

### 15.7 Dormancy and regional persistence

Distant plants can be represented as regional populations or plant patches. Individual plant actors are needed only near the player or where their architecture, harvest, defense or reproduction matters. Regional state must preserve biomass, seed banks, damage and defense readiness through residency transitions.

## 16. Bounded simulation strategy

1. Represent plant populations by species and functional guild at regional scale.
2. Promote individual plants to active entities only when local interaction or visual detail requires them.
3. Track tissue-specific damage for active plants and aggregated damage fractions for distant populations.
4. Update defense signaling locally on a short bounded schedule after relevant events.
5. Update growth, resource allocation and reproduction at slower intervals.
6. Use volatile plume approximations only for ecologically meaningful signal interactions.
7. Use coarse rhizosphere compartments rather than simulating every soil molecule.
8. Represent mycorrhizal links only where a persistent connection is established.
9. Resolve pollination and seed dispersal as events, with population-level aggregation for distant regions.
10. Keep plant counts, biomass and seed banks conserved across active/dormant transitions.
11. Bound herbivore, pollinator and microbial candidate searches by local indices and interaction budgets.
12. Ensure that an event is resolved once even if plant and animal systems both observe it.

## 17. Fidelity tiers

**Tier 0 — vegetation ecology:** species/guild abundance, biomass, growth, mortality, recruitment and broad herbivory.

**Tier 1 — plant traits:** root/canopy structure, tissue damage, physical defense, constitutive chemistry and tolerance.

**Tier 2 — induced defense:** damage cues, local response, resource cost, recovery and systemic readiness.

**Tier 3 — chemical ecology:** volatile and root-exudate guilds, transport, receiver detection and indirect defense.

**Tier 4 — symbiosis and reproduction:** microbiomes, mycorrhizae, pollination, seed dispersal and phenological networks.

**Tier 5 — coevolution and network feedback:** herbivore counter-adaptation, plant defense polymorphism, multi-trophic cascades, plant–soil feedback and evolutionary change.

A biome should not require every tier. A grassland patch may need Tier 0–2 and a small pollination model; a specialized orchid community may need a detailed pollinator interaction but little mycorrhizal complexity.

## 18. Calibration and validation questions

- Are plant tissue types and damage consequences distinct?
- Does herbivore feeding mode influence plant recognition and response?
- Are constitutive and induced defenses separated?
- Do defenses have resource costs and response delays?
- Can a plant tolerate damage without reducing herbivore success?
- Are JA/SA/ET interactions context-dependent rather than universal switches?
- Does priming alter response readiness without permanent high defense?
- Are plant volatiles transported through realistic environmental approximations?
- Can a volatile attract predators or parasitoids only if the receiver detects it?
- Are root exudates affected by soil moisture, chemistry, sorption and microbes?
- Is allelopathy distinguished from nutrient competition and pH effects?
- Are mycorrhizal connections explicit and costly?
- Are claims of plant-to-plant signaling separated from shared environmental effects?
- Do flowers and pollinators have compatible phenology and sensory traits?
- Can deceptive pollination work without a reward?
- Are seed dispersal and seedling establishment separate?
- Do plant–soil feedbacks change succession and recruitment?
- Are herbivore counter-adaptations specific to the plant defense they overcome?
- Are active and dormant plant populations consistent and conserved?
- Are speculative electrical/acoustic communication claims clearly marked?

## 19. Common modeling errors

1. Treating plants as static scenery with a health bar.
2. Treating every plant as one homogeneous tissue compartment.
3. Assuming all herbivores trigger the same response.
4. Treating plant hormones as independent on/off switches.
5. Assuming JA always suppresses SA or vice versa.
6. Giving plants instant structural defenses.
7. Treating all secondary metabolites as equivalent toxins.
8. Ignoring herbivore detoxification and microbial symbionts.
9. Assuming all plant volatiles are deliberate messages.
10. Modeling chemical plumes as uniform spheres.
11. Treating every root exudate as allelopathy.
12. Assuming every mycorrhizal association benefits every plant.
13. Claiming connected fungi prove altruistic plant communication.
14. Treating all pollination as reward-based.
15. Ignoring phenological mismatch and pollinator learning.
16. Equating seed dispersal with successful recruitment.
17. Ignoring plant resource budgets and defense costs.
18. Treating plant electrical signals as animal-like nervous systems.
19. Treating acoustic plant responses as established universal communication.
20. Simulating every microbial and root interaction individually without a budget.

## 20. Recommended research-to-implementation sequence

This is an architectural order for future consideration, not authorization to modify runtime code.

1. Inventory existing vegetation species, plant actors and regional biomass representation.
2. Define plant functional profiles and tissue compartments.
3. Connect herbivore events to localized plant damage.
4. Add constitutive defense and tissue-specific resistance/tolerance.
5. Add bounded induced-defense state with realistic latency and costs.
6. Add a small set of plant–herbivore counter-adaptation pairs.
7. Integrate volatile signals with existing atmosphere and acoustic/sensory abstractions only where supported.
8. Add root-zone exudate and microbial guild state.
9. Add mycorrhizal networks for biomes where they materially affect ecology.
10. Add pollination, fruit and seed-dispersal networks with phenological compatibility.
11. Add coevolutionary and plant–soil feedback only after ecological interactions are stable.
12. Calibrate the smallest useful fidelity tier for each biome and species.

## 21. Research conclusions

Plants can sense, signal, defend, tolerate, recruit allies, alter their microbiomes and reshape their environment. Their interactions with herbivores and mutualists are multi-trophic, spatially structured and strongly dependent on time, tissue and ecological context.

For Seedrift, the best approach is a **plant-centered resource, defense and interaction model**. Plants should allocate limited resources among roots, shoots, reproduction, repair and defense. Herbivores should interact with particular tissues and face specific chemical or structural barriers. Plant responses should be local first, systemic where supported, and delayed according to physiology. Chemical signals should travel through the relevant medium and affect only receivers with suitable sensory capabilities. Root symbioses, pollination and dispersal should be represented as ecological networks with costs, compatibility and uncertainty.

This research connects directly to Seedrift's existing regional ecology, hydrology, atmosphere, microbial ecology, fauna, acoustics, biomaterials, dormancy and evolution research. It does not imply that advanced plant immunity, rhizosphere chemistry, mycorrhizal networks, pollination networks or plant communication are already implemented.

## Selected references

- Nalam, V. J., et al. (2026). **The zig-zag model of molecular defense and counterdefense in plant-herbivore interactions.** https://pubmed.ncbi.nlm.nih.gov/42570115/
- Vasantha-Srinivasan, P., et al. (2026). **Plant immune and defense responses to microorganisms and insects: molecular signaling, crosstalk, and adaptive plasticity.** https://link.springer.com/article/10.1186/s40538-026-00990-4
- **Salicylic acid and jasmonic acid in plant immunity.** (2025). https://pmc.ncbi.nlm.nih.gov/articles/PMC12058309/
- **Systemic acquired resistance: an emerging role for jasmonates in local signal biogenesis, translocation and distal signal decoding.** (2026). *New Phytologist*. https://doi.org/10.1111/nph.71405
- Gaikwad, T., et al. (2026). **Rapid local and systemic jasmonate signalling drives the initiation and establishment of plant systemic immunity.** *Nature Plants*. https://www.nature.com/articles/s41477-025-02178-4
- **Microbial volatile organic compounds reshape plant hormonal networks and root herbivore defense.** (2026). *Current Plant Biology*, 45, 100584. https://doi.org/10.1016/j.cpb.2026.100584
- Ma, X., & Ling, L. (2025). **Chemical Communication Between Plant and Microbe in the Phyllosphere.** *Plant, Cell & Environment*. https://doi.org/10.1111/pce.70314
- Tan, X., et al. (2026). **Challenges in dynamic in situ monitoring of plant allelopathy in soil: Toward an electrochemical decoding framework.** *Rhizosphere*, 40, 101464. https://doi.org/10.1016/j.rhisph.2026.101464
- Lee, S.-J., & Orlovskis, Z. (2026). **Harnessing plant-to-plant signalling via common mycorrhizal networks for enhanced community-level resistance in crops.** *Journal of Experimental Botany*, 77(15), 4812–4828. https://doi.org/10.1093/jxb/erag159
- Slavković, F., & Bendahmane, A. (2025). **Plants, Pollinators and Pheromones: Promises and Lies of Semiochemicals.** *Plant, Cell & Environment*, 48(9), 6865–6873. https://doi.org/10.1111/pce.15670
- **Insect-associated molecules at the plant immune interface: recognition, manipulation and resistance design.** (2026). https://link.springer.com/article/10.1007/s44307-026-00147-2
- **Cross-kingdom signaling manipulation by insect-associated microbial symbionts: Linking molecular mechanisms to pest management strategies.** (2026). https://pmc.ncbi.nlm.nih.gov/articles/PMC13352285/
- **Multimodal Plant–Animal Communication: Signaling Mechanisms, Coevolution, and Environmental Disruption.** (2026). https://pmc.ncbi.nlm.nih.gov/articles/PMC13666883/

---
**Research status:** Synthesis only. No runtime code, gameplay implementation, tests, audits, performance benchmarks or validation results are claimed.
