//! Deterministic NIST cuboid-cell reference configuration for the LJ pair kernel.

use seedrift_particles::{lj, LjSystem};

const NIST_CONFIG: &str = include_str!("data/nist_lj_sample_config_periodic4.xyz");

#[test]
fn nist_cuboid_configuration_matches_pair_energy_virial_and_tail_energy() {
    let mut lines = NIST_CONFIG.lines().filter(|line| !line.trim().is_empty());
    let particle_count: usize = lines
        .next()
        .expect("particle count")
        .trim()
        .parse()
        .expect("valid particle count");

    let cell: Vec<f64> = lines
        .next()
        .expect("cell dimensions")
        .split_whitespace()
        .skip(1)
        .map(|part| part.parse().expect("valid cell dimension"))
        .collect();
    assert_eq!(cell, vec![8.0, 8.0, 8.0]);

    let positions: Vec<[f64; 3]> = lines
        .map(|line| {
            let coordinates: Vec<f64> = line
                .split_whitespace()
                .skip(1)
                .map(|part| part.parse().expect("valid coordinate"))
                .collect();
            coordinates
                .try_into()
                .expect("each NIST particle has three coordinates")
        })
        .collect();
    assert_eq!(positions.len(), particle_count);
    assert_eq!(particle_count, 30);

    let system = LjSystem::from_state(
        8.0,
        3.0,
        positions.clone(),
        vec![[0.0; 3]; particle_count],
    )
    .expect("valid NIST cubic reference configuration");

    // NIST cuboid-cell configuration 4 publishes these rounded values:
    // U_pair* = -1.6790E+01, W_pair* = -4.6249E+01,
    // total U_LRC* = -5.4517E-01.
    // The energy and tail expectations below use higher precision retained
    // in the NIST-maintained FEASST regression example.
    assert!(
        (system.potential_energy() - (-16.790321304625856)).abs() < 1e-10,
        "pair energy = {}",
        system.potential_energy()
    );
    assert!(
        (system.pair_virial() - (-46.249)).abs() < 5e-4,
        "cached pair virial = {}",
        system.pair_virial()
    );
    assert!(
        (system.pairwise_virial() - (-46.249)).abs() < 5e-4,
        "direct pairwise virial = {}",
        system.pairwise_virial()
    );
    assert!(
        (system.pair_virial() - system.pairwise_virial()).abs() < 1e-10,
        "cached and direct pair virials differ"
    );

    // For a uniform infinitesimal dilation, W_pair = -dU/d(ln L).
    // The fixture has no pair near the cutoff, so the perturbation does not
    // change the active pair set.
    let scaled_energy = |factor: f64| {
        let scaled_positions: Vec<[f64; 3]> = positions
            .iter()
            .map(|position| {
                [
                    position[0] * factor,
                    position[1] * factor,
                    position[2] * factor,
                ]
            })
            .collect();
        LjSystem::from_state(
            8.0 * factor,
            3.0,
            scaled_positions,
            vec![[0.0; 3]; particle_count],
        )
        .expect("valid dilated NIST configuration")
        .potential_energy()
    };
    let epsilon = 1e-6;
    let numerical_virial =
        -(scaled_energy(1.0 + epsilon) - scaled_energy(1.0 - epsilon)) / (2.0 * epsilon);
    assert!(
        (numerical_virial - system.pair_virial()).abs() < 1e-6,
        "finite-difference virial {numerical_virial}, cached virial {}",
        system.pair_virial()
    );

    let total_tail_energy =
        particle_count as f64 * lj::tail_energy_per_particle(system.density(), 3.0);
    assert!(
        (total_tail_energy - (-0.5451660014945704)).abs() < 1e-12,
        "total LRC energy = {total_tail_energy}"
    );
}
