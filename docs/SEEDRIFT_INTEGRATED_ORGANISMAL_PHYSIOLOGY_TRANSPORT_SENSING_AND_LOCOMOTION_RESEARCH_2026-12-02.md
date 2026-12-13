# Integrated Organismal Physiology: Transport, Exchange, Nutrition, Homeostasis, Sensing and Locomotion

**Date:** 2026-12-02  
**Project:** Seedrift — Godot 4.3, Compatibility renderer  
**Scope:** Comparative, cross-kingdom synthesis of organismal functional architecture  
**Status:** Research only. No new physiology runtime is implemented or claimed.

## 0. Central thesis: an organism is a coupled transport-and-control system

An organism is not a collection of independent organs. It is a network of matter, energy, information, and mechanical work. Every living system must acquire resources, move them to where they are needed, transform them, maintain internal conditions, remove or sequester wastes, detect relevant environmental changes, and coordinate actions under finite budgets.

The architecture differs radically across lineages:
- animals may use circulatory fluids, respiratory surfaces, digestive tracts, kidneys, nervous and endocrine systems, and muscular skeletons;
- plants use roots, xylem, phloem, stomata, photosynthetic tissues, vacuoles, and distributed growth control;
- fungi use absorptive hyphae, mycelial networks, cytoplasmic flow, extracellular digestion, and distributed growth;
- unicellular organisms may perform all exchange directly across membranes or specialized internal compartments;
- microbial colonies and biofilms create collective transport and protection without becoming a single animal-like body.

The shared design problem is not “which organs does every creature have?” It is: **what transport distances, exchange rates, energy demands, material constraints, control loops, and environmental gradients must this organism solve?**

This synthesis connects circulation and vascular networks, gas exchange, feeding and digestion, excretion and osmoregulation, endocrine and neural control, sensory ecology, locomotion, structural support, plant hydraulics, fungal network transport, and allometric evolution.

---

# Part I — Scaling laws and transport constraints

## 1. Surface area, volume and the transport-distance problem

For geometrically similar bodies, surface area scales approximately as length squared and volume as length cubed. As characteristic size increases, exchange area per unit volume falls. This creates pressure to:
- increase exchange surface area through folds, branches, lamellae, alveoli, root hairs, or thin membranes;
- reduce diffusion distances;
- develop internal transport networks;
- increase convective transport;
- specialize surfaces for different tasks;
- distribute metabolism spatially.

Diffusion over distance L has a characteristic time:

\[
t_D\sim\frac{L^2}{D},
\]

where D is diffusivity. Doubling a diffusion distance makes the characteristic time about four times longer. This is why large multicellular bodies cannot rely exclusively on diffusion from the external surface.

A simple diffusion flux is:

\[
J=-D\nabla c,
\]

and across a membrane of thickness L under a concentration difference:

\[
\dot n\approx D A\frac{\Delta c}{L},
\]

where A is exchange area. The approximation assumes a simple steady gradient and does not account for active transport, binding, unstirred layers, or nonlinear membrane kinetics.

### Consequence

The evolution of internal transport systems is linked to body size, metabolic demand, activity, habitat, and geometry. But size alone does not dictate one architecture. Thin, branching, flattened, porous, or highly folded bodies can retain short exchange distances without a closed vascular system.

## 2. Metabolic scaling is not one universal power law

Metabolic rate is often described with an allometric relation:

\[
B=aM^b,
\]

where B is metabolic rate and M body mass. The exponent b varies with taxon, temperature, activity, life stage, ecological conditions, and measurement method. Quarter-power scaling is influential but not a universal law for all organisms or physiological processes.

Different subsystems scale differently:
- basal maintenance;
- maximum aerobic capacity;
- feeding rate;
- ventilation;
- circulation;
- locomotor power;
- neural processing;
- growth and reproduction;
- water and ion turnover.

A model should not apply one exponent to every physiological rate. Use trait-specific scaling and uncertainty intervals.

## 3. Transport networks as cost–benefit systems

A transport network trades off:
- construction biomass;
- maintenance energy;
- pumping or pressure generation;
- fluid friction;
- transport time;
- redundancy and fault tolerance;
- reach and coverage;
- exchange surface;
- vulnerability to blockage, rupture, cavitation, or infection.

For laminar flow in a rigid cylindrical tube, Poiseuille's law gives:

\[
Q=\frac{\pi r^4}{8\mu L}\Delta P,
\]

where Q is volumetric flow, r radius, μ dynamic viscosity, L length, and ΔP pressure difference. The fourth-power dependence on radius makes conduit size extremely influential. Real vessels are compliant, branching, pulsatile, non-Newtonian in some regimes, and actively regulated, so this is a local approximation rather than a complete circulatory model.

Murray-type branching laws arise from optimization balances between pumping work and the cost of maintaining blood volume or conduit tissue. A common idealized relation is:

\[
r_p^3=r_1^3+r_2^3.
\]

This is not a universal geometric law. The exponent and branching architecture depend on objective function, vessel class, flow regime, tissue demand, and constraints. A 2024 systematic review addresses Murray's law in coronary circulation [1], while optimization studies show the exponent can vary with model assumptions [2].

## 4. Network topology and resilience

Two networks with the same total conduit length can have different function because topology controls:
- shortest path and travel time;
- flow distribution;
- redundancy;
- vulnerability to single-edge failure;
- local bottlenecks;
- mixing and exchange;
- ability to reroute around damage.

Useful graph descriptors include node degree, path length, betweenness, modularity, cycle density, edge conductance, and flow-weighted centrality. Biological networks remodel, so their topology is dynamic rather than fixed.

Do not assume the shortest network is the best network. Redundant routes can be costly but protect against damage. Dense networks improve coverage but require more material and maintenance.

---

