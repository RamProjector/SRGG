//! Versioned inputs for reproducible cosmological initial conditions and runs.
//!
//! This module deliberately defines a contract, not a cosmological solver. It
//! records the geometry, physical parameter choices, initial-condition method,
//! source revisions, and random-stream domains needed to reproduce a run.

use crate::{units::Length, world::WorldDefinition};

/// Version of the canonical run-manifest byte representation.
pub const COSMOLOGICAL_RUN_FORMAT_VERSION: u16 = 1;
/// Version of the stream-domain identifiers declared by this contract.
pub const COSMOLOGICAL_STREAM_DOMAIN_VERSION: u32 = 1;

/// Stable domain-separated random streams used by initial-condition generation.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum InitialConditionStream {
    DensityModes = 1,
    ParticleLoad = 2,
    PhaseConvention = 3,
}

impl InitialConditionStream {
    pub const fn id(self) -> u64 {
        self as u64
    }
}

/// Periodic cubic simulation volume and its reference discretization.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct PeriodicBoxSpec {
    box_size: Length,
    mesh_cells: u32,
    particles_per_axis: u32,
}

impl PeriodicBoxSpec {
    pub fn new(
        box_size: Length,
        mesh_cells: u32,
        particles_per_axis: u32,
    ) -> Result<Self, CosmologicalRunError> {
        if mesh_cells < 2 || particles_per_axis < 2 {
            return Err(CosmologicalRunError::ResolutionTooSmall);
        }
        Ok(Self {
            box_size,
            mesh_cells,
            particles_per_axis,
        })
    }

    pub const fn box_size(self) -> Length {
        self.box_size
    }
    pub const fn mesh_cells(self) -> u32 {
        self.mesh_cells
    }
    pub const fn particles_per_axis(self) -> u32 {
        self.particles_per_axis
    }
}

/// Dimensionless cosmological parameters and the starting epoch.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct CosmologicalParameters {
    hubble_constant_s_inverse: f64,
    omega_matter: f64,
    omega_baryon: f64,
    omega_radiation: f64,
    omega_curvature: f64,
    omega_lambda: f64,
    sigma8: f64,
    scalar_spectral_index: f64,
    initial_redshift: f64,
}

impl CosmologicalParameters {
    #[allow(clippy::too_many_arguments)]
    pub fn new(
        hubble_constant_s_inverse: f64,
        omega_matter: f64,
        omega_baryon: f64,
        omega_radiation: f64,
        omega_curvature: f64,
        omega_lambda: f64,
        sigma8: f64,
        scalar_spectral_index: f64,
        initial_redshift: f64,
    ) -> Result<Self, CosmologicalRunError> {
        let values = [
            hubble_constant_s_inverse,
            omega_matter,
            omega_baryon,
            omega_radiation,
            omega_curvature,
            omega_lambda,
            sigma8,
            scalar_spectral_index,
            initial_redshift,
        ];
        if values.iter().any(|value| !value.is_finite()) {
            return Err(CosmologicalRunError::NonFiniteParameter);
        }
        if hubble_constant_s_inverse <= 0.0
            || omega_matter < 0.0
            || omega_baryon < 0.0
            || omega_radiation < 0.0
            || omega_lambda < 0.0
            || sigma8 <= 0.0
            || scalar_spectral_index <= 0.0
            || initial_redshift <= 0.0
        {
            return Err(CosmologicalRunError::InvalidParameterRange);
        }
        if omega_baryon > omega_matter {
            return Err(CosmologicalRunError::BaryonsExceedMatter);
        }
        let density_sum = omega_matter + omega_radiation + omega_curvature + omega_lambda;
        if (density_sum - 1.0).abs() > 1.0e-8 {
            return Err(CosmologicalRunError::DensityParametersDoNotClose { sum: density_sum });
        }
        Ok(Self {
            hubble_constant_s_inverse,
            omega_matter,
            omega_baryon,
            omega_radiation,
            omega_curvature,
            omega_lambda,
            sigma8,
            scalar_spectral_index,
            initial_redshift,
        })
    }

