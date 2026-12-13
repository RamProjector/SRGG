# Seedrift Research: Protoplanetary Disk Physics, Dust Evolution, and Planetary-System Emergence

**Date:** 2026-12-13  
**Status:** Research and architecture proposal; no runtime disk or planet-formation solver is claimed.

## Executive summary

A protoplanetary disk is the physical bridge between star formation and planetary-system formation. It is a rotating, evolving mixture of gas, dust, ice, radiation, magnetic fields, and eventually gravitationally consequential solid bodies. Planetary systems should emerge from this evolving disk rather than from predefined planet counts, orbital templates, compositions, or habitability outcomes.

The key processes are tightly coupled: gas pressure and angular-momentum transport control particle drift; collisions alter particle size and porosity; dust changes opacity and feeds back on gas; pressure maxima concentrate solids; collective instabilities may form planetesimals; planetesimals and embryos grow through collisions and pebble accretion; gravitational torques and scattering rearrange orbits; snowlines and volatile transport shape composition; and disk dispersal ends gas-assisted evolution.

No single formation pathway is established as universal. Streaming instability is promising but conditional; pebble accretion is important in some models but not necessarily dominant in all systems; terrestrial-planet formation in the Solar System remains debated. Seedrift must preserve competing hypotheses and uncertainty.

## 1. Disk state and physical domains

The gas is predominantly molecular hydrogen and helium with trace molecular/atomic species. Solids include silicate grains, metals, carbon-bearing materials, and volatile-bearing ices where temperatures permit. The local state depends on stellar mass and radiation, disk mass and angular-momentum distribution, density, temperature, pressure, chemistry, magnetic field, turbulence, external irradiation, and infall.

A first disk model may use axisymmetric radial and vertical fields. This is insufficient for spirals, vortices, warps, pressure bumps, non-axisymmetric instabilities, and planet–disk interactions; those require higher-dimensional fidelity when the scientific question depends on them.

Coupled domains:
- Gas continuity, momentum, energy, and angular-momentum transport.
- Dust populations, size/composition distributions, drag, settling, and diffusion.
- Grain collision, coagulation, bouncing, fragmentation, erosion, and restructuring.
- Radiation transport and evolving opacity.
- Magnetic stresses and non-ideal MHD where ionization requires it.
- Gas/solid chemistry, condensation, sublimation, and volatile transport.
- Self-gravity where disk mass and local conditions make it consequential.
- External irradiation, photoevaporation, winds, accretion, and disk dispersal.
- Growing planetesimals, embryos, and planets, including feedback on gas and dust.

These cannot be treated as independent modules with one-way data transfer. Dust affects opacity and temperature; dust concentration affects drag back-reaction; planets alter gas pressure and dust distributions; volatile phase changes alter both gas and solid composition.

## 2. Gas–solid aerodynamic coupling

Gas pressure support makes gas orbit slightly slower than local Keplerian speed when pressure decreases outward. Solid particles do not receive the same pressure support, so gas drag transfers angular momentum and drives systematic relative motion.

For a star-dominated orbit:
\[
\Omega_K=\sqrt{GM_*/r^3},\qquad v_K=r\Omega_K.
\]

The dimensionless Stokes number is:
\[
\mathrm{St}=t_{\mathrm{stop}}\Omega_K,
\]
where \(t_{\mathrm{stop}}\) is the aerodynamic stopping time.

- \(\mathrm{St}\ll1\): particles tightly follow gas.
- \(\mathrm{St}\sim1\): marginally coupled particles can drift rapidly.
- \(\mathrm{St}\gg1\): particles are more decoupled, although drag can still matter over longer times.

In the Epstein regime, a common approximation is:
\[
t_{\mathrm{stop}}\simeq\frac{\rho_\bullet a}{\rho_g v_{\mathrm{th}}},
\]
where \(a\) and \(\rho_\bullet\) are particle radius and material density, and \(\rho_g\) and \(v_{\mathrm{th}}\) are gas density and thermal speed. This is regime-limited. Larger particles or different conditions require Stokes or other drag laws selected using local mean-free-path, Reynolds-number, and particle-shape/porosity information.

A simplified radial dust velocity, neglecting dust back-reaction and non-axisymmetric structure, is:
\[
v_{r,d}\simeq\frac{v_{r,g}-2\eta v_K\mathrm{St}}{1+\mathrm{St}^2},
\]
where \(v_{r,g}\) is gas radial velocity and \(\eta\) measures pressure support. For a conventional outward-decreasing pressure profile, \(\eta>0\), producing inward drift.

