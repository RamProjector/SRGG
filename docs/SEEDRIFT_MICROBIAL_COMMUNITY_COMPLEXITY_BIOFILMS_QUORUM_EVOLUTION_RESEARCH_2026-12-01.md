# Seedrift Microbial Community Complexity, Biofilms, Quorum Sensing and Evolution Research — 2026-12-01

**Scope:** Microbial mats, biofilms, extracellular polymeric substances (EPS), spatially structured communities, metabolic cross-feeding, quorum sensing, electrical/chemical communication, phage ecology, horizontal gene transfer, ecological succession, priority effects, microbial multicellularity, and eco-evolutionary feedback.

**Status:** Research and architecture guidance only. Microbial communities are diverse and context-dependent; the mechanisms described do not imply a universal developmental sequence. No detailed biofilm, genetic evolution, quorum-sensing, or microbial multicellularity runtime system is claimed implemented in Seedrift.

## 1. Why spatial structure changes ecology

Microbes often live in surface-attached, porous, or aggregated communities rather than as uniformly mixed cells. At microscale, diffusion distances are short, gradients are steep, and local interactions can be more important than bulk environmental averages. A cell may experience oxygen, pH, nutrient, and waste concentrations very different from the surrounding water.

The 2026 FEMS Microbiology Reviews synthesis emphasizes that spatial structure affects cross-feeding, quorum sensing, niche construction, founder effects, allele surfing during range expansion, and community stability. It also notes that connecting microscale processes to ecosystem-scale outcomes remains a major challenge.

A Seedrift model should not treat a biofilm as simply a higher density of free-floating organisms. It is a structured habitat with transport resistance, chemical gradients, attachment, local interactions, and its own history.

## 2. Biofilm life cycle and extracellular polymeric substances

Biofilms commonly form through surface encounter, reversible attachment, more stable adhesion, matrix production, growth, maturation, and dispersal. These are useful conceptual stages, but real biofilms do not always follow a single linear sequence. Environmental conditions, species, hydrodynamics, surface chemistry, and predation alter the process.

EPS matrices can contain polysaccharides, proteins, extracellular DNA, lipids, water, trapped minerals, and other compounds. EPS provides adhesion and cohesion, changes diffusion and mechanical behavior, retains enzymes and nutrients, and creates microsites. Matrix composition is environmentally regulated and can change with stress, community composition, and developmental state.

Represent EPS as a material field with:
- biomass and composition classes;
- water content and porosity;
- attachment strength and cohesion;
- effective diffusivity for each chemical species;
- permeability and erosion susceptibility;
- mineral binding/precipitation capacity;
- degradation and turnover rates.

Do not assume EPS is impermeable. Its effects are species- and solute-dependent and should be represented as altered transport rather than a binary wall.

## 3. Stratification and micro-niches

Metabolic consumption and production can create steep gradients within millimetres or less. Oxygenic phototrophs may generate oxygen near illuminated surfaces, while respiration consumes it below. Sulfide can diffuse upward from anoxic sediment and meet oxygen near an interface. Light, nutrients, pH, and redox conditions vary with depth and time.

A single biofilm may therefore contain adjacent aerobic, microaerobic, anoxic, phototrophic, fermentative, sulfur-cycling, and mineral-transforming zones. Day-night cycles can shift these zones: photosynthetic oxygen production may cease at night while respiration continues.

For simulation, use a small number of vertical micro-layers or reaction compartments, each with its own species pools and solute inventories. Resolve the gradients that change which metabolic guild can operate; avoid an expensive individual-cell CFD model.

## 4. Resource partitioning and metabolic cross-feeding

Communities can divide resources across space and time. One guild may produce organic acids, hydrogen, oxygen, sulfide, vitamins, or other metabolites consumed by another. Cross-feeding can stabilize coexistence when metabolites are locally retained, but it can also create dependence and vulnerability.

Spatial proximity matters. A metabolite that is rapidly diluted may not support a distant partner; EPS and pore structure can increase local retention. Conversely, flow can bring fresh donors and acceptors while washing away products.

Represent cross-feeding as explicit producer-consumer links over shared metabolite pools. Flux should be limited by producer rate, transport, consumer uptake capacity, and stoichiometric demand. Avoid granting a consumer access to a metabolite merely because another species produces it somewhere in the region.

## 5. Quorum sensing is context-dependent communication

Quorum sensing (QS) uses diffusible or contact-mediated signals to regulate gene expression in response to local population and environmental context. Signal concentration is not a perfect cell counter: it also depends on production rate, degradation, flow, diffusion, adsorption, and geometry.

