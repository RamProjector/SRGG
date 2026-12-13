# Seedrift Research: Planetary Chemical Thermodynamics, Extreme-Pressure Fluids, Exotic Solvents and Reaction-Network Physics

**Date:** 2026-12-02  
**Research type:** Scientific and architecture research; no runtime implementation  
**Project:** Seedrift / SRGG  
**Branch target:** feature/biome-ground-cover-instancing

## Executive synthesis

Planetary chemistry cannot be represented reliably as a list of gas percentages, mineral labels, or equilibrium reaction outputs. A physically meaningful chemical state depends on temperature, pressure, density, phase, composition, solvent identity, non-ideal interactions, chemical potentials, reaction progress, and the history by which the system reached its current state. The same elemental inventory can produce radically different speciation and phase behavior as a planet moves from a cold surface brine to a hydrothermal fracture, a supercritical water reservoir, a magma ocean, or a hydrogen-rich sub-Neptune interior.

This study recommends a **thermodynamic state and reaction-network layer** that is independent of any one solvent. It should provide shared definitions for state variables, standard states, activities, fugacities, chemical potentials, phase stability, reaction affinity, and uncertainty. Solvent-specific models should then supply the relevant constitutive relationships: aqueous electrolyte models, non-aqueous activity models, fluid equations of state, and high-pressure molecular or tabulated reference models. The layer must never silently apply aqueous pH, dilute-solution activity coefficients, or room-temperature dielectric assumptions to ammonia, hydrocarbons, concentrated acids, supercritical fluids, or dense mantle fluids.

The most consequential architectural findings are:

1. **Chemical potential, not raw concentration, governs equilibrium and reaction direction.** Concentrations and mole fractions are state descriptors; activity and fugacity connect composition to thermodynamic driving force.
2. **The solvent is an active thermodynamic participant.** Density, dielectric response, polarity, autoprotolysis, viscosity, and solvation capacity change with pressure, temperature, and composition. Near and above critical conditions, solvent properties can vary continuously and strongly.
3. **High-pressure water is not ordinary water.** First-principles work estimates dielectric behavior to 30 GPa and 3000 K, and 2024 work finds mantle water may remain effective at ion solvation and mineral dissolution under some high-pressure conditions. Different electrostatic models can diverge substantially for charged species at elevated temperatures.
4. **Non-aqueous planetary liquids require phase and solvent models before habitability claims.** A 2024 solvent review recommends assessing occurrence, solvation, solute stability, and chemical functionality; it identifies liquid CO2 as a planetary solvent worth further study, not as an established living medium.
5. **Titan is a real cryogenic multicomponent-fluid problem.** Methane, ethane, and nitrogen mixtures can exhibit liquid-vapor-solid coexistence and composition-dependent freezing. A binary methane-ethane phase diagram is insufficient where nitrogen dissolution and ice phases matter.
6. **Mars brines are phase-history problems.** Eutectic depression, water activity, deliquescence, supercooling, vitrification, and crystallization kinetics all matter; transient metastable liquid does not imply a stable habitable environment.
7. **Reaction networks need thermodynamic consistency.** Arbitrary forward and reverse rate constants can create energy, mass, or equilibrium errors. Reaction stoichiometry, standard chemical potentials, detailed balance where applicable, charge balance, positivity, and element conservation must be enforced.
8. **Thermodynamic databases have domains of validity.** Extrapolation beyond calibrated temperature, pressure, salinity, solvent composition, and species coverage must be visible and uncertainty-bearing.
9. **Planetary chemistry is coupled to mechanics and transport.** Phase change, precipitation, dissolution, and solvent properties change density, viscosity, porosity, permeability, buoyancy, heat transport, and fluid pathways.
10. **Seedrift currently has simplified regional atmospheric gas transport and reactions, not a general thermodynamic chemistry engine.** All services and contracts below are proposals, not claims about existing runtime functionality.

The target is not a universal first-principles simulator running every molecule in real time. It is a layered, deterministic architecture: validated lookup and reduced models for ordinary simulation; selected nonlinear equilibrium and kinetic solvers for regional events; and high-fidelity molecular dynamics, quantum chemistry, and specialized equations of state in offline research or precomputed data products.

## 1. Scope, terminology and evidence discipline

The study covers thermodynamic foundations, fluid and solvent equations of state, aqueous and non-aqueous speciation, concentrated electrolytes, high-pressure and supercritical water, ammonia-water mixtures, hydrocarbon liquids, sulfuric-acid droplets, liquid and supercritical CO2, hydrogen-rich fluids, magma-ocean interfaces, phase equilibria, chemical reaction networks, numerical solvers, observations, uncertainty, and planetary applications.

It does not claim that alternative-solvent life exists. Chemical solvent suitability and biological plausibility are separate questions. It does not treat all fluids as Newtonian, all mixtures as ideal, all reactions as instantaneous, or all phase diagrams as transferable between planetary bodies.

Use four evidence classes throughout:
- **Measured:** direct laboratory, mission, or field observations under stated conditions.
- **Model-supported:** numerical or theoretical results with explicit model and validation domain.
- **Extrapolated:** predictions outside a well-constrained experimental region.
- **Hypothetical:** proposed mechanisms or biological possibilities without confirming evidence.

A state record must carry its evidence class and provenance. An unmeasured property must not be silently assigned a precise value.

## 2. Thermodynamic state variables and potentials

A chemical material parcel requires a state representation that can distinguish:
- Temperature, pressure, volume or density.
- Total mass and component mole inventories.
- Phase identity and phase fractions.
- Solvent identity and solvent composition.
- Ionic strength where meaningful, charge inventory, and electroneutrality constraints.
- Elemental totals and oxidation-state bookkeeping.
- Surface area and interface state for heterogeneous reactions.
- Chemical potential or an equivalent thermodynamic representation.
- Uncertainty and model-domain flags.

For a closed system at fixed temperature and volume, Helmholtz free energy is the natural potential; at fixed temperature and pressure, Gibbs free energy is the natural potential. Chemical potential is the partial molar derivative of an appropriate thermodynamic potential with respect to component amount. It is the common currency connecting equilibrium, phase partitioning, and reaction affinity.

For component i, a practical representation is:

    mu_i = mu_i_standard(T,P,phase,solvent) + R*T*ln(a_i)

where a_i is dimensionless activity relative to a declared standard state. For a gas species, fugacity can be written as:

    f_i = phi_i * y_i * P

where phi_i is the fugacity coefficient, y_i is gas-phase mole fraction, and P is total pressure. Fugacity is not interchangeable with partial pressure except where the chosen equation of state justifies the approximation.

