# Seedrift Research: Planetary Electromagnetism, Magnetohydrodynamics, Plasma Physics and Electrodynamic Coupling

**Date:** 2026-12-02  
**Scope:** Comprehensive scientific research and proposed architecture only  
**Target:** Planetary interiors, dynamos, magnetospheres, ionospheres, atmospheres, surfaces, oceans, charged particles and electromagnetic sensing  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

Electromagnetism is not a single planetary feature toggle. It is a coupled family of physical processes operating across enormous ranges of scale and timescale: slow magnetic-field generation in conducting planetary interiors; magnetic induction in oceans and ionospheres; plasma interaction with solar wind and rotating magnetospheres; charged particle transport and radiation belts; ion-neutral chemistry; atmospheric electrical breakdown and lightning; dust charging; electrostatic surface processes; electromagnetic induction and sensing; and electrical transport through rocks, brines, ice, melts and biological material.

Seedrift should represent these processes with a **layered electromagnetic architecture** rather than one all-purpose field simulation:

1. **Quasi-static planetary field models** for intrinsic, crustal and externally imposed magnetic fields.
2. **Induction models** for conductive oceans, ionospheres, crusts and interior layers driven by time-varying fields.
3. **Magnetohydrodynamic (MHD) models** where conducting-fluid motion and magnetic fields interact at continuum scales.
4. **Kinetic or hybrid plasma models** where particle distributions, nonthermal populations, shocks, reconnection and finite-gyroradius effects matter.
5. **Ionospheric electrodynamics** for conductivity tensors, currents, neutral-wind dynamos, auroral coupling and atmospheric escape.
6. **Atmospheric electricity** for charge separation, electrical discharges, lightning chemistry and electrical effects on aerosols.
7. **Electrostatic surface and dust models** for grain charging, lofting, adhesion, deposition and regolith transport.
8. **Electrochemical and bioelectric models** for charge transfer, redox gradients, membranes, microbial metabolism and conductive biomaterials.
9. **Observation and inference models** that distinguish measured fields from inferred currents, conductivity, ocean properties and dynamo states.

The critical scientific safeguard is to keep electromagnetic observations and inferred structures separate from authoritative simulated physical state. A magnetometer measures a field at a sensor location; it does not directly measure an ocean, current system, interior conductivity profile or dynamo mechanism. Inversion is non-unique and must preserve uncertainty and alternative explanations.

For the existing Seedrift runtime, the appropriate near-term representation is deterministic, bounded, multi-timescale reduced-order models: body-specific magnetic field sources, local induction responses, event-driven auroral/electrical effects and explicit energy/charge bookkeeping. Full global MHD, particle-in-cell plasma, kinetic reconnection and dynamo calculations belong in offline research tiers. This document proposes research architecture; it does not claim those solvers exist in the runtime.

## 1. Domain map and physical distinctions

Electromagnetic phenomena in planetary environments include:
- Magnetic field generation by conducting fluid motion (dynamos).
- Remanent and induced crustal magnetic fields.
- External fields from stars, stellar wind, planetary magnetospheres and moons.
- Magnetic induction in conducting oceans, ionospheres, crusts and interiors.
- Electric fields, currents and conductivity in ionospheres and magnetospheres.
- Plasma transport, shocks, waves, instabilities and reconnection.
- Charged particle acceleration, trapping, precipitation and escape.
- Neutral-plasma coupling, ion-neutral drag and atmospheric chemistry.
- Dust grain charging, electrostatic lofting and surface adhesion.
- Lightning, corona, breakdown and atmospheric discharge chemistry.
- Electrical conduction and dielectric response of minerals, melts, ice, brines and biological materials.
- Electromagnetic sounding, sensor response, inverse problems and uncertainty.

These processes are related by Maxwell's equations and charge conservation, but they do not share one universal closure. A conducting planetary core, collisionless magnetospheric plasma, weakly ionized atmosphere and insulating regolith require distinct approximations.

## 2. Maxwell equations and electromagnetic field structure

In SI form, Maxwell's equations are:

- Gauss's law: \(\nabla\cdot\mathbf{E}=\rho_e/\epsilon_0\)
- Gauss's law for magnetism: \(\nabla\cdot\mathbf{B}=0\)
- Faraday's law: \(\nabla\times\mathbf{E}=-\partial_t\mathbf{B}\)
- Ampere–Maxwell law: \(\nabla\times\mathbf{B}=\mu_0\mathbf{J}+\mu_0\epsilon_0\partial_t\mathbf{E}\)

Charge continuity requires \(\partial_t\rho_e+\nabla\cdot\mathbf{J}=0\). Constitutive relations close the system, for example \(\mathbf{J}=\sigma(\mathbf{E}+\mathbf{u}\times\mathbf{B})\) in a simple moving conductor.

The divergence constraint \(\nabla\cdot\mathbf{B}=0\) is not an optional cosmetic property. Numerical magnetic monopole errors can generate unphysical forces and energy behavior. Field solvers should use compatible discretizations, constrained transport, divergence-cleaning methods or structure-preserving finite elements, with explicit residual monitoring.

## 3. Electromagnetic approximations and regime selection

Different regimes justify different equation sets:
- Electrostatic: magnetic induction is negligible over the timescale of interest.
- Magnetostatic: time variation is negligible, currents and magnetic fields are treated as steady.
- Quasi-static: displacement current is negligible but induction may remain important.
- Full Maxwell: electromagnetic wave propagation and displacement current are retained.
- Resistive MHD: conducting fluid, collisional continuum and finite electrical resistivity.
- Ideal MHD: high conductivity approximation with magnetic flux approximately frozen into fluid.
- Hall MHD / extended MHD: Hall and other non-ideal terms matter at smaller scales.
- Hybrid plasma: one species kinetic, often ions, while electrons are a fluid.
- Particle-in-cell (PIC): kinetic particle distributions and self-consistent fields are resolved.
- Test-particle: charged particles move in prescribed fields without feedback.

