# Seedrift Planetary Electrochemistry, Prebiotic Chemistry and Bioenergetics Research — 2026-12-01

**Scope:** Mineral redox chemistry, hydrothermal circulation, serpentinization, electrochemical gradients, carbon/nitrogen/phosphorus availability, mineral catalysis, prebiotic reaction networks, compartment formation, and the thermodynamic transition from geochemical disequilibrium to biological energy conservation.

**Status:** Research and architecture proposal only. The origin of life is unresolved. The mechanisms discussed are active hypotheses and experimentally investigated pathways, not a demonstrated complete abiogenesis sequence. This document does not claim Seedrift currently implements a geochemical reaction network or protocell simulation.

## 1. Core framing: life exploits disequilibrium

A habitable environment is not defined only by temperature and liquid water. Chemical energy requires reactants held away from equilibrium. A reduced fluid mixing with an oxidized fluid can release Gibbs free energy; gradients in pH, redox potential, temperature, and concentration can sustain reactions when transport continually replenishes reactants.

For a reaction at fixed temperature and pressure:
\[
\Delta_r G = \Delta_r G^\circ + RT\ln Q
\]
where Q is the reaction quotient. A negative reaction Gibbs energy indicates thermodynamic favorability in the specified direction, but does not guarantee a useful rate. Catalysts lower activation barriers; they do not change the equilibrium constant or make an energetically unfavorable net reaction favorable.

The important simulation distinction is therefore:
- **thermodynamics:** which transformations can release or require free energy;
- **kinetics:** how quickly they occur;
- **transport:** whether reactants/products reach or leave the reaction site;
- **catalysis:** which pathways are accelerated;
- **compartmentalization:** whether intermediates are retained and coupled into networks.

## 2. Serpentinization as a geochemical energy source

Serpentinization occurs when water reacts with ultramafic rocks, particularly Fe(II)-bearing olivine and pyroxene. Hydration and oxidation of ferrous iron can produce magnetite and molecular hydrogen. Hydrogen is a reductant that can participate in abiotic CO2 reduction when catalysts and suitable conditions exist.

Potential products discussed in the literature include H2, methane, formate, acetate, and other reduced carbon compounds. Product distributions are highly dependent on temperature, pressure, mineral assemblage, fluid composition, reaction progress, and catalytic surfaces. Serpentinization can also generate highly alkaline fluids, but high pH and low dissolved inorganic carbon can constrain biological productivity in modern serpentinite ecosystems.

Do not implement a single fixed “serpentinization makes fuel” rule. Model the rock-water reaction as a mineral- and condition-dependent process with finite reactant inventories, heat/volume changes, permeability feedback, and a bounded gas/solute source term.

## 3. Redox couples and electron transfer

Redox reactions transfer electrons from a donor to an acceptor. Relevant planetary couples may include H2/H+, Fe(II)/Fe(III), sulfide/sulfate, methane/CO2, and reduced/oxidized nitrogen species. The actual available couples depend on planetary composition and redox history.

For an electrochemical couple, the Nernst relation expresses potential as a function of activities:
\[
E = E^\circ - \frac{RT}{nF}\ln Q
\]
where n is electron number and F is Faraday's constant. Activities, not raw concentrations, are the rigorous thermodynamic quantities; concentration approximations can fail in high-salinity or high-ionic-strength fluids.

A reduced simulation can track oxidation-state inventories and use approximate activity coefficients by salinity class. It should not treat Eh as a universal scalar property independent of the redox couples present. A measured or modeled Eh is an operational potential that depends on electrode equilibration and mixed couples.

## 4. Hydrothermal systems are spatial reactors

A hydrothermal system couples:
- heat input from magma, intrusive bodies, or crustal cooling;
- fluid circulation through fractures and porous rock;
- water-rock reaction and mineral alteration;
- gas/solute transport;
- precipitation and dissolution that change permeability;
- mixing with ambient water or atmosphere.

The strongest chemical gradients may exist at interfaces rather than in the vent endmember itself. A hot fluid can be chemically rich but too hot for fragile organics; cooler mixing zones can provide lower temperatures while retaining redox and pH disequilibrium.

Represent a vent as connected cells or porous compartments with local temperature, pH, pressure, salinity, mineral surface area, porosity, permeability, and fluid flux. Mixing cells should conserve mass and enthalpy to the accuracy of the chosen approximation.

## 5. Electrochemical gradients and proton motive force

