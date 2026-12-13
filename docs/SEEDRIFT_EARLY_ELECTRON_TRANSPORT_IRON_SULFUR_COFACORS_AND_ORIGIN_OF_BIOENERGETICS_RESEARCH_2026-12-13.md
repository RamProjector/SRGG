# Seedrift Research: Early Electron Transport, Iron–Sulfur Cofactors, and the Origin of Bioenergetics

**Research date:** 2026-12-13  
**Status:** Literature synthesis and simulation-design proposal. It is not a demonstrated historical reconstruction and introduces no runtime implementation.

## Executive finding

Modern cellular energy conservation couples redox chemistry, membrane transport, ion gradients, and ATP synthesis. The evolutionary origin of this integrated machinery remains unresolved. However, evidence from prebiotic chemistry and molecular phylogeny identifies plausible intermediate functions:

- Iron–sulfur minerals can mediate electron transfer to biological cofactors under anaerobic prebiotic-style conditions.
- Short iron–sulfur peptides can catalyze redox reactions that generate a pH gradient across model protocell membranes.
- Heme and iron–sulfur clusters have experimentally supported prebiotic chemistry, although their incorporation into a persistent protocell remains unresolved.
- Several electron-transport protein families and ATP synthase components appear ancient in phylogenetic reconstructions, often at least as old as LUCA.
- A 2026 study reports mineral-catalyzed phosphorylation chemistry under simulated serpentinizing hydrothermal conditions, producing phosphate-containing compounds relevant to energy metabolism.

These findings support a research program in which geochemical redox reactions and simple cofactors precede or overlap with the evolution of membrane proteins. They do not establish a complete prebiotic electron transport chain or a unique historical sequence.

## 1. Why electron transport matters

An electron transport chain (ETC) is a set of redox-active components that transfer electrons from donors to acceptors. In many modern organisms, membrane-associated electron transfer is coupled to the movement of ions across a membrane. The resulting electrochemical gradient can drive ATP synthesis and other forms of cellular work.

A complete energy-conserving system therefore needs more than a favorable redox reaction. It needs:

1. A donor with electrons available at a suitable redox potential.
2. An acceptor able to receive those electrons.
3. Catalysts or carriers that make the transfer kinetically accessible.
4. A mechanism that couples electron transfer to ion movement or another useful energy-transfer process.
5. A compartment that maintains the resulting gradient long enough to use it.
6. A route to regenerate consumed reactants and maintain the catalytic components.

A mineral surface can perform one of these functions without performing all of them. Seedrift must represent each function separately.

## 2. Geological electron transfer and iron–sulfur minerals

### 2.1 Abiotic reduction of NAD+

Weber et al. experimentally demonstrated that iron-sulfide minerals can mediate reduction of NAD+ to NADH under anaerobic prebiotic-style conditions. Their reported reaction did not require ultraviolet light, peptide ligands, or dissolved mediators. The work combined spectroscopic observation with thermodynamic modeling.

This result demonstrates that geological materials can transfer electrons to a cofactor used in all known life. It does not demonstrate that NAD+ itself was available in the relevant early environment at sufficient concentration, that a complete NAD/NADH cycle existed, or that this reaction powered an ancient cell.

### 2.2 Metal sulfides and protometabolic chemistry

Transition-metal sulfides have been studied as candidate catalysts for prebiotic organic chemistry. Experiments have reported selected reactions involving carbon dioxide, hydrogen sulfide, iron sulfides, and organic intermediates. Some proposed iron–sulfur-world reactions use mineral oxidation as a source of reducing power.

The evidence is reaction-specific. Metal identity, mineral phase, surface condition, pH, temperature, pressure, reactant activity, and reaction duration all influence outcomes. Some reactions are stoichiometric rather than catalytic, and reported product yields can be low. A simulation must not infer broad metabolic function from the presence of pyrite or greigite alone.

### 2.3 Direct mineral-to-cofactor bridge

NAD+/NADH is a modern soluble redox cofactor. The Weber experiment is particularly useful as a bridge between geochemical electron donors and a biological cofactor. A model can begin with mineral-mediated reduction and then ask what additional reactions are needed to regenerate the oxidized or reduced cofactor and connect it to other transformations.

This is a candidate reaction module, not a prebiotic pathway already demonstrated end to end.

