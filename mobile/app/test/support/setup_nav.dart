// Setup ana sayfası (12 Aralık 2026, ROADMAP #55): eski "YAPAY ZEKA"/"ARKADAŞ"
// sekmeleri artık dört kartlı ana sayfadaki iki kart — kart kendi ekranını
// açar, alt ekrandan logo + "← Geri" ile dönülür. Setup'ı süren testlerin
// ortak yardımcıları (web ikizi: `tests/setupNav.ts`).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> acYapayZeka(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('mod-karti-yapay-zeka')));
  await tester.pumpAndSettle();
}

Future<void> acArkadas(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('mod-karti-arkadas')));
  await tester.pumpAndSettle();
}

/// Alt ekrandan ana sayfaya: logo + "← Geri".
Future<void> anaSayfayaDon(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('setup-geri')));
  await tester.pumpAndSettle();
}
