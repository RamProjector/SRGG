//! Comoving-coordinate contracts for the periodic particle-mesh solver.
//!
//! This module connects the mesh to `CosmologicalRunManifest` and supplies the
//! scale-factor/Hubble-rate state needed by a future kick-drift-kick integrator.
//! Gravity solve output is available now; particle advancement remains
//! intentionally separate until its expanding-coordinate discretization has
//! its own manufactured-solution tests.

use crate::{
    cosmological_run::CosmologicalRunManifest,
    math::Vec3d,
    particle_mesh::{
        MeshParticle, ParticleMeshError, ParticleMeshSolveReport, PeriodicParticleMesh,
    },
};

/// A particle with comoving position and physical peculiar velocity.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct ComovingParticle {
    pub position_comoving_m: Vec3d,
    pub peculiar_velocity_m_s: Vec3d,
    pub mass_kg: f64,
}

/// Validated cosmological state at one integration time.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct CosmologicalTimeStep {
    cosmic_time_s: f64,
    delta_time_s: f64,
    scale_factor: f64,
    hubble_rate_s_inverse: f64,
}

impl CosmologicalTimeStep {
    pub fn new(
        cosmic_time_s: f64,
        delta_time_s: f64,
        scale_factor: f64,
        hubble_rate_s_inverse: f64,
    ) -> Result<Self, CosmologicalParticleMeshError> {
        if !cosmic_time_s.is_finite()
            || !delta_time_s.is_finite()
            || !scale_factor.is_finite()
            || !hubble_rate_s_inverse.is_finite()
            || cosmic_time_s < 0.0
            || delta_time_s <= 0.0
            || !(0.0 < scale_factor && scale_factor <= 1.0)
            || hubble_rate_s_inverse <= 0.0
        {
            return Err(CosmologicalParticleMeshError::InvalidTimeStep);
        }
        Ok(Self {
            cosmic_time_s,
            delta_time_s,
            scale_factor,
            hubble_rate_s_inverse,
        })
    }

    pub const fn cosmic_time_seconds(self) -> f64 {
        self.cosmic_time_s
    }
    pub const fn delta_time_seconds(self) -> f64 {
        self.delta_time_s
    }
    pub const fn scale_factor(self) -> f64 {
        self.scale_factor
    }
    pub const fn hubble_rate_s_inverse(self) -> f64 {
        self.hubble_rate_s_inverse
    }
}

/// Computes the scale factor from the manifest's declared starting redshift.
pub fn initial_scale_factor(manifest: &CosmologicalRunManifest) -> f64 {
    1.0 / (1.0 + manifest.cosmology().initial_redshift())
}

/// Computes H(a) from the manifest's FLRW density parameters.
pub fn hubble_rate_at_scale_factor(
    manifest: &CosmologicalRunManifest,
    scale_factor: f64,
) -> Result<f64, CosmologicalParticleMeshError> {
    if !scale_factor.is_finite() || !(0.0 < scale_factor && scale_factor <= 1.0) {
        return Err(CosmologicalParticleMeshError::InvalidScaleFactor);
    }
    let cosmology = manifest.cosmology();
    let inverse_a = scale_factor.recip();
    let squared = cosmology.hubble_constant_s_inverse().powi(2)
        * (cosmology.omega_matter() * inverse_a.powi(3)
            + cosmology.omega_radiation() * inverse_a.powi(4)
            + cosmology.omega_curvature() * inverse_a.powi(2)
            + cosmology.omega_lambda());
    if !squared.is_finite() || squared <= 0.0 {
        return Err(CosmologicalParticleMeshError::InvalidScaleFactor);
    }
    Ok(squared.sqrt())
}

/// Periodic mesh bound to one immutable cosmological run manifest.
#[derive(Clone, Debug, PartialEq)]
pub struct CosmologicalParticleMesh {
    manifest: CosmologicalRunManifest,
    mesh: PeriodicParticleMesh,
    particles: Vec<ComovingParticle>,
    time_step: CosmologicalTimeStep,
}

impl CosmologicalParticleMesh {
    pub fn new(
        manifest: CosmologicalRunManifest,
        particles: Vec<ComovingParticle>,
    ) -> Result<Self, CosmologicalParticleMeshError> {
        validate_particles(&particles)?;
        let box_spec = manifest.box_spec();
        let mesh =
            PeriodicParticleMesh::new(box_spec.box_size().meters(), box_spec.mesh_cells() as usize)
                .map_err(CosmologicalParticleMeshError::Mesh)?;
        let scale_factor = initial_scale_factor(&manifest);
        let hubble_rate = hubble_rate_at_scale_factor(&manifest, scale_factor)?;
        let time_step = CosmologicalTimeStep::new(0.0, 1.0, scale_factor, hubble_rate)?;
        Ok(Self {
            manifest,
            mesh,
            particles,
            time_step,
        })
    }