# Part II — Animal transport and circulation

## 5. Circulatory architectures are diverse

Animal circulation includes:
- no dedicated circulatory pump in small or thin-bodied animals;
- gastrovascular cavities and body-fluid movement;
- open circulatory systems with hemolymph flowing through body spaces;
- closed circulatory systems with blood confined to vessels;
- specialized single, double, or multi-circuit arrangements;
- accessory pumps, pulsatile vessels, peristaltic hearts, and distributed pumping.

The traditional open-versus-closed distinction is useful but can obscure diversity among invertebrates. Open systems can be actively regulated and support high activity; closed systems are not automatically more efficient in every ecological context. A comparative review argues for more nuanced terminology and interpretation of complex invertebrate circulatory systems [3].

The relevant design variables are:
- fluid volume and composition;
- pump architecture;
- pressure range;
- conduit compliance;
- flow routing;
- exchange surface geometry;
- heart rate and stroke volume or equivalent pumping variables;
- fluid viscosity;
- tissue perfusion demand;
- control by local metabolites, nerves, hormones, and mechanics.

## 6. Circulation as delivery plus exchange

A circulatory system transports oxygen, carbon dioxide, nutrients, hormones, immune cells, heat, and wastes. Its function depends on both bulk delivery and exchange at the tissue interface.

Bulk flow is not the same as cellular uptake. Delivery can be high while diffusion into tissue is limited; exchange surfaces can be adequate while perfusion is insufficient. Transport therefore has serial resistances:
1. source acquisition;
2. bulk transport;
3. microvascular distribution;
4. membrane or tissue diffusion;
5. cellular uptake and use.

A bottleneck at any stage can limit total performance.

A simplified oxygen delivery expression is:

\[
\dot D_{O_2}=Q_b C_{aO_2},
\]

where Q_b is blood flow and C_aO2 is arterial oxygen content. Tissue oxygen use depends on extraction, diffusion, and mitochondrial demand. This equation is a useful bookkeeping identity, not a complete oxygen transport model.

## 7. Pulsatile flow, compliance and wave propagation

Hearts and vessels are elastic structures. Pulsatile pumping creates pressure and flow waves; vessel compliance stores and releases elastic energy and smooths flow. Wave speed and reflection depend on fluid density, vessel wall stiffness, geometry, and branching.

At smaller scales, viscous effects dominate more strongly. At larger scales, inertia and wave propagation become more important. A single flow approximation should not be used across all vessel sizes.

A physiological network may actively change:
- vessel radius;
- local resistance;
- capillary recruitment;
- shunting;
- pump frequency;
- stroke volume;
- blood/hemolymph distribution.

Control can be local, systemic, or both.

## 8. Oxygen carriers and respiratory pigments

Oxygen can be carried dissolved in fluid or bound to respiratory pigments such as hemoglobin, hemocyanin, and other lineage-specific proteins. Pigments differ in metal center, affinity, cooperativity, environmental sensitivity, and tissue distribution.

Oxygen binding curves are often sigmoidal when cooperative binding is present. The affinity is affected by temperature, pH, CO2, ions, and organic effectors in lineage-specific ways. This allows loading and unloading to be tuned across environmental and tissue conditions.

Do not give every creature mammalian hemoglobin. Respiratory pigments are evolutionary solutions, not universal properties of animals.

## 9. Heat transport and thermoregulation

Circulatory fluids can redistribute heat. Organisms may regulate temperature through:
- changing flow to skin, appendages, or exchange surfaces;
- countercurrent heat exchange;
- evaporative cooling;
- insulation;
- behavioral posture and habitat selection;
- metabolic heat production;
- thermal inertia and body size;
- vascular shunts.

Thermal performance changes enzyme kinetics, membrane properties, muscle power, neural processing, and oxygen demand. Temperature is therefore a cross-system variable, not just an environmental damage meter.

---

# Part III — Gas exchange and respiration

## 10. Gas exchange is a coupled diffusion–perfusion problem

Gas exchange depends on:
- partial-pressure gradients;
- exchange surface area;
- barrier thickness;
- gas solubility and diffusivity;
- perfusion or internal transport;
- ventilation or environmental flow;
- matching of flow to metabolic demand;
- water balance and surface protection.

Fick's law gives a simplified gas-transfer relation:

\[
\dot V_{gas}=D_{gas}\frac{A}{T}(P_1-P_2),
\]

where A is exchange area, T barrier thickness, and P the partial-pressure difference; the effective D term incorporates relevant solubility and diffusion properties. Real exchange is influenced by blood chemistry, reaction kinetics, ventilation/perfusion matching, and transient dynamics.

Recent gas-exchange reviews emphasize the importance of diffusion and perfusion limitation, shunt, dead space, and the physical properties of the exchange barrier [4]. Heart–lung coupling research further shows that fluid balance and edema can disrupt gas transfer even when ventilation and circulation are considered separately [5].

## 11. Respiratory architectures

Different lineages use:
- body-surface diffusion;
- gills;
- tracheal systems;
- book lungs or other lamellar structures;
- lungs with different internal geometries;
- plant stomata and internal air spaces for gas exchange;
- microbial membranes and specialized respiratory compartments.

These architectures solve different physical problems. Gills require thin exchange barriers and water flow but face ion and water balance costs. Tracheal systems deliver air through branching tubes, with diffusion and ventilation contributions varying across body size and activity. Lungs can separate gas exchange from locomotion and water balance but require ventilation mechanics and fluid control.

## 12. Ventilation and perfusion matching

In lungs, gas movement and blood flow must be spatially matched. Poorly ventilated but well-perfused regions waste perfusion; well-ventilated but poorly perfused regions waste ventilation. Similar matching principles apply to gills, tracheal exchange, and other systems, though the geometry differs.

