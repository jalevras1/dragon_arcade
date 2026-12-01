import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/game/special_ability_fx.dart';
import 'package:dragon_lunaryvell/game/special_ability_rules.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('each locked dragon has an original bundled elemental cue', () async {
    expect(SpecialAbilityFx.ids.toSet(), SpecialAbilityRules.byDragon.keys.toSet());
    final hashes = <int>{};
    for (final id in SpecialAbilityFx.ids) {
      final bytes = await rootBundle.load('assets/audio/run47/${SpecialAbilityFx.cueFor(id)}.ogg');
      expect(bytes.lengthInBytes, inInclusiveRange(1000, 20000));
      expect(bytes.getUint32(0), 0x4f676753);
      hashes.add(Object.hashAll(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes)));
    }
    expect(hashes.length, 6);
  });

  test('casting effects draw at bounded animation progress', () {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final id in SpecialAbilityFx.ids) {
      for (final progress in <double>[-1, 0, .25, .75, 1, 2]) {
        SpecialAbilityFx.drawCast(canvas, const Offset(80, 80), id, progress);
      }
    }
    recorder.endRecording().dispose();
  });
}
