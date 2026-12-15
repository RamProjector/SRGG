//! Deterministic first-order Lagrangian (Zel'dovich) initial conditions.
//!
//! This is an executable reference generator, not a precision cosmology IC
//! pipeline. It accepts explicit dimensionless Fourier-mode amplitudes and
//! derives periodic displacements; it does not infer a transfer function,
//! Boltzmann evolution, Gaussian-field power spectrum, or 2LPT correction.

use crate::{
    cosmological_particle_mesh::ComovingParticle,
    cosmological_run::{CosmologicalRunManifest, InitialConditionMethod, InitialConditionStream},
    math::Vec3d,
    random::SeededRng,
};

/// One periodic Fourier mode of a dimensionless linear density realization.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct DensityMode {
    pub wave_number: [i32; 3],
    pub amplitude: f64,
}

impl DensityMode {
    pub fn new(wave_number: [i32; 3], amplitude: f64) -> Result<Self, InitialConditionError> {
        if wave_number == [0, 0, 0] || !amplitude.is_finite() {
            return Err(InitialConditionError::InvalidDensityMode);
        }
        Ok(Self {
            wave_number,
            amplitude,
        })
    }
}

/// Explicit controls for the deterministic reference generator.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct ZelDovichOptions {
    pub seed: u64,
    pub particle_mass_kg: f64,
    /// Global displacement multiplier in metres.
    pub displacement_scale_m: f64,
    /// Linear growth-rate approximation used for peculiar velocity.
    pub growth_rate: f64,
    /// Uniform particle-load jitter as a fraction of a lattice cell edge.
    /// Zero selects an exact lattice; values above 0.5 are rejected.
    pub particle_load_jitter_fraction: f64,
}

impl ZelDovichOptions {
    pub fn new(
        seed: u64,
        particle_mass_kg: f64,
        displacement_scale_m: f64,
        growth_rate: f64,
        particle_load_jitter_fraction: f64,
    ) -> Result<Self, InitialConditionError> {
        if !particle_mass_kg.is_finite()
            || particle_mass_kg <= 0.0
            || !displacement_scale_m.is_finite()
            || displacement_scale_m < 0.0
            || !growth_rate.is_finite()
            || growth_rate < 0.0
            || !particle_load_jitter_fraction.is_finite()
            || !(0.0..=0.5).contains(&particle_load_jitter_fraction)
        {
            return Err(InitialConditionError::InvalidOptions);
        }
        Ok(Self {
            seed,
            particle_mass_kg,
            displacement_scale_m,
            growth_rate,
            particle_load_jitter_fraction,
        })
    }
}

/// Generate a periodic lattice displaced by the supplied first-order modes.
pub fn generate_zeldovich(
    manifest: &CosmologicalRunManifest,
    modes: &[DensityMode],
    options: ZelDovichOptions,
) -> Result<Vec<ComovingParticle>, InitialConditionError> {
    if !matches!(
        manifest.initial_condition_method(),
        InitialConditionMethod::ZelDovich { .. }
    ) {
        return Err(InitialConditionError::MethodMismatch);
    }
    if modes.is_empty() {
        return Err(InitialConditionError::NoDensityModes);
    }
    let box_size = manifest.box_spec().box_size().meters();
    let particles_per_axis = manifest.box_spec().particles_per_axis() as usize;
    let particle_count = particles_per_axis
        .checked_mul(particles_per_axis)
        .and_then(|count| count.checked_mul(particles_per_axis))
        .ok_or(InitialConditionError::ResolutionOverflow)?;
    let cell_size = box_size / particles_per_axis as f64;
    if !cell_size.is_finite() || cell_size <= 0.0 {
        return Err(InitialConditionError::InvalidBox);
    }

    let world = manifest.world();
    let world_id = world.world_id().get();
    let base_seed = options.seed ^ world.seed() ^ world_id as u64 ^ (world_id >> 64) as u64;
    let mut density_rng = SeededRng::new(base_seed ^ InitialConditionStream::DensityModes.id());
    let phases: Vec<f64> = modes
        .iter()
        .map(|_| density_rng.next_f64() * std::f64::consts::TAU)
        .collect();
    let mut load_rng = SeededRng::new(base_seed ^ InitialConditionStream::ParticleLoad.id());
    let scale_factor = 1.0 / (1.0 + manifest.cosmology().initial_redshift());
    let hubble_rate = hubble_rate_at_scale_factor(manifest, scale_factor)?;
    let mut particles = Vec::with_capacity(particle_count);

    for x in 0..particles_per_axis {
        for y in 0..particles_per_axis {
            for z in 0..particles_per_axis {
                let jitter = |rng: &mut SeededRng| {
                    (rng.next_f64() - 0.5) * options.particle_load_jitter_fraction * cell_size
                };
                let q = Vec3d::new(
                    (x as f64 + 0.5) * cell_size + jitter(&mut load_rng),
                    (y as f64 + 0.5) * cell_size + jitter(&mut load_rng),
                    (z as f64 + 0.5) * cell_size + jitter(&mut load_rng),
                );
                let mut displacement = Vec3d::ZERO;
                for (mode, phase) in modes.iter().zip(&phases) {
                    let n = Vec3d::new(
                        mode.wave_number[0] as f64,
                        mode.wave_number[1] as f64,
                        mode.wave_number[2] as f64,
                    );
                    let norm = n.length();
                    let wave_vector = n * (std::f64::consts::TAU / box_size);
                    let phase_position = wave_vector.dot(q) + phase;
                    displacement += n / norm
                        * (-options.displacement_scale_m * mode.amplitude * phase_position.sin());
                }
                let position = wrap(q + displacement, box_size);
                let peculiar_velocity =
                    displacement * (scale_factor * hubble_rate * options.growth_rate);
                particles.push(ComovingParticle {
                    position_comoving_m: position,
                    peculiar_velocity_m_s: peculiar_velocity,
                    mass_kg: options.particle_mass_kg,
                });
            }
        }
    }
    Ok(particles)
}

