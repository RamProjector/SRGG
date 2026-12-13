//! Explicit rigid transforms between named coordinate frames.
//!
//! A transform maps coordinates expressed in its source frame into its target
//! frame. Rotation axes are the source frame's unit basis vectors expressed in
//! target-frame coordinates; translation is expressed in the target frame.
//! This module deliberately supports rigid transforms only (no scale/shear).

use crate::{
    coordinates::{CoordinateError, Direction3d, Displacement3d, Position3d},
    identity::CoordinateFrameId,
    math::Vec3d,
};

const ORTHONORMAL_TOLERANCE: f64 = 1.0e-10;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum TransformError {
    NonFinite,
    InvalidRotation,
    FrameMismatch,
    Coordinate(CoordinateError),
}

impl From<CoordinateError> for TransformError {
    fn from(value: CoordinateError) -> Self {
        Self::Coordinate(value)
    }
}

/// Rigid mapping from one named frame to another.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct FrameTransform3d {
    source: CoordinateFrameId,
    target: CoordinateFrameId,
    x_axis_in_target: Vec3d,
    y_axis_in_target: Vec3d,
    z_axis_in_target: Vec3d,
    translation_in_target_m: Vec3d,
}

impl FrameTransform3d {
    pub fn new(
        source: CoordinateFrameId,
        target: CoordinateFrameId,
        x_axis_in_target: Vec3d,
        y_axis_in_target: Vec3d,
        z_axis_in_target: Vec3d,
        translation_in_target_m: Vec3d,
    ) -> Result<Self, TransformError> {
        if !x_axis_in_target.is_finite()
            || !y_axis_in_target.is_finite()
            || !z_axis_in_target.is_finite()
            || !translation_in_target_m.is_finite()
        {
            return Err(TransformError::NonFinite);
        }

        let unit_axes = [x_axis_in_target, y_axis_in_target, z_axis_in_target];
        let orthonormal = unit_axes
            .iter()
            .all(|axis| (axis.length() - 1.0).abs() <= ORTHONORMAL_TOLERANCE);
        let perpendicular = x_axis_in_target.dot(y_axis_in_target).abs() <= ORTHONORMAL_TOLERANCE
            && x_axis_in_target.dot(z_axis_in_target).abs() <= ORTHONORMAL_TOLERANCE
            && y_axis_in_target.dot(z_axis_in_target).abs() <= ORTHONORMAL_TOLERANCE;
        let right_handed = (x_axis_in_target
            .cross(y_axis_in_target)
            .dot(z_axis_in_target)
            - 1.0)
            .abs()
            <= ORTHONORMAL_TOLERANCE;

        if !orthonormal || !perpendicular || !right_handed {
            return Err(TransformError::InvalidRotation);
        }

        Ok(Self {
            source,
            target,
            x_axis_in_target,
            y_axis_in_target,
            z_axis_in_target,
            translation_in_target_m,
        })
    }

    pub fn translation(
        source: CoordinateFrameId,
        target: CoordinateFrameId,
        translation_in_target_m: Vec3d,
    ) -> Result<Self, TransformError> {
        Self::new(
            source,
            target,
            Vec3d::X,
            Vec3d::Y,
            Vec3d::Z,
            translation_in_target_m,
        )
    }

    pub const fn source_frame(self) -> CoordinateFrameId {
        self.source
    }

    pub const fn target_frame(self) -> CoordinateFrameId {
        self.target
    }

    fn rotate(self, vector: Vec3d) -> Vec3d {
        self.x_axis_in_target * vector.x
            + self.y_axis_in_target * vector.y
            + self.z_axis_in_target * vector.z
    }

    pub fn transform_position(self, position: Position3d) -> Result<Position3d, TransformError> {
        if position.frame() != self.source {
            return Err(TransformError::FrameMismatch);
        }
        Position3d::from_meters(
            self.target,
            self.rotate(position.meters()) + self.translation_in_target_m,
        )
        .map_err(Into::into)
    }

    pub fn transform_displacement(
        self,
        displacement: Displacement3d,
    ) -> Result<Displacement3d, TransformError> {
        if displacement.frame() != self.source {
            return Err(TransformError::FrameMismatch);
        }
        Displacement3d::from_meters(self.target, self.rotate(displacement.meters()))
            .map_err(Into::into)
    }

