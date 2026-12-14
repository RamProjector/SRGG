//! Periodic Lennard-Jones system integrated with velocity Verlet.

use std::fmt;

use seedrift_core::SeededRng;

use crate::lj;

/// Errors for invalid system construction.
#[derive(Debug, Clone, PartialEq)]
pub enum ParticlesError {
    /// A parameter was non-finite, non-positive, or inconsistent.
    InvalidParameter(&'static str),
    /// The interaction cutoff exceeds half the periodic box, so the
    /// minimum-image convention would be wrong.
    CutoffExceedsHalfBox,
    /// Two particles occupy the same periodic position.
    OverlappingParticles,
    /// The time step is invalid or its displacement can alias periodically.
    InvalidTimeStep,
    /// The requested kinetic temperature is non-finite or negative.
    InvalidTemperatureTarget,
    /// A positive temperature cannot be reached from zero kinetic energy.
    ZeroKineticEnergy,
    /// A numerical operation produced a non-finite result.
    NonFiniteState,
}

impl fmt::Display for ParticlesError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidParameter(what) => write!(f, "invalid parameter: {what}"),
            Self::CutoffExceedsHalfBox => write!(f, "cutoff exceeds half the box length"),
            Self::OverlappingParticles => write!(f, "two particles occupy the same position"),
            Self::InvalidTimeStep => {
                write!(f, "time step is invalid or exceeds the displacement bound")
            }
            Self::InvalidTemperatureTarget => {
                write!(f, "temperature target must be finite and non-negative")
            }
            Self::ZeroKineticEnergy => write!(
                f,
                "cannot rescale zero kinetic energy to a positive temperature"
            ),
            Self::NonFiniteState => write!(f, "non-finite numerical state"),
        }
    }
}

impl std::error::Error for ParticlesError {}

/// N particles in a cubic periodic box, reduced Lennard-Jones units.
#[derive(Debug, Clone)]
pub struct LjSystem {
    box_len: f64,
    cutoff: f64,
    pos: Vec<[f64; 3]>,
    vel: Vec<[f64; 3]>,
    force: Vec<[f64; 3]>,
    potential: f64,
    virial: f64,
    pairs_in_range: usize,
    list_cut: f64,
    neighbors: Vec<(u32, u32)>,
    ref_pos: Vec<[f64; 3]>,
}

/// Extra shell beyond the cutoff kept in the Verlet neighbor list.
const SKIN: f64 = 0.3;

impl LjSystem {
    /// Builds a system from explicit positions and velocities.
    pub fn from_state(
        box_len: f64,
        cutoff: f64,
        pos: Vec<[f64; 3]>,
        vel: Vec<[f64; 3]>,
    ) -> Result<Self, ParticlesError> {
        if !(box_len.is_finite() && box_len > 0.0) {
            return Err(ParticlesError::InvalidParameter("box length"));
        }
        if !(cutoff.is_finite() && cutoff > 0.0) {
            return Err(ParticlesError::InvalidParameter("cutoff"));
        }
        if pos.len() < 2 || pos.len() != vel.len() || pos.len() > u32::MAX as usize {
            return Err(ParticlesError::InvalidParameter("particle arrays"));
        }
        if pos
            .iter()
            .chain(vel.iter())
            .any(|v| v.iter().any(|c| !c.is_finite()))
        {
            return Err(ParticlesError::InvalidParameter("non-finite state"));
        }
        if cutoff > 0.5 * box_len {
            return Err(ParticlesError::CutoffExceedsHalfBox);
        }
        let n = pos.len();
        let mut system = Self {
            box_len,
            cutoff,
            pos,
            vel,
            force: vec![[0.0; 3]; n],
            potential: 0.0,
            virial: 0.0,
            pairs_in_range: 0,
            list_cut: (cutoff + SKIN).min(0.5 * box_len),
            neighbors: Vec::new(),
            ref_pos: Vec::new(),
        };
        for p in &mut system.pos {
            for c in p.iter_mut() {
                *c -= box_len * (*c / box_len).floor();
            }
        }
        for i in 0..n {
            for j in (i + 1)..n {
                if system.min_image_d2(&system.pos[i], &system.pos[j]) == 0.0 {
                    return Err(ParticlesError::OverlappingParticles);
                }
            }
        }
        system.compute_forces();
        if !system.numerical_state_is_finite() {
            return Err(ParticlesError::NonFiniteState);
        }
        Ok(system)
    }

