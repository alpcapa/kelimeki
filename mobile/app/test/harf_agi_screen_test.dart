// Harf Ağı ekranı — web `tests/smoke.spec.ts` "Harf Ağı" akışının port
// karşılığı (ROADMAP #57, 15 Aralık 2026): tanıtım + boy seçici, sürükleyerek
// kelime bulma, tekrar/kısa/bilinmeyen mesajları, BİTİR onayı → sonuç + rekor,
// süre bitimi, kelime varken ÇIK uyarısı.
//
// Tahta sabit: rng hep 0 → `harfAgiDrawBoard` torbanın İLK 16 harfini alır
// (tileData sırası, jokersiz): AAAA / AAAA / AAAA / BBCC.
//   0  1  2  3
//   4  5  6  7
//   8  9 10 11
//  12 13 14 15
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/data/harf_agi_api.dart';
import 'package:kelimeki/src/storage/harf_agi_store.dart';
import 'package:kelimeki/src/ui/harf_agi/harf_agi_screen.dart';
import 'package:kelimeki/src/ui/theme.dart';
import 'package:kelimeki/src/ui/tokens.dart';
import 'package:kelimeki/src/util/harf_agi.dart';
import 'package:kelimeki_core/kelimeki_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_fonts.dart';
import 'support/test_view.dart';

class _ZeroRng implements Random {
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}

const _sozluk = ['aba', 'abaca', 'ab'];

const _aba = [8, 12, 9]; // A B A
const _abaca = [8, 12, 9, 14, 10]; // A B A C A
const _bab = [12, 9, 13]; // B A B — sözlükte yok
const _ab = [8, 12]; // kısa

/// Ölçüm olaylarını toplayan sahte uç (ROADMAP #57).
class _FakeGateway implements HarfAgiGateway {
  final events = <Map<String, Object?>>[];
  @override
  Future<void> logEvent({
    required String? anonId,
    required int size,
    required String result,
    required int words,
    required int score,
    required int longest,
    required int totalWords,
    required int seconds,
    required bool newRecord,
  }) async {
    events.add({
      'anon': anonId,
      'size': size,
      'result': result,
      'words': words,
      'score': score,
      'longest': longest,
      'total': totalWords,
      'seconds': seconds,
      'record': newRecord,
    });
  }

  // Rekor senkronu (ROADMAP #58): bu ekran testleri ölçümü sınıyor; senkron
  // `rekor_hesap_test.dart`ta.
  @override
  Future<Map<int, HarfAgiRecord>?> fetchRecords() async => null;
  @override
  Future<Map<int, HarfAgiRecord>?> reportRecords(
          Map<int, HarfAgiRecord> best) async =>
      null;
}