For reaction r with stoichiometric coefficients nu_ir, define reaction Gibbs energy:

    Delta_r G = sum_i(nu_ir * mu_i)

and reaction affinity A_r = -Delta_r G. A positive affinity under this sign convention indicates a thermodynamic drive in the forward direction. The rate law determines how quickly the system approaches or departs from equilibrium; thermodynamics alone does not specify the rate.

The implementation must declare:
- Standard state for each species and phase.
- Reference temperature and pressure.
- Activity convention and standard concentration or molality.
- Gas fugacity convention.
- Whether species are components, independent species, or derived complexes.
- Whether water is solvent, solute, or one component in a mixed solvent.
- Whether pressure work, elastic work, surface energy, and gravitational potential are included.

Never combine thermodynamic values from incompatible standard states without an explicit conversion.

## 3. Ideal and non-ideal mixtures

Ideal models are useful baselines, not universal planetary assumptions. For ideal gas mixtures, partial pressure can approximate fugacity. For ideal liquid mixtures, activity may approximate mole fraction. Concentrated brines, ion-pairing systems, dense fluids, supercritical fluids, and chemically associating mixtures often depart substantially from these approximations.

Represent non-ideality through activity coefficients or an equation of state appropriate to the mixture:
- Debye-Huckel limiting law only at sufficiently low ionic strength.
- Extended Debye-Huckel or Davies-type approximations only within their documented range.
- Specific-ion interaction theory for suitable electrolyte domains.
- Pitzer models for concentrated electrolyte solutions when parameter coverage exists.
- HKF-family equations for standard partial molal properties of aqueous species over their supported ranges.
- Excess Gibbs-energy models such as NRTL, UNIQUAC, or UNIFAC for suitable molecular mixtures and calibrated data.
- Cubic equations of state and more advanced multiparameter formulations for gas, liquid, and supercritical mixtures.
- Molecular simulation and ab initio methods for regimes with inadequate empirical coverage.

Do not use a single activity model for all planetary fluids. Model selection is conditional on composition, ionic strength, temperature, pressure, solvent, and available parameterization. If no supported model exists, return a bounded unknown or a clearly marked approximate state rather than inventing coefficients.

## 4. Equations of state and fluid properties

An equation of state links pressure, temperature, density, and composition. It also supports derivatives needed for heat capacity, compressibility, thermal expansion, sound speed, and phase stability. A fluid profile must not be generated from an arbitrary ideal-gas scale height when the material is dense, strongly non-ideal, or near a critical region.

Required property families:
- Density and molar volume.
- Compressibility factor and fugacity coefficients.
- Heat capacity at constant pressure and volume.
- Enthalpy and entropy.
- Thermal expansion and isothermal compressibility.
- Viscosity and thermal conductivity.
- Dielectric constant and, where needed, frequency-dependent dielectric response.
- Surface tension and interfacial properties.
- Diffusion coefficients and mutual diffusivities.
- Sound speed and acoustic impedance.
- Solubility and partition coefficients.

Candidate equation-of-state families include multiparameter Helmholtz-energy formulations for water and selected pure fluids; cubic equations for broad engineering estimates; corresponding-states approaches for limited screening; electrolyte equations of state for dense ionic fluids; and molecular simulation tables for extreme conditions. Each data product must include its calibration domain and uncertainty.

The critical point is not a binary switch at which all properties become constant. Near-critical fluids can show large compressibility, density fluctuations, and rapid property changes. Above the critical point there is no ordinary liquid-gas phase boundary, but density and solvent character can still vary substantially. A supercritical flag alone is not a sufficient property model.

## 5. Water: ordinary, compressed, hot, supercritical and dissociated regimes

Water spans a large range of planetary states: surface liquid, ice, brine, hydrothermal fluid, supercritical reservoir, deep mantle fluid, high-pressure ice boundary, and hot magma-ocean mixture. Its solvent properties depend on density and temperature as well as pressure.

Key variables include:
- Water density and dielectric constant.
- Autoprotolysis equilibrium and ionic product.
- Viscosity and diffusivity.
- Hydrogen bonding and molecular association.
- Solute activity coefficients and ion pairing.
- Solubility of gases and minerals.
- Phase transitions among ice polymorphs, liquid, vapor, and supercritical fluid.

The familiar neutral pH value of 7 is specific to a particular temperature and pressure convention; it is not a universal neutral point. The water ionization constant changes with temperature and density. In hot compressed water, acid-base equilibria and ion solvation differ from ambient conditions. In low-density supercritical water, the dielectric constant can fall sharply, reducing stabilization of separated ions. Dense supercritical water can behave differently from low-density supercritical water; do not assign one universal ionic-solvent behavior.

A 2024 mantle-fluid study used first-principles molecular dynamics to estimate water dielectric properties to 30 GPa and 3000 K. It reported that temperature tends to lower dielectric response while pressure can offset that effect, and it examined mineral dissolution and metal complexing under mantle conditions. This is a model-supported result, not a complete experimental calibration for every planetary composition. A separate analysis of HKF calculations found significant divergence among electrostatic models for charged aqueous species at elevated temperatures, especially above roughly 500 °C, highlighting a major uncertainty source.

## 6. Aqueous speciation and complexation

Aqueous speciation is the distribution of an element among free ions, neutral complexes, hydrolysis products, redox states, and mineral or gas phases. Total dissolved concentration is not the same as free-ion activity.

Species families relevant to planetary systems include:
- H+, OH-, water, and protonated or hydroxylated complexes.
- Na, K, Mg, Ca, Fe(II/III), Mn, Al, Si, and their hydrolysis/complexation species.
- Chloride, fluoride, sulfate, sulfide, carbonate, bicarbonate, phosphate, nitrate, nitrite, ammonia/ammonium, and oxychlorine species.
- Dissolved H2, CO2, CH4, CO, N2, O2, H2S, SO2, noble gases, and volatile organic species.
- Metal-chloride, metal-sulfide, carbonate, hydroxide, and organic-ligand complexes.

A speciation solver should solve mass-action equations subject to elemental totals, charge balance, and phase constraints. It must not independently assign concentrations to every complex. The unknown vector should be chosen to avoid redundant constraints and numerical ill-conditioning.

For reaction j:

    K_j(T,P) = product(a_i ^ nu_ij)

The equilibrium constant must be derived from standard Gibbs energies under a consistent standard state. Activity coefficients and solvent properties then connect analytical totals to free species.