    pub const fn hubble_constant_s_inverse(self) -> f64 {
        self.hubble_constant_s_inverse
    }
    pub const fn omega_matter(self) -> f64 {
        self.omega_matter
    }
    pub const fn omega_baryon(self) -> f64 {
        self.omega_baryon
    }
    pub const fn omega_radiation(self) -> f64 {
        self.omega_radiation
    }
    pub const fn omega_curvature(self) -> f64 {
        self.omega_curvature
    }
    pub const fn omega_lambda(self) -> f64 {
        self.omega_lambda
    }
    pub const fn sigma8(self) -> f64 {
        self.sigma8
    }
    pub const fn scalar_spectral_index(self) -> f64 {
        self.scalar_spectral_index
    }
    pub const fn initial_redshift(self) -> f64 {
        self.initial_redshift
    }
}

/// Approximation used to turn a linear spectrum into particle positions/velocities.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum InitialConditionMethod {
    ZelDovich { version: u32 },
    SecondOrderLagrangian { version: u32 },
}

impl InitialConditionMethod {
    pub const fn version(self) -> u32 {
        match self {
            Self::ZelDovich { version } | Self::SecondOrderLagrangian { version } => version,
        }
    }
}

/// A revisioned external input or model table used by a run.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct SourceRevision {
    id: String,
    revision: u32,
}

impl SourceRevision {
    pub fn new(id: impl Into<String>, revision: u32) -> Result<Self, CosmologicalRunError> {
        let id = id.into();
        if id.trim().is_empty() || revision == 0 {
            return Err(CosmologicalRunError::InvalidSourceRevision);
        }
        Ok(Self { id, revision })
    }
    pub fn id(&self) -> &str {
        &self.id
    }
    pub const fn revision(&self) -> u32 {
        self.revision
    }
}

/// Complete deterministic input contract for a cosmological run.
#[derive(Clone, Debug, PartialEq)]
pub struct CosmologicalRunManifest {
    world: WorldDefinition,
    box_spec: PeriodicBoxSpec,
    cosmology: CosmologicalParameters,
    initial_condition_method: InitialConditionMethod,
    transfer_source: SourceRevision,
    model_revision: u32,
}

impl CosmologicalRunManifest {
    pub fn new(
        world: WorldDefinition,
        box_spec: PeriodicBoxSpec,
        cosmology: CosmologicalParameters,
        initial_condition_method: InitialConditionMethod,
        transfer_source: SourceRevision,
        model_revision: u32,
    ) -> Result<Self, CosmologicalRunError> {
        if initial_condition_method.version() == 0 || model_revision == 0 {
            return Err(CosmologicalRunError::InvalidRevision);
        }
        Ok(Self {
            world,
            box_spec,
            cosmology,
            initial_condition_method,
            transfer_source,
            model_revision,
        })
    }

    pub const fn world(&self) -> WorldDefinition {
        self.world
    }
    pub const fn box_spec(&self) -> PeriodicBoxSpec {
        self.box_spec
    }
    pub const fn cosmology(&self) -> CosmologicalParameters {
        self.cosmology
    }
    pub const fn initial_condition_method(&self) -> InitialConditionMethod {
        self.initial_condition_method
    }
    pub fn transfer_source(&self) -> &SourceRevision {
        &self.transfer_source
    }
    pub const fn model_revision(&self) -> u32 {
        self.model_revision
    }

