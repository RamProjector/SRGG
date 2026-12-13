# Seedrift Research: Planetary Accretion, Giant Impacts, Differentiation, and Early Planetary Evolution

**Research date:** 2026-12-13  
**Status:** Research and architecture proposal. No runtime accretion, impact, magma-ocean, differentiation, or atmospheric-evolution solver is claimed.

## Executive summary

This study connects protoplanetary-disk evolution and planetesimal formation to the emergence of differentiated planetary bodies. Planets should not be instantiated with predefined cores, mantles, crusts, atmospheres, oceans, or magnetic fields. Their properties should follow from material composition, accretion, collision history, impact energy, heat transport, phase equilibria, chemical partitioning, volatile exchange, and cooling.

The physical chain is:
1. Planetesimals and embryos grow through gravitational accretion and collisions.
2. Gravitational potential energy, impacts, short-lived radionuclides, tides, and other sources heat the growing body.
3. Partial or extensive melting creates magma reservoirs or magma oceans when conditions permit.
4. Dense metallic liquids segregate from silicate material, while species partition among metal, silicate, atmosphere, and later crustal reservoirs.
5. Magma-ocean crystallization, convection, and melt migration establish early mantle and crustal structure.
6. Impacts, degassing, atmospheric loss, volatile delivery, and condensation reshape the planet.
7. Long-term interior cooling and geodynamics determine subsequent volcanism, tectonics, magnetic-dynamo potential, and surface–atmosphere exchange.

These stages overlap and can recur. A body may undergo multiple melting, differentiation, impact, and resurfacing episodes. A simple one-time transition from molten to finished planet is inadequate.

The Solar System provides the only well-characterized examples, and even the Moon-forming impact, magma-ocean crystallization, late accretion, and volatile histories remain debated. Seedrift should use alternative models and uncertainty ranges rather than encode one historical reconstruction as universal truth.

## 1. Accretion of planetesimals and planetary embryos

After planetesimals form, their orbital distribution evolves through mutual gravity, collisions, gas drag while gas remains, dynamical friction, resonances, and interactions with larger bodies. Gravitational focusing can increase collision probability above the geometrical cross-section when relative velocities are sufficiently low.

For two bodies with radii R1 and R2, combined mass M1+M2, relative speed at large separation v_inf, and escape speed v_esc at contact, a simplified two-body collision cross-section is:

\[
\sigma=\pi(R_1+R_2)^2\left(1+\frac{v_{\rm esc}^2}{v_\infty^2}\right).
\]

This approximation assumes an isolated two-body encounter. It does not capture complex multi-body resonances, gas effects, tidal disruption, or the full collisional outcome.

A collision can produce accretion/merging, hit-and-run, partial erosion, catastrophic disruption, mantle stripping, satellite-forming debris, or gravitational scattering without physical collision. Outcome depends on impact speed relative to mutual escape speed, impact angle, mass ratio, internal structure, composition, material strength, self-gravity, porosity, and thermodynamic state. A universal merge-on-contact rule creates incorrect masses, angular momenta, compositions, and system architectures.

Statistical planetesimal populations are useful at large scales, but consequential embryos and planets need individually integrated trajectories and collision outcomes. Representation changes must preserve mass, composition, momentum, angular momentum, and energy to stated tolerances.

## 2. Impact energetics and thermal budgets

An impact converts relative kinetic energy into shock heating, deformation, melting, vaporization, fracture, ejecta motion, and residual kinetic energy. A basic scale is:

\[
E_{\rm impact}=\frac{1}{2}\mu v_{\rm imp}^2,\qquad
\mu=\frac{M_1M_2}{M_1+M_2},
\]

where μ is reduced mass and v_imp is relative impact speed. Total impact energy is not deposited uniformly as heat. Its partition depends on geometry, shock propagation, material equations of state, phase transitions, and escaping material.

The thermal budget also includes gravitational energy released during accretion and differentiation; radioactive decay, especially short-lived radionuclides early in system history; long-lived radiogenic heating; tidal dissipation; latent heat during crystallization/melting; sensible heat; chemical/phase separation; and surface heat loss.

