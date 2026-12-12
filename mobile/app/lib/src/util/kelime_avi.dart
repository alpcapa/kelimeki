// "Kelime Avı" saf mantığı — web `src/utils/kelimeAvi.ts` portu (ROADMAP #54,
// 12 Aralık 2026). `kelime_avi_parity_test.dart` sabitleri, klavye satırlarını,
// tanıtım maddelerini ve davranışı web kaynağıyla kilitler.
//
// Motora DOKUNMAZ: yeni action/alan yok; yalnızca sözlüğü (`WordSource`) okur.
// Kelime listesi KÜÇÜK harfli saklanır; ekran/karşılaştırma için
// `trUpper`/`trLower` (native `toUpperCase` i/İ ve ı/I'yı bozar).
import 'package:kelimeki_core/kelimeki_core.dart';

const int kKelimeAviSeconds = 5 * 60;
const int kKelimeAviWarnSeconds = 30;
const int kKelimeAviLength = 5;
const int kKelimeAviMaxGuesses = 6;

/// Her SERİDE 2 pas (pas seriyi bitirmez, seriye sayılmaz); seri bitince yeniden 2.
const int kKelimeAviPasses = 2;

/// Üst üste aynı kelime gelmesin: son N cevap havuz dışı tutulur.
const int kKelimeAviRecent = 50;

/// Cihazda tutulan son-görülen cevap listesinin uzunluğu (web `.slice(-100)`).
const int kKelimeAviRecentStored = 100;

/// 29 harfli Türkçe Q klavye: 10 + 11 + 8 (alt satırın başına Sil, sonuna
/// Gönder ekranda eklenir).
const List<List<String>> kKelimeAviKeyRows = [
  ['E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', 'Ğ', 'Ü'],
  ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'Ş', 'İ'],
  ['Z', 'C', 'V', 'B', 'N', 'M', 'Ö', 'Ç'],
];

final Set<String> kKelimeAviLetters = {
  for (final row in kKelimeAviKeyRows) ...row,
};

/// Tanıtım penceresindeki maddeler — web `INTRO_POINTS`ın DÜZ metni
/// (web ilkini `<b>` ile renklendiriyor; port aynı cümleyi parçalı çiziyor).
const List<String> kKelimeAviIntroPoints = [
  'Mavi - Harf doğru yerde. Turuncu - Harf başka yerde. Gri - Harf kelimede yok.',
  'Bulursan seri uzar, bilemezsen seri biter.',
  'Her seride 2 pas hakkın var; pas seriyi bozmaz.',
  'k-lig puanını etkilemez.',
];

enum KelimeAviLetter { ok, near, no }

/// Web `RANK`: no 0 < near 1 < ok 2. ⚠ Enum SIRASI (ok, near, no) bunun TERSİ —
/// `index` karşılaştırması klavyeyi tersine boyar.
int _rank(KelimeAviLetter l) => switch (l) {
      KelimeAviLetter.no => 0,
      KelimeAviLetter.near => 1,
      KelimeAviLetter.ok => 2,
    };

/// Cevap havuzu = sözlükteki 5 harflilerin TAMAMI (kullanıcı kararı,
/// 11 Ara 2026: hiçbiri çıkarılmaz).
List<String> kelimeAviBuildPool(Iterable<String> words) => [
      for (final w in words)
        if (w.length == kKelimeAviLength) w
    ];

/// Düz rastgele; son [kKelimeAviRecent] cevap hariç. [rng] 0..1.
String kelimeAviPickAnswer(
    List<String> pool, List<String> recent, double Function() rng) {
  final tail = recent.length > kKelimeAviRecent
      ? recent.sublist(recent.length - kKelimeAviRecent)
      : recent;
  final skip = tail.toSet();
  var candidates = [
    for (final w in pool)
      if (!skip.contains(w)) w
  ];
  if (candidates.isEmpty) candidates = pool.toList();
  final i = (rng() * candidates.length).floor();
  return candidates[i < candidates.length ? i : candidates.length - 1];
}

/// Tahmini cevaba göre boyar (iki geçiş: önce doğru yerler, sonra kalan
/// harflerden "başka yerde"). Tekrarlayan harfte fazladan turuncu verilmez.
/// İkisi de BÜYÜK harf ve aynı uzunlukta olmalı.
List<KelimeAviLetter> kelimeAviEvaluate(String guess, String answer) {
  final g = guess.split('');
  final a = answer.split('');
  final res = List<KelimeAviLetter>.filled(g.length, KelimeAviLetter.no);
  final left = <String, int>{};
  for (var i = 0; i < a.length; i++) {
    if (i < g.length && g[i] == a[i]) {
      res[i] = KelimeAviLetter.ok;
    } else {
      left[a[i]] = (left[a[i]] ?? 0) + 1;
    }
  }
  for (var i = 0; i < g.length; i++) {
    if (res[i] == KelimeAviLetter.ok) continue;
    final n = left[g[i]] ?? 0;
    if (n > 0) {
      res[i] = KelimeAviLetter.near;
      left[g[i]] = n - 1;
    }
  }
  return res;
}