fn hubble_rate_at_scale_factor(
    manifest: &CosmologicalRunManifest,
    scale_factor: f64,
) -> Result<f64, InitialConditionError> {
    let cosmology = manifest.cosmology();
    let inverse_a = scale_factor.recip();
    let squared = cosmology.hubble_constant_s_inverse().powi(2)
        * (cosmology.omega_matter() * inverse_a.powi(3)
            + cosmology.omega_radiation() * inverse_a.powi(4)
            + cosmology.omega_curvature() * inverse_a.powi(2)
            + cosmology.omega_lambda());
    if !squared.is_finite() || squared <= 0.0 {
        return Err(InitialConditionError::InvalidCosmology);
    }
    Ok(squared.sqrt())
}

fn wrap(value: Vec3d, box_size: f64) -> Vec3d {
    Vec3d::new(
        value.x.rem_euclid(box_size),
        value.y.rem_euclid(box_size),
        value.z.rem_euclid(box_size),
    )
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum InitialConditionError {
    InvalidDensityMode,
    InvalidOptions,
    MethodMismatch,
    NoDensityModes,
    ResolutionOverflow,
    InvalidBox,
    InvalidCosmology,
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        cosmological_run::{CosmologicalParameters, PeriodicBoxSpec, SourceRevision},
        identity::WorldId,
        units::Length,
        world::WorldDefinition,
    };

    fn manifest(method: InitialConditionMethod) -> CosmologicalRunManifest {
        CosmologicalRunManifest::new(
            WorldDefinition::new(WorldId::new(8), 9, 1).unwrap(),
            PeriodicBoxSpec::new(Length::from_meters(10.0).unwrap(), 4, 4).unwrap(),
            CosmologicalParameters::new(2.2e-18, 0.3, 0.05, 0.0001, 0.0, 0.6999, 0.8, 0.96, 99.0)
                .unwrap(),
            method,
            SourceRevision::new("class/transfer-table", 1).unwrap(),
            1,
        )
        .unwrap()
    }

    fn options(seed: u64, jitter: f64) -> ZelDovichOptions {
        ZelDovichOptions::new(seed, 2.0, 0.01, 1.0, jitter).unwrap()
    }

    #[test]
    fn same_manifest_seed_and_modes_replay_exactly() {
        let run = manifest(InitialConditionMethod::ZelDovich { version: 1 });
        let modes = vec![DensityMode::new([1, 0, 0], 0.2).unwrap()];
        let first = generate_zeldovich(&run, &modes, options(42, 0.2)).unwrap();
        let second = generate_zeldovich(&run, &modes, options(42, 0.2)).unwrap();
        assert_eq!(first, second);
        assert_eq!(first.len(), 64);
        assert!(first.iter().all(|particle| {
            (0.0..10.0).contains(&particle.position_comoving_m.x)
                && particle.position_comoving_m.is_finite()
                && particle.peculiar_velocity_m_s.is_finite()
        }));
    }

    #[test]
    fn particle_load_and_density_streams_are_seed_sensitive_but_mass_conserving() {
        let run = manifest(InitialConditionMethod::ZelDovich { version: 1 });
        let modes = vec![DensityMode::new([1, 1, 0], 0.1).unwrap()];
        let first = generate_zeldovich(&run, &modes, options(1, 0.25)).unwrap();
        let other = generate_zeldovich(&run, &modes, options(2, 0.25)).unwrap();
        assert_ne!(first, other);
        assert_eq!(first.iter().map(|p| p.mass_kg).sum::<f64>(), 128.0);
    }

    #[test]
    fn reference_generator_rejects_2lpt_manifest_and_bad_modes() {
        let run = manifest(InitialConditionMethod::SecondOrderLagrangian { version: 1 });
        assert_eq!(
            generate_zeldovich(
                &run,
                &[DensityMode::new([1, 0, 0], 0.1).unwrap()],
                options(1, 0.0)
            ),
            Err(InitialConditionError::MethodMismatch)
        );
        assert_eq!(
            DensityMode::new([0, 0, 0], 0.1),
            Err(InitialConditionError::InvalidDensityMode)
        );
    }
}