A schematic ledger is:

\[
\frac{dE_{\rm thermal}}{dt}
=Q_{\rm acc}+Q_{\rm impact}+Q_{\rm rad}+Q_{\rm tidal}
+Q_{\rm phase}+Q_{\rm chemical}-L_{\rm surface}-Q_{\rm other}.
\]

Terms need explicit definitions and sign conventions. Avoid double-counting gravitational energy as both accretion heat and separate differentiation heat. The total-energy ledger must consistently account for internal, kinetic, gravitational, chemical, latent, radiated, and escaped energy.

Impact energy must be spatially deposited according to an impact model. A global temperature increment may be acceptable for selected low-fidelity experiments, but cannot reproduce localized melt pools, shock metamorphism, ejecta, asymmetric heating, or atmospheric shock loss.

## 3. Collision outcomes and giant impacts

Giant impacts can reshape bodies, redistribute angular momentum, generate melt/vapor, strip atmospheres, remove mantle, and create orbiting debris. An impact model needs target/projectile masses, radii, compositions, internal structures, thermal states, impact speed and angle, spin, angular momentum, material equations of state, gravity, shock physics, phase changes, ejecta/reaccretion, and possible debris-disk/satellite formation.

Smoothed-particle hydrodynamics (SPH) is widely used for high-energy impacts because it follows large deformation and free surfaces, but it has resolution, artificial-viscosity, equation-of-state, and mixing uncertainties. Grid-based hydrodynamics and hybrid methods are useful in other regimes. Methods require benchmarks.

Impact regimes include merging, hit-and-run, erosion, catastrophic disruption, and super-catastrophic disruption. Thresholds depend on material and gravity regime; do not implement a universal threshold based on mass alone.

## 4. Late accretion and disproportionate consequences

Marchi and Korenaga's 2025 Nature review argues that late accretion can have an outsized influence on terrestrial planets. Their synthesis states Earth likely reached roughly 99% of its final mass within about 60–100 million years after the first Solar System solids condensed, while the last small fraction of accreted mass may have substantially influenced its geophysical and chemical properties.

Consequences for Seedrift:
- Final mass fraction is not a reliable proxy for geochemical importance.
- Late impacts can deliver siderophile and volatile elements.
- Impacts can modify crust/mantle reservoirs and thermal state.
- Large impacts can strip or alter atmospheres.
- Impact-generated hydrothermal systems and chemical gradients may create transient prebiotic environments, but impacts do not imply life.

Timing, size distribution, composition, and dynamical provenance of late impactors matter. Material provenance must remain traceable through collisions and mixing.

## 5. Differentiation and metal–silicate partitioning

Differentiation occurs when materials segregate by density, phase behavior, chemical affinity, and transport. For rocky bodies, a major process is separation of dense metallic liquid from silicate melt or solid material.

Possible reservoirs include a metallic core, silicate mantle, crust, and volatile inventories in core, mantle, crust, melt, atmosphere, and surface fluids. These are outcomes, not mandatory preset layers. Small bodies may differentiate incompletely or remain primitive; later impacts can remix or strip differentiated layers.

Metal–silicate partitioning depends on pressure, temperature, oxygen fugacity, composition, and element-specific chemical potentials. Dalou et al. (2024) review experimental methods and partitioning/solubility of H, C, N, and S between metal, silicate, and atmosphere. Volatile elements cannot be assumed to reside only at the surface: some dissolve in melts or partition into metal depending on conditions.

Partition coefficients are not universal constants. They must depend on relevant thermodynamic variables and be calibrated to experiments. Distinguish equilibrium partitioning from kinetic limitations and incomplete mixing.

## 6. Core formation and metal segregation

Metal droplets or diapirs can move through silicate melt under buoyancy and gravity. Transport depends on melt fraction, viscosity, density contrast, droplet size, interfacial tension, turbulence, convection, and whether metal is dispersed or forms connected channels.

