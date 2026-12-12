//! Compact, versioned identity for a procedurally defined world.
//!
//! This is only the immutable world-generation header. Planet parameters,
//! mutable world deltas, checkpoints and save containers belong to later layers.

use crate::identity::WorldId;

/// Version of the canonical byte representation, independent of generator version.
pub const WORLD_DEFINITION_FORMAT_VERSION: u16 = 1;
/// Four-byte magic + format version + flags + world ID + seed + generator version.
pub const WORLD_DEFINITION_ENCODED_LEN: usize = 36;

const MAGIC: [u8; 4] = *b"SDWF";

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum WorldDefinitionError {
    InvalidLength,
    InvalidMagic,
    UnsupportedFormatVersion(u16),
    UnsupportedFlags(u16),
    InvalidGeneratorVersion,
}

/// Immutable procedural baseline identity.
///
/// The format version describes these bytes; the generator version describes
/// the rules used to reconstruct generated content. They must never be conflated.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct WorldDefinition {
    world_id: WorldId,
    seed: u64,
    generator_version: u32,
}

impl WorldDefinition {
    pub fn new(
        world_id: WorldId,
        seed: u64,
        generator_version: u32,
    ) -> Result<Self, WorldDefinitionError> {
        if generator_version == 0 {
            return Err(WorldDefinitionError::InvalidGeneratorVersion);
        }
        Ok(Self {
            world_id,
            seed,
            generator_version,
        })
    }

    pub const fn world_id(self) -> WorldId {
        self.world_id
    }

    pub const fn seed(self) -> u64 {
        self.seed
    }

    pub const fn generator_version(self) -> u32 {
        self.generator_version
    }

    /// Encodes a canonical, fixed-size little-endian header.
    pub fn encode(self) -> [u8; WORLD_DEFINITION_ENCODED_LEN] {
        let mut bytes = [0_u8; WORLD_DEFINITION_ENCODED_LEN];
        bytes[0..4].copy_from_slice(&MAGIC);
        bytes[4..6].copy_from_slice(&WORLD_DEFINITION_FORMAT_VERSION.to_le_bytes());
        // bytes[6..8] are reserved flags and must remain zero in format v1.
        bytes[8..24].copy_from_slice(&self.world_id.get().to_le_bytes());
        bytes[24..32].copy_from_slice(&self.seed.to_le_bytes());
        bytes[32..36].copy_from_slice(&self.generator_version.to_le_bytes());
        bytes
    }

    /// Decodes only the exact v1 representation; unknown flags and versions fail closed.
    pub fn decode(bytes: &[u8]) -> Result<Self, WorldDefinitionError> {
        if bytes.len() != WORLD_DEFINITION_ENCODED_LEN {
            return Err(WorldDefinitionError::InvalidLength);
        }
        if bytes[0..4] != MAGIC {
            return Err(WorldDefinitionError::InvalidMagic);
        }

        let format_version = u16::from_le_bytes([bytes[4], bytes[5]]);
        if format_version != WORLD_DEFINITION_FORMAT_VERSION {
            return Err(WorldDefinitionError::UnsupportedFormatVersion(
                format_version,
            ));
        }

        let flags = u16::from_le_bytes([bytes[6], bytes[7]]);
        if flags != 0 {
            return Err(WorldDefinitionError::UnsupportedFlags(flags));
        }

        let world_id =
            u128::from_le_bytes(bytes[8..24].try_into().expect("fixed world ID byte range"));
        let seed = u64::from_le_bytes(bytes[24..32].try_into().expect("fixed seed byte range"));
        let generator_version = u32::from_le_bytes(
            bytes[32..36]
                .try_into()
                .expect("fixed generator version byte range"),
        );

        Self::new(WorldId::new(world_id), seed, generator_version)
    }
}

#[cfg(test)]
mod tests {
    use super::{
        WorldDefinition, WorldDefinitionError, WORLD_DEFINITION_ENCODED_LEN,
        WORLD_DEFINITION_FORMAT_VERSION,
    };
    use crate::identity::WorldId;

    fn sample() -> WorldDefinition {
        WorldDefinition::new(
            WorldId::new(0x1122_3344_5566_7788_99AA_BBCC_DDEE_FF00),
            0xA1B2_C3D4_E5F6_0718,
            7,
        )
        .unwrap()
    }

    #[test]
    fn world_definition_round_trips_in_a_fixed_compact_record() {
        let definition = sample();
        let encoded = definition.encode();
        assert_eq!(encoded.len(), WORLD_DEFINITION_ENCODED_LEN);
        assert_eq!(&encoded[0..4], b"SDWF");
        assert_eq!(
            u16::from_le_bytes([encoded[4], encoded[5]]),
            WORLD_DEFINITION_FORMAT_VERSION
        );
        assert_eq!(WorldDefinition::decode(&encoded), Ok(definition));
    }

    #[test]
    fn encoding_is_canonical_and_little_endian() {
        let encoded = sample().encode();
        assert_eq!(
            &encoded[8..24],
            &0x1122_3344_5566_7788_99AA_BBCC_DDEE_FF00_u128.to_le_bytes()
        );
        assert_eq!(&encoded[24..32], &0xA1B2_C3D4_E5F6_0718_u64.to_le_bytes());
        assert_eq!(&encoded[32..36], &7_u32.to_le_bytes());
        assert_eq!(encoded[6..8], [0, 0]);
    }

    #[test]
    fn generator_version_zero_is_rejected() {
        assert_eq!(
            WorldDefinition::new(WorldId::new(1), 2, 0),
            Err(WorldDefinitionError::InvalidGeneratorVersion)
        );
    }

    #[test]
    fn decoder_rejects_wrong_length_magic_version_and_flags() {
        let encoded = sample().encode();
        assert_eq!(
            WorldDefinition::decode(&encoded[..encoded.len() - 1]),
            Err(WorldDefinitionError::InvalidLength)
        );

        let mut wrong_magic = encoded;
        wrong_magic[0] = b'X';
        assert_eq!(
            WorldDefinition::decode(&wrong_magic),
            Err(WorldDefinitionError::InvalidMagic)
        );

        let mut wrong_version = encoded;
        wrong_version[4..6].copy_from_slice(&2_u16.to_le_bytes());
        assert_eq!(
            WorldDefinition::decode(&wrong_version),
            Err(WorldDefinitionError::UnsupportedFormatVersion(2))
        );

        let mut unknown_flags = encoded;
        unknown_flags[6..8].copy_from_slice(&1_u16.to_le_bytes());
        assert_eq!(
            WorldDefinition::decode(&unknown_flags),
            Err(WorldDefinitionError::UnsupportedFlags(1))
        );
    }

    #[test]
    fn decoder_rejects_zero_generator_version() {
        let mut encoded = sample().encode();
        encoded[32..36].copy_from_slice(&0_u32.to_le_bytes());
        assert_eq!(
            WorldDefinition::decode(&encoded),
            Err(WorldDefinitionError::InvalidGeneratorVersion)
        );
    }
}