    /// FCC lattice of `4 * cells^3` particles at reduced `density`, with
    /// Maxwell-Boltzmann velocities at `temperature` (zero net momentum).
    pub fn fcc_lattice(
        cells: usize,
        density: f64,
        temperature: f64,
        cutoff: f64,
        seed: u64,
    ) -> Result<Self, ParticlesError> {
        if cells == 0 {
            return Err(ParticlesError::InvalidParameter("cells"));
        }
        if !(density.is_finite() && density > 0.0) {
            return Err(ParticlesError::InvalidParameter("density"));
        }
        if !(temperature.is_finite() && temperature >= 0.0) {
            return Err(ParticlesError::InvalidParameter("temperature"));
        }
        let particle_count = cells
            .checked_mul(cells)
            .and_then(|square| square.checked_mul(cells))
            .and_then(|cube| cube.checked_mul(4))
            .ok_or(ParticlesError::InvalidParameter("cell count"))?;
        let a = (4.0 / density).cbrt();
        let box_len = a * cells as f64;
        if !box_len.is_finite() {
            return Err(ParticlesError::InvalidParameter("box length"));
        }
        let basis = [
            [0.0, 0.0, 0.0],
            [0.5, 0.5, 0.0],
            [0.5, 0.0, 0.5],
            [0.0, 0.5, 0.5],
        ];
        let mut pos = Vec::with_capacity(particle_count);
        for ix in 0..cells {
            for iy in 0..cells {
                for iz in 0..cells {
                    for b in &basis {
                        pos.push([
                            (ix as f64 + b[0]) * a,
                            (iy as f64 + b[1]) * a,
                            (iz as f64 + b[2]) * a,
                        ]);
                    }
                }
            }
        }
        let mut rng = SeededRng::new(seed);
        let vel: Vec<[f64; 3]> = pos
            .iter()
            .map(|_| [gaussian(&mut rng), gaussian(&mut rng), gaussian(&mut rng)])
            .collect();
        let mut system = Self::from_state(box_len, cutoff, pos, vel)?;
        system.remove_drift();
        system.rescale_temperature(temperature)?;
        Ok(system)
    }

    pub fn len(&self) -> usize {
        self.pos.len()
    }

    pub fn is_empty(&self) -> bool {
        self.pos.is_empty()
    }

    pub fn box_len(&self) -> f64 {
        self.box_len
    }

    pub fn density(&self) -> f64 {
        self.len() as f64 / self.volume()
    }

    pub fn volume(&self) -> f64 {
        self.box_len.powi(3)
    }

    pub fn positions(&self) -> &[[f64; 3]] {
        &self.pos
    }

    pub fn velocities(&self) -> &[[f64; 3]] {
        &self.vel
    }

    pub fn kinetic_energy(&self) -> f64 {
        0.5 * self
            .vel
            .iter()
            .map(|v| v[0] * v[0] + v[1] * v[1] + v[2] * v[2])
            .sum::<f64>()
    }

    /// Kinetic temperature using `3N - 3` degrees of freedom (fixed momentum).
    pub fn temperature(&self) -> f64 {
        2.0 * self.kinetic_energy() / (3.0 * (self.len() as f64 - 1.0))
    }

    /// Total truncated potential energy, without the tail correction.
    pub fn potential_energy(&self) -> f64 {
        self.potential
    }

    /// Potential energy of the *shifted* potential (continuous at the cutoff).
    ///
    /// The plain truncated potential jumps by `-u(rc)` whenever a pair crosses
    /// the cutoff, so total energy is only conserved for the shifted form. The
    /// forces are identical for both.
    pub fn potential_energy_shifted(&self) -> f64 {
        self.potential - self.pairs_in_range as f64 * lj::pair_energy(self.cutoff * self.cutoff)
    }

    /// Potential energy per particle including the long-range correction.
    pub fn potential_per_particle(&self) -> f64 {
        self.potential / self.len() as f64
            + lj::tail_energy_per_particle(self.density(), self.cutoff)
    }

    /// Virial pressure `(2K + W) / (3V)` plus the long-range correction.
    pub fn pressure(&self) -> f64 {
        (2.0 * self.kinetic_energy() + self.virial) / (3.0 * self.volume())
            + lj::tail_pressure(self.density(), self.cutoff)
    }

