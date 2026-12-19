// Harf Ağı + Kelime Avı rekoru HESABA bağlı (ROADMAP #58, 19 Aralık 2026) —
// web `scripts/verify-rekor-hesap.ts`in port ikizi.
//
// Kilitlenen: cihaz deposunun SAHİP kuralı (`claimFor`) ve sunucu birleştirmesi
// (`mergeWithServer`). A'nın rekoru B'nin hesabına geçemez: sunucu yalnızca İLERİ
// gittiğinden geri alınamaz (Hamle Avı HA2-W7 dersi). Ayrıca `harf_agi_report`ın
// yük biçimi web ile AYNI.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kelimeki/src/data/harf_agi_api.dart';
import 'package:kelimeki/src/storage/harf_agi_store.dart';
import 'package:kelimeki/src/storage/kelime_avi_store.dart';
import 'package:kelimeki/src/util/harf_agi.dart';
import 'package:kelimeki/src/util/kelime_avi.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _a = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
const _b = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';

HarfAgiRecord _h(int score, int words, int longest) =>
    HarfAgiRecord(score: score, words: words, longest: longest);

Future<HarfAgiStore> _harfStore([Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return HarfAgiStore(await SharedPreferences.getInstance());
}

Future<KelimeAviStore> _kelimeStore(
    [Map<String, Object> initial = const {}]) async {
  SharedPreferences.setMockInitialValues(initial);
  return KelimeAviStore(await SharedPreferences.getInstance());
}

void main() {
  group('Harf Ağı — sahip kuralı', () {
    late HarfAgiStore s;
    setUp(() async {
      s = await _harfStore();
      await s.save(
          best: {4: _h(50, 8, 6), 5: kHarfAgiNoRecord},
          size: 5,
          introHidden: true);
    });

    test('eski (sahipsiz) depo + hesap → sahiplenir, rekor KORUNUR', () {
      expect(s.claimFor(_a), isFalse);
      expect(s.load().best[4]!.score, 50);
      expect(s.load().owner, _a);
    });

    test('sahip aynı → dokunmaz', () {
      s.claimFor(_a);
      expect(s.claimFor(_a), isFalse);
      expect(s.load().best[4]!.score, 50);
    });

    test('A deposu + B → rekor SIFIRLANIR; boy ve tanıtım tercihi kalır', () {
      s.claimFor(_a);
      expect(s.claimFor(_b), isTrue);
      expect(s.load().best[4]!.score, 0);
      expect(s.load().owner, _b);
      expect(s.load().size, 5);
      expect(s.load().introHidden, isTrue);
    });

    test('hesap deposu + misafir → SIFIRLANIR', () {
      s.claimFor(_a);
      expect(s.claimFor(null), isTrue);
      expect(s.load().best[4]!.score, 0);
    });

    test('misafir deposu + hesap → hesap sahiplenir, rekor KORUNUR', () async {
      final g = await _harfStore();
      await g.save(best: {4: _h(9, 1, 3), 5: kHarfAgiNoRecord});
      g.claimFor(null);
      expect(g.claimFor(_a), isFalse);
      expect(g.load().best[4]!.score, 9);
      expect(g.load().owner, _a);
    });

    test('birleştirme: puan eşitse kelime sayısı belirler', () async {
      await s.save(best: {4: _h(50, 8, 6), 5: _h(7, 2, 4)});
      await s.mergeWithServer({4: _h(50, 9, 5), 5: _h(3, 9, 9)});
      expect(s.load().best[4]!.words, 9);
      // Düşük puan, çok kelime YİNE düşük: 5×5 cihazda kalır.
      expect(s.load().best[5]!.score, 7);
    });
  });

  group('Kelime Avı — sahip kuralı', () {
    late KelimeAviStore s;
    setUp(() async {
      s = await _kelimeStore();
      await s.save(
          best: const KelimeAviBest(streak: 5, avgGuesses: 3, seconds: 150),
          recent: const ['kalem'],
          introHidden: true);
    });

    test('eski depo + hesap → sahiplenir, rekor KORUNUR', () {
      expect(s.claimFor(_a), isFalse);
      expect(s.load().best.streak, 5);
    });

    test('A deposu + B → rekor SIFIRLANIR; cevaplar ve tanıtım tercihi kalır',
        () {
      s.claimFor(_a);
      expect(s.claimFor(_b), isTrue);
      expect(s.load().best.streak, 0);
      expect(s.load().recent, ['kalem']);
      expect(s.load().introHidden, isTrue);
    });

    test('birleştirme: daha kısa seri, daha iyi ortalama YİNE geride',
        () async {
      await s.mergeWithServer(
          const KelimeAviBest(streak: 4, avgGuesses: 1, seconds: 10));
      expect(s.load().best.streak, 5);
    });

    test('birleştirme: eşit seri → düşük ortalama, sonra düşük süre kazanır',
        () async {
      await s.mergeWithServer(
          const KelimeAviBest(streak: 5, avgGuesses: 2.5, seconds: 400));
      expect(s.load().best.avgGuesses, 2.5);
      await s.mergeWithServer(
          const KelimeAviBest(streak: 5, avgGuesses: 2.5, seconds: 300));
      expect(s.load().best.seconds, 300);
    });
  });

  test('`harf_agi_report` yükü: iki boy da gider, olmayan boy sıfır kayıtla', () {
    final j = harfAgiRecordsJson({4: _h(50, 8, 6)});
    expect(jsonEncode(j),
        '{"4":{"score":50,"words":8,"longest":6},"5":{"score":0,"words":0,"longest":0}}');
  });

  test('web ile AYNI RPC adları ve yük anahtarları (kaynak taraması)', () {
    final web = File('../../src/lib/harfAgiApi.ts').readAsStringSync();
    final port = File('lib/src/data/harf_agi_api.dart').readAsStringSync();
    for (final rpc in ['harf_agi_get', 'harf_agi_report']) {
      expect(web.contains("'$rpc'"), isTrue, reason: 'web $rpc');
      expect(port.contains("'$rpc'"), isTrue, reason: 'port $rpc');
    }
    final webK = File('../../src/lib/kelimeAviApi.ts').readAsStringSync();
    final portK = File('lib/src/data/kelime_avi_api.dart').readAsStringSync();
    for (final rpc in ['kelime_avi_get', 'kelime_avi_report']) {
      expect(webK.contains("'$rpc'"), isTrue, reason: 'web $rpc');
      expect(portK.contains("'$rpc'"), isTrue, reason: 'port $rpc');
    }
    for (final k in ['p_streak', 'p_avg_guesses', 'p_seconds']) {
      expect(webK.contains(k), isTrue);
      expect(portK.contains(k), isTrue);
    }
    expect(web.contains('p_records'), isTrue);
    expect(port.contains('p_records'), isTrue);
  });
}
