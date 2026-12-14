//! Canonical persistence for the authoritative comoving particle state.
//!
//! Mesh fields are deliberately not persisted: they are deterministic derived
//! state and are rebuilt from the manifest-bound particles after restore.

use crate::{
    cosmological_particle_mesh::{
        ComovingParticle, CosmologicalParticleMesh, CosmologicalParticleMeshError,
        CosmologicalTimeStep,
    },
    cosmological_run::CosmologicalRunManifest,
    math::Vec3d,
};

pub const COSMOLOGICAL_SNAPSHOT_FORMAT_VERSION: u16 = 1;
const MAGIC: [u8; 4] = *b"SDPS";

#[derive(Clone, Debug, PartialEq)]
pub struct CosmologicalParticleSnapshot {
    manifest_bytes: Vec<u8>,
    time_step: CosmologicalTimeStep,
    particles: Vec<ComovingParticle>,
}

impl CosmologicalParticleSnapshot {
    pub fn from_mesh(mesh: &CosmologicalParticleMesh) -> Self {
        Self {
            manifest_bytes: mesh.manifest().canonical_bytes(),
            time_step: mesh.time_step(),
            particles: mesh.particles().to_vec(),
        }
    }

    pub fn particles(&self) -> &[ComovingParticle] {
        &self.particles
    }

    pub const fn time_step(&self) -> CosmologicalTimeStep {
        self.time_step
    }

    /// Canonical little-endian snapshot bytes with IEEE-754 float bit encoding.
    pub fn canonical_bytes(&self) -> Vec<u8> {
        let mut bytes = Vec::new();
        bytes.extend_from_slice(&MAGIC);
        put_u16(&mut bytes, COSMOLOGICAL_SNAPSHOT_FORMAT_VERSION);
        put_bytes(&mut bytes, &self.manifest_bytes);
        for value in [
            self.time_step.cosmic_time_seconds(),
            self.time_step.delta_time_seconds(),
            self.time_step.scale_factor(),
            self.time_step.hubble_rate_s_inverse(),
        ] {
            put_f64(&mut bytes, value);
        }
        put_u64(&mut bytes, self.particles.len() as u64);
        for particle in &self.particles {
            for value in [
                particle.position_comoving_m.x,
                particle.position_comoving_m.y,
                particle.position_comoving_m.z,
                particle.peculiar_velocity_m_s.x,
                particle.peculiar_velocity_m_s.y,
                particle.peculiar_velocity_m_s.z,
                particle.mass_kg,
            ] {
                put_f64(&mut bytes, value);
            }
        }
        bytes
    }

    pub fn decode_for_manifest(
        manifest: &CosmologicalRunManifest,
        bytes: &[u8],
    ) -> Result<Self, CosmologicalSnapshotError> {
        let mut reader = Reader { bytes, offset: 0 };
        if reader.take(4)? != MAGIC {
            return Err(CosmologicalSnapshotError::InvalidMagic);
        }
        if reader.u16()? != COSMOLOGICAL_SNAPSHOT_FORMAT_VERSION {
            return Err(CosmologicalSnapshotError::UnsupportedVersion);
        }
        let manifest_bytes = reader.bytes()?;
        if manifest_bytes != manifest.canonical_bytes() {
            return Err(CosmologicalSnapshotError::ManifestMismatch);
        }
        let time_step =
            CosmologicalTimeStep::new(reader.f64()?, reader.f64()?, reader.f64()?, reader.f64()?)
                .map_err(CosmologicalSnapshotError::InvalidTimeStep)?;
        let count = reader.u64()? as usize;
        let mut particles = Vec::with_capacity(count);
        for _ in 0..count {
            let particle = ComovingParticle {
                position_comoving_m: Vec3d::new(reader.f64()?, reader.f64()?, reader.f64()?),
                peculiar_velocity_m_s: Vec3d::new(reader.f64()?, reader.f64()?, reader.f64()?),
                mass_kg: reader.f64()?,
            };
            if !particle.position_comoving_m.is_finite()
                || !particle.peculiar_velocity_m_s.is_finite()
                || !particle.mass_kg.is_finite()
                || particle.mass_kg <= 0.0
            {
                return Err(CosmologicalSnapshotError::InvalidParticle);
            }
            particles.push(particle);
        }
        if reader.offset != bytes.len() {
            return Err(CosmologicalSnapshotError::TrailingBytes);
        }
        Ok(Self {
            manifest_bytes: manifest_bytes.to_vec(),
            time_step,
            particles,
        })
    }

    pub fn restore(
        &self,
        manifest: CosmologicalRunManifest,
    ) -> Result<CosmologicalParticleMesh, CosmologicalSnapshotError> {
        if self.manifest_bytes != manifest.canonical_bytes() {
            return Err(CosmologicalSnapshotError::ManifestMismatch);
        }
        let mut mesh = CosmologicalParticleMesh::new(manifest, self.particles.clone())
            .map_err(CosmologicalSnapshotError::Mesh)?;
        mesh.set_time_step(self.time_step);
        Ok(mesh)
    }
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum CosmologicalSnapshotError {
    InvalidMagic,
    UnsupportedVersion,
    ManifestMismatch,
    InvalidParticle,
    InvalidTimeStep(CosmologicalParticleMeshError),
    Mesh(CosmologicalParticleMeshError),
    Truncated,
    InvalidLength,
    TrailingBytes,
}

fn put_u16(bytes: &mut Vec<u8>, value: u16) {
    bytes.extend_from_slice(&value.to_le_bytes());
}
fn put_u64(bytes: &mut Vec<u8>, value: u64) {
    bytes.extend_from_slice(&value.to_le_bytes());
}
fn put_f64(bytes: &mut Vec<u8>, value: f64) {
    bytes.extend_from_slice(&value.to_bits().to_le_bytes());
}
fn put_bytes(bytes: &mut Vec<u8>, value: &[u8]) {
    put_u64(bytes, value.len() as u64);
    bytes.extend_from_slice(value);
}

struct Reader<'a> {
    bytes: &'a [u8],
    offset: usize,
}