Representations can range from parameterized core-formation timescales and equilibrium partitioning, through calibrated droplet settling, to high-fidelity multiphase flow and metal–silicate reaction. Core formation releases gravitational potential energy and changes moment of inertia and thermal structure. It fractionates siderophile elements and short-lived isotope systems. Hf-W isotope systematics can constrain timing and degree of segregation, but interpretation requires reservoir and mixing models.

Track mass and elemental inventories in metal and silicate separately. Metal segregation redistributes Fe, Ni, W, and other elements; it does not create them.

## 7. Magma oceans and crystallization

Large impacts, accretional heating, radioactive decay, and differentiation can produce extensive melting in rocky bodies. A magma ocean is a deep molten silicate reservoir whose behavior depends on pressure, temperature, composition, volatile content, viscosity, density, and crystallization.

The 2025 review by Boukaré, Schaefer, and Rizo revisits early Earth magma-ocean processes and remaining uncertainties. A 2025 Nature study by Boukaré, Badro, and Samuel argues mantle solidification may produce a basal magma ocean under their modeled conditions. This is a specific model result, not a universal conclusion for every rocky planet.

Crystallization may be fractional, equilibrium, or intermediate/reactive, and is influenced by convection, settling, overturn, and cumulate remobilization. Crystallization changes density, composition, latent heat, viscosity, and chemical stratification. Early cumulates can become gravitationally unstable and overturn; residual melt can become enriched in incompatible elements. A basal magma ocean may persist in some models, but its longevity and composition are uncertain.

A simple energy balance is insufficient: phase equilibria, melt fraction, latent heat, compositional buoyancy, and convective transport are coupled. Use experimentally informed equations of state and phase diagrams with uncertainty ranges.

## 8. Crust formation and early surface

Crust can form through flotation or accumulation of low-density crystallization products; partial melting and melt extraction from mantle; volcanic extrusion and intrusion; impact-generated melt sheets; and repeated differentiation.

Primary crust may form during initial magma-ocean crystallization. Secondary crust may form through later partial melting and volcanism. More evolved crust can arise through repeated remelting, recycling, and differentiation. These labels describe broad origins, not a universal sequence.

Crust production depends on mantle temperature, composition, water/volatile content, melt fraction, tectonic regime, and heat transport. Crustal thickness, density, age, composition, and spatial distribution should be derived from processes.

## 9. Volatile partitioning, degassing, and early atmospheres

During accretion and magma-ocean evolution, H, C, N, O, S, noble gases, and other volatile species partition among metal, silicate melt, crystals, atmosphere, and escaping material.

Degassing depends on volatile solubility in melt, pressure, temperature, oxidation state and chemical speciation, melt composition, gas–melt equilibration and kinetics, surface gravity, and atmospheric pressure.

A planet with substantial water inventory may initially develop a steam-rich atmosphere if water degasses while the surface is hot. As the surface cools, condensation can produce liquid water if pressure-temperature conditions permit and water is retained. Water may instead remain in minerals, be lost to space, sequestered, or delivered later.

Track volatile species as conserved inventories among reservoirs, with explicit degassing, dissolution, condensation, escape, and impact-delivery fluxes.

## 10. Atmospheric erosion and impact loss

Giant impacts remove atmosphere through several mechanisms. Roche et al. (2025) use 3D SPH simulations to study atmospheric loss and identify near-field ejecta plumes and far-field shock breakout as major mechanisms in their modeled cases.

Loss depends on impact geometry, velocity, mass ratio, atmospheric structure, surface gravity, composition, and thermodynamic state. Distinguish local atmospheric excavation, global shock-driven loss, gravitational escape of heated gas, impactor/target volatile delivery, temporary expansion/reaccretion, and long-term thermal/nonthermal escape.

Atmospheric mass balance includes all sources and sinks. An impact can deliver volatiles while simultaneously ejecting atmosphere. Net change is not predetermined by impact size alone.

