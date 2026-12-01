import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/ui/campaign_progress_ribbon.dart';

void main() {
  test('anchors only advance after chapter bosses; final victory secures all five', () {
    for (var wave = 1; wave <= 25; wave++) {
      final state = CampaignProgress(wave);
      expect(state.act, (wave - 1) ~/ 5 + 1);
      expect(state.secured, (wave - 1) ~/ 5);
      expect(state.objective, isNotEmpty);
    }
    expect(const CampaignProgress(25).secured, 4);
    expect(const CampaignProgress(25, completed: true).secured, 5);
  });

  testWidgets('compact ribbon shows secured, active and pending states', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Align(
      alignment: Alignment.topCenter, child: SizedBox(width: 280,
        child: CampaignProgressRibbon(progress: CampaignProgress(16)))))));
    expect(find.text('3/5 ANCHORS'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    expect(find.byIcon(Icons.diamond), findsOneWidget);
    expect(find.byIcon(Icons.diamond_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Align(
      alignment: Alignment.topCenter, child: SizedBox(width: 280,
        child: CampaignProgressRibbon(progress: CampaignProgress(25, completed: true)))))));
    expect(find.byIcon(Icons.check_circle), findsNWidgets(5));
    expect(find.text('ALL CITADELS SECURED'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
