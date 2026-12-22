// Harf Ağı tur sonucu ölçümü — web `src/lib/harfAgiApi.ts` portu (15 Aralık 2026,
// ROADMAP #57). Tablo `harf_agi_events` (migration 20261215165236).
//
// ⚠ Hesap kimliği, bulunan KELİMELER ve tahta harfleri YAZILMAZ (Gizlilik §6 (13)):
// yalnızca cihazın anonim kodu ve sayılar. "Girişli miydi" bayrağını sunucu kendisi
// koyar (`is_guest` varsayılanı `auth.uid() is null`). Telemetri asla akışı bozmaz;
// hata metni kullanıcıya GÖSTERİLMEDİĞİNDEN `friendlyErrorMessage` gerekmez.
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';
import '../util/harf_agi.dart';
import '../util/platform.dart';

abstract class HarfAgiGateway {
  /// [result]: `time` (süre doldu) · `finish` (BİTİR) · `left` (tur sürerken çıkış).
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
  });

  /// Hesaba bağlı rekorlar (ROADMAP #58, migration 20261219135917; web
  /// `fetchHarfAgiRecords`). Hata/ağ yok → `null` (cihaz değeri geçerli kalır).
  Future<Map<int, HarfAgiRecord>?> fetchRecords();

  /// Cihaz rekorlarını gönderir; sunucu yalnızca İLERİ götürür (web
  /// `reportHarfAgiRecords`). Dönüş: sunucudaki güncel rekorlar ya da `null`.
  Future<Map<int, HarfAgiRecord>?> reportRecords(
      Map<int, HarfAgiRecord> best);
}

class SupabaseHarfAgiGateway implements HarfAgiGateway {
  final SupabaseClient client;
  SupabaseHarfAgiGateway(this.client);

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
    try {
      await client.from('harf_agi_events').insert(harfAgiEventRow(
            anonId: anonId,
            size: size,
            result: result,
            words: words,
            score: score,
            longest: longest,
            totalWords: totalWords,
            seconds: seconds,
            newRecord: newRecord,
          ));
    } catch (_) {
      // Telemetri akışı asla bozmaz.
    }
  }

  /// `harf_agi_get`/`harf_agi_report` satırları → boy → rekor. Boy 4/5 dışı atlanır.
  Map<int, HarfAgiRecord> _rows(Object? data) {
    final out = <int, HarfAgiRecord>{
      4: kHarfAgiNoRecord,
      5: kHarfAgiNoRecord,
    };
    if (data is! List) return out;
    for (final r in data) {
      if (r is! Map) continue;
      final size = (r['board_size'] as num?)?.toInt();
      if (size != 4 && size != 5) continue;
      out[size!] = HarfAgiRecord(
        score: (r['best_score'] as num?)?.toInt() ?? 0,
        words: (r['best_words'] as num?)?.toInt() ?? 0,
        longest: (r['best_longest'] as num?)?.toInt() ?? 0,
      );
    }
    return out;
  }

  @override
  Future<Map<int, HarfAgiRecord>?> fetchRecords() async {
    try {
      return _rows(await client.rpc('harf_agi_get'));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Map<int, HarfAgiRecord>?> reportRecords(
      Map<int, HarfAgiRecord> best) async {
    try {
      return _rows(await client.rpc('harf_agi_report',
          params: {'p_records': harfAgiRecordsJson(best)}));
    } catch (_) {
      return null;
    }
  }
}

/// `harf_agi_report`'un `p_records` yükü — saf, Supabase'siz sınanabilir. Biçim
/// web `reportHarfAgiRecords` ile AYNI: `{"4": {score, words, longest}, "5": …}`.
@visibleForTesting
Map<String, Object?> harfAgiRecordsJson(Map<int, HarfAgiRecord> best) => {
      for (final s in const [4, 5])
        '$s': {
          'score': (best[s] ?? kHarfAgiNoRecord).score,
          'words': (best[s] ?? kHarfAgiNoRecord).words,
          'longest': (best[s] ?? kHarfAgiNoRecord).longest,
        },
    };

/// `harf_agi_events` satırı — saf, Supabase'siz sınanabilir. Sütunlar ve sınırlar web
/// `logHarfAgiEvent` ile AYNI (`harf_agi_parity_test` kilitler).
@visibleForTesting
Map<String, Object?> harfAgiEventRow({
  required String? anonId,
  required int size,
  required String result,
  required int words,
  required int score,
  required int longest,
  required int totalWords,
  required int seconds,
  required bool newRecord,
}) =>
    {
      'anon_id': anonId,
      'size': size,
      'result': result,
      'words': words.clamp(0, 2000),
      'score': score.clamp(0, 20000),
      'longest': longest.clamp(0, 25),
      'total_words': totalWords.clamp(0, 5000),
      'seconds': seconds.clamp(0, 300),
      'new_record': newRecord,
      'source': kReleaseMode ? 'prod' : 'preview',
      'platform': currentPlatform,
      'app_version': appVersion,
    };