## 11. Moon-forming impact and unresolved alternatives

The giant-impact hypothesis remains the leading broad framework for the Moon's origin, but details remain debated. Models must explain angular momentum, Earth–Moon mass ratio, isotopic similarities, volatile depletion, and lunar differentiation.

Fu and Jacobsen (2025) argue refractory-element evidence challenges canonical impact sampling and favors extensive post-impact homogenization, consistent with a high-energy scenario. A 2026 multiple-impact study explores a pathway in which several impacts progressively build the Earth–Moon system. Earlier isotopic work supports aspects of canonical impact scenarios and emphasizes that isotope systems do not all tell an identical story.

Do not hardcode a Mars-sized impactor, particular angle, canonical debris disk, or single Moon-formation recipe. A satellite system should emerge from simulated dynamics and collision history; alternatives should be compared against independent constraints.

## 12. Post-accretion thermal evolution

After major accretion and differentiation, bodies continue to cool. Thermal evolution depends on initial temperature/melt fraction, radiogenic isotope abundances, core/mantle/crust structure, thermal conductivity, heat capacity, viscosity versus temperature/pressure/composition/water, latent heat, phase changes, convection, conduction, surface boundary conditions, atmosphere, tidal heating, and core crystallization.

Magma-ocean solidification does not instantly create a stable modern-like mantle. Residual melt, cumulate overturn, chemical stratification, basal melt, and later mantle convection can influence long-term evolution.

Auerbach and Stegman (2025) couple a crystallizing basal magma ocean to parameterized mantle convection and find initial conditions and material properties strongly influence crystallization and thermal evolution. A basal magma ocean is a model-dependent possibility, not an assumed feature of every planet.

## 13. Planetary diversity as historical outcome

Weller et al. (2025) review how Mercury, Venus, Earth, Mars, and the Moon share broad nebular accretion and early differentiation processes but diverged through size, composition, cooling, volatile inventory, tectonics, and surface-atmosphere evolution.

Differences should emerge from formation radius and disk chemistry; body mass and accretion timescale; impact velocity, angle, frequency, and impactor composition; metal/silicate ratio and oxidation state; water/volatile inventory; radiogenic isotope inventory; mantle viscosity and thermal properties; atmospheric retention and stellar irradiation; tidal environment and rotation; subsequent tectonic and geochemical evolution.

Do not define planet categories as starting templates. Labels such as Mercury-like, Earth-like, or Mars-like should be descriptive classifications applied after simulation.

## 14. Proposed Seedrift architecture

### State representations
- Accreting body: mass, radius, spin, orbit, bulk elemental/isotopic inventory, internal temperature/pressure profiles, melt fraction, porosity, uncertainty.
- Impact event: target/projectile state, geometry, relative velocity, angular momentum, equations of state, outcome model, ejecta, debris.
- Reservoirs: metal, silicate melt, solid mantle, crust, atmosphere, surface fluid, escaped material.
- Thermal fields: temperature, enthalpy, melt fraction, heat flux, radiogenic heating, latent heat, phase boundaries.
- Chemical fields: species inventories, oxidation state, partition coefficients, solubility, kinetic state.
- Orbital state: mass, position, velocity, spin, orbital elements, interaction history.

### Candidate coupled workflow
1. Advance N-body orbital and spin states.
2. Detect collisions with robust continuous/event handling.
3. Evaluate collision regime from geometry, velocity, mass ratio, and material state.
4. Run a calibrated outcome model or escalate to a high-fidelity impact solver.
5. Reconcile remnant, ejecta, debris, and reaccretion inventories.
6. Update thermal energy, melt fraction, and pressure-temperature profiles.
7. Advance metal segregation and metal–silicate chemical exchange.
8. Advance magma-ocean convection/crystallization and cumulate evolution.
9. Update crust/mantle reservoirs and volatile partitioning/degassing.
10. Update atmospheric impact loss, escape, delivery, and condensation.
11. Reconcile mass, elemental/isotopic, momentum, angular-momentum, and energy ledgers.
12. Store causal provenance, model fidelity, uncertainties, and event history.

