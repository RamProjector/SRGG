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

/// Diagnostics from one accepted comoving kick-drift-kick step.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct CosmologicalStepReport {
    pub previous_cosmic_time_s: f64,
    pub new_cosmic_time_s: f64,
    pub previous_scale_factor: f64,
    pub new_scale_factor: f64,
    pub maximum_comoving_displacement_m: f64,
    pub maximum_peculiar_speed_m_s: f64,
}

/// Dimensionless limits used to screen an explicit comoving timestep.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct CosmologicalTimestepLimits {
    pub maximum_cell_displacement_fraction: f64,
    pub maximum_expansion_fraction: f64,
}

impl CosmologicalTimestepLimits {
    pub fn new(
        maximum_cell_displacement_fraction: f64,
        maximum_expansion_fraction: f64,
    ) -> Result<Self, CosmologicalParticleMeshError> {
        if !maximum_cell_displacement_fraction.is_finite()
            || !maximum_expansion_fraction.is_finite()
            || maximum_cell_displacement_fraction <= 0.0
            || maximum_expansion_fraction <= 0.0
        {
            return Err(CosmologicalParticleMeshError::InvalidTimestepLimits);
        }
        Ok(Self {
            maximum_cell_displacement_fraction,
            maximum_expansion_fraction,
        })
    }
}

/// Diagnostic ratios for the current explicit timestep.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct CosmologicalTimestepDiagnostics {
    pub cell_displacement_fraction: f64,
    pub expansion_fraction: f64,
    pub accepted: bool,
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

    /// Estimates stability ratios without mutating particles or mesh state.
    pub fn timestep_diagnostics(
        &self,
        limits: CosmologicalTimestepLimits,
    ) -> Result<CosmologicalTimestepDiagnostics, CosmologicalParticleMeshError> {
        let mut maximum_speed = 0.0_f64;
        for particle in &self.particles {
            maximum_speed = maximum_speed.max(particle.peculiar_velocity_m_s.length());
        }
        let cell_displacement_fraction = maximum_speed * self.time_step.delta_time_s
            / (self.time_step.scale_factor * self.mesh.cell_size_meters());
        let expansion_fraction = self.time_step.hubble_rate_s_inverse * self.time_step.delta_time_s;
        if !cell_displacement_fraction.is_finite() || !expansion_fraction.is_finite() {
            return Err(CosmologicalParticleMeshError::NonFiniteDiagnostic);
        }
        Ok(CosmologicalTimestepDiagnostics {
            cell_displacement_fraction,
            expansion_fraction,
            accepted: cell_displacement_fraction <= limits.maximum_cell_displacement_fraction
                && expansion_fraction <= limits.maximum_expansion_fraction,
        })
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

    /// Advances particles with a transactional expanding-coordinate KDK step.
    ///
    /// The current mesh must already be solved. Peculiar velocity uses
    /// `dv/dt = g/a - H v`, while comoving position uses `dx/dt = v/a`.
    /// The background scale factor is advanced with one explicit Euler step;
    /// a later background integrator can replace that approximation without
    /// changing the particle-state transaction boundary.
    pub fn advance_kick_drift_kick(
        &mut self,
        gravitational_constant: f64,
        max_iterations: usize,
        tolerance: f64,
    ) -> Result<CosmologicalStepReport, CosmologicalParticleMeshError> {
        let dt = self.time_step.delta_time_s;
        let old_a = self.time_step.scale_factor;
        let old_h = self.time_step.hubble_rate_s_inverse;
        let new_a = old_a * (1.0 + old_h * dt);
        if !new_a.is_finite() || !(0.0 < new_a && new_a <= 1.0) {
            return Err(CosmologicalParticleMeshError::BackgroundOutOfRange);
        }
        let new_h = hubble_rate_at_scale_factor(&self.manifest, new_a)?;
        let previous_time = self.time_step.cosmic_time_s;
        let new_time = previous_time + dt;
        let next_time_step = CosmologicalTimeStep::new(new_time, dt, new_a, new_h)?;

        // Candidate state remains isolated until both force evaluations succeed.
        let mut candidate_particles = Vec::with_capacity(self.particles.len());
        let mut maximum_displacement: f64 = 0.0;
        for particle in &self.particles {
            let acceleration = self
                .mesh
                .acceleration_at(particle.position_comoving_m)
                .map_err(CosmologicalParticleMeshError::Mesh)?;
            let half_kicked_velocity = particle.peculiar_velocity_m_s
                + (acceleration / old_a - particle.peculiar_velocity_m_s * old_h) * (0.5 * dt);
            let position = wrap_position(
                particle.position_comoving_m + half_kicked_velocity * (dt / old_a),
                self.mesh.box_size_meters(),
            );
            maximum_displacement =
                maximum_displacement.max((position - particle.position_comoving_m).length());
            candidate_particles.push(ComovingParticle {
                position_comoving_m: position,
                peculiar_velocity_m_s: half_kicked_velocity,
                mass_kg: particle.mass_kg,
            });
        }

        let mut candidate_mesh = self.mesh.clone();
        let mesh_particles: Vec<_> = candidate_particles
            .iter()
            .map(|particle| MeshParticle {
                position_meters: particle.position_comoving_m,
                mass_kg: particle.mass_kg,
            })
            .collect();
        candidate_mesh
            .deposit_cic(&mesh_particles)
            .map_err(CosmologicalParticleMeshError::Mesh)?;
        candidate_mesh
            .solve_poisson_jacobi_with_source_scale(
                gravitational_constant,
                new_a.powi(2),
                max_iterations,
                tolerance,
            )
            .map_err(CosmologicalParticleMeshError::Mesh)?;

        let mut maximum_speed: f64 = 0.0;
        for particle in &mut candidate_particles {
            let acceleration = candidate_mesh
                .acceleration_at(particle.position_comoving_m)
                .map_err(CosmologicalParticleMeshError::Mesh)?;
            particle.peculiar_velocity_m_s +=
                (acceleration / new_a - particle.peculiar_velocity_m_s * new_h) * (0.5 * dt);
            maximum_speed = maximum_speed.max(particle.peculiar_velocity_m_s.length());
        }

        self.particles = candidate_particles;
        self.mesh = candidate_mesh;
        self.time_step = next_time_step;
        Ok(CosmologicalStepReport {
            previous_cosmic_time_s: previous_time,
            new_cosmic_time_s: new_time,
            previous_scale_factor: old_a,
            new_scale_factor: new_a,
            maximum_comoving_displacement_m: maximum_displacement,
            maximum_peculiar_speed_m_s: maximum_speed,
        })
    }
}

