// Hamle Avı cihaz deposu — web `src/utils/hamleAviStore.ts` portu.
//
// Cihazda tutulanlar: rekor + görülen bulmaca kimlikleri (misafirin TEK
// kaynağı, üyenin çevrimdışı tamponu) ve tanıtım penceresinin "bir daha
// gösterme" tercihi (YALNIZCA cihazda, sunucuya gitmez). Tek JSON, tek anahtar
// (FlagsStore'un "küçük sabit anahtarlı değerler" kuralına uyuyor). Okuma/yazma
// asla fırlatmaz: bozuk/okunamayan kayıt boş sayılır, ekran yine çalışır.
import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../util/hamle_avi.dart';

const String kHamleAviStoreKey = 'hamle_avi_v1';

/// Misafirin sahip etiketi (web `HAMLE_AVI_GUEST`) — hesap kimlikleri UUID.
const String kHamleAviGuest = 'guest';

class HamleAviLocal {
  final int best;
  final List<int> seen;

  /// ÇÖZÜLEN bulmaca kimlikleri — `seen`in alt kümesi (ROADMAP #51 ön adımı,
  /// 1.1.8; web `solved`). Sayı DEĞİL kimlik KÜMESİ: sunucu raporu
  /// çevrimdışı kuyruktan tekrar gelebildiğinden "+1" şişerdi, küme birleşimi
  /// tekrarda aynı sonucu verir.
  final List<int> solved;
  final bool introHidden;

  /// İlerlemenin (best/seen/solved) SAHİBİ: hesap kimliği ya da
  /// [kHamleAviGuest]; `null` = sahip alanından önce yazılmış (eski) depo.
  /// Bkz. [HamleAviStore.claimFor] (HA2-W7, 17 Ara 2026).
  final String? owner;
  const HamleAviLocal(
      {this.best = 0,
      this.seen = const [],
      this.solved = const [],
      this.introHidden = false,
      this.owner});

  HamleAviLocal copyWith(
          {int? best,
          List<int>? seen,
          List<int>? solved,
          bool? introHidden,
          String? owner}) =>
      HamleAviLocal(
        best: best ?? this.best,
        seen: seen ?? this.seen,
        solved: solved ?? this.solved,
        introHidden: introHidden ?? this.introHidden,
        owner: owner ?? this.owner,
      );
}

class HamleAviStore {
  final SharedPreferences prefs;
  HamleAviStore(this.prefs);

  HamleAviLocal load() {
    try {
      final raw = prefs.getString(kHamleAviStoreKey);
      if (raw == null) return const HamleAviLocal();
      final j = jsonDecode(raw) as Map<String, Object?>;
      final best = j['best'];
      final seen = j['seen'];
      final solved = j['solved'];
      return HamleAviLocal(
        best: best is num && best.isFinite ? best.toInt().clamp(0, 1 << 30) : 0,
        seen: seen is List
            ? [
                for (final e in seen)
                  if (e is int) e
              ]
            : const [],
        solved: solved is List
            ? [
                for (final e in solved)
                  if (e is int) e
              ]
            : const [],
        introHidden: j['introHidden'] == true,
        owner: j['owner'] is String && (j['owner'] as String).isNotEmpty
            ? j['owner'] as String
            : null,
      );
    } catch (_) {
      return const HamleAviLocal();
    }
  }

  /// Yamayı birleştirip yazar; yazılamazsa bellekteki değerle sürer.
  Future<HamleAviLocal> save(
      {int? best,
      List<int>? seen,
      List<int>? solved,
      bool? introHidden,
      String? owner}) async {
    final next = load().copyWith(
        best: best,
        seen: seen,
        solved: solved,
        introHidden: introHidden,
        owner: owner);
    try {
      await prefs.setString(
          kHamleAviStoreKey,
          jsonEncode({
            'best': next.best,
            'seen': next.seen,
            'solved': next.solved,
            'introHidden': next.introHidden,
            if (next.owner != null) 'owner': next.owner,
          }));
    } catch (_) {}
    return next;
  }

  /// Sunucu değerleriyle birleştirir (rekor: büyüğü, görülenler ve çözülenler:
  /// birleşim).
  Future<HamleAviLocal> mergeWithServer(
      int best, List<int> seen, List<int> solved) {
    final l = load();
    return save(
      best: l.best > best ? l.best : best,
      seen: hamleAviMergeSeen(l.seen, seen),
      solved: hamleAviMergeSeen(l.solved, solved),
    );
  }

  /// Cihazdaki ilerlemeyi o anki oturuma bağlar — ekran ilk okumadan ÖNCE
  /// çağırır (HA2-W7, 17 Ara 2026; web `claimHamleAviFor` ile AYNI kural).
  ///
  /// Depo hesaba bağlı değildi: aynı cihazda A'dan çıkıp B ile girince A'nın
  /// rekoru/görülen/çözülen kümesi açılışta B'nin SUNUCU satırına
  /// birleşiyordu (sunucu yalnız ileri gider, geri alınamaz; k-lig Hamle Avı
  /// sekmesi #51 açılınca sıralamayı bozar).
  ///
  /// - Sahip aynı → dokunma.
  /// - Sahipsiz (eski) ya da misafir deposu + girişli hesap → hesap BİR KEZ
  ///   sahiplenir, veri korunur (misafirin tek kaynağı cihaz).
  /// - Başka hesabın deposu (ya da hesap deposu + misafir) → ilerleme
  ///   SIFIRLANIR; o hesabın verisi sunucusunda, geri girince gelir.
  /// - `introHidden` cihaza ait, silinmez.
  ///
  /// Yazma beklenmez: `SharedPreferences` önbelleği eşzamanlı güncellenir,
  /// hemen ardından gelen [load] yeni değeri görür. Dönüş: sıfırlandıysa true.
  bool claimFor(String? userId) {
    final want = (userId == null || userId.isEmpty) ? kHamleAviGuest : userId;
    final l = load();
    if (l.owner == want) return false;
    final claimable = l.owner == null ||
        (l.owner == kHamleAviGuest && want != kHamleAviGuest);
    if (claimable) {
      unawaited(save(owner: want));
      return false;
    }
    unawaited(save(best: 0, seen: const [], solved: const [], owner: want));
    return true;
  }
}