A proton electrochemical potential gradient contains both chemical and electrical terms. For proton transfer across a membrane:
\[
\Delta \widetilde{\mu}_{H^+}=RT\ln\left(\frac{a_{in}}{a_{out}}\right)+F\Delta\psi
\]
The chemical term depends on proton activity ratio; the electrical term depends on membrane potential. The sign depends on the chosen direction and inside/outside convention.

Biological chemiosmosis couples ion movement down an electrochemical gradient to work, including ATP synthesis. Alkaline hydrothermal origin hypotheses propose that natural pH gradients across mineral compartments could have provided an environmental analogue or precursor. This is an influential hypothesis, not proof that mineral pores directly performed modern membrane-like chemiosmosis.

A critical physical constraint: a mineral may conduct electrons while impeding ion transport. Recent work comparing vent mineral barriers with biological proton-motive pathways identifies ionic conductivity as a possible bottleneck for proposed mineral-mediated CO2 reduction. Do not infer a sustained proton-motive force merely from a pH difference; the system needs charge compensation, selective permeability, geometry, and a mechanism to prevent rapid gradient dissipation.

## 6. Mineral surfaces, catalysts and reaction selectivity

Iron-nickel sulfides, iron oxides, clays, silica, and other minerals can adsorb molecules, concentrate dilute reactants, alter local charge distributions, and catalyze selected transformations. Mineral surfaces can also inhibit reactions, bind products too strongly, or promote degradation. Surface behavior depends on pH, ionic strength, redox state, temperature, crystal faces, defects, and competing adsorbates.

A reaction network should represent mineral surface sites as finite-capacity resources:
- adsorption/desorption equilibrium or kinetic rates;
- site occupancy and competition;
- catalytic turnover;
- poisoning/passivation;
- mineral dissolution/precipitation;
- surface area change as grains grow or fracture.

Avoid treating “metal sulfide catalyst” as a universal catalyst tag. Catalysis is pathway-specific and depends on surface structure and conditions.

## 7. Carbon fixation and prebiotic molecular progression

Hydrogen can provide reducing equivalents for CO2 reduction, but the path from simple C1 products to complex biomolecules is unresolved. Formate, carbon monoxide, methane, and acetate are discussed in different hydrothermal and prebiotic contexts. The acetyl-CoA pathway in extant anaerobic microbes is an important biochemical analogue, but a modern enzymatic pathway cannot simply be assumed to occur abiotically.

Track molecular classes and plausible transformations rather than claiming a complete origin-of-life pathway:
- inorganic carbon pool (CO2 / bicarbonate / carbonate);
- simple reduced C1 compounds;
- C2 products such as acetate;
- selected carbonyl/organic intermediates;
- more complex organics only where a supported reaction pathway is specified.

Each transformation needs reactants, products, stoichiometry, thermodynamic feasibility, kinetic law, catalyst requirements, and environmental window. Keep abiotic synthesis separate from biological metabolism.

## 8. Nitrogen, phosphorus and transition-metal availability

Prebiotic chemistry is constrained by nutrient accessibility, not just total elemental abundance. Nitrogen may occur as N2, ammonium, nitrate/nitrite, or reduced nitrogen compounds; conversion among them requires specific energy sources and catalysts. Phosphorus is often locked in poorly soluble minerals, while reduced phosphorus species may be generated in specialized geochemical settings. Transition metals can be mobilized by water-rock interaction and may serve as catalytic centers.

A planetary nutrient model should distinguish:
- bulk elemental inventory;
- mineral-bound reservoir;
- dissolved bioavailable pool;
- oxidation state/speciation;
- precipitation/adsorption losses;
- transport between geological compartments;
- biological uptake and recycling (only after organisms exist).

The availability of N, P, Fe, Ni, Co, Mo, and other metals is environment-dependent. Modern seawater concentrations are not reliable proxies for an anoxic early planet.

## 9. Compartments, concentration and wet-dry cycling

A major challenge for prebiotic chemistry is dilution: reactions that work in concentrated laboratory mixtures may be ineffective in a large ocean. Porous minerals, microporous silica, clays, evaporative basins, ice interfaces, and wet-dry cycles can concentrate molecules or retain products.

Compartments can create local chemical environments that differ from the bulk fluid. However, retention is a tradeoff: strong adsorption can concentrate reactants but also prevent products from participating in subsequent reactions. Pore connectivity and fluid flow determine whether a compartment is replenished or flushed.

