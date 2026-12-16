// "← Geri" etiketi DOKUNMA kutusunun içinde olmalı (14 Aralık 2026, 1.1.9 cihaz
// bildirimi: "Android'de geri üstüne tıklayınca çalışmıyor, sadece logo
// üstüne tıklayınca çalışıyor"). Flutter'da bir kutunun DIŞINA taşan çocuk
// dokunuş ALMAZ; etiket logo kutusunun altına taşıyordu.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/ui/setup/setup_mode_cards.dart';

void main() {
  const h = 40.0;

  Future<int> pump(WidgetTester tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SetupLogo(height: h, onBack: () => taps++),
        ),
      ),
    ));
    return taps;
  }

  testWidgets('"← Geri" yazısına dokunmak geri götürür', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SetupLogo(height: h, onBack: () => taps++),
        ),
      ),
    ));
    await tester.tap(find.text('← Geri'));
    expect(taps, 1);
  });

  testWidgets('etiket dokunma kutusunun İÇİNDE (taşmıyor)', (tester) async {
    await pump(tester);
    final box = tester.getRect(find.byKey(const ValueKey('setup-geri')));
    final label = tester.getRect(find.text('← Geri'));
    expect(box.contains(label.topLeft), isTrue);
    expect(box.contains(label.bottomRight - const Offset(0.01, 0.01)), isTrue);
  });

  testWidgets('logo birimi tam kSetupBackExtra kadar uzar (düzen dengesi)',
      (tester) async {
    await pump(tester);
    final box = tester.getRect(find.byKey(const ValueKey('setup-geri')));
    expect(box.height, closeTo(h + kSetupBackExtra, 0.01));
  });

  testWidgets('ana sayfada (onBack yok) düz logo, uzama yok', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SetupLogo(height: h),
        ),
      ),
    ));
    expect(find.text('← Geri'), findsNothing);
  });
}
