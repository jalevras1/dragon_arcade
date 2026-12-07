import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../game/dragon_profile.dart';

class AtelierItem {
  const AtelierItem(this.id, this.name, this.suggestedPrice, this.description,
      this.primary, this.secondary);
  final String id, name, suggestedPrice, description;
  final Color primary, secondary;

  static const catalog = <AtelierItem>[
    AtelierItem('moontrail_silver', 'Silver Moontrail', r'$0.99',
        'Silver stardust in the wake of your dragon.',
        Color(0xFFE5EFFB), Color(0xFF7797C9)),
    AtelierItem('moontrail_aurora', 'Aurora Moontrail', r'$0.99',
        'Teal and violet ribbons of celestial light.',
        Color(0xFF7EF5D9), Color(0xFF9976EE)),
    AtelierItem('aura_eclipse', 'Eclipse Halo', r'$1.49',
        'A delicate dark-gold orbit with crescent sparks.',
        Color(0xFFFFD48C), Color(0xFF7962AB)),
    AtelierItem('atelier_founder', 'Founders Collection', r'$2.99',
        'Three matching visual effects; no combat advantage.',
        Color(0xFFF9DC95), Color(0xFF7ACDEB)),
  ];
}

/// Developer-only preview. No checkout, entitlement or ownership is simulated.
class MoonlightAtelier extends StatelessWidget {
  const MoonlightAtelier({super.key, required this.dragon});
  final DragonProfile dragon;

  String get _art => dragon.id == 'astralis'
      ? 'assets/images/dragons/astralis/flight/astralis_flight_wing_03.png'
      : 'assets/images/run31/dragons/${dragon.id == 'temperstryx' ? 'tempestryx' : dragon.id}_flight_base.png';

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .87),
      child: ListView(padding: const EdgeInsets.all(18), shrinkWrap: true, children: [
        Row(children: [
          const Expanded(child: Text('MOONLIGHT ATELIER',
              style: TextStyle(color: Color(0xFFFFD48C),
                  fontSize: 19, letterSpacing: 2, fontWeight: FontWeight.w700))),
          IconButton(onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close)),
        ]),
        const Text('DEVELOPMENT PREVIEW · NO PURCHASES',
            style: TextStyle(color: Color(0xFF9FB7D4), fontSize: 11)),
        const SizedBox(height: 12),
        for (final item in AtelierItem.catalog)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF192742), Color(0xFF0A1227)]),
              border: Border.all(color: item.primary.withValues(alpha: .45)),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              SizedBox(width: 100, height: 120, child: Stack(fit: StackFit.expand, children: [
                CustomPaint(painter: _AtelierArt(item)),
                Center(child: Image.asset(_art, width: 82, height: 78,
                    fit: BoxFit.contain, errorBuilder: (_, error, stack) =>
                        const Icon(Icons.auto_awesome, color: Colors.white))),
              ])),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.name, style: TextStyle(color: item.primary,
                    fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(item.description, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                Text('Suggested US price: ${item.suggestedPrice}',
                    style: const TextStyle(color: Color(0xFFFFD48C), fontSize: 12)),
              ])),
            ]),
          ),
      ]),
    ),
  );
}

class _AtelierArt extends CustomPainter {
  const _AtelierArt(this.item);
  final AtelierItem item;
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .46);
    final radius = size.width * .36;
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4;
    if (item.id == 'aura_eclipse' || item.id == 'atelier_founder') {
      for (var i = 0; i < 3; i++) {
        paint.color = item.primary.withValues(alpha: .55 - i * .13);
        canvas.drawArc(Rect.fromCircle(center: center, radius: radius + i * 4),
            -.8 + i * .4, 4.5, false, paint);
      }
    }
    if (item.id != 'aura_eclipse') {
      for (var i = 0; i < 3; i++) {
        final path = Path()..moveTo(center.dx + (i - 1) * 10, center.dy);
        for (var j = 1; j <= 28; j++) {
          final t = j / 28;
          path.lineTo(center.dx + (i - 1) * (10 + 12 * t) +
              math.sin(t * 6 + i * 2) * 9 * t, center.dy + t * size.height * .48);
        }
        paint.color = (i.isEven ? item.primary : item.secondary).withValues(alpha: .64);
        canvas.drawPath(path, paint);
      }
    }
    for (var i = 0; i < 19; i++) {
      final a = i * 2.399;
      final r = radius * (.62 + (i % 5) * .14);
      final p = center + Offset(math.cos(a) * r, math.sin(a) * r);
      paint.color = (i.isEven ? item.primary : item.secondary).withValues(alpha: .7);
      canvas.drawLine(p - const Offset(2, 0), p + const Offset(2, 0), paint);
      canvas.drawLine(p - const Offset(0, 2), p + const Offset(0, 2), paint);
    }
  }
  @override
  bool shouldRepaint(covariant _AtelierArt oldDelegate) => oldDelegate.item != item;
}
