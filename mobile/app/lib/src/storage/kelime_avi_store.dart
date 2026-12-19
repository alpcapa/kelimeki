// Kelime Avı cihaz deposu — web `src/utils/kelimeAviStore.ts` portu
// (ROADMAP #54, 12 Aralık 2026).
//
// Cihazda: rekor, son görülen cevaplar (tekrar olmasın) ve tanıtım penceresinin
// "bir daha gösterme" tercihi. Rekor GİRİŞLİ hesapta sunucuya da yazılır
// (ROADMAP #58, 19 Aralık 2026: `kelime_avi_stats`, `KelimeAviGateway`);
// "son görülen cevaplar" ve tanıtım tercihi YALNIZCA cihazda kalır. Misafirin
// rekoru cihazda kalır, girişte birleşir. Sahip alanı: [claimFor]. Tek JSON,
// tek anahtar.
// Okuma/yazma asla fırlatmaz: bozuk kayıt boş sayılır, ekran yine çalışır.
import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../util/kelime_avi.dart';

const String kKelimeAviStoreKey = 'kelime_avi_v1';

/// Misafirin sahip etiketi (web `KELIME_AVI_GUEST`) — hesap kimlikleri UUID.
const String kKelimeAviGuest = 'guest';

class KelimeAviLocal {
  final KelimeAviBest best;
  final List<String> recent;
  final bool introHidden;

  /// Rekorun SAHİBİ: hesap kimliği ya da [kKelimeAviGuest]; `null` = eski depo.
  final String? owner;
  const KelimeAviLocal(
      {this.best = kKelimeAviNoRecord,
      this.recent = const [],
      this.introHidden = false,
      this.owner});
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
        owner: j['owner'] is String && (j['owner'] as String).isNotEmpty
            ? j['owner'] as String
            : null,
      );
    } catch (_) {
      return const KelimeAviLocal();
    }
  }

  /// Yamayı birleştirip yazar; yazılamazsa bellekteki değerle sürer.
  Future<KelimeAviLocal> save(
      {KelimeAviBest? best,
      List<String>? recent,
      bool? introHidden,
      String? owner}) async {
    final cur = load();
    final next = KelimeAviLocal(
      best: best ?? cur.best,
      recent: recent ?? cur.recent,
      introHidden: introHidden ?? cur.introHidden,
      owner: owner ?? cur.owner,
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
            if (next.owner != null) 'owner': next.owner,
          }));
    } catch (_) {}
    return next;
  }

  /// Sunucu rekoruyla cihazı birleştirir: [kelimeAviIsBetter] sırasıyla İYİ
  /// olan kalır (web `mergeKelimeAviWithServer`).
  Future<KelimeAviLocal> mergeWithServer(KelimeAviBest server) {
    final l = load();
    return kelimeAviIsBetter(server, l.best)
        ? save(best: server)
        : Future.value(l);
  }

  /// Cihazdaki rekoru o anki oturuma bağlar — ekran ilk okumadan ÖNCE çağırır
  /// (web `claimKelimeAviFor` ile AYNI kural; `HamleAviStore.claimFor` ikizi).
  /// Sunucu rekoru yalnız İLERİ gittiğinden A'nın rekoru B'nin satırına
  /// yazılırsa GERİ ALINAMAZ.
  /// - Sahip aynı → dokunma.
  /// - Sahipsiz (eski) ya da misafir + girişli hesap → hesap BİR KEZ
  ///   sahiplenir, rekor korunur.
  /// - Başka hesabın deposu (ya da hesap + misafir) → rekor SIFIRLANIR
  ///   (sunucuda duruyor, geri girince gelir).
  /// - "Son görülen cevaplar" ve tanıtım tercihi cihaza ait, silinmez.
  ///
  /// Yazma beklenmez (önbellek eşzamanlı güncellenir). Dönüş: sıfırlandıysa true.
  bool claimFor(String? userId) {
    final want = (userId == null || userId.isEmpty) ? kKelimeAviGuest : userId;
    final l = load();
    if (l.owner == want) return false;
    final claimable = l.owner == null ||
        (l.owner == kKelimeAviGuest && want != kKelimeAviGuest);
    if (claimable) {
      unawaited(save(owner: want));
      return false;
    }
    unawaited(save(best: kKelimeAviNoRecord, owner: want));
    return true;
  }
}