QS can regulate attachment, EPS production, dispersal, secondary metabolites, resource acquisition, stress responses, and interactions with other species. Signals can be intercepted, degraded, or interpreted by neighboring populations. The 2026 review describes distinct ecological relay architectures: direct perception of another population's signal, response to a signal-regulated effector, or response to an environmental change caused by the signaling population.

A reduced model should track signal concentration and response thresholds with signal production, decay, diffusion, and advection. Include receptor compatibility and environmental degradation. Do not assume all organisms communicate through one universal signal or that high density automatically triggers cooperation.

## 6. Cooperation, cheating and conflict

Public goods such as EPS, extracellular enzymes, siderophores, and shared metabolites can benefit nearby cells. Producers pay a cost while non-producers may exploit the benefit. Spatial structure can protect cooperation when benefits remain local, but mixing and dispersal can change the balance.

Cooperation is not automatically stable or morally directional. Interactions include mutualism, commensalism, competition, exploitation, antagonism, and context-dependent switching. A strain may cooperate under one resource regime and compete under another.

Model cooperative traits with explicit costs and benefits:
- production cost to the actor;
- local benefit field;
- diffusion/decay of shared products;
- access rules and uptake competition;
- spatial assortment;
- mutation or switching rate;
- fitness effect under the current environment.

This enables emergent cooperation and cheating without scripting a fixed “friendly” species category.

## 7. Priority effects, succession and community coalescence

Early colonists can alter the habitat and determine which later species establish. Priority effects may be:
- **inhibitory:** early residents consume resources or occupy sites, excluding later arrivals;
- **facilitative:** early residents modify conditions in ways that enable later arrivals;
- **neutral/weak:** arrival order has little lasting effect under strong environmental filtering.

A 2026 biofouling succession study reports an example where early aerobic colonists deplete oxygen and facilitate later anaerobes. This is a useful mechanism, not a universal sequence.

Community coalescence occurs when distinct communities meet through dispersal, flow, disturbance, or habitat merging. Outcomes depend on source-community composition, resident community, environmental filtering, and interaction networks. Some taxa persist, others disappear, and functions may be reorganized.

For Seedrift, preserve colonization history and surface occupancy. A new species entering an established mat should encounter existing EPS, altered chemistry, occupied attachment sites, and antagonists rather than an empty habitat.

## 8. Phages and microbial predators

Viruses and phages can kill hosts, alter population density, move genes, and change community metabolism. Lysis releases cellular contents into the environment, creating dissolved organic matter and nutrients that can be recycled by other organisms. Phages may also carry genes between hosts, though transfer outcomes depend on host range and infection biology.

Other predators, including protists and specialized bacteria, can graze biofilms and restructure spatial patterns. Grazing can remove biomass, create patches, release nutrients, and favor defensive matrix production or dispersal.

A coarse model can include infection pressure and lysis as bounded population fluxes, plus a small number of predator guilds. Avoid a generic fixed mortality multiplier that ignores host specificity and spatial contact.

## 9. Horizontal gene transfer and evolutionary innovation

Horizontal gene transfer (HGT) moves genetic material between organisms outside parent-to-offspring inheritance. Major mechanisms include transformation (uptake of environmental DNA), transduction (phage-mediated transfer), and conjugation (direct cell contact and mobile genetic elements).

HGT can spread metabolic capabilities, resistance, and other traits, but transfer is constrained by compatibility, physical contact, DNA availability, mobile elements, restriction systems, and fitness costs. Gene acquisition does not guarantee expression or a useful phenotype.

For a game-scale evolutionary model, represent genes as modular capabilities with:
- donor/recipient compatibility;
- transfer mechanism and contact/range constraints;
- expression regulation;
- metabolic prerequisites;
- fitness benefit/cost under current conditions;
- retention/loss probability.

Do not equate a single transfer event with immediate species transformation. Keep strain identity and gene content distinct.

## 10. Mutation, selection, drift and spatial range expansion

Evolution operates on heritable variation. Mutation introduces variants; selection changes frequencies through differential reproductive success; genetic drift changes frequencies stochastically, especially in small populations; migration and HGT move variation between populations.

Spatial range expansion can produce founder effects and allele surfing, where variants near a moving front become common by chance and local growth. Spatially structured communities can preserve rare genotypes and epistatic combinations that would be lost in a well-mixed population.

A reduced evolutionary model should use strain-level trait variation and bounded population sizes. Avoid mutating every individual every frame. Use event-based or generation-step updates, record ancestry/trait deltas, and keep the number of represented variants capped.

## 11. Prokaryotic multicellularity and division of labor

