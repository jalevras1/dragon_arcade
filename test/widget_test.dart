import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/main.dart';

Future<void> dismissStartupOpening(WidgetTester tester) async {
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('opening_skip_button')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menu appears before starting the game', (tester) async {
    await tester.pumpWidget(const DragonLunaryvellApp());
    await dismissStartupOpening(tester);
    expect(find.text('DRAGON'), findsOneWidget);
    expect(find.text('LUNARYVELL'), findsOneWidget);
    expect(find.text('BEGIN FLIGHT'), findsOneWidget);
    expect(find.text('CAMPAIGN  ·  STORY MODE'), findsOneWidget);
    expect(find.text('HOW TO PLAY'), findsOneWidget);
  });

  testWidgets('campaign shows illustrated prologue and can return to menu',
      (tester) async {
    await tester.pumpWidget(const DragonLunaryvellApp());
    await dismissStartupOpening(tester);
    await tester.tap(find.text('CAMPAIGN  ·  STORY MODE'));
    await tester.pumpAndSettle();
    expect(find.text('THE FALLING CITADELS'), findsOneWidget);
    expect(find.text('PROLOGUE · THE FALLING CITADELS'), findsOneWidget);
    expect(find.text('0/5 ANCHORS'), findsOneWidget);
    expect(find.text('MISSION 1/25 · THE LAST EVACUATION'), findsOneWidget);
    expect(find.text('SKIP SCENE'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    await tester.tap(find.byTooltip('Leave story'));
    await tester.pumpAndSettle();
    expect(find.text('BEGIN FLIGHT'), findsOneWidget);
  });

  testWidgets('all six dragons are available before play', (tester) async {
    await tester.pumpWidget(const DragonLunaryvellApp());
    await dismissStartupOpening(tester);
    await tester.tap(find.text('DRAGON: ASTRALIS'));
    await tester.pumpAndSettle();
    for (final name in [
      'ASTRALIS', 'TEMPESTRYX', 'IGNIVAR',
      'NYXARIEL', 'SOLARION', 'AQUARYTH',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    await tester.tap(find.text('NYXARIEL'));
    await tester.pumpAndSettle();
    expect(find.text('DRAGON: NYXARIEL'), findsOneWidget);
  });

  testWidgets('developer quick tests are isolated to test builds',
      (tester) async {
    await tester.pumpWidget(const DragonLunaryvellApp());
    await dismissStartupOpening(tester);
    if (const bool.fromEnvironment('DL_DEV_TOOLS', defaultValue: false)) {
      await tester.ensureVisible(find.text('DEV · QUICK TESTS'));
      await tester.tap(find.text('DEV · QUICK TESTS'));
      await tester.pumpAndSettle();
      expect(find.text('PREVIEW OPENING'), findsOneWidget);
      expect(find.text('ENTER FLIGHT TEST HUB'), findsOneWidget);
      await tester.tap(find.text('PREVIEW OPENING'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byKey(const ValueKey('opening_skip_button')),
          findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('opening_skip_button')));
      await tester.pumpAndSettle();
      expect(find.text('BEGIN FLIGHT'), findsOneWidget);
    } else {
      expect(find.text('DEV · QUICK TESTS'), findsNothing);
    }
  });
}