A simple ratio V/Q describes ventilation relative to perfusion. It is not sufficient to model all gas exchange but helps identify mismatches.

Ventilation itself costs energy and interacts with locomotion, feeding, posture, and environmental resistance. In some animals, locomotor and respiratory rhythms are coordinated; in others, they are partially independent.

## 13. Water balance and gas exchange trade-offs

Respiratory surfaces must be thin and moist enough for efficient gas transfer, but water loss can be costly. Terrestrial animals face a trade-off between gas exchange and desiccation. Plants regulate stomata to balance CO2 uptake against transpiration. Aquatic animals must manage ion exchange and water movement across gills.

A useful abstract trade-off is:

\[
\text{exchange performance} \leftrightarrow \text{water/ion conservation}.
\]

The optimal point depends on humidity, salinity, temperature, oxygen availability, activity, and life history.

## 14. Plant gas exchange is coupled to hydraulic safety

Stomata regulate CO2 uptake and water vapor loss. Opening supports photosynthesis but increases transpiration and xylem tension. Xylem transport can be disrupted by embolism, creating a hydraulic safety–efficiency trade-off. Recent work discusses how hydraulic properties and embolism resistance influence plant gas exchange under drought and atmospheric demand [6].

This means plant respiratory/gas exchange cannot be modeled independently from:
- soil moisture;
- root conductance;
- xylem architecture;
- leaf hydraulic conductance;
- vapor-pressure deficit;
- stomatal control;
- photosynthetic demand.

Plants do not have animal-style lungs or blood circulation; their gas exchange and long-distance transport architecture is fundamentally different.

---

# Part IV — Feeding, digestion and nutrient assimilation

## 15. Feeding is acquisition, processing and ecological interaction

Feeding strategies include:
- particulate ingestion;
- filter feeding;
- grazing and browsing;
- predation;
- fluid feeding;
- parasitism;
- absorption of dissolved organic matter;
- photosynthesis and chemosynthesis;
- extracellular digestion and absorptive growth.

Each strategy imposes different constraints on sensory detection, locomotion, feeding structures, digestive enzymes, microbial partnerships, and nutrient transport.

Food is not a single scalar energy value. It contains water, structural polymers, digestible macromolecules, minerals, toxins, defensive compounds, and microbial communities. Nutritional quality depends on what the organism can digest and assimilate.

## 16. Digestion and motility are inseparable

The gut is a contractile transport reactor. Motility moves, mixes, fragments, and exposes food to secretions; digestion changes the physical and chemical properties of the material being transported. The food matrix, mucus, microbial activity, neural signals, hormones, and motility influence one another.

A 2025 perspective emphasizes the need to integrate gut motility with luminal transport rather than studying them in isolation [7]. Another review argues that motility shapes gut microbial spatial niches through flow, shear, and nutrient gradients, while microbial metabolites feed back onto neuromuscular activity [8].

A gut model should include:
- transit time;
- mixing;
- mechanical breakdown;
- enzyme secretion;
- pH and chemical conditions;
- absorption;
- mucus and barrier state;
- microbial transformations;
- motility feedback;
- waste egestion.

## 17. Absorption is selective transport

Nutrients cross epithelia through:
- passive diffusion;
- facilitated diffusion;
- primary active transport;
- secondary active transport;
- endocytosis or specialized uptake;
- paracellular routes.

The gut also contributes to immune defense, endocrine signaling, appetite regulation, and host–microbe interactions. A 2025 clinical physiology overview summarizes these multiple functions [9].

Nutrient absorption depends on transporters, membrane gradients, surface area, epithelial integrity, transit, and luminal concentration. A large food intake does not guarantee large assimilation.

## 18. Microbiomes as metabolic extensions—but not free energy

Microbial symbionts can:
- ferment otherwise indigestible substrates;
- synthesize vitamins or cofactors;
- detoxify compounds;
- alter bile acids and metabolites;
- influence immune and endocrine signaling;
- compete for nutrients;
- produce harmful compounds under certain conditions.

The host pays costs through habitat provision, immune tolerance, substrates, and altered physiology. Symbiosis is conditional and can shift with diet, stress, oxygen, pH, and host state.

A model should treat microbes as interacting populations with resource demand and byproducts, not as a generic digestion bonus.

## 19. Plant and fungal nutrient acquisition

Plants absorb water and mineral nutrients through roots and associated fungi, while carbon is largely fixed in photosynthetic tissues and transported through phloem. Mycorrhizal fungi can extend nutrient foraging beyond the immediate root zone. A 2025 study found that mycorrhizal nutrient-trade networks can grow as self-regulating travelling waves, with advancing tips and network fusion shaping resource acquisition [10].

Fungi often secrete extracellular enzymes and absorb breakdown products across hyphal surfaces. This is a fundamentally different strategy from ingesting food into a gut. Their network architecture trades off exploration, resource capture, internal transport, and construction cost [11].

---

# Part V — Excretion, osmoregulation and internal chemistry

## 20. Excretion is not one waste pipe

Organisms must manage:
- nitrogenous wastes;
- CO2 and other volatile compounds;
- excess water;
- excess or deficient ions;
- acid/base equivalents;
- xenobiotics and toxins;
- metabolic byproducts;
- insoluble particles and cellular debris.

Waste forms differ in toxicity, solubility, water cost, and energy cost. Ammonia is highly toxic but can be excreted with abundant water; urea is less toxic and requires energy to synthesize; uric acid conserves water but requires substantial biosynthetic energy. These strategies are ecological and evolutionary trade-offs.

## 21. Osmoregulation and ion balance

Water moves in response to osmotic gradients. A simple osmotic pressure relation for dilute solutions is:

\[
\Pi\approx iCRT,
\]

