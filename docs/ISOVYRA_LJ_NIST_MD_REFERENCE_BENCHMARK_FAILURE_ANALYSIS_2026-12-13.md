# ISOVYRA Lennard–Jones Molecular-Dynamics NIST Reference Benchmark Failure Analysis — 2026-12-13

## Status

**Not validated against the NIST liquid-state reference.** The particle solver compiles, passes its ordinary unit tests, passes Clippy, and builds in release mode. Its extended NIST comparison completed all three density points, but failed the pressure screening tolerance at \(\rho^*=0.900\). The acceptance threshold is intentionally unchanged. No pressure tolerance was widened and no physics parameter was tuned to force agreement.

Workflow: `49117600178`  
Test commit: `1bed68727e4386d35492c93cc2cfd1fbb0b33ed3`  
Test: `engine/crates/seedrift-particles/tests/nist_lj_reference.rs`

## Reference protocol

The NIST Standard Reference Simulation Website specifies:
- NVE molecular dynamics;
- velocity-Verlet integration;
- reduced timestep \(\Delta t^*=0.005\);
- 500 particles;
- Lennard–Jones potential and force truncated at \(3\sigma\);
- standard long-range corrections (sLRC) to energy and pressure;
- more than \(50t^*\) equilibration and \(100t^*\) production.

The NIST table gives the following state points along the \(T^*\simeq0.85\) isotherm:

| \(\rho^*\) | \(T^*\) | \(U^*\) | \(p^*\) |
|---:|---:|---:|---:|
| 0.776 | 0.851(1) | -5.517(1) | 0.030(6) |
| 0.840 | 0.851(1) | -5.909(1) | 0.910(6) |
| 0.900 | 0.849(1) | -6.234(1) | 2.544(6) |

NIST states that the tabulated pressure uses the virial expression and that the standard long-range correction assumes correlations beyond the cutoff are unity. This homogeneous-fluid approximation is not generally suitable for inhomogeneous systems.

Primary source: https://mmlapps.nist.gov/srs/LJ_PURE/md.htm  
NIST overview and long-range-correction equations: https://www.nist.gov/mml/csd/chemical-informatics-group/lennard-jones-fluid-properties

## Observed CI results

The release-mode comparison used three deterministic seeds (2024, 2025, 2026), 500 particles, \(\Delta t^*=0.005\), 100 \(t^*\) production, and 2 \(t^*\) blocks. It reported:

| \(\rho^*\) | Simulated \(T^*\) | Simulated \(U^*\) | Simulated \(p^*\) | NIST \(U^*\) | NIST \(p^*\) |
|---:|---:|---:|---:|---:|---:|
| 0.776 | 0.8500 | -5.5114 | 0.0017 | -5.517 | 0.030 |
| 0.840 | 0.8497 | -5.9143 | 0.8761 | -5.909 | 0.910 |
| 0.900 | 0.8521 | -6.2324 | 2.2617 | -6.234 | 2.544 |

The current screening tolerances are \(|\Delta T^*|<0.03\), \(|\Delta U^*|<0.05\), and \(|\Delta p^*|<0.20\). The first two density points pass. At \(\rho^*=0.900\), the pressure residual is approximately \(-0.2823\), so the test fails. The temperature and potential-energy means remain within their screening tolerances.

The reported pressure block standard deviation at \(\rho^*=0.900\) was 0.0372. This is a block-to-block standard deviation, not a standard error or a demonstrated confidence interval; blocks and trajectories must not be assumed independent without analysis.

## Interpretation

The discrepancy is concentrated in the virial-pressure observable at the highest tested density. Matching mean temperature and potential energy does not establish that the sampled configurations have the correct liquid-state pair structure or virial distribution.

No root cause has yet been established. Candidate explanations to investigate, not conclusions, include:

1. **Phase/structural sampling:** the benchmark starts from a perfect FCC lattice. The melt-and-rescale preparation may not have removed crystalline or metastable structural memory sufficiently at the highest density. Compare radial distribution functions, bond-orientational order, and self-diffusion against the liquid reference.
2. **Virial observable:** independently verify the pair virial, force sign convention, periodic minimum-image displacement, and pressure calculation using a fixed-coordinate reference fixture.
3. **Ensemble preparation:** audit the thermostat/rescaling preparation against the NIST NVE protocol. The production segment is NVE, but the pre-production state may not be representative of the equilibrium liquid.
4. **Statistical uncertainty:** increase independent initial realizations and analyze block autocorrelation before interpreting block scatter as uncertainty.
5. **Long-range correction:** retain the NIST sLRC equations exactly and independently cross-check their numerical implementation. Do not tune the correction to fit a single pressure point.

The NIST reference also reports a self-diffusion coefficient of approximately 0.027 at \(\rho^*=0.900\). This is a useful independent liquid-state diagnostic. A low diffusion coefficient or persistent crystalline order would support a sampling explanation, but neither has yet been measured in this implementation.

## Required next validation work

1. Add an independent fixed-configuration test for pair energy, pair force, pair virial, and total virial pressure.
2. Inspect the newly added per-block, three-seed RDF output; add and validate a crystalline-order metric before making phase/sampling claims.
3. Implement a multi-time-origin MSD estimator, verify unwrapped trajectories, demonstrate a long-time linear regime, and only then compare self-diffusion with NIST.
4. Report per-seed and per-block means, standard errors with an explicit correlation treatment, and convergence across production-window lengths.
5. Re-run the unchanged NIST pressure acceptance criteria after diagnostics and any scientifically justified correction.
6. Keep the solver status as **candidate / benchmark failing** until all reference observables pass.

## Validation boundary

Passing the ordinary workspace tests establishes internal consistency for the tested force gradient, momentum conservation, deterministic replay, neighbour-list agreement, and short-run NVE energy drift. It does not establish correct equilibrium liquid sampling or agreement with the NIST reference. No claim of a validated molecular-dynamics laboratory or general-purpose fluid solver is made here.


## Latest diagnostic implementation update

Commit `62a3b0c20b024c63648cbf79bd3794ab1ef728fe` adds an RDF histogram to the long NIST comparison. It uses minimum-image pair distances, unordered-pair counts, spherical-shell normalization for a uniform three-dimensional reference, 60 bins over 0 < r < 3.0 sigma, and one structural sample per 2 (t^*) production block. The test reports (g(r)) over (0.8\le r/\sigma\le2.5) for each density, combining the three seeds. This is a structural diagnostic only; it does not itself classify a liquid or crystal.

The first CI attempt stopped at `cargo fmt --check` because the helper signatures needed rustfmt line wrapping. That formatting correction is committed as `d9b2addf8eec23a1b1cc6c0379ffd30412e62622`. The corrected run is pending. No NIST acceptance criterion or physical parameter was changed.
