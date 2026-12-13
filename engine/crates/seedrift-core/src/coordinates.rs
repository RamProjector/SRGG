//! Frame-tagged spatial values.
//!
//! Coordinates are expressed in metres in the named frame. This module does
//! not define frame transforms; conversion requires an explicit transform
//! service in a later engine layer.

use crate::{identity::CoordinateFrameId, math::Vec3d};

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum CoordinateError {
    NonFinite,
    ZeroDirection,
    FrameMismatch,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Position3d {
    frame: CoordinateFrameId,
    meters: Vec3d,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Displacement3d {
    frame: CoordinateFrameId,
    meters: Vec3d,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Direction3d {
    frame: CoordinateFrameId,
    unit_vector: Vec3d,
}

/// A three-dimensional velocity vector expressed in metres per second in a named frame.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Velocity3d {
    frame: CoordinateFrameId,
    meters_per_second: Vec3d,
}

impl Position3d {
    pub fn from_meters(frame: CoordinateFrameId, meters: Vec3d) -> Result<Self, CoordinateError> {
        if !meters.is_finite() {
            return Err(CoordinateError::NonFinite);
        }
        Ok(Self { frame, meters })
    }

    pub const fn frame(self) -> CoordinateFrameId {
        self.frame
    }

    pub const fn meters(self) -> Vec3d {
        self.meters
    }

    /// Computes the displacement from origin to this position.
    pub fn displacement_from(self, origin: Self) -> Result<Displacement3d, CoordinateError> {
        if self.frame != origin.frame {
            return Err(CoordinateError::FrameMismatch);
        }
        Displacement3d::from_meters(self.frame, self.meters - origin.meters)
    }

    pub fn translated(self, displacement: Displacement3d) -> Result<Self, CoordinateError> {
        if self.frame != displacement.frame {
            return Err(CoordinateError::FrameMismatch);
        }
        Self::from_meters(self.frame, self.meters + displacement.meters)
    }
}

impl Displacement3d {
    pub fn from_meters(frame: CoordinateFrameId, meters: Vec3d) -> Result<Self, CoordinateError> {
        if !meters.is_finite() {
            return Err(CoordinateError::NonFinite);
        }
        Ok(Self { frame, meters })
    }

    pub const fn frame(self) -> CoordinateFrameId {
        self.frame
    }

    pub const fn meters(self) -> Vec3d {
        self.meters
    }

    pub fn direction(self) -> Result<Direction3d, CoordinateError> {
        let unit_vector = self.meters.normalized().ok_or(if self.meters.is_finite() {
            CoordinateError::ZeroDirection
        } else {
            CoordinateError::NonFinite
        })?;
        Ok(Direction3d {
            frame: self.frame,
            unit_vector,
        })
    }
}

impl Velocity3d {
    pub fn from_meters_per_second(
        frame: CoordinateFrameId,
        meters_per_second: Vec3d,
    ) -> Result<Self, CoordinateError> {
        if !meters_per_second.is_finite() {
            return Err(CoordinateError::NonFinite);
        }
        Ok(Self {
            frame,
            meters_per_second,
        })
    }

    pub const fn frame(self) -> CoordinateFrameId {
        self.frame
    }

    pub const fn meters_per_second(self) -> Vec3d {
        self.meters_per_second
    }
}

impl Direction3d {
    pub fn from_vector(frame: CoordinateFrameId, vector: Vec3d) -> Result<Self, CoordinateError> {
        let unit_vector = vector.normalized().ok_or(if vector.is_finite() {
            CoordinateError::ZeroDirection
        } else {
            CoordinateError::NonFinite
        })?;
        Ok(Self { frame, unit_vector })
    }

    pub const fn frame(self) -> CoordinateFrameId {
        self.frame
    }

    pub const fn unit_vector(self) -> Vec3d {
        self.unit_vector
    }
}

#[cfg(test)]
mod tests {
    use super::{CoordinateError, Direction3d, Displacement3d, Position3d, Velocity3d};
    use crate::{identity::CoordinateFrameId, math::Vec3d};

    #[test]
    fn positions_require_finite_metre_coordinates() {
        let frame = CoordinateFrameId::new(1);
        assert!(Position3d::from_meters(frame, Vec3d::new(1.0, 2.0, 3.0)).is_ok());
        assert_eq!(
            Position3d::from_meters(frame, Vec3d::new(f64::NAN, 0.0, 0.0)),
            Err(CoordinateError::NonFinite)
        );
    }

    #[test]
    fn displacement_and_translation_require_matching_frames() {
        let a = CoordinateFrameId::new(1);
        let b = CoordinateFrameId::new(2);
        let origin = Position3d::from_meters(a, Vec3d::ZERO).unwrap();
        let target = Position3d::from_meters(a, Vec3d::new(3.0, 4.0, 0.0)).unwrap();
        let delta = target.displacement_from(origin).unwrap();
        assert_eq!(delta.meters(), Vec3d::new(3.0, 4.0, 0.0));
        assert_eq!(origin.translated(delta).unwrap(), target);

        let other_frame = Position3d::from_meters(b, Vec3d::ZERO).unwrap();
        assert_eq!(
            target.displacement_from(other_frame),
            Err(CoordinateError::FrameMismatch)
        );
        let foreign_delta = Displacement3d::from_meters(b, Vec3d::X).unwrap();
        assert_eq!(
            target.translated(foreign_delta),
            Err(CoordinateError::FrameMismatch)
        );
    }

    #[test]
    fn coordinate_arithmetic_rejects_finite_input_overflow() {
        let frame = CoordinateFrameId::new(4);
        let positive = Position3d::from_meters(frame, Vec3d::new(f64::MAX, 0.0, 0.0)).unwrap();
        let negative = Position3d::from_meters(frame, Vec3d::new(-f64::MAX, 0.0, 0.0)).unwrap();
        assert_eq!(
            positive.displacement_from(negative),
            Err(CoordinateError::NonFinite)
        );

        let large_delta =
            Displacement3d::from_meters(frame, Vec3d::new(f64::MAX, 0.0, 0.0)).unwrap();
        assert_eq!(
            positive.translated(large_delta),
            Err(CoordinateError::NonFinite)
        );
    }

    #[test]
    fn velocities_are_finite_and_retain_their_coordinate_frame() {
        let frame = CoordinateFrameId::new(8);
        let velocity = Velocity3d::from_meters_per_second(frame, Vec3d::new(1.0, -2.0, 3.0))
            .expect("finite SI velocity");
        assert_eq!(velocity.frame(), frame);
        assert_eq!(velocity.meters_per_second(), Vec3d::new(1.0, -2.0, 3.0));
        assert_eq!(
            Velocity3d::from_meters_per_second(frame, Vec3d::new(f64::NAN, 0.0, 0.0)),
            Err(CoordinateError::NonFinite)
        );
    }

    #[test]
    fn directions_are_normalized_and_reject_zero_or_non_finite_inputs() {
        let frame = CoordinateFrameId::new(3);
        let direction = Direction3d::from_vector(frame, Vec3d::new(3.0, 0.0, 4.0)).unwrap();
        assert!((direction.unit_vector().length() - 1.0).abs() < 1.0e-12);
        assert_eq!(
            Direction3d::from_vector(frame, Vec3d::ZERO),
            Err(CoordinateError::ZeroDirection)
        );
        assert_eq!(
            Direction3d::from_vector(frame, Vec3d::new(f64::INFINITY, 0.0, 0.0)),
            Err(CoordinateError::NonFinite)
        );
    }
}