## 3. Iron–sulfur peptides and membrane gradients

Bonfio et al. (2018), “Prebiotic iron–sulfur peptide catalysts generate a pH gradient across model membranes of late protocells,” reported a possible connection between redox catalysis and chemiosmotic energy storage.

The experimental system involved short iron–sulfur peptide catalysts accepting electrons from NADH. Electrons were passed toward terminal acceptors such as hydrogen peroxide or an intermediate carrier such as ubiquinone. Reduction of hydrogen peroxide produced hydroxide, contributing to a pH gradient across model protocell membranes.

The authors interpreted the results as a possible selective advantage for protocells whose chemistry coupled catabolism to anabolism.

Important limitations:

- The experiment used model membrane systems and specified chemical conditions.
- It does not establish that the same peptides, cofactors, membrane compositions, or acceptors existed together in the historical first protocells.
- A pH gradient generated by one reaction does not by itself establish sustained chemiosmotic ATP synthesis.
- The system requires explicit accounting for electron donors, acceptors, catalyst state, hydroxide/proton flux, buffer capacity, and membrane permeability.

For Seedrift, this experiment is a valuable benchmark target for a later coupled redox–membrane module.

## 4. Heme and iron–sulfur cluster chemistry

Rossetto et al. (2024) review experimental and spectroscopic evidence for prebiotic routes to heme and iron–sulfur clusters.

Key findings discussed include:

- Plausible pathways for synthesis of heme and iron–sulfur clusters, in some cases facilitated by ultraviolet light.
- Heme associated with amphiphiles can show peroxidase-like catalytic activity.
- Such activity could consume hydrogen peroxide and couple its reduction to oxidation of organic substrates.
- Iron–sulfur peptide clusters span a range of redox potentials depending on cluster nuclearity and ligand environment.
- The ability of iron–sulfur peptides to partition into lipid membranes and directly support organic synthesis remains unresolved.

A crucial issue is whether these cofactors were first used in free solution, on mineral surfaces, or in membrane-associated systems. Their eventual biological role is clear; their prebiotic history is not.

## 5. Evolution of biological cluster-assembly machinery

Iron–sulfur clusters are essential cofactors in many modern redox proteins. Cells use dedicated machinery to assemble and deliver clusters safely and reliably.

A 2024 review compares the evolution of several cluster-biogenesis systems:

- SMS and MIS are proposed to have been present in LUCA.
- ISC, SUF, and NIF systems diversified later in cellular evolution.
- Their distribution and phylogeny provide clues to changing environmental pressures, including the later increase in environmental oxygen.

This evolutionary reconstruction is not equivalent to knowing how the first iron–sulfur clusters formed. Mineral-mediated cluster formation and biological cluster assembly are distinct processes. Seedrift should model the transition as a hypothesis: abiotic cluster availability, peptide stabilization, cofactor incorporation, and eventual evolved biosynthesis.

## 6. Electron-transport components before and around LUCA

Goldman, Weber, LaRowe, and Barge (2023) synthesize phylogenetic and experimental evidence for early electron transport.

Their review reports that:

- ATP synthase components appear to have evolved before LUCA.
- Ancestral proteins related to components of Complex I and Complex III occur across different modern energy-conservation systems.
- Quinones serve as mobile electron carriers in many ETCs, although methanogens are an important exception.
- Iron–sulfur clusters, NADH, and flavins recur across many systems.
- Ancestors of Rieske proteins, cytochrome b, molybdopterin-containing proteins, and [NiFe] hydrogenases are inferred in LUCA-associated protein histories.

However, ancient protein ancestry does not uniquely establish ancestral biochemical function. A homolog of a modern protein may have had a different substrate, direction, coupling mechanism, or physiological role in the ancestor.

The review proposes a useful bridge between bottom-up and top-down research:
- Bottom-up experiments test whether minerals, cofactors, peptides, and model compartments can perform individual energy-conserving functions.
- Top-down phylogenetics reconstructs which molecular systems existed in ancient cellular lineages.
- Ancestral sequence reconstruction and functional characterization can narrow the gap between them.

No complete prebiotic ETC with a continuous, experimentally demonstrated set of reactions has yet been established.

## 7. Three candidate routes from geochemistry to membrane energy conservation