Bacteria and archaea can form filaments, aggregates, fruiting bodies, biofilms, and other multicellular structures. These may show adhesion, communication, coordinated behavior, functional differentiation, and sometimes programmed cell death. Multiple independent evolutionary origins and mixed clonal/aggregative strategies complicate simple definitions.

Functional differentiation can allow cells to specialize in motility, matrix production, nutrient acquisition, reproduction, or stress resistance. But specialization creates dependencies and can be vulnerable if a required subpopulation disappears.

For Seedrift, represent multicellular organization as an optional higher-level state of a population, not an inevitable evolutionary stage. Require environmental and ecological conditions that make coordination beneficial, and account for the costs of differentiation and group failure.

## 12. Electrical and long-range signaling

Microbial communities can coordinate through chemical signals, ion-mediated waves, conductive structures, and extracellular electron transfer in some systems. These mechanisms are not interchangeable. Electrical signaling requires suitable ion gradients, channels, conductive pathways, or electroactive structures.

A reduced world model can expose a signal field or conductive network only for organisms/materials with an explicit mechanism. Do not give all microbial communities telepathic global coordination. Signal propagation should obey spatial attenuation, barriers, and time delay.

## 13. Biofilm mechanics and environmental disturbance

Biofilms interact mechanically with flow, shear, sediment movement, drying, freezing, and surface deformation. EPS changes viscoelasticity, adhesion, and fracture behavior. Flow can increase nutrient delivery but also detach biomass; sediment can bury a mat; drying can concentrate solutes while imposing osmotic stress.

Biofilm detachment should depend on local shear, attachment strength, matrix state, and substrate roughness. Erosion, sloughing, and dispersal redistribute biomass and attached minerals. This links microbial ecology to Seedrift's granular-fluid, hydrology, sediment transport, and fracture research.

## 14. Ecological networks and stability

A microbial community can be represented as a network of resource, metabolite, signaling, inhibitory, and predation links. Network complexity alone does not imply stability. Strong positive feedback can cause collapse or dominance; modularity can isolate disturbances; redundancy can preserve function after species loss.

Co-occurrence is not proof of direct interaction. A shared environmental preference can make two species correlate without interacting. In a simulation, interaction edges should represent known or explicitly authored mechanisms, not be inferred solely from simultaneous abundance.

Track both taxonomic composition and functional capacity. Distinct communities can perform similar biogeochemical functions, while similar taxonomic composition can behave differently under altered expression or environmental conditions.

## 15. Seedrift architecture proposal

Separate responsibilities:
- **BiofilmHabitat:** attachment sites, EPS, porosity, matrix mechanics, and surface occupancy.
- **MicroLayerTransport:** local diffusion/advection and vertical gradients in biofilm/mat compartments.
- **MicrobialGuildRegistry:** metabolic guild requirements, stoichiometry, and environmental tolerances.
- **MetaboliteExchange:** explicit cross-feeding pools and transport-limited interactions.
- **SignalField:** quorum signals, degradation, receptor compatibility, and response functions.
- **InteractionNetwork:** competition, facilitation, inhibition, predation, phage infection, and public goods.
- **ColonizationHistory:** priority effects, community coalescence, disturbance, and dispersal.
- **StrainEvolution:** mutation, selection, drift, migration, and bounded HGT.
- **GroupOrganization:** optional multicellular states and division of labor.
- **BiofilmMechanics:** adhesion, shear, erosion, detachment, and sediment burial.

These modules should exchange bounded fluxes and explicit state changes. Do not put all ecology into one global species-population dictionary or one per-frame update loop.

## 16. Conservation, numerical and modeling safeguards

- Conserve biomass and elemental inventories across growth, death, lysis, grazing, and detritus.
- Track metabolites as finite pools; cross-feeding consumes what producers actually release.
- Keep EPS carbon/nitrogen/phosphorus and water content in material budgets where modeled.
- Limit signal production and response by viable biomass and substrate.
- Separate signal concentration from cell density.
- Apply transport and degradation to signaling molecules.
- Enforce donor/acceptor stoichiometry for metabolism.
- Do not allow HGT to create matter or energy; transfer genetic information with compatibility and fitness constraints.
- Separate mutation, drift, selection, migration, and transfer.
- Keep population sizes and variant counts bounded.
- Model biofilm transport resistance without treating matrix as perfectly impermeable.
- Distinguish co-occurrence from causal interaction.
- Use multiple spatial and temporal scales; do not run deep evolutionary steps every rendered frame.
- Record uncertainty for poorly constrained ancient microbial pathways.

## 17. Recommended implementation tiers

