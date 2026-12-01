import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Small, species-specific 2D effects. These do not change hitboxes, flight
/// timing, projectile directions, or damage and require no extra textures.
class EnemyCombatFx {
  static const double warningSeconds = .22;
  static const double releaseSeconds = .14;
  static const double defeatSeconds = .26;

  static const colors = <Color>[
    Color(0xFFFFD27B), Color(0xFFADDEFF), Color(0xFFD1A6FF),
    Color(0xFF78F1E8), Color(0xFFFFAE77), Color(0xFFC7AAFF),
  ];

  static Color tint(int type) => colors[type.clamp(0, 5).toInt()];

  static double chargeProgress(double clock, double interval, bool eligible) =>
      eligible ? ((clock - interval + warningSeconds) / warningSeconds)
          .clamp(0.0, 1.0).toDouble() : 0;

  static Path sigil(int type, Offset p, double radius) {
    final r = radius.clamp(0.0, 18.0).toDouble();
    final path = Path();
    final n = <int>[3, 6, 4, 4, 5, 8][type.clamp(0, 5).toInt()];
    for (var i = 0; i < n * 2; i++) {
      final a = -math.pi / 2 + i * math.pi / n;
      final reach = r * (i.isEven ? 1 : <double>[.58,.28,.35,.74,.45,.24][type.clamp(0,5).toInt()]);
      final q = p + Offset(math.cos(a), math.sin(a)) * reach;
      if (i == 0) { path.moveTo(q.dx, q.dy); }
      else { path.lineTo(q.dx, q.dy); }
    }
    return path..close();
  }

  static void drawAttack(Canvas canvas, Offset origin, int type,
      double charge, double release) {
    final c = charge.clamp(0.0, 1.0).toDouble();
    final f = release.clamp(0.0, 1.0).toDouble();
    if (c == 0 && f == 0) return;
    final strength = math.max(c, f);
    final r = 5 + 4 * c + 5 * (1 - f) * (f > 0 ? 1 : 0);
    canvas.drawPath(sigil(type, origin, r), Paint()
      ..color = tint(type).withValues(alpha: strength * .8)
      ..style = PaintingStyle.stroke..strokeWidth = 1.6);
    canvas.drawCircle(origin, 2.2, Paint()
      ..color = const Color(0xFFFFEDD0).withValues(alpha: strength * .9));
  }

  static void drawDefeat(Canvas canvas, Offset center, int type, double age) {
    final progress = (age / defeatSeconds).clamp(0.0, 1.0).toDouble();
    final fade = 1 - progress;
    if (fade <= 0) return;
    final color = tint(type);
    canvas.drawPath(sigil(type, center, 6 + progress * 12), Paint()
      ..color = color.withValues(alpha: fade * .65)
      ..style = PaintingStyle.stroke..strokeWidth = 1.2);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3 + type * .37;
      final v = Offset(math.cos(a), math.sin(a));
      final p = center + v * (5 + progress * 17);
      canvas.drawLine(p, p + v * (3 * fade), Paint()
        ..color = color.withValues(alpha: fade * .75)
        ..strokeWidth = 1.2..strokeCap = StrokeCap.round);
    }
  }

  /// A common warm chevron identifies hostile magic independently of color.
  static void drawHostileMarker(Canvas canvas, Offset center, Offset velocity) {
    if (velocity.distanceSquared == 0) return;
    final v = velocity / velocity.distance;
    final side = Offset(-v.dy, v.dx);
    final tip = center + v * 9;
    final base = center + v * 4;
    final left = base + side * 5;
    final right = base - side * 5;
    canvas.drawPath(Path()..moveTo(left.dx, left.dy)
      ..lineTo(tip.dx, tip.dy)..lineTo(right.dx, right.dy), Paint()
      ..color = const Color(0xFFFFB68A)..strokeWidth = 1.4
      ..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
  }
}
