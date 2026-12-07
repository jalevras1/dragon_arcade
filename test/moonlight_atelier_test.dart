import 'package:flutter_test/flutter_test.dart';
import 'package:dragon_lunaryvell/ui/moonlight_atelier.dart';

void main() {
  test('cosmetic catalog uses unique permanent product identifiers', () {
    expect(AtelierItem.catalog.length, 4);
    expect(AtelierItem.catalog.map((item) => item.id).toSet().length, 4);
    for (final item in AtelierItem.catalog) {
      expect(item.suggestedPrice, startsWith(r'$'));
      expect(item.description, isNotEmpty);
    }
  });
}