where i is the van 't Hoff factor, C concentration, R the gas constant, and T absolute temperature.

Cells must regulate volume, membrane potential, and ion composition. Epithelia, kidneys, gills, contractile vacuoles, salt glands, and specialized transport cells can contribute.

Freshwater and seawater teleosts illustrate distinct strategies: freshwater fish tend to gain water and lose ions, while marine fish tend to lose water and gain salts. Their gills, intestines, kidneys, and endocrine systems coordinate water and electrolyte homeostasis [12]. This is an example of integrated physiology, not a universal fish template.

## 22. Acid–base regulation

Metabolism produces acids and bases, while environmental conditions can alter ion exchange and gas exchange. Acid–base balance involves:
- buffers;
- ventilation or CO2 removal;
- renal or epithelial ion transport;
- metabolic adjustments;
- transport proteins and exchangers.

pH affects enzyme kinetics, protein structure, oxygen binding, membrane transport, and neural/muscle function. It should be treated as a system-wide state variable, but buffering and regulatory capacity differ among taxa.

## 23. Excretory architectures and energy cost

Excretory structures can filter, secrete, reabsorb, concentrate, dilute, or store wastes. Different animal lineages have different organs and transport mechanisms. Plants can sequester, transform, volatilize, or store compounds in vacuoles and tissues; fungi can extracellularly transform substrates and accumulate elements.

Active transport consumes energy. A dehydrated organism may reduce urine volume, alter ion transport, or shift behavior. A toxic environment can overwhelm detoxification or excretion even if intake is limited.

## 24. Homeostatic control and allostatic trade-offs

Homeostasis is dynamic regulation within viable ranges, not a perfectly fixed set point. Control systems use sensors, effectors, feedback, and anticipatory regulation. Allostasis describes adaptive changes in operating state to meet changing demands.

A generic negative feedback loop is:

\[
\text{error}=x_{target}-x_{measured},
\]

\[
u(t)=K_p e(t)+K_i\int e(t)dt+K_d\frac{de}{dt},
\]

where the PID form is an engineering abstraction, not a claim that organisms literally implement a universal PID controller. Biological regulation often includes nonlinearities, delays, thresholds, feedforward control, adaptation, and multiple interacting loops.

The important game-system insight: a living organism can preserve survival in one subsystem by sacrificing another. For example, water conservation may reduce evaporative cooling; immune activation can divert energy from growth; hypoxia can reduce locomotor output.

---

# Part VI — Control systems: neural, endocrine and local regulation

## 25. Distributed control rather than a single master controller

Physiological regulation can be:
- cell-autonomous;
- local tissue feedback;
- neural;
- endocrine;
- neuroendocrine;
- immune-mediated;
- mechanical;
- microbial-metabolite-mediated;
- behaviorally mediated.

These control channels differ in speed, range, specificity, and persistence. Neural signals can be rapid and spatially targeted; hormones can be slower and systemic; local metabolites and mechanical feedback can operate without a central nervous system.

A body should not be modeled as a single global state machine. Distributed control is often more robust and supports local specialization.

## 26. Sensory systems are evolutionary interfaces

Sensory receptors convert selected environmental energy or chemical signals into biological responses. Modalities include:
- chemoreception;
- photoreception;
- mechanoreception;
- thermoreception;
- hygrosensation;
- graviception;
- electroreception;
- magnetoreception;
- nociception and damage detection.

Receptor evolution is a major source of ecological innovation. A 2024 review notes that touch, temperature, and light receptor families have deep evolutionary histories, while chemoreceptor repertoires show dynamic lineage-specific expansion and contraction [13].

An organism does not sense “the environment” as a complete map. It samples a subset of variables through specialized receptors, with thresholds, noise, adaptation, and directional sensitivity.

## 27. Sensory ecology and information value

A sensory modality is useful when it improves decisions enough to justify its construction and operating cost. Sensory systems face trade-offs:
- detection range versus resolution;
- sensitivity versus false positives;
- bandwidth versus energy;
- receptor diversity versus processing complexity;
- active sensing cost versus passive detection;
- sensory specialization versus environmental generality.

Sensory input should be linked to ecological tasks: finding food, avoiding predators, choosing mates, navigating, detecting hazards, maintaining posture, and locating suitable habitat.

Different organisms may use the same physical signal for different tasks. Vibration can indicate prey, predators, substrate properties, or conspecific communication.

## 28. Sensorimotor feedback and movement

Movement is not a precomputed animation. Animals use sensory feedback to correct posture, force, timing, and trajectory. Proprioceptive and exteroceptive feedback interact with descending control and local rhythm-generating circuits [14].

Useful components include:
- central pattern generators or distributed rhythm generators;
- proprioceptive feedback;
- contact and load sensing;
- vestibular or gravity sensing;
- visual/chemical target information;
- motor-unit recruitment;
- reflex and anticipatory responses;
- learning and adaptation.

A creature's movement system should respond to terrain, load, fatigue, temperature, injury, and sensory uncertainty. The controller may use predictive and reactive components.

## 29. Non-neural organisms still sense and respond

Plants, fungi, bacteria, and protists detect chemical, mechanical, light, gravity, moisture, temperature, and electrical cues through non-neural mechanisms. Their responses may be slower or distributed, but they are not devoid of environmental sensing.

Do not label every adaptive response “intelligence.” Distinguish receptor-level detection, signal integration, plastic response, memory, learning, and cognition.

---

# Part VII — Locomotion, structural support and power

## 30. Locomotion is an interaction between actuator, body and substrate

Movement performance depends on:
- force generation;
- body geometry;
- skeletal or hydrostatic support;
- elastic energy storage;
- friction and contact;
- substrate deformation;
- drag and fluid forces;
- balance and stability;
- sensory feedback;
- energetic supply.

