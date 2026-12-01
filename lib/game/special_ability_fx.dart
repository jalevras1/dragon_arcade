import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'premium_projectile_fx.dart';

/// Restrained, element-specific casting seals positioned behind the dragon.
class SpecialAbilityFx {
  static const ids = <String>['astralis', 'temperstryx', 'ignivar',
    'nyxariel', 'solarion', 'aquaryth'];

  static String cueFor(String id) => 'special_${ids.contains(id) ? id : ids.first}';

  static void drawCast(Canvas canvas, Offset center, String id, double progress) {
    final t = progress.clamp(0.0, 1.0).toDouble();
    final opacity = (1 - t) * math.min(1.0, t * 12 + .25);
    if (opacity <= 0) return;
    final radius = 19 + t * 31;
    final color = PremiumProjectileFx.colorFor(id);
    final index = ids.indexOf(id).clamp(0, 5).toInt();
    final count = <int>[5, 3, 4, 2, 8, 6][index];
    final paint = Paint()..color = color.withValues(alpha: opacity * .63)
      ..style = PaintingStyle.stroke..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final a = i * 2 * math.pi / count + (index.isEven ? t : -t) * .55;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
          a, math.pi / count * 1.25, false, paint);
      final p = center + Offset(math.cos(a), math.sin(a)) * radius;
      final radial = Offset(math.cos(a), math.sin(a));
      final tangent = Offset(-radial.dy, radial.dx);
      final tip = p + radial * (4 + index * .4);
      final left = p + tangent * 3;
      final right = p - tangent * 3;
      canvas.drawPath(Path()..moveTo(left.dx, left.dy)
        ..lineTo(tip.dx, tip.dy)..lineTo(right.dx, right.dy), paint);
    }
  }
}
