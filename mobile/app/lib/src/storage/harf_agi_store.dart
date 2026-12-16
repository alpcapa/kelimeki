// Harf Ağı cihaz deposu — web `src/utils/harfAgiStore.ts` portu (ROADMAP #57,
// 15 Aralık 2026).
//
// Yalnızca cihazda: her tahta boyunun rekoru, son seçilen boy ve tanıtım
// penceresinin "bir daha gösterme" tercihi. Sunucuya GİTMEZ. Tek JSON, tek
// anahtar; JSON biçimi web ile AYNI (`best: {"4": {...}, "5": {...}}`).
// Okuma/yazma asla fırlatmaz: bozuk kayıt boş sayılır, ekran yine çalışır.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../util/harf_agi.dart';

const String kHarfAgiStoreKey = 'harf_agi_v1';

class HarfAgiLocal {
  final Map<int, HarfAgiRecord> best;
  final int size;
  final bool introHidden;
  const HarfAgiLocal({
    this.best = const {4: kHarfAgiNoRecord, 5: kHarfAgiNoRecord},
    this.size = 4,
    this.introHidden = false,
  });
}

int _num(Object? v) => v is num && v.isFinite ? (v < 0 ? 0 : v.floor()) : 0;

HarfAgiRecord _rec(Object? v) {
  final m = v is Map ? v : const {};
  return HarfAgiRecord(
      score: _num(m['score']),
      words: _num(m['words']),
      longest: _num(m['longest']));
}

class HarfAgiStore {
  final SharedPreferences prefs;
  HarfAgiStore(this.prefs);

  HarfAgiLocal load() {
    try {
      final raw = prefs.getString(kHarfAgiStoreKey);
      if (raw == null) return const HarfAgiLocal();
      final j = jsonDecode(raw) as Map<String, Object?>;
      final b = j['best'] is Map ? j['best'] as Map : const {};
      return HarfAgiLocal(
        best: {4: _rec(b['4']), 5: _rec(b['5'])},
        size: j['size'] == 5 ? 5 : 4,
        introHidden: j['introHidden'] == true,
      );
    } catch (_) {
      return const HarfAgiLocal();
    }
  }

  /// Yamayı birleştirip yazar; yazılamazsa bellekteki değerle sürer.
  Future<HarfAgiLocal> save(
      {Map<int, HarfAgiRecord>? best, int? size, bool? introHidden}) async {
    final cur = load();
    final next = HarfAgiLocal(
      best: best ?? cur.best,
      size: size ?? cur.size,
      introHidden: introHidden ?? cur.introHidden,
    );
    try {
      await prefs.setString(
          kHarfAgiStoreKey,
          jsonEncode({
            'best': {
              for (final e in next.best.entries)
                '${e.key}': {
                  'score': e.value.score,
                  'words': e.value.words,
                  'longest': e.value.longest,
                },
            },
            'size': next.size,
            'introHidden': next.introHidden,
          }));
    } catch (_) {}
    return next;
  }
}