This formula is a diagnostic limit, not a full two-fluid solution. Back-reaction, turbulent diffusion, vertical structure, and non-axisymmetric flows can change the result. Seedrift must calculate drag from local physical state and a declared drag regime, not assign drift speed from particle size alone.

## 3. Grain growth and collision outcomes

Dust grains collide as they orbit and settle toward the midplane. Outcomes include:
- sticking and aggregate growth;
- bouncing with little net growth;
- fragmentation into a size distribution;
- erosion of larger aggregates by smaller projectiles;
- compaction or restructuring of porous aggregates;
- condensation/sublimation and chemical alteration.

Outcomes depend on relative velocity, impact parameter, mass ratio, composition, temperature, porosity, aggregate structure, and material-specific thresholds. A rule that every collision sticks is physically invalid. One universal fragmentation velocity is also unjustified across all materials and environments.

Relative velocities arise from Brownian motion, differential radial and vertical drift, settling, and turbulence. Fragmentation replenishes small grains, affecting opacity and disk heating/cooling. Porosity changes aerodynamic coupling, so equal-mass aggregates need not have equal stopping times.

A practical large-scale representation is a population-balance/coagulation-fragmentation model over size bins, with composition and porosity where consequential. Low-fidelity models may use a small number of representative populations but must conserve solid mass and report errors in relevant size moments. Explicit aggregate simulations belong in local high-fidelity calibration studies.

Birnstiel's 2024 review identifies turbulence strength, collision thresholds, and aggregate porosity as major uncertainties in the path from micron-sized grains to gravitationally bound bodies.

## 4. Settling, turbulent diffusion, and radial-drift barrier

Gravity settles solids toward the disk midplane; turbulent stirring and diffusion oppose settling. The resulting dust scale height depends on particle stopping time and the adopted turbulent transport model. A dense midplane layer can raise the local solid-to-gas density ratio and affect collective instabilities.

Radial drift can remove growing particles before they become planetesimals. Particles with Stokes numbers around unity often drift particularly rapidly, depending on disk structure. This competition is the radial-drift barrier.

Do not solve it by artificially pausing drift or granting a growth bonus. Candidate pathways include pressure traps, rapid local concentration, collective instabilities, and evolving disk structures. Each must emerge from physical conditions and retain its own assumptions and uncertainty.

## 5. Pressure maxima and dust traps

A local maximum in gas pressure can halt or reverse pressure-driven drift. Solids converge toward the pressure maximum from either side, potentially creating a dust trap.

Possible origins:
- Changes in disk stress or turbulence.
- Magnetic and non-ideal MHD structure.
- Condensation fronts and opacity/thermal transitions.
- Zonal flows, vortices, and hydrodynamic instabilities.
- Planet-induced gaps and pressure bumps.
- Infall, disk boundaries, or environmental interactions.

Traps are not permanent by definition. Their amplitude, width, radial motion, lifetime, and vertical structure evolve with their generating mechanism. Dust can leak through or disrupt a trap; concentrated dust can feed back on gas through drag, and opacity feedback can modify thermal structure.

ALMA reveals rings, gaps, and asymmetric substructures. These are consistent with dust concentration and planet formation, but interpretation is not unique: some structures may be produced by planets already forming, others may precede planets or arise from disk instabilities. A bright ring is not proof of a planet.

## 6. Streaming instability and planetesimal formation

The streaming instability is a collective gas–particle instability driven by relative drift and aerodynamic drag. Dust concentration modifies gas motion through drag back-reaction; under suitable conditions this can amplify local particle-density enhancements. Nonlinear evolution may create dense filaments or clumps.

If a clump becomes sufficiently dense and gravitationally bound against disruptive effects, it may collapse into planetesimals. This offers a route across the size gap where direct pairwise sticking becomes difficult.

It is conditional, not guaranteed. Thresholds depend on Stokes number, local solid-to-gas ratio, settling, turbulence, pressure gradient, particle-size distribution, and model assumptions. Turbulence can promote structure in some regimes and inhibit settling/collapse in others. Recent studies examine interactions among streaming instability, vertical shear instability, Rossby-wave instability, and vortices.

Keep the stages distinct:
1. Aerodynamic concentration.
2. Nonlinear particle clumping.
3. Gravitational binding.
4. Collapse into a bound planetesimal population.
5. Subsequent collisional and dynamical evolution.

