// Harf Ağı — web ↔ port paritesi (ROADMAP #57, 15 Aralık 2026).
//
// Web kaynağını OKUR: `src/utils/harfAgi.ts` (sabitler), `HarfAgi.tsx`
// (tanıtım maddeleri + ekran metinleri), `HamleAviButton.tsx` (ana sayfa
// düğmesi) ve `scripts/verify-harf-agi.ts` (örnek tahtalar + beklenen
// kelimeler). Biri webde değişip port değişmezse web CI'ın `parite` işi düşer.
//
// Örnek tahtaların kelime SAYISI doğrulayıcıdan okunur: sözlük değişince web
// betiği güncellenir, bu test de aynı sayıyı bekler — iki çözücü (TS trie ↔
// Dart trie) aynı sözlükte aynı kümeyi bulmak zorunda.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/data/harf_agi_api.dart';
import 'package:kelimeki/src/util/harf_agi.dart';
import 'package:kelimeki_core/kelimeki_core.dart';

import 'support/web_source.dart';

SetWordSource _dictionary() => SetWordSource(const LineSplitter()
    .convert(File('assets/dictionary/words_tr.txt').readAsStringSync())
    .where((w) => w.isNotEmpty));

List<String> _chars(String s) => s.split('');

void main() {
  final ts = readRepoFile('src/utils/harfAgi.ts');
  final tsx = readRepoFile('src/components/HarfAgi.tsx');
  final buttons = readRepoFile('src/components/HamleAviButton.tsx');
  final verify = readRepoFile('scripts/verify-harf-agi.ts');

  group('sabitler web ile BİREBİR', () {
    test('süre, uyarı, en kısa kelime, aralık, kaçırılan sayısı', () {
      final sec = RegExp(
              r'HARF_AGI_SECONDS[^=]*= \{ 4: (\d+) \* 60, 5: (\d+) \* 60 \}')
          .firstMatch(ts)!;
      expect(kHarfAgiSeconds,
          {4: int.parse(sec.group(1)!) * 60, 5: int.parse(sec.group(2)!) * 60});
      expect(kHarfAgiSeconds, {4: 240, 5: 300});
      expect(
          int.parse(pick(
              ts, RegExp(r'HARF_AGI_WARN_SECONDS = (\d+)'), 'uyarı süresi')),
          kHarfAgiWarnSeconds);
      final min = pick(
          ts,
          RegExp(r'HARF_AGI_MIN_LEN[^=]*= \{ 4: (\d+), 5: (\d+)'),
          'en kısa kelime');
      expect(int.parse(min), kHarfAgiMinLen[4]);
      expect(
          int.parse(pick(
              ts,
              RegExp(r'HARF_AGI_MIN_LEN[^=]*= \{ 4: \d+, 5: (\d+)'),
              '5×5 en kısa')),
          kHarfAgiMinLen[5]);
      final r4 = RegExp(r'4: \[(\d+), (\d+)\]').firstMatch(ts)!;
      final r5 = RegExp(r'5: \[(\d+), (\d+)\]').firstMatch(ts)!;
      expect(kHarfAgiWordRange[4],
          (int.parse(r4.group(1)!), int.parse(r4.group(2)!)));
      expect(kHarfAgiWordRange[5],
          (int.parse(r5.group(1)!), int.parse(r5.group(2)!)));
      expect(
          int.parse(
              pick(ts, RegExp(r'HARF_AGI_MISSED_SHOWN = (\d+)'), 'kaçırılan')),
          kHarfAgiMissedShown);
    });

    test('puan tablosu (web tablo nesnesi + 8+ = 10)', () {
      final table = pick(
          ts,
          RegExp(r'\(\{ (3: \d+, 4: \d+, 5: \d+, 6: \d+, 7: \d+) \}'),
          'puan tablosu');
      for (final m in RegExp(r'(\d+): (\d+)').allMatches(table)) {
        expect(harfAgiWordPoints(int.parse(m.group(1)!), 4),
            int.parse(m.group(2)!),
            reason: '${m.group(1)} harf');
      }
      expect(ts, contains('if (length >= 8) return 10;'));
      expect([3, 4, 5, 6, 7, 8, 12].map((n) => harfAgiWordPoints(n, 4)),
          [1, 1, 2, 3, 5, 10, 10]);
      expect([3, 4, 5, 6, 7, 8].map((n) => harfAgiWordPoints(n, 5)),
          [0, 1, 2, 3, 5, 10]);
    });

    test('torba: jokersiz 98 taş, I ve İ ayrı', () {
      expect(kHarfAgiBag.length, 98);
      expect(kHarfAgiBag, isNot(contains('?')));
      expect(kHarfAgiBag, containsAll(['I', 'İ']));
    });
  });

  group('yol kuralı (verify-harf-agi.ts §3 ikizi)', () {
    test('komşuluk ve uzatma', () {
      expect(harfAgiIsAdjacent(0, 5, 4), isTrue);
      expect(harfAgiIsAdjacent(0, 4, 4), isTrue);
      expect(harfAgiIsAdjacent(3, 4, 4), isFalse);
      expect(harfAgiIsAdjacent(5, 5, 4), isFalse);
      expect(harfAgiIsValidPath([0, 1, 5, 4], 4), isTrue);
      expect(harfAgiIsValidPath([0, 1, 0], 4), isFalse);
      expect(harfAgiIsValidPath([0, 2], 4), isFalse);
      expect(harfAgiExtendPath([0, 1, 2], 1, 4), [0, 1]);
      expect(harfAgiExtendPath([0, 1], 3, 4), [0, 1]);
      expect(harfAgiExtendPath([0, 1, 5], 0, 4), [0, 1, 5]);
      expect(harfAgiExtendPath([], 7, 4), [7]);
    });
  });

  group('çözücü — web doğrulayıcısının örnek tahtaları', () {
    final words = _dictionary();

    test('4×4 örnek: aynı kelimeler, aynı SAYI', () {
      final board = pick(
          verify, RegExp(r"const B = \[\.\.\.'([^']+)'\]"), 'örnek 4×4 tahta');
      final expected = int.parse(
          pick(verify, RegExp(r'sol\.size === (\d+)'), 'örnek kelime sayısı'));
      final listSrc = pick(
          verify,
          RegExp(r"for \(const w of \[([^\]]+)\]\) ok\(sol\.has"),
          'beklenen kelimeler');
      final mustHave = [
        for (final m in RegExp(r"'([^']+)'").allMatches(listSrc)) m.group(1)!
      ];
      final b = _chars(board);
      final sol = harfAgiSolveBoard(b, 4, words);
      expect(sol, containsAll(mustHave));
      expect(sol.length, expected);
      expect(sol.every((w) => w.runes.length >= 3), isTrue);

      // judgeWord: NAR (4,5,6) ok/1 · tekrar · kısa · NÇR bilinmiyor.
      final ok = harfAgiJudgeWord(b, [4, 5, 6], 4, sol, []);
      expect((ok.kind, ok.word, ok.points), (HarfAgiResultKind.ok, 'NAR', 1));
      expect(harfAgiJudgeWord(b, [4, 5, 6], 4, sol, ['NAR']).kind,
          HarfAgiResultKind.repeat);
      expect(harfAgiJudgeWord(b, [4, 5], 4, sol, []).kind,
          HarfAgiResultKind.short);
      expect(harfAgiJudgeWord(b, [0, 1, 2], 4, sol, []).kind,
          HarfAgiResultKind.unknown);

      // Kaçırılanlar: beklenen liste doğrulayıcıdan.
      final missedSrc = pick(
          verify,
          RegExp(r"eq\(missedWords\(sol, \['([^']+)'\], (\d+)\), \[([^\]]+)\]"),
          'kaçırılanlar');
      final m =
          RegExp(r"eq\(missedWords\(sol, \['([^']+)'\], (\d+)\), \[([^\]]+)\]")
              .firstMatch(verify)!;
      expect(missedSrc, m.group(1));
      final want = [
        for (final x in RegExp(r"'([^']+)'").allMatches(m.group(3)!))
          x.group(1)!
      ];
      expect(
          harfAgiMissedWords(sol, [m.group(1)!], int.parse(m.group(2)!)), want);
    });

    test('5×5 örnek: 4 harften kısa yok, SIĞLA ve AİLECE (I/İ ayrı)', () {
      final board = pick(
          verify,
          RegExp(r"solveBoard\(\[\.\.\.'([^']+)'\], 5, ws\)"),
          'örnek 5×5 tahta');
      final sol = harfAgiSolveBoard(_chars(board), 5, words);
      expect(sol.every((w) => w.runes.length >= 4), isTrue);
      expect(sol, containsAll(['SIĞLA', 'AİLECE']));
    });

    test('üretici: kelime sayısı aralıkta (iki boy, 20 tahta)', () {
      final rng = Random(7);
      for (final size in kHarfAgiSizes) {
        final (lo, hi) = kHarfAgiWordRange[size]!;
        for (var i = 0; i < 20; i++) {
          final g = harfAgiGenerateBoard(size, words, rng.nextDouble);
          expect(g.letters.length, size * size);
          expect(g.solutions.length, inInclusiveRange(lo, hi));
        }
      }
    });
  });

  test('rekor sırası: puan → kelime → en uzun', () {
    const a = HarfAgiRecord(score: 5, words: 3, longest: 5);
    expect(harfAgiIsBetterRecord(const HarfAgiRecord(score: 6), a), isTrue);
    expect(
        harfAgiIsBetterRecord(
            const HarfAgiRecord(score: 5, words: 4, longest: 3), a),
        isTrue);
    expect(
        harfAgiIsBetterRecord(
            const HarfAgiRecord(score: 5, words: 3, longest: 6), a),
        isTrue);
    expect(harfAgiIsBetterRecord(a, a), isFalse);
    expect(harfAgiRecordOf(['NAR', 'İNANÇ', 'SİNARİT'], 4),
        const HarfAgiRecord(score: 8, words: 3, longest: 7));
  });

  group('metinler web ile BİREBİR', () {
    test('tanıtım maddeleri (üçüncüsü web\'de <b>\'lı, sabitlerden kurulur)',
        () {
      final pts = harfAgiIntroPoints(4);
      for (final i in [0, 1, 3, 4]) {
        expect(tsx, contains("'${pts[i]}'"),
            reason: 'tanıtım maddesi ${i + 1} webde yok/değişmiş');
      }
      expect(tsx, contains("En kısa kelime {size}×{size}'te"));
      expect(tsx, contains('harfli olmalıdır.'));
      expect(pts[2],
          "En kısa kelime 4×4'te 3 harfli olmalıdır.");
      expect(harfAgiIntroPoints(5)[2],
          "En kısa kelime 5×5'te 4 harfli olmalıdır.");
      expect(tsx, contains('dakikada tahtadaki kelimeleri bul!'));
    });

    test('ekran metinleri', () {
      for (final s in [
        'Zaten buldun',
        'Sözlükte yok',
        'Komşu harfleri sürükle, parmağını kaldır',
        'Tur bitsin mi?',
        'Puanın sayılır: ',
        'Çıkmak istiyor musun?',
        'Çıkarsan bu tur sayılmaz (',
        'Bu turda kelime bulamadın.',
        'Henüz kelime yok.',
        'Süre doldu!',
        'Tur bitti!',
        'YENİ REKOR',
        'YENİ TUR ›',
        '🔠 HARF AĞI',
        'Kelime listesi yüklenemedi. Bağlantını kontrol edip tekrar dene.',
        'Bir daha gösterme',
        'data-harf-agi-puanlar',
        '>Harf</th>',
        '>Puan</th>',
        '` +\${r.points} puan`',
      ]) {
        final needle = s.startsWith('`') ? s.substring(1, s.length - 1) : s;
        expect(tsx, contains(needle), reason: '"$needle" webde yok');
      }
      // Port büyük harfle yazdığı (web CSS `uppercase`) başlıklar.
      // ⚠ 2 Oca 2027: web kelime kutusu harf sayısına göre gruplandı, "Kaçırdıkların
      // · en uzunlar" ve "dokun, anlamını gör" web'de kalktı; port ikizi 1.2.2'den
      // sonraki sürümde. O PR'da bu iki başlık portta da değişir ve web karşılığı
      // (' · gri: kaçırdıkların') burada yeniden aranır.
      expect(
          trUpper('Kaçırdıkların · en uzunlar'), 'KAÇIRDIKLARIN · EN UZUNLAR');
      expect(tsx, contains('Bulunanlar ({found.length})'));
      expect(trUpper('dokun, anlamını gör'), 'DOKUN, ANLAMINI GÖR');
    });

    test('ana sayfa düğmesi: başlık + alt yazı + simge', () {
      expect(buttons, contains('data-harf-agi-buton'));
      expect(buttons, contains('>Harf Ağı<'));
      expect(trUpper('Harf Ağı'), 'HARF AĞI');
      expect(buttons, contains('4-5 dakikada tahtadaki kelimeleri bul!'));
      expect(buttons, contains('🔠'));
    });
  });

  test(
      'ölçüm satırı (#57): sütunlar web `logHarfAgiEvent` ile AYNI + sunucu kısıtları',
      () {
    final api = readRepoFile('src/lib/harfAgiApi.ts');
    final block = pick(
        api,
        RegExp(r"from\('harf_agi_events'\)\.insert\(\{([\s\S]*?)\}\)"),
        'harf_agi_events insert');
    final webKeys = {
      for (final m
          in RegExp(r'^\s*(\w+)\s*[:,]', multiLine: true).allMatches(block))
        m.group(1)!
    };
    final row = harfAgiEventRow(
        anonId: 'a',
        size: 4,
        result: 'time',
        words: 1,
        score: 1,
        longest: 3,
        totalWords: 5,
        seconds: 5,
        newRecord: false);
    expect(row.keys.toSet(), webKeys);
    // Sunucu kısıtları: words ≤ 2000, score ≤ 20000, longest ≤ 25, total ≤ 5000, seconds ≤ 300.
    final big = harfAgiEventRow(
        anonId: null,
        size: 5,
        result: 'finish',
        words: 99999,
        score: 99999999,
        longest: 99,
        totalWords: 99999,
        seconds: 9999,
        newRecord: true);
    expect(big['words'], 2000);
    expect(big['score'], 20000);
    expect(big['longest'], 25);
    expect(big['total_words'], 5000);
    expect(big['seconds'], 300);
    // Web tavanlarıyla aynı sayılar.
    for (final n in ['2000', '20000', '25', '5000', '300']) {
      expect(api, contains('$n)'), reason: 'web tavanı $n');
    }
    // Sonuç adları ve tahta boyları web tipiyle aynı.
    expect(api, contains("'time' | 'finish' | 'left'"));
    expect(api, contains('size: 4 | 5'));
  });
}
