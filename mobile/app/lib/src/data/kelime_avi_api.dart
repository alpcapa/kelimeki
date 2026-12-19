// Kelime Avı sonuç ölçümü — web `src/lib/kelimeAviApi.ts` portu (15 Aralık 2026,
// ROADMAP #56). Tablo `kelime_avi_events` (migration 20261215085634).
//
// ⚠ Hesap kimliği ve CEVAP KELİMESİ YAZILMAZ (Gizlilik §6 (12)): yalnızca cihazın
// anonim kodu. "Girişli miydi" bayrağını sunucu kendisi koyar (`is_guest`
// varsayılanı `auth.uid() is null`). Telemetri asla akışı bozmaz; hata metni
// kullanıcıya GÖSTERİLMEDİĞİNDEN `friendlyErrorMessage` gerekmez.
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';
import '../util/kelime_avi.dart';
import '../util/platform.dart';

/// Sunucu kısıtı `streak_before <= 5000` (web `Math.min(5000, …)` ile aynı).
const int kKelimeAviMaxStreak = 5000;

abstract class KelimeAviGateway {
  /// [result]: `found` · `missed` · `left` · `pass`.
  Future<void> logEvent({
    required String? anonId,
    required String result,
    required int guesses,
    required int seconds,
    required int streakBefore,
  });

  /// Hesaba bağlı rekor (ROADMAP #58, migration 20261219093000; web
  /// `fetchKelimeAviRecord`). Hesapta rekor yoksa ya da hata/ağ yoksa `null`
  /// (cihaz değeri geçerli kalır).
  Future<KelimeAviBest?> fetchRecord();

  /// Cihaz rekorunu gönderir; sunucu yalnızca İLERİ götürür (web
  /// `reportKelimeAviRecord`). Seri 0 ise çağrı yapılmaz (`null`).
  Future<KelimeAviBest?> reportRecord(KelimeAviBest best);
}

class SupabaseKelimeAviGateway implements KelimeAviGateway {
  final SupabaseClient client;
  SupabaseKelimeAviGateway(this.client);

  @override
  Future<void> logEvent({
    required String? anonId,
    required String result,
    required int guesses,
    required int seconds,
    required int streakBefore,
  }) async {
    try {
      await client.from('kelime_avi_events').insert(kelimeAviEventRow(
            anonId: anonId,
            result: result,
            guesses: guesses,
            seconds: seconds,
            streakBefore: streakBefore,
          ));
    } catch (_) {
      // Telemetri akışı asla bozmaz.
    }
  }

  KelimeAviBest? _row(Object? data) {
    if (data is! List || data.isEmpty || data.first is! Map) return null;
    final r = data.first as Map;
    return KelimeAviBest(
      streak: (r['best_streak'] as num?)?.toInt() ?? 0,
      avgGuesses: (r['best_avg_guesses'] as num?)?.toDouble() ?? 0,
      seconds: (r['best_seconds'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  Future<KelimeAviBest?> fetchRecord() async {
    try {
      return _row(await client.rpc('kelime_avi_get'));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<KelimeAviBest?> reportRecord(KelimeAviBest best) async {
    if (best.streak <= 0) return null;
    try {
      return _row(await client.rpc('kelime_avi_report', params: {
        'p_streak': best.streak,
        'p_avg_guesses': best.avgGuesses,
        'p_seconds': best.seconds,
      }));
    } catch (_) {
      return null;
    }
  }
}

/// `kelime_avi_events` satırı — saf, Supabase'siz sınanabilir. Sütunlar web
/// `logKelimeAviEvent` ile AYNI (`kelime_avi_parity_test` kilitler).
@visibleForTesting
Map<String, Object?> kelimeAviEventRow({
  required String? anonId,
  required String result,
  required int guesses,
  required int seconds,
  required int streakBefore,
}) =>
    {
      'anon_id': anonId,
      'result': result,
      'guesses': guesses.clamp(0, 6),
      'seconds': seconds.clamp(0, 300),
      'streak_before': streakBefore.clamp(0, kKelimeAviMaxStreak),
      'source': kReleaseMode ? 'prod' : 'preview',
      'platform': currentPlatform,
      'app_version': appVersion,
    };