Do not spawn planetesimals from an arbitrary cell-density threshold without a calibrated collapse criterion, resolution study, and uncertainty model.

## 7. Planetesimals, pebble accretion, and growth

Planetesimals collide and interact gravitationally. Their size distribution, composition, velocity dispersion, eccentricities, inclinations, and spatial distribution evolve. Collisions can merge, fragment, or scatter material depending on impact energy, material strength, gravity, porosity, and geometry.

Growing bodies may accrete drifting pebbles. Gas drag dissipates energy during encounters and can enlarge the effective capture cross-section beyond the physical radius. Efficiency depends on body mass, orbital location, pebble Stokes number, vertical pebble scale height, relative velocity, turbulence, and pebble flux. Pebble accretion is not simple geometrical sweeping and must not be a fixed mass-per-time rule.

Pebble isolation occurs when a growing planet modifies gas pressure enough to impede inward pebble flux under the relevant disk conditions. It is not a universal mass threshold independent of disk state.

The literature supports pebble accretion as important in some planetary-core and giant-planet scenarios. But terrestrial-planet formation in the Solar System remains debated. Bizzarro, Johansen and Dorn (2025) argue that streaming-instability planetesimals followed by pebble accretion reproduce many Solar System chemical/isotopic observations. A separate 2025 analysis finds a pebble-dominated terrestrial-planet scenario does not simultaneously fit its compositional, dynamical, and chronological constraints as well as classical embryo/planetesimal accretion. Preserve both as competing models.

## 8. Orbital evolution, migration, resonances, and architecture

Growing bodies exchange angular momentum with gas through gravitational torques. Migration depends on planet mass, disk structure, thermodynamics, and gap formation; it can be inward or outward. "All planets migrate inward" is not a valid rule.

Relevant processes:
- Low-mass planet/type-I-like migration and eccentricity/inclination damping.
- Gap opening and altered migration for sufficiently massive bodies.
- Planet–planet scattering and resonant capture/escape.
- Secular interactions and dynamical excitation.
- Collisional damping and fragmentation.
- Disk dispersal, which changes damping and migration.
- Later long-term gravitational instability and rearrangement.

Separate hydrodynamic disk evolution from orbital integration of consequential bodies, coupling them through torques, accretion, mass loss, and feedback. Use symplectic methods for suitable long-term gravitational regimes and encounter-aware/adaptive methods for close encounters. Monitor conservation and integration error.

Do not use the present Solar System as a template for every generated system. Architecture should emerge from disk mass distribution, growth history, migration, resonances, scattering, and dispersal.

## 9. Snowlines, volatile transport, and chemical inheritance

A snowline is the approximate location where a volatile changes between vapor and condensed ice under local temperature, pressure, and chemical conditions. Water, CO2, CO, nitrogen-bearing species, and other volatiles have different phase boundaries. In a vertically structured disk, the boundary is a surface, not one universal radius.

Icy pebbles drifting inward can cross snow surfaces and release vapor. Vapor diffuses and advects; it may recondense farther out. Mixed ices, trapping, porosity, and non-equilibrium desorption complicate simple one-species models.

Disk chemistry reflects inheritance from prestellar/protostellar stages and in-situ chemistry. Gas and solid elemental ratios can differ from stellar ratios because condensation, reactions, transport, and loss redistribute elements. Material later accreted by a planet influences its interior, atmosphere, oceans, and geochemistry.

Seedrift must transport elemental and isotopic inventories with gas and solid reservoirs. Sublimation transfers mass from solid to vapor; condensation transfers it back. Neither creates or destroys elements. Track species, phase, temperature, pressure, and provenance. Do not assign water content from orbital distance alone.

## 10. Disk dispersal and environment

Disks lose gas through accretion onto the star, winds, photoevaporation, and external environmental effects. External ultraviolet radiation can erode disks, particularly in harsh stellar environments. Lifetime and dispersal history determine the available time for gas-assisted growth, pebble accretion, migration, and damping.

Do not make every disk disappear at one fixed age. Mass, stellar irradiation, accretion rate, magnetic/wind processes, environment, and evolving opacity influence dispersal. Gas loss can strand bodies, end gas accretion, alter migration, and expose systems to later instability.

## 11. Observational and meteoritic constraints

