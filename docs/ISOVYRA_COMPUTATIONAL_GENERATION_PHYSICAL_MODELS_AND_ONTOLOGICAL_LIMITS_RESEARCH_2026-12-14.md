# ISOVYRA: Computational Generation, Physical Models, and Ontological Limits

**Research status:** Foundational research and governance note; not a completed physical theory.  
**Date:** 2026-12-14  
**Project:** ISOVYRA  
**Scope:** Scientific modeling, computation, reconstruction, simulation, philosophy of physics, and claims about existence.

## 1. Purpose

ISOVYRA aims to build evidence-constrained mathematical and computational models of physical reality. Its ambition is not reduced by acknowledging that a model is not the thing modeled. The project can reconstruct observations, test physical theories, simulate specified processes, compare alternative histories, and investigate the emergence of complex structures without claiming that a computation creates an actual universe or exhausts the nature of reality.

This note establishes a durable boundary between:

1. **The physical world:** whatever exists independently of a particular model or observer.
2. **Observations:** measurements and records obtained through instruments and defined procedures.
3. **Scientific theories:** mathematical and conceptual structures used to explain and predict observations.
4. **Computational models:** executable representations of selected parts of a theory, including approximations and numerical methods.
5. **Simulated states:** states represented and evolved inside a computational model.
6. **Ontological claims:** claims about what exists, what reality fundamentally is, or whether a simulation has physical existence beyond its computation.

These categories can inform one another, but they are not interchangeable.

## 2. Foundational principle

> **A mathematical or computational model of reality must never be mistaken for reality itself. Computational completeness within a model does not establish ontological completeness.**

ISOVYRA may construct increasingly comprehensive models, but every model must declare its domain, assumptions, evidence, resolution, approximations, and known limitations. The project must preserve unknowns rather than silently replacing them with convenient defaults.

A simulation can be scientifically valuable even when it is not ontologically complete. A model can predict measurements accurately without uniquely identifying the underlying mechanism. Conversely, a visually convincing simulation is not evidence that its internal processes are physically correct.

## 3. What computational generation can legitimately mean

The phrase *generate a universe* is ambiguous and must not be used as an unqualified technical claim. ISOVYRA distinguishes the following activities:

### 3.1 Forward physical modeling

Given a specified model, parameters, boundary conditions, and initial state, calculate a subsequent state or observable. Examples include integrating a gravitational orbit, evolving a reaction network, or solving a fluid equation under stated conditions.

A forward model answers: **What does this model predict under these assumptions?**

It does not by itself answer whether the assumptions describe our universe.

### 3.2 Reconstruction and data assimilation

Infer a set or distribution of possible physical states and histories consistent with observations, physical laws, and uncertainty. This includes parameter estimation, inverse problems, Bayesian inference, and constrained model selection.

A reconstruction answers: **Which candidate histories are consistent with the evidence and assumptions?**

It must not imply uniqueness when multiple histories are observationally indistinguishable.

### 3.3 Synthetic observations

Generate predicted measurements from a model, including instrument response, selection effects, noise, and uncertainty where appropriate. Compare those predictions with real observations using declared statistical procedures.

Synthetic observations are predictions, not new empirical measurements of the physical universe.

### 3.4 Ensemble and scenario exploration

Evaluate multiple initial conditions, parameter values, model structures, or hypotheses. Report robust features separately from features that depend strongly on uncertain choices.

An ensemble is not a collection of actual alternate universes. It is a collection of modeled possibilities under specified assumptions.

### 3.5 Multiscale coupled modeling

Connect validated domain models through explicit interfaces: units, coordinate frames, conservation transfers, state ownership, uncertainty, provenance, and time-scale assumptions. A coupled system is only as trustworthy as its component models and coupling contracts.

### 3.6 Physical creation

A computation that represents a universe does not thereby establish that it creates physical spacetime, matter, or an independently existing universe. ISOVYRA has no established mechanism or evidence for that claim and must not present simulation execution as physical creation.

## 4. Computability and practical limits

Computability is a technical subject, not a synonym for difficulty or ignorance. ISOVYRA must distinguish at least the following cases.