Future<({bool Function() exited, HarfAgiStore store})> pumpScreen(
    WidgetTester tester,
    {bool introHidden = false,
    String? stored,
    HarfAgiGateway? gateway,
    List<String> sozluk = _sozluk,
    double olcek = 1,
    Size size = const Size(390, 844)}) async {
  await setPhoneViewSize(tester, size);
  SharedPreferences.setMockInitialValues({
    if (stored != null)
      kHarfAgiStoreKey: stored
    else if (introHidden)
      kHarfAgiStoreKey: '{"introHidden":true}',
  });
  final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
  final store = HarfAgiStore(prefs);
  var exited = false;
  await tester.pumpWidget(MaterialApp(
    theme: kelimekiTheme(),
    builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(olcek)),
        child: child!),
    home: HarfAgiScreen(
      words: Future.value(SetWordSource(sozluk)),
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
  await tester.tap(find.byKey(const ValueKey('harf-agi-basla')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Offset _center(WidgetTester tester, int i) =>
    tester.getCenter(find.byKey(ValueKey('harf-agi-hucre-$i')));

Future<void> surukle(WidgetTester tester, List<int> path) async {
  final g = await tester.startGesture(_center(tester, path.first));
  await tester.pump();
  for (final c in path.skip(1)) {
    // Ara noktadan geç: gerçek parmak hücreler arasında sürünür.
    await g.moveTo(_center(tester, c));
    await tester.pump();
  }
  await g.up();
  await tester.pump();
}

Finder puan() => find.byKey(const ValueKey('harf-agi-puan'));

Color? _renk(WidgetTester tester, String w) {
  final t = tester.widget<Text>(find.descendant(
      of: find.byKey(ValueKey('harf-agi-kelime-$w')),
      matching: find.byType(Text)));
  return (t.textSpan! as TextSpan).children!.first.style!.color;
}

Finder _satir(int n) => find.byKey(ValueKey('harf-agi-uzunluk-$n'));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('tanıtım: maddeler + boy seçici + süre BAŞLA\'ya kadar durur',
      (tester) async {
    final h = await pumpScreen(tester);
    expect(find.text('4 dakikada tahtadaki kelimeleri bul!'), findsOneWidget);
    expect(
        find.textContaining('Bir harf aynı kelimede bir kez'), findsOneWidget);
    expect(find.text('Bir daha gösterme'), findsOneWidget);
    expect(find.byKey(const ValueKey('harf-agi-boy-4')), findsOneWidget);
    expect(find.byKey(const ValueKey('harf-agi-boy-5')), findsOneWidget);
    expect(find.text('Rekor —'), findsNWidgets(2));
    // Web `grid-cols-2`: iki boy kutusu AYNI genişlikte ve satırı doldurur
    // (16 Ara 2026: uygulamada yazı genişliğine büzülüyordu). ⚠ Dokunma
    // kutusunu (`TapTarget`) DEĞİL, çizilen kutuyu (`Container`) ölç —
    // dokunma kutusu baştan genişti, görünen kutu büzülüyordu.
    Rect kutu(int s) => tester.getRect(find
        .descendant(
            of: find.byKey(ValueKey('harf-agi-boy-$s')),
            matching: find.byType(Container))
        .first);
    expect(kutu(4).width, closeTo(kutu(5).width, 0.5));
    expect(kutu(4).width, greaterThan(120), reason: 'boy kutusu büzülmüş');
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('4:00'), findsOneWidget, reason: 'tanıtımda süre akmaz');
    await tester.tap(find.text('VAZGEÇ'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(h.exited(), isTrue);
  });

  testWidgets(
      'kısa kutu: madde listesi yok, boy seçici VAR, kendiliğinden '
      'başlamaz; 5×5 seçimi kaydedilir', (tester) async {
    final h = await pumpScreen(tester, introHidden: true);
    expect(find.text('Bir daha gösterme'), findsNothing);
    expect(find.textContaining('Bir harf aynı kelimede'), findsNothing);
    expect(find.byKey(const ValueKey('harf-agi-puanlar')), findsOneWidget);
    expect(find.text('8+'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.byKey(const ValueKey('harf-agi-boy-5')), findsOneWidget);
    expect(find.text('4:00'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('harf-agi-boy-5')));
    await tester.pump();
    await basla(tester);
    expect(find.text('PUAN · 5×5'), findsOneWidget);
    expect(find.byKey(const ValueKey('harf-agi-hucre-24')), findsOneWidget);
    expect(h.store.load().size, 5);
  });

  testWidgets(
      'sürükle: kelime bulunur (+puan), tekrar/kısa/bilinmeyen mesajları',
      (tester) async {
    await pumpScreen(tester, introHidden: true);
    await basla(tester);
    expect(find.text('Henüz kelime yok.'), findsOneWidget);

    await surukle(tester, _aba);
    expect(find.text('ABA +1 puan'), findsOneWidget);
    expect(tester.widget<Text>(puan()).data, '1');
    expect(find.text('BULUNANLAR (1)'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await surukle(tester, _aba);
    expect(find.text('Zaten buldun'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await surukle(tester, _ab);
    expect(find.text('En az 3 harf'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await surukle(tester, _bab);
    expect(find.text('Sözlükte yok'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await surukle(tester, _abaca);
    expect(find.text('ABACA +2 puan'), findsOneWidget);
    expect(tester.widget<Text>(puan()).data, '3');
    expect(find.text('BULUNANLAR (2)'), findsOneWidget);
  });

  testWidgets('geri dönüş yolu kısaltır: A-B-A-B(geri) → A-B-A',
      (tester) async {
    await pumpScreen(tester, introHidden: true);
    await basla(tester);
    final g = await tester.startGesture(_center(tester, 8));
    await tester.pump();
    for (final c in [12, 9, 13]) {
      await g.moveTo(_center(tester, c));
      await tester.pump();
    }
    expect(find.text('ABAB'), findsOneWidget);
    await g.moveTo(_center(tester, 9));
    await tester.pump();
    expect(find.text('ABA'), findsOneWidget);
    await g.up();
    await tester.pump();
    expect(find.text('ABA +1 puan'), findsOneWidget);
  });

  testWidgets('ikinci parmak yolu bozmaz, kalkması kelimeyi göndermez (HA2-B3)',
      (tester) async {
    await pumpScreen(tester, introHidden: true);
    await basla(tester);
    final g1 = await tester.startGesture(_center(tester, 8));
    await tester.pump();
    await g1.moveTo(_center(tester, 12));
    await tester.pump();
    expect(find.text('AB'), findsOneWidget);
    // İkinci parmak tahtaya iner, 12'nin komşusu 13'e (B) sürünür, kalkar.
    final g2 = await tester.startGesture(_center(tester, 3), pointer: 7);
    await tester.pump();
    await g2.moveTo(_center(tester, 13));
    await tester.pump();
    expect(find.text('AB'), findsOneWidget);
    await g2.up();
    await tester.pump();
    expect(find.text('AB'), findsOneWidget);
    // İlk parmak sürer ve kelimeyi o gönderir.
    await g1.moveTo(_center(tester, 9));
    await tester.pump();
    await g1.up();
    await tester.pump();
    expect(find.text('ABA +1 puan'), findsOneWidget);
    expect(tester.widget<Text>(puan()).data, '1');
  });

  testWidgets('BİTİR → onay → Tur bitti, YENİ REKOR, kaçırılanlar, YENİ TUR',
      (tester) async {
    final h = await pumpScreen(tester, introHidden: true);
    await basla(tester);
    await surukle(tester, _aba);
    await tester.tap(find.byKey(const ValueKey('harf-agi-bitir')));
    await tester.pump();
    expect(find.text('Tur bitsin mi?'), findsOneWidget);
    // Pencere açıkken süre AKMAZ.
    final once =
        tester.widget<Text>(find.byKey(const ValueKey('harf-agi-sure'))).data;
    await tester.pump(const Duration(seconds: 10));
    expect(
        tester.widget<Text>(find.byKey(const ValueKey('harf-agi-sure'))).data,
        once);
    await tester.tap(find.byKey(const ValueKey('harf-agi-bitir-onay')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Tur bitti! 1 kelime · 1 puan'), findsOneWidget);
    expect(find.byKey(const ValueKey('harf-agi-rekor')), findsOneWidget);
    expect(h.store.load().best[4],
        const HarfAgiRecord(score: 1, words: 1, longest: 3));
    expect(find.byKey(const ValueKey('harf-agi-kelime-ABACA')), findsOneWidget);
    expect(find.text('YENİ REKOR! 🎉'), findsOneWidget);
    expect(
        find.text('BULUNANLAR (1) · GRİ: KAÇIRDIKLARIN (1)'), findsOneWidget);
    expect(_renk(tester, 'ABA'), kAccent, reason: 'bulunan mavi');
    expect(_renk(tester, 'ABACA'), kMuted, reason: 'kaçırılan gri');
    // Sonuçta tahta pasif.
    await surukle(tester, _abaca);
    expect(find.text('Tur bitti! 1 kelime · 1 puan'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('harf-agi-yeni-tur')));
    await tester.pump();
    expect(find.text('4:00'), findsOneWidget, reason: '4×4 yeni turu 4 dk');
    expect(find.text('Henüz kelime yok.'), findsOneWidget);
    expect(find.text('Rekor 1'), findsOneWidget);
  });

  testWidgets(
      'kelime kutusu: satır ancak ilk kelimeyle çıkar, kalan sayısı yazmaz, '
      'yeni kelime satır başında', (tester) async {
    await pumpScreen(tester,
        introHidden: true, sozluk: ['aba', 'aca', 'abaca', 'aaaaaaaa']);
    await basla(tester);
    for (var n = 3; n <= 8; n++) {
      expect(_satir(n), findsNothing);
    }
    await surukle(tester, _aba);
    expect(_satir(3), findsOneWidget);
    expect(_satir(5), findsNothing, reason: 'bulunmamış uzunluk ele verilmez');
    expect(_satir(8), findsNothing);
    expect(find.text('BULUNANLAR (1)'), findsOneWidget);
    expect(_renk(tester, 'ABA'), kAccent, reason: 'oyunda da mavi');
    await surukle(tester, const [9, 14, 10]); // A C A
    expect(
        tester.getTopLeft(find.byKey(const ValueKey('harf-agi-kelime-ACA'))).dx,
        lessThan(tester
            .getTopLeft(find.byKey(const ValueKey('harf-agi-kelime-ABA')))
            .dx));
    await tester.tap(find.byKey(const ValueKey('harf-agi-bitir')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('harf-agi-bitir-onay')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('8+ harf'), findsOneWidget);
    expect(tester.getTopLeft(_satir(8)).dy,
        lessThan(tester.getTopLeft(_satir(5)).dy));
    expect(tester.getTopLeft(_satir(5)).dy,
        lessThan(tester.getTopLeft(_satir(3)).dy));
  });

  for (final olcek in const [1.0, 1.3]) {
    testWidgets(
        'kısa ekranda yeni kelime kutuda görünür, sonuç baştan başlar '
        '(yazı ×$olcek)', (tester) async {
      await pumpScreen(tester,
          introHidden: true,
          olcek: olcek,
          size: const Size(320, 568),
          sozluk: ['aba', 'aca', 'abac', 'abaca', 'aabaca', 'aaabaca']);
      await basla(tester);
      const yollar = [
        ('AAABACA', [0, 4, 8, 12, 9, 14, 10]),
        ('AABACA', [4, 8, 12, 9, 14, 10]),
        ('ABACA', _abaca),
        ('ABAC', [8, 12, 9, 14]),
        ('ABA', _aba),
        ('ACA', [9, 14, 10]),
      ];
      final kutu = find.byKey(const ValueKey('harf-agi-kelimeler'));
      // Aşağı doğru dolar, sonra en uzundan yeniden: iki yönde de kaymalı.
      for (final (kelime, yol) in yollar) {
        await surukle(tester, yol);
        await tester.pump();
        final k = tester.getRect(kutu);
        final w =
            tester.getRect(find.byKey(ValueKey('harf-agi-kelime-$kelime')));
        expect(w.top, greaterThanOrEqualTo(k.top - 0.5), reason: kelime);
        expect(w.bottom, lessThanOrEqualTo(k.bottom + 0.5), reason: kelime);
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('harf-agi-bitir')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('harf-agi-bitir-onay')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(_satir(7)).dy,
          greaterThan(tester.getTopLeft(kutu).dy));
    });
  }

  testWidgets('rekordan kötü tur rekoru EZMEZ', (tester) async {
    final h = await pumpScreen(tester,
        stored: '{"best":{"4":{"score":9,"words":5,"longest":6}},'
            '"introHidden":true}');
    // Kart + tanıtımdaki 4×4 seçeneği.
    expect(find.text('Rekor 9'), findsNWidgets(2));
    await basla(tester);
    await surukle(tester, _aba);
    await tester.tap(find.byKey(const ValueKey('harf-agi-bitir')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('harf-agi-bitir-onay')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('harf-agi-rekor')), findsNothing);
    expect(h.store.load().best[4]!.score, 9);
  });

  testWidgets('süre biter → Süre doldu!, son 30 sn kırmızı', (tester) async {
    await pumpScreen(tester, introHidden: true);
    await basla(tester);
    await tester.pump(const Duration(seconds: 200));
    expect(find.text('0:40'), findsOneWidget, reason: '4×4 turu 4 dk');
    await tester.pump(const Duration(seconds: 15));
    final sure =
        tester.widget<Text>(find.byKey(const ValueKey('harf-agi-sure')));
    expect(sure.style!.color, const Color(0xFFDC2626));
    await tester.pump(const Duration(seconds: 25));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Süre doldu! 0 kelime · 0 puan'), findsOneWidget);
    expect(find.text('Bu turda kelime bulamadın.'), findsOneWidget);
  });

  testWidgets('kelime varken ÇIK → uyarı; DEVAM kalır, ÇIK çıkar',
      (tester) async {
    final h = await pumpScreen(tester, introHidden: true);
    await basla(tester);
    await surukle(tester, _aba);
    await tester.tap(find.byKey(const ValueKey('harf-agi-cik')));
    await tester.pump();
    expect(find.text('Çıkmak istiyor musun?'), findsOneWidget);
    await tester.tap(find.text('DEVAM'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(h.exited(), isFalse);
    await tester.tap(find.byKey(const ValueKey('harf-agi-cik')));
    await tester.pump();
    await tester.tap(find.text('ÇIK'));
    await tester.pump();
    expect(h.exited(), isTrue);
  });

  testWidgets('kelime yokken ÇIK doğrudan çıkar', (tester) async {
    final h = await pumpScreen(tester, introHidden: true);
    await basla(tester);
    await tester.tap(find.byKey(const ValueKey('harf-agi-cik')));
    await tester.pump();
    expect(h.exited(), isTrue);
  });

  group('ölçüm (#57): tur başına EN FAZLA BİR satır, kimlik/kelime yok', () {
    Future<void> akit(WidgetTester tester) async {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
    }

    testWidgets('BİTİR → finish (puan/kelime/rekor/toplam çözüm)',
        (tester) async {
      final gw = _FakeGateway();
      await pumpScreen(tester, introHidden: true, gateway: gw);
      await basla(tester);
      await surukle(tester, _aba);
      await tester.tap(find.byKey(const ValueKey('harf-agi-bitir')));
      await tester.pump();
      expect(gw.events, isEmpty, reason: 'onay penceresi açıkken satır YOK');
      await tester.tap(find.byKey(const ValueKey('harf-agi-bitir-onay')));
      await tester.pump();
      await akit(tester);
      expect(gw.events, hasLength(1));
      final e = gw.events.single;
      expect(e['result'], 'finish');
      expect(e['size'], 4);
      expect(e['words'], 1);
      expect(e['score'], 1);
      expect(e['longest'], 3);
      expect(e['total'], 2, reason: 'sözlükten tahtada çıkan: aba + abaca');
      expect(e['record'], isTrue);
      expect(e['anon'], 'anon-1');
      // Sonuç ekranından çıkış ikinci satır DOĞURMAZ.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('harf-agi-cik')));
      await tester.pump();
      await akit(tester);
      expect(gw.events, hasLength(1));
    });

    testWidgets('süre biter → time, 4×4 seconds 240, kelime yok → rekor değil',
        (tester) async {
      final gw = _FakeGateway();
      await pumpScreen(tester, introHidden: true, gateway: gw);
      await basla(tester);
      await tester.pump(const Duration(seconds: 245));
      await tester.pump(const Duration(milliseconds: 300));
      await akit(tester);
      expect(gw.events, hasLength(1));
      expect(gw.events.single['result'], 'time');
      expect(gw.events.single['seconds'], 240);
      expect(gw.events.single['words'], 0);
      expect(gw.events.single['record'], isFalse);
    });

    testWidgets(
        'kelime varken onaylı ÇIK → left, rekor DEĞİL; DEVAM satır yazmaz',
        (tester) async {
      final gw = _FakeGateway();
      final h = await pumpScreen(tester, introHidden: true, gateway: gw);
      await basla(tester);
      await surukle(tester, _aba);
      await tester.tap(find.byKey(const ValueKey('harf-agi-cik')));
      await tester.pump();
      await tester.tap(find.text('DEVAM'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await akit(tester);
      expect(gw.events, isEmpty);
      await tester.tap(find.byKey(const ValueKey('harf-agi-cik')));
      await tester.pump();
      await tester.tap(find.text('ÇIK'));
      await tester.pump();
      await akit(tester);
      expect(h.exited(), isTrue);
      expect(gw.events, hasLength(1));
      expect(gw.events.single['result'], 'left');
      expect(gw.events.single['words'], 1);
      expect(gw.events.single['record'], isFalse);
    });

    testWidgets('kelime yokken onaysız ÇIK → left', (tester) async {
      final gw = _FakeGateway();
      await pumpScreen(tester, introHidden: true, gateway: gw);
      await basla(tester);
      await tester.tap(find.byKey(const ValueKey('harf-agi-cik')));
      await tester.pump();
      await akit(tester);
      expect(gw.events, hasLength(1));
      expect(gw.events.single['result'], 'left');
    });

    testWidgets('tanıtımdan VAZGEÇ → satır YOK (tur başlamadı)',
        (tester) async {
      final gw = _FakeGateway();
      final h = await pumpScreen(tester, gateway: gw);
      await tester.tap(find.text('VAZGEÇ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await akit(tester);
      expect(h.exited(), isTrue);
      expect(gw.events, isEmpty);
    });
  });

  for (final s in const [Size(375, 667), Size(375, 812), Size(820, 1180)]) {
    testWidgets(
        'düzen taşmaz: ${s.width.toInt()}×${s.height.toInt()} '
        '(oyun + sonuç, 5×5)', (tester) async {
      await pumpScreen(tester, introHidden: true, size: s);
      await tester.tap(find.byKey(const ValueKey('harf-agi-boy-5')));
      await tester.pump();
      await basla(tester);
      expect(tester.takeException(), isNull);
      final tahta =
          tester.getRect(find.byKey(const ValueKey('harf-agi-tahta')));
      expect(tahta.width, lessThanOrEqualTo(330 + 0.01));
      expect(tahta.width, greaterThanOrEqualTo(200 - 0.01));
      await tester.tap(find.byKey(const ValueKey('harf-agi-bitir')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('harf-agi-bitir-onay')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('harf-agi-yeni-tur')), findsOneWidget);
    });
  }
}
