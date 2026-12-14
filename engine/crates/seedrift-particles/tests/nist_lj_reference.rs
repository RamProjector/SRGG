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

/// Expected unordered-pair count in a spherical shell for an ideal uniform
/// finite-N system. The N-1 factor avoids the thermodynamic-limit approximation
/// N*rho/2 when normalizing a finite simulation.
fn ideal_unordered_pair_count(
    samples: usize,
    particle_count: usize,
    density: f64,
    shell_volume: f64,
) -> f64 {
    samples as f64 * (particle_count - 1) as f64 * density * 0.5 * shell_volume
}

/// Converts an unordered-pair histogram to g(r) for a uniform 3-D fluid.
fn normalized_rdf(
    counts: &[u64],
    samples: usize,
    particle_count: usize,
    density: f64,
    max_radius: f64,
) -> Vec<(f64, f64)> {
    assert!(particle_count > 1);
    let bin_width = max_radius / counts.len() as f64;
    counts
        .iter()
        .enumerate()
        .map(|(index, &count)| {
            let inner = index as f64 * bin_width;
            let outer = inner + bin_width;
            let shell_volume = (4.0 / 3.0) * std::f64::consts::PI * (outer.powi(3) - inner.powi(3));
            let ideal_pairs =
                ideal_unordered_pair_count(samples, particle_count, density, shell_volume);
            ((inner + outer) * 0.5, count as f64 / ideal_pairs)
        })
        .collect()
}

/// Computes mean local q6 using the first-shell neighbor cutoff (1.45 sigma).
///
/// For each particle, q6^2 = (1/Nb^2) sum_jk P6(rhat_ij . rhat_ik),
/// using the spherical-harmonic addition theorem. This is a rotationally
/// invariant local-order diagnostic, not a standalone phase classifier.
fn local_q6_and_coordination(system: &LjSystem, neighbor_cutoff: f64) -> (f64, f64) {
    let positions = system.positions();
    let box_len = system.box_len();
    let cutoff2 = neighbor_cutoff * neighbor_cutoff;
    let mut q6_sum = 0.0;
    let mut q6_particles = 0_usize;
    let mut coordination_sum = 0.0;

    for i in 0..positions.len() {
        let mut bonds = Vec::new();
        for j in 0..positions.len() {
            if i == j {
                continue;
            }
            let mut delta = [0.0; 3];
            let mut distance2 = 0.0;
            for axis in 0..3 {
                let mut value = positions[j][axis] - positions[i][axis];
                value -= box_len * (value / box_len).round();
                delta[axis] = value;
                distance2 += value * value;
            }
            if distance2 > 0.0 && distance2 < cutoff2 {
                let inverse_distance = distance2.sqrt().recip();
                for component in &mut delta {
                    *component *= inverse_distance;
                }
                bonds.push(delta);
            }
        }

        let count = bonds.len();
        coordination_sum += count as f64;
        if count == 0 {
            continue;
        }
        let mut invariant_sum = 0.0;
        for first in &bonds {
            for second in &bonds {
                let cosine = first
                    .iter()
                    .zip(second)
                    .map(|(a, b)| a * b)
                    .sum::<f64>()
                    .clamp(-1.0, 1.0);
                let cosine2 = cosine * cosine;
                let cosine4 = cosine2 * cosine2;
                let cosine6 = cosine4 * cosine2;
                let p6 = (231.0 * cosine6 - 315.0 * cosine4 + 105.0 * cosine2 - 5.0) / 16.0;
                invariant_sum += p6;
            }
        }
        let q6_squared = (invariant_sum / (count * count) as f64).max(0.0);
        q6_sum += q6_squared.sqrt();
        q6_particles += 1;
    }

    (
        q6_sum / q6_particles.max(1) as f64,
        coordination_sum / positions.len() as f64,
    )
}