Do not equate pH with a direct universal measure of proton concentration in every solvent. For concentrated aqueous brines, operational pH measurement can differ from idealized activity calculations. For non-aqueous solvents, proton activity scales and reference electrodes require solvent-specific definitions.

## 7. Concentrated electrolytes, salinity and water activity

Ionic strength is a useful aqueous descriptor but cannot by itself capture all non-ideal effects in concentrated brines. Ion pairing, hydration, specific ion interactions, and salt precipitation can dominate.

Water activity is a central state variable for freezing, evaporation, hydration, biological water availability, and chemical potential of water. It must be computed from an appropriate solvent activity model, not inferred from salt mass fraction using a universal shortcut.

Mars-relevant brines require:
- Salt composition, including chlorides, perchlorates, chlorates, sulfates, and mixed salts.
- Deliquescence and efflorescence thresholds.
- Eutectic and liquidus surfaces for multicomponent mixtures.
- Water activity and vapor pressure.
- Ice, hydrate, and salt phase transitions.
- Metastability, supercooling, crystallization and glass-transition kinetics.
- Pore geometry and thermal/humidity cycles.

A recent 2026 study of MgCl2-Mg(ClO4)2-H2O reports distinct equilibrium and metastable regimes, including supercooling and freeze-concentrated residual liquid. These laboratory thresholds are informative but cannot be directly treated as universal surface persistence times on Mars. Atmospheric boundary conditions, regolith thermal inertia, salt distribution, pore size, and local water supply must be modeled.

The 2021 global Mars brine analysis found that surface stability is strongly constrained by water activity and evaporation, and that low-water-activity salts are among the few plausible candidates for transient surface liquids. The 2024 oxychlorine review summarizes laboratory and mission evidence but also emphasizes composition- and humidity-dependent phase behavior. Brine detection, if achieved, would not alone establish habitability.

## 8. Acid-base chemistry beyond dilute aqueous pH

Acid-base chemistry should be represented by proton transfer, Lewis acid-base interactions, solvent autoprotolysis, and reaction free energy. The pH scale is a useful operational aqueous convention, not a universal property of a planetary fluid.

Solvent-specific considerations:
- Liquid ammonia supports its own solvent-system acid-base equilibria and ammonium/amide chemistry.
- Sulfuric acid droplets have extremely low water activity at relevant Venus cloud conditions; ordinary aqueous pH intuition is inappropriate.
- Supercritical water has strongly state-dependent dielectric and ionization properties.
- Hydrocarbon liquids are weakly polar and poorly stabilize many ionic species; chemistry may be dominated by neutral molecules, surfaces, or trace polar components.
- Liquid CO2 can dissolve selected nonpolar and moderately polar compounds depending on pressure, temperature, and co-solvent composition.
- Hydrogen-rich high-pressure fluids can participate in redox chemistry and react with silicate rather than behaving as inert gas.

For each solvent, define the autoprotolysis reaction, solvent-specific conjugate acid/base pair, standard state, and measurement convention. Do not compare acidity values from different solvent scales without a thermodynamic conversion.

## 9. Alternative planetary solvents: evaluation framework

Candidate solvents must be evaluated independently across:
1. Planetary occurrence and persistence.
2. Solvation capacity for plausible reactants and products.
3. Solute and polymer stability.
4. Chemical functionality and reaction pathways.
5. Phase behavior and transport.
6. Energy sources and disequilibria.
7. Environmental persistence and replenishment.
8. Observability and discriminating measurements.

### 9.1 Ammonia and ammonia-water

Ammonia has a lower freezing point than water and can dissolve many molecular compounds. Water-ammonia mixtures exhibit composition-dependent freezing, hydrate formation, and phase behavior relevant to icy bodies. Ammonia can alter ocean density, freezing, and internal differentiation. However, solvent properties, acid-base scales, and membrane stability differ from water. Treat ammonia-water oceans as a distinct thermodynamic system, not as water with an additive freezing-point correction.

### 9.2 Methane, ethane and nitrogen

Titan surface liquids are cryogenic hydrocarbon mixtures. Methane and ethane are dominant lake constituents, with nitrogen dissolved under relevant conditions. Their phase behavior includes liquid-vapor equilibrium, solid-liquid transitions, eutectics, and possible ice phases. A 2024 study used Raman spectroscopy, visual inspection, and a cryogenic equation of state to map ice appearance and nitrogen dissolution along a 1.5 bar cooling path over 80-95 K. This illustrates the importance of ternary rather than binary models.

Hydrocarbon solvents are nonpolar. They do not support ordinary aqueous ionic chemistry. Any proposed prebiotic or biological chemistry must identify plausible reactants, solvation, reaction rates, compartmentalization, and energy coupling under cryogenic kinetics. It must not assume Earth-like enzymes, membranes, or water chemistry.

### 9.3 Concentrated sulfuric acid

Venus cloud droplets are sulfuric-acid-rich, water-poor liquids. Water activity is a severe constraint. A widely cited planetary calculation found values at or below 0.004 for sulfuric acid droplets in Venus clouds, far below the known extremophile threshold used in that study. This does not exclude every conceivable chemistry, but it strongly constrains Earth-like aqueous biology. Model acid concentration, water activity, temperature, trace solutes, photochemistry, and cloud droplet cycling explicitly.

### 9.4 Liquid and supercritical carbon dioxide

CO2 may form liquid or supercritical planetary fluids under suitable pressure-temperature conditions. It can transport nonpolar compounds and participate in acid-base and mineral reactions when water or other polar co-solvents are present. A 2024 solvent framework identifies liquid CO2 as a planetary solvent deserving further investigation, while not establishing it as a living solvent. Model CO2 density, fugacity, phase behavior, solvation, water content, and mineral reactions separately.

### 9.5 Hydrogen-rich fluids and silicate mixtures

Hydrogen can act as a chemical reactant under high pressure and temperature. A 2026 first-principles study reports complete miscibility of silicate and hydrogen across a wide range of plausible sub-Neptune core-envelope interface conditions, with products including silane, SiO, and water species. This overturns the simplistic assumption that a hydrogen envelope and rocky interior are always chemically isolated. It is a major planetary evolution result, but should be encoded as a composition- and P-T-dependent model with uncertainty, not a universal claim for all planets.

### 9.6 Other proposed solvents

Nitrogen, hydrogen sulfide, hydrogen cyanide, methanol, hydrogen fluoride, and mixed solvents have been proposed in selected contexts. Their existence, abundance, solvent power, phase stability, and chemistry must be evaluated case by case. A theoretical solvent is not automatically a plausible planetary liquid, and a stable liquid is not automatically biologically useful.