The correct model depends on characteristic length/time scales, collisionality, Debye length, gyroradius, inertial length, plasma beta, conductivity and flow speed. A fluid MHD approximation cannot reproduce all kinetic processes; a PIC model is too expensive for routine global planetary simulation.

## 4. Electrical material properties

Electrical response depends on:
- Electrical conductivity and resistivity.
- Permittivity and dielectric relaxation.
- Magnetic permeability and susceptibility.
- Frequency-dependent complex conductivity.
- Temperature, pressure, composition, porosity and phase.
- Grain boundaries, cracks, brines and melt fractions.
- Anisotropy and fabric.
- Chemical state, redox conditions and hydration.
- Frequency and temperature dependence.

A homogeneous conductivity constant is often insufficient. Saline liquid water, pure ice, warm ice, silicate melt, hydrated minerals, dry regolith, metallic core alloys and ionized gas occupy distinct conductivity regimes. For inverse modeling, conductivity-depth structure and geometry can trade off against one another.

## 5. Conductivity tensors and anisotropy

In magnetized plasmas, conductivity is tensorial. Parallel, perpendicular and Hall conductivities differ relative to the magnetic field. In partially ionized atmospheres, ion-neutral collisions and electron-neutral collisions alter the response. In anisotropic rocks, aligned fractures, minerals and conductive layers produce directional response.

Ionospheric electrodynamics commonly uses height-integrated Pedersen and Hall conductances for some large-scale problems. Such reductions require assumptions about vertical structure and current closure. The full tensor should be retained where vertical coupling, strong gradients or nonlocal effects matter.

## 6. Planetary dynamo theory

A planetary dynamo arises when electrically conducting fluid motion sustains magnetic fields against ohmic dissipation. The induction equation in a simple resistive MHD regime is:

\[
\partial_t\mathbf{B}=\nabla\times(\mathbf{u}\times\mathbf{B})+\eta\nabla^2\mathbf{B},\quad \nabla\cdot\mathbf{B}=0
\]

where eta is magnetic diffusivity. Dynamo action requires suitable flow, conductivity, geometry, boundary conditions and magnetic Reynolds number. The process is nonlinear: Lorentz forces feed back on the flow that generates the field.

Planetary dynamos depend on thermal and compositional convection, latent heat, phase separation, rotation, core size, electrical conductivity and mantle heat extraction. A magnetic dipole is not guaranteed by the existence of a liquid core. Dynamo histories can switch on, weaken, reverse or cease.

