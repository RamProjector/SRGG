# Seedrift Research: Evolutionary Biomechanics, Locomotion and Sensorimotor Co-evolution

**Date:** 2026-12-02  
**Scope:** Research synthesis and proposed architecture only. No new locomotion, muscle, skeletal, gait-learning, or biomechanical runtime system is claimed implemented.

## Executive synthesis

Animal movement emerges from anatomy, muscle properties, elastic tissues, neural commands, sensory feedback, body mass distribution, and the surrounding medium. The nervous system does not simply issue positions to a passive machine. Muscles and tendons store and return energy; compliant bodies interact with ground and water; contact timing changes stability; and sensory feedback modifies future movement. Some fast mechanical responses occur through intrinsic tissue properties before neural feedback could react.

For Seedrift, this implies a hierarchy of physical capability rather than a collection of arbitrary movement multipliers. A species' locomotion should emerge from body plan and mass distribution; available actuators and their force, speed, range and fatigue properties; skeletal and soft-tissue constraints; contact geometry and environmental mechanics; sensory access to body state and external perturbations; control strategy and learned adaptation; and energetic, thermal and material costs.

A credible game simulation does not need a full finite-element animal or computational fluid dynamics solver. It needs a small set of mechanics that preserve causal relationships and make species differ in meaningful, explainable ways.

## 1. Muscle mechanics: force, length, velocity and activation

Skeletal muscle force depends on activation, muscle length, contraction velocity, architecture, and history. The classic force–length relation describes how active force varies with sarcomere length; the force–velocity relation describes the reduction in concentric force as shortening speed increases. Eccentric contractions can produce greater force than isometric or concentric conditions, with history-dependent effects. Comparative muscle physiology cautions against treating these curves as identical across species or muscle types.

A simplified Hill-type contractile relation is:

\[
(F+a)(v+b)=(F_0+a)b
\]

where F is force, v is shortening velocity, F0 is isometric force, and a,b are empirical parameters. This is a phenomenological approximation, not a universal microscopic law.

A bounded muscle model can factor force as:

\[
F_m = F_{max}\,A\,f_l(l)\,f_v(v)\,f_{history}\,f_{fatigue}
\]

where activation A is in [0,1], f_l is force–length scaling, f_v is force–velocity scaling, and the remaining terms capture history and fatigue.

**Seedrift implication:** do not let a creature accelerate indefinitely at fixed maximum speed. Force limits acceleration; shortening velocity limits force; muscle length and joint range limit reachable poses; fatigue reduces sustainable output. Even a coarse model can make a heavy grazer, agile hunter, and burrowing creature move differently.

## 2. Tendons and elastic energy storage

Tendons and other elastic structures can store energy during one part of a movement and return it later. Elastic recoil can reduce active muscle work, improve running economy, and shape cyclic movement. The benefit depends on tendon stiffness, strain, loading rate, attachment geometry, and timing of energy return. Too much compliance can destabilize or delay force transmission; too little can increase peak loads and reduce energy storage.

A simple linear tendon approximation is:

\[
F_t = k_t\,\Delta L
\]

with stored elastic energy:

\[
E_t = \frac{1}{2}k_t(\Delta L)^2
\]

Real tendon behavior is nonlinear, viscoelastic, and history-dependent. A Kelvin–Voigt approximation can include damping:

\[
F_t = k_t\Delta L + c_t\frac{d\Delta L}{dt}
\]

Distinguish active muscle work from passive elastic return; bound tendon strain; use damping or hysteresis so stored energy is not returned perfectly; let tendon stiffness influence gait, acceleration, jump height, and impact loading. Do not apply a generic spring bonus independently of anatomy and contact timing.

## 3. Skeleton, joints, leverage and material failure

A limb is a linkage with joint limits, moment arms, and load-bearing structures. Joint torque is approximately:

\[
\tau = r_\perp F
\]

where r_perp is the perpendicular moment arm. Increasing a muscle's moment arm increases torque for a given force but can change contraction excursion and shortening speed. Limb proportions therefore create trade-offs among force, speed, range, and stability.

Bones are composite structures with geometry-dependent stiffness and strength. Bending stress scales with applied moment and section geometry; buckling can limit long slender supports. Repeated loading can accumulate fatigue damage even when no single impact exceeds static strength.

For a simplified beam:

\[
\sigma = \frac{M y}{I}
\]

where M is bending moment, y distance from the neutral axis, and I second moment of area. This is not a full model of anisotropic living bone.

