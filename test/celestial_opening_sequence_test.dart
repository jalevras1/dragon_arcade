import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/ui/celestial_opening_sequence.dart';

void main() {
  testWidgets('skip dismisses the opening exactly once', (tester) async {
    var finished = 0;
    await tester.pumpWidget(MaterialApp(
      home: CelestialOpeningSequence(
        onFinished: () => finished++,
        backgroundAsset: 'missing_test_asset.png',
      ),
    ));
    await tester.pump();
    expect(find.text('DRAGON'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('opening_skip_button')));
    await tester.pump();
    expect(finished, 1);
    await tester.pump(const Duration(seconds: 4));
    expect(finished, 1);
  });

  testWidgets('opening completes without a tap', (tester) async {
    var finished = 0;
    await tester.pumpWidget(MaterialApp(
      home: CelestialOpeningSequence(
        onFinished: () => finished++,
        backgroundAsset: 'missing_test_asset.png',
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2600));
    expect(finished, 1);
  });

  testWidgets('reduced motion bypasses the animation', (tester) async {
    var finished = 0;
    await tester.pumpWidget(MaterialApp(
      home: CelestialOpeningSequence(
        onFinished: () => finished++,
        reduceMotion: true,
      ),
    ));
    await tester.pump();
    expect(finished, 1);
  });
}
