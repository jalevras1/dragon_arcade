import 'package:dragon_lunaryvell/game/boss_encounter_fx.dart';
import 'package:dragon_lunaryvell/game/boss_encounter_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('boss ribbon stays above boss and outside right control column', () {
    for (final width in <double>[320, 360, 393, 414, 480]) {
      final plate = BossEncounterFx.statusPlateForWidth(width);
      expect(plate.left, greaterThan(0), reason: 'width $width');
      expect(plate.right, lessThan(width * .76),
          reason: 'DEV control must retain its space at width $width');
      expect(plate.top, greaterThanOrEqualTo(50));
      expect(plate.bottom, lessThanOrEqualTo(100),
          reason: 'boss sprite begins near y=100 at width $width');
      expect(plate.height, lessThan(50));
      expect(plate.width, lessThan(width * .65));
    }
  });

  test('all five bosses retain unique attack identity and phase labels', () {
    final names = <String>{};
    for (final wave in <int>[5, 10, 15, 20, 25]) {
      names.add(BossEncounterRules.nameForWave(wave));
      expect(BossEncounterFx.hue(wave), BossEncounterFx.hues[(wave ~/ 5) - 1]);
      for (final phase in BossCombatPhase.values) {
        expect(BossEncounterRules.phaseName(phase), isNotEmpty);
        expect(BossEncounterRules.signatureForWave(wave, phase), isNotEmpty);
      }
    }
    expect(names.length, 5);
  });
}
