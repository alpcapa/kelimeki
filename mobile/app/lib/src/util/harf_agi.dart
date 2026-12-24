// "Harf Ağı" saf mantığı — web `src/utils/harfAgi.ts` portu (ROADMAP #57,
// 15 Aralık 2026). `harf_agi_parity_test.dart` sabitleri, puan tablosunu,
// tanıtım maddelerini ve web doğrulayıcısının (`verify-harf-agi`) örnek
// tahtalarını bu dosyaya karşı kilitler.
//
// 4×4 ya da 5×5 harf tahtasında komşu (çapraz dahil) harfleri birleştirerek
// 5 dakikada kelime bul. Seri YOK: tur süre dolunca ya da BİTİR'e basılınca
// biter; rekor = o boyda bir turda alınan en iyi sonuç (puan → kelime → en uzun).
//
// ⚠ Motora DOKUNMAZ: yalnızca sözlüğü (`WordSource.pool`) ve torbanın harf
//   dağılımını (`tileData`) okur.
// ⚠ Sözlük KÜÇÜK harfli; tahta BÜYÜK harfli. Dönüşüm yalnızca `trUpper`.
import 'package:kelimeki_core/kelimeki_core.dart';

/// Tur süresi tahta boyuna göre (web `HARF_AGI_SECONDS`): 4×4 → 4 dk, 5×5 → 5 dk.
const Map<int, int> kHarfAgiSeconds = {4: 4 * 60, 5: 5 * 60};
const int kHarfAgiWarnSeconds = 30;
const List<int> kHarfAgiSizes = [4, 5];

/// En kısa geçerli kelime (kullanıcı kararı, 15 Ara 2026): 4×4'te 3, 5×5'te 4.
const Map<int, int> kHarfAgiMinLen = {4: 3, 5: 4};

/// Tahtadaki kelime sayısı bu aralıkta olmalı; değilse yeniden çekilir.
/// ⚠ Yayından sonra DEĞİŞTİRME — eski rekorlar karşılaştırılamaz olur.
const Map<int, (int, int)> kHarfAgiWordRange = {4: (40, 80), 5: (50, 100)};

/// Sonuçta gösterilen kaçırılan kelime sayısı (en uzunlar).
const int kHarfAgiMissedShown = 10;

/// Tanıtım penceresi maddeleri — web `introPoints`in DÜZ metni (üçüncü madde
/// web'de `<b>`lı ve sayıları sabitlerden gömüyor; port aynı cümleyi kurar).
List<String> harfAgiIntroPoints(int size) => [
      'Komşu harfleri (çapraz dahil) parmağınla birleştir, parmağını '
          'kaldırınca kelime gönderilir.',
      'Bir harf aynı kelimede bir kez kullanılır.',
      "En kısa kelime 4×4'te ${kHarfAgiMinLen[4]}, 5×5'te ${kHarfAgiMinLen[5]} "
          'harf. Uzun kelime çok puan: 8+ harf ${harfAgiWordPoints(8, size)} puan.',
      'Yalnızca sözlükteki kök hâller sayılır: "ev" olur, "evler" olmaz.',
      'k-lig puanını etkilemez.',
    ];

int _len(String w) => w.runes.length;

/// Puan tablosu: 3→1 · 4→1 · 5→2 · 6→3 · 7→5 · 8+→10. Kısa kelime 0.
int harfAgiWordPoints(int length, int size) {
  if (length < kHarfAgiMinLen[size]!) return 0;
  if (length >= 8) return 10;
  return const {3: 1, 4: 1, 5: 2, 6: 3, 7: 5}[length] ?? 0;
}

/// Torbanın jokersiz harfleri (98 taş), `tileData` sırasıyla.
final List<String> kHarfAgiBag = [
  for (final e in tileData.entries)
    if (e.key != '?')
      for (var i = 0; i < e.value.cnt; i++) e.key,
];

/// İki hücre komşu mu (yatay, dikey ya da çapraz; aynı hücre değil).
bool harfAgiIsAdjacent(int a, int b, int size) {
  if (a == b) return false;
  final dr = (a ~/ size - b ~/ size).abs();
  final dc = (a % size - b % size).abs();
  return dr <= 1 && dc <= 1;
}