**Seedrift implication:** phenotype should include limb length, joint range, lever arms, support cross-section, and body mass distribution. Large body size cannot be achieved by scaling mass alone; supporting structures and muscle capacity must also change. Damage and fatigue should be risk-based, not inevitable from every normal step.

## 4. Ground contact, friction and locomotor stability

Grounded locomotion depends on normal force, tangential force, contact timing, surface compliance, and friction. A Coulomb friction bound is:

\[
|F_t|\leq \mu F_n
\]

where mu is friction coefficient. If demanded tangential force exceeds the available bound, the foot slips. Real biological contact also involves deformation, adhesion, granular interlocking, claws, pads, and rate-dependent friction.

The center of mass and support geometry affect balance. Static support-polygon reasoning is useful for slow movement, but dynamic locomotion requires momentum and contact timing. Foot placement can correct disturbances across species: a step is not only propulsion, it is also a control action that restores stability.

A simplified inverted-pendulum capture point is:

\[
x_{cp}=x+\frac{v}{\sqrt{g/l}}
\]

where x and v are horizontal center-of-mass position and velocity, g gravity, and l an effective pendulum length. This is an approximation for particular legged dynamics, not a universal animal balance law.

**Seedrift implication:** traction and stable foot placement should respond to terrain, slope, speed, and body state. A creature may widen its stance, shorten steps, slow down, or choose another route when footing is poor. Collision contact alone does not guarantee locomotor stability.

## 5. Gait transitions and viability

Walking, trotting, bounding, galloping, hopping, slithering, and swimming are not merely animation labels. They are patterns of contact, body motion, and energy transfer. Gait choice can depend on speed, body size, terrain, stability, energetic cost, and risk of falling. Research on agile quadrupeds shows that gait transitions can emerge from viability constraints on challenging terrain, not only from a fixed energy-optimal speed threshold.

A practical gait controller can select among a small number of feasible modes using a cost:

\[
J(g)=w_E E(g)+w_R R(g)+w_S S(g)+w_T T(g)
\]

where E is energy cost, R instability/fall risk, S structural stress, T travel time, and weights vary with internal state and task. The feasible set is constrained by morphology, traction, terrain and speed.

Use gait envelopes rather than one hard-coded speed switch. A damaged or fatigued animal should shift its feasible gait set. Slopes, loose ground, water depth, and obstacles should alter gait selection. Different species can use distinct gait families without requiring every possible joint to be simulated. Keep animation synchronized to physical phase and contact, not vice versa.

## 6. Aquatic locomotion and fluid–structure interaction

Swimming emerges from interaction among body waves, fins, muscle activation, and surrounding fluid. Body stiffness and fin shape influence thrust, maneuverability, stability, and efficiency. Undulatory swimmers generate traveling body waves; different body/fin contributions create different locomotor modes. Station-holding, acceleration, escape, feeding and steady cruising can have very different kinematics and energetic costs.

Useful dimensionless quantities include Reynolds number:

\[
Re=\frac{\rho U L}{\mu}
\]

and Strouhal number:

\[
St=\frac{fA}{U}
\]

where rho is fluid density, U characteristic speed, L body length, mu dynamic viscosity, f oscillation frequency and A characteristic lateral amplitude. These numbers help identify flow regimes and compare locomotion, but they do not independently determine performance.

A full fluid solver is unnecessary for most creatures. A reduced model can use medium density and viscosity; body/fin projected area; drag scaling with speed; thrust from cyclic body/appendage motion; buoyancy and displaced volume; added-mass/inertial effects where important; flow/current exposure; and turn-rate/stability constraints.

**Seedrift implication:** aquatic locomotion should not be ground locomotion with gravity disabled. Water changes resistance, buoyancy, turning, propulsion, oxygen demand and thermal exchange. Swimming species should have morphology-specific thrust and maneuverability profiles.

## 7. Flight and aerial locomotion

Flight requires enough lift and thrust to support and control body weight. Wing area, span, aspect ratio, air density, wing loading, muscle power, stroke frequency, and elastic wing properties interact. Flapping flight adds unsteady aerodynamic effects and muscle–wing coupling. Flight is not feasible for arbitrary mass and wing size.

A first-order lift equation is:

\[
L=\frac{1}{2}\rho V^2 S C_L
\]

where rho is air density, V airspeed, S wing area and CL lift coefficient. Wing loading is:

\[
\frac{W}{S}=\frac{mg}{S}
\]