Different locomotor modes include walking, running, crawling, swimming, flying, gliding, burrowing, undulatory motion, jet propulsion, ciliary movement, and growth-mediated movement.

The same actuator can produce different movement depending on body geometry and substrate. A creature may be powerful but ineffective on loose sediment or slippery rock.

## 31. Muscle and elastic elements

Muscle converts chemical energy into mechanical work. Tendons and other elastic structures can store and return strain energy, improving power output or efficiency. Recent experimental work in lizards illustrates substantial muscle–tendon power amplification and thermal dependence [15].

The mechanical work is:

\[
W=\int \mathbf{F}\cdot d\mathbf{x},
\]

and instantaneous mechanical power is:

\[
P=\mathbf{F}\cdot\mathbf{v}.
\]

Metabolic cost exceeds external mechanical work because muscle has inefficiencies, internal work, activation costs, and maintenance costs.

Elastic recoil can return stored energy but cannot create net energy. Losses occur through hysteresis and tissue damping.

## 32. Hydrostatic skeletons and body-wall mechanics

Many soft-bodied animals use fluid-filled compartments and muscular walls. Their body shape and stiffness arise from internal pressure, wall tension, and muscle activation. This connects locomotion to the pressure and tissue-mechanics research already documented.

Hydrostatic locomotion can generate peristaltic waves, anchoring, burrowing, and extension. The body must manage internal fluid redistribution and wall deformation.

## 33. Exoskeletons, endoskeletons and structural materials

Structural support systems differ:
- hydrostatic skeleton;
- external cuticle or shell;
- internal mineralized skeleton;
- cartilage-like frameworks;
- plant cell walls and lignified tissues;
- fungal chitin/glucan walls;
- extracellular matrix networks.

Each introduces constraints on growth, molting, repair, flexibility, fracture, and locomotor leverage. A rigid exoskeleton may require molting for growth; mineralized structures can be strong but costly to build; hydrostatic structures are flexible but depend on pressure integrity.

## 34. Substrate mechanics and locomotor ecology

Locomotion must be coupled to terrain material state:
- friction coefficient;
- cohesion;
- grain size;
- packing;
- moisture;
- yield stress;
- slope;
- roughness;
- vegetation density;
- obstacle geometry.

Loose sand, saturated mud, dry soil, gravel, and rock produce different force and energy requirements. This connects Seedrift's collision/material research to creature biomechanics and ecology.

## 35. Energetic optimization is not perfect optimization

Organisms can adjust gait and movement in response to energetic cost, but they do not always select a global energy minimum. Behavioural energetics research examines how energy use influences coordination and movement choices [16].

Movement decisions also trade off:
- speed;
- safety;
- stability;
- stealth;
- thermal limits;
- fatigue;
- feeding opportunity;
- reproductive state;
- predation risk.

A creature may choose a more expensive gait to escape, reach food sooner, or cross unstable terrain.

---

# Part VIII — Plant, fungal and microbial organismal architectures

## 36. Plants: hydraulic and carbon transport are coupled but distinct

Plant xylem transports water and mineral nutrients, often under tension generated by evaporation at leaves. Phloem transports sugars and other assimilates through pressure-flow mechanisms. The networks interact but are not one generic vascular pipe.

A recent synthesis of plant engineering principles integrates control, mechanics, and transport under dynamic environmental conditions, including xylem, phloem, cytoplasmic streaming, and fluid mechanics [17].

Xylem:
- transports water and minerals;
- depends on water potential gradients;
- faces cavitation/embolism risk;
- is influenced by vessel geometry and pit membranes;
- links roots, stems and leaves.

Phloem:
- distributes assimilates from source to sink;
- involves loading/unloading and osmotic pressure;
- responds to source/sink demand;
- is coupled to water movement and xylem.

Plant hydraulic efficiency and safety can trade off; conduit design, leaf hydraulic pathways, and embolism resistance influence performance [6].

## 37. Stomata, photosynthesis and hydraulic control

Stomata regulate CO2 uptake and water vapor loss. Guard cells change turgor through ion and solute transport. Their behavior responds to light, CO2, humidity, water status, hormones, and local signals.

This is a multi-objective controller:
- carbon acquisition;
- water conservation;
- leaf cooling;
- hydraulic safety;
- growth and reproductive demand.

A plant under drought may close stomata, reducing carbon gain and cooling while protecting water transport. The result is a cascade into growth, defense, and reproduction.

## 38. Fungal mycelium as a dynamic transport network

Mycelia are branching and fusing networks of hyphae. They can redistribute water, nutrients, metabolites, and signals through internal flow and network remodeling. Research treats mycorrhizal networks as dynamic biological pipelines and identifies fluid mechanics and topology as key ecological traits [11].

A 2025 Nature study reported mycorrhizal networks built through self-regulating travelling waves of growing tips and nutrient-absorbing mycelium, with fusion contributing to network density regulation [10]. This provides a striking example of growth and transport being co-designed.

Fungal networks face trade-offs between:
- exploration versus transport;
- local uptake versus long-distance translocation;
- new growth versus maintenance;
- network redundancy versus construction cost;
- host exchange versus independent resource capture.

## 39. Microbial colonies and biofilms

Microbial communities can create collective transport through:
- diffusion through extracellular matrix;
- fluid channels;
- metabolic gradients;
- quorum signals;
- active motility;
- local oxygen consumption;
- extracellular enzyme release;
- spatially structured growth.

A biofilm is not simply a cluster of identical cells. It can contain gradients of oxygen, pH, nutrients, waste, growth rate, and physiological state. The matrix changes mechanical properties and diffusion.

## 40. Unicellular organisms and organelle-level transport