/// Yol geçerli mi: hücreler tahtada, ardışıklar komşu, hiçbir hücre iki kez yok.
bool harfAgiIsValidPath(List<int> path, int size) {
  final seen = <int>{};
  for (var i = 0; i < path.length; i++) {
    final c = path[i];
    if (c < 0 || c >= size * size || seen.contains(c)) return false;
    if (i > 0 && !harfAgiIsAdjacent(path[i - 1], c, size)) return false;
    seen.add(c);
  }
  return true;
}

/// Sürüklemede parmak bir hücreye girdi: yola eklenir, bir önceki hücreye
/// dönüldüyse son hücre çıkar; komşu olmayan ya da zaten yoldaki hücre YOK SAYILIR.
List<int> harfAgiExtendPath(List<int> path, int cell, int size) {
  if (path.isEmpty) return [cell];
  final last = path.last;
  if (cell == last) return [...path];
  if (path.length > 1 && cell == path[path.length - 2]) {
    return path.sublist(0, path.length - 1);
  }
  if (path.contains(cell) || !harfAgiIsAdjacent(last, cell, size)) {
    return [...path];
  }
  return [...path, cell];
}

// ── Sözlük ağacı + çözücü ─────────────────────────────────────────────────
class _Node {
  final Map<String, _Node> next = {};
  bool word = false;
}

final Expando<_Node> _trieCache = Expando('harfAgiTrie');

/// Sözlükten (BÜYÜK harfe çevrilmiş) harf ağacı; aynı kaynak için bir kez
/// kurulur. 3'ten kısa ve 25'ten uzun kelimeler alınmaz (web ile aynı).
_Node _trieFor(WordSource words) {
  final cached = _trieCache[words];
  if (cached != null) return cached;
  final root = _Node();
  for (final w in words.pool) {
    final up = trUpper(w).split('');
    if (up.length < 3 || up.length > 25) continue;
    var n = root;
    for (final ch in up) {
      n = n.next.putIfAbsent(ch, _Node.new);
    }
    n.word = true;
  }
  _trieCache[words] = root;
  return root;
}

/// Ağacı önceden kurar (ekran yüklenirken; ilk tahta beklemesin).
void harfAgiWarm(WordSource words) => _trieFor(words);

/// Tahtadaki TÜM geçerli kelimeler (en kısa uzunluk uygulanmış, BÜYÜK harf).
Set<String> harfAgiSolveBoard(List<String> board, int size, WordSource words) {
  final root = _trieFor(words);
  final min = kHarfAgiMinLen[size]!;
  final found = <String>{};
  final used = List<bool>.filled(board.length, false);
  void dfs(int i, _Node node, String s) {
    final nx = node.next[board[i]];
    if (nx == null) return;
    final w = s + board[i];
    if (nx.word && _len(w) >= min) found.add(w);
    used[i] = true;
    final r = i ~/ size;
    final c = i % size;
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        final rr = r + dr;
        final cc = c + dc;
        if ((dr != 0 || dc != 0) &&
            rr >= 0 &&
            cc >= 0 &&
            rr < size &&
            cc < size &&
            !used[rr * size + cc]) {
          dfs(rr * size + cc, nx, w);
        }
      }
    }
    used[i] = false;
  }

  for (var i = 0; i < board.length; i++) {
    dfs(i, root, '');
  }
  return found;
}

/// Torbadan yerine koymadan `size²` harf çeker (Fisher–Yates'in ilk adımları).
List<String> harfAgiDrawBoard(int size, double Function() rng) {
  final bag = [...kHarfAgiBag];
  final n = size * size;
  for (var i = 0; i < n; i++) {
    final j = i + (rng() * (bag.length - i)).floor();
    final t = bag[i];
    bag[i] = bag[j];
    bag[j] = t;
  }
  return bag.sublist(0, n);
}

class HarfAgiBoard {
  final List<String> letters;
  final Set<String> solutions;

  /// Kaç çekilişte bulundu (ölçüm için).
  final int attempts;
  const HarfAgiBoard(this.letters, this.solutions, this.attempts);
}

