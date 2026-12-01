import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/game/combat_score.dart';

void main() {
  test('combo rises every three kills and caps at four times', () {
    final score = CombatScore();
    final points = List.generate(12, (_) => score.awardEnemy(100));
    expect(points, [100, 100, 100, 200, 200, 200, 300, 300, 300,
      400, 400, 400]);
    expect(score.total, 3000);
    expect(score.bestStreak, 12);
    expect(score.awardEnemy(100), 400);
  });

  test('timeout clears the live streak but not the record', () {
    final score = CombatScore();
    for (var i = 0; i < 4; i++) {
      score.awardEnemy(100);
      score.tick(1);
    }
    expect(score.multiplier, 2);
    score.tick(2.5);
    expect(score.streak, 0);
    expect(score.bestStreak, 4);
    expect(score.awardEnemy(100), 100);
  });

  test('hull damage breaks the combo and disqualifies a perfect wave', () {
    final score = CombatScore();
    score.awardEnemy(100);
    score.recordHullDamage();
    expect(score.streak, 0);
    expect(score.finishWave(1, allEnemiesDefeated: true), 0);
    expect(score.finishWave(2, allEnemiesDefeated: true), 350);
  });

  test('escaped enemies or developer skips disqualify the wave', () {
    final score = CombatScore();
    expect(score.finishWave(5, allEnemiesDefeated: false), 0);
    expect(score.finishWave(5, allEnemiesDefeated: true), 500);
    expect(score.visibleBonus, 500);
    score.tick(CombatScore.noticeSeconds);
    expect(score.visibleBonus, 0);
  });

  test('boss reward stays fixed and late arcade bonuses are capped', () {
    final score = CombatScore();
    for (var i = 0; i < 10; i++) {
      score.awardEnemy(100);
    }
    final before = score.total;
    score.awardBoss(2500);
    expect(score.total - before, 2500);
    expect(score.finishWave(100, allEnemiesDefeated: true), 1500);
    expect(score.multiplier, 1);
  });

  test('restart clears score, combo history, damage and notice', () {
    final score = CombatScore();
    score.awardEnemy(100);
    score.finishWave(1, allEnemiesDefeated: true);
    score.recordHullDamage();
    score.reset();
    expect(score.total, 0);
    expect(score.bestStreak, 0);
    expect(score.visibleBonus, 0);
    expect(score.finishWave(1, allEnemiesDefeated: true), 300);
  });
}