Single cells face the same fundamental constraints at smaller scale:
- membrane exchange;
- internal diffusion;
- cytoplasmic streaming;
- vesicle trafficking;
- organelle positioning;
- active transport;
- contractile vacuoles or other water-balance mechanisms;
- ciliary/flagellar motion.

At microscopic scales, Reynolds number is often low and viscous forces dominate inertia. A cell cannot coast like a macroscopic vehicle; it must continually generate force to move through fluid.

---

# Part IX — Integrated failure modes and environmental physiology

## 41. Physiological bottlenecks propagate across systems

Examples:
- low oxygen limits aerobic ATP production, which constrains muscle, pumps, transport and repair;
- dehydration reduces blood/hemolymph volume or plant water potential, affecting perfusion, cooling, stomata and tissue mechanics;
- poor nutrient absorption reduces biosynthesis, immunity, growth and reproduction;
- impaired excretion changes ion balance and pH, affecting neural and muscle function;
- high temperature increases metabolic demand while reducing oxygen solubility and changing protein function;
- infection can divert resources and damage exchange surfaces;
- mechanical injury can interrupt vessels, nerves, epithelial barriers and transport networks.

A model should represent causal bottlenecks, not stack independent status effects.

## 42. Environmental gradients and organismal niche

Organisms experience spatially variable:
- oxygen;
- CO2;
- temperature;
- humidity;
- salinity;
- pH;
- toxins;
- food;
- water potential;
- flow;
- substrate resistance;
- light and radiation.

Physiological performance depends on the intersection of multiple tolerances. A habitat may provide abundant food but insufficient oxygen, or suitable temperature but damaging salinity. A single “biome suitability” score loses these constraints.

## 43. Acclimation, plasticity and evolutionary adaptation

Acclimation is reversible physiological adjustment within an individual's lifetime; developmental plasticity can alter body structure or life history; evolutionary adaptation changes heritable traits across generations. These must not be conflated.

A species may adapt through:
- receptor sensitivity;
- transport protein expression;
- vessel or exchange-surface architecture;
- respiratory pigment properties;
- metabolic pathway changes;
- excretory strategy;
- body size and shape;
- locomotor mechanics;
- behavior and habitat selection.

The same environmental pressure can select different solutions in different lineages because developmental and historical constraints differ.

---

# Part X — Quantitative model framework

## 44. A minimal integrated physiological state vector

A future organism model could use a bounded state vector such as:

\[
\mathbf{x}=(
O_2,CO_2,H_2O,\text{ions},pH,\text{energy},
\text{nutrients},\text{waste},T,
\text{damage},\text{hydration},\text{fatigue},
\text{sensory confidence},\text{developmental state}
).
\]

This is a proposed abstraction, not an existing Seedrift data structure. Each variable needs units, bounds, sources/sinks, update timescale, and organism-specific relevance.

## 45. Coupled mass and energy budgets

For each conserved substance i:

\[
\frac{dM_i}{dt}=I_i-O_i+P_i-C_i,
\]

where I is intake, O is outflow, P production, and C consumption or transformation. The meaning of each term must be explicit to avoid double counting.

Energy balance:

\[
\frac{dE}{dt}=E_{assimilated}+E_{stored\ release}
-E_{maintenance}-E_{activity}-E_{growth}-E_{repair}-E_{loss}.
\]

Energy conversion efficiency must be bounded. Stored energy cannot be negative. Growth and repair must consume both energy and material.

## 46. Coupled transport graph

A network model can represent compartments as nodes and transport pathways as edges. Each edge has:
- conductance or permeability;
- flow direction;
- capacity;
- transport species;
- energy cost;
- damage state;
- regulatory control;
- failure mode.

Nodes have:
- volume;
- concentration;
- production and consumption;
- local exchange surface;
- pressure or potential;
- storage capacity.

This abstraction can represent animal vasculature, plant xylem/phloem, fungal mycelium, and microbial channels without pretending their biology is identical. Their constitutive laws and transport drivers remain system-specific.

## 47. Exchange-surface model

A generic exchange surface can expose:
- area;
- barrier thickness;
- permeability;
- gradient;
- flow on each side;
- water/ion leakage;
- fouling or damage;
- active transport capacity.

The exchange rate can be approximated by:

\[
\dot n_i=K_i A\Delta \mu_i,
\]

where K_i is an effective transport coefficient and Δμ_i is a chemical-potential difference. This is a generalized linear-response abstraction. Actual transport may be nonlinear, saturable, gated, or active.

## 48. Control loops and delays

For each regulated variable, define:
- sensed quantity;
- receptor and noise;
- target range or viability bounds;
- controller;
- effector;
- response delay;
- energy cost;
- overshoot or failure mode;
- adaptation and memory.

Do not use instantaneous global correction. Real transport and hormonal systems have finite delays, capacity limits, and spatial gradients.

## 49. Numerical and simulation considerations

A plausible simulation architecture should:
- use deterministic fixed-step regional updates;
- separate fast local control from slow structural adaptation;
- aggregate distant organisms;
- preserve conserved quantities across LOD transitions;
- cap graph nodes, edges, and active updates;
- avoid unbounded per-organism detailed networks;
- use event-triggered updates for rare physiological transitions;
- preserve state provenance and species-specific parameters.

The stiffest process should not dictate the global timestep. Use multirate integration, analytic updates for simple decay/relaxation, and coarse-grained effective fluxes where appropriate.

---

# Part XI — Seedrift-specific implications

## 50. Existing systems and honest boundaries

Seedrift already has:
- a deterministic planetary sampler for climate, moisture, elevation, and biome signals;
- regional ecological and hydrological simulation;
- atmospheric gases, wind, precipitation, local emitters and hazard sampling;
- fungal ecology and spore sources;
- dormant fauna physiology, movement and predation;
- creature sensory/acoustic systems;
- player oxygen reserve and environmental hazards;
- physical material profiles and collision/traction research;
- bioenergetics, membrane biophysics, cellular mechanochemistry, biomaterials, evolutionary biomechanics and microbial ecology research.

