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

NIST states that the tabulated pressure uses the virial expression and that the standard long-range correction assumes correlations beyond the cutoff are unity. It explicitly notes that this standard pressure tail correction does not include impulsive effects at the discontinuous cutoff, where the potential energy and force jump. This homogeneous-fluid approximation is not generally suitable for inhomogeneous systems. Seedrift's published benchmark estimator uses the smooth pair-force virial for r<r_c plus this homogeneous tail correction; it does not add a delta-like cutoff impulse, matching the stated NIST sLRC convention.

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

## Independent literature cross-check — 2026-12-14

A second, independent source changes how the high-density pressure residual should be interpreted, although it does **not** change the current acceptance result.

Salueña and Bonet Avalos, *Molecular dynamics algorithm enforcing energy conservation for microcanonical simulations*, **Physical Review E 89, 053314 (2014)**, DOI [10.1103/PhysRevE.89.053314](https://doi.org/10.1103/PhysRevE.89.053314), report a Lennard–Jones comparison against the same NIST reference. Their published table reports, at \(\rho^*=0.900\) and \(T^*\approx0.851\), an independently computed pressure of \(2.261(4)\) against the NIST value \(2.544(6)\). Their paper describes an energy-enforcing integration method distinct from ordinary velocity-Verlet. The reported discrepancy is therefore not unique to ISOVYRA's current implementation.

ISOVYRA's three-seed velocity-Verlet result is \(2.2617\), with block SD \(0.0372\). Its value is numerically close to the published independent result, while the NIST value remains the same reference target. This is evidence of a reproducible literature-level discrepancy, not proof that either result is correct. The paper's reported uncertainty and ISOVYRA's block SD are not directly interchangeable.

The NIST reference page itself specifies NVE, velocity-Verlet, \(\Delta t^*=0.005\), 500 particles, 3\(\sigma\) truncation with standard long-range corrections, more than 50 \(t^*\) equilibration, and 100 \(t^*\) production. It lists \(p^*=2.544(6)\) at \(\rho^*=0.900\), and states that pressure is calculated using the virial expression. The stated protocol and table value are retained as the benchmark specification; no correction to the published value is presumed.

### Updated interpretation and next checks

- The density-0.900 pressure mismatch is independently reported in the literature for a different integration algorithm. Do not attribute it to an ISOVYRA-only virial coding defect without further evidence.
- The pressure residual remains outside the project's \(0.20\) screening tolerance, so the NIST acceptance gate remains **failed**.
- Existing analytic pair-force, force-gradient, two-particle virial/pressure, and neighbor-list-versus-brute-force tests provide internal checks, but they do not resolve the reference discrepancy.
- The full 2014 paper has now been checked: it reports the same 500-particle Lennard–Jones state-point family, \(r_c=3\sigma\), \(\Delta t^*=0.005\), NVE ensemble, and the usual long-range corrections to energy and pressure. It reports both EEC and an independent standard-Verlet-code result at \(\rho^*=0.900\); see the dated full-text verification section below. The next comparison should focus on the pressure estimator and cutoff-impulse convention in the saved configurations, then use a separate equation-of-state reference at \(T^*=0.85,\rho^*=0.9\).
- Preserve the raw NIST target, the independently published result, and ISOVYRA output as separate evidence records. Do not replace one with another or average them.
- Keep the NIST gate failed until a documented benchmark adjudication defines whether this particular reference point is suitable as a hard acceptance target.

References:
1. NIST, [Lennard-Jones fluid MD reference data](https://mmlapps.nist.gov/srs/LJ_PURE/md.htm), including the stated simulation protocol and \(\rho^*=0.900\) table entry.
2. C. Salueña and J. Bonet Avalos, [Phys. Rev. E 89, 053314 (2014)](https://doi.org/10.1103/PhysRevE.89.053314), DOI: 10.1103/PhysRevE.89.053314.
3. NIST, [Lennard-Jones fluid properties and standard long-range corrections](https://www.nist.gov/mml/csd/chemical-informatics-group/lennard-jones-fluid-properties).


## Independent pairwise virial estimator — 2026-12-14

Commit `9b18044eba21e5d748979a355581b11671b0535a` adds a second pressure path to `LjSystem`. The diagnostic `pairwise_virial()` enumerates every unique pair directly from the current particle positions, applies the minimum-image convention and strict (r<3\sigma) force cutoff, and evaluates the analytic Lennard–Jones pair virial. It does not read the Verlet neighbor list, force array, cached virial, or pair counter. `pressure_pairwise()` combines that independent configurational virial with the kinetic term and the same documented homogeneous-fluid tail correction.

Regression coverage includes:
- a two-particle analytic virial/pressure fixture;
- a 500-particle initial configuration at `rho*=0.900`;
- repeated comparisons during a 500-step trajectory at `rho*=0.840`;
- the long NIST comparison, which evaluates cached and direct pairwise pressure on the same saved block-boundary configurations and requires their maximum absolute difference to remain below (10^{-8}).

The comparison is designed to isolate the virial estimator from the neighbor-list accumulation path. It is not a second physical model: both paths intentionally share the same pair potential, cutoff, minimum-image convention, and long-range correction. Agreement can rule against a stale or incomplete neighbor-list virial for the tested configurations; it cannot validate equilibrium sampling, the NIST reference value, or the tail approximation. The NIST pressure tolerance remains unchanged and the benchmark remains unvalidated until the complete acceptance workflow and reference discrepancy are adjudicated.

### Protocol qualification

The current benchmark's production segment is NVE, but its preparation uses an FCC initial lattice, melting and temperature-rescaling stages, and additional temperature calibration before production. It should therefore be described as an NVE production comparison after a project-specific preparation protocol—not as a strict reproduction of every detail of NIST's equilibration procedure. The exact NIST equilibration requirement (>50 (t^*)) must be implemented and documented as a distinct protocol before claiming like-for-like replication.

The direct-estimator comparison is a useful diagnostic milestone, not a resolution of the `rho*=0.900` pressure residual. Preserve the NIST target (p^*=2.544(6)), the published independent comparison (2.261(4)), and ISOVYRA's measured values as separate evidence.


## Full-text verification of the independent 2014 comparison — 2026-12-14

The full text of Salueña and Bonet Avalos, *Physical Review E* **89**, 053314 (2014), DOI [10.1103/PhysRevE.89.053314](https://doi.org/10.1103/PhysRevE.89.053314), was reviewed rather than relying only on its abstract or a secondary table extraction.

The article's Lennard–Jones section specifies a 500-particle system in the NVE ensemble, reduced temperature around \(T^*=0.85\), densities including \(\rho^*=0.900\), a simply truncated potential at \(r_c=3\sigma\), and \(\Delta t^*=0.005\), described as matching the referenced NIST study. It states that the system was equilibrated at the required temperature using the Verlet scheme. Its energy and pressure equations explicitly include the usual long-range corrections, and its pressure is obtained from a virial integral involving \(g(r)\), plus the pressure tail correction. The EEC results in Table I are regression estimates from six runs at temperatures near each benchmark temperature, rather than a single direct trajectory mean.

At \(\rho^*=0.900\), Table I reports \(P^*_{\mathrm{EEC}}=2.261(4)\) against \(P^*_{\mathrm{B}}=2.544(6)\). The authors also state that they checked the high-density value with an independent code implementing the standard Verlet scheme and obtained \(P^*=2.20\pm0.01\), which they describe as much closer to their EEC result. This independent Verlet check is especially important: the lower pressure is not merely a numerical coincidence between ISOVYRA and a different integration algorithm. It is reported for a separate implementation.

### Pressure-estimator qualification

The same article distinguishes two pressure estimators. Its Table I EEC pressure is computed from Eq. (13): the structural virial integral using \(g(r)\) for \(r<r_c\), plus the usual tail correction in Eq. (14). That is the same *form* as the NIST virial target and Seedrift's smooth pair-force virial plus standard homogeneous-fluid tail correction; no separate cutoff delta term appears in Eq. (13). Separately, the article compares the diagonal stress-tensor average of a conventional Verlet trajectory with the EEC result. The EEC discrete-gradient dynamics produces an impulsive force at the potential jump, whereas the ordinary differential-force Verlet update does not. For that stress-tensor comparison, the authors add the explicit \(P_{\mathrm{imp}}\) term in Eq. (15) to the Verlet stress average and show agreement with the EEC stress result at an intermediate density. NIST's own methods page independently states that its standard long-range pressure correction does not include cutoff impulses. Therefore Eq. (15) is a correction to a *stress-tensor estimator*, not a term to append to the structural virial estimator used by NIST's published pressure table or by Seedrift's primary benchmark calculation. Keep an impulse-aware stress result separately labeled and never insert it into the NIST acceptance comparator.

Consequently:
- The NIST web page remains the primary project target: \(P^*=2.544(6)\), with standard long-range corrections, and it reports use of the virial expression.
- The 2014 paper reports \(2.261(4)\) for the structural-virial EEC estimator in Table I, and also reports \(2.20\pm0.01\) from a separate conventional-Verlet stress estimator before its separate impulse correction; these are not identical sampling estimators.
- ISOVYRA's value \(2.2617\) is close to the published EEC value, but this does not establish that the NIST target is erroneous or that ISOVYRA has matched every detail of the paper's preparation and estimator.
- The NIST acceptance gate remains **failed** at its unchanged \(0.20\) project screening threshold. The competing results must remain separate evidence entries; do not average them, replace the NIST target, or silently change the cutoff convention.

The next controlled experiment should calculate, from identical saved configurations, (1) the primary NIST estimator: kinetic term plus smooth pair-force virial plus homogeneous standard tail correction, and (2) a separately labeled cutoff-impulse-aware *stress-tensor* estimator using the exact potential discontinuity and sign convention. The first is the acceptance comparison; the second quantifies the known stress-estimator difference and must not be used to modify the NIST target. In parallel, compare the finite-bin structural g(r) virial integral from Eq. (13) with the direct per-pair virial. Each estimate must carry its method definition, sampling support, and uncertainty.

References:
1. Salueña and Bonet Avalos, [Phys. Rev. E 89, 053314 (2014)](https://doi.org/10.1103/PhysRevE.89.053314), especially Sec. III.A–B, Eqs. (12)–(15), Fig. 3, and Table I.
2. NIST, [Lennard-Jones fluid MD reference data](https://mmlapps.nist.gov/srs/LJ_PURE/md.htm), including the state-point table and its method summary.


## Results from independent pressure-estimator comparison — 2026-12-14

Rust Core workflow 49188001327 completed on code commit c35a4314e38e7ab64a0cd9d25923e69c9e23b67d. Formatting, workspace tests, Clippy with warnings denied, CLI smoke tests, release CLI build, artifact upload, NUBASE2026 audit, AME2026 reaction-table audit, AME2026 covariance archive inspection, and global covariance-spectrum audit passed. The final benchmark guard failed, as expected, because the NIST pressure residual remained outside the unchanged threshold.

For the rho*=0.900 trajectory:
- Time-averaged production-block pressure: 2.2617386479, block SD 0.0372.
- NIST reference pressure: 2.544.
- Independent O(N^2) pairwise pressure averaged over block-boundary snapshots: 2.24431, snapshot SD 0.14664.
- Maximum absolute difference between cached neighbor-list pressure and direct pairwise pressure on the same 150 block-boundary snapshots across three seeds: 0.000e0.

The zero estimator difference means the direct pairwise calculation and cached virial agree at the paired block-boundary snapshots. It rules against a neighbor-list virial accumulator mismatch at those sampled states. It is not a second time-average: the 2.24431 value uses one block-end snapshot per block, while 2.2617386479 averages all scheduled samples within each production block. Their means and standard deviations therefore must not be treated as interchangeable.

The global AME2026 covariance audit also passed for the 1491-by-1491 rounded source matrix: minimum eigenvalue -2.2179617517e-5 nu^2, floating-point tolerance 4.8489747271 nu^2, one negative eigenvalue within tolerance, and zero materially negative eigenvalues. This is a numerical-tolerance result on the rounded source matrix, not recovery of pre-rounding covariance.

A deterministic NIST cuboid-cell regression was added under engine/crates/seedrift-particles/tests/nist_cuboid_reference.rs. It checks the fixed-configuration pair energy, cached/direct virial, finite-difference virial derivative, and homogeneous tail-energy term. Its scope is local kernel verification only; it does not resolve the trajectory-level pressure discrepancy.

The benchmark acceptance gate remains FAILED. Do not change the NIST reference, project threshold, or reported pressure based on the estimator cross-check alone.


## Latest complete Rust Core pressure comparison — 2026-12-14

Rust Core workflow 49192969989 ran on code commit d39e5a9bc59a8b8da4b7bb6ea20970a006a11ad7. The fast verification chain passed: formatting, all workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and Linux artifact upload. The full NUBASE2026, AME2026 reaction-table, AME2026 covariance archive, and global covariance-spectrum audits also passed. The overall Rust Core workflow failed at the final benchmark guard because the NIST pressure comparison remained outside its unchanged tolerance.

| \(\rho^*\) | \(T^*\) (block SD) | \(U^*\) (block SD) | \(p^*\) (block SD) | NIST \(p^*\) |
|---:|---:|---:|---:|---:|
| 0.776 | 0.8500 (0.0040) | -5.5114 (0.0059) | 0.0017 (0.0343) | 0.030 |
| 0.840 | 0.8497 (0.0042) | -5.9143 (0.0061) | 0.8761 (0.0330) | 0.910 |
| 0.900 | 0.8521 (0.0048) | -6.2324 (0.0070) | 2.2617386479 (0.0372) | 2.544 |

At \(\rho^*=0.900\), \(\Delta p^*=-0.2822613521\), exceeding the unchanged \(0.20\) project screening tolerance. The release test process exited 101 at the pressure assertion. GitHub displays the NIST step conclusion as success only because the step is configured with continue-on-error; the raw outcome is failure and the explicit final guard correctly fails the workflow.

The paired independent-estimator comparison remains exact: on 150 paired block-boundary snapshots per density, cached neighbor-list pressure and direct O(N²) pairwise pressure had a maximum absolute difference of 0.000e0. Direct block-end snapshot means were -0.00101 (SD 0.12347), 0.86494 (SD 0.13337), and 2.24431 (SD 0.14664) at \(\rho^*=0.776,0.840,0.900\). They are not interchangeable with the within-block time-averaged pressure means.

For the high-density run, the finite-time end-to-end MSD/(6t) diagnostic was 0.02716 (between-seed SD 0.00118; not a converged diffusion coefficient), local \(q_6\) was 0.38021 (snapshot SD 0.00306), and mean coordination was 11.804 (snapshot SD 0.056). RDF diagnostics were emitted from 150 snapshots with bin width \(0.05\sigma\). These quantities do not by themselves establish a phase classification or the cause of the pressure residual.

The covariance spectrum result was PSD_RESULT=PASS_WITH_NUMERICAL_TOLERANCE: minimum eigenvalue \(-2.2179617517136606\times10^{-5}\,\nu^2\), maximum eigenvalue \(1.4646439151010992\times10^{11}\,\nu^2\), floating-point tolerance \(4.848974727113518\,\nu^2\), one negative eigenvalue total, 30 eigenvalues in the round-off tolerance band, and zero materially negative eigenvalues.

The static NIST/FEASST cuboid-cell fixture passed, and cached/direct virial agreement rules against a neighbor-list accumulation mismatch at the sampled states. It does not resolve the NIST discrepancy. Preserve the reference, protocol, and acceptance threshold; continue treating pressure sampling/estimator adjudication as open work. No root cause is claimed.



## Multi-time-origin diffusion diagnostic — 2026-12-14

Commit `d2475e71cedd08be4c0358fff03ee8a99dcdc415` replaces the previous single-origin end-to-end displacement ratio with a multi-time-origin MSD calculation in `engine/crates/seedrift-particles/tests/nist_lj_reference.rs`. The production trajectory is unwrapped incrementally using minimum-image frame-to-frame displacements and stored at the existing sampling interval. For each selected lag, the estimator averages squared displacement over every valid time origin and every particle.

The diagnostic reports five lag points (0.5, 1.0, 2.0, 4.0, and 8.0 reduced time units) for each seed and density. It reports both MSD and MSD/(6t), but deliberately makes no automatic claim that a diffusion plateau or long-time linear regime has been reached. A production-length, finite-size, and autocorrelation study is still required before comparing a fitted self-diffusion coefficient with the NIST value.

Commit `e84d2d4c150333084de71d09392bb76d2a8442be` adds a deterministic unit test verifying multi-origin averaging and the lag-time normalization on a known one-particle trajectory. This test validates the estimator arithmetic only; it does not validate periodic unwrapping for arbitrarily large per-step displacements, the physical trajectory, or convergence of the diffusion coefficient.

The NIST pressure gate and all reference tolerances remain unchanged. No phase classification or explanation of the high-density pressure residual is inferred from this diagnostic.

## Structural diagnostics and RDF normalization review — 2026-12-14

The completed three-seed screening run emitted structural diagnostics at all three densities. The mean local q6 values were 0.38549, 0.38156, and 0.38021 at rho*=0.776, 0.840, and 0.900 respectively; mean coordination numbers were 10.277, 11.114, and 11.804. These local q6 values are close across the sampled state points, while coordination rises with density. This evidence is insufficient to classify a phase or establish crystalline ordering. The RDF curves show a pronounced first-neighbor peak and damped oscillatory structure over the sampled radial window; they are useful diagnostics, not a phase label.

The RDF normalization was reviewed for finite particle count. For an unordered-pair histogram in a finite N-particle system, the ideal-gas shell count is proportional to (N-1) rho / 2, not N rho / 2. The implementation now uses the finite-N factor. This changes the normalization only; it does not change the trajectory, forces, pressure, or benchmark acceptance.

The separate micro-test that had been added solely to restate this normalization arithmetic was removed in commit 8fd3af629b948fd417300316eb9505feae7e7525. The production diagnostic and its finite-N correction remain. Existing estimator and physical-kernel tests are retained where they protect behavior used by the implementation.

The Rust workflow for commit 0af84c1e1709995b50960099c58078a0bf632049 failed at formatting before tests ran. The reported formatting difference was in the now-removed RDF micro-test. The subsequent commit removes that test; validation must be rerun on the current main head before treating the correction as CI-verified.

No phase conclusion or pressure root cause is claimed. The NIST high-density pressure discrepancy remains open, and the unchanged screening threshold remains in force.

