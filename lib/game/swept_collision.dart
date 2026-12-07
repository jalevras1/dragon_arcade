import 'dart:math' as math;

/// Earliest contact of a moving point with a moving circular hitbox.
/// The caller subtracts the target position at each end of the frame,
/// producing a segment relative to a stationary circle at the origin.
class SweptCollision {
  const SweptCollision._();

  static double? firstContact(
      double x0, double y0, double x1, double y1, double radius) {
    final c = x0 * x0 + y0 * y0 - radius * radius;
    if (c <= 0) return 0.0;
    final dx = x1 - x0;
    final dy = y1 - y0;
    final a = dx * dx + dy * dy;
    if (a == 0) return null;
    final b = x0 * dx + y0 * dy;
    if (b >= 0) return null;
    final discriminant = b * b - a * c;
    if (discriminant < 0) return null;
    final fraction = (-b - math.sqrt(discriminant)) / a;
    return fraction >= 0 && fraction <= 1 ? fraction : null;
  }
}