fn wrap_position(position: Vec3d, box_size_m: f64) -> Vec3d {
    Vec3d::new(
        position.x.rem_euclid(box_size_m),
        position.y.rem_euclid(box_size_m),
        position.z.rem_euclid(box_size_m),
    )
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
    BackgroundOutOfRange,
    InvalidTimestepLimits,
    NonFiniteDiagnostic,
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

    #[test]
    fn kdk_step_updates_time_scale_factor_and_wraps_candidate_positions() {
        let particles = vec![ComovingParticle {
            position_comoving_m: Vec3d::new(9.9, 3.0, 4.0),
            peculiar_velocity_m_s: Vec3d::new(1.0, 0.0, 0.0),
            mass_kg: 1.0,
        }];
        let mut mesh = CosmologicalParticleMesh::new(manifest(), particles).unwrap();
        let initial = mesh.time_step();
        mesh.set_time_step(
            CosmologicalTimeStep::new(
                initial.cosmic_time_seconds(),
                1.0e8,
                initial.scale_factor(),
                initial.hubble_rate_s_inverse(),
            )
            .unwrap(),
        );
        mesh.solve_gravity(1.0, 30, 1.0e-9).unwrap();
        let report = mesh.advance_kick_drift_kick(1.0, 30, 1.0e-9).unwrap();
        assert!(report.new_cosmic_time_s > report.previous_cosmic_time_s);
        assert!(report.new_scale_factor > report.previous_scale_factor);
        assert!(mesh.particles()[0].position_comoving_m.is_finite());
        assert!(mesh.particles()[0].position_comoving_m.x < 10.0);
    }

    #[test]
    fn timestep_diagnostics_report_cell_and_expansion_ratios() {
        let mut mesh = CosmologicalParticleMesh::new(
            manifest(),
            vec![ComovingParticle {
                position_comoving_m: Vec3d::new(1.0, 1.0, 1.0),
                peculiar_velocity_m_s: Vec3d::new(2.0, 0.0, 0.0),
                mass_kg: 1.0,
            }],
        )
        .unwrap();
        let state = mesh.time_step();
        mesh.set_time_step(
            CosmologicalTimeStep::new(
                state.cosmic_time_seconds(),
                1.0e8,
                state.scale_factor(),
                state.hubble_rate_s_inverse(),
            )
            .unwrap(),
        );
        let limits = CosmologicalTimestepLimits::new(0.5, 0.5).unwrap();
        let diagnostics = mesh.timestep_diagnostics(limits).unwrap();
        assert!(diagnostics.cell_displacement_fraction > 0.0);
        assert!(diagnostics.expansion_fraction > 0.0);
        assert!(!diagnostics.accepted);
    }

    #[test]
    fn homogeneous_periodic_background_matches_hubble_drag_manufactured_solution() {
        let mut particles = Vec::new();
        for x in 0..4 {
            for y in 0..4 {
                for z in 0..4 {
                    particles.push(ComovingParticle {
                        position_comoving_m: Vec3d::new(
                            x as f64 * 2.0 + 1.0,
                            y as f64 * 2.0 + 1.0,
                            z as f64 * 2.0 + 1.0,
                        ),
                        peculiar_velocity_m_s: Vec3d::new(1.0, 0.0, 0.0),
                        mass_kg: 1.0,
                    });
                }
            }
        }
        let mut mesh = CosmologicalParticleMesh::new(manifest(), particles).unwrap();
        let initial = mesh.time_step();
        let dt = 1.0e8;
        mesh.set_time_step(
            CosmologicalTimeStep::new(
                initial.cosmic_time_seconds(),
                dt,
                initial.scale_factor(),
                initial.hubble_rate_s_inverse(),
            )
            .unwrap(),
        );
        mesh.solve_gravity(1.0e-20, 100, 1.0e-12).unwrap();
        let old_h = initial.hubble_rate_s_inverse();
        let old_a = initial.scale_factor();
        let new_a = old_a * (1.0 + old_h * dt);
        let new_h = hubble_rate_at_scale_factor(&manifest(), new_a).unwrap();
        let expected_velocity = (1.0 - 0.5 * old_h * dt) * (1.0 - 0.5 * new_h * dt);
        mesh.advance_kick_drift_kick(1.0e-20, 100, 1.0e-12).unwrap();
        assert!((mesh.particles()[0].peculiar_velocity_m_s.x - expected_velocity).abs() < 1.0e-10);
    }
}
