//! Comparison against the NIST Lennard-Jones molecular-dynamics reference.
//!
//! Source: NIST Standard Reference Simulation Website, "Lennard-Jones fluid:
//! molecular dynamics results" (https://mmlapps.nist.gov/srs/LJ_PURE/md.htm).
//! Protocol: NVE, velocity Verlet, dt* = 0.005, N = 500, cutoff 3 sigma
//! (plain truncation) plus standard long-range corrections, virial pressure.
//! NIST specifies >50 t* equilibration and 100 t* production.
//!
//! The test is ignored in ordinary fast test runs. The Rust CI workflow runs it
//! explicitly in release mode and records 2 t* block statistics for three seeds.

use seedrift_particles::{lj::NIST_CUTOFF, LjSystem};

/// (density, U*, p*) from the NIST NVE table.
const REFERENCE: [(f64, f64, f64); 3] = [
    (0.776, -5.517, 0.030),
    (0.840, -5.909, 0.910),
    (0.900, -6.234, 2.544),
];
const SEEDS: [u64; 3] = [2024, 2025, 2026];
const T_REF: f64 = 0.851;
const DT: f64 = 0.005;
const PRODUCTION_STEPS: usize = 20_000; // 100 t*
const BLOCK_STEPS: usize = 400; // 2 t*, within NIST's 2–4 t* block range
const SAMPLE_EVERY: usize = 10;

// Conservative regression tolerances, intentionally wider than NIST's
// reported uncertainty. This is a reproducibility/consistency gate, not a
// formal statistical equivalence test.
const T_TOL: f64 = 0.03;
const U_TOL: f64 = 0.05;
const P_TOL: f64 = 0.20;

/// Accumulates an unnormalised radial pair histogram using minimum-image distances.
/// Each sample contributes unordered pairs; normalisation is applied after sampling.
fn accumulate_rdf(
    system: &LjSystem,
    counts: &mut [u64],
    sample_count: &mut usize,
    max_radius: f64,
) {
    let box_len = system.box_len();
    let bin_width = max_radius / counts.len() as f64;
    let max_radius2 = max_radius * max_radius;
    let positions = system.positions();
    for i in 0..positions.len() {
        for j in (i + 1)..positions.len() {
            let mut distance2 = 0.0;
            for axis in 0..3 {
                let mut delta = positions[i][axis] - positions[j][axis];
                delta -= box_len * (delta / box_len).round();
                distance2 += delta * delta;
            }
            if distance2 < max_radius2 {
                let bin = (distance2.sqrt() / bin_width) as usize;
                counts[bin] += 1;
            }
        }
    }
    *sample_count += 1;
}

/// Converts an unordered-pair histogram to g(r) for a uniform 3-D fluid.
fn normalized_rdf(
    counts: &[u64],
    samples: usize,
    particle_count: usize,
    density: f64,
    max_radius: f64,
) -> Vec<(f64, f64)> {
    let bin_width = max_radius / counts.len() as f64;
    counts
        .iter()
        .enumerate()
        .map(|(index, &count)| {
            let inner = index as f64 * bin_width;
            let outer = inner + bin_width;
            let shell_volume =
                (4.0 / 3.0) * std::f64::consts::PI * (outer.powi(3) - inner.powi(3));
            let ideal_pairs =
                samples as f64 * particle_count as f64 * density * 0.5 * shell_volume;
            ((inner + outer) * 0.5, count as f64 / ideal_pairs)
        })
        .collect()
}

fn mean_and_block_sd(values: &[f64]) -> (f64, f64) {
    assert!(values.len() > 1);
    let mean = values.iter().sum::<f64>() / values.len() as f64;
    let variance = values
        .iter()
        .map(|value| (value - mean).powi(2))
        .sum::<f64>()
        / (values.len() - 1) as f64;
    (mean, variance.sqrt())
}

