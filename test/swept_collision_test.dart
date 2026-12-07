import 'package:dragon_lunaryvell/game/swept_collision.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fast shot crosses a target even when both endpoints miss', () {
    expect(SweptCollision.firstContact(0, 30, 0, -30, 8),
        closeTo(22 / 60, 1e-9));
  });

  test('relative movement detects a dragon crossing an enemy shot', () {
    expect(SweptCollision.firstContact(-40, 0, 40, 0, 17),
        closeTo(23 / 80, 1e-9));
  });

  test('near misses and segments pointing away remain misses', () {
    expect(SweptCollision.firstContact(-20, 9, 20, 9, 8), isNull);
    expect(SweptCollision.firstContact(10, 0, 30, 0, 8), isNull);
    expect(SweptCollision.firstContact(-30, 0, -10, 0, 8), isNull);
  });

  test('stationary overlap, stationary miss and tangency', () {
    expect(SweptCollision.firstContact(2, 0, 2, 0, 8), 0.0);
    expect(SweptCollision.firstContact(10, 0, 10, 0, 8), isNull);
    expect(SweptCollision.firstContact(-20, 8, 20, 8, 8), .5);
  });

  test('contact order follows travel, not enemy spawn order', () {
    final far = SweptCollision.firstContact(0, 70, 0, -30, 8)!;
    final near = SweptCollision.firstContact(0, 30, 0, -70, 8)!;
    expect(near, lessThan(far));
  });

  test('subdividing a segment preserves the first impact location', () {
    final whole = SweptCollision.firstContact(-40, 0, 40, 0, 8)!;
    final half = SweptCollision.firstContact(-40, 0, 0, 0, 8)!;
    expect(whole, closeTo(half / 2, 1e-9));
  });
}
