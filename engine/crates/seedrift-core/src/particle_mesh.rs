//! CPU reference particle-mesh gravity on a periodic cubic domain.
//!
//! This is a verification-oriented Newtonian mesh solver. It is not yet an
//! expanding-coordinate cosmological integrator, Tree-PM solver, AMR solver,
//! or GPU backend. The mean density is removed before solving Poisson's
//! equation so the periodic zero mode is well-defined.

use crate::math::Vec3d;

/// A point mass expressed in metres and kilograms in the mesh box.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct MeshParticle {
    pub position_meters: Vec3d,
    pub mass_kg: f64,
}

/// Diagnostics emitted by one Poisson solve.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct ParticleMeshSolveReport {
    pub iterations: usize,
    pub final_max_potential_delta: f64,
    pub mean_density_kg_m3: f64,
}

/// Errors from mesh construction, deposition, solving, or interpolation.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum ParticleMeshError {
    InvalidBoxSize,
    InvalidResolution,
    InvalidParticle,
    InvalidGravitationalConstant,
    InvalidIterationOptions,
    NotSolved,
    NonFiniteResult,
}

/// Periodic cubic particle-mesh state.
#[derive(Clone, Debug, PartialEq)]
pub struct PeriodicParticleMesh {
    box_size_m: f64,
    cells_per_axis: usize,
    cell_size_m: f64,
    density_kg_m3: Vec<f64>,
    potential_m2_s2: Vec<f64>,
    acceleration_m_s2: Vec<Vec3d>,
    solved: bool,
}

impl PeriodicParticleMesh {
    pub fn new(box_size_m: f64, cells_per_axis: usize) -> Result<Self, ParticleMeshError> {
        if !box_size_m.is_finite() || box_size_m <= 0.0 {
            return Err(ParticleMeshError::InvalidBoxSize);
        }
        if !(2..=256).contains(&cells_per_axis) {
            return Err(ParticleMeshError::InvalidResolution);
        }
        let cell_size_m = box_size_m / cells_per_axis as f64;
        let cell_count = cells_per_axis.pow(3);
        Ok(Self {
            box_size_m,
            cells_per_axis,
            cell_size_m,
            density_kg_m3: vec![0.0; cell_count],
            potential_m2_s2: vec![0.0; cell_count],
            acceleration_m_s2: vec![Vec3d::ZERO; cell_count],
            solved: false,
        })
    }

    pub const fn box_size_meters(&self) -> f64 {
        self.box_size_m
    }

    pub const fn cells_per_axis(&self) -> usize {
        self.cells_per_axis
    }

    pub const fn cell_size_meters(&self) -> f64 {
        self.cell_size_m
    }

    pub fn density(&self) -> &[f64] {
        &self.density_kg_m3
    }

    pub fn potential(&self) -> Result<&[f64], ParticleMeshError> {
        if self.solved {
            Ok(&self.potential_m2_s2)
        } else {
            Err(ParticleMeshError::NotSolved)
        }
    }

    /// Clears the mesh and deposits particles with cloud-in-cell mass assignment.
    pub fn deposit_cic(&mut self, particles: &[MeshParticle]) -> Result<f64, ParticleMeshError> {
        self.density_kg_m3.fill(0.0);
        self.solved = false;
        let cell_volume = self.cell_size_m.powi(3);
        let mut total_mass = 0.0;
        for particle in particles {
            if !particle.position_meters.is_finite()
                || !particle.mass_kg.is_finite()
                || particle.mass_kg <= 0.0
            {
                return Err(ParticleMeshError::InvalidParticle);
            }
            total_mass += particle.mass_kg;
            if !total_mass.is_finite() {
                return Err(ParticleMeshError::InvalidParticle);
            }
            let coordinates = particle.position_meters / self.cell_size_m;
            let base = [
                coordinates.x.floor() as isize,
                coordinates.y.floor() as isize,
                coordinates.z.floor() as isize,
            ];
            let fraction = [
                coordinates.x - coordinates.x.floor(),
                coordinates.y - coordinates.y.floor(),
                coordinates.z - coordinates.z.floor(),
            ];
            for dx in 0..=1 {
                for dy in 0..=1 {
                    for dz in 0..=1 {
                        let weight = if dx == 0 {
                            1.0 - fraction[0]
                        } else {
                            fraction[0]
                        } * if dy == 0 {
                            1.0 - fraction[1]
                        } else {
                            fraction[1]
                        } * if dz == 0 {
                            1.0 - fraction[2]
                        } else {
                            fraction[2]
                        };
                        let index = self.index(
                            self.wrap(base[0] + dx as isize),
                            self.wrap(base[1] + dy as isize),
                            self.wrap(base[2] + dz as isize),
                        );
                        self.density_kg_m3[index] += particle.mass_kg * weight / cell_volume;
                    }
                }
            }
        }
        Ok(total_mass)
    }

