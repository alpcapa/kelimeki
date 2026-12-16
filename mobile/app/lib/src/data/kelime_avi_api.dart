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