This is a candidate coupling sequence, not a validated universal operator-splitting method. Strongly coupled impact, melt, and atmosphere phases may require tightly coupled solvers.

### Candidate numerical methods
- Symplectic/adaptive N-body integrators for orbital evolution, selected by encounter regime.
- SPH, grid-based shock hydrodynamics, or validated hybrid impact solvers.
- Equations of state and phase diagrams for metal, silicate, vapor, and volatiles.
- Parameterized or spatial geodynamic models for magma-ocean convection and solidification.
- Multiphase flow for metal segregation and melt transport.
- Thermodynamic partitioning models for chemical reservoirs.
- Conservative finite-volume/finite-element transport for heat and species.
- Atmospheric escape and impact-loss models with separate near/far-field mechanisms.
- Statistical ensembles to quantify impact-history uncertainty.

## 15. Conservation and provenance contracts

Across each event and subsystem boundary:
- Account for total mass in remnants, ejecta, debris, escaping material, and unresolved reservoirs.
- Conserve each chemical element and isotope except explicitly modeled nuclear processes.
- Include remnant, ejecta, debris, and external exchanges in linear/angular momentum.
- Account for kinetic, gravitational, thermal, chemical, latent, radiated, and escaped energy.
- Treat metal/silicate partitioning as redistribution, not element creation.
- Treat degassing as transfer between melt and atmosphere, not creation.
- Track atmospheric escape as a sink or explicit escaping reservoir.
- Record coarse-graining and uncertainty when detail is removed.

Each body retains material provenance: source bodies contributing to current reservoirs, mixing times, and model/fidelity. Later planetary chemistry and potential prebiotic environments can then depend on actual history.

## 16. Verification, validation, and uncertainty

Minimum benchmarks:
- Two-body gravitational accretion and gravitational-focusing limits.
- Collision detection and conservation in limiting cases.
- Impact outcomes against published hydrocode benchmarks.
- Shock-tube and equation-of-state tests for relevant phases.
- Energy partition and latent-heat tests.
- Metal-droplet settling and multiphase segregation limits.
- Partition-coefficient and isotope mass-balance tests.
- Batch melting/crystallization and fractional/equilibrium limits.
- Magma-ocean cooling and solidification.
- Volatile solubility/degassing and atmospheric mass balance.
- Impact atmospheric-loss scaling.
- Long-term thermal evolution and convection.
- Resolution, timestep, and ensemble convergence.

Track uncertainty separately:
- Initial conditions: impactor populations, compositions, thermal state.
- Material: equations of state, viscosity, partition coefficients, solubility, strength.
- Structural: impact, mixing, crystallization, and escape models.
- Numerical: resolution, timestep, artificial viscosity/diffusion, sampling.
- Historical: unknown early chronology and incomplete observations.

Validation targets include meteorite chemistry and ages, planetary mass/radius/moment of inertia, core/mantle composition, isotope systems, crustal records, atmospheric inventories, lunar/Earth constraints, and exoplanet population statistics. No single present-day observable uniquely determines full history.

## 17. Implementation sequence

1. Define body/reservoir schemas, units, event provenance, and conservation ledgers.
2. Add collision detection and collision-event records to N-body layer.
3. Implement simple collision outcome models only after benchmark validation.
4. Add material equations of state and impact energy/phase accounting.
5. Add low-fidelity thermal/enthalpy and melt-fraction model.
6. Add metal–silicate partitioning with calibrated parameters and uncertainty.
7. Add parameterized core segregation and magma-ocean crystallization.
8. Add crust extraction, volatile partitioning, degassing, and condensation.
9. Add impact-driven atmospheric loss and longer-term escape.
10. Add local high-fidelity impact and multiphase geodynamic solvers for calibration.
11. Compare synthetic planetary populations and Solar System constraints.
12. Couple planetary initial states to geodynamics, climate, hydrology, chemistry, and possible abiogenesis models.