    /// Solves ∇²φ = 4πG(ρ - <ρ>) with periodic finite differences.
    pub fn solve_poisson_jacobi(
        &mut self,
        gravitational_constant: f64,
        max_iterations: usize,
        tolerance: f64,
    ) -> Result<ParticleMeshSolveReport, ParticleMeshError> {
        self.solve_poisson_jacobi_with_source_scale(
            gravitational_constant,
            1.0,
            max_iterations,
            tolerance,
        )
    }

    /// Solves Poisson's equation with an explicit dimensionless source scale.
    ///
    /// For a comoving Newtonian formulation the source scale is normally
    /// `a²`; callers must provide and record the coordinate convention that
    /// gives that factor. The mesh itself does not infer cosmological units.
    pub fn solve_poisson_jacobi_with_source_scale(
        &mut self,
        gravitational_constant: f64,
        source_scale: f64,
        max_iterations: usize,
        tolerance: f64,
    ) -> Result<ParticleMeshSolveReport, ParticleMeshError> {
        if !gravitational_constant.is_finite() || gravitational_constant <= 0.0 {
            return Err(ParticleMeshError::InvalidGravitationalConstant);
        }
        if !source_scale.is_finite()
            || source_scale <= 0.0
            || max_iterations == 0
            || !tolerance.is_finite()
            || tolerance <= 0.0
        {
            return Err(ParticleMeshError::InvalidIterationOptions);
        }
        let mean_density = self.density_kg_m3.iter().sum::<f64>() / self.density_kg_m3.len() as f64;
        let source_factor = 4.0 * std::f64::consts::PI * gravitational_constant * source_scale;
        let h2 = self.cell_size_m * self.cell_size_m;
        let mut next = vec![0.0; self.potential_m2_s2.len()];
        let mut final_delta = f64::INFINITY;
        let mut iterations = 0;
        for iteration in 1..=max_iterations {
            final_delta = 0.0;
            for x in 0..self.cells_per_axis {
                for y in 0..self.cells_per_axis {
                    for z in 0..self.cells_per_axis {
                        let index = self.index(x, y, z);
                        let neighbors = self.potential_m2_s2
                            [self.index(self.wrap(x as isize - 1), y, z)]
                            + self.potential_m2_s2[self.index(self.wrap(x as isize + 1), y, z)]
                            + self.potential_m2_s2[self.index(x, self.wrap(y as isize - 1), z)]
                            + self.potential_m2_s2[self.index(x, self.wrap(y as isize + 1), z)]
                            + self.potential_m2_s2[self.index(x, y, self.wrap(z as isize - 1))]
                            + self.potential_m2_s2[self.index(x, y, self.wrap(z as isize + 1))];
                        let value = (neighbors
                            - h2 * source_factor * (self.density_kg_m3[index] - mean_density))
                            / 6.0;
                        next[index] = value;
                        final_delta = final_delta.max((value - self.potential_m2_s2[index]).abs());
                    }
                }
            }
            std::mem::swap(&mut self.potential_m2_s2, &mut next);
            let potential_mean =
                self.potential_m2_s2.iter().sum::<f64>() / self.potential_m2_s2.len() as f64;
            for value in &mut self.potential_m2_s2 {
                *value -= potential_mean;
            }
            iterations = iteration;
            if final_delta <= tolerance {
                break;
            }
        }
        self.recover_acceleration();
        self.solved = true;
        if !final_delta.is_finite()
            || self
                .acceleration_m_s2
                .iter()
                .any(|value| !value.is_finite())
        {
            return Err(ParticleMeshError::NonFiniteResult);
        }
        Ok(ParticleMeshSolveReport {
            iterations,
            final_max_potential_delta: final_delta,
            mean_density_kg_m3: mean_density,
        })
    }

    /// CIC-interpolates the solved acceleration at a periodic position.
    pub fn acceleration_at(&self, position_meters: Vec3d) -> Result<Vec3d, ParticleMeshError> {
        if !self.solved {
            return Err(ParticleMeshError::NotSolved);
        }
        if !position_meters.is_finite() {
            return Err(ParticleMeshError::InvalidParticle);
        }
        let coordinates = position_meters / self.cell_size_m;
        let base = [
            coordinates.x.floor() as isize,
            coordinates.y.floor() as isize,
            coordinates.z.floor() as isize,
        ];
        let fraction = [
            coordinates.x - coordinates.x.floor(),
            coordinates.y - coordinates.y.floor(),
            coordinates.z - coordinates.z.floor(),
        ];
        let mut result = Vec3d::ZERO;
        for dx in 0..=1 {
            for dy in 0..=1 {
                for dz in 0..=1 {
                    let weight = if dx == 0 {
                        1.0 - fraction[0]
                    } else {
                        fraction[0]
                    } * if dy == 0 {
                        1.0 - fraction[1]
                    } else {
                        fraction[1]
                    } * if dz == 0 {
                        1.0 - fraction[2]
                    } else {
                        fraction[2]
                    };
                    result += self.acceleration_m_s2[self.index(
                        self.wrap(base[0] + dx as isize),
                        self.wrap(base[1] + dy as isize),
                        self.wrap(base[2] + dz as isize),
                    )] * weight;
                }
            }
        }
        Ok(result)
    }

