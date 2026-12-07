import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/game/enemy_formation_rules.dart';

void main() {
  test('squads share a pattern and species; later groups rotate', () {
    for (var wave = 1; wave <= 25; wave++) {
      final slots = List.generate(12, (i) => EnemyFormationRules.slot(wave, i));
      expect(slots.map((s) => s.pattern).toSet().length, 4);
      for (var i = 0; i < 12; i += 3) {
        final squad = slots.sublist(i, i + 3);
        expect(squad.map((s) => s.member), [0, 1, 2]);
        expect(squad.map((s) => s.pattern).toSet().length, 1);
        expect(squad.map((s) => s.enemyType).toSet().length, 1);
        expect(squad.first.enemyType, inInclusiveRange(0,
            wave >= 8 ? 5 : wave >= 4 ? 4 : 2));
      }
    }
  });

  test('squad pacing preserves average spawn pressure', () {
    for (var wave = 1; wave <= 99; wave++) {
      final base = EnemyFormationRules.baseInterval(wave);
      final intervals = List.generate(3,
          (i) => EnemyFormationRules.spawnInterval(wave, i + 1));
      expect(intervals.reduce((a, b) => a + b), closeTo(3 * base, 1e-9));
      expect(intervals[0], lessThan(base));
      expect(intervals[2], greaterThan(base));
    }
  });

  test('paths stay within the battlefield, including narrow viewports', () {
    for (final width in [50.0, 240.0, 360.0, 800.0]) {
      for (var i = 0; i < 12; i++) {
        final slot = EnemyFormationRules.slot(8, i);
        final margin = width < 70 ? width / 2 : 35.0;
        for (var frame = 0; frame < 300; frame++) {
          final t = frame * .02;
          final x = slot.xAt(t, width, 20);
          expect(x, inInclusiveRange(margin, width - margin));
          expect((slot.xAt(t + .02, width, 20) - x).abs(),
              lessThan(width * .012));
          expect(slot.diveMultiplier(t), inInclusiveRange(1, 1.36));
        }
      }
    }
  });

  test('all three lanes have distinct initial positions', () {
    for (var group = 0; group < 4; group++) {
      final x = List.generate(3, (i) =>
          EnemyFormationRules.slot(1, group * 3 + i).xAt(0, 360, 20));
      expect(x.toSet().length, 3);
      for (var a = 0; a < x.length; a++) {
        for (var b = a + 1; b < x.length; b++) {
          expect((x[a] - x[b]).abs(), greaterThan(30));
        }
      }
    }
  });

  test('diving echelon has bounded staggered acceleration', () {
    final slots = List.generate(3, (i) => EnemyFormationRules.slot(4, i));
    expect(slots.first.pattern, EnemyFormationPattern.divingEchelon);
    expect(slots.first.diveMultiplier(.9), greaterThan(1.3));
    expect(slots.last.diveMultiplier(.9), 1.0);
    expect(EnemyFormationRules.slot(1, 0).diveMultiplier(.9), 1.0);
  });
}