    /// Cached configurational virial from the most recent neighbor-list force evaluation.
    ///
    /// This is the truncated-potential pair contribution only; it excludes
    /// the analytic long-range pressure correction.
    pub fn pair_virial(&self) -> f64 {
        self.virial
    }

    /// Independently recomputes the configurational virial by enumerating every
    /// unique particle pair, without reading the cached Verlet neighbor list,
    /// force array, or accumulated virial.
    ///
    /// This is an O(N^2) diagnostic intended for estimator cross-checks.
    /// It uses the same minimum-image convention and strict force cutoff as
    /// the production interaction model, then applies the same homogeneous
    /// long-range pressure correction as pressure().
    pub fn pairwise_virial(&self) -> f64 {
        let cutoff2 = self.cutoff * self.cutoff;
        let mut virial = 0.0;
        for i in 0..self.pos.len() {
            for j in (i + 1)..self.pos.len() {
                let mut r2 = 0.0;
                for k in 0..3 {
                    let mut delta = self.pos[i][k] - self.pos[j][k];
                    delta -= self.box_len * (delta / self.box_len).round();
                    r2 += delta * delta;
                }
                if r2 < cutoff2 {
                    let inverse_r2 = 1.0 / r2;
                    let inverse_r6 = inverse_r2 * inverse_r2 * inverse_r2;
                    virial += 24.0 * inverse_r6 * (2.0 * inverse_r6 - 1.0);
                }
            }
        }
        virial
    }

    /// Pressure recomputed from kinetic energy and the independent O(N^2)
    /// pairwise virial diagnostic. Does not use the cached neighbor-list virial.
    pub fn pressure_pairwise(&self) -> f64 {
        (2.0 * self.kinetic_energy() + self.pairwise_virial()) / (3.0 * self.volume())
            + lj::tail_pressure(self.density(), self.cutoff)
    }

    /// Total linear momentum (unit mass).
    pub fn total_momentum(&self) -> [f64; 3] {
        let mut p = [0.0; 3];
        for v in &self.vel {
            for (pk, vk) in p.iter_mut().zip(v) {
                *pk += vk;
            }
        }
        p
    }

    /// Per-particle force from the most recent force evaluation.
    pub fn forces(&self) -> &[[f64; 3]] {
        &self.force
    }

    /// Scales velocities so the kinetic temperature equals `target`.
    pub fn rescale_temperature(&mut self, target: f64) -> Result<(), ParticlesError> {
        if !target.is_finite() || target < 0.0 {
            return Err(ParticlesError::InvalidTemperatureTarget);
        }
        let current = self.temperature();
        if !current.is_finite() {
            return Err(ParticlesError::NonFiniteState);
        }
        if current == 0.0 {
            return if target == 0.0 {
                Ok(())
            } else {
                Err(ParticlesError::ZeroKineticEnergy)
            };
        }
        let scale = (target / current).sqrt();
        for velocity in &mut self.vel {
            for component in velocity.iter_mut() {
                *component *= scale;
            }
        }
        if self
            .vel
            .iter()
            .flatten()
            .all(|component| component.is_finite())
        {
            Ok(())
        } else {
            Err(ParticlesError::NonFiniteState)
        }
    }

    fn remove_drift(&mut self) {
        let n = self.len() as f64;
        let p = self.total_momentum();
        for v in &mut self.vel {
            for k in 0..3 {
                v[k] -= p[k] / n;
            }
        }
    }

    /// Advances one velocity Verlet step of size `dt` (reduced time units).
    ///
    /// The single-step displacement bound prevents periodic aliasing in the
    /// minimum-image neighbour-list displacement tracker.
    pub fn step(&mut self, dt: f64) -> Result<(), ParticlesError> {
        if !dt.is_finite() || dt <= 0.0 {
            return Err(ParticlesError::InvalidTimeStep);
        }
        let half = 0.5 * dt;
        let displacement_limit2 = 0.25 * self.box_len * self.box_len;
        for i in 0..self.pos.len() {
            let mut displacement2 = 0.0;
            for k in 0..3 {
                let half_velocity = self.vel[i][k] + half * self.force[i][k];
                let displacement = dt * half_velocity;
                displacement2 += displacement * displacement;
            }
            if !displacement2.is_finite() || displacement2 >= displacement_limit2 {
                return Err(ParticlesError::InvalidTimeStep);
            }
        }
        for i in 0..self.pos.len() {
            for k in 0..3 {
                self.vel[i][k] += half * self.force[i][k];
                let x = self.pos[i][k] + dt * self.vel[i][k];
                self.pos[i][k] = x - self.box_len * (x / self.box_len).floor();
            }
        }
        self.compute_forces();
        if !self.numerical_state_is_finite() {
            return Err(ParticlesError::NonFiniteState);
        }
        for i in 0..self.pos.len() {
            for k in 0..3 {
                self.vel[i][k] += half * self.force[i][k];
            }
        }
        if self
            .vel
            .iter()
            .flatten()
            .all(|component| component.is_finite())
        {
            Ok(())
        } else {
            Err(ParticlesError::NonFiniteState)
        }
    }