For Seedrift, use a network of porous compartments with finite volume, exchange conductance, adsorption capacity, and local reaction rates. Add wet-dry concentration only in environments where evaporation and water activity cycles are physically plausible.

## 10. From geochemical energy to biological energy systems

Modern cells conserve energy using coupled redox reactions, ion gradients, membrane proteins, and ATP or analogous carriers. The evolutionary transition from geochemical gradients to controlled biological energy conservation is unresolved. A plausible conceptual sequence includes:
1. geochemical disequilibrium supplies favorable redox reactions;
2. mineral pores retain reactants and establish local gradients;
3. catalytic surfaces support selected reactions;
4. organic compartments emerge and retain reaction networks;
5. membranes develop controlled ion permeability;
6. primitive ion transport and energy-coupling mechanisms evolve;
7. energy conservation becomes increasingly independent of a particular geological gradient.

This is a hypothesis space, not a proven linear sequence. Competing scenarios include multiple environments and pathways, including hydrothermal systems, hot springs, volcanic settings, and surface-water/mineral interfaces.

## 11. Thermodynamic efficiency and energy budgets

A chemical energy source is not equivalent to usable biological energy. The available free energy must exceed maintenance and synthesis costs, and the organism must possess a mechanism to couple the reaction to useful work.

For a metabolic reaction:
\[
P_{available} = J\,(-\Delta_r G)
\]
where J is reaction extent per unit time (with consistent units). Actual conserved power is lower due to coupling inefficiency, transport costs, maintenance, and heat dissipation.

For environmental gradients, estimate flux from the product of reactant delivery and free-energy yield, then cap biological energy capture by the organism's coupling capacity. Do not let a large theoretical ΔG produce unlimited biomass if transport is slow or nutrients are absent.

## 12. Feedbacks: chemistry changes geology and geology changes chemistry

Hydrothermal chemistry is dynamically coupled:
- mineral precipitation can clog pores and reduce permeability;
- dissolution can enlarge pathways and increase fluid flow;
- serpentinization can change rock volume and stress;
- gas generation can change pressure and fracture likelihood;
- temperature changes reaction rates and equilibrium;
- fluid mixing changes pH, redox state, and mineral saturation;
- biological films can alter local pH, redox, and permeability.

These feedbacks can create episodic vent activity, shifting chemical niches, and spatially heterogeneous energy supply. They should be integrated with the existing THMC and fracture research as a shared causal system, not duplicated as disconnected effects.

## 13. Seedrift architecture proposal

Separate the responsibilities:
- **GeochemicalReservoirs:** mineral and dissolved elemental inventories with oxidation-state/speciation.
- **WaterRockReaction:** temperature/pressure/pH-dependent alteration and serpentinization.
- **HydrothermalFlow:** porous/fractured fluid transport and mixing.
- **RedoxNetwork:** electron donor/acceptor couples and reaction free-energy estimates.
- **MineralSurfaceChemistry:** adsorption, catalysis, passivation, dissolution and precipitation.
- **NutrientMobilization:** nitrogen, phosphorus, and transition-metal availability.
- **PrebioticReactionNetwork:** explicitly authored abiotic reaction pathways and product ledgers.
- **CompartmentExchange:** pore-scale concentration and transport.
- **Bioenergetics:** organism-specific coupling, maintenance, and biomass conversion after life is present.

Use shared stoichiometric reaction definitions. A reaction definition should declare element and charge balance, phase, kinetic law, valid temperature/pH range, catalyst, free-energy approximation, and uncertainty.

## 14. Numerical and conservation requirements

- Enforce elemental mass balance for C, H, O, N, S, P, Fe, Ni and any additional modeled elements.
- Enforce charge balance in aqueous speciation and electrochemical transport.
- Keep electron donors and acceptors finite; redox reactions consume both in stoichiometric proportions.
- Use activities or clearly labeled approximations where ionic strength is high.
- Separate reaction equilibrium from reaction kinetics.
- Use temperature-dependent rates only within calibrated validity ranges.
- Limit reaction extent by available reactants and catalytic surface capacity.
- Couple precipitation/dissolution to mineral mass and porosity.
- Couple fluid transport to enthalpy and solute flux.
- Do not double-count energy released by the same redox reaction across multiple systems.
- Keep abiotic and biological pathways distinct.
- Use uncertainty intervals for poorly constrained prebiotic yields.

