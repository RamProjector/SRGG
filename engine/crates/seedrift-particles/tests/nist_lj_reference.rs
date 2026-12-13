//! Validation against the NIST Lennard-Jones molecular dynamics reference.
//!
//! Source: NIST Standard Reference Simulation Website, "Lennard-Jones fluid:
//! molecular dynamics results" (https://mmlapps.nist.gov/srs/LJ_PURE/md.htm).
//! Method there: NVE, velocity Verlet, dt* = 0.005, N = 500, cutoff 3 sigma
//! (plain truncation) plus standard long-range corrections, virial pressure,
//! isotherm T* ~ 0.851. Reported: potential energy per particle U* and
//! pressure p*.
//!
//! The run is slow in debug builds, so it is ignored by default:
//! `cargo test -p seedrift-particles --release -- --ignored --nocapture`

use seedrift_particles::{lj::NIST_CUTOFF, LjSystem};

/// (density, U*, p*) from the NIST table.
const REFERENCE: [(f64, f64, f64); 3] = [
    (0.776, -5.517, 0.030),
    (0.840, -5.909, 0.910),
    (0.900, -6.234, 2.544),
];
const T_REF: f64 = 0.851;
const DT: f64 = 0.005;

// Tolerances fixed before looking at results. The NIST uncertainties are
// ~0.001 (U) and ~0.006 (p) at one sigma; ours are looser because this run is
// shorter, uses one seed, and T* wanders a little in NVE.
const T_TOL: f64 = 0.03;
const U_TOL: f64 = 0.05;
const P_TOL: f64 = 0.20;

#[test]
#[ignore = "slow; run with --release -- --ignored"]
fn lj_md_matches_nist_reference_isotherm() {
    for (rho, u_ref, p_ref) in REFERENCE {
        let mut s = LjSystem::fcc_lattice(5, rho, 1.5, NIST_CUTOFF, 2024).unwrap();
        assert_eq!(s.len(), 500);

        // Melt the lattice well above the freezing line, then quench and
        // equilibrate with velocity rescaling. (At rho = 0.9 an FCC start that
        // is never melted stays crystalline and gives the wrong state.)
        for step in 0..3000 {
            s.step(DT).unwrap();
            if step % 5 == 0 {
                s.rescale_temperature(3.0).unwrap();
            }
        }
        for step in 0..6000 {
            s.step(DT).unwrap();
            if step % 5 == 0 {
                s.rescale_temperature(T_REF).unwrap();
            }
        }
        // Choose the NVE energy so the mean temperature lands near T_REF, as
        // the reference runs do: run NVE, measure the mean T, rescale, repeat.
        for _ in 0..3 {
            let mut t_acc = 0.0;
            for step in 0..1500 {
                s.step(DT).unwrap();
                if step % 10 == 0 {
                    t_acc += s.temperature();
                }
            }
            s.rescale_temperature(T_REF * T_REF / (t_acc / 150.0))
                .unwrap();
        }
        let (mut t_sum, mut u_sum, mut p_sum, mut samples) = (0.0, 0.0, 0.0, 0.0);
        for step in 0..12000 {
            s.step(DT).unwrap();
            if step % 10 == 0 {
                t_sum += s.temperature();
                u_sum += s.potential_per_particle();
                p_sum += s.pressure();
                samples += 1.0;
            }
        }
        let (t, u, p) = (t_sum / samples, u_sum / samples, p_sum / samples);
        println!(
            "rho {rho}: T {t:.3} (ref {T_REF})  U {u:.3} (ref {u_ref})  p {p:.3} (ref {p_ref})"
        );
        assert!((t - T_REF).abs() < T_TOL, "rho {rho}: T {t}");
        assert!((u - u_ref).abs() < U_TOL, "rho {rho}: U {u} vs {u_ref}");
        assert!((p - p_ref).abs() < P_TOL, "rho {rho}: p {p} vs {p_ref}");
    }
}
