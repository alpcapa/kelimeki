// Kelime Avı ekranı — web `tests/smoke.spec.ts` Kelime Avı akışlarının port
// karşılığı (ROADMAP #54, 12 Aralık 2026): tanıtım, doğru tahmin → Tebrikler +
// seri/rekor, sözlükte olmayan/kısa tahmin, pas, süre bitimi, 6 yanlış,
// seri varken ÇIK uyarısı. Cevap sabit (rng 0 → havuzun ilk kelimesi).
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/data/kelime_avi_api.dart';
import 'package:kelimeki/src/storage/kelime_avi_store.dart';
import 'package:kelimeki/src/ui/kelime_avi/kelime_avi_screen.dart';
import 'package:kelimeki/src/ui/theme.dart';
import 'package:kelimeki/src/util/kelime_avi.dart';
import 'package:kelimeki_core/kelimeki_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_fonts.dart';
import 'support/test_view.dart';

/// `nextDouble()` hep 0 → `kelimeAviPickAnswer` havuzun İLK uygun kelimesini seçer.
class _ZeroRng implements Random {
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}

// Havuz sırası = cevap sırası: kalem, sonra (kalem "yakıldığından") kitap …
const _sozluk = ['kalem', 'kitap', 'masal', 'araba', 'çiçek', 'ev', 'okul'];

/// Ölçüm olaylarını toplayan sahte uç (ROADMAP #56).
class _FakeGateway implements KelimeAviGateway {
  final events = <Map<String, Object?>>[];
  @override
  Future<void> logEvent({
    required String? anonId,
    required String result,
    required int guesses,
    required int seconds,
    required int streakBefore,
  }) async {
    events.add({
      'anon': anonId,
      'result': result,
      'guesses': guesses,
      'seconds': seconds,
      'before': streakBefore,
    });
  }

  // Rekor senkronu (ROADMAP #58): bu ekran testleri ölçümü sınıyor; senkron
  // `rekor_hesap_test.dart`ta.
  @override
  Future<KelimeAviBest?> fetchRecord() async => null;
  @override
  Future<KelimeAviBest?> reportRecord(KelimeAviBest best) async => null;
}

