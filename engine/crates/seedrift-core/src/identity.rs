//! Stable identifiers. Allocation and persistence policy live above this layer.

#[derive(Clone, Copy, Debug, Eq, Hash, Ord, PartialEq, PartialOrd)]
pub struct WorldId(u128);

impl WorldId {
    pub const fn new(value: u128) -> Self {
        Self(value)
    }

    pub const fn get(self) -> u128 {
        self.0
    }
}

#[derive(Clone, Copy, Debug, Eq, Hash, Ord, PartialEq, PartialOrd)]
pub struct EntityId(u128);

impl EntityId {
    pub const fn new(value: u128) -> Self { Self(value) }
    pub const fn get(self) -> u128 { self.0 }
}
