import 'dart:math' as math;

/// Small deterministic scoring ledger; time advances only during live play.
class CombatScore {
  static const comboWindow = 3.5;
  static const maxMultiplier = 4;
  static const noticeSeconds = 2.2;

  int _total = 0;
  int _streak = 0;
  int _bestStreak = 0;
  double _remaining = 0;
  bool _hullDamaged = false;
  int _bonus = 0;
  double _noticeRemaining = 0;

  int get total => _total;
  int get streak => _streak;
  int get bestStreak => _bestStreak;
  int get multiplier => _streak == 0 ? 1 :
      math.min(maxMultiplier, 1 + (_streak - 1) ~/ 3);
  int get visibleBonus => _noticeRemaining > 0 ? _bonus : 0;

  void tick(double seconds) {
    if (seconds <= 0) return;
    _remaining = math.max(0.0, _remaining - seconds);
    _noticeRemaining = math.max(0.0, _noticeRemaining - seconds);
    if (_remaining == 0) _streak = 0;
  }

  int awardEnemy(int base) {
    if (base <= 0) return 0;
    _streak++;
    _bestStreak = math.max(_streak, _bestStreak);
    _remaining = comboWindow;
    final points = base * multiplier;
    _total += points;
    return points;
  }

  // Guardians have a fixed reward, independent of the enemy combo.
  void awardBoss(int base) {
    if (base > 0) _total += base;
  }

  void recordHullDamage() {
    _hullDamaged = true;
    _streak = 0;
    _remaining = 0;
  }

  int finishWave(int wave, {required bool allEnemiesDefeated}) {
    final perfect = wave > 0 && allEnemiesDefeated && !_hullDamaged;
    final bonus = perfect ? 250 + math.min(wave, 25) * 50 : 0;
    _total += bonus;
    if (bonus > 0) {
      _bonus = bonus;
      _noticeRemaining = noticeSeconds;
    }
    _streak = 0;
    _remaining = 0;
    _hullDamaged = false;
    return bonus;
  }

  void reset() {
    _total = 0;
    _streak = 0;
    _bestStreak = 0;
    _remaining = 0;
    _hullDamaged = false;
    _bonus = 0;
    _noticeRemaining = 0;
  }
}