A 2025 review synthesizes unresolved planetary dynamo puzzles and their implications for interior evolution. The main architectural implication is that a magnetic field should be tied to a physically plausible source model and history, not assigned as a static decorative property. [Soderlund et al., 2025](https://doi.org/10.1146/annurev-earth-111523-081635).

## 7. Dynamo energy and angular momentum budgets

Dynamo power derives from available buoyancy and mechanical energy, ultimately supplied by secular cooling, latent heat, compositional buoyancy and other body-specific sources. Ohmic dissipation converts electromagnetic energy into heat. Viscous dissipation, thermal conduction and boundary-layer transport also matter.

The energy budget should track:
- Convective and buoyancy power.
- Magnetic energy storage.
- Ohmic dissipation.
- Kinetic energy.
- Lorentz-force work.
- Viscous dissipation.
- Heat flux across core boundaries.
- Latent heat and compositional energy.
- Rotational and angular momentum exchange.

Do not create a magnetic field without a source budget or sustain it indefinitely after the driving dynamo ceases unless a specified remanent/external field model explains persistence.

## 8. Magnetic field morphology and secular variation

Planetary fields can include:
- Dominant dipole.
- Tilted or offset dipole.
- Quadrupole and higher harmonics.
- Strong non-axisymmetric components.
- Crustal remanence.
- Induced fields.
- External magnetospheric fields.
- Time-varying secular variation.

A spherical-harmonic representation is useful for global fields, but high-degree structure requires adequate spatial sampling and altitude treatment. A surface field map cannot be treated as the full vector field at arbitrary altitude. Coordinate frames, body-fixed rotation, epoch and field model version must accompany every evaluation.

## 9. Remanent crustal magnetism

Rocks acquire magnetic remanence through cooling, chemical alteration or other processes. Crustal magnetic anomalies can preserve ancient dynamo states, record tectonic processes and create localized mini-magnetospheres. The signal depends on mineralogy, remanence direction, magnetization intensity, crustal thickness, burial depth and later alteration.

Mars is a key example of a body without a present global intrinsic dipole but with localized crustal magnetic anomalies. Its plasma environment couples to those anomalies and solar-wind forcing. Recent review work on Martian reconnection emphasizes that induced and crustal fields complicate the global picture. [Lin et al., 2026](https://doi.org/10.1007/s11038-026-09597-z).

## 10. Electromagnetic induction in layered planetary bodies

A time-varying external magnetic field induces currents in conductive layers. The response depends on conductivity, thickness, geometry, frequency, boundary conditions and the skin depth:

\[
\delta=\sqrt{\frac{2}{\mu\sigma\omega}}
\]

for a simple uniform conductor in the harmonic regime. Higher-frequency variations penetrate less deeply. Layered bodies require solving electromagnetic diffusion through the radial or 3D conductivity structure.

Induction can reveal conductive subsurface oceans, brines, ionospheres or melts, but inversion is non-unique. A measured induced field may combine multiple layers and external current systems. Do not directly map one magnetic perturbation to a unique ocean depth or salinity.

A 2025 review of planetary electromagnetic induction discusses applications across planets and icy moons, including the value and ambiguity of ocean sounding. [Review of Electromagnetic Induction on Planetary Bodies, 2025](https://doi.org/10.1007/s10712-025-09896-6).

## 11. Ocean worlds and time-varying plasma forcing

Europa and other icy moons orbit within strong, time-variable giant-planet magnetospheres. Their conductive oceans can generate induced magnetic fields. But the plasma interaction itself can vary with orbital position and magnetospheric current-sheet geometry, generating additional time-varying perturbations.

A 2026 Europa study finds that magnetic fields induced by time-varying plasma currents can be comparable to signals attributed to the ocean or ocean convection, and therefore must be included when interpreting magnetometer data. This is a critical caution against treating induction observations as a direct ocean measurement. [Haynes & Poppe, 2026](https://doi.org/10.1029/2026JA036129).

A 2025 Callisto study also highlights ambiguity between conductive ionosphere and subsurface ocean contributions to induction signals. [Callisto multifrequency induction study, 2025](https://doi.org/10.1029/2024AV001237).

## 12. Motional induction and ocean dynamics

Moving conductive seawater or subsurface ocean fluid through a magnetic field can induce electric currents and magnetic perturbations. The signal depends on velocity, conductivity, geometry, background field and boundary conditions. It can be small relative to other field sources and difficult to isolate.

Theoretical motional induction in Ganymede's ocean illustrates the potential connection between ocean circulation and magnetometer observables, while also emphasizing sensitivity to ocean boundary conditions and uncertain flow structure. [Motional Induction in Ganymede's Ocean, 2025](https://doi.org/10.1029/2025GL118647).

For Seedrift, ocean circulation and induction should be separate models connected by a typed velocity/conductivity exchange, not one opaque "magnetic ocean" property.

## 13. Magnetospheres and stellar-wind interaction

A magnetosphere forms when intrinsic or induced magnetic fields interact with stellar wind and plasma. Key structures include:
- Bow shock.
- Magnetosheath.
- Magnetopause.
- Magnetotail.
- Current sheets.
- Radiation belts.
- Polar cusps and auroral regions.
- Field-aligned current systems.
- Reconnection sites.

The geometry depends on magnetic moment, stellar-wind dynamic pressure, interplanetary magnetic field orientation, plasma sources, rotation, ionospheric conductance and planetary obstacles. Unmagnetized bodies can still form induced magnetospheres through interaction with conductive ionospheres and exospheres.

Venus and Mars are not magnetically featureless: their induced magnetospheres and localized crustal fields support current systems and plasma structures. A 2026 Venus study uses Venus Express observations to analyze magnetopause, magnetotail and other current systems, comparing them with Mars. [Venus induced magnetosphere current systems, 2026](https://doi.org/10.1029/2025JE009531).

## 14. Magnetopause, bow shock and magnetotail dynamics

The stellar wind is decelerated and deflected around a planetary obstacle. Shock formation depends on plasma flow and characteristic wave speeds. The magnetosheath is turbulent and compressible; magnetopause motion responds to upstream forcing and internal pressure. The magnetotail stores magnetic energy and can release it through reconnection and plasmoid dynamics.

Reduced-order runtime models can represent pressure balance, boundary location, tail orientation and event rates. Detailed shock structure, kinetic dissipation and reconnection layers require specialized plasma solvers.

## 15. Magnetic reconnection

Magnetic reconnection changes magnetic topology and converts magnetic energy into plasma kinetic energy, thermal energy and particle acceleration. It occurs in current sheets and can be collisionless or resistive. Hall physics, electron pressure tensor, electron inertia and kinetic effects may be essential at small scales.

Do not model reconnection as a generic random field flip. Its onset and rate depend on current sheet structure, upstream field, plasma beta, guide field, collisionality and boundary driving. Global MHD may need a subgrid reconnection model; kinetic simulations resolve microphysics in restricted domains.

## 16. Magnetohydrodynamics: ideal and resistive regimes

MHD couples fluid mass, momentum, energy and induction equations. The Lorentz force \(\mathbf{J}\times\mathbf{B}\) modifies momentum, while induction links fluid motion and magnetic fields. Resistive MHD includes finite conductivity; ideal MHD assumes magnetic flux freezing.

MHD is appropriate when the plasma is sufficiently collisional and scale-separated for a fluid closure. It is not automatically valid in collisionless magnetospheres, thin current sheets or Debye-scale structures.

## 17. Hall and extended MHD

Hall MHD adds the Hall term to Ohm's law, allowing ion and electron motions to differ. Extended MHD can include electron pressure, electron inertia, anisotropic transport and other non-ideal terms. These terms become important near ion scales and in reconnection or small-scale plasma structures.

An October 2026 semi-implicit finite-volume extended-MHD method demonstrates the importance of asymptotic-preserving schemes across ideal, resistive and Hall limits, while retaining constrained transport for magnetic divergence control. [Toh et al., 2026](https://doi.org/10.1016/j.jcp.2026.115126).

## 18. Kinetic plasma physics and particle-in-cell methods

Kinetic models evolve particle distribution functions or representative particles rather than only fluid moments. PIC methods deposit particle charge/current to a grid, solve fields, and advance particles. They can capture nonthermal distributions, kinetic instabilities, particle acceleration and collisionless shocks.

Challenges include numerical noise, particle count, time-step restrictions, Debye length resolution, charge conservation and disparate scales. Hybrid methods reduce cost by treating one species kinetically and another as a fluid. Test-particle approaches are cheaper but cannot capture feedback from particles to fields.

Use kinetic models only where their additional physics changes the question. Do not use PIC as a planetary-global default.

## 19. Plasma waves and instabilities

Plasma supports Alfvén, fast/slow magnetosonic, whistler, ion-cyclotron, lower-hybrid, Langmuir and other modes. Instabilities arise from anisotropic distributions, beams, velocity shear, current sheets, pressure gradients and wave-particle interactions.

These waves transport energy and momentum, scatter particles and affect auroral/radiation processes. A reduced-order simulation can represent selected wave energy reservoirs or event statistics, but should not claim to resolve kinetic wave spectra without a kinetic model.

## 20. Charged particle motion and radiation environments

Charged particles gyrate around magnetic fields, drift across field gradients and curvature, bounce between magnetic mirror points and undergo electric-field-driven motion. Radiation belts arise from trapping, acceleration, transport and loss. Particle populations vary by energy, species, pitch angle and spatial location.

Radiation environment models should account for:
- Particle species and energy spectra.
- Magnetic field geometry and time variation.
- Diffusion and radial transport.
- Wave-particle interactions.
- Atmospheric precipitation and absorption.
- Surface charging and sputtering.
- Spacecraft/sensor exposure where relevant.

A single scalar radiation level is useful as a gameplay hazard summary, not a physical particle distribution.

## 21. Ionosphere and thermosphere electrodynamics

Solar EUV, particle precipitation, chemistry and transport produce ionized atmospheric layers. Conductivity depends on altitude, composition, neutral density, magnetic field and collision frequencies. Electric fields drive currents; neutral winds can drive dynamo currents; plasma motion feeds back through ion-neutral drag.

Ionospheric electrodynamics couples:
- Electron and ion production/loss.
- Ambipolar diffusion and transport.
- Pedersen/Hall conductivity.
- Field-aligned currents.
- Neutral winds and atmospheric tides.
- Magnetospheric forcing.
- Joule heating and auroral energy deposition.

Fast planetary rotation can change the balance between neutral-wind dynamos and magnetospheric forcing. A 2026 study shows that closed-field polar-cap conditions can yield a one-cell convection pattern under neutral-wind dynamo forcing, differing from the familiar solar-wind-driven two-cell pattern. [Planetary rotation effects on ionospheric electrodynamics, 2026](https://doi.org/10.1029/2026JE010060).

## 22. Atmospheric escape and plasma-neutral coupling

Atmospheric escape includes thermal, photochemical, sputtering, ion pickup and polar wind processes. Stellar wind interaction can remove ions from an induced or intrinsic magnetosphere. Neutral exospheres provide source populations through ionization and charge exchange.

Coupling requires neutral density, ionization rates, charge exchange, ion-neutral collisions, electric fields and magnetic geometry. Escape changes atmospheric mass and composition over geological timescales; event-scale plasma interaction should feed a slower atmospheric evolution ledger.

## 23. Auroras and particle precipitation

Auroras occur when energetic particles deposit energy in atmospheres. Emission depends on particle energy, species, atmospheric composition, collision cross sections and altitude. Auroral currents and particle precipitation heat and ionize the upper atmosphere, changing conductivity and chemistry.

Different planets produce different auroral mechanisms and geometries. A visual aurora effect should be driven by an underlying event state: particle precipitation, field topology, atmospheric species and energy deposition. Do not equate visual brightness with a directly measured global energy flux without calibration.

## 24. Lightning and atmospheric electrical breakdown

Lightning requires charge separation and an electric field sufficient for discharge under local gas density, composition, humidity, aerosol and pressure conditions. Earth thunderstorm microphysics is not universally applicable to methane clouds, sulfuric-acid clouds, CO2 atmospheres or dust storms.

Represent:
- Charge generation and separation.
- Conductivity and dielectric relaxation.
- Breakdown threshold and streamer development.
- Discharge channel and energy release.
- Chemical production (e.g. nitrogen oxides on Earth).
- Electromagnetic pulse and acoustic shock.
- Radiative and thermal effects.

A 2026 review examines lightning's effects on atmospheric constituents and chemistry, reinforcing that lightning is a chemical as well as electrical process. [Allen & Huntrieser, 2026](https://doi.org/10.1029/2026JD046484).

For runtime, a stochastic but physically constrained discharge event model can be appropriate, provided energy, chemistry and event provenance are tracked.

## 25. Dust charging and electrostatic surface processes

Dust grains acquire charge through plasma collection, photoelectric emission, secondary electron emission, triboelectric contact and chemical processes. Charging affects grain adhesion, aggregation, lofting, transport and sensor contamination. Low gravity and weak atmospheres can make electrostatic forces significant relative to weight.

A grain-level model may track charge-to-mass ratio, size, material, illumination, plasma environment and local electric field. For large populations, use distribution or parcel models. Do not apply a universal charge sign or lofting threshold to all planetary environments.

## 26. Dielectric breakdown, surface charging and regolith

Insulating surfaces can accumulate charge under particle precipitation, photoemission, contact electrification and plasma exposure. Differential charging can cause local electric fields, discharge and dust movement. Regolith conductivity depends on temperature, composition, porosity, irradiation and contact networks.

Lunar and airless-body surface processes require different assumptions from dense atmospheric weather. Near-surface plasma sheaths and photoelectron layers can influence charging. Runtime representations can combine local illumination, plasma exposure, material properties and dust mobility into bounded hazard states.

## 27. Electrochemistry and conductive geochemistry

Electrochemical gradients connect electron donors and acceptors through redox reactions, mineral surfaces, conductive fluids and membranes. Electrical currents can arise from corrosion, galvanic couples, mineral semiconductors, hydrothermal gradients and microbial metabolism.

The electrochemical model should distinguish:
- Electron transfer.
- Ionic conduction.
- Redox reaction kinetics.
- Electrode/mineral surface processes.
- Charge neutrality and electroneutral approximations.
- Diffusion and migration.
- Double-layer capacitance.
- pH and redox potential.
- Energy conservation and chemical free energy.

Not every chemical reaction needs an explicit electromagnetic field solve. Use electrochemical potential and charge-transfer kinetics when those are the controlling physics; reserve full Maxwell coupling for cases where field structure matters.

## 28. Bioelectricity and biological electromagnetic interactions

Cells maintain membrane potentials through ion gradients, channels and pumps. Excitable tissues propagate electrical signals; microbial communities can exchange electrons through conductive structures or redox-active molecules; electroactive biofilms interact with mineral surfaces and environmental gradients.

These processes connect to Seedrift's prior membrane biophysics, microbial ecology and bioenergetics research. Keep biological electrical state at appropriate scales: membrane models for cellular processes, tissue-level conduction for larger structures, and ecological redox/electron-transfer models for communities. Do not infer organism behavior directly from a macroscopic electric field without a mechanistic pathway.

## 29. Electromagnetic effects on materials and planetary geology

Electromagnetic fields can interact with conductive magma, metallic cores, saline fluids, hydrated minerals and electrically active fractures. Induction heating can occur where time-varying fields drive currents; Joule heating converts electrical energy into heat. Magnetic forces can influence conducting flows when Lorentz forces are significant.

Potential processes:
- Induction heating in conductive layers.
- Electrical conductivity changes during melting or hydration.
- Electrokinetic effects in fluid-saturated porous rock.
- Streaming potentials from fluid flow through charged pore surfaces.
- Seismoelectric coupling during deformation and wave propagation.
- Electromagnetic signatures of fractures and hydrothermal systems.
- Conductive mineral networks and redox gradients.

These effects are often subtle and require careful scaling. Avoid inventing large gameplay effects from weak physical couplings.

## 30. Electromagnetic sensing and geophysical observables

Sensors measure different quantities:
- Magnetometers: magnetic vector and time variation.
- Electric-field probes: electric potential/field.
- Langmuir probes: plasma density/temperature under instrument assumptions.
- Plasma analyzers: particle energy and direction distributions.
- Radio receivers: wave spectra and emissions.
- Induction coils: time-varying magnetic fields.
- Electromagnetic sounding instruments: induced responses to controlled or natural sources.
- Electric conductivity probes: local material response.

Instrument response, calibration, coordinate frame, bandwidth, saturation, noise, platform contamination and sampling geometry matter. A field observation is not equivalent to a reconstructed global current system.

## 31. Inverse problems and identifiability

Electromagnetic inversion can estimate conductivity structure, source currents, field geometry, ocean thickness or plasma parameters. These estimates are often non-unique. Different combinations of external source, interior conductivity, geometry and instrument effects can produce similar observations.

Preserve:
- Raw observations and calibration.
- Source/forcing model.
- Forward solver version.
- Parameter priors and bounds.
- Regularization and objective function.
- Posterior uncertainty and parameter correlations.
- Alternative model families.
- Resolution/sensitivity analysis.
- Data gaps and contamination flags.

The 2025 planetary induction review and 2026 Europa time-variable plasma study both illustrate the danger of interpreting induction signals without modeling the external source and plasma interaction.

## 32. Numerical methods for MHD and Maxwell systems

Method families include:
- Finite volume Godunov schemes for conservative MHD shocks.
- Constrained transport (CT) for maintaining discrete magnetic divergence.
- Divergence cleaning (hyperbolic/parabolic or projection).
- Compatible finite elements and discrete de Rham complexes.
- Finite difference staggered grids.
- Spectral and pseudo-spectral methods for smooth periodic domains.
- Particle-in-cell for kinetic plasma.
- Hybrid particle-fluid methods.
- Semi-implicit and asymptotic-preserving methods for stiff regimes.
- Meshless methods with divergence control.

A 2025 comparison of hyperbolic Maxwell and constrained-transport approaches reports different performance characteristics across conductivity regimes, emphasizing that method selection depends on the physical limit and discrete divergence behavior. [Comparative MHD numerical methods, 2025](https://doi.org/10.1016/j.compfluid.2025.106697).

## 33. Magnetic divergence control and conservation

Magnetic divergence errors can cause nonphysical forces and instability. Constrained transport preserves a discrete divergence constraint through compatible flux updates. Divergence cleaning propagates or damps error but does not make all discretizations equivalent. Structure-preserving finite-element approaches can enforce divergence constraints in compatible spaces.

A 2025 thermally coupled MHD scheme demonstrates exactly divergence-free velocity and magnetic approximations in its formulation. This supports making divergence control an explicit solver requirement, not an afterthought. [Structure-preserving thermally coupled MHD, 2025](https://doi.org/10.1016/j.cnsns.2025.108725).

## 34. Stiffness, disparate scales and solver scheduling

Electromagnetic systems can contain fast light waves, plasma frequencies, gyrofrequencies, ion-neutral collision times and slow dynamo evolution. Explicit time steps may be constrained by the fastest mode even when the target phenomenon evolves slowly.

Use:
- Quasi-static reductions when wave propagation is irrelevant.
- Implicit or semi-implicit solvers for stiff diffusion/coupling.
- Subcycling where fast subsystems must be resolved.
- Asymptotic-preserving schemes across limiting regimes.
- Reduced-order closures for slow planetary evolution.
- Domain decomposition for localized kinetic regions.
- Conservative exchange between different temporal resolutions.

Every model should declare its timescale and update cadence. Do not let a fast plasma solver silently force the entire planetary ecology simulation to its timestep.

## 35. Planetary comparative cases

**Mercury:** strong intrinsic field for its size, compressed magnetosphere, solar-wind interaction and unusual core/mantle structure.

**Venus:** no present Earth-like intrinsic dipole; induced magnetosphere, ionosphere and solar-wind interaction shape atmospheric escape and current systems.

**Earth:** active dynamo, magnetosphere, ionosphere, auroral currents, lightning and strong coupling among atmosphere, ocean and interior.

**Mars:** no global present dynamo, ancient crustal remanence, induced magnetosphere, ion escape and complex reconnection.

**Moon:** weak localized crustal magnetic anomalies, airless surface charging, plasma interaction and dust electrostatics.

**Jupiter:** powerful intrinsic magnetic field, rapidly rotating magnetosphere, intense radiation belts, moon-plasma interactions and auroral processes.

**Saturn:** intrinsic dynamo, rotating magnetosphere, rings and moons as plasma sources/sinks, auroral coupling.

**Uranus and Neptune:** strongly tilted and offset magnetic geometries, complex rotational modulation and uncertain internal dynamo structures.

**Io:** volcanic gas/plasma source, strong interaction with Jupiter's magnetosphere and electrodynamic coupling to the Jovian system.

**Europa:** induced ocean response, time-variable plasma forcing, possible ocean motional induction and complex external-source contamination.

**Ganymede:** intrinsic mini-magnetosphere inside Jupiter's magnetosphere, induced ocean response and possible ocean-flow magnetic signatures.

**Callisto:** induction observations with ionosphere/ocean ambiguity and weaker plasma interaction than Europa.

**Enceladus:** plume-derived neutral and ion populations, Saturnian magnetospheric interaction and conductive ocean hypotheses.

**Titan:** dense neutral atmosphere, ionosphere, methane chemistry and magnetospheric/solar-wind interaction that varies with Saturn's environment.

**Small bodies:** generally weak gravity and no global dynamo, but local remanence, charging, solar-wind interaction and plasma effects can matter.

## 36. Coupling graph and causal direction

A planetary electromagnetic system may include:
- Interior convection → dynamo field.
- Dynamo field + stellar wind → magnetosphere.
- Magnetosphere → particle precipitation and currents.
- Ionosphere ↔ neutral winds and chemistry.
- Plasma forcing ↔ ocean induction.
- Surface illumination/plasma → dust charging.
- Electrical discharge → atmospheric chemistry and acoustic/radiative event.
- Fluid motion + conductivity + magnetic field → motional induction.
- Conductive material + time-varying field → Joule heating.
- Observations → inference, not direct physical mutation.

Represent causal direction and timescale explicitly. A field estimate should not automatically update the physical dynamo; an assimilation workflow may produce a separate inferred state with provenance.

## 37. Proposed Seedrift logical services

1. ElectromagneticDomainRegistry — coordinate frames, domains, material and boundary ownership.
2. PlanetaryMagneticFieldService — intrinsic, remanent, induced and external field components.
3. DynamoEvolutionService — slow interior field generation and history.
4. MagneticHarmonicModel — body-specific field representation and altitude evaluation.
5. ConductivityMaterialRegistry — tensor, frequency, temperature and phase-dependent properties.
6. ElectromagneticInductionService — layered and 3D conductive response.
7. OceanMotionalInductionService — flow-driven ocean signal.
8. MagnetosphereBoundaryService — bow shock, magnetopause and tail reduced models.
9. StellarWindForcingService — upstream plasma and field boundary conditions.
10. MagnetohydrodynamicsService — continuum conducting-fluid dynamics.
11. ExtendedMHDService — Hall and non-ideal corrections for research tier.
12. KineticPlasmaService — PIC/hybrid/test-particle research workflows.
13. MagneticReconnectionService — localized reconnection models/closures.
14. PlasmaWaveService — wave modes and reduced wave-energy transport.
15. ChargedParticleTransportService — trapped, precipitating and escaping populations.
16. IonosphericElectrodynamicsService — conductivity, currents and neutral-wind dynamo.
17. AtmosphericEscapeService — ion pickup, sputtering and escape budgets.
18. AuroraEnergyDepositionService — particle precipitation and atmospheric response.
19. AtmosphericDischargeService — lightning and breakdown events.
20. DustChargingService — particle charging and electrostatic transport.
21. SurfaceChargingService — dielectric charging and regolith response.
22. ElectrochemicalTransportService — ionic/electronic conduction and redox.
23. BioelectricCouplingService — membrane/tissue/community electrical processes.
24. ElectromagneticSensorService — instrument response and synthetic observations.
25. ElectromagneticObservationOperatorRegistry — measurement-to-model operators.
26. ElectromagneticInferenceService — inversion, uncertainty and alternatives.
27. FieldEnergyLedger — magnetic, electric, kinetic, thermal and chemical energy accounting.
28. ChargeCurrentLedger — charge conservation and current closure.
29. MultiRateElectrodynamicsScheduler — deterministic temporal hierarchy.
30. ElectromagneticArchiveService — model, observation and provenance records.
31. PlasmaResourceGovernor — bounded kinetic domains, particle count and solver budgets.
32. ElectromagneticBenchmarkRegistry — analytic, numerical and mission comparison cases.

These are logical capabilities, not a recommendation to create 32 autoloads. Prefer a small number of managers and data resources with clear ownership.

## 38. Data contracts

**Field source:** source_id, body_id, source_type (intrinsic/remanent/induced/external), epoch, coordinate_frame, harmonic/model representation, uncertainty, validity domain, version and provenance.

**Field sample:** position, altitude, epoch, frame, magnetic_vector, electric_vector (if available), source_contributions, uncertainty, interpolation_method and provenance.

**Conductive material:** material_id, composition, phase, conductivity_tensor, frequency_range, temperature_range, pressure_range, permittivity, permeability, anisotropy, source and uncertainty.

**Plasma state:** domain_id, epoch, species, density, temperature, bulk_velocity, distribution_model, pressure_tensor, magnetic_field, electric_field, collision_rates, charge_state and provenance.

**Current system:** current_id, domain_id, current_density, integrated_current, carrier_species, closure_path, epoch, uncertainty and source model.

**Induction response:** forcing_id, layer_model, conductivity_profile, geometry, frequency_components, induced_field, phase/amplitude response, uncertainty, solver version and provenance.

**Discharge event:** event_id, location, time, trigger regime, charge/energy estimate, channel properties, chemistry products, acoustic/radiative effects and confidence.

**Particle population:** species, energy distribution, pitch-angle distribution, charge, spatial support, source/loss terms, uncertainty and update epoch.

**Observation:** instrument_id, measurement_type, raw_value, unit, frame, timestamp, bandwidth, calibration, noise, saturation/quality flags, platform state and raw-data lineage.

**Inference product:** target parameters, posterior/ensemble, prior, forward model, residual, resolution, parameter covariance, alternative hypotheses, quality and provenance.

Every contract must state units, coordinate frame, epoch, missingness, precision and validity range.

## 39. Conservation and coupling safeguards

1. Preserve \(\nabla\cdot\mathbf{B}=0\) to the declared discrete tolerance.
2. Enforce charge continuity or quantify closure residuals.
3. Maintain consistent current sign conventions.
4. Account for displacement current when the approximation requires it.
5. Declare whether a solver is electrostatic, quasi-static, MHD, extended-MHD or kinetic.
6. Do not use ideal MHD where non-ideal terms control the process.
7. Do not use MHD for collisionless kinetic-scale phenomena without a closure.
8. Track electromagnetic energy and Poynting flux.
9. Account for Joule heating once.
10. Account for Lorentz-force work in fluid energy.
11. Keep magnetic field source components separately identifiable.
12. Do not equate a measured field with a unique interior model.
13. Include external plasma-current contributions in ocean induction analysis.
14. Preserve conductivity uncertainty and frequency dependence.
15. Do not assume all ice or brine has the same conductivity.
16. Do not assume all planetary cores sustain dynamos.
17. Preserve remanent crustal field separately from active dynamo field.
18. Use body-specific magnetic geometry and rotation.
19. Track stellar-wind forcing and upstream uncertainty.
20. Preserve ionospheric current closure and boundary conditions.
21. Couple neutral winds and ion drag where relevant.
22. Track particle energy, species and pitch angle where radiation effects matter.
23. Account for particle precipitation energy deposition.
24. Track atmospheric escape as mass and species loss.
25. Avoid applying Earth lightning thresholds to alien atmospheres.
26. Couple discharge energy to chemistry and acoustic/radiative events.
27. Track dust charge distribution and material properties.
28. Avoid universal electrostatic lofting thresholds.
29. Distinguish electrochemical charge transport from full electromagnetic wave dynamics.
30. Preserve biological membrane potential and ion budgets separately from bulk fields.
31. Keep sensor observations distinct from inferred current or conductivity fields.
32. Preserve calibration, bandwidth and platform contamination.
33. Bound kinetic particle count, mesh size and solver time.
34. Use compatible divergence-control methods.
35. Monitor positivity of density, pressure and particle distributions.
36. Declare timestep restrictions and subcycling.
37. Avoid aliasing fast electromagnetic dynamics into slow simulation steps.
38. Preserve field and coordinate-frame transformations.
39. Do not silently extrapolate conductivity beyond calibrated range.
40. Keep reduced-order field models within documented validity.
41. Track uncertainty in external field and source current models.
42. Preserve energy and charge across multi-rate domain exchanges.
43. Do not promote inferred states to authoritative physical state without an explicit assimilation action.
44. Version field harmonics, material tables, plasma closures and solver configurations.
45. Preserve raw observation lineage and alternative inversions.
46. Do not claim a full MHD, PIC or dynamo solver exists in current Seedrift.
47. Keep rendering aurora/lightning separate from physical event and energy state.
48. Distinguish model verification from mission-data validation.
49. Ensure numerical divergence cleaning does not hide persistent physical inconsistency.
50. Track current closure through domain boundaries.
51. Treat stochastic event models as probabilistic approximations, not resolved microphysics.
52. Preserve body-specific assumptions for unmagnetized and weakly magnetized objects.

## 40. Integrated scenarios

1. A rotating conducting core sustains a dipole dynamo as secular cooling changes.
2. Dynamo power falls below sustainable threshold and the intrinsic field decays.
3. Crustal remanent anomalies form localized mini-magnetospheres on an otherwise weakly magnetized planet.
4. Solar-wind pressure compresses a magnetosphere and shifts its magnetopause.
5. An induced magnetosphere forms around a conductive ionosphere without a global intrinsic dipole.
6. Magnetic reconnection releases stored tail energy and accelerates particles.
7. A fast-rotating giant planet develops rotation-dominated ionospheric convection.
8. Auroral particle precipitation changes upper-atmosphere ionization and chemistry.
9. Europa's time-varying plasma-current field contaminates an ocean induction signal.
10. Callisto's ionosphere and ocean produce competing induction responses.
11. Ganymede's ocean flow generates a weak motional induction signature inside its intrinsic magnetosphere.
12. A hydrothermal brine layer changes the conductive profile of an icy moon.
13. Charged dust grains loft from an airless body's surface under plasma and illumination forcing.
14. A dust storm develops triboelectric charging and electrical discharge.
15. A methane-cloud atmosphere produces electrical events with chemistry distinct from terrestrial lightning.
16. Volcanic plume ions interact with a giant-planet magnetosphere.
17. Atmospheric escape changes composition over geological time under stellar-wind forcing.
18. A plasma wave scatters energetic particles into a planetary atmosphere.
19. A conductive magma body experiences induction heating under a time-varying external field.
20. Fracture fluid flow generates a seismoelectric potential observable at a surface electrode.
21. A microbial electroactive biofilm couples redox chemistry to mineral conduction.
22. A magnetometer observation is correctly interpreted as a mixture of external, plasma and induced sources.
23. A sensor saturation event is flagged and excluded from an inversion without discarding raw data.
24. A kinetic reconnection subdomain exchanges conservative boundary fluxes with a global MHD model.
25. A solver fails a magnetic-divergence tolerance and the run is marked scientifically invalid.
26. A reduced-order auroral event model produces a bounded energy deposition and chemistry response without resolving kinetic particles.

## 41. Resource tiers and implementation dependency order

**Tier 0 — Existing or simple deterministic runtime:** body-specific analytic magnetic fields, event-driven radiation/aurora hazards and coarse electrical event representations. No full MHD assumed.

**Tier 1 — Reduced-order electrodynamics:** magnetic harmonic resources, conductivity profiles, induction response tables, charged-dust rules and explicit energy/charge accounting.

**Tier 2 — Bounded continuum solvers:** quasi-static induction, simplified ionospheric current systems, reduced MHD or localized resistive-MHD domains.

**Tier 3 — Research plasma physics:** Hall/extended MHD, kinetic/hybrid/PIC domains, reconnection, particle transport and coupled atmosphere-plasma chemistry.

**Tier 4 — Planetary HPC research:** global dynamo evolution, global magnetosphere-ionosphere coupling, multi-species kinetic models, ensemble induction inversion and long-term atmospheric escape.

Recommended dependency order:
1. Define coordinate frames, epochs, units and field source types.
2. Define conductivity/material property data and validity ranges.
3. Implement field-source superposition and provenance.
4. Add induction forward models with uncertainty.
5. Establish charge/current and electromagnetic energy ledgers.
6. Add observation operators and sensor response.
7. Add reduced-order magnetosphere/ionosphere coupling.
8. Add auroral and discharge event models with energy/chemistry exchange.
9. Add charged dust and surface charging.
10. Add bounded MHD or induction solvers for one well-defined domain.
11. Add multi-rate coupling and conservative exchange.
12. Add offline kinetic plasma and reconnection experiments.
13. Add planetary dynamo and long-term field evolution.
14. Integrate observations and inference with the existing digital-twin provenance architecture.

## 42. Evaluation plan (not performed)

When implementation is explicitly authorized, evaluate:
- Analytic dipole and multipole field accuracy.
- Coordinate-frame and rotating-body transformations.
- Induction in a uniform conducting sphere and layered shell.
- Frequency response and skin-depth convergence.
- Charge conservation and current closure.
- Magnetic divergence control and energy behavior.
- MHD shock tube and Alfvén wave benchmarks.
- Reconnection benchmark sensitivity to closure.
- Plasma particle orbit and gyro-motion.
- Ionospheric conductance and current closure.
- Particle precipitation energy deposition.
- Atmospheric escape mass balance.
- Dust charging and force-balance thresholds.
- Discharge energy/chemistry budget.
- Sensor transfer function, calibration and noise.
- Inversion identifiability and uncertainty coverage.
- Multi-rate coupling stability and reproducibility.
- Resource ceilings and deterministic scheduling.

This is a proposed evaluation plan only. No tests, audits, benchmarks or runtime validations are claimed.

## 43. Open research questions

- Which bodies require dynamic dynamo evolution versus static field histories?
- What is the minimum useful conductivity profile resolution for ocean-world induction?
- How should external plasma-current uncertainty be represented in ocean inversions?
- Which magnetosphere processes can be reduced to event-driven runtime models?
- What plasma regimes justify MHD, Hall MHD, hybrid or PIC?
- How should ionosphere-neutral coupling vary with rotation and atmospheric composition?
- Which charged-dust processes matter at Seedrift's gameplay scale?
- How should lightning chemistry be generalized to non-Earth atmospheres?
- Which electrokinetic effects in porous rocks are strong enough to warrant explicit modeling?
- How should electromagnetic energy and charge ledgers interact with existing thermal, chemical and fluid budgets?
- What is the right balance between physical state and inferred magnetic observations?
- Which mission datasets can constrain model parameters without overclaiming uniqueness?

## 44. Selected scientific references

1. Soderlund, K. M., Stanley, S., Cao, H., Calkins, M. A., & Browning, M. K. (2025). **Puzzles in Planetary Dynamos: Implications for Planetary Interiors.** *Annual Review of Earth and Planetary Sciences*, 53, 305–337. https://doi.org/10.1146/annurev-earth-111523-081635
2. **A Review of Electromagnetic Induction on Planetary Bodies.** (2025). *Surveys in Geophysics*. https://doi.org/10.1007/s10712-025-09896-6
3. Haynes, C. M., & Poppe, A. R. (2026). **Induction Signals From Europa's Subsurface Ocean: Contributions of Time Variations in the Plasma Interaction.** *Journal of Geophysical Research: Space Physics*. https://doi.org/10.1029/2026JA036129
4. **Stronger Evidence of a Subsurface Ocean Within Callisto From a Multifrequency Investigation of Its Induced Magnetic Field.** (2025). *AGU Advances*. https://doi.org/10.1029/2024AV001237
5. **Motional Induction in Ganymede's Ocean.** (2025). *Geophysical Research Letters*. https://doi.org/10.1029/2025GL118647
6. Lin, R., Huang, S., Jiang, K., Xiong, Q., & Wang, Y. (2026). **Recent advances in magnetic reconnection in Mars’ space environment.** *Discover Space*, 130, 17. https://doi.org/10.1007/s11038-026-09597-z
7. **New Insights Into the Current Systems in the Venusian Induced Magnetosphere.** (2026). *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2025JE009531
8. **Planetary Rotation Effects on Ionospheric Electrodynamics With Closed-Field, Magnetospherically Unforced Polar Caps.** (2026). *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2026JE010060
9. Allen, D. J., & Huntrieser, H. (2026). **The Role of Lightning in Atmospheric Chemistry.** *Journal of Geophysical Research: Atmospheres*. https://doi.org/10.1029/2026JD046484
10. Toh, Y. H., Dolence, J., & Duraisamy, K. (2026). **Asymptotic-preserving semi-implicit finite volume scheme for extended magnetohydrodynamics.** *Journal of Computational Physics*. https://doi.org/10.1016/j.jcp.2026.115126
11. **Comparative analysis of the hyperbolic Maxwell equations and constrained transport methods in magnetohydrodynamics simulations.** (2025). *Computers & Fluids*, 299, 106697. https://doi.org/10.1016/j.compfluid.2025.106697
12. **Dual-robust divergence-free and efficiently decoupled scheme for three-dimensional thermally coupled magnetohydrodynamic systems.** (2025). *Communications in Nonlinear Science and Numerical Simulation*, 145, 108725. https://doi.org/10.1016/j.cnsns.2025.108725

## Final recommendation

Seedrift should adopt a **source-aware, multi-regime electromagnetic architecture**. Keep intrinsic, remanent, induced and external fields separately represented; use appropriate quasi-static, MHD or kinetic methods according to physical regime; couple plasma, ionosphere, neutral atmosphere, conductive oceans and surfaces through explicit current, charge, mass and energy exchanges; and preserve uncertainty in every observation-derived inference.

The most important ocean-world lesson is that an induction signal is not an unambiguous ocean detector unless time-variable plasma forcing, ionospheric conductivity, geometry and alternative sources are included. The most important numerical lesson is that magnetic divergence, charge closure and energy accounting are core correctness constraints.

**Research-only status:** This document contains scientific research and proposed architecture. It does not claim the described solvers or services have been implemented. No runtime code was changed and no tests, audits, benchmarks or validations were performed.