**Tier 0 — habitat patches:** represent colonizable surfaces, environmental filters, disturbance, and occupancy history. No individual cells.

**Tier 1 — stratified microbial mats:** add a few vertical layers with oxygen/nutrient/redox gradients and guild-specific biomass pools.

**Tier 2 — EPS and cross-feeding:** add matrix properties, transport resistance, local metabolite pools, and explicit producer-consumer fluxes.

**Tier 3 — communication and interactions:** add selected quorum signals, public goods, inhibition, predation, and phage-mediated lysis with spatial ranges.

**Tier 4 — succession and evolution:** add priority effects, community coalescence, strain variants, mutation/selection/drift, and bounded HGT.

**Tier 5 — multicellular organization:** add optional division of labor, group-level benefits/costs, and coordinated stress responses for suitable guilds.

**Tier 6 — coupled ecosystem feedback:** connect mats/biofilms to sediment formation, nutrient cycles, atmospheric/ocean redox, and geological archives.

## 18. Validation scenarios

When implementation is explicitly approved:
- colonization on clean versus preconditioned surfaces;
- aerobic pioneers creating anoxic niches for later anaerobes;
- day/night oxygen and pH gradients in a photosynthetic mat;
- EPS increasing local retention while reducing effective diffusion;
- cross-feeding lost when producer and consumer are spatially separated;
- quorum signal response under low flow, high flow, and signal degradation;
- public-goods cooperation versus cheating under different dispersal rates;
- inhibitory versus facilitative priority effects;
- community coalescence after hydrologic mixing;
- phage lysis releasing nutrients and altering community composition;
- HGT limited by contact, compatibility, and fitness cost;
- range expansion showing founder effects and allele surfing;
- detachment under increasing shear and sediment burial;
- loss of a specialized subpopulation destabilizing division of labor;
- identical species pools assembling into different communities under different spatial structure.

Check elemental/biomass ledgers and verify that spatially separated interactions weaken when transport is limited.

## 19. Source notes

- Bäcker et al. (2026), *Spatial structure: shaping the ecology and evolution of microbial communities*, FEMS Microbiology Reviews — spatial organization, cross-feeding, quorum sensing, niche construction, founder effects, allele surfing, and multiscale challenges.
- Perillo et al. (2025), *A survey of computational approaches for characterizing microbial interactions in microbial mats*, Genome Biology — microbial mats as stratified systems; gradients, EPS, quorum sensing, phages, HGT, and computational modeling.
- *Biofilms: from the cradle of life to life support* (2025/2026), npj Biofilms and Microbiomes — biofilm structure, EPS, collective behavior, division of labor, stress protection, and communication.
- *Architecture and Evolution of Prokaryotic Multicellularity: Common Patterns and Diversity* (2026), Molecular Microbiology — multiple forms and origins of bacterial/archaeal multicellular organization.
- *Divide and conquer: Spatial and temporal resource partitioning structures benthic cyanobacterial mats* (2024), Journal of Phycology — spatial/temporal resource partitioning, nutrient cycling, and succession.
- *Drivers and consequences of microbial community coalescence* (2024), The ISME Journal — community mixing and assembly outcomes.
- Mondal et al. (2025), *Quorum sensing in biofilm-mediated heavy metal resistance and transformation*, Frontiers in Microbiology — context-dependent QS and metal-microbe interactions.
- *A microbiologist’s field guide to community ecology* (2026) — niche theory, trophic levels, keystone species, succession, metacommunities, and limitations of applying macroecological frameworks to microbes.
- *Succession dynamics of biofouling: Microbial composition, assembly, interaction, and function in circulating water systems* (2026), Journal of Environmental Chemical Engineering — example of environmental filtering and facilitative priority effects during biofilm succession.

## 20. Limits and interpretation

Microbial community interactions are difficult to infer from abundance correlations alone. QS is not a universal density detector; biofilm stages are not a universal linear program; HGT is constrained and does not guarantee functional innovation; and microbial multicellularity is diverse rather than a single evolutionary ladder. A planetary simulation should represent only explicit mechanisms supported by the chosen abstraction and preserve uncertainty for early-life history.

## 21. Integration with prior Seedrift research

This research connects to prior work on biogeochemical reservoir cycling, hydrothermal chemistry, redox metabolism, sediment transport, granular-fluid interactions, hydrology, atmospheric chemistry, and ecology. Biofilm EPS and stratification provide a bridge between microscopic chemical gradients and macroscopic sedimentary/geological feedbacks. Long-timescale evolution should remain separate from real-time creature simulation and should communicate through bounded regional and planetary fluxes.