## 18. Scientific safeguards

- Do not merge every collision.
- Do not convert all impact energy into uniform global heat.
- Do not assume every rocky body fully differentiates.
- Do not assign fixed core fraction or mantle composition.
- Do not assume one magma-ocean crystallization mode.
- Do not assume a basal magma ocean is universal or long-lived.
- Do not prescribe universal volatile partition coefficients.
- Do not assume all water degasses or remains at the surface.
- Do not use a fixed atmospheric-loss percentage per impact.
- Do not hardcode a canonical Moon-forming collision.
- Do not assume late impacts are chemically negligible because they add little mass.
- Do not infer habitability or life from differentiation, water delivery, or impact energy.

## 19. Conclusions

Planetary bodies are historical products of accretion, impact, melting, differentiation, volatile exchange, and cooling. Late growth can matter disproportionately because it changes chemical and thermal state, not merely total mass. Giant impacts can build planets, destroy or strip them, deliver volatiles, remove atmospheres, and create debris or satellites. Magma oceans and metal–silicate segregation establish internal reservoirs; crystallization and degassing set initial conditions for later geodynamics and surface evolution.

Seedrift should model this history with coupled conservation ledgers, material-specific equations of state, explicit chemical reservoirs, alternative collision/differentiation pathways, and uncertainty. A generated planet's core, mantle, crust, atmosphere, and volatile inventory must be consequences of simulated events—not fields filled from a preset.

## Selected references

1. Marchi & Korenaga (2025), “The shaping of terrestrial planets by late accretions,” Nature 641, 1111–1120. https://doi.org/10.1038/s41586-025-08970-8
2. Dalou et al. (2024), “Review of experimental and analytical techniques to determine H, C, N, and S solubility and metal–silicate partitioning during planetary differentiation,” Progress in Earth and Planetary Science 11, 27. https://doi.org/10.1186/s40645-024-00629-8
3. Weller et al. (2025), “Evolution of Terrestrial Planetary Bodies and Implications for Habitability,” Reviews of Geophysics. https://doi.org/10.1029/2025RG000902
4. Boukaré, Schaefer & Rizo (2025), “The Earth’s magma ocean: Processes and current interpretations from an interdisciplinary perspective,” Physics of the Earth and Planetary Interiors 369, 107463. https://doi.org/10.1016/j.pepi.2025.107463
5. Boukaré, Badro & Samuel (2025), “Solidification of Earth’s mantle led inevitably to a basal magma ocean,” Nature 640, 114–119. https://doi.org/10.1038/s41586-025-08701-z
6. Auerbach & Stegman (2025), “Thermal Evolution of Planetary Interiors With a Crystallizing Basal Magma Ocean Coupled to Parameterized Mantle Convection,” JGR Planets. https://doi.org/10.1029/2025JE009016
7. Roche et al. (2025), “Atmospheric Loss during Giant Impacts: Mechanisms and Scaling of Near- and Far-field Loss,” The Planetary Science Journal 6, 149. https://doi.org/10.3847/PSJ/add929
8. Fu & Jacobsen (2025), “Lunar refractory element evidence challenges the canonical giant-impact hypothesis,” Earth and Planetary Science Letters, 119697. https://doi.org/10.1016/j.epsl.2025.119697
9. Branco, Machado & Raymond (2025), “Dynamical origin of Theia, the last giant impactor on Earth,” Icarus 441, 116724. https://doi.org/10.1016/j.icarus.2025.116724
10. “A ‘New Hope’ for Moon formation: presenting a multiple-impact pathway” (2026), MNRAS 545, staf2084. https://doi.org/10.1093/mnras/staf2084
11. “Role of Magma Ocean Differentiation in the Formation and Long-Term Preservation of Distinct Geochemical Domains Within the Deep Mantle” (2025), JGR Solid Earth. https://doi.org/10.1029/2025GC012282
12. Black & Bermingham (2025), “Planetary Impacts: Friend or Foe?” https://doi.org/10.1177/15311074251399212