ALMA and optical/infrared facilities provide complementary views, but observations have finite angular resolution, optical-depth limits, wavelength-dependent opacity, and incomplete access to disk midplanes. Continuum intensity is not a direct dust-mass map without temperature, opacity, and radiative-transfer assumptions.

Meteorites constrain early Solar System solids, ages, isotopic reservoirs, thermal processing, and disk transport. They complement astronomical observations but do not uniquely identify original disk locations. The 2024 review by Jacquet et al. emphasizes both the importance and limitations of meteoritic witnesses.

Validation must compare synthetic observations with observations, not compare an internal simulation field directly to an ALMA image. Include radiative transfer, opacity, optical depth, beam convolution, and instrument sampling as required. Meteorite comparisons should include age distributions, isotope anomalies, refractory/volatile inventories, and thermal histories with uncertainties.

## 12. Proposed Seedrift architecture

### Hierarchical representations
- Disk-scale gas fields: surface density, temperature, velocity/angular momentum, composition, magnetic and radiation/opacity state.
- Dust population fields: size-bin mass/number or moments, composition, ice fraction, porosity, vertical distribution, velocity/diffusion state.
- Local high-fidelity patches: multifluid gas/particle dynamics, turbulence, streaming instability, self-gravity and collapse.
- Planetesimal populations: statistical size/composition and orbital distributions.
- Consequential bodies: individually integrated planetesimals, embryos, and planets.
- Chemical reservoirs: gas species, solid species, isotopes, and phase-transfer fluxes.

Representation transitions must preserve mass, elemental/isotopic inventories, linear/angular momentum where applicable, energy, and uncertainty. Lost detail must be recorded as explicit coarse-graining, not silently discarded.

### Candidate multirate cycle
1. Update stellar irradiation, disk boundaries, and external environment.
2. Advance gas dynamics, angular-momentum transport, and thermal/radiative state.
3. Update stopping times and gas–dust drag/back-reaction.
4. Advance dust advection, diffusion, settling, and size distributions.
5. Resolve collisions, coagulation/fragmentation, and volatile phase changes.
6. Evaluate collective instabilities and calibrated planetesimal formation at adequate fidelity.
7. Advance gravity, collisions, and accretion of planetesimals/embryos/planets.
8. Apply disk torques, migration, gap feedback, and accretion sinks consistently.
9. Reconcile conservation ledgers and record uncertainty/provenance.
10. Adapt timestep, spatial resolution, and fidelity using timescales and error indicators.

This is a proposal, not a validated universal operator-splitting scheme. Coupling stability, stiffness, timesteps, and conservation must be tested.

### Numerical methods
- Finite-volume gas hydrodynamics for conservative fluxes and shocks.
- Radiation-hydrodynamics or calibrated thermal closures according to fidelity.
- Multifluid or particle dust dynamics with drag back-reaction.
- Population-balance coagulation/fragmentation for broad size distributions.
- Local high-resolution simulations for streaming-instability calibration.
- N-body gravity for planetesimals and planets.
- Material/impact-calibrated collision outcome models.
- Advection-diffusion and reaction/phase-change solvers for volatiles.
- Symplectic/adaptive orbital integration selected by dynamical regime.

Each method needs a declared regime, numerical error, conservation behavior, and validation set.

## 13. Verification and validation

Minimum tests:
- Keplerian orbital motion and angular-momentum conservation.
- Analytic gas-disk profiles and viscous spreading.
- Drag stopping-time limits and terminal-velocity tests.
- Radial drift against analytic limiting cases.
- Vertical settling versus diffusion equilibrium.
- Dust mass conservation across size bins.
- Coagulation/fragmentation mass conservation.
- Pressure-bump trapping and controlled leakage.
- Gas–dust drag momentum exchange and back-reaction.
- Volatile sublimation/condensation conservation.
- N-body two-body and multi-body benchmarks.
- Pebble-capture limiting cases and convergence.
- Planet–disk torque and migration benchmarks.
- Resolution/timestep convergence in streaming-instability patches.
- Synthetic observations with radiative transfer and instrument response.

Track separately:
- Scientific uncertainty: initial conditions, material properties, turbulence, collision thresholds, chemistry, and closures.
- Numerical uncertainty: spatial/time resolution, solver error, diffusion, sampling, and convergence.
- Structural uncertainty: alternative formation mechanisms and subgrid prescriptions.
- Computational performance: CPU/GPU time, memory, storage, throughput, and scaling.

A mass-conserving model with a poor collision law is not scientifically validated. High resolution without convergence is not automatically more accurate.

