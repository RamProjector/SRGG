//! Lennard-Jones 12-6 pair interaction in reduced units.

use std::f64::consts::PI;

/// Cutoff used by the NIST molecular dynamics reference runs (3 sigma).
pub const NIST_CUTOFF: f64 = 3.0;

/// Pair energy `4 (r^-12 - r^-6)` for squared separation `r2`.
#[inline]
pub fn pair_energy(r2: f64) -> f64 {
    let i2 = 1.0 / r2;
    let i6 = i2 * i2 * i2;
    4.0 * i6 * (i6 - 1.0)
}

/// Returns `(energy, virial, force_over_r)` for squared separation `r2`.
///
/// `virial` is `r . F = 24 (2 r^-12 - r^-6)`; `force_over_r` is `F / r`, so the
/// force vector on particle i from j is `force_over_r * (r_i - r_j)`.
#[inline]
pub fn pair_terms(r2: f64) -> (f64, f64, f64) {
    let i2 = 1.0 / r2;
    let i6 = i2 * i2 * i2;
    let energy = 4.0 * i6 * (i6 - 1.0);
    let virial = 24.0 * i6 * (2.0 * i6 - 1.0);
    (energy, virial, virial * i2)
}

/// Long-range energy correction per particle for a uniform fluid beyond
/// `cutoff`: `(8/3) pi rho [ (1/3) rc^-9 - rc^-3 ]`.
pub fn tail_energy_per_particle(density: f64, cutoff: f64) -> f64 {
    (8.0 / 3.0) * PI * density * ((1.0 / 3.0) * cutoff.powi(-9) - cutoff.powi(-3))
}

/// Long-range pressure correction: `(16/3) pi rho^2 [ (2/3) rc^-9 - rc^-3 ]`.
pub fn tail_pressure(density: f64, cutoff: f64) -> f64 {
    (16.0 / 3.0) * PI * density * density * ((2.0 / 3.0) * cutoff.powi(-9) - cutoff.powi(-3))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn pair_terms_match_analytic_value_at_two_sigma() {
        let (energy, virial, force_over_r) = pair_terms(4.0);
        assert!((energy + 0.0615234375).abs() < 1e-15);
        assert!((virial + 0.36328125).abs() < 1e-15);
        assert!((force_over_r + 0.0908203125).abs() < 1e-15);
    }

    #[test]
    fn minimum_is_at_two_to_the_sixth_root() {
        let r_min = 2.0_f64.powf(1.0 / 6.0);
        let (e, w, _) = pair_terms(r_min * r_min);
        assert!((e + 1.0).abs() < 1e-12, "well depth is -epsilon");
        assert!(w.abs() < 1e-12, "force vanishes at the minimum");
    }

    #[test]
    fn energy_is_zero_at_sigma() {
        assert!(pair_energy(1.0).abs() < 1e-15);
    }

    #[test]
    fn tail_corrections_are_negative_and_small_at_three_sigma() {
        let u = tail_energy_per_particle(0.84, NIST_CUTOFF);
        let p = tail_pressure(0.84, NIST_CUTOFF);
        assert!(u < 0.0 && u > -0.5, "u_tail = {u}");
        assert!(p < 0.0 && p > -1.0, "p_tail = {p}");
    }
}
