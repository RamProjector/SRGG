//! Small double-precision math primitives for authoritative world coordinates.

use core::ops::{Add, AddAssign, Div, Mul, Neg, Sub, SubAssign};

#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Vec3d {
    pub x: f64,
    pub y: f64,
    pub z: f64,
}

impl Vec3d {
    pub const ZERO: Self = Self::new(0.0, 0.0, 0.0);
    pub const X: Self = Self::new(1.0, 0.0, 0.0);
    pub const Y: Self = Self::new(0.0, 1.0, 0.0);
    pub const Z: Self = Self::new(0.0, 0.0, 1.0);

    pub const fn new(x: f64, y: f64, z: f64) -> Self {
        Self { x, y, z }
    }
    pub fn is_finite(self) -> bool {
        self.x.is_finite() && self.y.is_finite() && self.z.is_finite()
    }
    pub fn dot(self, rhs: Self) -> f64 {
        self.x * rhs.x + self.y * rhs.y + self.z * rhs.z
    }
    pub fn cross(self, rhs: Self) -> Self {
        Self::new(
            self.y * rhs.z - self.z * rhs.y,
            self.z * rhs.x - self.x * rhs.z,
            self.x * rhs.y - self.y * rhs.x,
        )
    }
    pub fn length_squared(self) -> f64 {
        self.dot(self)
    }

    /// Computes the Euclidean length without intermediate square overflow where possible.
    pub fn length(self) -> f64 {
        self.x.hypot(self.y).hypot(self.z)
    }

    /// Returns None for zero-length or non-finite vectors.
    ///
    /// Scaling by the largest component avoids overflow for very large finite
    /// vectors and underflow for subnormal vectors.
    pub fn normalized(self) -> Option<Self> {
        if !self.is_finite() {
            return None;
        }
        let scale = self.x.abs().max(self.y.abs()).max(self.z.abs());
        if scale == 0.0 {
            return None;
        }
        let scaled = self / scale;
        let scaled_length = scaled.length();
        if !scaled_length.is_finite() || scaled_length == 0.0 {
            None
        } else {
            Some(scaled / scaled_length)
        }
    }
}

impl Add for Vec3d {
    type Output = Self;
    fn add(self, rhs: Self) -> Self::Output {
        Self::new(self.x + rhs.x, self.y + rhs.y, self.z + rhs.z)
    }
}
impl AddAssign for Vec3d {
    fn add_assign(&mut self, rhs: Self) {
        *self = *self + rhs;
    }
}
impl Sub for Vec3d {
    type Output = Self;
    fn sub(self, rhs: Self) -> Self::Output {
        Self::new(self.x - rhs.x, self.y - rhs.y, self.z - rhs.z)
    }
}
impl SubAssign for Vec3d {
    fn sub_assign(&mut self, rhs: Self) {
        *self = *self - rhs;
    }
}
impl Mul<f64> for Vec3d {
    type Output = Self;
    fn mul(self, rhs: f64) -> Self::Output {
        Self::new(self.x * rhs, self.y * rhs, self.z * rhs)
    }
}
impl Div<f64> for Vec3d {
    type Output = Self;
    fn div(self, rhs: f64) -> Self::Output {
        Self::new(self.x / rhs, self.y / rhs, self.z / rhs)
    }
}
impl Neg for Vec3d {
    type Output = Self;
    fn neg(self) -> Self::Output {
        Self::new(-self.x, -self.y, -self.z)
    }
}

#[cfg(test)]
mod tests {
    use super::Vec3d;

    #[test]
    fn normalization_handles_extreme_finite_magnitudes() {
        let huge = Vec3d::new(f64::MAX / 4.0, f64::MAX / 4.0, 0.0)
            .normalized()
            .expect("large finite vector should normalize");
        let expected = std::f64::consts::FRAC_1_SQRT_2;
        assert!((huge.x - expected).abs() < 1.0e-15);
        assert!((huge.y - expected).abs() < 1.0e-15);
        assert!(huge.is_finite());

        let smallest_subnormal = f64::from_bits(1);
        let tiny = Vec3d::new(smallest_subnormal, smallest_subnormal, 0.0)
            .normalized()
            .expect("non-zero subnormal vector should normalize");
        assert!((tiny.x - expected).abs() < 1.0e-15);
        assert!((tiny.y - expected).abs() < 1.0e-15);
    }

    #[test]
    fn normalization_rejects_zero_and_non_finite_vectors() {
        assert!(Vec3d::ZERO.normalized().is_none());
        assert!(Vec3d::new(f64::INFINITY, 0.0, 0.0).normalized().is_none());
        assert!(Vec3d::new(f64::NAN, 1.0, 0.0).normalized().is_none());
    }
}
