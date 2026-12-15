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
}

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
