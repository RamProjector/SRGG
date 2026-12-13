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
const DIFFUSION_REFERENCE: [f64; 3] = [0.061, 0.042, 0.027];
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
    for (state_index, (rho, u_ref, p_ref)) in REFERENCE.into_iter().enumerate() {
        let mut block_t = Vec::new();
        let mut block_u = Vec::new();
        let mut block_p = Vec::new();
        let mut diffusion_estimates = Vec::new();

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
                "rho {rho:.3}, seed {seed}: end-to-end MSD diffusion diagnostic D*={diffusion:.5}"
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
            "rho {rho:.3}: finite-time MSD diffusion diagnostic {diffusion:.5} (seed SD {diffusion_sd:.5}; NIST D* {:.3})",
            DIFFUSION_REFERENCE[state_index]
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
