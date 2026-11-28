import 'dart:ui' show Canvas, Offset, PictureRecorder;

import 'package:dragon_lunaryvell/game/boss_encounter_fx.dart';
import 'package:dragon_lunaryvell/game/boss_encounter_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const waves = <int>[5, 10, 15, 20, 25];

  test('five bosses match chapter art with fixed elemental identities', () {
    expect(BossEncounterRules.names.length, 5);
    expect(BossEncounterRules.names.toSet().length, 5);
    expect(BossEncounterFx.hues.toSet().length, 5);
    expect(waves.map(BossEncounterRules.magicTypeForWave).toSet().length, 5);
    for (var chapter = 0; chapter < 5; chapter++) {
      expect(BossEncounterRules.chapterForWave(waves[chapter]), chapter);
      expect(BossEncounterRules.nameForWave(waves[chapter]),
          BossEncounterRules.names[chapter]);
    }
    expect(BossEncounterRules.shieldForWave(5), greaterThan(0));
    expect(BossEncounterRules.shieldForWave(10), 0);
    expect(BossEncounterRules.shieldForWave(20), greaterThan(10));
  });

  test('boss phases change at readable health thresholds', () {
    expect(BossEncounterRules.phaseForHealth(100, 100),
        BossCombatPhase.guarded);
    expect(BossEncounterRules.phaseForHealth(65, 100),
        BossCombatPhase.awakened);
    expect(BossEncounterRules.phaseForHealth(30, 100),
        BossCombatPhase.unleashed);
    for (final phase in BossCombatPhase.values) {
      expect(BossEncounterRules.phaseName(phase), isNotEmpty);
      for (final wave in waves) {
        expect(BossEncounterRules.warningSeconds(wave, phase),
            greaterThanOrEqualTo(.38));
        expect(BossEncounterRules.attackInterval(wave, phase),
            greaterThanOrEqualTo(.74));
      }
    }
  });

  test('each chapter has distinct bounded volleys that travel downward', () {
    final profiles = <String>{};
    for (final wave in waves) {
      for (final phase in BossCombatPhase.values) {
        for (var turn = 0; turn < 2; turn++) {
          final shots = BossEncounterRules.volley(
              wave: wave,
              phase: phase,
              originX: 180,
              originY: 190,
              targetX: 225,
              targetY: 715,
              volleyIndex: turn);
          expect(shots.length, inInclusiveRange(3, 7));
          for (final shot in shots) {
            expect(shot.sourceDx.isFinite, isTrue);
            expect(shot.vx.isFinite, isTrue);
            expect(shot.vy, greaterThan(0));
          }
          if (phase == BossCombatPhase.unleashed && turn == 0) {
            profiles.add('${shots.length}:'
                '${shots.first.sourceDx.toStringAsFixed(1)}:'
                '${shots.first.vx.toStringAsFixed(1)}:'
                '${shots.first.vy.toStringAsFixed(1)}');
          }
        }
      }
    }
    expect(profiles.length, 5);
  });

  test('boss flight does not jump between 50Hz frames', () {
    for (final wave in waves) {
      expect(BossEncounterRules.horizontalOffset(wave, 0, 390), 0);
      for (var frame = 0; frame < 250; frame++) {
        final time = frame / 50;
        final x = BossEncounterRules.horizontalOffset(wave, time, 390);
        final next = BossEncounterRules.horizontalOffset(
            wave, time + .02, 390);
        expect((next - x).abs(), lessThan(6));
        expect(x.abs(), lessThan(390 * .28));
      }
    }
  });

  test('boss windup locks flight and does not overlap cinematic callouts', () {
    expect(BossEncounterRules.flightDelta(.016, .4), 0);
    expect(BossEncounterRules.flightDelta(.016, 0), .016);
    expect(BossEncounterRules.mayStartCharge(
        introRemaining: .1, phasePulse: 0, bossY: 150), isFalse);
    expect(BossEncounterRules.mayStartCharge(
        introRemaining: 0, phasePulse: .26, bossY: 150), isFalse);
    expect(BossEncounterRules.mayStartCharge(
        introRemaining: 0, phasePulse: 0, bossY: -1), isFalse);
    expect(BossEncounterRules.mayStartCharge(
        introRemaining: 0, phasePulse: .25, bossY: 150), isTrue);
  });

  test('shield fracture is triggered exactly at depletion', () {
    expect(BossEncounterRules.shieldJustBroke(3, 1), isFalse);
    expect(BossEncounterRules.shieldJustBroke(1, 0), isTrue);
    expect(BossEncounterRules.shieldJustBroke(0, 0), isFalse);
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (final wave in waves) {
      for (final progress in <double>[-1, 0, .5, 1, 2]) {
        BossEncounterFx.drawShieldFracture(canvas, const Offset(180, 150),
            wave: wave, progress: progress);
      }
    }
    recorder.endRecording().dispose();
  });

  test('five elemental seals are geometrically distinct and bounded', () {
    final signatures = <String>{};
    for (final wave in waves) {
      final path = BossEncounterFx.elementalSigil(wave, const Offset(100, 100), 20);
      final bounds = path.getBounds();
      expect(bounds.left, greaterThanOrEqualTo(70));
      expect(bounds.right, lessThanOrEqualTo(130));
      expect(bounds.top, greaterThanOrEqualTo(70));
      expect(bounds.bottom, lessThanOrEqualTo(130));
      signatures.add(path.computeMetrics().map((m) =>
          m.length.toStringAsFixed(2)).join(','));
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      for (final progress in <double>[0, .1, .5, 1]) {
        BossEncounterFx.drawDamageReaction(canvas, const Offset(100, 100),
            wave: wave, pulse: progress * .28);
        BossEncounterFx.drawVictory(canvas, const Offset(100, 100),
            wave: wave, progress: progress);
      }
      recorder.endRecording().dispose();
    }
    expect(signatures.length, 5);
  });

  test('defeated art fades monotonically and disappears before victory ends', () {
    expect(BossEncounterFx.defeatSpriteOpacity(0), 1);
    expect(BossEncounterFx.defeatSpriteOpacity(.1), lessThan(1));
    expect(BossEncounterFx.defeatSpriteOpacity(.27), 0);
    expect(BossEncounterFx.defeatSpriteOpacity(1), 0);
    for (var i = 0; i < 100; i++) {
      expect(BossEncounterFx.defeatSpriteOpacity((i + 1) / 100),
          lessThanOrEqualTo(BossEncounterFx.defeatSpriteOpacity(i / 100)));
    }
  });

  test('boss aura, health/shield HUD and warnings paint without layers', () {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    for (var index = 0; index < waves.length; index++) {
      final wave = waves[index];
      final center = Offset(195, 160 + index * 110.0);
      final shots = BossEncounterRules.volley(
        wave: wave,
        phase: BossCombatPhase.awakened,
        originX: center.dx,
        originY: center.dy + 34,
        targetX: 170,
        targetY: 700,
        volleyIndex: 1,
      );
      BossEncounterFx.drawAura(canvas, center,
          wave: wave, seconds: index * .3,
          phase: BossCombatPhase.awakened, shieldFraction: .5,
          hitPulse: .2, phasePulse: .3);
      BossEncounterFx.drawCharge(
          canvas, center, shots, .73, wave, index * .2);
      BossEncounterFx.drawStatus(canvas,
          battlefieldWidth: 390,
          bossName: BossEncounterRules.nameForWave(wave),
          wave: wave,
          phase: BossCombatPhase.awakened,
          health: 35,
          maxHealth: 60,
          shield: 3,
          maxShield: 10);
    }
    recorder.endRecording().dispose();
  });
}