## 14. Implementation sequence

1. Define disk units, coordinate conventions, state schemas, and conservation ledgers.
2. Build a 1D axisymmetric gas-disk testbed with Keplerian rotation, surface-density evolution, and thermal structure.
3. Add dust populations, stopping-time calculations, and regime-selected drag laws.
4. Verify radial drift, vertical settling, and turbulent diffusion.
5. Add mass-conservative size-bin coagulation, bouncing, fragmentation, and porosity.
6. Add volatile species and conservative vapor–ice transport.
7. Add pressure structures and dust-trap tests without assuming their origin.
8. Build local high-fidelity gas–dust testbeds for streaming-instability/collapse calibration.
9. Introduce statistical planetesimal populations and individual bodies when gravity requires.
10. Add pebble accretion, disk torques, migration, resonances, collisions, and dispersal.
11. Add synthetic observations and meteoritic/chemical validation.
12. Integrate into the wider universe simulation only after subsystem benchmarks.

## 15. Scientific safeguards

- Do not spawn planets from preset orbital templates.
- Do not guarantee every disk forms planetesimals or planets.
- Do not make all collisions stick or suppress radial drift artificially.
- Do not equate every disk ring with a planet.
- Do not assume streaming instability is inevitable or universally sufficient.
- Do not assume pebble accretion dominates every planet or system.
- Do not assume all planets migrate inward.
- Do not assign volatile/water content from distance alone.
- Do not treat synthetic observations as direct latent state.
- Do not claim Solar System reproduction before quantitative multi-observable validation.
- Do not treat a successful simulation as proof that its historical pathway uniquely occurred.

## 16. Conclusions

Protoplanetary disks turn stellar birth into planetary-system formation through coupled gas, dust, thermal, chemical, magnetic, and gravitational evolution. Seedrift should not simulate every grain in every disk. It should build a hierarchy of physically defensible models that conserve relevant quantities, expose assumptions, preserve causal history, and refine fidelity where scientific questions require it. A disk may produce a rich system, a sparse system, or no surviving planets.

## Selected references

1. Birnstiel (2024), “Dust Growth and Evolution in Protoplanetary Disks,” *Annual Review of Astronomy and Astrophysics* 62, 157–202. https://doi.org/10.1146/annurev-astro-071221-052705
2. Jacquet et al. (2024), “The Early Solar System and Its Meteoritical Witnesses,” *Space Science Reviews* 220, 78. https://doi.org/10.1007/s11214-024-01112-y
3. Huang & Bai (2025), “Dust Clumping in Outer Protoplanetary Disks: The Interplay among Four Instabilities,” *ApJL*. https://doi.org/10.3847/2041-8213/adcebb
4. Berta, Nelson & Mignone (2025), “Dusty substructures induced by planets in ALMA discs,” *MNRAS* 536, 3322–3337. https://doi.org/10.1093/mnras/stae2751
5. Bizzarro, Johansen & Dorn (2025), “The cosmochemistry of planetary systems,” *Nature Reviews Chemistry* 9, 378–396. https://doi.org/10.1038/s41570-025-00711-9
6. “Did the terrestrial planets of the solar system form by pebble accretion?” (2025), *Earth and Planetary Science Letters* 650, 119120. https://doi.org/10.1016/j.epsl.2024.119120
7. “Can close-in exoplanets form by pebble accretion?” (2025), *MNRAS* 540, 165–174. https://doi.org/10.1093/mnras/staf734
8. “Simulating the interplay between the snowline pebble flux and ongoing planet formation and migration” (2026), *MNRAS* 548. https://doi.org/10.1093/mnras/stag721
9. Öberg, Facchini & Anderson (2023), “Protoplanetary Disk Chemistry,” *Annual Review of Astronomy and Astrophysics* 61, 287–328. https://doi.org/10.1146/annurev-astro-022823-040820
10. “Smuggling unnoticed: towards a 2D view of water and dust delivery” (2025), *MNRAS* 537, 691–704. https://doi.org/10.1093/mnras/staf057
11. “Turbulence and dust fragility in protoplanetary discs” (2026), *MNRAS* 545, staf2128. https://doi.org/10.1093/mnras/staf2128
12. “Dust dynamics in disk dust traps and late planetesimal formation” (2026), *Astronomy & Astrophysics*. https://www.aanda.org/articles/aa/pdf/forth/aa59196-26.pdf