    fn recover_acceleration(&mut self) {
        let h2 = 2.0 * self.cell_size_m;
        for x in 0..self.cells_per_axis {
            for y in 0..self.cells_per_axis {
                for z in 0..self.cells_per_axis {
                    let x_gradient = (self.potential_m2_s2
                        [self.index(self.wrap(x as isize + 1), y, z)]
                        - self.potential_m2_s2[self.index(self.wrap(x as isize - 1), y, z)])
                        / h2;
                    let y_gradient = (self.potential_m2_s2
                        [self.index(x, self.wrap(y as isize + 1), z)]
                        - self.potential_m2_s2[self.index(x, self.wrap(y as isize - 1), z)])
                        / h2;
                    let z_gradient = (self.potential_m2_s2
                        [self.index(x, y, self.wrap(z as isize + 1))]
                        - self.potential_m2_s2[self.index(x, y, self.wrap(z as isize - 1))])
                        / h2;
                    let index = self.index(x, y, z);
                    self.acceleration_m_s2[index] =
                        Vec3d::new(-x_gradient, -y_gradient, -z_gradient);
                }
            }
        }
    }

    fn wrap(&self, value: isize) -> usize {
        value.rem_euclid(self.cells_per_axis as isize) as usize
    }

    fn index(&self, x: usize, y: usize, z: usize) -> usize {
        (x * self.cells_per_axis + y) * self.cells_per_axis + z
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn cic_deposition_conserves_mass_in_a_periodic_box() {
        let mut mesh = PeriodicParticleMesh::new(10.0, 4).unwrap();
        let particles = [
            MeshParticle {
                position_meters: Vec3d::new(1.25, 2.5, 9.9),
                mass_kg: 3.0,
            },
            MeshParticle {
                position_meters: Vec3d::new(-0.1, 10.1, 5.0),
                mass_kg: 2.0,
            },
        ];
        let deposited = mesh.deposit_cic(&particles).unwrap();
        let recovered = mesh.density().iter().sum::<f64>() * mesh.cell_size_m.powi(3);
        assert_eq!(deposited, 5.0);
        assert!((recovered - deposited).abs() < 1.0e-12);
    }

    #[test]
    fn uniform_periodic_density_has_zero_acceleration_after_solving() {
        let mut mesh = PeriodicParticleMesh::new(8.0, 4).unwrap();
        let mut particles = Vec::new();
        for x in 0..4 {
            for y in 0..4 {
                for z in 0..4 {
                    particles.push(MeshParticle {
                        position_meters: Vec3d::new(
                            x as f64 * 2.0 + 1.0,
                            y as f64 * 2.0 + 1.0,
                            z as f64 * 2.0 + 1.0,
                        ),
                        mass_kg: 1.0,
                    });
                }
            }
        }
        mesh.deposit_cic(&particles).unwrap();
        let report = mesh.solve_poisson_jacobi(1.0, 100, 1.0e-12).unwrap();
        assert!(report.final_max_potential_delta <= 1.0e-12);
        assert!(
            mesh.acceleration_at(Vec3d::new(0.2, 4.1, 7.3))
                .unwrap()
                .length()
                < 1.0e-12
        );
    }

    #[test]
    fn solve_is_deterministic_for_identical_deposition() {
        let particles = [MeshParticle {
            position_meters: Vec3d::new(1.2, 3.4, 5.6),
            mass_kg: 2.0,
        }];
        let mut first = PeriodicParticleMesh::new(10.0, 4).unwrap();
        let mut second = PeriodicParticleMesh::new(10.0, 4).unwrap();
        first.deposit_cic(&particles).unwrap();
        second.deposit_cic(&particles).unwrap();
        first.solve_poisson_jacobi(1.0, 50, 1.0e-9).unwrap();
        second.solve_poisson_jacobi(1.0, 50, 1.0e-9).unwrap();
        assert_eq!(first.potential().unwrap(), second.potential().unwrap());
        assert_eq!(
            first.acceleration_at(Vec3d::new(1.0, 2.0, 3.0)),
            second.acceleration_at(Vec3d::new(1.0, 2.0, 3.0))
        );
    }
}
