import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/game/enemy_combat_fx.dart';
import 'package:dragon_lunaryvell/game/enemy_archetypes.dart';

void main() {
  test('windup uses real volley cadence and is hidden outside attack eligibility', () {
    for (final enemy in EnemyArchetypes.all) {
      for (final wave in <int>[1, 10, 25]) {
        final interval = enemy.attackIntervalAtWave(wave);
        expect(EnemyCombatFx.chargeProgress(0, interval, true), 0);
        expect(EnemyCombatFx.chargeProgress(interval - .11, interval, true), closeTo(.5, .001));
        expect(EnemyCombatFx.chargeProgress(interval, interval, true), closeTo(1, .001));
        expect(EnemyCombatFx.chargeProgress(interval, interval, false), 0);
      }
    }
  });

  test('six distinct sigils and bounded effects render with no image assets', () {
    final signatures = <String>{};
    const origin = Offset(40, 40);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (var type = 0; type < 6; type++) {
      final path = EnemyCombatFx.sigil(type, origin, 100);
      final bounds = path.getBounds();
      expect(bounds.width, lessThanOrEqualTo(36));
      expect(bounds.height, lessThanOrEqualTo(36));
      signatures.add(path.computeMetrics().map((m) => m.length.toStringAsFixed(2)).join(','));
      for (final p in <double>[0, .5, 1]) {
        EnemyCombatFx.drawAttack(canvas, origin, type, p, 1-p);
        EnemyCombatFx.drawDefeat(canvas, origin, type, p * EnemyCombatFx.defeatSeconds);
      }
    }
    expect(signatures.length, 6);
    for (final v in <Offset>[Offset.zero, const Offset(0, 1), const Offset(1, -1)]) {
      EnemyCombatFx.drawHostileMarker(canvas, origin, v);
    }
    recorder.endRecording().dispose();
  });
}