## 15. Recommended implementation tiers

**Tier 0 — planetary potential maps:** classify rock-water reactivity, heat source, fluid access, redox endmembers, and nutrient availability. No detailed chemistry.

**Tier 1 — reduced geochemical reservoirs:** model a small set of minerals and dissolved species with bounded water-rock fluxes, H2 generation proxy, pH/redox classes, and elemental conservation.

**Tier 2 — hydrothermal compartment network:** add porous cells, mixing, temperature and pH gradients, mineral surface capacity, precipitation/dissolution, and permeability feedback.

**Tier 3 — selected prebiotic chemistry:** add a small, evidence-grounded reaction network (for example CO2/H2 to selected C1/C2 products) with explicit stoichiometry, kinetics, and catalyst conditions. Do not claim abiogenesis.

**Tier 4 — bioenergetic ecology:** allow microbial analogues to harvest specified redox couples and gradients with finite coupling efficiency, maintenance costs, nutrient limitation, and waste products.

## 16. Validation scenarios

When implementation is explicitly approved:
- compare serpentinization rates across ultramafic/mafic/mineral-depleted substrates;
- verify H2 production is limited by available Fe(II), water, and reaction progress;
- test pH and redox gradients under mixing and diffusion;
- demonstrate gradient dissipation when source flow stops;
- test electron/ion transport bottlenecks across mineral barriers;
- compare mineral surface adsorption with finite site capacity and competition;
- verify catalytic pathways accelerate rates without changing equilibrium;
- test precipitation clogging and dissolution-enhanced permeability;
- verify C/N/P/metal inventory and charge conservation;
- test nutrient-limited and energy-limited biological growth separately;
- compare energy capture against reaction flux and maintenance demand;
- test distinct hydrothermal, volcanic-lake, and surface-water environments without assuming one universal origin scenario.

## 17. Source notes and scientific caveats

- Moldogazieva et al. (2026), *Redox chemistry of early Earth and the origin of life*, Communications Chemistry — current review of early-Earth redox environments, hydrothermal systems, and competing origin-of-life scenarios.
- (2023) *Serpentinization as the source of energy, electrons, organics, catalysts, nutrients and pH gradients for the origin of LUCA and life* — review of serpentinization, H2, reduced carbon, catalysts, and nutrients.
- (2026) *Transport dynamics across prebiotic hydrothermal mineral barriers: comparison with contemporary proton motive pathways* — reports that ionic conductivity may constrain proposed mineral-mediated electron/ion coupling.
- (2026) *Approaching life in a test tube with prebiotic chemistry* — discusses hydrothermal gradients, mineral catalysis, protometabolic networks, and unresolved transitions.
- (2026) *Planetary sources of bio-essential nutrients on a prebiotic world* — reviews nitrogen, phosphorus, and transition-metal mobilization in early planetary environments.
- Kato (2026), *Rethinking hydrothermal vents: a structural ecology perspective on the early emergence of metabolic roles* — emphasizes complementary functions across connected environments rather than a single ideal vent.
- (2025) *Evolution of Terrestrial Planetary Bodies and Implications for Habitability* — geological energy sources, serpentinization, and planetary habitability.
- Herschy et al. (2014), *An Origin-of-Life Reactor to Simulate Alkaline Hydrothermal Vents* — experimental reactor concept for hydrothermal-gradient hypotheses.
- Russell et al. (2008), *On the origin of biochemistry at an alkaline hydrothermal vent* — foundational model for mineral compartments and geochemical disequilibrium.

Origin-of-life scenarios remain contested. Laboratory demonstration of an individual reaction does not establish that the full reaction network operated on an early planet, nor that it produced life. Modern hydrothermal systems are altered by existing biology and modern ocean chemistry; they are imperfect analogues for ancient environments.

## 18. Integration with prior Seedrift research

This topic connects directly to prior research on:
- coupled THMC and fluid/heat transport;
- fracture permeability, induced seismicity, and fluid-driven alteration;
- mantle heat budgets and volcanic systems;
- atmospheric redox and space-weather chemistry;
- radiolysis and radiation-driven surface chemistry;
- ecology, nutrient cycles, and metabolic energy budgets.

The correct future architecture is a coupled but modular geochemical system with explicit inventories and transport contracts. It should not be folded into the current simplified atmosphere or regional ecology simulation as unbounded per-frame chemistry.
