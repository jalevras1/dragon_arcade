import 'package:flutter/material.dart';
import '../game/run47_cinematic_story.dart';

/// Campaign state is derived from the actual wave, never from dialogue taps.
class CampaignProgress {
  const CampaignProgress(this.wave, {this.completed = false});
  final int wave;
  final bool completed;

  int get mission => wave.clamp(1, 25).toInt();
  int get act => (mission - 1) ~/ 5 + 1;
  int get secured => completed ? 5 : (mission - 1) ~/ 5;
  String get title => completed ? 'ALL CITADELS SECURED'
      : Run47Story.chapterNames[act - 1];
  String get objective => completed ? 'THE FIRST DAWN'
      : Run47Story.waveName(mission);
}

/// A compact ceremonial route through the five sky citadels; no additional
/// image downloads, and shape/icon state remains legible without color.
class CampaignProgressRibbon extends StatelessWidget {
  const CampaignProgressRibbon({super.key, required this.progress});
  final CampaignProgress progress;
  static const gold = Color(0xFFFFD77A);

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${progress.secured} of 5 anchors secured. ${progress.title}. ${progress.objective}',
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xD2071127),
        border: Border.all(color: const Color(0x88D7B568)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Expanded(child: Text(progress.title, maxLines: 1,
            overflow: TextOverflow.ellipsis, style: const TextStyle(
              color: gold, fontSize: 10, letterSpacing: 1.1,
              fontWeight: FontWeight.w800))),
          Text('${progress.secured}/5 ANCHORS', style: const TextStyle(
            color: Color(0xFFE9E1C9), fontSize: 10, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 5),
        Row(children: List.generate(5, (index) {
          final secured = index < progress.secured;
          final active = !progress.completed && index == progress.act - 1;
          final color = secured || active ? gold : const Color(0xFF8290AC);
          return Expanded(child: Row(children: [
            Expanded(child: Container(height: 1, color: color.withValues(alpha: .45))),
            Icon(secured ? Icons.check_circle : active ? Icons.diamond
                : Icons.diamond_outlined, size: 17, color: color),
            Expanded(child: Container(height: 1, color: color.withValues(alpha: .45))),
          ]));
        })),
        const SizedBox(height: 4),
        Text(progress.completed ? '25/25 · THE FIRST DAWN'
            : 'MISSION ${progress.mission}/25 · ${progress.objective}',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9, color: Color(0xFFCED8EB),
              letterSpacing: .4, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}
