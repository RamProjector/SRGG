# ISOVYRA Nuclear Mass Relations: Alpha Decay and Nucleon Separation Energies

Date: 2026-12-13  
Status: Research specification plus initial Rust formula kernels; Rust Core CI verified on 2026-12-13.

## Scope

This note extends the evaluated-mass laboratory beyond beta-decay energy differences. It establishes the mass-convention and state-identity contracts and documents the initial alpha-decay Q-value and neutron/proton separation-energy kernels in the Rust core.

This is a formula and provenance specification. It is not a mass-table importer, a complete nuclear reaction network, or a validated solver for nuclear structure.

## Neutral-atomic-mass relations

Let \(M(Z,A)\) denote the mass of a neutral atom in unified atomic mass units, and let \(m_n\) denote the free-neutron mass in the same unit.

### Alpha-decay Q value

For a ground-state parent \((Z,A)\), daughter \((Z-2,A-4)\), and neutral helium-4 atom:

\[
Q_\alpha = [M(Z,A)-M(Z-2,A-4)-M(^4\mathrm{He})]c^2.
\]

The atomic-mass convention is intentional. The AME evaluation defines the conventional total alpha-decay energy from the mother, daughter, and neutral helium atomic masses. It is not interchangeable with a value formed from bare nuclear masses or a screened/nuclear-mass correction. The atomic electron cloud can undergo a small excitation/rearrangement correction when comparing the total Q value with a measured alpha-particle kinetic energy.

Inputs must be neutral-atom records for all three species. The helium record must represent the \(^4\mathrm{He}\) ground state. Parent and daughter must have \(Z_d=Z_p-2\), \(A_d=A_p-4\). Excited nuclear states require explicit excitation-energy treatment and are not silently treated as ground states.

### Neutron separation energy

For removing one neutron from \((Z,A)\):

\[
S_n(Z,A)=[M(Z,A-1)+m_n-M(Z,A)]c^2.
\]

The two nuclide masses are neutral atomic masses and the emitted neutron is a free-particle mass. Electron counts match between the parent and daughter atoms, so the atomic-electron rest masses cancel in this relation. The free neutron must not be represented as a neutral atom.

### Proton separation energy

For removing one proton from \((Z,A)\):

\[
S_p(Z,A)=[M(Z-1,A-1)+M(^1\mathrm H)-M(Z,A)]c^2.
\]

The hydrogen term is the neutral hydrogen-1 atom, not a bare proton. Its electron balances the difference in electron count between the parent and residual neutral atom. Substituting a free proton while retaining neutral-atom masses mixes conventions and introduces an electron-mass/binding inconsistency.

## State and data contracts

- Nuclear state identity remains explicit: ground state and isomer are distinct inputs.
- These first kernels should accept ground-state records only unless excitation energies and their uncertainties are explicitly incorporated.
- Mass convention is checked per term: neutral atom for nuclides and hydrogen/helium atoms; free particle for the neutron.
- A mass record's evaluation, extrapolation status, and raw provenance must survive into derived results.
- A positive separation energy indicates the energy required to remove the nucleon under the stated convention; negative values are meaningful model/data outcomes and must not be clamped to zero.
- Q values and separation energies are signed energy differences. A negative value must not be silently converted to an absolute value.

## Uncertainty propagation

For a linear mass combination \(X=\sum_i a_i M_i\), the variance is

\[
\sigma_X^2=\sum_i\sum_j a_i a_j\operatorname{Cov}(M_i,M_j).
\]

For three-input relations, this requires all three standard uncertainties and the three pairwise covariances. Missing covariance is unknown, not zero. The implementation must not manufacture a combined uncertainty from diagonal terms alone unless independence is explicitly asserted by a separate, auditable input contract.

For the alpha expression the coefficient vector is \((+1,-1,-1)\). For neutron separation it is \((-1,+1,+1)\) in the order (parent, daughter, neutron). For proton separation it is \((-1,+1,+1)\) in the order (parent, residual, hydrogen). The same quadratic covariance form applies.

This mass-only uncertainty does not yet include uncertainty in the conversion constant, atomic binding/rearrangement corrections, recoil approximations, or evaluated excitation energies. Those must be separately identified rather than folded into an unexplained error bar.

## Verification plan before implementation is accepted

1. Unit tests for exact Z/A transition arithmetic, including boundary cases where subtraction would underflow.
2. Reject mixed mass conventions and wrong free-particle identity.
3. Analytic covariance tests: independent inputs, positive/negative correlations, fully correlated limiting cases, missing terms, non-positive-semidefinite covariance, and invalid covariance magnitudes.
4. Verify signed outputs, including negative separation energies.
5. Compare selected evaluated nuclides against pinned AME2026 values and the published AME definitions.
6. Preserve nuclear-state identity; do not apply ground-state masses to isomers without an explicit excitation correction.
7. Keep alpha-particle kinetic energy distinct from total Q value; recoil and electron-cloud corrections are separate calculations.

## References

1. M. Wang et al., *The AME 2020 atomic mass evaluation (I). Evaluation of input data, and adjustment procedures*, Chinese Physics C 45 (2021) 030003, Appendix C, DOI: https://doi.org/10.1088/1674-1137/abddb0. The appendix defines the conventional alpha-decay Q value from atomic masses and discusses the electron-cloud correction in measured alpha energies.
2. *The AME2026 atomic mass evaluation (I)*, Chinese Physics C (2026), Appendix on alpha-decay energies. The published convention distinguishes atomic-mass Q values from values constructed from bare nuclear masses.
3. Purdue University, Nuclear Physics course reference sheet, equations for neutron and proton separation energies: https://www.physics.purdue.edu/~robichf/class342/sprg25_t2_v1.pdf.

## Implementation update (2026-12-13)

The Rust core now contains initial formula kernels for neutral-atomic-mass alpha-decay Q values, neutron separation energy, and proton separation energy. The functions enforce the stated atomic/free-particle conventions, ground-state identity, and Z/A transitions. Three-input mass uncertainty propagation accepts all three pairwise covariances, checks pairwise bounds and positive-semidefinite consistency, and leaves uncertainty unavailable when any required uncertainty or covariance is missing.

Regression tests were added for each mass relation, convention/particle identity, independent-input uncertainty propagation, incomplete covariance, and a non-positive-semidefinite covariance matrix. Rust Core workflow run `49102186172` on source commit `789d61e74a7df5995825271013a2fe958dccc169` passed `cargo fmt --all -- --check`, `cargo test --workspace` (127 passed, 0 failed), and `cargo clippy --workspace --all-targets -- -D warnings`. The regression suite now includes nonzero alpha/neutron/proton mass-difference oracles, a negative neutron-separation result that must remain signed, and a three-input covariance test with nonzero cross terms. This verifies compilation and the current unit suite, but not agreement with evaluated AME2026 reference values. Evaluated-data benchmark comparisons, source-data pinning, excitation-energy corrections, atomic rearrangement/recoil corrections, and conversion-constant uncertainty remain open validation work.

The Rust core also retains the earlier neutral-atomic-mass beta-minus, beta-plus, and electron-capture kernels. None of these formula kernels constitutes a complete mass-table importer, nuclear structure model, or general reaction-network solver.
