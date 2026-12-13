# Seedrift Research: Prebiotic Bioenergetics, Ion Gradients, Membrane Evolution, and Energy Coupling

**Research date:** 2026-12-13  
**Status:** Literature synthesis and simulation-design proposal; not a reconstruction of the historical origin of bioenergetics and not a runtime implementation.

## Executive finding

A chemical system cannot persist and build complexity merely because energetically favorable reactions are available. It must capture usable free energy, couple that energy to otherwise unfavorable transformations, retain essential intermediates, and avoid dissipating its gradients faster than it can regenerate them.

Modern cells commonly use electrochemical ion gradients across membranes and ATP synthase to convert that gradient into ATP. How this machinery arose is unresolved. A particularly important experimental result is that simple fatty-acid vesicles can retain proton gradients and support ATP synthesis when supplied with an existing ATP synthase under selected laboratory conditions. This demonstrates a possible membrane-level intermediate; it does **not** demonstrate the prebiotic origin of ATP synthase, the origin of the genetic code, or a complete living protocell.

For Seedrift, bioenergetics must emerge from explicit environmental gradients, membrane composition and permeability, ion transport, reaction energetics, and finite chemical inventories. Energy must never be assigned as a free abstract resource.

## 1. The bioenergetic problem

A reaction can be chemically possible but too slow, too poorly coupled, or too spatially separated to support a persistent network. A prebiotic system needs to answer four distinct questions:

1. **Source:** What physical or chemical disequilibrium supplies free energy?
2. **Capture:** What structure or reaction couples that disequilibrium to useful work?
3. **Storage/transfer:** What intermediate carries energy between reactions?
4. **Use:** Which endergonic synthesis, transport, polymerization, or maintenance process receives the coupled energy?

These are separate model components. A large environmental gradient does not imply a protocell can exploit it. A membrane can retain a gradient but may prevent necessary nutrient exchange. A catalyst can accelerate a reaction without changing its equilibrium free-energy difference.

Candidate sources include redox disequilibria, pH gradients, electrical potentials, thermal gradients, light, wet–dry cycles, and activated chemical intermediates. Their availability is planet- and location-dependent.

## 2. Geochemical ion gradients and minimal protocells

### 2.1 Experimental result

Yu et al. (2025), “Chemiosmotic ATP synthesis by minimal protocells,” reported that vesicles made from selected long-chain saturated fatty acids could maintain proton gradients. The study reconstituted ATP synthase into fatty-acid membranes and demonstrated ATP production under imposed pH gradients and controlled temperatures. The authors connect this result to possible hydrothermal settings where alkaline fluids meet more neutral or acidic water.

The study reports important constraints:

- Membrane composition changes proton permeability and gradient retention.
- Saturated, long-chain fatty-acid vesicles performed differently from some unsaturated or branched-chain lipid vesicles.
- Vesicle formation and gradient retention favored different temperature ranges in the tested systems.
- The experiment used an existing ATP synthase. It did not show how that complex protein evolved or formed abiotically.
- The work demonstrates a possible functional intermediate between simple fatty-acid compartments and modern phospholipid bioenergetics, not a complete prebiotic cell.

The authors' proposed scenario places an ATP-synthase-containing protocellular stage before the fully developed membrane-lipid biosynthetic systems of free-living bacteria and archaea. This is a model interpretation, not an established historical sequence.

### 2.2 Geochemical setting is not guaranteed

Serpentinization can generate hydrogen-rich, alkaline fluids through water–rock reactions, and hydrothermal systems can create chemical and thermal gradients. However, the existence of a modern analogue does not prove that the same gradients, mineral composition, fluid chemistry, or longevity characterized every Hadean setting.

A 2026 reassessment of seafloor hydrothermal-vent origin scenarios challenges assumptions about the magnitude and persistence of proton gradients at relevant temperatures, ancient sulfur availability, and the kinetics of organic synthesis. This is an important counterweight: Seedrift must calculate gradients from local fluid chemistry and geological conditions rather than assign a generic “alkaline vent energy bonus.”

### 2.3 Spatial and temporal coupling

The 2025 minimal-protocell experiment found that the conditions favoring vesicle formation and those favoring proton-gradient maintenance were not identical. This points toward spatially heterogeneous environments: a compartment or precursor may form in one thermal zone, move or be transported into another, and exploit a different local gradient.

A realistic model therefore needs connected microenvironments, transport between them, and explicit residence times. It must not assume that synthesis, compartment formation, gradient retention, and energy use all occur optimally at one point.

## 3. Electrochemical potential and membrane physics

For an ion with charge number (z), the electrochemical potential difference across a membrane can be represented as:

