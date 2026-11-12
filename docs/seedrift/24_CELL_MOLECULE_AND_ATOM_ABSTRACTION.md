# Cell, Molecule, and Atom Abstraction

**Status:** Scientific and simulation-design guidance; proposed models are not implemented claims.  
**Date:** 2026-11-12

## 1. The scale problem

The game should portray biological complexity without attempting to calculate every physical constituent.

Avogadro's constant is approximately 6.02214076 × 10²³ entities per mole. One millilitre of liquid water contains roughly 3.34 × 10²² water molecules at ordinary conditions (using density ≈1 g/mL and molar mass ≈18.015 g/mol). Even a tiny visible droplet therefore contains tens of sextillions of molecules.

Creating one game object or running one simulation agent per atom or molecule is not a viable general-world strategy. It would consume memory and compute on bookkeeping alone, before solving molecular interactions, thermodynamics, chemistry, or biological function.

## 2. Choose the model from the question

Different scientific questions require different resolutions. Do not simulate a lower level merely because it exists.

| Question the game needs to answer | Appropriate representation |
|---|---|
| Is an organism hydrated? | Water reserve and exchange rates |
| Can tissue repair itself? | Energy, nutrient, damage, and repair-rate variables |
| Does a toxin affect a creature? | Dose, exposure route, uptake, metabolism, and response curve |
| Does a microbial colony expand? | Population density, substrate, growth and mortality rates |
| Does a chemical plume disperse? | Concentration field with transport and decay |
| Does a specific molecule bind a receptor? | A bounded local reaction/occupancy model, only if gameplay requires it |
| Does a particular atom move through a protein? | Usually omit; use a precomputed result, abstract state, or authored visual |

## 3. Hierarchical biological representation

Recommended hierarchy:
1. **Molecular/chemical processes:** named substances, concentrations, reaction rates, and energy transfer. Use reaction networks or reduced-order models.
2. **Cell types:** functional classes such as sensory, contractile, storage, barrier, transport, or regenerative cells. Store population counts and state distributions, not one Node per cell.
3. **Tissues and organs:** aggregate function, capacity, damage, and repair.
4. **Organism:** health, energy, hydration, temperature, stress, developmental stage, reproductive state, and condition.
5. **Population:** abundance, age/stage structure, condition distribution, births, deaths, immigration, and emigration.
6. **Habitat and ecosystem:** resource pools, environmental constraints, interactions, and long-term fluxes.

A detail level can be expanded temporarily for a scan, specimen examination, or scripted research event. It does not need to run continuously for all organisms.

## 4. Reduced-order chemistry

For a simple saturating response to substrate concentration S, a Michaelis–Menten-like response can be represented as:

**v(S) = Vmax × S / (Km + S)**

where Vmax is the maximum rate and Km is the concentration at half maximum under the model's assumptions. This is an illustrative response function, not a universal law for every biological process.

For a simple first-order decay:

**dC/dt = −kC**, with solution **C(t) = C₀e^(−kt)**.

For a compartment with input I and output proportional to concentration:

**dC/dt = I − kC**.

A small number of state variables can produce meaningful gameplay responses without atomistic dynamics. More complex interactions may need coupled differential equations, discrete events, or empirically calibrated lookup tables.

## 5. Cell populations as distributions

Instead of representing every cell:
- Store counts by functional type.
- Store aggregate energy/substrate reserves.
- Track damage or stress as a distribution or bounded summary.
- Apply growth, division, death, and differentiation rates at a controlled update interval.
- Promote to a detailed local sample only when the player examines a specimen or a gameplay system needs it.

Do not pretend that a population mean captures every biological effect. If variance matters (for example, a small vulnerable subpopulation), retain bins or distributions rather than only a single average.

## 6. Conservation and numerical stability

For each simulated substance or resource, define:
- Units and valid range.
- Sources and sinks.
- Transfer pathways.
- Whether the value is conserved, created, or consumed by a modeled reaction.
- Update interval and integration method.
- Acceptable numerical error.

For a closed transfer between two compartments, the amount removed from one must equal the amount added to the other. For open systems, explicitly record boundary inputs/outputs.

Avoid negative concentrations from an overly large integration step. Use bounded steps, stable integration methods, or analytic updates for simple equations. Clamp only where scientifically and gameplay justified; indiscriminate clamping can hide unstable equations and destroy conservation.

## 7. Simulation fidelity and presentation are separate

A microscope view may show cells, membranes, organelles, or molecular structures as authored geometry or procedural visualization. That visual detail does not imply those structures are all being simulated individually.

The UI must distinguish:
- Measured/in-world sampled data.
- Inferred or estimated biological state.
- Abstracted simulation variables.
- Purely illustrative visualizations.

This prevents an impressive microscope presentation from falsely implying atomistic accuracy.

## 8. Validation

- Unit-test each equation with known limiting cases.
- Check dimensional consistency.
- Test mass/energy/resource balance over long runs.
- Test timestep sensitivity and convergence.
- Compare reduced models against a higher-fidelity reference for a small bounded scenario where reference data exists.
- Record assumptions, parameter sources, uncertainty, and calibration status.
- Never claim scientific prediction from an uncalibrated gameplay approximation.

## References

- NIST, [CODATA value: Avogadro constant](https://physics.nist.gov/cgi-bin/cuu/Value?na).
- IUPAC, [Compendium of Chemical Terminology (Gold Book)](https://goldbook.iupac.org/) for concentration, reaction rate, and chemical terminology.
- Godot 4.3, [CPU optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/cpu_optimization.html) for profiling and compact/cache-conscious data access considerations.

## Design rule

Simulate the lowest level of detail that can answer the current gameplay or ecological question correctly enough. Use richer local models only when they create a meaningful, testable player-facing consequence.


## 9. Optical properties are a separate abstraction from molecular simulation

A cell's refractive index is an intrinsic optical property related to its mass distribution and influences how light propagates through and scatters from the cell. Reviews of cell refractive-index measurements also show that values vary across cell types and measurement methods. Tissue-level optical properties depend on wavelength, absorbers/chromophores, water and lipid content, and microstructural scatterers.

For Seedrift, this supports a bounded optical abstraction rather than atom-by-atom ray simulation:
- Cell/tissue data may expose effective refractive index, absorption spectrum, scattering coefficient and anisotropy where the microscope view needs them.
- The normal ecosystem simulation should aggregate many cells into effective material or density parameters.
- Optical parameters must not be mistaken for a complete biochemical state or proof of molecular-level simulation.
- Calibrate fictional Kharon organisms as authored/speculative values unless actual analog measurements support them.

References:
- Gul, B. et al. (2021), *Cell refractive index: Models, insights, applications and future perspectives*, Photodiagnosis and Photodynamic Therapy 33, 102096. https://doi.org/10.1016/j.pdpdt.2020.102096
- Jacques, S.L. (2013), *Optical properties of biological tissues: a review*, Physics in Medicine & Biology 58(11), R37–R61. https://doi.org/10.1088/0031-9155/58/11/R37