### 4.1 Computable in principle

A problem is computable in the relevant formal sense when an algorithm can produce the required answer for every valid input under the stated representation and termination conditions. This does not imply that the computation is fast, affordable, stable, or possible with available hardware.

### 4.2 Computable but resource-infeasible

A calculation may require memory, time, energy, precision, or data beyond available resources. This is a practical limitation, not proof of mathematical uncomputability.

### 4.3 Numerically ill-conditioned or unstable

A problem may be mathematically well-defined but highly sensitive to input perturbations, discretization, finite precision, or chaotic dynamics. Results require convergence studies, sensitivity analysis, uncertainty propagation, and explicit numerical error budgets.

### 4.4 Undecidable within a formal system

Some decision problems have no general algorithm that decides every instance. Results such as the halting problem and Rice's theorem establish limits for broad classes of formal computation. These results must be applied to their actual formal problem statements; they do not prove that every difficult physical question is undecidable.

### 4.5 Uncomputable quantities or functions

Some mathematically defined quantities are not computable by an algorithm in the relevant representation. A claim of uncomputability requires a precise definition of the quantity, input domain, output representation, and computational model, plus an appropriate proof or theorem. Failure to find an algorithm is not such a proof.

### 4.6 Computational irreducibility

Some systems may lack a useful shortcut to their evolution, making direct computation or an equivalent amount of information necessary for particular prediction tasks. This is a possible property of specified systems and questions, not a universal law that can be assumed for all physical processes.

### 4.7 Finite observations and incomplete information

Even if a physical process is computable, available observations may not uniquely constrain its initial state, parameters, or history. Missing information, measurement noise, finite resolution, selection effects, and observational horizons are epistemic limitations. They must not be mislabeled as computational impossibility.

### 4.8 Unknown physical law

A model may fail because its governing law is incomplete, its domain assumptions are violated, or an important interaction is missing. More computation cannot repair an incorrect or incomplete physical model by itself.

## 5. Physical theory is not the same as metaphysical interpretation

ISOVYRA maintains philosophy of physics as a legitimate research domain, but it does not turn philosophical positions into experimentally established mechanisms.

Relevant positions include:

- **Scientific realism:** successful scientific theories are often interpreted as approximately describing a mind-independent world, including aspects not directly observable.
- **Instrumentalism:** theories may be treated primarily as tools for organizing observations and making predictions, without requiring a literal commitment to every theoretical entity.
- **Structural realism:** emphasis is placed on relations and mathematical structure that survive changes in scientific theory.
- **Computational-universe and digital-physics proposals:** hypotheses that physical reality may have a fundamentally computational or discrete structure. These remain philosophical or theoretical proposals unless specific models make testable predictions and survive empirical scrutiny.
- **Anti-reductionist and non-algorithmic positions:** proposals that some aspects of understanding, mind, mathematics, or reality cannot be reduced to algorithmic procedures. These are positions to examine, not established proof that physical reality is non-computable.

The project must not assume that all reality is computable. It must equally avoid asserting that reality is necessarily non-computable without a defensible argument. Neither conclusion follows merely from the existence of consciousness, quantum measurement, mathematical undecidability, or the current incompleteness of quantum gravity.

## 6. Quantum theory, measurement, and consciousness

Quantum mechanics contains unresolved interpretive questions concerning measurement, probability, entanglement, and the relation between formalism and observed outcomes. These questions do not establish that consciousness is required to cause measurement outcomes, nor do they establish that quantum processes are non-algorithmic.

ISOVYRA must keep separate:

- experimentally tested quantum predictions;
- mathematical formulations and approximation schemes;
- interpretations of the quantum formalism;
- hypotheses about measurement and observer roles;
- claims about consciousness or metaphysical reality.

Quantum gravity is also incomplete. The lack of a universally accepted, experimentally confirmed theory of quantum gravity is an open scientific problem, not evidence for any particular metaphysical conclusion.

## 7. Epistemic status vocabulary

Every substantial research claim, model component, and reported result should use an explicit status. These statuses describe evidence and implementation maturity; they are not a single numerical ranking.