Higher wing loading generally demands greater airspeed or lift coefficient for a given lift requirement, all else equal. Flapping animals must also supply power to overcome drag and accelerate the wings and surrounding air.

**Seedrift implication:** gliding, powered flight, and controlled falling are separate capabilities. Glide performance depends on lift-to-drag ratio and launch altitude; powered flight additionally requires muscle power and viable wing loading. Thin air, storms, damage, and fatigue should affect flight envelopes.

## 8. Scaling and allometry

Geometric similarity does not preserve locomotor performance as body size changes. If linear dimensions scale with characteristic length L, mass scales roughly with L cubed at constant density, while cross-sectional areas scale with L squared. Support stress can therefore rise with size unless proportions, material properties, posture, or gait change.

Scaling relationships are not one universal exponent. They vary with taxon, ecology, body plan, developmental constraints, and locomotor mode. Recent mechanics-based flight work proposes cross-group scaling relations and compares them across extant and extinct flyers; treat such models as domain-specific results rather than universal biological laws.

**Seedrift implication:** body size must influence support and joint loads; muscle cross-sectional force capacity; acceleration and turning inertia; heat exchange and metabolic demand; appendage scaling and gait frequency; impact energy and fall consequences. Avoid applying one allometric exponent to every physiological variable.

## 9. Sensorimotor co-evolution and mechanical intelligence

Movement control combines feedforward patterns, sensory feedback, and passive mechanics. Proprioceptive sensors provide information about muscle stretch, joint configuration and load. Vestibular and visual systems contribute orientation and stabilization; tactile and substrate cues help regulate contact. Sensory feedback is not a late correction layered on top of a complete motor command: it participates in generating and continuously adjusting movement.

Mechanical properties can perform part of the control function. Elasticity, limb geometry, muscle history dependence, and contact mechanics can stabilize motion rapidly, sometimes faster than neural feedback can respond. Neural and mechanical control are complementary, not mutually exclusive.

**Seedrift implication:** allow anatomy to embody some control. Compliant feet reduce impact without a complex planner; passive joint limits prevent impossible poses; tendon recoil shapes cyclic gait; body flexion couples wave propagation across segments; local reflexes correct contact errors; higher-level planning chooses goals and gait modes. A creature's body should make some behaviors easy, others expensive, and some impossible.

## 10. Evolution of locomotor form

Locomotor evolution is shaped by ecology, phylogenetic history, developmental constraints, and available variation. Similar functional solutions can evolve independently (convergence), while related species can retain different movement strategies under different ecological pressures. Morphological specialization often produces trade-offs: speed versus maneuverability, force versus range, stability versus agility, swimming efficiency versus terrestrial support, or flight capacity versus body mass and maintenance.

Do not treat evolution as a ladder toward a universal optimal body. A successful morphology is one that reproduces in its ecological context, including resource availability, predation, competition, climate, and life history.

A simplified phenotype-to-performance map can be:

\[
P = \mathcal{M}(\text{shape},\text{materials},\text{actuators},\text{control},\text{environment})
\]

Selection then acts on reproductive consequences of performance, not on P as an abstract score.

## 11. Recommended Seedrift architecture

### Morphology descriptor

Store bounded, interpretable descriptors: body mass and center-of-mass location; body segment lengths and radii; appendage count, length, area and orientation; joint range and moment arms; support cross-section and compliance; muscle force, shortening speed, endurance and activation limits; tendon stiffness, damping and strain limits; body/appendage drag and buoyancy coefficients; gait family and feasible operating envelope.

Avoid storing a huge arbitrary mesh as the sole source of locomotor truth.

### Actuator and contact contracts

An actuator receives a bounded activation request and returns achievable force/torque subject to force–length–velocity, fatigue, and range limits.

A contact solver reports normal force, tangential demand, friction capacity, slip, impact impulse, contact duration and surface compliance. Movement controllers consume these outcomes; they do not fabricate successful foot placement.

### Sensorimotor control layers

1. **Mechanical layer:** passive elasticity, damping, geometry, joint limits and contact.
2. **Local reflex layer:** rapid response to stretch, load, slip and impact.
3. **Gait layer:** phase coordination and feasible contact sequence.
4. **Task layer:** choose direction, speed, gait and route based on goals and risk.
5. **Learning layer:** adjust bounded gait/placement preferences from outcomes.
6. **Evolution layer:** modify inherited morphology and control capacity through reproduction and selection.

Keep these layers separate so a new gait does not require rewriting collision physics or species identity.

