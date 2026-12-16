// Kelime Avı — web ↔ port paritesi (ROADMAP #54, 12 Aralık 2026).
//
// Kilitlenenler: (1) sabitler (süre, uyarı, uzunluk, tahmin, pas, tekrar)
// web `kelimeAvi.ts`ten okunur; (2) 29 harfli klavye satırları; (3) tanıtım
// maddeleri `KelimeAvi.tsx`ten (JSX etiketleri atılarak); (4) davranış:
// boyama (tekrarlayan harf), klavye birleştirme, rekor sırası, seri/pas;
// (5) cihaz deposu anahtarı ve bozuk kayıt dayanıklılığı.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/data/kelime_avi_api.dart';
import 'package:kelimeki/src/storage/kelime_avi_store.dart';
import 'package:kelimeki/src/util/kelime_avi.dart';
import 'package:kelimeki_core/kelimeki_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/web_source.dart';

const _o = KelimeAviLetter.ok,
    _n = KelimeAviLetter.near,
    _x = KelimeAviLetter.no;

void main() {
  final ts = readRepoFile('src/utils/kelimeAvi.ts');

  int num(String name, {int mul = 1}) =>
      int.parse(pick(ts, RegExp('$name = (\\d+)'), name)) * mul;

  test('sabitler web kaynağından', () {
    expect(
        int.parse(pick(ts, RegExp(r'KELIME_AVI_SECONDS = (\d+) \* 60'),
                'KELIME_AVI_SECONDS')) *
            60,
        kKelimeAviSeconds);
    expect(num('KELIME_AVI_WARN_SECONDS'), kKelimeAviWarnSeconds);
    expect(num('KELIME_AVI_LENGTH'), kKelimeAviLength);
    expect(num('KELIME_AVI_MAX_GUESSES'), kKelimeAviMaxGuesses);
    expect(num('KELIME_AVI_PASSES'), kKelimeAviPasses);
    expect(num('KELIME_AVI_RECENT'), kKelimeAviRecent);
  });

  test('klavye satırları web ile AYNI (29 harf, 10+11+8)', () {
    final block = pick(
        ts,
        RegExp(r'KELIME_AVI_KEY_ROWS[^=]*= \[([\s\S]*?)\n\];'),
        'KELIME_AVI_KEY_ROWS');
    final rows = [
      for (final r in RegExp(r'\[([^\]]+)\]').allMatches(block))
        [
          for (final m in RegExp(r"'([^']+)'").allMatches(r.group(1)!))
            m.group(1)!
        ]
    ];
    expect(rows, kKelimeAviKeyRows);
    expect(kKelimeAviLetters.length, 29);
  });

  test('tanıtım maddeleri KelimeAvi.tsx ile AYNI (JSX etiketleri atılınca)',
      () {
    final tsx = readRepoFile('src/components/KelimeAvi.tsx');
    final block = pick(
        tsx,
        RegExp(r'INTRO_POINTS: ReactNode\[\] = \[([\s\S]*?)\n\];'),
        'INTRO_POINTS');
    String flat(String s) => s
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final items = <String>[];
    // JSX parçası <>…</> ya da 'metin',
    for (final m in RegExp(r"<>([\s\S]*?)</>|'([^']+)'").allMatches(block)) {
      items.add(flat(m.group(1) ?? m.group(2)!));
    }
    expect(kKelimeAviIntroPoints, items);
  });

  test('Kelime Avı ekranı web metinlerini taşıyor', () {
    final tsx = readRepoFile('src/components/KelimeAvi.tsx');
    final port =
        readRepoFile('mobile/app/lib/src/ui/kelime_avi/kelime_avi_screen.dart');
    for (final t in [
      'Çıkmak istiyor musun?',
      'Pas geçilsin mi?',
      'Bulamadın — serin sıfırlandı',
      'Bu kelimenin anlamı bulunamadı.',
      'Anlam yükleniyor…',
      'Bir daha gösterme',
      'Kelime listesi yüklenemedi. Bağlantını kontrol edip tekrar dene.',
      'Kelime değişir, serin bozulmaz. Kalan pas hakkın: ',
    ]) {
      expect(tsx, contains(t),
          reason: 'web kaynağında "$t" yok — metin değişti mi?');
      expect(port, contains(t), reason: 'portta "$t" yok');
    }
    // Web'deki doğrulama hata metinleri util'de.
    final util = readRepoFile('mobile/app/lib/src/util/kelime_avi.dart');
    for (final t in [
      'Kelime 5 harfli olmalı',
      'Geçersiz harf',
      'Sözlükte yok'
    ]) {
      expect(ts, contains(t));
      expect(util, contains(t));
    }
  });

  group('boyama', () {
    test('doğru yer / başka yerde / yok', () {
      expect(kelimeAviEvaluate('KALEM', 'KALEM'), [_o, _o, _o, _o, _o]);
      expect(kelimeAviEvaluate('MELAK', 'KALEM'), [_n, _n, _o, _n, _n]);
      expect(kelimeAviEvaluate('ZZZZZ', 'KALEM'), [_x, _x, _x, _x, _x]);
    });

    test('tekrarlayan harfte fazladan turuncu verilmez', () {
      // Cevapta tek A: iki A tahmini → yalnızca biri renklenir (ilki doğru yerde).
      expect(kelimeAviEvaluate('AARDA', 'ABCDE'), [_o, _x, _x, _o, _x]);
      expect(kelimeAviEvaluate('BAKLA', 'KALAB'), [_n, _o, _n, _n, _n]);
    });

    test('Türkçe harfler (İ/I, Ş, Ğ) ayrı harf', () {
      expect(kelimeAviEvaluate('İSTİF', 'ISTIF'), [_x, _o, _o, _x, _o]);
    });
  });

  test('klavye renkleri hiçbir zaman zayıflamaz (ok > near > no)', () {
    var k = kelimeAviMergeKeyStates({}, 'KALEM', [_o, _n, _x, _x, _x]);
    expect(k['K'], _o);
    expect(k['A'], _n);
    k = kelimeAviMergeKeyStates(k, 'AKKAA', [_o, _x, _x, _x, _x]);
    expect(k['A'], _o, reason: 'near → ok yükselir');
    expect(k['K'], _o, reason: 'ok → no ile EZİLMEZ');
  });

  test('tahmin doğrulaması: uzunluk → harf → sözlük sırası', () {
    final w = SetWordSource(['kalem', 'kitap']);
    expect(kelimeAviGuessProblem('KAL', w), 'Kelime 5 harfli olmalı');
    expect(kelimeAviGuessProblem('KALEX', w), 'Geçersiz harf');
    expect(kelimeAviGuessProblem('ZZZZZ', w), 'Sözlükte yok');
    expect(kelimeAviGuessProblem('KALEM', w), isNull);
    expect(kelimeAviGuessProblem('KİTAP', w), isNull,
        reason: 'İ → i (trLower), sözlükte "kitap"');
  });

  test('fiziksel klavye: i→İ, ı→I, harf değilse null', () {
    expect(kelimeAviKeyToLetter('i'), 'İ');
    expect(kelimeAviKeyToLetter('ı'), 'I');
    expect(kelimeAviKeyToLetter('ş'), 'Ş');
    expect(kelimeAviKeyToLetter('q'), isNull, reason: '29 harfte Q yok');
    expect(kelimeAviKeyToLetter('1'), isNull);
    expect(kelimeAviKeyToLetter('ab'), isNull);
    expect(kelimeAviKeyToLetter(null), isNull);
  });

  group('havuz ve cevap', () {
    test('havuz = 5 harflilerin TAMAMI', () {
      expect(kelimeAviBuildPool(['ev', 'kalem', 'kitap', 'masalar']),
          ['kalem', 'kitap']);
    });

    test('son 50 cevap hariç; hepsi hariçse havuza döner', () {
      final pool = ['aaaaa', 'bbbbb', 'ccccc'];
      expect(kelimeAviPickAnswer(pool, ['aaaaa', 'bbbbb'], () => 0), 'ccccc');
      expect(kelimeAviPickAnswer(pool, pool, () => 0), 'aaaaa');
      // rng 0.999.. → son aday, taşmaz.
      expect(kelimeAviPickAnswer(pool, const [], () => 0.9999999), 'ccccc');
    });

    test('yalnızca SON ${kKelimeAviRecent} cevap sayılır', () {
      final pool = ['aaaaa', 'bbbbb'];
      final recent = [
        'aaaaa',
        for (var i = 0; i < kKelimeAviRecent; i++) 'zzzzz'
      ];
      expect(kelimeAviPickAnswer(pool, recent, () => 0), 'aaaaa');
    });
  });

  group('seri / rekor / pas', () {
    test('bulunca seri artar, bulamayınca sıfırlanır ve pas yenilenir', () {
      var r = kelimeAviOnFound(kKelimeAviNewRun, 3, 40);
      r = kelimeAviOnFound(r, 5, 80);
      expect(r.streak, 2);
      expect(r.guessSum, 8);
      expect(r.secondsSum, 120);
      r = kelimeAviOnPass(r);
      expect(r.passesLeft, 1);
      expect(r.streak, 2, reason: 'pas seriyi bozmaz');
      final m = kelimeAviOnMissed();
      expect(m.streak, 0);
      expect(m.passesLeft, kKelimeAviPasses);
    });

    test('pas hakkı bitince aynı durum döner', () {
      var r = kelimeAviOnPass(kelimeAviOnPass(kKelimeAviNewRun));
      expect(r.passesLeft, 0);
      expect(identical(kelimeAviOnPass(r), r), isTrue);
    });

    test('rekor sırası: seri → ortalama tahmin (düşük) → süre (düşük)', () {
      const a = KelimeAviBest(streak: 3, avgGuesses: 4, seconds: 100);
      expect(
          kelimeAviIsBetter(
              const KelimeAviBest(streak: 4, avgGuesses: 6, seconds: 999), a),
          isTrue);
      expect(
          kelimeAviIsBetter(
              const KelimeAviBest(streak: 3, avgGuesses: 3.5, seconds: 999), a),
          isTrue);
      expect(
          kelimeAviIsBetter(
              const KelimeAviBest(streak: 3, avgGuesses: 4, seconds: 90), a),
          isTrue);
      expect(kelimeAviIsBetter(a, a), isFalse, reason: 'tam eşit İYİ değil');
      expect(
          kelimeAviIsBetter(kKelimeAviNoRecord, kKelimeAviNoRecord), isFalse);
    });

    test('seri ilerledikçe rekor güncellenir; geride kalan seri ezmez', () {
      var best = kKelimeAviNoRecord;
      var run = kelimeAviOnFound(kKelimeAviNewRun, 4, 50);
      best = kelimeAviBestAfter(best, run);
      expect(best.streak, 1);
      run = kelimeAviOnFound(run, 2, 30);
      best = kelimeAviBestAfter(best, run);
      expect(best.streak, 2);
      expect(best.avgGuesses, 3);
      // Yeni seri 1'de: rekor (2) korunur.
      final yeni = kelimeAviOnFound(kKelimeAviNewRun, 1, 5);
      expect(kelimeAviBestAfter(best, yeni).streak, 2);
    });
  });

  group('cihaz deposu', () {
    Future<KelimeAviStore> store([Map<String, Object> init = const {}]) async {
      SharedPreferences.setMockInitialValues(init);
      return KelimeAviStore(await SharedPreferences.getInstance());
    }

    test('anahtar web ile aynı ailede ve boş depo varsayılan döner', () async {
      final s = await store();
      final l = s.load();
      expect(l.best.streak, 0);
      expect(l.recent, isEmpty);
      expect(l.introHidden, isFalse);
      expect(kKelimeAviStoreKey, 'kelime_avi_v1');
    });

    test('yazılan yama ötekileri ezmez', () async {
      final s = await store();
      await s.save(
          best: const KelimeAviBest(streak: 4, avgGuesses: 3.5, seconds: 90));
      await s.save(recent: ['kalem']);
      await s.save(introHidden: true);
      final l = s.load();
      expect(l.best.streak, 4);
      expect(l.best.avgGuesses, 3.5);
      expect(l.best.seconds, 90);
      expect(l.recent, ['kalem']);
      expect(l.introHidden, isTrue);
    });

    test('bozuk kayıt ÇÖKERTMEZ, boş sayılır; negatif/NaN sıfırlanır',
        () async {
      expect(
          (await store({kKelimeAviStoreKey: '{bozuk'})).load().best.streak, 0);
      final s = await store({
        kKelimeAviStoreKey: jsonEncode({
          'best': {'streak': -3, 'avgGuesses': 'x', 'seconds': 12},
          'recent': ['a', 1, null, 'b'],
        }),
      });
      final l = s.load();
      expect(l.best.streak, 0);
      expect(l.best.avgGuesses, 0);
      expect(l.best.seconds, 12);
      expect(l.recent, ['a', 'b']);
    });
  });

  test(
      'ölçüm satırı (#56): sütunlar web `logKelimeAviEvent` ile AYNI + sunucu kısıtları',
      () {
    final api = readRepoFile('src/lib/kelimeAviApi.ts');
    final block = pick(
        api,
        RegExp(r"from\('kelime_avi_events'\)\.insert\(\{([\s\S]*?)\}\)"),
        'kelime_avi_events insert');
    final webKeys = {
      for (final m
          in RegExp(r'^\s*(\w+)\s*[:,]', multiLine: true).allMatches(block))
        m.group(1)!
    };
    final row = kelimeAviEventRow(
        anonId: 'a', result: 'found', guesses: 3, seconds: 5, streakBefore: 0);
    expect(row.keys.toSet(), webKeys);
    // Sunucu kısıtları: guesses 0..6, seconds 0..300, streak_before 0..5000.
    final big = kelimeAviEventRow(
        anonId: null,
        result: 'missed',
        guesses: 99,
        seconds: 9999,
        streakBefore: 99999);
    expect(big['guesses'], 6);
    expect(big['seconds'], 300);
    expect(big['streak_before'], kKelimeAviMaxStreak);
    // Web tavanı ile aynı sayı.
    expect(api, contains('Math.min(5000'));
    expect(api, contains('Math.min(300'));
    expect(api, contains('Math.min(6'));
  });
}