## 10. Phase equilibria and multiphase systems

The phase state is a thermodynamic result of composition, pressure, temperature, and chemical potentials. A planetary fluid may coexist with gas, ice, salts, clathrates, hydrates, silicate melt, mineral solids, or immiscible liquid phases.

Required phase-equilibrium families:
- Vapor-liquid equilibrium and bubble/dew points.
- Liquid-liquid miscibility gaps and critical solution points.
- Solid-liquid equilibria, eutectics, peritectics and solid solutions.
- Gas hydrate and clathrate stability.
- Salt hydrate and ice polymorph equilibria.
- Supercritical transitions and near-critical density changes.
- Fluid-silicate melt miscibility and reactive mixing.
- Adsorption and surface complexation.
- Capillary and pore-scale phase behavior.

For a multicomponent system, phase stability requires comparing the total Gibbs free energy of candidate phase assemblages. The solver must permit phase appearance and disappearance without creating or destroying elements. Metastable states require kinetic barriers and history; equilibrium phase diagrams alone do not predict nucleation time.

Clathrates and hydrates should be represented by composition, cage occupancy or equivalent occupancy descriptors, pressure-temperature stability, guest fugacity, and formation/dissociation kinetics. They matter for icy moons, Titan, outer-planet satellites, and volatile storage.

## 11. Mineral-fluid and melt-fluid thermodynamics

Mineral dissolution and precipitation depend on saturation state, chemical potentials, surface properties, and reaction kinetics. A saturation index is useful only when activities and equilibrium constants are valid for the fluid conditions.

For mineral m:

    SI_m = log10(IAP_m / K_m)

where IAP is the ion activity product. Positive SI indicates supersaturation relative to the selected equilibrium model, not guaranteed immediate precipitation. Nucleation barriers, surface energy, inhibitors, fluid mixing, and available seed surfaces govern actual reaction progress.

Include:
- Mineral dissolution and precipitation.
- Surface complexation and adsorption.
- Ion exchange and redox-active mineral surfaces.
- Solid solutions and compositional zoning.
- Silicate melt-fluid partitioning.
- Volatile exsolution and dissolution.
- Metal complexation and transport.
- Reactive surface area evolution.
- Passivation, coatings, and pore clogging.
- Metastable phases and delayed crystallization.

Couple precipitation and dissolution to porosity, permeability, reactive surface area, density, and mechanical stress. Thermodynamic equilibrium does not specify a rate or guarantee local equilibrium in a moving fluid.

## 12. Chemical reaction networks and thermodynamic consistency

A reaction network is a directed graph of species, reactions, catalysts, and interfaces. Each reaction has stoichiometry, a thermodynamic equilibrium constant, forward/reverse kinetic laws, activation parameters, and provenance.

Network requirements:
- Exact elemental and charge balance.
- Consistent species phases and standard states.
- Equilibrium constants derived from a shared thermodynamic database.
- Forward and reverse rates compatible with equilibrium where microscopic reversibility applies.
- Nonnegative concentrations and finite rates.
- Explicit catalysts and surface sites.
- Distinct homogeneous, heterogeneous, photochemical, radiolytic, electrochemical, and biologically mediated reactions.
- Temperature, pressure, solvent, and ionic-strength dependence.
- Reaction mechanism and evidence class.
- Rate uncertainty and parameter covariance.

For a reversible reaction, the ratio of forward and reverse rate constants must be consistent with the equilibrium constant under the chosen kinetic convention. Detailed balance is a strong constraint for elementary reversible steps at equilibrium; coarse-grained mechanisms and driven systems may require more careful treatment. Do not force an inappropriate detailed-balance relation onto photochemical or externally driven cycles without accounting for energy input and non-equilibrium reservoirs.

Reaction rates must not drive a closed system uphill in free energy at equilibrium due to inconsistent constants. For non-equilibrium systems, entropy production and external energy fluxes must be accounted for. The network should expose reaction affinity and rate separately.

## 13. Numerical solution architecture

Thermodynamic and kinetic systems can be stiff, nonlinear, and poorly conditioned. Numerical methods must be selected based on problem class.

### 13.1 Equilibrium solver

Use constrained nonlinear optimization or robust mass-action solvers with:
- Elemental conservation constraints.
- Charge balance.
- Nonnegative species amounts.
- Phase stability checks.
- Consistent activity/fugacity calculations.
- Feasible initial guesses and continuation.
- Residual and conditioning diagnostics.
- Explicit failure and uncertainty states.

### 13.2 Kinetic solver

Use stiff ODE integration for fast and slow reactions operating together. Appropriate approaches include implicit BDF-family methods, Rosenbrock methods, or operator splitting when coupling contracts and error bounds are explicit. Do not use a fixed large timestep across fast acid-base equilibria, slow mineral dissolution, and long-timescale planetary evolution without a validated reduction.

### 13.3 Equilibrium-kinetic partitioning

Fast reactions may be treated as local equilibrium only when timescale separation is justified. Slow reactions remain kinetic. The partition must be configurable and documented; switching a reaction between kinetic and equilibrium modes must preserve mass and avoid discontinuities.

### 13.4 Conservation and positivity

Track each conserved element and charge across all phases. Use positivity-preserving transformations or constrained updates. Reject or repair numerical steps only through documented conservative procedures. Never clip negative concentrations silently, because that can create or destroy mass.

### 13.5 Determinism and reproducibility

Given the same initial state, parameters, solver version, and timestep schedule, runtime outputs should be reproducible. Avoid nondeterministic solver ordering and hidden global state. Store solver tolerances, mechanism version, thermodynamic database version, and any stochastic seed.

## 14. Thermodynamic databases, calibration and provenance

A thermodynamic database is a versioned scientific dependency, not a collection of interchangeable constants. Each record should include:
- Species identity, formula, charge, phase and solvent.
- Standard-state definition.
- Standard Gibbs energy, enthalpy, entropy, heat capacity and volume terms.
- Temperature and pressure range.
- Activity or fugacity parameters.
- Equation-of-state family and version.
- Source literature and data provenance.
- Experimental or theoretical basis.
- Parameter uncertainty and covariance.
- Validity flags and extrapolation policy.
- Species/reaction compatibility and known omissions.

Relevant model families include SUPCRT-style datasets, HKF equations, Pitzer electrolyte models, Thermoddem-derived datasets, and hybrid databases. A 2026 HyPiT publication combines Pitzer treatment with Thermoddem/HKF data and targets high salinity, elevated temperature and pressure systems. It demonstrates the value of hybrid approaches, while also illustrating that model coverage remains specific to the species and conditions parameterized.

