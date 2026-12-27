// Harf Ağı cihaz deposu — web `src/utils/harfAgiStore.ts` portu (ROADMAP #57,
// 15 Aralık 2026).
//
// Cihazda: her tahta boyunun rekoru, son seçilen boy ve tanıtım penceresinin
// "bir daha gösterme" tercihi. Rekor GİRİŞLİ hesapta sunucuya da yazılır
// (ROADMAP #58, 19 Aralık 2026: `harf_agi_stats`, `HarfAgiGateway`); misafirin
// rekoru yalnızca cihazda kalır, girişte birleşir. Sahip alanı: [claimFor].
// Tek JSON, tek anahtar; JSON biçimi web ile AYNI (`best: {"4": {...}, "5":
// {...}}`).
// Okuma/yazma asla fırlatmaz: bozuk kayıt boş sayılır, ekran yine çalışır.
import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../util/harf_agi.dart';

const String kHarfAgiStoreKey = 'harf_agi_v1';

/// Misafirin sahip etiketi (web `HARF_AGI_GUEST`) — hesap kimlikleri UUID.
const String kHarfAgiGuest = 'guest';

class HarfAgiLocal {
  final Map<int, HarfAgiRecord> best;
  final int size;
  final bool introHidden;

  /// Rekorların SAHİBİ: hesap kimliği ya da [kHarfAgiGuest]; `null` = sahip
  /// alanından önce yazılmış (eski) depo. Bkz. [HarfAgiStore.claimFor].
  final String? owner;
  const HarfAgiLocal({
    this.best = const {4: kHarfAgiNoRecord, 5: kHarfAgiNoRecord},
    this.size = 4,
    this.introHidden = false,
    this.owner,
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
        owner: j['owner'] is String && (j['owner'] as String).isNotEmpty
            ? j['owner'] as String
            : null,
      );
    } catch (_) {
      return const HarfAgiLocal();
    }
  }

  /// Yamayı birleştirip yazar; yazılamazsa bellekteki değerle sürer.
  Future<HarfAgiLocal> save(
      {Map<int, HarfAgiRecord>? best,
      int? size,
      bool? introHidden,
      String? owner}) async {
    final cur = load();
    final next = HarfAgiLocal(
      best: best ?? cur.best,
      size: size ?? cur.size,
      introHidden: introHidden ?? cur.introHidden,
      owner: owner ?? cur.owner,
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
            if (next.owner != null) 'owner': next.owner,
          }));
    } catch (_) {}
    return next;
  }

  /// Sunucu rekorlarıyla cihazı birleştirir: her boyda [harfAgiIsBetterRecord]
  /// sırasıyla İYİ olan kalır (web `mergeHarfAgiWithServer`).
  Future<HarfAgiLocal> mergeWithServer(Map<int, HarfAgiRecord> server) {
    final l = load();
    HarfAgiRecord pick(int s) {
      final srv = server[s] ?? kHarfAgiNoRecord;
      final loc = l.best[s] ?? kHarfAgiNoRecord;
      return harfAgiIsBetterRecord(srv, loc) ? srv : loc;
    }

    return save(best: {4: pick(4), 5: pick(5)});
  }

  /// Cihazdaki rekorları o anki oturuma bağlar — ekran ilk okumadan ÖNCE
  /// çağırır (web `claimHarfAgiFor` ile AYNI kural; `HamleAviStore.claimFor`
  /// ikizi, HA2-W7).
  ///
  /// Sunucu rekoru yalnız İLERİ gider: aynı cihazda A'dan çıkıp B girince A'nın
  /// rekoru B'nin satırına birleşirse GERİ ALINAMAZ.
  /// - Sahip aynı → dokunma.
  /// - Sahipsiz (eski) ya da misafir deposu + girişli hesap → hesap BİR KEZ
  ///   sahiplenir, rekor korunur (misafirin tek kaynağı cihaz).
  /// - Başka hesabın deposu (ya da hesap deposu + misafir) → rekorlar
  ///   SIFIRLANIR; o hesabın rekoru sunucusunda, geri girince gelir.
  /// - Boy ve tanıtım tercihi cihaza ait, silinmez.
  ///
  /// Yazma beklenmez: `SharedPreferences` önbelleği eşzamanlı güncellenir,
  /// hemen ardından gelen [load] yeni değeri görür. Dönüş: sıfırlandıysa true.
  bool claimFor(String? userId) {
    final want = (userId == null || userId.isEmpty) ? kHarfAgiGuest : userId;
    final l = load();
    if (l.owner == want) return false;
    final claimable =
        l.owner == null || (l.owner == kHarfAgiGuest && want != kHarfAgiGuest);
    if (claimable) {
      unawaited(save(owner: want));
      return false;
    }
    unawaited(save(
        best: const {4: kHarfAgiNoRecord, 5: kHarfAgiNoRecord}, owner: want));
    return true;
  }
}
