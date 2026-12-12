//! Deterministic, engine-owned pseudo-random streams.
//!
//! SplitMix64 is deliberately used as a small, specified non-cryptographic
//! generator. Its algorithm/version and state must be persisted together when
//! a stream affects durable world generation or simulation outcomes.

use crate::identity::{EntityId, WorldId};

/// Version of the exact stream algorithm and output mapping.
pub const RNG_ALGORITHM_VERSION: u32 = 1;

const GOLDEN_GAMMA: u64 = 0x9E37_79B9_7F4A_7C15;
const MIX_1: u64 = 0xBF58_476D_1CE4_E5B9;
const MIX_2: u64 = 0x94D0_49BB_1331_11EB;
const UNIT_F64_SCALE: f64 = 1.0 / ((1_u64 << 53) as f64);

/// A deterministic SplitMix64 stream. This is not suitable for cryptography.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct SeededRng {
    state: u64,
}

impl SeededRng {
    /// Starts a stream from an explicit seed.
    pub const fn new(seed: u64) -> Self {
        Self { state: seed }
    }

    /// Restores the exact internal state of a version-1 stream.
    pub const fn from_state(state: u64) -> Self {
        Self { state }
    }

    /// Returns the internal state for versioned persistence.
    pub const fn state(self) -> u64 {
        self.state
    }

    /// Derives an independent deterministic stream from stable world/entity
    /// identity and a caller-defined stream ID. Does not consume another RNG.
    pub fn for_entity(world: WorldId, entity: EntityId, stream_id: u64) -> Self {
        let world = world.get();
        let entity = entity.get();
        let mut seed = mix64(world as u64 ^ stream_id);
        seed = mix64(seed ^ (world >> 64) as u64);
        seed = mix64(seed ^ entity as u64);
        seed = mix64(seed ^ (entity >> 64) as u64);
        Self::new(seed)
    }

    /// Advances the stream and returns one deterministic 64-bit value.
    pub fn next_u64(&mut self) -> u64 {
        self.state = self.state.wrapping_add(GOLDEN_GAMMA);
        mix64(self.state)
    }

    /// Returns the high 32 bits of the next 64-bit output.
    pub fn next_u32(&mut self) -> u32 {
        (self.next_u64() >> 32) as u32
    }

    /// Returns a uniformly mapped f64 in the half-open interval [0, 1).
    pub fn next_f64(&mut self) -> f64 {
        ((self.next_u64() >> 11) as f64) * UNIT_F64_SCALE
    }

    /// Returns an unbiased integer in [0, upper_exclusive), or None for zero.
    pub fn range_u64(&mut self, upper_exclusive: u64) -> Option<u64> {
        if upper_exclusive == 0 {
            return None;
        }

        // Rejection removes modulo bias while keeping the result deterministic.
        let threshold = upper_exclusive.wrapping_neg() % upper_exclusive;
        loop {
            let value = self.next_u64();
            if value >= threshold {
                return Some(value % upper_exclusive);
            }
        }
    }
}

fn mix64(mut value: u64) -> u64 {
    value = (value ^ (value >> 30)).wrapping_mul(MIX_1);
    value = (value ^ (value >> 27)).wrapping_mul(MIX_2);
    value ^ (value >> 31)
}

#[cfg(test)]
mod tests {
    use super::{SeededRng, RNG_ALGORITHM_VERSION};
    use crate::identity::{EntityId, WorldId};

    #[test]
    fn splitmix64_matches_version_one_reference_vector() {
        let mut rng = SeededRng::new(0);
        assert_eq!(RNG_ALGORITHM_VERSION, 1);
        assert_eq!(rng.next_u64(), 0xE220_A839_7B1D_CDAF);
        assert_eq!(rng.next_u64(), 0x6E78_9E6A_A1B9_65F4);
        assert_eq!(rng.next_u64(), 0x06C4_5D18_8009_454F);
        assert_eq!(rng.next_u64(), 0xF88B_B8A8_724C_81EC);
    }

    #[test]
    fn restoring_state_replays_the_exact_stream() {
        let mut original = SeededRng::new(0x1234_5678);
        let _ = original.next_u64();
        let saved_state = original.state();
        let expected = [
            original.next_u64(),
            original.next_u64(),
            original.next_u64(),
        ];

        let mut restored = SeededRng::from_state(saved_state);
        assert_eq!(
            expected,
            [
                restored.next_u64(),
                restored.next_u64(),
                restored.next_u64()
            ]
        );
    }

    #[test]
    fn entity_streams_are_stable_and_separated_by_identity_or_stream() {
        let world = WorldId::new(0x1122_3344_5566_7788_99AA_BBCC_DDEE_FF00);
        let entity = EntityId::new(0x0102_0304_0506_0708_1112_1314_1516_1718);
        let mut first = SeededRng::for_entity(world, entity, 7);
        let mut repeat = SeededRng::for_entity(world, entity, 7);
        let mut other_stream = SeededRng::for_entity(world, entity, 8);
        let mut other_entity = SeededRng::for_entity(world, EntityId::new(9), 7);

        assert_eq!(first.next_u64(), repeat.next_u64());
        assert_ne!(first.next_u64(), other_stream.next_u64());
        assert_ne!(first.next_u64(), other_entity.next_u64());
    }

    #[test]
    fn floating_point_samples_are_finite_and_half_open() {
        let mut rng = SeededRng::new(u64::MAX);
        for _ in 0..10_000 {
            let sample = rng.next_f64();
            assert!(sample.is_finite());
            assert!((0.0..1.0).contains(&sample));
        }
    }

    #[test]
    fn integer_ranges_are_bounded_and_zero_range_is_rejected() {
        let mut rng = SeededRng::new(42);
        assert_eq!(rng.range_u64(0), None);
        for upper in [1, 2, 3, 10, u32::MAX as u64, u64::MAX] {
            for _ in 0..1_000 {
                assert!(rng.range_u64(upper).expect("nonzero bound") < upper);
            }
        }
    }
}