Never silently mix standard Gibbs energies from different databases or conventions. Maintain explicit conversion tools and consistency reports. Unknown species should not be assigned a nearest-neighbor constant without marking the estimate.

## 15. Planetary applications

### 15.1 Earth-like terrestrial planets

Couple surface weathering, groundwater, hydrothermal circulation, magmatic volatiles, sedimentary pore waters, and deep fluids. The solvent model must span dilute groundwater through concentrated brines and hydrothermal fluids. Geochemical cycles should preserve mass and energy while tracking fluid provenance and reaction histories.

### 15.2 Mars

Represent shallow brines as local, transient, composition-specific states. Include perchlorate/chlorate/chloride/sulfate mixtures, water activity, deliquescence, ice contact, pore confinement, metastable supercooling, evaporation, sublimation, and thermal cycling. Distinguish thermodynamic possibility from duration and biological suitability.

### 15.3 Europa, Enceladus and other ocean worlds

Ocean chemistry may be strongly saline, alkaline or acidic depending on interior-rock reactions and volatile inventories. High-pressure ice phases may separate ocean water from silicate interiors. Ammonia and salts alter freezing and density. Hydrothermal reactions at the seafloor can produce chemical disequilibria, but ocean circulation, ice-shell transport and plume sampling determine what reaches an instrument. Preserve uncertainty in ocean depth, salinity, pH convention, redox state and water-rock ratio.

### 15.4 Titan

Model methane-ethane-nitrogen liquid mixtures, hydrocarbon precipitation, atmospheric exchange, evaporative concentration, lake mixing, solid hydrocarbons, and possible ice formation. Use cryogenic equations of state and measured phase diagrams. Do not translate aqueous pH, ionic strength, or water activity into a hydrocarbon liquid without a meaningful solvent-specific definition.

### 15.5 Venus

Represent sulfuric-acid cloud droplets as acid-rich multiphase aerosols with low water activity, temperature gradients, photochemical inputs, trace salts and gas exchange. Couple to atmospheric circulation and droplet size distributions. Habitability claims must respect the extreme water-activity constraint and distinguish acid chemistry from aqueous biology.

### 15.6 Io and magma-dominated worlds

Use silicate melts, sulfur-bearing gases, alkali species, volatile solubility and high-temperature phase equilibria. Include melt-gas partitioning and condensation on cooling. Aqueous models should not be invoked unless a water-bearing phase is physically present.

### 15.7 Sub-Neptunes and super-Earths

Use high-pressure, high-temperature equations of state and reactive silicate-hydrogen-water chemistry. Core-envelope interfaces may be chemically miscible. Model composition gradients, reaction products, thermal evolution and exchange with the atmosphere. Do not assume a sharp core-envelope compositional boundary where chemical equilibrium predicts mixing.

### 15.8 Giant planets and hydrogen-rich interiors

Hydrogen-helium mixtures, water, ammonia, methane and dissolved heavy elements require dense-fluid equations of state and potentially molecular simulation. At high pressure, molecular identity can change through dissociation, ionization and chemical association. A species inventory may need to transition from conventional molecules to composition descriptors or structural populations.

## 16. Coupling to other Seedrift science domains

The thermodynamic layer should integrate with, but not duplicate:
- Planetary mineral physics and petrology: mineral phases, melt compositions, solid solutions and equations of state.
- Reactive transport: advection, diffusion, dispersion, reaction fronts and porosity-permeability feedback.
- Geochemical reservoirs: element ledgers, deep volatile cycling and isotope systems.
- Atmospheric chemistry: gas-phase mechanisms, aerosol partitioning, cloud chemistry and photolysis.
- Radiation and radiolysis: energy deposition, radical production and radiation-driven reaction networks.
- Cryosphere: ice polymorphs, brines, clathrates and phase boundaries.
- Hydrology and ocean worlds: solvent circulation, density stratification, brine formation and ocean-rock exchange.
- Volcanology and geothermal systems: melt-fluid interaction, volatile exsolution, hydrothermal fluids and heat transfer.
- Biology: solvent availability, metabolic disequilibria and environmental constraints, without assuming life.
- Observation and data assimilation: spectral, conductivity, density, isotope and plume measurements with retrieval uncertainty.

A chemical equilibrium update is not a physical transport flux. Assimilation corrections are not reactions. Observed spectra are not direct species inventories. Maintain distinct physical state, predicted observation, measured observation, inferred composition and decision layers.

## 17. Observation operators and experimental constraints

Potential measurements include:
- Raman and infrared spectra for molecular vibrations and phase identification.
- UV-visible absorption for selected complexes and chromophores.
- Mass spectrometry for volatile and molecular composition.
- Gas chromatography for separable molecular species.
- Conductivity and dielectric measurements for ionic content and solvent response.
- Density, viscosity and acoustic measurements for fluid properties.
- Calorimetry and differential scanning calorimetry for phase transitions and thermal events.
- High-pressure optical cells, diamond-anvil experiments and synchrotron methods.
- Fluid inclusions and mineral paragenesis for geological archives.
- Isotopic ratios for source and process constraints.

Observation operators must include instrument response, detection limits, calibration, sampling bias, temperature-pressure correction, and uncertainty. A spectrum can be consistent with multiple species or mixtures. Preserve alternative interpretations and do not turn a weak spectral feature into a definitive chemical identification.

## 18. Inverse problems, identifiability and uncertainty

Many different combinations of temperature, pressure, salinity, solvent composition, reaction history and phase fraction can produce similar observations. Thermodynamic inversion is often non-unique.

Recommended practice:
- Use ensembles or posterior distributions rather than one best-fit state.
- Separate parameter uncertainty, model discrepancy and measurement error.
- Track correlated uncertainties in database parameters.
- Use sensitivity analysis to identify influential species and measurements.
- Report identifiability limits and competing phase assemblages.
- Preserve alternate solvent hypotheses where evidence does not discriminate.
- Do not overstate precision outside calibration domains.
- Record the provenance of every inferred state.

A model should be able to return “underdetermined” or “outside validated domain.” This is scientifically stronger than forcing a single answer.

## 19. Proposed Seedrift architecture

The following are **proposed logical services**, not existing runtime components.

### 19.1 Core services