[
Delta widetilde{mu}
= RTlnleft(\frac{a_2}{a_1}\right)+zF(\psi_2-\psi_1)
]

where (a) is ion activity, (R) the gas constant, (T) temperature, (F) Faraday's constant, and (psi) electrical potential. The exact sign depends on the chosen direction and state labels; implementations must document that convention.

For protons, the familiar proton-motive force combines chemical and electrical components. A pH difference alone is not the whole energy budget: membrane potential, ion activity, temperature, and transport direction matter.

A membrane model needs at least:

- Composition and molecular species.
- Permeability for each relevant ion and neutral solute.
- Membrane area, thickness, curvature, and integrity.
- Temperature-dependent phase state and fluidity.
- Charge separation and electrical capacitance where modeled.
- Vesicle volume, surface area, and osmotic balance.
- Leakage, rupture, fusion, growth, and division processes.

The fatty-acid-vesicle experiment shows why permeability cannot be a universal constant. Composition and temperature materially change whether a gradient persists.

## 4. ATP synthase, ion coupling, and evolutionary uncertainty

Modern ATP synthase is a rotary molecular machine. Ion movement through a membrane-embedded motor drives rotation, which is coupled to catalytic sites that synthesize ATP from ADP and inorganic phosphate. The enzyme can also run in reverse, consuming ATP to pump ions under suitable conditions.

The near-universal distribution of rotary ATP synthase supports an ancient origin before the last universal common ancestor (LUCA), but it does not reveal the exact order in which the enzyme, membranes, ion gradients, and other energy-conserving systems arose.

Two important cautions:

- The common ancestor of extant cells is not necessarily the first cell or first protocell. Its machinery may have evolved through a long pre-LUCA history.
- The ability of ATP synthase to operate in a simple fatty-acid membrane does not imply that a prebiotic system could spontaneously assemble the enzyme. Its molecular evolution and integration with translation remain major unresolved problems.

Sodium-coupled and proton-coupled bioenergetics also require attention. Comparative analyses have proposed that sodium-based coupling may be evolutionarily older than proton-based coupling, but the reconstruction remains a hypothesis and should not be hard-coded as settled history. Seedrift should allow multiple ion species and test the energetic and permeability constraints for each.

## 5. What came before modern ATP coupling?

Modern ATP is not a safe assumption for the earliest chemical systems. Proposed earlier energy-transfer mechanisms include activated phosphate compounds, pyrophosphate chemistry, thioesters, and direct coupling to redox reactions. These proposals differ in chemical plausibility, environmental requirements, and ability to support networks.

A useful design separation is:

- **Environmental disequilibrium:** energy stored in redox, pH, electrical, thermal, or concentration gradients.
- **Activated intermediates:** molecules whose formation or transfer can couple favorable and unfavorable chemistry.
- **Catalytic coupling:** reaction mechanisms that make the coupled pathway kinetically accessible.
- **Molecular currency:** reusable or regenerable intermediates that distribute energy among reactions.

The “GTP before ATP” proposal argues that GTP may have been especially important in early translation and that energy currencies could have been compartmentalized before LUCA. It is a hypothesis about evolutionary history, not a direct observation of prebiotic metabolism. Seedrift should permit multiple candidate currencies and record the evidence and uncertainty for each.

## 6. Competing models and unresolved transitions

| Model | What it explains | Major unresolved issue |
|---|---|---|
| Environmental-gradient-first | Natural disequilibria can supply free energy without a biological pump. | How primitive compartments retain and use the gradient reliably. |
| Activated-intermediate-first | Chemical intermediates can couple exergonic and endergonic reactions. | Plausible synthesis, regeneration, transfer selectivity, and network integration. |
| Metabolism-first | Reaction networks may organize carbon and energy flow before modern genes. | Sustained self-maintenance, heredity, and evolutionary accumulation. |
| Membrane/chemiosmosis-first | Compartments can exploit environmental ion gradients. | Origin of ion-translocating catalysts and coupling machinery. |
| Co-evolutionary | Metabolism, compartments, heredity, and catalysts reinforce one another. | A complete experimentally supported path linking all components. |

No single model currently provides a demonstrated continuous path from planetary geochemistry to an autonomous evolving cell.

## 7. Proposed Seedrift architecture

### 7.1 Environmental fields and reactor boundaries

Represent local temperature, pressure, pH, redox couples, ion activities, fluid composition, flow, light, and mineral surfaces as spatially varying fields. Each reactor or compartment samples its local boundary conditions; it does not receive a generic energy score.

### 7.2 Membrane and compartment state

Represent membrane composition, area, volume, permeability, integrity, charge, and transport fluxes. Allow fatty-acid, mixed amphiphile, and later phospholipid-like models as distinct hypotheses. Do not assume that every compartment is selectively permeable or stable.