    /// Canonical little-endian bytes. Floats are encoded as IEEE-754 bits.
    pub fn canonical_bytes(&self) -> Vec<u8> {
        let mut bytes = Vec::with_capacity(128 + self.transfer_source.id.len());
        bytes.extend_from_slice(b"SDCR");
        put_u16(&mut bytes, COSMOLOGICAL_RUN_FORMAT_VERSION);
        bytes.extend_from_slice(&self.world.encode());
        put_f64(&mut bytes, self.box_spec.box_size.meters());
        put_u32(&mut bytes, self.box_spec.mesh_cells);
        put_u32(&mut bytes, self.box_spec.particles_per_axis);
        for value in [
            self.cosmology.hubble_constant_s_inverse,
            self.cosmology.omega_matter,
            self.cosmology.omega_baryon,
            self.cosmology.omega_radiation,
            self.cosmology.omega_curvature,
            self.cosmology.omega_lambda,
            self.cosmology.sigma8,
            self.cosmology.scalar_spectral_index,
            self.cosmology.initial_redshift,
        ] {
            put_f64(&mut bytes, value);
        }
        match self.initial_condition_method {
            InitialConditionMethod::ZelDovich { version } => {
                bytes.push(1);
                put_u32(&mut bytes, version);
            }
            InitialConditionMethod::SecondOrderLagrangian { version } => {
                bytes.push(2);
                put_u32(&mut bytes, version);
            }
        }
        put_u32(&mut bytes, COSMOLOGICAL_STREAM_DOMAIN_VERSION);
        for stream in [
            InitialConditionStream::DensityModes,
            InitialConditionStream::ParticleLoad,
            InitialConditionStream::PhaseConvention,
        ] {
            put_u64(&mut bytes, stream.id());
        }
        put_string(&mut bytes, &self.transfer_source.id);
        put_u32(&mut bytes, self.transfer_source.revision);
        put_u32(&mut bytes, self.model_revision);
        bytes
    }
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum CosmologicalRunError {
    ResolutionTooSmall,
    NonFiniteParameter,
    InvalidParameterRange,
    BaryonsExceedMatter,
    DensityParametersDoNotClose { sum: f64 },
    InvalidSourceRevision,
    InvalidRevision,
}

fn put_u16(bytes: &mut Vec<u8>, value: u16) {
    bytes.extend_from_slice(&value.to_le_bytes());
}
fn put_u32(bytes: &mut Vec<u8>, value: u32) {
    bytes.extend_from_slice(&value.to_le_bytes());
}
fn put_u64(bytes: &mut Vec<u8>, value: u64) {
    bytes.extend_from_slice(&value.to_le_bytes());
}
fn put_f64(bytes: &mut Vec<u8>, value: f64) {
    put_u64(bytes, value.to_bits());
}
fn put_string(bytes: &mut Vec<u8>, value: &str) {
    put_u32(bytes, value.len() as u32);
    bytes.extend_from_slice(value.as_bytes());
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{identity::WorldId, units::Length};

    fn sample() -> CosmologicalRunManifest {
        let world = WorldDefinition::new(WorldId::new(7), 42, 1).unwrap();
        let box_spec = PeriodicBoxSpec::new(Length::from_meters(1.0e25).unwrap(), 64, 64).unwrap();
        let cosmology =
            CosmologicalParameters::new(2.2e-18, 0.3, 0.05, 0.0001, 0.0, 0.6999, 0.8, 0.96, 99.0)
                .unwrap();
        CosmologicalRunManifest::new(
            world,
            box_spec,
            cosmology,
            InitialConditionMethod::SecondOrderLagrangian { version: 1 },
            SourceRevision::new("class/transfer-table", 4).unwrap(),
            1,
        )
        .unwrap()
    }

    #[test]
    fn canonical_bytes_are_stable_and_domain_streams_are_distinct() {
        let first = sample().canonical_bytes();
        let second = sample().canonical_bytes();
        assert_eq!(first, second);
        assert_eq!(&first[..4], b"SDCR");
        assert_ne!(
            InitialConditionStream::DensityModes.id(),
            InitialConditionStream::ParticleLoad.id()
        );
    }

    #[test]
    fn invalid_cosmology_is_rejected() {
        assert_eq!(
            CosmologicalParameters::new(1.0, 0.3, 0.4, 0.0, 0.0, 0.7, 0.8, 0.96, 99.0),
            Err(CosmologicalRunError::BaryonsExceedMatter)
        );
        assert!(matches!(
            CosmologicalParameters::new(1.0, 0.3, 0.05, 0.0, 0.0, 0.8, 0.8, 0.96, 99.0),
            Err(CosmologicalRunError::DensityParametersDoNotClose { .. })
        ));
    }

    #[test]
    fn invalid_revisions_and_resolution_are_rejected() {
        assert_eq!(
            PeriodicBoxSpec::new(Length::from_meters(1.0).unwrap(), 1, 2),
            Err(CosmologicalRunError::ResolutionTooSmall)
        );
        assert_eq!(
            SourceRevision::new("transfer", 0),
            Err(CosmologicalRunError::InvalidSourceRevision)
        );
    }
}