1. ChemicalThermodynamicState — canonical state and standard-state metadata.
2. ThermodynamicDatabaseRegistry — versioned species and parameter datasets.
3. StandardStateConverter — consistent conversion across conventions.
4. FluidEquationOfStateService — density, fugacity and thermodynamic derivatives.
5. SolventPropertyService — dielectric, autoprotolysis, polarity and solvent response.
6. ActivityModelSelector — domain-aware activity coefficient selection.
7. AqueousSpeciationSolver — aqueous mass-action and charge-balance calculation.
8. NonAqueousSpeciationSolver — solvent-specific molecular and ionic equilibria.
9. GasFugacitySolver — non-ideal gas mixture fugacity.
10. ElectrolyteModelService — salinity and ion interaction models.
11. WaterActivityService — water chemical potential and vapor-equilibrium support.
12. AcidBaseScaleService — solvent-specific acid/base conventions.
13. RedoxPotentialService — electron chemical potential and redox buffers.
14. PhaseStabilityService — candidate phase assemblage stability.
15. MultiphaseEquilibriumSolver — gas/liquid/solid/ice/hydrate coexistence.
16. CryogenicMixtureService — methane/ethane/nitrogen and other cold mixtures.
17. SupercriticalFluidService — near-critical and supercritical property models.
18. MineralSolubilityService — saturation and mineral-fluid equilibrium.
19. MeltFluidPartitionService — volatile and element partitioning between melt and fluid.
20. ReactionNetworkRegistry — versioned reaction mechanisms.
21. ReactionThermodynamicAuditor — stoichiometry and equilibrium consistency.
22. KineticReactionIntegrator — stiff reaction network integration.
23. EquilibriumKineticPartitioner — justified local-equilibrium reduction.
24. NucleationMetastabilityService — barriers, induction and hysteresis models.
25. ClathrateHydrateService — guest occupancy and stability.
26. ThermodynamicUncertaintyService — parameter covariance and domain flags.
27. ThermodynamicObservationOperator — sensor forward models.
28. ChemicalInverseProblemService — constrained composition inference.
29. ProvenanceAndEvidenceRegistry — citations, evidence class and lineage.
30. ConservationLedgerService — element, charge, mass and energy accounting.
31. ThermodynamicCacheService — deterministic memoization of reusable state calculations.
32. ReducedChemistryCompiler — validated mechanism reduction for runtime.
33. DomainValidityMonitor — extrapolation and unsupported-state detection.
34. ChemicalEventBridge — explicit integration with atmosphere, hydrology, geology and biology.
35. ScientificReplayService — reproducible state and solver replay.
36. BenchmarkReferenceSuite — offline reference cases and regression fixtures.

### 19.2 Data contracts

**ThermodynamicState**
- state_id, timestamp, location or reservoir_id.
- temperature_K, pressure_Pa, density_kg_m3.
- composition_basis and component_moles or mass_fractions.
- phase_fractions and phase_id.
- solvent_id and solvent_fraction.
- activity_model_id, equation_of_state_id.
- standard_state_id and database_version.
- evidence_class, uncertainty_ref and validity_flags.

**SpeciesRecord**
- species_id, formula, charge, phase, solvent_domain.
- elemental_stoichiometry and molecular_weight.
- standard_state and reference_conditions.
- thermodynamic_parameters and covariance.
- supported_temperature_pressure_domain.
- data_source, version, quality and omissions.

**ReactionRecord**
- reaction_id and balanced_stoichiometry.
- reactant/product phase and solvent.
- equilibrium_constant_model.
- forward_rate_model and reverse_rate_model.
- activation parameters, catalysts and surface sites.
- reaction class, evidence class and domain.
- mechanism version and uncertainty.

**PhaseRecord**
- phase_id, composition range and structural family.
- Gibbs-energy model and equation of state.
- stability domain, transition boundaries and hysteresis.
- density, enthalpy, entropy and mechanical properties.
- nucleation or transformation kinetics where known.

**ThermodynamicResult**
- state input reference and solver version.
- computed species activities and fugacities.
- chemical potentials, reaction affinities and phase fractions.
- conservation residuals and solver convergence.
- domain warnings, extrapolation flags and uncertainty.
- provenance and reproducibility metadata.

**ObservationRecord**
- instrument and calibration version.
- raw or processed measurement, units and detection limit.
- sampling location, time, temperature and pressure.
- observation operator and uncertainty.
- alternate interpretations and inferred-state references.

## 20. Conservation, numerical and scientific safeguards

The following safeguards are mandatory design requirements for any future implementation:

1. Preserve every elemental inventory across reaction and phase changes.
2. Preserve total charge and enforce electroneutrality where the model requires it.
3. Track electrons explicitly in redox bookkeeping.
4. Track mass and energy across fluid, solid, gas and melt phases.
5. Never mix incompatible standard states without conversion.
6. Never assume ideality outside a declared validity domain.
7. Never apply aqueous pH to a non-aqueous solvent.
8. Never treat water activity as equal to water mole fraction by default.
9. Never infer habitability from the presence of a liquid alone.
10. Never treat a metastable phase as equilibrium-stable.
11. Never treat supersaturation as proof of instantaneous precipitation.
12. Never treat equilibrium constants as kinetic rate constants.
13. Enforce reaction stoichiometric balance before mechanism activation.
14. Derive forward/reverse consistency from one thermodynamic convention.
15. Do not force detailed balance on externally driven pathways without energy accounting.
16. Preserve nonnegative species amounts.
17. Do not silently clip negative numerical concentrations.
18. Detect ill-conditioned speciation systems.
19. Report solver non-convergence explicitly.
20. Bound iteration counts and fallback behavior.
21. Preserve deterministic solver ordering and reproducibility metadata.
22. Do not silently extrapolate thermodynamic parameters.
23. Flag unsupported species and missing interaction parameters.
24. Store database and mechanism versions with every result.
25. Keep parameter covariance and correlated uncertainties.
26. Separate measurement error from model discrepancy.
27. Preserve multiple phase assemblages where the inverse problem is non-unique.
28. Distinguish measured, modeled, extrapolated and hypothetical claims.
29. Distinguish a chemical prediction from a sensor observation.
30. Do not interpret one spectral peak as unique species identification without corroboration.
31. Keep chemical state separate from visual rendering and audio effects.
32. Couple reaction heat to energy budgets when it is significant.
33. Couple phase-volume change to pressure and porosity where relevant.
34. Couple viscosity and density to transport rather than using fixed fluid properties.
35. Couple mineral precipitation to permeability only through explicit constitutive laws.
36. Prevent duplicate element accounting across dissolved complexes and analytical totals.
37. Prevent double counting when species are derived from component totals.
38. Maintain phase identity and composition through transfers.
39. Preserve solvent composition during evaporation and condensation.
40. Track gas-liquid partitioning through fugacity and activity.
41. Track clathrate guest occupancy and released/consumed guest inventory.
42. Treat high-pressure dissociation and ionization as model-domain transitions.
43. Do not assume a sharp core-envelope boundary if phase equilibrium predicts miscibility.
44. Keep planetary-body parameters explicit: gravity, pressure profile, temperature profile and bulk composition.
45. Do not reuse Earth-calibrated coefficients on another world without justification.
46. Separate model fidelity from scientific confidence.
47. Include uncertainty in precomputed lookup tables.
48. Version reduced reaction mechanisms against their full reference mechanisms.
49. Verify reduced mechanisms preserve dominant species, fluxes and invariants.
50. Ensure event-driven chemistry cannot bypass global conservation ledgers.
51. Keep offline high-fidelity outputs distinct from runtime approximations.
52. Bound memory, species count, phase count and solver cost for runtime use.
53. Ensure cache keys include all thermodynamic state and model versions.
54. Invalidate cached results when mechanism or database versions change.
55. Do not claim a solver is implemented merely because a design contract exists.
56. Do not modify production planetary state from an observation-inference correction without an explicit assimilation transaction.