### 7.1 Geochemical gradient and ancestral ATP synthase

An environmental pH gradient could, in principle, power an early ATP synthase once such a complex existed. This proposal requires a membrane that retains the gradient and a rotary catalytic complex capable of coupling ion flow to ATP synthesis. The origin of the enzyme remains a separate evolutionary problem.

### 7.2 Quinone redox loop

A membrane-associated quinone can carry electrons and protons between different sides of a membrane. If reduction and oxidation occur in spatially separated locations, a redox loop can contribute to a transmembrane proton gradient.

A prebiotic route requires plausible quinone synthesis, membrane partitioning, compatible electron donors and acceptors, and a net gradient under the actual local conditions. The existence of modern quinone systems does not establish that the earliest systems used the same compounds.

### 7.3 Substrate-turnover-driven ion pumping

Some modern complexes couple substrate turnover and electron transfer to ion translocation. An ancestral hydrogenase-like component may have participated in hydrogen metabolism and ion coupling. Phylogenetic reconstruction suggests ancient hydrogenase-related components, but ancestral functions remain uncertain.

These three routes should be represented as competing or potentially overlapping hypotheses, not as a fixed historical progression.

## 8. A new 2026 development: mineral-catalyzed phosphorylation

The 2026 study “Hydrothermal origin of metabolic phosphorylation” reports that palladium-bearing awaruite (a Pd–Ni–Fe alloy associated with serpentinizing hydrothermal systems) catalyzes phosphite-dependent phosphorylation.

Reported products include phosphorylated glycerol, ribose, glucose, serine, and cytidine, as well as pyrophosphate, polyphosphates, ADP, phosphocreatine, and acetyl phosphate under the tested conditions. The authors propose that phosphite oxidation produces a reactive phosphorus-containing intermediate, possibly metaphosphate, but its identity remains unresolved.

This result is important because it suggests a geochemical route to several phosphate-containing molecules central to modern metabolism. It does not establish that a prebiotic environment generated ATP continuously, that phosphorylation was coupled to a complete metabolic network, or that the specific mineral was widespread in every candidate origin environment.

Seedrift should treat it as a new, condition-specific reaction module with uncertainty over the active intermediate and geological distribution.

## 9. A revised energy-conservation architecture for Seedrift

Represent the system as connected modules:

1. **Geological boundary conditions:** mineral phases, fluid chemistry, pressure, temperature, redox state, pH, and flow.
2. **Abiotic electron-transfer network:** mineral surfaces, dissolved metals, small-molecule redox couples, and electron donors/acceptors.
3. **Cofactor chemistry:** NAD-like molecules, flavins, quinones, heme, and iron–sulfur clusters, each with its own synthesis, degradation, redox states, and availability.
4. **Peptide/protein catalysts:** explicit catalyst sequence or class, metal binding, activity, stability, and membrane association.
5. **Membrane and compartment:** composition, permeability, geometry, charge, ion gradients, and leakage.
6. **Energy-coupling mechanism:** proton or sodium transport, redox loops, substrate-level phosphorylation, or ATP synthase where justified.
7. **Metabolic integration:** finite reactant inventories, product use, regeneration, and coupling to synthesis and maintenance.
8. **Heredity and selection:** only after the system has a defensible mechanism for reproduction and inheritance.

### 9.1 Required chemical state

For every chemical species, track:
- Formula and elemental composition.
- Charge and protonation state.
- Concentration/activity and phase.
- Redox state and relevant standard potential.
- Compartment or surface location.
- Production, consumption, degradation, and transport fluxes.
- Uncertainty and evidence provenance.

For mineral catalysts, also track surface sites, oxidation state, passivation, dissolution, precipitation, and regeneration.

### 9.2 Conservation

For a reaction network with stoichiometric matrix (S) and elemental-composition matrix (A):

[
AS=0
]

for balanced closed reactions. Charge must also balance. Open reactors may exchange material only through explicit boundary fluxes.

Energy accounting must include chemical free-energy changes, electrical and concentration gradients, heat exchange, and irreversible dissipation. A catalyst changes kinetics, not the equilibrium free-energy difference of a reaction.

### 9.3 Multiscale methods