    /// Squared minimum-image distance between two positions.
    fn min_image_d2(&self, a: &[f64; 3], b: &[f64; 3]) -> f64 {
        let l = self.box_len;
        a.iter()
            .zip(b)
            .map(|(x, y)| {
                let mut d = x - y;
                d -= l * (d / l).round();
                d * d
            })
            .sum()
    }

    /// True when any particle moved more than half the skin since the list
    /// was built, so a pair outside the list could now be inside the cutoff.
    fn needs_rebuild(&self) -> bool {
        if self.ref_pos.len() != self.pos.len() {
            return true;
        }
        let half_skin = 0.5 * (self.list_cut - self.cutoff);
        let limit = half_skin * half_skin;
        self.pos
            .iter()
            .zip(&self.ref_pos)
            .any(|(p, r)| self.min_image_d2(p, r) > limit)
    }

    fn rebuild_neighbors(&mut self) {
        let n = self.pos.len();
        let list_cut2 = self.list_cut * self.list_cut;
        self.neighbors.clear();
        for i in 0..n {
            for j in (i + 1)..n {
                let close = self.min_image_d2(&self.pos[i], &self.pos[j]) < list_cut2;
                if close {
                    self.neighbors.push((i as u32, j as u32));
                }
            }
        }
        self.ref_pos = self.pos.clone();
    }

    /// Recomputes forces, potential energy and virial (minimum image) from a
    /// Verlet neighbor list that is rebuilt whenever it could be stale.
    pub fn compute_forces(&mut self) {
        if self.needs_rebuild() {
            self.rebuild_neighbors();
        }
        self.force.fill([0.0; 3]);
        let rc2 = self.cutoff * self.cutoff;
        let l = self.box_len;
        let (mut potential, mut virial, mut pairs) = (0.0, 0.0, 0usize);
        let neighbors = std::mem::take(&mut self.neighbors);
        for &(i, j) in &neighbors {
            let (i, j) = (i as usize, j as usize);
            let mut d = [0.0; 3];
            let mut r2 = 0.0;
            for (k, dk) in d.iter_mut().enumerate() {
                let mut x = self.pos[i][k] - self.pos[j][k];
                x -= l * (x / l).round();
                *dk = x;
                r2 += x * x;
            }
            if r2 < rc2 {
                let (e, w, f_over_r) = lj::pair_terms(r2);
                potential += e;
                virial += w;
                pairs += 1;
                for (k, dk) in d.iter().enumerate() {
                    self.force[i][k] += f_over_r * dk;
                    self.force[j][k] -= f_over_r * dk;
                }
            }
        }
        self.neighbors = neighbors;
        self.potential = potential;
        self.virial = virial;
        self.pairs_in_range = pairs;
    }

    fn numerical_state_is_finite(&self) -> bool {
        self.pos
            .iter()
            .flatten()
            .all(|component| component.is_finite())
            && self
                .vel
                .iter()
                .flatten()
                .all(|component| component.is_finite())
            && self.potential.is_finite()
            && self.virial.is_finite()
            && self
                .force
                .iter()
                .flatten()
                .all(|component| component.is_finite())
    }

