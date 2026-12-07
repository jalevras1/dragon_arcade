/// A reward is deliberately weaker than ordinary combat drops.
/// Limits are per playthrough, not a claim of persistent account limits.
class RewardedRelicRules {
  static const rewardSeconds = 5.0;
  static const cooldownSeconds = 180.0;
  static const maxPerFlight = 3;
  static const earliestWave = 3;
  double _elapsed = 0;
  double _lastClaim = -cooldownSeconds;
  int _claims = 0;
  void tick(double dt) { if (dt > 0) _elapsed += dt; }
  bool eligible(int wave) => wave >= earliestWave && _claims < maxPerFlight &&
      _elapsed >= cooldownSeconds && _elapsed - _lastClaim >= cooldownSeconds;
  bool claim(int wave) {
    if (!eligible(wave)) return false;
    _claims++;
    _lastClaim = _elapsed;
    return true;
  }
  void reset() { _elapsed = 0; _lastClaim = -cooldownSeconds; _claims = 0; }
}
