// Kelime Avı cihaz deposu — web `src/utils/kelimeAviStore.ts` portu
// (ROADMAP #54, 12 Aralık 2026).
//
// Yalnızca cihazda: rekor, son görülen cevaplar (tekrar olmasın) ve tanıtım
// penceresinin "bir daha gösterme" tercihi. Sunucuya GİTMEZ (web ilk sürüm;
// sıralama/sunucu kaydı kararı ilk ölçümden sonra). Tek JSON, tek anahtar.
// Okuma/yazma asla fırlatmaz: bozuk kayıt boş sayılır, ekran yine çalışır.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../util/kelime_avi.dart';

const String kKelimeAviStoreKey = 'kelime_avi_v1';

class KelimeAviLocal {
  final KelimeAviBest best;
  final List<String> recent;
  final bool introHidden;
  const KelimeAviLocal(
      {this.best = kKelimeAviNoRecord,
      this.recent = const [],
      this.introHidden = false});
}

double _num(Object? v) =>
    v is num && v.isFinite ? (v < 0 ? 0 : v.toDouble()) : 0;

class KelimeAviStore {
  final SharedPreferences prefs;
  KelimeAviStore(this.prefs);

  KelimeAviLocal load() {
    try {
      final raw = prefs.getString(kKelimeAviStoreKey);
      if (raw == null) return const KelimeAviLocal();
      final j = jsonDecode(raw) as Map<String, Object?>;
      final b = (j['best'] is Map ? j['best'] as Map : const {});
      final recent = j['recent'];
      return KelimeAviLocal(
        best: KelimeAviBest(
          streak: _num(b['streak']).floor(),
          avgGuesses: _num(b['avgGuesses']),
          seconds: _num(b['seconds']),
        ),
        recent: recent is List
            ? [
                for (final e in recent)
                  if (e is String) e
              ]
            : const [],
        introHidden: j['introHidden'] == true,
      );
    } catch (_) {
      return const KelimeAviLocal();
    }
  }

  /// Yamayı birleştirip yazar; yazılamazsa bellekteki değerle sürer.
  Future<KelimeAviLocal> save(
      {KelimeAviBest? best, List<String>? recent, bool? introHidden}) async {
    final cur = load();
    final next = KelimeAviLocal(
      best: best ?? cur.best,
      recent: recent ?? cur.recent,
      introHidden: introHidden ?? cur.introHidden,
    );
    try {
      await prefs.setString(
          kKelimeAviStoreKey,
          jsonEncode({
            'best': {
              'streak': next.best.streak,
              'avgGuesses': next.best.avgGuesses,
              'seconds': next.best.seconds,
            },
            'recent': next.recent,
            'introHidden': next.introHidden,
          }));
    } catch (_) {}
    return next;
  }
}