    pub fn transform_direction(
        self,
        direction: Direction3d,
    ) -> Result<Direction3d, TransformError> {
        if direction.frame() != self.source {
            return Err(TransformError::FrameMismatch);
        }
        Direction3d::from_vector(self.target, self.rotate(direction.unit_vector()))
            .map_err(Into::into)
    }

    /// Returns the exact rigid inverse (up to floating-point rounding).
    pub fn inverse(self) -> Result<Self, TransformError> {
        let inverse_x = Vec3d::new(
            self.x_axis_in_target.x,
            self.y_axis_in_target.x,
            self.z_axis_in_target.x,
        );
        let inverse_y = Vec3d::new(
            self.x_axis_in_target.y,
            self.y_axis_in_target.y,
            self.z_axis_in_target.y,
        );
        let inverse_z = Vec3d::new(
            self.x_axis_in_target.z,
            self.y_axis_in_target.z,
            self.z_axis_in_target.z,
        );
        let inverse_rotation = Self::new(
            self.target,
            self.source,
            inverse_x,
            inverse_y,
            inverse_z,
            Vec3d::ZERO,
        )?;
        let inverse_translation = -inverse_rotation.rotate(self.translation_in_target_m);
        Self::new(
            self.target,
            self.source,
            inverse_x,
            inverse_y,
            inverse_z,
            inverse_translation,
        )
    }
}

#[cfg(test)]
mod tests {
    use super::{FrameTransform3d, TransformError};
    use crate::{
        coordinates::{Direction3d, Displacement3d, Position3d},
        identity::CoordinateFrameId,
        math::Vec3d,
    };

    fn close(a: Vec3d, b: Vec3d) {
        assert!((a.x - b.x).abs() < 1.0e-10);
        assert!((a.y - b.y).abs() < 1.0e-10);
        assert!((a.z - b.z).abs() < 1.0e-10);
    }

    #[test]
    fn translation_maps_positions_but_not_directions_or_displacements() {
        let world = CoordinateFrameId::new(1);
        let local = CoordinateFrameId::new(2);
        let transform =
            FrameTransform3d::translation(world, local, Vec3d::new(-100.0, 0.0, 25.0)).unwrap();
        let point = Position3d::from_meters(world, Vec3d::new(110.0, 5.0, 5.0)).unwrap();
        let mapped = transform.transform_position(point).unwrap();
        close(mapped.meters(), Vec3d::new(10.0, 5.0, 30.0));

        let delta = Displacement3d::from_meters(world, Vec3d::X).unwrap();
        close(
            transform.transform_displacement(delta).unwrap().meters(),
            Vec3d::X,
        );
        let direction = Direction3d::from_vector(world, Vec3d::Y).unwrap();
        close(
            transform
                .transform_direction(direction)
                .unwrap()
                .unit_vector(),
            Vec3d::Y,
        );
    }

    #[test]
    fn inverse_round_trips_positions_and_rotated_vectors() {
        let source = CoordinateFrameId::new(3);
        let target = CoordinateFrameId::new(4);
        let transform = FrameTransform3d::new(
            source,
            target,
            Vec3d::Y,
            -Vec3d::X,
            Vec3d::Z,
            Vec3d::new(8.0, -2.0, 4.0),
        )
        .unwrap();
        let point = Position3d::from_meters(source, Vec3d::new(2.0, 3.0, 5.0)).unwrap();
        let mapped = transform.transform_position(point).unwrap();
        let restored = transform
            .inverse()
            .unwrap()
            .transform_position(mapped)
            .unwrap();
        close(restored.meters(), point.meters());
    }

    #[test]
    fn rejects_mismatched_frames_non_finite_values_and_invalid_rotation() {
        let a = CoordinateFrameId::new(5);
        let b = CoordinateFrameId::new(6);
        let c = CoordinateFrameId::new(7);
        let transform = FrameTransform3d::translation(a, b, Vec3d::ZERO).unwrap();
        let foreign = Position3d::from_meters(c, Vec3d::ZERO).unwrap();
        assert_eq!(
            transform.transform_position(foreign),
            Err(TransformError::FrameMismatch)
        );
        assert_eq!(
            FrameTransform3d::translation(a, b, Vec3d::new(f64::NAN, 0.0, 0.0)),
            Err(TransformError::NonFinite)
        );
        assert_eq!(
            FrameTransform3d::new(a, b, Vec3d::X * 2.0, Vec3d::Y, Vec3d::Z, Vec3d::ZERO),
            Err(TransformError::InvalidRotation)
        );
    }
}