- Use deterministic kinetic ODEs for high-copy reaction systems where a continuum approximation is valid.
- Use stochastic reaction simulation for low-copy compartments and rare molecular events.
- Use conservative transport for fluid and membrane fluxes.
- Use surface-site models for heterogeneous mineral catalysis.
- Use reduced, calibrated membrane models before attempting expensive molecular-scale membrane simulation.
- Couple fast redox and ion processes to slower geological and evolutionary processes through controlled multirate integration.

## 10. Verification and validation ladder

1. Reproduce the reported mineral-mediated NAD+ reduction under the specific experimental conditions.
2. Reproduce the iron–sulfur peptide redox and model-vesicle pH-gradient experiment.
3. Reproduce selected heme/amphiphile catalytic observations.
4. Verify iron–sulfur cluster formation and redox-potential changes across ligand and cluster variants.
5. Reproduce reported mineral-catalyzed phosphorylation products, including uncertainties in the proposed reactive intermediate.
6. Verify electron, proton, charge, and elemental conservation for coupled reactions.
7. Test membrane gradient retention and leakage against measured permeability.
8. Test the sensitivity of every result to pH, temperature, ionic strength, reactant activity, mineral composition, and transport.
9. Compare alternative electron donors, terminal acceptors, cofactors, and membrane compositions.
10. Only after isolated benchmarks pass, investigate whether modules can operate together in a spatially connected protocell model.

The target is not to force a route to life. The target is to discover which combinations can physically and chemically persist, and which fail.

## 11. Research sources

1. Goldman, A. D., Weber, J. M., LaRowe, D. E., & Barge, L. M. (2023). “Electron transport chains as a window into the earliest stages of evolution.” PNAS 120(34), e2210924120. https://doi.org/10.1073/pnas.2210924120  
   Full text: https://pmc.ncbi.nlm.nih.gov/articles/PMC10451490/
2. Weber, J. M. et al. (2022). “Testing Abiotic Reduction of NAD+ Directly Mediated by Iron/Sulfur Minerals.” Astrobiology 22(1). https://doi.org/10.1089/ast.2021.0035
3. Bonfio, C. et al. (2018). “Prebiotic iron–sulfur peptide catalysts generate a pH gradient across model membranes of late protocells.” Nature Catalysis 1, 616–623. https://doi.org/10.1038/s41929-018-0116-3
4. Rossetto, D., Cvjetan, N., Walde, P., & Mansy, S. S. (2024). “Protocellular Heme and Iron–Sulfur Clusters.” Accounts of Chemical Research 57(16), 2293–2302. https://doi.org/10.1021/acs.accounts.4c00254
5. “When iron and sulfur met on an anoxic planet and eventually made clusters essential for life.” (2024). BBA Molecular Cell Research 1871(5), 119730. https://doi.org/10.1016/j.bbamcr.2024.119730
6. Mahendrarajah, T. A. et al. (2023). “ATP synthase evolution on a cross-braced dated tree of life.” Nature Communications 14. https://doi.org/10.1038/s41467-023-42924-w
7. “The Unfinished Reconstructed Nature of the Last Universal Common Ancestor.” (2024). Journal of Molecular Evolution 92, 584–592. https://doi.org/10.1007/s00239-024-10187-8
8. Riazi-Sekowski, S. & Bundang, K. (2026). “Organic Cofactors in the Electron Transport Chain: Properties and Connection to the Prebiotic World.” https://doi.org/10.1002/syst.202500037
9. “Hydrothermal origin of metabolic phosphorylation.” (2026). FEBS Journal. https://doi.org/10.1111/febs.70737
10. Cody, G. D. (2004). “Transition Metal Sulfides and the Origins of Metabolism.” Annual Review of Earth and Planetary Sciences 32, 569–599. https://doi.org/10.1146/annurev.earth.32.101802.120225

## Conclusion

The emergence of biological energy conservation may have involved a gradual recruitment of geological redox chemistry, mineral catalysts, small organic cofactors, iron–sulfur peptides, membranes, and eventually protein-based ion-translocating complexes. The order and continuity of these transitions remain unresolved.

For Seedrift, the correct target is a testable family of coupled geochemical and protocellular models. It must preserve reaction-level evidence, uncertainty, material and charge conservation, membrane physics, and energy accounting. It must not start with a modern respiratory chain or assume that a mineral-rich vent automatically generates life.