### Simulation tiers

| Tier | Representation | Cadence |
|---|---|---|
| Near | Physical contacts, active gait, actuator limits, sensory feedback | Physics cadence |
| Mid | Reduced locomotor envelope, terrain/energy cost and coarse slips | Several seconds |
| Far | Species morphology distributions and habitat-specific travel/survival rates | Regional fixed steps |
| Dormant | Identity, damage summary, energy and regional position | Event-driven/coarse |

Do not run detailed muscle activation, joint simulation, or fluid dynamics for every dormant organism.

### Existing Seedrift integration points

- Creature movement controllers should own active locomotor commands, but AI decisions and physical execution should remain separable.
- physical_material_library.gd is a natural source for friction and surface response; extend only if actual code inspection supports the needed interface.
- Terrain collision and surface sampling should provide slope, roughness, compliance and support confidence.
- Creature simulation scheduling should select fidelity tier without allowing visual LOD to dictate physical truth.
- RegionSimulation can approximate far-field travel costs, habitat accessibility, injury risk and migration success using species locomotor envelopes.
- Atmosphere and hydrology can supply wind, water depth, currents, temperature and oxygen conditions.
- SaveManager should persist stable morphology and sparse damage/adaptation state, not transient joint/contact buffers.

These are recommendations, not claims of implementation.

## 12. Performance and numerical safeguards

1. Use fixed-step physics for active contacts and bounded substeps for stiff spring-like systems.
2. Keep spring stiffness and timestep stable; avoid explicit integration with a timestep too large for the fastest mode.
3. Clamp actuator activation and enforce joint, tendon-strain and contact-force limits.
4. Prevent energy creation: tendon return cannot exceed stored elastic energy after losses.
5. Separate locomotor mechanical work from metabolic cost and heat loss.
6. Use continuous collision detection or shape casts for fast limbs/projectiles where tunneling risk warrants it.
7. Avoid rebuilding terrain collision when only visual LOD changes.
8. Use a reduced hydrodynamic model for gameplay; reserve CFD/FSI for offline research or a tightly bounded special case.
9. Ensure gait phase and contact events are deterministic under fixed simulation time.
10. Bound active creatures, contacts, raycasts, and gait updates; aggregate far-field populations.
11. Avoid letting an animation pose move collision geometry independently of physical state.
12. Preserve causal consistency across save/restore and actor residency changes.

## 13. Proposed validation scenarios

Not run in this research task.

- Force–velocity: an actuator cannot produce maximum force at arbitrarily high shortening speed.
- Fatigue: sustained high output reduces available force and recovery restores it gradually.
- Elastic conservation: tendon recoil returns no more energy than stored, minus modeled losses.
- Joint feasibility: commands beyond joint range are constrained and do not teleport limbs.
- Traction: demanded tangential force above friction capacity produces slip.
- Foot-placement correction: controlled step placement reduces perturbation-induced instability compared with fixed placement.
- Gait transition: gait changes occur within feasible terrain/speed envelopes and are not tied only to one speed threshold.
- Terrain adaptation: loose, steep, or compliant ground changes speed, stance and energetic cost.
- Aquatic propulsion: body/fin morphology changes thrust, drag, turn rate and station-holding cost.
- Flight feasibility: body mass, wing area, air density and muscle power jointly constrain takeoff and sustained flight.
- Allometry: increasing body size changes support stress, inertia and heat exchange; it is not a uniform scalar rescale.
- Sensorimotor feedback: proprioceptive/contact feedback corrects perturbations, while delayed feedback produces measurable degradation.
- Mechanical control: passive compliance changes response even with identical neural commands.
- Evolutionary trade-off: a morphology selected for one habitat incurs a measurable cost in another.
- Tier equivalence: far-field movement statistics remain within tolerances of sampled high-fidelity trajectories.
- Persistence: morphology and damage state survive save/restore without duplicated energy or identity.

## 14. Evidence boundaries

**Well-supported foundations:** muscle force depends on length and velocity; tendons and elastic structures store and return energy; locomotor stability uses sensory feedback and foot placement; friction and contact constrain movement; aquatic propulsion is fluid–structure interaction; flight is constrained by lift, drag, wing loading and power; body size changes mechanical scaling.

**Active research/context-dependent:** detailed cross-taxon rules for gait transitions; the degree to which passive mechanics can substitute for neural control in specific taxa; universal scaling relations across flyers; how locomotor morphology and sensory systems co-evolve in particular lineages; ecological relevance of lab-measured steady-state performance.