/// Multi-time-origin MSD from regularly sampled, unwrapped particle frames.
/// Each lag averages every valid time origin and every particle. The returned
/// diffusivity ratios are diagnostics only; a plateau/linear regime must be
/// established before treating any value as a self-diffusion coefficient.
fn multi_origin_msd(
    frames: &[Vec<[f64; 3]>],
    sample_interval: f64,
    lag_samples: &[usize],
) -> Vec<(f64, f64, f64)> {
    assert!(frames.len() > 1);
    let particle_count = frames[0].len();
    assert!(particle_count > 0);
    assert!(frames.iter().all(|frame| frame.len() == particle_count));

    lag_samples
        .iter()
        .copied()
        .filter(|&lag| lag > 0 && lag < frames.len())
        .map(|lag| {
            let mut squared_displacement_sum = 0.0;
            let origin_count = frames.len() - lag;
            for origin in 0..origin_count {
                for particle in 0..particle_count {
                    for axis in 0..3 {
                        let delta =
                            frames[origin + lag][particle][axis] - frames[origin][particle][axis];
                        squared_displacement_sum += delta * delta;
                    }
                }
            }
            let mean_squared_displacement =
                squared_displacement_sum / (origin_count * particle_count) as f64;
            let elapsed = lag as f64 * sample_interval;
            (
                elapsed,
                mean_squared_displacement,
                mean_squared_displacement / (6.0 * elapsed),
            )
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
fn rdf_ideal_pair_normalization_accounts_for_finite_particle_count() {
    let shell_volume = 1.0;
    let expected = 1.0 * 499.0 * 0.9 * 0.5 * shell_volume;
    assert_eq!(
        ideal_unordered_pair_count(1, 500, 0.9, shell_volume),
        expected
    );
    assert!(ideal_unordered_pair_count(1, 500, 0.9, shell_volume)
        < 500.0 * 0.9 * 0.5 * shell_volume);
}

#[test]
fn multi_origin_msd_averages_all_valid_time_origins() {
    let frames = vec![
        vec![[0.0, 0.0, 0.0]],
        vec![[1.0, 0.0, 0.0]],
        vec![[2.0, 0.0, 0.0]],
        vec![[3.0, 0.0, 0.0]],
    ];
    let estimates = multi_origin_msd(&frames, 0.5, &[1, 2]);
    assert_eq!(estimates.len(), 2);
    assert!((estimates[0].0 - 0.5).abs() < 1e-12);
    assert!((estimates[0].1 - 1.0).abs() < 1e-12);
    assert!((estimates[0].2 - 1.0 / 3.0).abs() < 1e-12);
    assert!((estimates[1].0 - 1.0).abs() < 1e-12);
    assert!((estimates[1].1 - 4.0).abs() < 1e-12);
    assert!((estimates[1].2 - 2.0 / 3.0).abs() < 1e-12);
}

#[test]
#[ignore = "long reference comparison; CI runs this explicitly in release mode"]
fn lj_md_matches_nist_reference_isotherm() {
    for (rho, u_ref, p_ref) in REFERENCE {
        let mut block_t = Vec::new();
        let mut block_u = Vec::new();
        let mut block_p = Vec::new();
        let mut direct_pairwise_block_p = Vec::new();
        let mut cached_snapshot_block_p = Vec::new();
        let mut diffusion_estimates = Vec::new();
        const RDF_MAX_RADIUS: f64 = 3.0;
        const RDF_BINS: usize = 60;
        let mut rdf_counts = vec![0_u64; RDF_BINS];
        let mut rdf_samples = 0_usize;
        let mut q6_samples = Vec::new();
        let mut coordination_samples = Vec::new();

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
            let mut unwrapped_positions = vec![[0.0_f64; 3]; system.len()];
            let mut unwrapped_frames = vec![unwrapped_positions.clone()];

            for step in 0..PRODUCTION_STEPS {
                system.step(DT).unwrap();
                let box_len = system.box_len();
                for (particle, position) in system.positions().iter().enumerate() {
                    for axis in 0..3 {
                        let mut delta = position[axis] - previous_positions[particle][axis];
                        delta -= box_len * (delta / box_len).round();
                        unwrapped_positions[particle][axis] += delta;
                        previous_positions[particle][axis] = position[axis];
                    }
                }
                if (step + 1) % SAMPLE_EVERY == 0 {
                    unwrapped_frames.push(unwrapped_positions.clone());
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
                    // One independent O(N^2) pressure evaluation per block avoids
                    // sharing the production neighbor-list virial accumulator.
                    cached_snapshot_block_p.push(system.pressure());
                    direct_pairwise_block_p.push(system.pressure_pairwise());
                    accumulate_rdf(&system, &mut rdf_counts, &mut rdf_samples, RDF_MAX_RADIUS);
                    let (q6, coordination) = local_q6_and_coordination(&system, 1.45);
                    q6_samples.push(q6);
                    coordination_samples.push(coordination);
                    temperature_sum = 0.0;
                    energy_sum = 0.0;
                    pressure_sum = 0.0;
                    block_samples = 0;
                }
            }
            let msd_diagnostics = multi_origin_msd(
                &unwrapped_frames,
                SAMPLE_EVERY as f64 * DT,
                &[10, 20, 40, 80, 160],
            );
            assert_eq!(msd_diagnostics.len(), 5);
            let diffusion = msd_diagnostics.last().unwrap().2;
            diffusion_estimates.push(diffusion);
            let curve = msd_diagnostics
                .iter()
                .map(|(time, msd, ratio)| format!("t={time:.2}:MSD={msd:.4}:MSD/(6t)={ratio:.5}"))
                .collect::<Vec<_>>()
                .join(" | ");
            println!(
                "rho {rho:.3}, seed {seed}: multi-time-origin MSD diagnostics ({} unwrapped frames, no convergence claim): {curve}",
                unwrapped_frames.len()
            );
        }

        let expected_blocks = SEEDS.len() * (PRODUCTION_STEPS / BLOCK_STEPS);
        assert_eq!(block_t.len(), expected_blocks);
        assert_eq!(block_u.len(), expected_blocks);
        assert_eq!(block_p.len(), expected_blocks);
        assert_eq!(direct_pairwise_block_p.len(), expected_blocks);
        assert_eq!(cached_snapshot_block_p.len(), expected_blocks);

        let (temperature, temperature_sd) = mean_and_block_sd(&block_t);
        let (energy, energy_sd) = mean_and_block_sd(&block_u);
        let (pressure, pressure_sd) = mean_and_block_sd(&block_p);
        let (direct_pairwise_pressure, direct_pairwise_pressure_sd) =
            mean_and_block_sd(&direct_pairwise_block_p);
        let max_estimator_delta = cached_snapshot_block_p
            .iter()
            .zip(&direct_pairwise_block_p)
            .map(|(cached, direct)| (cached - direct).abs())
            .fold(0.0_f64, f64::max);
        let (diffusion, diffusion_sd) = mean_and_block_sd(&diffusion_estimates);
        println!(
            "rho {rho:.3}: T {temperature:.4} (block SD {temperature_sd:.4}; ref {T_REF:.3}),              U {energy:.4} (block SD {energy_sd:.4}; ref {u_ref:.3}),              p {pressure:.4} (block SD {pressure_sd:.4}; ref {p_ref:.3}),              seeds {}, blocks {expected_blocks}",
            SEEDS.len()
        );
        println!(
            "rho {rho:.3}: independent pairwise pressure {direct_pairwise_pressure:.5} (snapshot SD {direct_pairwise_pressure_sd:.5}); max block-vs-snapshot estimator delta {max_estimator_delta:.3e}"
        );
        println!(
            "rho {rho:.3}: end-to-end MSD/(6t) diagnostic {diffusion:.5} (between-seed SD {diffusion_sd:.5}; not a converged diffusion coefficient)"
        );
        let (mean_q6, q6_sd) = mean_and_block_sd(&q6_samples);
        let (mean_coordination, coordination_sd) = mean_and_block_sd(&coordination_samples);
        println!(
            "rho {rho:.3}: local q6 (r_neighbor < 1.45 sigma) {mean_q6:.5} (snapshot SD {q6_sd:.5}); mean coordination {mean_coordination:.3} (snapshot SD {coordination_sd:.3}); diagnostic only"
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
            max_estimator_delta < 1e-8,
            "rho {rho}: cached block mean and independent snapshot virial differ by {max_estimator_delta}"
        );
        assert!(
            (pressure - p_ref).abs() < P_TOL,
            "rho {rho}: p {pressure} vs {p_ref}"
        );
    }
}