### 7.3 Energy-coupling network

Each reaction records reactants, products, stoichiometry, standard-state assumptions, local activities, free-energy change, rate law, catalyst dependence, and uncertainty. Coupled reactions must share a physically defensible intermediate or mechanism; a positive energy balance cannot be created by bookkeeping alone.

### 7.4 Ledgers and invariants

Track elemental inventories, charge, ion inventories, chemical energy/free-energy changes, membrane area and volume, and heat exchange. For an isolated reaction network, stoichiometric transformations must conserve each element and charge. Open systems may exchange matter and energy only through declared boundary fluxes.

### 7.5 Multiscale numerical treatment

- Deterministic kinetic ODEs for high-copy reaction systems where a continuum approximation is justified.
- Stochastic reaction simulation for low-copy compartments and rare events.
- Conservative advection/diffusion and membrane-flux models for transport.
- Explicit membrane mechanics only where the scientific question requires it; otherwise use validated reduced models with error bounds.
- Adaptive timesteps for fast membrane/ion dynamics coupled to slower chemistry and geological change.

## 8. Verification, validation, and uncertainty requirements

A first implementation must pass:

1. Electrochemical-potential sign and unit tests against analytical cases.
2. Ion and charge conservation across membrane fluxes.
3. Proton-gradient decay tests against specified permeability and geometry.
4. Osmotic and volume-balance tests.
5. Temperature/composition-dependent permeability calibration against the exact experimental vesicle systems being modeled.
6. ATP-synthesis energy accounting, with explicit ion-to-ATP coupling assumptions.
7. Reverse ATPase-mode tests where applicable.
8. Coupled reaction-network tests proving that no energy or matter appears without a source.
9. Numerical timestep and solver refinement.
10. Uncertainty propagation for pH, temperature, permeability, membrane composition, and reaction rates.

Validation must distinguish reproducing a modern reconstituted ATP-synthase experiment from validating a prebiotic historical scenario. These are not equivalent claims.

## 9. Staged research and implementation order

1. Build a thermodynamic ledger for isolated redox and acid–base reactions.
2. Add ion activities, electrochemical potentials, and membrane leakage.
3. Reproduce a simplified fatty-acid-vesicle proton-gradient experiment.
4. Add ATP synthase as an explicitly supplied, modern catalytic component to reproduce the 2025 minimal-protocell result.
5. Replace imposed gradients with coupled geological fluid and mineral boundary conditions.
6. Compare proton, sodium, and other candidate ion-coupling models.
7. Explore candidate pre-ATP energy intermediates without assuming one historical winner.
8. Couple energy conservation to reaction networks, polymer chemistry, compartment growth/division, and heredity only after each subsystem has independent validation.

This order deliberately postpones “life emergence.” It first establishes whether the simulated chemistry can physically capture and transfer energy.

## 10. Research sources

1. Yu, F. et al. (2025). “Chemiosmotic ATP synthesis by minimal protocells.” *Cell Reports Physical Science* 6, 102461. https://doi.org/10.1016/j.xcrp.2025.102461  
   Full text: https://pmc.ncbi.nlm.nih.gov/articles/PMC11922820/
2. “ATP synthase: Evolution, energetics, and membrane interactions” (2020). *Journal of General Physiology*. https://pmc.ncbi.nlm.nih.gov/articles/PMC7594442/
3. “Evolutionary primacy of sodium bioenergetics” (2008). https://pmc.ncbi.nlm.nih.gov/articles/PMC2359735/
4. “GTP before ATP: The energy currency at the origin of genes.” https://pmc.ncbi.nlm.nih.gov/articles/PMC7616719/
5. “Early bioenergetic evolution” (2013). https://pmc.ncbi.nlm.nih.gov/articles/PMC3685469/
6. “Rethinking the origin of life at seafloor hydrothermal vents” (2026). https://pubmed.ncbi.nlm.nih.gov/42664031/
7. Moldogazieva, N. T. et al. (2026). “Redox chemistry of early Earth and the origin of life.” *Communications Chemistry* 9, 143. https://doi.org/10.1038/s42004-026-01969-w

## Conclusion

The origin of biological energy conservation is not solved by showing that a natural gradient exists, nor by demonstrating that a modern enzyme can exploit one. The key missing history is the emergence and integration of the machinery that captures gradients, couples them to chemistry, maintains compartments, and reproduces with heritable variation.

Seedrift should model the physical prerequisites and competing mechanisms independently, preserve the distinction between experimental demonstration and historical inference, and allow a planet's chemical systems to fail, persist, or evolve without a guaranteed transition to life.