**Game-design abstractions:** compact Hill-type actuators, universal morphology descriptors, fixed gait cost functions, and simplified drag/thrust coefficients. These should be calibrated as game parameters, not presented as universal biological constants.

## 15. Sources

1. De Comite, A. & Seethapathi, N. (2025). “Foot placement control underlies stable locomotion across species.” PNAS, 122(43), e2413958122. [PNAS](https://doi.org/10.1073/pnas.2413958122) · [Open full text](https://pmc.ncbi.nlm.nih.gov/articles/PMC12582247/). Evidence for foot placement as a cross-species stability mechanism.
2. Shafiee, M., Bellegarda, G. & Ijspeert, A. (2024). “Viability leads to the emergence of gait transitions in learning agile quadrupedal locomotion on challenging terrains.” Nature Communications, 15, 3073. [Nature](https://www.nature.com/articles/s41467-024-47443-w). Gait transitions under viability and terrain constraints.
3. Goulding, M., Bollu, T. & Büschges, A. (2025). “Sensory Feedback and the Dynamic Control of Movement.” Annual Review of Neuroscience, 48, 405–423. [Annual Reviews](https://doi.org/10.1146/annurev-neuro-112723-042229). Sensory feedback in movement control.
4. “Moving in an Uncertain World: Robust and Adaptive Control of Locomotion from Organisms to Machine Intelligence” (2024). Integrative and Comparative Biology, 64(5), 1390–1407. [Oxford Academic](https://academic.oup.com/icb/article/64/5/1390/7725813). Robust and adaptive locomotor control under uncertainty.
5. “The evolution of muscle spindles” (2024). Experimental Physiology, 110(10), 1401–1421. [Wiley](https://physoc.onlinelibrary.wiley.com/doi/10.1113/EP092264). Evolution of stretch-sensitive proprioceptive organs.
6. “The importance of comparative physiology: mechanisms, diversity and adaptation in skeletal muscle physiology and mechanics” (2023). Journal of Experimental Biology. [PubMed](https://pubmed.ncbi.nlm.nih.gov/36960844/). Force–length, force–velocity, history dependence and comparative muscle mechanics.
7. “Biomechanics and energetics of swimming” (2025). Fish Physiology, 41, 59–133. [ScienceDirect](https://www.sciencedirect.com/science/article/abs/pii/S1546509825000032). Swimming mechanics, fin function and energetic cost.
8. Liao, J. C. (2025). “Towards the yin and yang of fish locomotion: linking energetics, ecology and mechanics through field and lab approaches.” Journal of Experimental Biology, 228, jeb248011. [Journal of Experimental Biology](https://journals.biologists.com/jeb/article-pdf/228/Suppl_1/JEB248011/3634441/jeb248011.pdf). Ecological relevance of transient swimming and station-holding.
9. “Form and function of anguilliform swimming” (2024). Biological Reviews. [PubMed](https://pubmed.ncbi.nlm.nih.gov/39004428/) · [Wiley](https://onlinelibrary.wiley.com/doi/abs/10.1111/brv.13116). Body form, undulatory kinematics and hydrodynamics.
10. Prasad, D. & Prasad, M. (2026). “Allometric scales underlying animal flight: a mechanics-based approach.” Journal of the Royal Society Interface, 23(235), 20250858. [Royal Society](https://doi.org/10.1098/rsif.2025.0858). Mechanics-based scaling across extant and extinct flyers.
11. “Mechanical control: parallel pathways for modulating movement” (2026). [Open full text](https://pmc.ncbi.nlm.nih.gov/articles/PMC13120678/). Intrinsic muscle and elastic-tissue contributions to rapid movement modulation.
12. “Bouncing bones—ancient wisdom meets modern science in a new take on locomotion” (2024). [Open full text](https://pmc.ncbi.nlm.nih.gov/articles/PMC11471642/). A proposed systems-level perspective; treat broader theoretical claims as hypotheses rather than settled consensus.

## Conclusion

Seedrift can achieve more believable locomotion by making bodies physically consequential. Muscle capacity limits acceleration; tendons shape energy return; geometry constrains leverage; contact and friction determine traction; sensory feedback stabilizes steps; and the environment changes which gait is viable. Evolution then changes these capabilities through ecological trade-offs, not a universal movement or intelligence score. A tiered approximation can preserve these causal relationships without running full musculoskeletal or fluid simulations for every creature.