## 21. Integrated scenario suite

These scenarios are proposed reference cases for future scientific validation, not completed tests.

1. Dilute surface groundwater: compare ideal and activity-corrected predictions at low ionic strength.
2. Concentrated NaCl brine: quantify ion interactions and water activity.
3. Mixed Mars perchlorate brine: evaluate liquidus, eutectic, deliquescence and metastability.
4. Freeze-concentrating pore brine: preserve element inventory as ice forms.
5. Supercooled brine: distinguish equilibrium phase from delayed nucleation.
6. Vitrifying salt solution: model glass transition separately from liquid equilibrium.
7. Hydrothermal seawater: solve high-temperature aqueous complexes and mineral saturation.
8. Deep mantle water: evaluate density, dielectric response and charged-species uncertainty.
9. Chloride-rich metal transport: compare free ions and metal-chloride complexes.
10. Supercritical water: vary density at fixed supercritical temperature and pressure range.
11. CO2-rich hydrothermal fluid: model gas-liquid partition and carbonate speciation.
12. Supercritical CO2 with water co-solvent: quantify polarity and partition changes.
13. Titan methane-ethane binary lake: reproduce measured phase boundaries.
14. Titan methane-ethane-nitrogen ternary lake: include nitrogen dissolution and ice appearance.
15. Titan evaporative lake: track composition through volatile loss.
16. Ammonia-water ocean: model freezing, density and hydrate phases.
17. Sulfuric-acid cloud droplet: compute acid composition and water activity.
18. Venus cloud cycling: couple gas uptake, droplet growth and photochemical exchange.
19. Silicate-hydrogen interface: reproduce a high-pressure miscibility regime from first-principles reference data.
20. Sub-Neptune cooling: track composition exchange across core-envelope interface.
21. Magma-ocean volatile partitioning: couple melt and gas chemical potentials.
22. Mineral precipitation front: connect supersaturation, kinetics and pore-volume change.
23. Reaction-network equilibrium: verify zero net rates at thermodynamic equilibrium.
24. Driven photochemical network: account for external photon energy and non-equilibrium steady state.
25. Redox buffer transition: conserve electron equivalents across oxidation-state changes.
26. Multiphase clathrate formation: preserve guest inventory and occupancy.
27. Database-domain boundary: surface extrapolation warning and uncertainty growth.
28. Conflicting thermodynamic datasets: quantify model spread rather than silently selecting one.
29. Inverse ambiguity: two phase assemblages fit the same observation within uncertainty.
30. Sensor forward model: map species and phases to a Raman or IR spectrum with detection limits.
31. Solver stiffness: resolve fast acid-base and slow mineral reactions without losing conservation.
32. Deterministic replay: reproduce the same result from identical state, database and solver version.

## 22. Runtime fidelity tiers

**Tier 0 — deterministic state bookkeeping**
- Elemental totals, phase identity, solvent labels and simple bounded properties.
- No general equilibrium solver.
- Suitable for broad regional simulation.

**Tier 1 — reduced thermodynamic lookup**
- Precomputed density, phase boundaries, water activity, and selected equilibrium constants.
- Interpolation only inside validated domains.
- Explicit uncertainty and validity flags.

**Tier 2 — bounded regional chemistry**
- Small species sets, selected aqueous models and stiff reduced reaction networks.
- Limited phase transitions and explicit conservation checks.
- Strict species, iteration and time budgets.

**Tier 3 — specialist planetary solvers**
- Multicomponent phase equilibrium, concentrated electrolytes, supercritical fluids, non-aqueous chemistry and high-pressure interfaces.
- Run on selected regions or offline.
- Detailed diagnostics and sensitivity analysis.

**Tier 4 — research reference**
- Ab initio molecular dynamics, density-functional theory, reactive molecular dynamics, high-resolution equations of state and laboratory-calibrated models.
- Not routine interactive runtime.
- Produces versioned tables, reduced mechanisms and uncertainty envelopes for lower tiers.

The runtime should consume results from higher tiers through explicit data products; it should not pretend to reproduce their fidelity.

## 23. Dependency order and implementation strategy

1. Define canonical state variables, units, standard states and component/element bookkeeping.
2. Create a versioned thermodynamic species schema and provenance registry.
3. Establish equations-of-state interfaces and validity-domain metadata.
4. Add solvent-property and activity-model interfaces.
5. Implement a narrow aqueous reference system with known validation cases.
6. Add charge/element constrained speciation and mass-balance diagnostics.
7. Add reaction-network stoichiometry and thermodynamic consistency checks.
8. Add stiff kinetic integration and equilibrium-kinetic partitioning.
9. Add phase stability, nucleation and metastability.
10. Add concentrated brines and Mars-relevant cryogenic mixtures.
11. Add Titan hydrocarbon mixtures and ammonia-water models.
12. Add high-pressure water and mantle fluid reference tables.
13. Add CO2 and sulfuric-acid solvent models.
14. Add silicate-hydrogen high-pressure interface data products.
15. Couple fluid properties to hydrology, atmosphere, mineral physics and reactive transport.
16. Add observation operators and inverse uncertainty.
17. Build reduced runtime mechanisms only after comparison with specialist reference models.

Do not begin with a universal solver. Deliver a small number of defensible, testable domains and expand only when the database and validation evidence support it.

## 24. Open scientific questions

