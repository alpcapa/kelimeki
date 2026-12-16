// Alt ekran başlığı tek satırda kalır (14 Aralık 2026, 1.1.9 cihaz bildirimi:
// "iPad ve iPhone'da başlık 2-3 satıra çıkmış"). Kök neden: `Row` içindeki
// `Flexible` metin iki `Expanded` çizgiyle EŞİT pay (1/3) alıyordu. Test fontu
// (Ahem) gerçek Space Grotesk'ten GENİŞ — 320 px burada yanlış alarm verir.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/ui/setup/setup_mode_cards.dart';
import 'package:kelimeki/src/ui/tokens.dart';

void main() {
  Future<Size> titleSize(WidgetTester tester, double width, String label) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: SetupSubScreenTitle(label: label),
          ),
        ),
      ),
    ));
    return tester.getSize(find.text(label));
  }

  for (final w in [390.0, 820.0]) {
    for (final label in [kModeCardLocalTitle, kModeCardLiveTitle]) {
      testWidgets('"$label" $w px genişlikte TEK satır', (tester) async {
        final size = await titleSize(tester, w, label);
        // 14 px × 1.25 = 17,5 px/satır; iki satır ≥ 35.
        expect(size.height, lessThan(25));
      });
    }
  }

  testWidgets('aşırı dar satırda taşmadan kırılır (çizgilere yer kalır)',
      (tester) async {
    final size = await titleSize(tester, 160, kModeCardLocalTitle);
    expect(size.width, lessThanOrEqualTo(160 - 2 * (24 + 12)));
    expect(tester.takeException(), isNull);
  });

  // Ana sayfa başlıkları: kalın + Kelimeki mavisi (14 Aralık 2026, web `Divider`).
  for (final label in [kDividerPlay, kDividerMini]) {
    testWidgets('ayırıcı "$label" kalın + Kelimeki mavisi', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: SetupDivider(label: label)),
      ));
      final style = tester.widget<Text>(find.text(label)).style!;
      expect(style.fontWeight, FontWeight.bold);
      expect(style.color, kAccent);
    });
  }
}