These systems form useful environmental and ecological foundations. They do **not** amount to a complete animal physiology engine, plant hydraulic network, organ-level circulatory simulator, digestion system, or sensory nervous-system simulator.

## 51. Proposed species physiology profiles (not implemented)

A future species profile should describe capabilities, not assume organs:
- resource acquisition mode;
- transport architecture;
- gas exchange strategy;
- water and ion balance strategy;
- waste transformation/excretion;
- thermal strategy;
- locomotor actuator and support system;
- sensory modalities and ranges;
- control architecture;
- metabolic scaling;
- tolerance curves;
- developmental and reproductive constraints.

For each capability, store:
- mechanism family;
- relevant environmental variables;
- capacity and limiting factors;
- energy/material cost;
- response timescale;
- failure threshold;
- evidence tier;
- uncertainty and provenance.

## 52. Proposed fidelity tiers

**Local detailed:** Only nearby or narratively important organisms receive detailed transport, sensory, locomotor and short-term physiological updates.

**Regional aggregate:** Species populations carry average energy, hydration, oxygen stress, nutrient limitation, thermal stress, and reproductive condition. Network function is represented by effective rates or aggregate traits.

**Distant ecosystem:** Track survival, growth, reproduction, migration, and material/environmental effects using species-specific response functions.

**Dormant:** Preserve identity and accumulated state; advance only essential coarse processes. On reactivation, restore consistent physiological budgets without simulating every missed heartbeat or molecular event.

## 53. Integration opportunities

If later approved, the most valuable cross-system links would be:
1. Atmospheric oxygen and toxicity ↔ organism-specific gas exchange and metabolism.
2. Soil moisture and salinity ↔ root uptake, fungal transport and water balance.
3. Nutrient patches ↔ feeding, digestion, fungal exploration and population dynamics.
4. Temperature ↔ metabolic rate, enzyme performance, locomotion and water loss.
5. Substrate mechanics ↔ locomotor cost, burrowing and root/hyphal penetration.
6. Injury and toxins ↔ tissue repair, excretion, immune cost and survival.
7. Sensory ecology ↔ navigation, foraging, predator avoidance and habitat selection.
8. Transport network topology ↔ resilience, resource distribution and growth strategy.

These are design opportunities, not implemented features.

## 54. Research priorities before implementation

A complete implementation plan must first choose representative species and ecological roles. It is scientifically unhelpful to implement an abstract “all organisms” system without selecting target physiology.

Recommended representative set:
- small aquatic animal with gill exchange and strong osmotic challenge;
- terrestrial ectotherm with cutaneous/pulmonary or tracheal gas exchange;
- active terrestrial animal with high locomotor demand;
- plant with xylem/phloem and stomatal regulation;
- saprotrophic fungus with extracellular digestion and mycelial transport;
- mycorrhizal fungus with host exchange;
- microbial biofilm with diffusion-limited gradients.

Each representative system should be benchmarked against measurable behavior before adding generality.

---

# Part XII — Misconceptions and evidence boundaries

## 55. Common mistakes to avoid

- Do not assume all animals have closed circulatory systems or mammalian-style organs.
- Do not assume open circulation is inherently primitive or inefficient.
- Do not equate bulk flow with tissue exchange.
- Do not assume one vascular branching exponent is universal.
- Do not treat oxygen availability as equivalent to oxygen delivery or cellular oxygen use.
- Do not model ventilation independently of perfusion, water balance, and metabolic demand.
- Do not model digestion independently of motility, food structure, mucus, and microbiota.
- Do not assume food energy equals assimilated energy.
- Do not treat excretion as one generic waste variable.
- Do not assume all organisms drink water or use kidneys.
- Do not equate plant xylem/phloem with animal blood vessels.
- Do not treat fungal networks as fixed pipes; they grow, fuse, and remodel.
- Do not assume all sensory systems are neural.
- Do not assume movement is always energy-optimal.
- Do not give every creature the same control architecture.
- Do not use a single metabolic scaling exponent for every trait.
- Do not let physiological state variables become unbounded or violate conservation.
- Do not present proposed Seedrift profiles as existing code.

## 56. Confidence categories

**Strong general principles:** diffusion distance increases transport time quadratically; exchange depends on area, barrier thickness and gradients; transport networks trade construction, maintenance, flow and resilience; physiological systems are coupled; water/ion regulation has energetic costs; sensory feedback contributes to movement control.

**Context-dependent mechanisms:** Murray-type branching optimization; particular respiratory pigments; specific endocrine control pathways; exact allometric exponents; plant hydraulic safety–efficiency curves; gut microbiome effects; mycorrhizal resource exchange.

**Speculative or model-dependent:** universal optimal network topology; one cross-kingdom physiological state vector with identical parameters; generic organismal intelligence from network complexity; direct translation of vertebrate organ physiology to fictional species.

---

# Part XIII — Integrated coverage and conclusion

## 57. Coverage map

| Connected domain | Core questions |
|---|---|
| Scaling | Diffusion, surface area, volume, metabolic allometry |
| Transport | Network topology, flow, resistance, resilience |
| Circulation | Open/closed systems, pumps, pigments, heat |
| Gas exchange | Diffusion, ventilation, perfusion, water loss |
| Nutrition | Feeding, digestion, motility, absorption, microbiomes |
| Excretion | Nitrogen waste, detoxification, water/ion balance |
| Homeostasis | pH, osmolarity, endocrine and local feedback |
| Sensory ecology | Receptor evolution, modality, information value |
| Movement | Sensorimotor control, muscle, elasticity, substrate |
| Plants | Xylem, phloem, stomata, hydraulic safety |
| Fungi | Mycelial flow, network topology, nutrient trade |
| Microbes | Biofilm gradients, channels, collective metabolism |
| Evolution | Ecological specialization, trade-offs, plasticity |
| Computation | Budgets, graph models, multirate simulation, fidelity |
| Seedrift | Species profiles, environmental coupling, proposed tiers |