| Status | Meaning | Permitted claim |
|---|---|---|
| **Observed** | Directly reported by a measurement or curated observational record, with provenance | State what the source measured and its uncertainty |
| **Established theory** | A theory with extensive empirical support within a defined domain | State its tested domain and known limits |
| **Derived** | Follows mathematically from cited assumptions and equations | State the derivation and assumptions |
| **Implemented** | Executable code exists and its behavior is documented | State exactly what the implementation computes |
| **Verified** | Implementation has been checked against analytical, manufactured, or independent reference cases | State which checks passed |
| **Validated in domain** | Model predictions have been compared with relevant empirical evidence under declared conditions | State the datasets, conditions, metrics, and residuals |
| **Approximation** | A deliberate simplification or reduced-order representation | State its validity range and omitted effects |
| **Hypothesis** | A proposed explanation or model not yet established | State discriminating predictions and evidence needed |
| **Interpretation** | A philosophical or conceptual reading of theories or evidence | Do not present as a measured mechanism |
| **Unknown / unresolved** | Evidence or theory is insufficient to decide | Preserve the uncertainty; do not substitute a default answer |

A document may contain claims with different statuses. Do not assign one status to an entire document when its sections differ materially.

## 8. Evidence and implementation requirements

Every ISOVYRA model record should, where applicable, capture:

- model identifier, version, and responsible domain;
- equations and mathematical definitions;
- units, coordinate frames, sign conventions, and constants;
- initial and boundary conditions;
- source data, source version, provenance, and licensing;
- assumptions and validity domain;
- approximations and omitted mechanisms;
- numerical method, discretization, solver tolerances, and precision;
- deterministic seed and reproducibility configuration where applicable;
- uncertainty sources and covariance assumptions;
- analytical or independent verification cases;
- empirical validation datasets and acceptance criteria;
- residuals, convergence evidence, and failed tests;
- known limitations and unresolved questions.

A code path is not scientifically validated merely because it compiles, passes unit tests, conserves a quantity in an idealized case, or produces plausible visual output. Those are different forms of evidence and must be reported separately.

For coupled models, each interface must declare what crosses the boundary, how it is measured, what is conserved, how uncertainty propagates, and which component owns the state. Conservation residuals are diagnostics; a small residual does not prove that the modeled physics is correct.

## 9. Rules for claims and public presentation

ISOVYRA may claim:

- a specified solver implements a stated mathematical model;
- a defined test suite passed on a named revision;
- a model agrees with a specified dataset within a stated metric and domain;
- a reconstruction identifies a set or posterior distribution of histories consistent with declared evidence;
- a numerical method converges under tested conditions.

ISOVYRA must not claim, without new and extraordinary evidence:

- that running a simulation creates a physically real universe;
- that a computational model contains or reproduces all of reality;
- that every physical process is computable;
- that a process is non-computable merely because it is difficult or currently unsolved;
- that a visually plausible output is a validated physical result;
- that agreement with one benchmark proves a complete physical theory;
- that a unique cosmic history has been recovered when the data admit alternatives;
- that a metaphysical interpretation has been experimentally demonstrated;
- that unknown physics can be filled by arbitrary presets or unmarked assumptions.

Use precise labels such as *forward model*, *synthetic universe*, *candidate reconstruction*, *scenario ensemble*, or *physical-process simulation* according to what the system actually does. Avoid the unqualified phrase *created universe*.

## 10. Research questions to keep open

The following questions are retained as active research topics rather than answered project assumptions:

1. Which physical quantities and dynamical systems relevant to ISOVYRA are known to be computable under useful representations?
2. Which exact physical prediction tasks have proven complexity or computability limits?
3. How should finite observational information constrain the space of possible cosmic histories?
4. Which model structures are empirically distinguishable, and which are observationally equivalent over available data?
5. How can uncertainty and model-form discrepancy be propagated across multiscale couplings?
6. What evidence could distinguish computational-universe proposals from non-computational physical descriptions?
7. What does it mean for a model to explain a phenomenon rather than merely predict its observations?
8. Which aspects of physical reality, if any, are inaccessible to algorithmic representation, and what would count as evidence for that claim?
9. How can ISOVYRA represent ignorance without silently converting it into zero, false, random, or a default parameter?
10. What observations would falsify or materially revise each major physical model?