/// Klavye renkleri: bir harf hiçbir zaman daha zayıf duruma düşmez
/// (ok > near > no).
Map<String, KelimeAviLetter> kelimeAviMergeKeyStates(
    Map<String, KelimeAviLetter> prev,
    String guess,
    List<KelimeAviLetter> result) {
  final next = {...prev};
  final chars = guess.split('');
  for (var i = 0; i < chars.length; i++) {
    final cur = next[chars[i]];
    if (cur == null || _rank(result[i]) > _rank(cur)) {
      next[chars[i]] = result[i];
    }
  }
  return next;
}

/// Tahmin geçerli mi: 5 harf, hepsi 29 harften biri, sözlükte var. Hata
/// metni Türkçe, yoksa null.
String? kelimeAviGuessProblem(String guess, WordSource words) {
  final g = guess.split('');
  if (g.length < kKelimeAviLength) return 'Kelime 5 harfli olmalı';
  if (!g.every(kKelimeAviLetters.contains)) return 'Geçersiz harf';
  if (!words.contains(trLower(guess))) return 'Sözlükte yok';
  return null;
}

/// Fiziksel klavyeden gelen tek karakteri harfe çevirir (i→İ, ı→I); harf
/// değilse null.
String? kelimeAviKeyToLetter(String? key) {
  if (key == null || key.runes.length != 1) return null;
  final up = trUpper(key);
  return kKelimeAviLetters.contains(up) ? up : null;
}

// ── Seri / rekor / pas ──────────────────────────────────────────────────────
class KelimeAviRun {
  /// Üst üste bulunan kelime sayısı.
  final int streak;

  /// Seri içindeki tahmin toplamı (ortalama = guessSum / streak).
  final int guessSum;

  /// Seri içindeki toplam süre (sn).
  final double secondsSum;
  final int passesLeft;
  const KelimeAviRun(
      {this.streak = 0,
      this.guessSum = 0,
      this.secondsSum = 0,
      this.passesLeft = kKelimeAviPasses});
}

const KelimeAviRun kKelimeAviNewRun = KelimeAviRun();

KelimeAviRun kelimeAviOnFound(KelimeAviRun run, int guesses, double seconds) =>
    KelimeAviRun(
      streak: run.streak + 1,
      guessSum: run.guessSum + guesses,
      secondsSum: run.secondsSum + (seconds < 0 ? 0 : seconds),
      passesLeft: run.passesLeft,
    );

/// Bulamama / süre bitti / çıkış: seri sıfırlanır, pas hakkı yenilenir.
KelimeAviRun kelimeAviOnMissed() => kKelimeAviNewRun;

/// Pas: seriyi bozmaz, seriye sayılmaz; hak yoksa aynı durum döner.
KelimeAviRun kelimeAviOnPass(KelimeAviRun run) => run.passesLeft > 0
    ? KelimeAviRun(
        streak: run.streak,
        guessSum: run.guessSum,
        secondsSum: run.secondsSum,
        passesLeft: run.passesLeft - 1)
    : run;

class KelimeAviBest {
  final int streak;

  /// Seri içi ortalama tahmin (düşük iyi); seri 0 ise 0.
  final double avgGuesses;

  /// Seri içi toplam süre sn (düşük iyi).
  final double seconds;
  const KelimeAviBest({this.streak = 0, this.avgGuesses = 0, this.seconds = 0});
}

const KelimeAviBest kKelimeAviNoRecord = KelimeAviBest();

KelimeAviBest kelimeAviRecordOf(KelimeAviRun run) => KelimeAviBest(
      streak: run.streak,
      avgGuesses: run.streak > 0 ? run.guessSum / run.streak : 0,
      seconds: run.secondsSum,
    );

/// Rekor sırası (kullanıcı kararı, 11 Ara 2026): en uzun seri → eşitlikte
/// seri içi tahmin ortalaması (düşük) → o da eşitse toplam süre (düşük).
/// [a], [b]den İYİ mi.
bool kelimeAviIsBetter(KelimeAviBest a, KelimeAviBest b) {
  if (a.streak != b.streak) return a.streak > b.streak;
  if (a.streak == 0) return false;
  if (a.avgGuesses != b.avgGuesses) return a.avgGuesses < b.avgGuesses;
  return a.seconds < b.seconds;
}

/// Seri ilerledikçe rekor güncellenir (her bulunan kelimeden sonra çağrılır).
KelimeAviBest kelimeAviBestAfter(KelimeAviBest best, KelimeAviRun run) {
  final cand = kelimeAviRecordOf(run);
  return kelimeAviIsBetter(cand, best) ? cand : best;
}