    pub const fn manifest(&self) -> &CosmologicalRunManifest {
        &self.manifest
    }
    pub const fn time_step(&self) -> CosmologicalTimeStep {
        self.time_step
    }
    pub fn particles(&self) -> &[ComovingParticle] {
        &self.particles
    }
    pub fn mesh(&self) -> &PeriodicParticleMesh {
        &self.mesh
    }

    /// Updates the declared cosmological state without advancing particles.
    pub fn set_time_step(&mut self, time_step: CosmologicalTimeStep) {
        self.time_step = time_step;
    }

    /// Deposits comoving particles and solves the comoving Poisson equation.
    pub fn solve_gravity(
        &mut self,
        gravitational_constant: f64,
        max_iterations: usize,
        tolerance: f64,
    ) -> Result<ParticleMeshSolveReport, CosmologicalParticleMeshError> {
        let mesh_particles: Vec<_> = self
            .particles
            .iter()
            .map(|particle| MeshParticle {
                position_meters: particle.position_comoving_m,
                mass_kg: particle.mass_kg,
            })
            .collect();
        self.mesh
            .deposit_cic(&mesh_particles)
            .map_err(CosmologicalParticleMeshError::Mesh)?;
        self.mesh
            .solve_poisson_jacobi_with_source_scale(
                gravitational_constant,
                self.time_step.scale_factor.powi(2),
                max_iterations,
                tolerance,
            )
            .map_err(CosmologicalParticleMeshError::Mesh)
    }

    pub fn comoving_acceleration_at(
        &self,
        position_comoving_m: Vec3d,
    ) -> Result<Vec3d, CosmologicalParticleMeshError> {
        self.mesh
            .acceleration_at(position_comoving_m)
            .map_err(CosmologicalParticleMeshError::Mesh)
    }
}

fn validate_particles(particles: &[ComovingParticle]) -> Result<(), CosmologicalParticleMeshError> {
    if particles.iter().any(|particle| {
        !particle.position_comoving_m.is_finite()
            || !particle.peculiar_velocity_m_s.is_finite()
            || !particle.mass_kg.is_finite()
            || particle.mass_kg <= 0.0
    }) {
        return Err(CosmologicalParticleMeshError::InvalidParticle);
    }
    Ok(())
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum CosmologicalParticleMeshError {
    InvalidParticle,
    InvalidTimeStep,
    InvalidScaleFactor,
    Mesh(ParticleMeshError),
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        cosmological_run::{
            CosmologicalParameters, CosmologicalRunManifest, InitialConditionMethod,
            PeriodicBoxSpec, SourceRevision,
        },
        identity::WorldId,
        units::Length,
        world::WorldDefinition,
    };

    fn manifest() -> CosmologicalRunManifest {
        CosmologicalRunManifest::new(
            WorldDefinition::new(WorldId::new(1), 2, 1).unwrap(),
            PeriodicBoxSpec::new(Length::from_meters(10.0).unwrap(), 4, 4).unwrap(),
            CosmologicalParameters::new(2.2e-18, 0.3, 0.05, 0.0001, 0.0, 0.6999, 0.8, 0.96, 99.0)
                .unwrap(),
            InitialConditionMethod::SecondOrderLagrangian { version: 1 },
            SourceRevision::new("class/transfer-table", 1).unwrap(),
            1,
        )
        .unwrap()
    }

    #[test]
    fn manifest_derives_initial_scale_factor_and_hubble_rate() {
        let run = manifest();
        assert!((initial_scale_factor(&run) - 0.01).abs() < 1.0e-12);
        let hubble = hubble_rate_at_scale_factor(&run, 1.0).unwrap();
        assert!(hubble.is_finite() && hubble > 0.0);
    }

    #[test]
    fn comoving_mesh_uses_manifest_scale_factor_for_gravity_source() {
        let particles = vec![ComovingParticle {
            position_comoving_m: Vec3d::new(2.0, 3.0, 4.0),
            peculiar_velocity_m_s: Vec3d::ZERO,
            mass_kg: 1.0,
        }];
        let mut mesh = CosmologicalParticleMesh::new(manifest(), particles).unwrap();
        let report = mesh.solve_gravity(1.0, 30, 1.0e-9).unwrap();
        assert!(report.mean_density_kg_m3.is_finite());
        assert!(mesh
            .comoving_acceleration_at(Vec3d::new(1.0, 1.0, 1.0))
            .unwrap()
            .is_finite());
    }

    #[test]
    fn invalid_time_step_and_particle_are_rejected() {
        assert_eq!(
            CosmologicalTimeStep::new(0.0, 0.0, 0.01, 1.0),
            Err(CosmologicalParticleMeshError::InvalidTimeStep)
        );
        assert_eq!(
            CosmologicalParticleMesh::new(
                manifest(),
                vec![ComovingParticle {
                    position_comoving_m: Vec3d::ZERO,
                    peculiar_velocity_m_s: Vec3d::ZERO,
                    mass_kg: 0.0,
                }]
            ),
            Err(CosmologicalParticleMeshError::InvalidParticle)
        );
    }
}