## 11. Operational consequences for ISOVYRA

This principle changes project architecture and release criteria:

1. **No universe-scale generation gate is passed by visual quality.** It requires domain-specific research, implementations, verification, validation, uncertainty, and provenance.
2. **Unknown values remain explicit.** Missing physical inputs cannot be silently replaced with zero, arbitrary constants, or game-oriented presets.
3. **Alternative histories remain representable.** Reconstruction should preserve degeneracies and posterior uncertainty rather than force a single narrative.
4. **Model boundaries are explicit.** Cross-domain coupling must declare assumptions, time scales, conservation transfers, and uncertainty.
5. **Research and executable capability are separate.** A paper, derivation, or architecture proposal does not imply that a solver exists.
6. **Simulation and observation are separate.** Synthetic data must never be labeled as empirical observations.
7. **Metaphysics remains distinct from physical implementation.** Philosophical questions may guide research, but they cannot supply unverified forces, fields, or initial conditions.
8. **A model may be useful without being complete.** Partial models are valuable when their boundaries and tested domains are explicit.

## 12. Selected foundational references

These references identify starting points for the relevant technical and philosophical discussions; their inclusion is not an endorsement of every interpretation associated with them.

- Turing, A. M. (1936). “On Computable Numbers, with an Application to the Entscheidungsproblem.” *Proceedings of the London Mathematical Society*, s2-42(1), 230–265. DOI: [10.1112/plms/s2-42.1.230](https://doi.org/10.1112/plms/s2-42.1.230).
- Church, A. (1936). “An Unsolvable Problem of Elementary Number Theory.” *American Journal of Mathematics*, 58(2), 345–363. DOI: [10.2307/2371045](https://doi.org/10.2307/2371045).
- Rice, H. G. (1953). “Classes of Recursively Enumerable Sets and Their Decision Problems.” *Transactions of the American Mathematical Society*, 74(2), 358–366. DOI: [10.1090/S0002-9947-1953-005O](https://doi.org/10.1090/S0002-9947-1953-005O).
- Popper, K. R. (1959). *The Logic of Scientific Discovery*. Hutchinson.
- van Fraassen, B. C. (1980). *The Scientific Image*. Oxford University Press.
- Worrall, J. (1989). “Structural Realism: The Best of Both Worlds?” *Dialectica*, 43(1–2), 99–124. DOI: [10.1111/j.1746-8361.1989.tb00933.x](https://doi.org/10.1111/j.1746-8361.1989.tb00933.x).
- Ladyman, J. (1998). “What is Structural Realism?” *Studies in History and Philosophy of Science Part A*, 29(3), 409–424. DOI: [10.1016/S0039-3681(98)80129-5](https://doi.org/10.1016/S0039-3681(98)80129-5).
- Wolfram, S. (2002). *A New Kind of Science*. Wolfram Media. A source for computational irreducibility proposals; not a consensus result establishing universal physical irreducibility.

## 13. Acceptance checklist for future work

Before a new ISOVYRA feature or public claim is accepted, reviewers should ask:

- [ ] Is the modeled object distinguished from the physical object?
- [ ] Are observation, inference, hypothesis, implementation, and interpretation separated?
- [ ] Are equations, units, assumptions, and domain limits explicit?
- [ ] Are unknown inputs represented as unknown rather than silently defaulted?
- [ ] Are numerical limitations distinguished from mathematical uncomputability?
- [ ] Are alternative explanations or histories preserved where evidence permits them?
- [ ] Are verification and empirical validation reported as separate activities?
- [ ] Are synthetic outputs clearly labeled as synthetic?
- [ ] Does the claim avoid implying ontological completeness or physical universe creation?
- [ ] Can another researcher trace the result to its code, data, assumptions, and tests?

A failed checklist item does not necessarily invalidate the research. It limits what can responsibly be claimed and identifies what remains to be done.