## 58. Main conclusions

1. Organismal physiology is a coupled transport, exchange, control, and mechanical system.
2. Body size and geometry impose transport constraints, but evolution produces multiple solutions.
3. Circulatory, respiratory, digestive, excretory and sensory systems must be modeled as interacting processes.
4. Water, ions, oxygen, nutrients, heat and waste are shared cross-system variables.
5. Plants, fungi, microbes and animals solve similar physical problems with distinct architectures.
6. Network topology influences performance and resilience; optimality is conditional, not universal.
7. Sensory systems are selective ecological interfaces, and feedback shapes movement.
8. Growth, activity, repair and reproduction compete for finite energy and materials.
9. Seedrift should use species-specific capability profiles and bounded fidelity tiers rather than a universal organ template.
10. The next synthesis should connect organismal systems to ecological interactions, life-history strategies, reproductive allocation, population dynamics, and ecosystem engineering.

---

## References

[1] “Systematic review and meta-analysis of Murray's law in the coronary arterial circulation.” *American Journal of Physiology-Heart and Circulatory Physiology* (2024). https://doi.org/10.1152/ajpheart.00142.2024

[2] Jessen, E., Steinbach, M. C., Debbaut, C. & Schillinger, D. (2024). “Branching Exponents of Synthetic Vascular Trees Under Different Optimality Principles.” *IEEE Transactions on Biomedical Engineering*, 71(4), 1345–1354. https://doi.org/10.1109/TBME.2023.3334758

[3] “A Review of the ‘Open’ and ‘Closed’ Circulatory Systems: New Terminology for Complex Invertebrate Circulatory Systems in Light of Current Findings.” https://doi.org/10.1155/2009/301284

[4] Hopkins, S. R., Prisk, G. K. & Wagner, P. D. (2025). “Advances in gas-exchange physiology and pathophysiology.” https://pmc.ncbi.nlm.nih.gov/articles/PMC12260787/

[5] Miserocchi, G. & Beretta, E. (2026). “Heart–Lung Interactions in Gas Exchange: From Physiology to Pathophysiology.” *Comprehensive Physiology*, 16(2), e70149. https://doi.org/10.1002/cph4.70149

[6] Ribeiro, R. V. & Jansen, S. (2026). “Stems and leaves of angiosperms follow a convex trade-off to optimise hydraulic safety and efficiency.” *New Phytologist*. https://doi.org/10.1111/nph.70895

[7] de Loubens, C., Capuano, E., Loverdo, C., de Jonge, C. S. & El Aidy, S. (2025). “Interregulation of gut transport and motility: the way forward.” *American Journal of Physiology-Gastrointestinal and Liver Physiology*. https://doi.org/10.1152/ajpgi.00294.2025

[8] “Gut motility as a driver of microbial community architecture and host-microbe evolution.” (2026). PubMed PMID 41832088. https://pubmed.ncbi.nlm.nih.gov/41832088/

[9] Basile, E. J., Shukla, K., Launico, M. V. & Sheer, A. J. (2025). “Physiology, Nutrient Absorption.” StatPearls. https://www.ncbi.nlm.nih.gov/books/NBK597379/

[10] “A travelling-wave strategy for plant–fungal trade.” (2025). *Nature*, 639, 172–180. https://www.nature.com/articles/s41586-025-08614-x

[11] Antunes, P. M. (2025). “Fluid mechanics within mycorrhizal networks: exploring concepts, traits, and methodologies.” *New Phytologist*, 248(3), 1180–1191. https://doi.org/10.1111/nph.70509

[12] “Endocrine and enzymatic control of teleost osmoregulation: insights into physiological adaptations.” (2026). *Frontiers in Pharmacology*. https://doi.org/10.3389/fphar.2026.1946267

[13] Valencia-Montoya, W. A., Pierce, N. E. & Bellono, N. W. (2024). “Evolution of Sensory Receptors.” *Annual Review of Cell and Developmental Biology*, 40, 353–379. https://doi.org/10.1146/annurev-cellbio-120123-112853

[14] Goulding, M., Bollu, T. & Büschges, A. (2025). “Sensory Feedback and the Dynamic Control of Movement.” *Annual Review of Neuroscience*, 48, 405–423. https://doi.org/10.1146/annurev-neuro-112723-042229

[15] “Muscle power amplification may enhance sprint performance and broaden the thermal performance of the lizard Sceloporus occidentalis. II: Muscle power and series elastic element properties.” (2026). https://pmc.ncbi.nlm.nih.gov/articles/PMC13723398/

[16] “Behavioural energetics in human locomotion: how energy use influences how we move.” (2025). PubMed PMID 39973202. https://pubmed.ncbi.nlm.nih.gov/39973202/

[17] “Engineering principles in plant metabolism: integrating control, mechanics, and transport under dynamic environments.” (2026). *Plant Physiology*. https://academic.oup.com/plphys/article/202/1/kiag535/8750099

[18] Fukasawa, Y. (2025). “The behavior of fungal mycelia.” *Japanese Journal of Ecology*, 74(2), 215–227. https://doi.org/10.18960/seitai.74.2_215

---

**Status:** Research only. No new circulation, respiration, digestion, excretion, sensory, locomotion, plant vascular, fungal transport, or organismal physiology runtime implementation is claimed. No tests, audits, or runtime validation were run. No PR, merge, or main-branch change was made.