- How should solvent identity and chemical components be represented when high-temperature fluids dissociate or associate continuously?
- Which high-pressure water dielectric models are sufficiently constrained for charged species above 500 °C?
- How can activity models be combined consistently across concentrated brines and mixed solvents?
- Which planetary fluids require explicit molecular speciation rather than pseudocomponent representations?
- How large are uncertainties in ammonia-water and salt-rich ocean phase diagrams for specific icy moons?
- How do pore-scale confinement and surface chemistry shift brine phase boundaries?
- What are the best kinetic parameterizations for metastable Mars brines under realistic diurnal cycling?
- Which methane-ethane-nitrogen mixture measurements most reduce uncertainty in Titan lake evolution?
- How do sulfuric acid cloud droplets partition trace species under Venus conditions?
- What are the observable atmospheric signatures of silicate-hydrogen miscibility products in sub-Neptunes?
- How does non-ideal mixing alter planetary cooling, differentiation and long-term volatile retention?
- Which reduced chemical mechanisms preserve thermodynamic consistency under aggressive runtime simplification?
- How should uncertainty propagate from molecular simulation to regional planetary models?
- Which measurements can distinguish competing solvent and phase hypotheses?

## 25. Final recommendations

Seedrift should treat planetary chemistry as a thermodynamic and kinetic system with explicit solvent identity, non-ideal chemical potentials, phase behavior, reaction progress, and conservation. The most robust architecture is a shared thermodynamic foundation with solvent-specific constitutive models, not a single universal pH-and-concentration engine.

Prioritize:
1. Canonical thermodynamic state and standard-state conventions.
2. Database provenance and domain validity.
3. Non-ideal fluid and solvent property interfaces.
4. Element/charge-balanced aqueous speciation.
5. Thermodynamically consistent reaction networks.
6. Multiphase equilibrium separated from nucleation and kinetics.
7. Specialized models for Mars brines, Titan hydrocarbon lakes, ammonia-water oceans, Venus acid droplets, supercritical water and sub-Neptune interfaces.
8. Explicit uncertainty and observation operators.
9. Reduced deterministic runtime models backed by specialist reference data.

Do not overstate present capabilities. The current Seedrift runtime includes a simplified regional atmospheric gas model, bounded wind transport, selected first-order reactions, cloud/hydrology coupling and local emitters. It does not currently provide a general equation-of-state framework, high-pressure aqueous speciation, non-aqueous solvent chemistry, multiphase thermodynamic equilibrium, or a thermodynamically audited reaction-network solver. This document defines research and design direction only.

## References

1. Bains, W., Petkowski, J. J., & Seager, S. (2024). Alternative Solvents for Life: Framework for Evaluation, Current Status, and Future Research. *Astrobiology*, 24(12), 1231–1256. DOI: 10.1089/ast.2024.0004. https://pubmed.ncbi.nlm.nih.gov/39623882/
2. Gilmore, T., & Stixrude, L. (2026). Core–envelope miscibility in sub-Neptunes and super-Earths. *Nature*, 650, 60–64. https://www.nature.com/articles/s41586-025-09970-4
3. HyPiT authors (2026). HyPiT: A thermodynamic database for modeling geochemical systems up to high temperatures, pressures and salinities. *Applied Geochemistry*, 199, 106727. DOI: 10.1016/j.apgeochem.2026.106727. https://www.sciencedirect.com/science/article/pii/S088329272600051X
4. Mineral-water reactions in Earth's mantle: Predictions from Born theory and ab initio molecular dynamics (2024). *Geochimica et Cosmochimica Acta*. DOI: 10.1016/j.gca.2024.03.012. https://doi.org/10.1016/j.gca.2024.03.012
5. Thermodynamic Properties of Aqueous Species Calculated Using the HKF Model: How Do Different Thermodynamic and Electrostatic Models for Solvent Water Affect Calculated Aqueous Properties? (2019). https://onlinelibrary.wiley.com/doi/10.1155/2019/5750390
6. Hou, R., Quan, Y., & Pan, D. (2020). Dielectric constant of supercritical water in a large pressure-temperature range. *The Journal of Chemical Physics*, 153, 101103. DOI: 10.1063/5.0020811. https://pubmed.ncbi.nlm.nih.gov/32933263/
7. Engle, A. E., et al. (2021). Phase Diagram for the Methane–Ethane System and Its Implications for Titan’s Lakes. *The Planetary Science Journal*, 2, 118. DOI: 10.3847/PSJ/abf7d0. https://doi.org/10.3847/PSJ/abf7d0
8. Ice Formation, Exsolution, and Multiphase Equilibria in the Methane–Ethane–Nitrogen System at Titan Surface Conditions (2024). NASA Technical Reports Server. https://ntrs.nasa.gov/api/citations/20250005847/downloads/Ice%20formation%20exsolution.pdf
9. Water activity in Venus’s uninhabitable clouds and other planetary atmospheres (2021). *Nature Astronomy*, 5, 665–675. https://www.nature.com/articles/s41550-021-01391-3
10. Oxychlorine Species on Mars: A Review (2024). *Reviews of Geophysics*. DOI: 10.1029/2024RG000861. https://agupubs.onlinelibrary.wiley.com/doi/10.1029/2024RG000861
11. Thermal and Phase Behavior of Chloride–Perchlorate Brines on Mars: Insights from the MgCl2–Mg(ClO4)2–H2O System (2026). *ACS Earth and Space Chemistry*. DOI: 10.1021/acsearthspacechem.6c00144. https://pubs.acs.org/aesccq/article/doi/10.1021/acsearthspacechem.6c00144/5469112/Thermal-and-Phase-Behavior-of-Chloride-Perchlorate
12. Distribution and Habitability of (Meta)stable Brines on Present-Day Mars (2020). https://pmc.ncbi.nlm.nih.gov/articles/PMC7745847/
13. Global Temporal and Geographic Stability of Brines on Present-day Mars (2021). https://pmc.ncbi.nlm.nih.gov/articles/PMC8507180/
14. Introduction to High-pressure Solvent Systems. Royal Society of Chemistry book chapter. https://books.rsc.org/books/edited-volume/697/chapter/400806/Introduction-to-High-pressure-Solvent-Systems
15. Stability of the Liquid Water Phase on Mars: A Thermodynamic Analysis Considering Martian Atmospheric Conditions and Perchlorate Brine Solutions (2020). *ACS Omega*. DOI: 10.1021/acsomega.0c00444. https://pubs.acs.org/doi/10.1021/acsomega.0c00444

---
**Status:** Research and architecture proposal only. No runtime implementation, test execution, audits, benchmarks, or scientific validation are claimed.
