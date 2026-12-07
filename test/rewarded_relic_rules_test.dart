import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/game/rewarded_relic_rules.dart';

void main() {
  test('no rewards before three minutes or wave three', () {
    final r = RewardedRelicRules();
    expect(r.claim(3), false);
    r.tick(179);
    expect(r.claim(3), false);
    r.tick(1);
    expect(r.claim(2), false);
    expect(r.claim(3), true);
  });
  test('cooldown and three reward limit cannot be bypassed', () {
    final r = RewardedRelicRules();
    for (var i = 0; i < 3; i++) {
      r.tick(180);
      expect(r.claim(4), true);
      expect(r.claim(4), false);
    }
    r.tick(999);
    expect(r.claim(4), false);
    r.reset();
    expect(r.claim(4), false);
  });
}
