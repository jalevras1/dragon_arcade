import 'dart:math' as math;

/// Deterministic, staggered three-dragon enemy flights. No extra artwork,
/// timers, or per-frame random values; each slot is a pure flight function.
enum EnemyFormationPattern { chevron, serpentine, pincer, divingEchelon }

class EnemyFormationSlot {
  const EnemyFormationSlot({
    required this.pattern,
    required this.member,
    required this.enemyType,
    required this.stagger,
    required this.mirrored,
  });

  final EnemyFormationPattern pattern;
  final int member, enemyType;
  final double stagger;
  final bool mirrored;

  double xAt(double age, double width, double radius) {
    final margin = math.min(radius + 15, width / 2);
    final span = width - 2 * margin;
    // The elapsed squad clock compensates for staggered entrances.
    final t = age + member * stagger;
    final lane = const <double>[0, -1, 1][member];
    final offset = switch (pattern) {
      EnemyFormationPattern.chevron =>
        lane * .29 + .09 * math.sin(t * 1.25),
      EnemyFormationPattern.serpentine =>
        lane * .23 + .14 * math.sin(t * 1.8 - lane * .55),
      EnemyFormationPattern.pincer =>
        lane * (.29 + .10 * math.cos(t * 1.25)) +
          .045 * math.sin(t * 1.1),
      EnemyFormationPattern.divingEchelon =>
        lane * .23 + .13 * math.sin(t * 1.5 + member * .55),
    };
    return width / 2 + span * offset * (mirrored ? -1 : 1);
  }

  /// Echelon members accelerate one by one, without snapping or teleporting.
  double diveMultiplier(double age) {
    if (pattern != EnemyFormationPattern.divingEchelon) return 1;
    final pulse = math.max(0.0, math.sin(age * 1.65 - member * .85));
    return 1 + .36 * pulse * pulse;
  }
}

class EnemyFormationRules {
  const EnemyFormationRules._();

  static const int squadSize = 3;
  static const int maxActiveEnemies = 12;

  static double baseInterval(int wave) =>
      math.max(.32, .95 - wave * .035).toDouble();

  static double staggerForWave(int wave) =>
      math.min(.24, baseInterval(wave) * .60).toDouble();

  /// Closer squad members followed by breathing room. The total time for
  /// three enemies is unchanged from the old solo-spawn cadence.
  static double spawnInterval(int wave, int index) {
    final base = baseInterval(wave);
    if (index == 0) return base;
    final stagger = staggerForWave(wave);
    return index % squadSize == 0 ? base * squadSize - 2 * stagger : stagger;
  }

  static EnemyFormationSlot slot(int wave, int index) {
    final group = index ~/ squadSize;
    final available = wave >= 8 ? 6 : wave >= 4 ? 5 : 3;
    final pattern = EnemyFormationPattern.values[
        (wave - 1 + group) % EnemyFormationPattern.values.length];
    return EnemyFormationSlot(
      pattern: pattern,
      member: index % squadSize,
      enemyType: (wave - 1 + group) % available,
      stagger: staggerForWave(wave),
      mirrored: group.isOdd,
    );
  }
}