impl<'a> Reader<'a> {
    fn take(&mut self, length: usize) -> Result<&'a [u8], CosmologicalSnapshotError> {
        let end = self
            .offset
            .checked_add(length)
            .ok_or(CosmologicalSnapshotError::InvalidLength)?;
        if end > self.bytes.len() {
            return Err(CosmologicalSnapshotError::Truncated);
        }
        let result = &self.bytes[self.offset..end];
        self.offset = end;
        Ok(result)
    }

    fn u16(&mut self) -> Result<u16, CosmologicalSnapshotError> {
        Ok(u16::from_le_bytes(
            self.take(2)?.try_into().expect("fixed reader width"),
        ))
    }

    fn u64(&mut self) -> Result<u64, CosmologicalSnapshotError> {
        Ok(u64::from_le_bytes(
            self.take(8)?.try_into().expect("fixed reader width"),
        ))
    }

    fn f64(&mut self) -> Result<f64, CosmologicalSnapshotError> {
        Ok(f64::from_bits(self.u64()?))
    }

    fn bytes(&mut self) -> Result<&'a [u8], CosmologicalSnapshotError> {
        let length = self.u64()? as usize;
        self.take(length)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{
        cosmological_run::{
            CosmologicalParameters, InitialConditionMethod, PeriodicBoxSpec, SourceRevision,
        },
        identity::WorldId,
        units::Length,
        world::WorldDefinition,
    };

    fn manifest() -> CosmologicalRunManifest {
        CosmologicalRunManifest::new(
            WorldDefinition::new(WorldId::new(8), 9, 1).unwrap(),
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
    fn snapshot_round_trip_is_canonical() {
        let mesh = CosmologicalParticleMesh::new(
            manifest(),
            vec![ComovingParticle {
                position_comoving_m: Vec3d::new(1.0, 2.0, 3.0),
                peculiar_velocity_m_s: Vec3d::new(0.1, 0.2, 0.3),
                mass_kg: 4.0,
            }],
        )
        .unwrap();
        let snapshot = CosmologicalParticleSnapshot::from_mesh(&mesh);
        let bytes = snapshot.canonical_bytes();
        let decoded =
            CosmologicalParticleSnapshot::decode_for_manifest(&manifest(), &bytes).unwrap();
        assert_eq!(decoded.canonical_bytes(), bytes);
        assert_eq!(decoded, snapshot);
    }

    #[test]
    fn snapshot_rejects_different_manifest_and_trailing_bytes() {
        let mesh = CosmologicalParticleMesh::new(manifest(), Vec::new()).unwrap();
        let snapshot = CosmologicalParticleSnapshot::from_mesh(&mesh);
        let mut bytes = snapshot.canonical_bytes();
        bytes.push(0);
        assert_eq!(
            CosmologicalParticleSnapshot::decode_for_manifest(&manifest(), &bytes),
            Err(CosmologicalSnapshotError::TrailingBytes)
        );
        let different = CosmologicalRunManifest::new(
            WorldDefinition::new(WorldId::new(99), 9, 1).unwrap(),
            manifest().box_spec(),
            manifest().cosmology(),
            manifest().initial_condition_method(),
            SourceRevision::new("class/transfer-table", 1).unwrap(),
            1,
        )
        .unwrap();
        assert_eq!(
            snapshot.restore(different),
            Err(CosmologicalSnapshotError::ManifestMismatch)
        );
    }

    #[test]
    fn restoring_a_snapshot_replays_multiple_steps_identically() {
        let run = manifest();
        let particles = vec![ComovingParticle {
            position_comoving_m: Vec3d::new(1.0, 2.0, 3.0),
            peculiar_velocity_m_s: Vec3d::new(0.01, 0.02, 0.03),
            mass_kg: 1.0,
        }];
        let mut original = CosmologicalParticleMesh::new(run.clone(), particles).unwrap();
        original.solve_gravity(1.0e-20, 30, 1.0e-12).unwrap();
        let checkpoint = CosmologicalParticleSnapshot::from_mesh(&original);
        let encoded = checkpoint.canonical_bytes();
        let decoded = CosmologicalParticleSnapshot::decode_for_manifest(&run, &encoded).unwrap();
        let mut replay = decoded.restore(run).unwrap();

        for _ in 0..2 {
            original
                .advance_kick_drift_kick(1.0e-20, 30, 1.0e-12)
                .unwrap();
            replay.solve_gravity(1.0e-20, 30, 1.0e-12).unwrap();
            replay
                .advance_kick_drift_kick(1.0e-20, 30, 1.0e-12)
                .unwrap();
        }

        assert_eq!(
            CosmologicalParticleSnapshot::from_mesh(&original).canonical_bytes(),
            CosmologicalParticleSnapshot::from_mesh(&replay).canonical_bytes()
        );
    }
}