/// Kelime sayısı `kHarfAgiWordRange` içinde olan bir tahta üretir;
/// [maxAttempts] dolarsa aralığa EN YAKIN tahta döner (oyun kilitlenmesin).
HarfAgiBoard harfAgiGenerateBoard(
    int size, WordSource words, double Function() rng,
    {int maxAttempts = 200}) {
  final (lo, hi) = kHarfAgiWordRange[size]!;
  HarfAgiBoard? best;
  var bestGap = 1 << 30;
  for (var a = 1; a <= maxAttempts; a++) {
    final letters = harfAgiDrawBoard(size, rng);
    final solutions = harfAgiSolveBoard(letters, size, words);
    final n = solutions.length;
    final gap = n < lo ? lo - n : (n > hi ? n - hi : 0);
    if (gap == 0) return HarfAgiBoard(letters, solutions, a);
    if (gap < bestGap) {
      bestGap = gap;
      best = HarfAgiBoard(letters, solutions, a);
    }
  }
  return best!;
}

enum HarfAgiResultKind { ok, short, unknown, repeat }

class HarfAgiResult {
  final HarfAgiResultKind kind;
  final String word;
  final int points;
  const HarfAgiResult(this.kind, this.word, [this.points = 0]);
}

/// Parmak kalktı: yoldan kelime kurulur ve sınanır. Yol GEÇERLİ olmalı.
HarfAgiResult harfAgiJudgeWord(List<String> board, List<int> path, int size,
    Set<String> solutions, List<String> found) {
  final word = path.map((i) => board[i]).join();
  if (_len(word) < kHarfAgiMinLen[size]!) {
    return HarfAgiResult(HarfAgiResultKind.short, word);
  }
  if (!solutions.contains(word)) {
    return HarfAgiResult(HarfAgiResultKind.unknown, word);
  }
  if (found.contains(word)) {
    return HarfAgiResult(HarfAgiResultKind.repeat, word);
  }
  return HarfAgiResult(
      HarfAgiResultKind.ok, word, harfAgiWordPoints(_len(word), size));
}

/// Kaçırılanlar: en uzun önce, eşitlikte Türkçe alfabe sırası; ilk [limit].
List<String> harfAgiMissedWords(Set<String> solutions, List<String> found,
    [int limit = kHarfAgiMissedShown]) {
  final f = found.toSet();
  final list = [
    for (final w in solutions)
      if (!f.contains(w)) w
  ];
  // Dart `sort` kararlı değil; anahtar tam (uzunluk + trCompare) olduğundan
  // eşit iki ayrı kelime yok, sıra yine belirli.
  list.sort((a, b) {
    final d = _len(b) - _len(a);
    return d != 0 ? d : trCompare(a, b);
  });
  return list.length > limit ? list.sublist(0, limit) : list;
}

// ── Rekor ───────────────────────────────────────────────────────────────
class HarfAgiRecord {
  final int score;
  final int words;

  /// En uzun bulunan kelimenin harf sayısı.
  final int longest;
  const HarfAgiRecord({this.score = 0, this.words = 0, this.longest = 0});

  @override
  bool operator ==(Object other) =>
      other is HarfAgiRecord &&
      other.score == score &&
      other.words == words &&
      other.longest == longest;

  @override
  int get hashCode => Object.hash(score, words, longest);

  @override
  String toString() => 'HarfAgiRecord($score, $words, $longest)';
}

const HarfAgiRecord kHarfAgiNoRecord = HarfAgiRecord();

HarfAgiRecord harfAgiRecordOf(List<String> found, int size) {
  var score = 0;
  var longest = 0;
  for (final w in found) {
    final n = _len(w);
    score += harfAgiWordPoints(n, size);
    if (n > longest) longest = n;
  }
  return HarfAgiRecord(score: score, words: found.length, longest: longest);
}

/// Rekor sırası (kullanıcı kararı, 15 Ara 2026): puan → kelime → en uzun.
bool harfAgiIsBetterRecord(HarfAgiRecord a, HarfAgiRecord b) {
  if (a.score != b.score) return a.score > b.score;
  if (a.words != b.words) return a.words > b.words;
  return a.longest > b.longest;
}