Future<({bool Function() exited, KelimeAviStore store})> pumpScreen(
    WidgetTester tester,
    {bool introHidden = false,
    int bestStreak = 0,
    KelimeAviGateway? gateway}) async {
  await setPhoneViewSize(tester, const Size(390, 844));
  SharedPreferences.setMockInitialValues({
    if (introHidden || bestStreak > 0)
      kKelimeAviStoreKey:
          '{"best":{"streak":$bestStreak,"avgGuesses":3,"seconds":60},'
              '"recent":[],"introHidden":$introHidden}',
  });
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final store = KelimeAviStore(prefs);
  var exited = false;
  await tester.pumpWidget(MaterialApp(
    theme: kelimekiTheme(),
    home: KelimeAviScreen(
      words: Future.value(SetWordSource(_sozluk)),
      store: store,
      rng: _ZeroRng(),
      gateway: gateway,
      anonId: gateway == null ? null : () async => 'anon-1',
      onExit: () => exited = true,
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump();
  }
  return (exited: () => exited, store: store);
}

Future<void> basla(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('kelime-avi-basla')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> yaz(WidgetTester tester, String kelime) async {
  for (final h in kelime.split('')) {
    await tester.tap(find.byKey(ValueKey('kelime-avi-tus-$h')));
    await tester.pump();
  }
}

Future<void> gonder(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('kelime-avi-gonder')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Finder seri() => find.byKey(const ValueKey('kelime-avi-seri'));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('tanıtım: maddeler + süre BAŞLA\'ya kadar durur + Vazgeç çıkar',
      (tester) async {
    final h = await pumpScreen(tester);
    expect(find.text('Bir daha gösterme'), findsOneWidget);
    expect(find.textContaining('5 dakikada ve 6 hamlede kelimeyi bul!'),
        findsOneWidget);
    expect(find.textContaining('Bulursan seri uzar'), findsOneWidget);
    expect(find.text('5:00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('5:00'), findsOneWidget, reason: 'tanıtımda süre akmaz');
    await tester.tap(find.text('VAZGEÇ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(h.exited(), isTrue);
  });

  testWidgets(
      '"Bir daha gösterme" → sonraki açılışta kısa kutu (madde yok), '
      'oyun kendiliğinden BAŞLAMAZ', (tester) async {
    final h = await pumpScreen(tester);
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await basla(tester);
    expect(h.store.load().introHidden, isTrue);
  });

  testWidgets('kısa kutu: introHidden → madde listesi ve onay kutusu YOK',
      (tester) async {
    await pumpScreen(tester, introHidden: true);
    expect(find.textContaining('5 dakikada ve 6 hamlede'), findsOneWidget);
    expect(find.text('Bir daha gösterme'), findsNothing);
    expect(find.textContaining('Bulursan seri uzar'), findsNothing);
    expect(find.text('5:00'), findsOneWidget, reason: 'oyun başlamadı');
  });

  testWidgets(
      'doğru tahmin → Tebrikler, seri 1, rekor yazılır, SONRAKİ yeni kelime',
      (tester) async {
    final h = await pumpScreen(tester, introHidden: true);
    await basla(tester);
    await yaz(tester, 'KALEM');
    await gonder(tester);
    expect(find.text('Tebrikler! 1. hamlede buldun 🎯'), findsOneWidget);
    expect(tester.widget<Text>(seri()).data, '1');
    expect(h.store.load().best.streak, 1);
    expect(find.byKey(const ValueKey('kelime-avi-anlam')), findsOneWidget);
    expect(find.text('Bu kelimenin anlamı bulunamadı.'), findsOneWidget,
        reason: 'anlam deposu verilmedi');
    // Klavye sonuçta pasif.
    await tester.tap(find.byKey(const ValueKey('kelime-avi-tus-A')),
        warnIfMissed: false);
    // SONRAKİ: yeni kelime, tahta temiz, seri korunur.
    await tester.tap(find.byKey(const ValueKey('kelime-avi-sonraki')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Tebrikler! 1. hamlede buldun 🎯'), findsNothing);
    expect(find.textContaining('1. hamle · 5 harf gir'), findsOneWidget);
    expect(tester.widget<Text>(seri()).data, '1');
    expect(h.store.load().recent.length, 2,
        reason: 'görülen cevaplar cihaza yazılır (tekrar olmasın)');
  });

  testWidgets(
      'klavye: alt sıra harfi orta sırayla aynı genişlikte, Sil = Gönder',
      (tester) async {
    await pumpScreen(tester, introHidden: true);
    await basla(tester);
    double w(String k) => tester.getSize(find.byKey(ValueKey(k))).width;
    expect(w('kelime-avi-tus-Z'), closeTo(w('kelime-avi-tus-A'), 0.5));
    expect(w('kelime-avi-sil'), closeTo(w('kelime-avi-gonder'), 0.5));
    Rect r(String k) => tester.getRect(find.byKey(ValueKey(k)));
    expect(r('kelime-avi-sil').left, closeTo(r('kelime-avi-tus-A').left, 0.5));
    expect(r('kelime-avi-gonder').right,
        closeTo(r('kelime-avi-tus-İ').right, 0.5));
  });

  testWidgets('geçersiz tahmin: kısa / sözlükte yok uyarı verir, hak yakmaz',
      (tester) async {
    await pumpScreen(tester, introHidden: true);
    await basla(tester);
    await yaz(tester, 'KAL');
    await gonder(tester);
    expect(find.text('Kelime 5 harfli olmalı'), findsOneWidget);
    await yaz(tester, 'EM');
    await tester.pump(const Duration(seconds: 2));
    // KALEM geçerli ama biz bozalım: sil + ZZ
    await tester.tap(find.byKey(const ValueKey('kelime-avi-sil')));
    await tester.tap(find.byKey(const ValueKey('kelime-avi-sil')));
    await tester.pump();
    await yaz(tester, 'ZZ');
    await gonder(tester);
    expect(find.text('Sözlükte yok'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('1. hamle · 5 harf gir'), findsOneWidget,
        reason: 'geçersiz tahmin hak yakmaz');
  });

  testWidgets('6 yanlış tahmin → "Bulamadın", seri sıfırlanır, rekor korunur',
      (tester) async {
    final h = await pumpScreen(tester, introHidden: true, bestStreak: 3);
    await basla(tester);
    for (var i = 0; i < 6; i++) {
      await yaz(tester, 'KİTAP');
      await gonder(tester);
    }
    expect(find.text('Bulamadın — serin sıfırlandı'), findsOneWidget);
    expect(tester.widget<Text>(seri()).data, '0');
    expect(h.store.load().best.streak, 3);
    expect(find.text('KALEM'), findsWidgets, reason: 'cevap gösterilir');
  });

  testWidgets('süre biter → Bulamadın', (tester) async {
    await pumpScreen(tester, introHidden: true);
    await basla(tester);
    await tester.pump(const Duration(seconds: 200));
    expect(find.text('1:40'), findsOneWidget);
    await tester.pump(const Duration(seconds: 105));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Bulamadın — serin sıfırlandı'), findsOneWidget);
  });

  testWidgets('pas: onay penceresi, kelime değişir, hak düşer, seri bozulmaz',
      (tester) async {
    await pumpScreen(tester, introHidden: true);
    await basla(tester);
    expect(find.text('PAS (2)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('kelime-avi-pas')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Pas geçilsin mi?'), findsOneWidget);
    // Pencere açıkken süre AKMAZ.
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('5:00'), findsOneWidget);
    await tester.tap(find.text('PAS').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('PAS (1)'), findsOneWidget);
    expect(find.text('5:00'), findsOneWidget,
        reason: 'yeni kelimede süre sıfırlanır');
    // Vazgeç hakkı yakmaz.
    await tester.tap(find.byKey(const ValueKey('kelime-avi-pas')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('VAZGEÇ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('PAS (1)'), findsOneWidget);
  });

  testWidgets('seri varken ÇIK uyarır; seri yokken uyarısız çıkar',
      (tester) async {
    final h = await pumpScreen(tester, introHidden: true);
    await basla(tester);
    // Seri yok → uyarısız.
    // (önce bir kelime bul, seri 1 olsun, SONRAKİ ile yeni kelime)
    await yaz(tester, 'KALEM');
    await gonder(tester);
    await tester.tap(find.byKey(const ValueKey('kelime-avi-sonraki')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(const ValueKey('kelime-avi-cik')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Çıkmak istiyor musun?'), findsOneWidget);
    expect(find.textContaining('Rekorun (1) korunur.'), findsOneWidget);
    await tester.tap(find.text('DEVAM'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(h.exited(), isFalse);
    await tester.tap(find.byKey(const ValueKey('kelime-avi-cik')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('ÇIK').last);
    await tester.pump();
    expect(h.exited(), isTrue);
  });

  testWidgets('seri yokken ÇIK doğrudan çıkar', (tester) async {
    final h = await pumpScreen(tester, introHidden: true);
    await basla(tester);
    await tester.tap(find.byKey(const ValueKey('kelime-avi-cik')));
    await tester.pump();
    expect(find.text('Çıkmak istiyor musun?'), findsNothing);
    expect(h.exited(), isTrue);
  });

  // ── Sonuç ölçümü (ROADMAP #56): her tur için TEK olay ─────────────────────
  Future<void> bosalt(WidgetTester tester) => tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));

  testWidgets('ölçüm: bulunca found (hamle sayısı + önceki seri), tek olay',
      (tester) async {
    final g = _FakeGateway();
    await pumpScreen(tester, introHidden: true, gateway: g);
    await basla(tester);
    await yaz(tester, 'KİTAP');
    await gonder(tester);
    await yaz(tester, 'KALEM');
    await gonder(tester);
    await bosalt(tester);
    expect(g.events.length, 1);
    expect(g.events.single['result'], 'found');
    expect(g.events.single['guesses'], 2);
    expect(g.events.single['before'], 0);
    expect(g.events.single['anon'], 'anon-1');
  });

  testWidgets('ölçüm: 6 yanlış → missed; süre bitince missed 300 sn',
      (tester) async {
    final g = _FakeGateway();
    await pumpScreen(tester, introHidden: true, gateway: g);
    await basla(tester);
    for (var i = 0; i < 6; i++) {
      await yaz(tester, 'KİTAP');
      await gonder(tester);
    }
    await bosalt(tester);
    expect(g.events.map((e) => e['result']), ['missed']);
    expect(g.events.single['guesses'], 6);
  });

  testWidgets('ölçüm: süre bitince missed, 300 sn', (tester) async {
    final g2 = _FakeGateway();
    await pumpScreen(tester, introHidden: true, gateway: g2);
    await basla(tester);
    await tester.pump(const Duration(seconds: 305));
    await tester.pump(const Duration(milliseconds: 300));
    await bosalt(tester);
    expect(g2.events.map((e) => e['result']), ['missed']);
    expect(g2.events.single['seconds'], 300);
  });

  testWidgets(
      'ölçüm: pas → pass (seri bozulmaz, kelime değişir, sonra found ayrı olay)',
      (tester) async {
    final g = _FakeGateway();
    await pumpScreen(tester, introHidden: true, gateway: g);
    await basla(tester);
    await tester.tap(find.byKey(const ValueKey('kelime-avi-pas')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('PAS').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await bosalt(tester);
    expect(g.events.map((e) => e['result']), ['pass']);
    await yaz(tester, 'KİTAP');
    await gonder(tester);
    await bosalt(tester);
    expect(g.events.map((e) => e['result']), ['pass', 'found']);
  });

  testWidgets(
      'ölçüm: ÇIK → left (serisizken onaysız, seri varken onayla); intro çıkışı ölçülmez',
      (tester) async {
    final g = _FakeGateway();
    await pumpScreen(tester, introHidden: true, gateway: g);
    await basla(tester);
    await tester.tap(find.byKey(const ValueKey('kelime-avi-cik')));
    await tester.pump();
    await bosalt(tester);
    expect(g.events.map((e) => e['result']), ['left']);
  });

  testWidgets('ölçüm: tanıtımdan VAZGEÇ → olay YOK', (tester) async {
    final g2 = _FakeGateway();
    await pumpScreen(tester, gateway: g2);
    // Tanıtımdan VAZGEÇ: tur başlamadı → olay yok.
    await tester.tap(find.text('VAZGEÇ'));
    await tester.pump();
    await bosalt(tester);
    expect(g2.events, isEmpty);
  });

  testWidgets('dar ekran (320 pt) + büyük yazı: taşma YOK, 29 tuş görünür',
      (tester) async {
    await setPhoneViewSize(tester, const Size(320, 640));
    SharedPreferences.setMockInitialValues({
      kKelimeAviStoreKey:
          '{"best":{"streak":0,"avgGuesses":0,"seconds":0},"recent":[],"introHidden":true}',
    });
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    await tester.pumpWidget(MaterialApp(
      theme: kelimekiTheme(),
      builder: (c, child) => MediaQuery(
        data:
            MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: KelimeAviScreen(
        words: Future.value(SetWordSource(_sozluk)),
        store: KelimeAviStore(prefs),
        rng: _ZeroRng(),
        onExit: () {},
      ),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
    }
    await basla(tester);
    expect(tester.takeException(), isNull);
    for (final row in kKelimeAviKeyRows) {
      for (final l in row) {
        expect(find.byKey(ValueKey('kelime-avi-tus-$l')), findsOneWidget);
      }
    }
  });

  testWidgets('YATAY (iPad 1024x768): tahta küçülür, klavye ekranda kalır',
      (tester) async {
    await setPhoneViewSize(tester, const Size(1024, 768));
    SharedPreferences.setMockInitialValues({
      kKelimeAviStoreKey:
          '{"best":{"streak":0,"avgGuesses":0,"seconds":0},"recent":[],"introHidden":true}',
    });
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
    await tester.pumpWidget(MaterialApp(
      theme: kelimekiTheme(),
      home: KelimeAviScreen(
        words: Future.value(SetWordSource(_sozluk)),
        store: KelimeAviStore(prefs),
        rng: _ZeroRng(),
        onExit: () {},
      ),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
    }
    await basla(tester);
    final tahta =
        tester.getRect(find.byKey(const ValueKey('kelime-avi-tahta')));
    expect(tahta.width, lessThan(300), reason: 'yatayda yüksekliğe bağlanır');
    expect(tahta.width, greaterThanOrEqualTo(180));
    // Sonuç satırı + anlam kartı da açıkken klavye ilk karede kalmalı.
    await yaz(tester, 'KALEM');
    await gonder(tester);
    final alt =
        tester.getRect(find.byKey(const ValueKey('kelime-avi-klavye'))).bottom;
    expect(alt, lessThanOrEqualTo(768),
        reason: 'klavye ekran dışına taşmamalı');
  });
}