#[test]
#[ignore = "long reference comparison; CI runs this explicitly in release mode"]
fn lj_md_matches_nist_reference_isotherm() {
    for (rho, u_ref, p_ref) in REFERENCE {
        let mut block_t = Vec::new();
        let mut block_u = Vec::new();
        let mut block_p = Vec::new();
        let mut diffusion_estimates = Vec::new();
        const RDF_MAX_RADIUS: f64 = 3.0;
        const RDF_BINS: usize = 60;
        let mut rdf_counts = vec![0_u64; RDF_BINS];
        let mut rdf_samples = 0_usize;

        for seed in SEEDS {
            let mut system = LjSystem::fcc_lattice(5, rho, 1.5, NIST_CUTOFF, seed).unwrap();
            assert_eq!(system.len(), 500);

            // Melt the FCC lattice, then quench and equilibrate with velocity
            // rescaling. The NVE energy is then calibrated so the production
            // trajectory's mean temperature remains close to T_REF.
            for step in 0..3_000 {
                system.step(DT).unwrap();
                if step % 5 == 0 {
                    system.rescale_temperature(3.0).unwrap();
                }
            }
            for step in 0..6_000 {
                system.step(DT).unwrap();
                if step % 5 == 0 {
                    system.rescale_temperature(T_REF).unwrap();
                }
            }
            for _ in 0..3 {
                let mut temperature_sum = 0.0;
                for step in 0..1_500 {
                    system.step(DT).unwrap();
                    if step % SAMPLE_EVERY == 0 {
                        temperature_sum += system.temperature();
                    }
                }
                system
                    .rescale_temperature(system.temperature() * T_REF / (temperature_sum / 150.0))
                    .unwrap();
            }

            let mut temperature_sum = 0.0;
            let mut energy_sum = 0.0;
            let mut pressure_sum = 0.0;
            let mut block_samples = 0_usize;
            let mut previous_positions = system.positions().to_vec();
            let mut unwrapped_displacement = vec![[0.0_f64; 3]; system.len()];

            for step in 0..PRODUCTION_STEPS {
                system.step(DT).unwrap();
                let box_len = system.box_len();
                for (particle, position) in system.positions().iter().enumerate() {
                    for axis in 0..3 {
                        let mut delta = position[axis] - previous_positions[particle][axis];
                        delta -= box_len * (delta / box_len).round();
                        unwrapped_displacement[particle][axis] += delta;
                        previous_positions[particle][axis] = position[axis];
                    }
                }
                if (step + 1) % SAMPLE_EVERY == 0 {
                    temperature_sum += system.temperature();
                    energy_sum += system.potential_per_particle();
                    pressure_sum += system.pressure();
                    block_samples += 1;
                }
                if (step + 1) % BLOCK_STEPS == 0 {
                    let count = block_samples as f64;
                    block_t.push(temperature_sum / count);
                    block_u.push(energy_sum / count);
                    block_p.push(pressure_sum / count);
                    accumulate_rdf(&system, &mut rdf_counts, &mut rdf_samples, RDF_MAX_RADIUS);
                    temperature_sum = 0.0;
                    energy_sum = 0.0;
                    pressure_sum = 0.0;
                    block_samples = 0;
                }
            }
            let mean_squared_displacement = unwrapped_displacement
                .iter()
                .map(|d| d.iter().map(|component| component * component).sum::<f64>())
                .sum::<f64>()
                / system.len() as f64;
            let diffusion = mean_squared_displacement / (6.0 * PRODUCTION_STEPS as f64 * DT);
            diffusion_estimates.push(diffusion);
            println!(
                "rho {rho:.3}, seed {seed}: end-to-end MSD/(6t) finite-time diagnostic (not converged D*)={diffusion:.5}"
            );
        }

        let expected_blocks = SEEDS.len() * (PRODUCTION_STEPS / BLOCK_STEPS);
        assert_eq!(block_t.len(), expected_blocks);
        assert_eq!(block_u.len(), expected_blocks);
        assert_eq!(block_p.len(), expected_blocks);

        let (temperature, temperature_sd) = mean_and_block_sd(&block_t);
        let (energy, energy_sd) = mean_and_block_sd(&block_u);
        let (pressure, pressure_sd) = mean_and_block_sd(&block_p);
        let (diffusion, diffusion_sd) = mean_and_block_sd(&diffusion_estimates);
        println!(
            "rho {rho:.3}: T {temperature:.4} (block SD {temperature_sd:.4}; ref {T_REF:.3}),              U {energy:.4} (block SD {energy_sd:.4}; ref {u_ref:.3}),              p {pressure:.4} (block SD {pressure_sd:.4}; ref {p_ref:.3}),              seeds {}, blocks {expected_blocks}",
            SEEDS.len()
        );
        println!(
            "rho {rho:.3}: end-to-end MSD/(6t) diagnostic {diffusion:.5} (between-seed SD {diffusion_sd:.5}; not a converged diffusion coefficient)"
        );
        let rdf = normalized_rdf(&rdf_counts, rdf_samples, 500, rho, RDF_MAX_RADIUS);
        let rdf_window: Vec<String> = rdf
            .iter()
            .filter(|(radius, _)| (0.8..=2.5).contains(radius))
            .map(|(radius, value)| format!("{radius:.2}:{value:.3}"))
            .collect();
        println!(
            "rho {rho:.3}: RDF g(r) samples={rdf_samples}, bin_width={:.3}, r/g(r) 0.8..2.5: {}",
            RDF_MAX_RADIUS / RDF_BINS as f64,
            rdf_window.join(" ")
        );

        assert!(
            (temperature - T_REF).abs() < T_TOL,
            "rho {rho}: T {temperature} vs {T_REF}"
        );
        assert!(
            (energy - u_ref).abs() < U_TOL,
            "rho {rho}: U {energy} vs {u_ref}"
        );
        assert!(
            (pressure - p_ref).abs() < P_TOL,
            "rho {rho}: p {pressure} vs {p_ref}"
        );
    }
}