    /// Reference O(N^2) evaluation used to check the neighbor list.
    #[cfg(test)]
    fn brute_force(&self) -> (Vec<[f64; 3]>, f64, f64) {
        let rc2 = self.cutoff * self.cutoff;
        let n = self.pos.len();
        let mut force = vec![[0.0; 3]; n];
        let (mut potential, mut virial) = (0.0, 0.0);
        for i in 0..n {
            for j in (i + 1)..n {
                let r2 = self.min_image_d2(&self.pos[i], &self.pos[j]);
                if r2 < rc2 {
                    let mut d = [0.0; 3];
                    for (k, dk) in d.iter_mut().enumerate() {
                        let mut x = self.pos[i][k] - self.pos[j][k];
                        x -= self.box_len * (x / self.box_len).round();
                        *dk = x;
                    }
                    let (e, w, f_over_r) = lj::pair_terms(r2);
                    potential += e;
                    virial += w;
                    for (k, dk) in d.iter().enumerate() {
                        force[i][k] += f_over_r * dk;
                        force[j][k] -= f_over_r * dk;
                    }
                }
            }
        }
        (force, potential, virial)
    }
}

/// Standard normal deviate by the Box-Muller transform.
fn gaussian(rng: &mut SeededRng) -> f64 {
    let u1 = 1.0 - rng.next_f64();
    let u2 = rng.next_f64();
    (-2.0 * u1.ln()).sqrt() * (std::f64::consts::TAU * u2).cos()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn jittered_lattice() -> LjSystem {
        let mut rng = SeededRng::new(7);
        let spacing = 1.3;
        let mut pos = Vec::new();
        for ix in 0..3 {
            for iy in 0..3 {
                for iz in 0..3 {
                    let j = |r: &mut SeededRng| (r.next_f64() - 0.5) * 0.3;
                    pos.push([
                        ix as f64 * spacing + j(&mut rng),
                        iy as f64 * spacing + j(&mut rng),
                        iz as f64 * spacing + j(&mut rng),
                    ]);
                }
            }
        }
        let vel = vec![[0.0; 3]; pos.len()];
        LjSystem::from_state(3.9, 1.9, pos, vel).unwrap()
    }

    #[test]
    fn forces_equal_negative_energy_gradient() {
        let base = jittered_lattice();
        let h = 1e-6;
        for &(i, k) in &[(0usize, 0usize), (5, 1), (13, 2), (26, 0)] {
            let mut plus = base.clone();
            plus.pos[i][k] += h;
            plus.compute_forces();
            let mut minus = base.clone();
            minus.pos[i][k] -= h;
            minus.compute_forces();
            let numeric = -(plus.potential_energy() - minus.potential_energy()) / (2.0 * h);
            let analytic = base.forces()[i][k];
            assert!(
                (numeric - analytic).abs() < 1e-5 * (1.0 + analytic.abs()),
                "particle {i} axis {k}: numeric {numeric}, analytic {analytic}"
            );
        }
    }

    #[test]
    fn net_force_is_zero() {
        let s = jittered_lattice();
        let mut total = [0.0; 3];
        for f in s.forces() {
            for k in 0..3 {
                total[k] += f[k];
            }
        }
        assert!(total.iter().all(|c| c.abs() < 1e-10), "{total:?}");
    }

    #[test]
    fn two_particle_virial_and_pressure_match_analytic_values() {
        let system = LjSystem::from_state(
            10.0,
            3.0,
            vec![[1.0, 1.0, 1.0], [3.0, 1.0, 1.0]],
            vec![[0.0; 3]; 2],
        )
        .unwrap();
        let expected_virial = -0.36328125;
        assert!((system.virial - expected_virial).abs() < 1e-14);
        let expected_pressure = expected_virial / (3.0 * system.volume())
            + lj::tail_pressure(system.density(), system.cutoff);
        assert!((system.pressure() - expected_pressure).abs() < 1e-14);
    }

    #[test]
    fn nve_conserves_energy_and_momentum() {
        let mut s = LjSystem::fcc_lattice(3, 0.8, 1.0, 2.5, 11).unwrap();
        let e0 = s.kinetic_energy() + s.potential_energy_shifted();
        for _ in 0..500 {
            s.step(0.002).unwrap();
        }
        let e1 = s.kinetic_energy() + s.potential_energy_shifted();
        let drift = (e1 - e0).abs() / s.len() as f64;
        assert!(drift < 1e-4, "energy drift per particle {drift}");
        assert!(s.total_momentum().iter().all(|c| c.abs() < 1e-9));
    }

    #[test]
    fn same_seed_gives_identical_trajectories() {
        let run = || {
            let mut s = LjSystem::fcc_lattice(3, 0.7, 1.2, 2.0, 99).unwrap();
            for _ in 0..50 {
                s.step(0.003).unwrap();
            }
            s.positions().to_vec()
        };
        assert_eq!(run(), run());
    }

    #[test]
    fn initial_temperature_matches_request() {
        let s = LjSystem::fcc_lattice(3, 0.8, 1.5, 2.5, 3).unwrap();
        assert!((s.temperature() - 1.5).abs() < 1e-12);
        assert_eq!(s.len(), 108);
    }

    #[test]
    fn direct_pairwise_pressure_matches_neighbor_pressure_on_initial_state() {
        let system = LjSystem::fcc_lattice(5, 0.9, 0.851, 3.0, 0x150A_2026).unwrap();
        let direct_virial = system.pairwise_virial();
        assert!((direct_virial - system.virial).abs() < 1e-10);
        assert!((system.pressure_pairwise() - system.pressure()).abs() < 1e-12);
    }

    #[test]
    fn direct_pairwise_pressure_tracks_neighbor_pressure_during_dynamics() {
        let mut system = LjSystem::fcc_lattice(5, 0.84, 0.851, 3.0, 0x150A_2026).unwrap();
        for step in 0..500 {
            system.step(0.002).unwrap();
            if step % 20 == 0 {
                let direct = system.pressure_pairwise();
                let cached = system.pressure();
                assert!(
                    (direct - cached).abs() < 1e-9,
                    "step {step}: direct {direct}, cached {cached}"
                );
            }
        }
    }

    #[test]
    fn neighbor_list_matches_brute_force_through_a_run() {
        let mut s = LjSystem::fcc_lattice(3, 0.8, 1.2, 2.0, 5).unwrap();
        for step in 0..300 {
            s.step(0.004).unwrap();
            if step % 25 == 0 {
                let (force, potential, virial) = s.brute_force();
                assert!((potential - s.potential).abs() < 1e-8, "step {step}");
                assert!((virial - s.virial).abs() < 1e-8, "step {step}");
                for (a, b) in force.iter().zip(s.forces()) {
                    for k in 0..3 {
                        assert!((a[k] - b[k]).abs() < 1e-9, "step {step}");
                    }
                }
            }
        }
    }

    #[test]
    fn rejects_coincident_particles() {
        let result = LjSystem::from_state(
            10.0,
            2.0,
            vec![[1.0, 1.0, 1.0], [1.0, 1.0, 1.0]],
            vec![[0.0; 3]; 2],
        );
        assert_eq!(result.unwrap_err(), ParticlesError::OverlappingParticles);
    }

    #[test]
    fn rejects_invalid_time_steps_and_temperature_targets() {
        let mut system = LjSystem::fcc_lattice(3, 0.8, 1.0, 2.0, 4).unwrap();
        assert_eq!(system.step(0.0), Err(ParticlesError::InvalidTimeStep));
        assert_eq!(system.step(-0.1), Err(ParticlesError::InvalidTimeStep));
        assert_eq!(system.step(f64::NAN), Err(ParticlesError::InvalidTimeStep));
        assert_eq!(
            system.rescale_temperature(f64::INFINITY),
            Err(ParticlesError::InvalidTemperatureTarget)
        );
        assert_eq!(
            system.rescale_temperature(-1.0),
            Err(ParticlesError::InvalidTemperatureTarget)
        );
    }

    #[test]
    fn zero_temperature_state_cannot_be_rescaled_up() {
        let mut system = LjSystem::fcc_lattice(3, 0.8, 0.0, 2.0, 4).unwrap();
        assert_eq!(
            system.rescale_temperature(1.0),
            Err(ParticlesError::ZeroKineticEnergy)
        );
        assert!(system.rescale_temperature(0.0).is_ok());
    }

    #[test]
    fn rejects_bad_parameters() {
        assert_eq!(
            LjSystem::fcc_lattice(2, 0.8, 1.0, 5.0, 1).unwrap_err(),
            ParticlesError::CutoffExceedsHalfBox
        );
        assert!(LjSystem::fcc_lattice(0, 0.8, 1.0, 2.0, 1).is_err());
        assert!(LjSystem::fcc_lattice(2, -1.0, 1.0, 2.0, 1).is_err());
        assert!(LjSystem::fcc_lattice(2, 0.8, f64::NAN, 2.0, 1).is_err());
    }
}
