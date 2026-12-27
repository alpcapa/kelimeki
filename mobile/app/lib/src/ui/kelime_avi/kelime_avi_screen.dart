// "Kelime Avı" ekranı — web `src/components/KelimeAvi.tsx` portu (ROADMAP #54,
// 12 Aralık 2026). 5 harfli gizli kelimeyi 6 hamlede ve 5 dakikada bul; bulursan
// seri +1, bulamazsan seri 0. Hamle Avı'nın kardeşi: aynı üst şerit/kart düzeni,
// aynı tanıtım penceresi + "bir daha gösterme". Kurallar `util/kelime_avi.dart`'ta;
// burada yalnızca çizim + akış.
//
// YALITIM (Hamle Avı/tanıtımla aynı): kayıt, bulut kaydı, `logGameStart`, `games`
// satırı, k-lig, istatistik, terk cezası ÇALIŞMAZ. Motora ve sunucuya DOKUNMAZ —
// rekor yalnızca cihazda (`KelimeAviStore`). Sunucu kaydı/sıralama ilk ölçümden
// sonra (ROADMAP #54).
//
// Sanal klavye BİLEREK özel (web ile aynı): sistem klavyesi hiç açılmaz; iPad'in
// fiziksel klavyesi de aynı yoldan girer (`kelimeAviKeyToLetter`).
import 'dart:async';
import 'dart:math' show Random, max;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kelimeki_core/kelimeki_core.dart';

import '../../data/auth_service.dart';
import '../../data/chat_api.dart';
import '../../data/feedback_api.dart';
import '../../data/friends_api.dart';
import '../../data/funnel_api.dart';
import '../../data/kelime_avi_api.dart';
import '../../data/games_api.dart';
import '../../data/meaning_entry.dart';
import '../../data/meaning_store.dart';
import '../../data/stats_api.dart';
import '../../storage/kelime_avi_store.dart';
import '../../util/kelime_avi.dart';
import '../auth/account_button.dart';
import '../game/dialog_shell.dart';
import '../game/fluid.dart';
import '../game/logo_mark.dart';
import '../game/meaning_modal.dart';
import '../game/modal_shell.dart';
import '../game/neo_button.dart';
import '../tap_target.dart';
import '../tokens.dart';

enum KelimeAviPhase { loading, intro, play, found, missed }

// Web `CELL_STYLE`/`KEY_STYLE`in gri tonları (tailwind'de adı yok, sabit yazılmış).
const Color _kNoCell = Color(0xFFC9D0DA);
const Color _kNoKeyText = Color(0xFF8A93A3);
const Color _kDelKey = Color(0xFFFDE8E8);

class KelimeAviScreen extends StatefulWidget {
  final Future<SetWordSource> words;
  final KelimeAviStore store;
  final VoidCallback onExit;
  final MeaningStore? meanings;
  final AuthService? auth;
  final StatsRepo? stats;
  final Future<GamesRepo>? games;
  final FeedbackRepo? feedback;
  final FriendsRepo? friends;
  final ChatRepo? chat;
  final Random? rng;

  /// Sonuç ölçümü (#56). `null` (Supabase yok/test) → ölçüm yok.
  final KelimeAviGateway? gateway;
  final Future<String?> Function()? anonId;

  const KelimeAviScreen({
    super.key,
    required this.words,
    required this.store,
    required this.onExit,
    this.meanings,
    this.auth,
    this.stats,
    this.games,
    this.feedback,
    this.friends,
    this.chat,
    this.rng,
    this.gateway,
    this.anonId,
  });

  @override
  State<KelimeAviScreen> createState() => _KelimeAviScreenState();
}

class _Guess {
  final String word;
  final List<KelimeAviLetter> res;
  const _Guess(this.word, this.res);
}

class _KelimeAviScreenState extends State<KelimeAviScreen> {
  KelimeAviPhase _phase = KelimeAviPhase.loading;
  SetWordSource? _words;
  List<String> _pool = const [];
  bool _loadError = false;
  KelimeAviRun _run = kKelimeAviNewRun;
  late KelimeAviBest _best = widget.store.load().best;
  late List<String> _recent = [...widget.store.load().recent];
  String _answer = '';
  List<_Guess> _guesses = const [];
  String _cur = '';
  Map<String, KelimeAviLetter> _keyStates = const {};
  int _remainingMs = kKelimeAviSeconds * 1000;
  String? _note;
  bool _leaveOpen = false;
  bool _passOpen = false;
  ({MeaningEntry? data, bool loading}) _meaning = (data: null, loading: false);
  late final Random _rng = widget.rng ?? Random();
  DateTime _endsAt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _ticker;
  Timer? _noteTimer;
  bool _alive = true;
  int _meaningToken = 0;
  // Ölçüm (#56): her tur için TEK sonuç olayı; yeni kelimede ve başlatmada sıfırlanır.
  bool _loggedRound = false;

  bool get _done =>
      _phase == KelimeAviPhase.found || _phase == KelimeAviPhase.missed;
  bool get _canType =>
      _phase == KelimeAviPhase.play && !_leaveOpen && !_passOpen;

  String? get _userId => widget.auth?.user?.id;

  @override
  void initState() {
    super.initState();
    // Cihaz rekoru bu oturuma bağlanır — `_best`in ilk okumasından ÖNCE
    // (ROADMAP #58; web `claimKelimeAviFor`). `late` alanlar tembel: ilk
    // erişim aşağıdaki `build`te, yani bu çağrıdan SONRA.
    widget.store.claimFor(_userId);
    unawaited(_load());
    unawaited(_syncRecord());
  }

  /// Hesaba bağlı rekor (ROADMAP #58): sunucu yavaşsa 2,5 sn sonra cihaz
  /// değeriyle devam edilir; cihaz sunucudan ilerideyse (çevrimdışı
  /// oynanmışsa) arka planda gönderilir. Misafirde hiçbir şey yapmaz.
  Future<void> _syncRecord() async {
    final g = widget.gateway;
    if (_userId == null || g == null) return;
    final server = await g.fetchRecord().timeout(
        const Duration(milliseconds: 2500),
        onTimeout: () => null);
    if (!_alive) return;
    final merged = server != null
        ? await widget.store.mergeWithServer(server)
        : widget.store.load();
    if (!_alive) return;
    setState(() => _best = merged.best);
    unawaited(g.reportRecord(merged.best));
  }

  @override
  void dispose() {
    _alive = false;
    _ticker?.cancel();
    _noteTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final words = await widget.words;
      if (!_alive) return;
      _words = words;
      _pool = kelimeAviBuildPool(words.pool);
      if (_pool.isEmpty) throw StateError('havuz boş');
      _loadNext(false);
    } catch (_) {
      if (_alive) setState(() => _loadError = true);
    }
  }

  /// Yeni cevap seçer ve tahtayı sıfırlar; [skipIntro] ise süre hemen başlar.
  void _loadNext(bool skipIntro) {
    final next = trUpper(kelimeAviPickAnswer(_pool, _recent, _rng.nextDouble));
    final all = [..._recent, trLower(next)];
    _recent = all.length > kKelimeAviRecentStored
        ? all.sublist(all.length - kKelimeAviRecentStored)
        : all;
    unawaited(widget.store.save(recent: _recent));
    _answer = next;
    _guesses = const [];
    _cur = '';
    _keyStates = const {};
    _note = null;
    _remainingMs = kKelimeAviSeconds * 1000;
    _meaningToken++;
    _meaning = (data: null, loading: false);
    _loggedRound = false;
    if (skipIntro) {
      _setPhase(KelimeAviPhase.play);
    } else {
      _setPhase(KelimeAviPhase.intro);
    }
  }

  void _setPhase(KelimeAviPhase p) {
    if (!_alive) return;
    setState(() => _phase = p);
    _syncTicker();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_alive || _phase != p) return;
      if (p == KelimeAviPhase.intro) unawaited(_showIntro());
      if (_done) unawaited(_fetchMeaning());
    });
  }

  // ── Geri sayım ─────────────────────────────────────────────────────────
  // Yalnızca 'play' evresinde ve hiçbir onay penceresi açık değilken akar;
  // durunca kalan süre saklanır, devam edince oradan sürer.
  void _syncTicker() {
    final running = _phase == KelimeAviPhase.play && !_leaveOpen && !_passOpen;
    if (running && _ticker == null) {
      _endsAt = clock.now().add(Duration(milliseconds: _remainingMs));
      _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final left = _endsAt.difference(clock.now()).inMilliseconds;
        if (left <= 0) {
          _ticker?.cancel();
          _ticker = null;
          setState(() => _remainingMs = 0);
          _finish(false, _guesses.length);
        } else {
          setState(() => _remainingMs = left);
        }
      });
    } else if (!running && _ticker != null) {
      _ticker!.cancel();
      _ticker = null;
    }
  }

  /// Turun sonucunu BİR KEZ ölç (web `logRound` ikizi). [seconds] geçen süre (sn).
  void _logRound(String result, int guessCount, int seconds, int streakBefore) {
    if (_loggedRound) return;
    _loggedRound = true;
    final g = widget.gateway;
    final anon = widget.anonId;
    if (g == null || anon == null) return;
    unawaited(() async {
      try {
        await g.logEvent(
          anonId: await anon(),
          result: result,
          guesses: guessCount,
          seconds: seconds,
          streakBefore: streakBefore,
        );
      } catch (_) {}
    }());
  }

  /// Süre AKARKEN (`_endsAt` kesin) geçen saniye; durmuşken [_pausedElapsed].
  int get _liveElapsed => (kKelimeAviSeconds -
          max(0, _endsAt.difference(clock.now()).inMilliseconds) / 1000)
      .round();
  int get _pausedElapsed =>
      (kKelimeAviSeconds - max(0, _remainingMs) / 1000).round();

  /// Kelime bitti: bulundu mu bulunamadı mı — seri/rekor güncellenir, cihaza yazılır.
  void _finish(bool found, int guessCount) {
    if (found) {
      final left = max(0, _endsAt.difference(clock.now()).inMilliseconds);
      final elapsed = kKelimeAviSeconds - left / 1000;
      _logRound('found', guessCount, elapsed.round(), _run.streak);
      final nextRun = kelimeAviOnFound(_run, guessCount, elapsed);
      final nextBest = kelimeAviBestAfter(_best, nextRun);
      final improved = !identical(nextBest, _best);
      _run = nextRun;
      _best = nextBest;
      unawaited(widget.store.save(best: nextBest));
      if (improved && _userId != null) {
        unawaited(widget.gateway?.reportRecord(nextBest));
      }
      _setPhase(KelimeAviPhase.found);
    } else {
      _logRound('missed', guessCount, _liveElapsed, _run.streak);
      _run = kelimeAviOnMissed();
      _setPhase(KelimeAviPhase.missed);
    }
  }

  Future<void> _fetchMeaning() async {
    final store = widget.meanings;
    final token = ++_meaningToken;
    final answer = _answer;
    if (store == null) {
      setState(() => _meaning = (data: null, loading: false));
      return;
    }
    setState(() => _meaning = (data: null, loading: true));
    MeaningEntry? data;
    try {
      data = await store.lookup(answer);
    } catch (_) {}
    if (!_alive || token != _meaningToken) return;
    setState(() => _meaning = (data: data, loading: false));
  }

  // ── Giriş ──────────────────────────────────────────────────────────────
  void _flash(String text) {
    setState(() => _note = text);
    _noteTimer?.cancel();
    _noteTimer = Timer(const Duration(milliseconds: 1800), () {
      if (_alive) setState(() => _note = null);
    });
  }

  void _typeLetter(String ch) {
    if (!_canType || _cur.length >= kKelimeAviLength) return;
    setState(() => _cur += ch);
  }

  void _backspace() {
    if (!_canType || _cur.isEmpty) return;
    setState(() => _cur = _cur.substring(0, _cur.length - 1));
  }

  void _submit() {
    if (!_canType) return;
    final words = _words;
    if (words == null) return;
    final problem = kelimeAviGuessProblem(_cur, words);
    if (problem != null) {
      _flash(problem);
      return;
    }
    final res = kelimeAviEvaluate(_cur, _answer);
    final next = [..._guesses, _Guess(_cur, res)];
    setState(() {
      _guesses = next;
      _keyStates = kelimeAviMergeKeyStates(_keyStates, _cur, res);
      _cur = '';
    });
    if (res.every((r) => r == KelimeAviLetter.ok)) {
      _finish(true, next.length);
    } else if (next.length >= kKelimeAviMaxGuesses) {
      _finish(false, next.length);
    }
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final kb = HardwareKeyboard.instance;
    if (kb.isControlPressed || kb.isMetaPressed || kb.isAltPressed) {
      return KeyEventResult.ignored;
    }
    if (e.logicalKey == LogicalKeyboardKey.enter) {
      _submit();
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.backspace) {
      _backspace();
      return KeyEventResult.handled;
    }
    final l = kelimeAviKeyToLetter(e.character);
    if (l == null) return KeyEventResult.ignored;
    _typeLetter(l);
    return KeyEventResult.handled;
  }

  // ── Çıkış / pas / tanıtım ──────────────────────────────────────────────
  Future<void> _handleExit() async {
    if (_phase == KelimeAviPhase.play && _run.streak > 0) {
      await _confirmLeave();
      return;
    }
    // Seri yokken onaysız çıkış: tur sürüyorsa 'left' (intro/sonuç çıkışı ölçülmez).
    if (_phase == KelimeAviPhase.play) {
      _logRound('left', _guesses.length, _liveElapsed, _run.streak);
    }
    widget.onExit();
  }

  Future<void> _confirmLeave() async {
    setState(() => _leaveOpen = true);
    _syncTicker();
    final leave = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x800F172A),
      builder: (ctx) => KDialogCard(
        title: const Text('Çıkmak istiyor musun?', style: kDialogTitleStyle),
        content: Text.rich(TextSpan(style: kDialogBodyStyle, children: [
          const TextSpan(text: 'Çıkarsan serin sıfırlanır (Seri: '),
          TextSpan(
              text: '${_run.streak}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(text: '). Rekorun (${_best.streak}) korunur.'),
        ])),
        actions: [
          kDialogButton(
              label: 'ÇIK',
              variant: NeoButtonVariant.accent,
              onPressed: () => Navigator.of(ctx).pop(true)),
          kDialogButton(
              label: 'DEVAM', onPressed: () => Navigator.of(ctx).pop(false)),
        ],
      ),
    );
    if (!_alive) return;
    if (leave == true) {
      // Çıkış seriyi sıfırlar; rekor zaten cihazda.
      _logRound('left', _guesses.length, _pausedElapsed, _run.streak);
      _run = kelimeAviOnMissed();
      widget.onExit();
      return;
    }
    setState(() => _leaveOpen = false);
    _syncTicker();
  }

  Future<void> _confirmPass() async {
    if (_phase != KelimeAviPhase.play || _run.passesLeft <= 0) return;
    setState(() => _passOpen = true);
    _syncTicker();
    final pass = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x800F172A),
      builder: (ctx) => KDialogCard(
        title: const Text('Pas geçilsin mi?', style: kDialogTitleStyle),
        content: Text.rich(TextSpan(style: kDialogBodyStyle, children: [
          const TextSpan(
              text: 'Kelime değişir, serin bozulmaz. Kalan pas hakkın: '),
          TextSpan(
              text: '${_run.passesLeft}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ])),
        actions: [
          kDialogButton(
              label: 'PAS',
              variant: NeoButtonVariant.orange,
              onPressed: () => Navigator.of(ctx).pop(true)),
          kDialogButton(
              label: 'VAZGEÇ', onPressed: () => Navigator.of(ctx).pop(false)),
        ],
      ),
    );
    if (!_alive) return;
    _passOpen = false;
    if (pass == true) {
      _logRound('pass', _guesses.length, _pausedElapsed, _run.streak);
      _run = kelimeAviOnPass(_run);
      _loadNext(true);
      return;
    }
    setState(() {});
    _syncTicker();
  }

  /// Web ile AYNI akış: ✕ / dışarı dokunma = Vazgeç. "Bir daha gösterme"
  /// işaretliyse madde listesi çıkmaz ama oyun da kendiliğinden BAŞLAMAZ
  /// (kısa Başla/Vazgeç kutusu).
  Future<void> _showIntro() async {
    final compact = widget.store.load().introHidden;
    var dontShow = false;
    final start = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => KModal(
          title: 'Kelime Avı',
          titleWidget: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('🔎', style: TextStyle(fontSize: 16)),
            SizedBox(width: 8),
            Text('Kelime Avı', style: kDialogTitleStyle),
          ]),
          onClose: () => Navigator.of(ctx).pop(false),
          child: Column(
            key: const ValueKey('kelime-avi-intro'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${kKelimeAviSeconds ~/ 60} dakikada ve $kKelimeAviMaxGuesses '
                'hamlede kelimeyi bul!',
                style: kDialogBodyStyle.copyWith(
                    fontFamily: 'SpaceGrotesk', fontWeight: FontWeight.bold),
              ),
              SizedBox(height: compact ? 12 : 8),
              if (!compact) ...[
                for (var i = 0; i < kKelimeAviIntroPoints.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 2),
                    child: i == 0
                        ? _colorLegendPoint()
                        : Text('•  ${kKelimeAviIntroPoints[i]}',
                            style: _introStyle),
                  ),
                const SizedBox(height: 12),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setLocal(() => dontShow = !dontShow),
                  child: Row(children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                          value: dontShow,
                          onChanged: (v) =>
                              setLocal(() => dontShow = v ?? false)),
                    ),
                    const SizedBox(width: 8),
                    const Text('Bir daha gösterme',
                        style: TextStyle(
                            fontSize: 12, fontFamily: 'SpaceGrotesk')),
                  ]),
                ),
                const SizedBox(height: 12),
              ],
              Row(children: [
                Expanded(
                    child: kDialogButton(
                        label: 'VAZGEÇ',
                        onPressed: () => Navigator.of(ctx).pop(false))),
                const SizedBox(width: 8),
                Expanded(
                    child: KeyedSubtree(
                        key: const ValueKey('kelime-avi-basla'),
                        child: kDialogButton(
                            label: 'BAŞLA',
                            variant: NeoButtonVariant.orange,
                            onPressed: () {
                              if (dontShow) {
                                unawaited(widget.store.save(introHidden: true));
                              }
                              Navigator.of(ctx).pop(true);
                            }))),
              ]),
            ],
          ),
        ),
      ),
    );
    if (!_alive || _phase != KelimeAviPhase.intro) return;
    if (start == true) {
      _remainingMs = kKelimeAviSeconds * 1000;
      _loggedRound = false;
      _setPhase(KelimeAviPhase.play);
      // Huni v2 `kelime_avi` (gizlilik (11)): cihaz başına ilk başlatma —
      // web `startPlaying` ikizi. Ölçüm düşse de oyun etkilenmez.
      funnel.kelimeAvi();
    } else {
      widget.onExit();
    }
  }

  static const TextStyle _introStyle =
      TextStyle(fontSize: 12, color: kMuted, fontFamily: 'SpaceGrotesk');

  /// Web `INTRO_POINTS[0]`: "Mavi" / "Turuncu" renkli, gerisi düz.
  Widget _colorLegendPoint() =>
      Text.rich(TextSpan(style: _introStyle, children: const [
        TextSpan(text: '•  '),
        TextSpan(
            text: 'Mavi',
            style: TextStyle(color: kAccent, fontWeight: FontWeight.bold)),
        TextSpan(text: ' - Harf doğru yerde. '),
        TextSpan(
            text: 'Turuncu',
            style: TextStyle(color: kOrange, fontWeight: FontWeight.bold)),
        TextSpan(text: ' - Harf başka yerde. Gri - Harf kelimede yok.'),
      ]));

  // ── Görünüm ────────────────────────────────────────────────────────────
  static String _fmt(int ms) {
    final s = ms <= 0 ? 0 : (ms / 1000).ceil();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  Widget _header(double w) {
    final logoHeight = fluidSize(w, 28, -5.33, 8.89, 36);
    final labelSize = fluidSize(w, 11, -21, 10, 13);
    final auth = widget.auth;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: TapTarget(
                key: const ValueKey('kelime-avi-logo'),
                minHeight: 36,
                alignment: Alignment.centerLeft,
                onTap: _handleExit,
                child: LogoMark(height: logoHeight),
              ),
            ),
          ),
          Text(
            '🔎 KELİME AVI',
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontFamily: 'SpaceMono',
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              fontSize: labelSize,
              height: 1,
              color: kText,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: auth == null
                  ? const SizedBox.shrink()
                  : AccountButton(
                      auth: auth,
                      stats: widget.stats,
                      games: widget.games,
                      feedback: widget.feedback,
                      friends: widget.friends,
                      chat: widget.chat,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniButton(String label, NeoButtonVariant v, VoidCallback? onTap,
      {Key? key}) {
    return TapTarget(
      key: key,
      minHeight: 36,
      minWidth: 36,
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.35 : 1,
        child: NeoButton(
          label: label,
          variant: v,
          fontSize: 10,
          letterSpacing: 0.5,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          onPressed: onTap,
        ),
      ),
    );
  }

  Widget _scoreCard() {
    final warn = _remainingMs <= kKelimeAviWarnSeconds * 1000;
    const small = TextStyle(
        fontFamily: 'SpaceMono', fontSize: 10, color: kMuted, height: 1.3);
    final canPass = _phase == KelimeAviPhase.play && _run.passesLeft > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Container(
          decoration: const BoxDecoration(color: kPanel),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: kBorder),
          ),
          child: IntrinsicHeight(
            child:
                Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: 5, color: kAccent),
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('SERİ', style: small),
                          Text('${_run.streak}',
                              key: const ValueKey('kelime-avi-seri'),
                              style: const TextStyle(
                                  fontFamily: 'SpaceMono',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  height: 1,
                                  color: kText)),
                          Text('Rekor ${_best.streak}', style: small),
                        ],
                      ),
                      // Dar ekran + büyük yazıda (320 pt @1,3) PAS+ÇIK ile birlikte
                      // sığmaz: süre kutusu küçülür, düzen taşmaz (Hamle Avı'nda PAS yok).
                      Flexible(
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('KALAN SÜRE', style: small),
                                Text(
                                  _fmt(_remainingMs),
                                  key: const ValueKey('kelime-avi-sure'),
                                  style: TextStyle(
                                    fontFamily: 'SpaceMono',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 34,
                                    height: 1,
                                    color: warn && _phase == KelimeAviPhase.play
                                        ? kRed
                                        : kText,
                                  ),
                                ),
                              ],
                            )),
                      ),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        // Pas ÇIK'ın yanında (kullanıcı kararı, 11 Ara 2026);
                        // kalan hak parantezde.
                        _miniButton(
                            'PAS (${_run.passesLeft})',
                            NeoButtonVariant.orange,
                            canPass ? _confirmPass : null,
                            key: const ValueKey('kelime-avi-pas')),
                        const SizedBox(width: 2),
                        _miniButton(
                            'ÇIK ✕', NeoButtonVariant.neutral, _handleExit,
                            key: const ValueKey('kelime-avi-cik')),
                      ]),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _cell(double size, String ch, KelimeAviLetter? state, bool active) {
    final bg = switch (state) {
      KelimeAviLetter.ok => kAccent,
      KelimeAviLetter.near => kOrange,
      KelimeAviLetter.no => _kNoCell,
      null => kPanel,
    };
    final fg = switch (state) {
      KelimeAviLetter.ok || KelimeAviLetter.near => Colors.white,
      KelimeAviLetter.no => kMuted,
      null => kText,
    };
    final border = switch (state) {
      KelimeAviLetter.ok => kAccent,
      KelimeAviLetter.near => kOrange,
      KelimeAviLetter.no => _kNoCell,
      null => active ? kAccent : kBorder,
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: active ? 2 : 1),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(ch,
            style: TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: fg)),
      ),
    );
  }

  /// Tahta genişliği: dikeyde web `max-w-[300px]`; YATAYDA yüksekliğe bağlı (web
  /// `landscape:max-w-[clamp(180px,calc((100dvh-440px)/1.2),300px)]` ikizi) — sabit kalan
  /// kısımlar ≈ 440, tahta yüksekliği ≈ 1,2 × genişlik; yoksa klavye ekran dışına taşar.
  static double _boardWidth(double width, Size screen, double height) {
    final cap = width < 300 ? width : 300.0;
    if (screen.width <= screen.height) return cap;
    final fit = ((height - 440) / 1.2).clamp(180.0, 300.0);
    return fit < cap ? fit : cap;
  }

  Widget _board(double boardW) {
    const gap = 7.0;
    final size = (boardW - gap * (kKelimeAviLength - 1)) / kKelimeAviLength;
    return SizedBox(
      key: const ValueKey('kelime-avi-tahta'),
      width: boardW,
      child: Column(
        children: [
          for (var r = 0; r < kKelimeAviMaxGuesses; r++) ...[
            if (r > 0) const SizedBox(height: gap),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var c = 0; c < kKelimeAviLength; c++)
                  () {
                    final guess = r < _guesses.length ? _guesses[r] : null;
                    final typing =
                        r == _guesses.length && _phase == KelimeAviPhase.play;
                    final letters = guess != null
                        ? guess.word.split('')
                        : (typing ? _cur.split('') : const <String>[]);
                    return _cell(
                      size,
                      c < letters.length ? letters[c] : '',
                      guess?.res[c],
                      typing && c == _cur.length,
                    );
                  }(),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _legend() {
    Widget item(Color c, String t) =>
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: c, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 4),
          Text(t,
              style: const TextStyle(
                  fontSize: 11, color: kMuted, fontFamily: 'SpaceGrotesk')),
        ]);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 4,
      children: [
        item(kAccent, 'Doğru yer'),
        item(kOrange, 'Başka yerde'),
        item(_kNoCell, 'Yok'),
      ],
    );
  }

  Widget _statusLine() {
    final Widget child;
    if (_note != null) {
      child = Text(_note!,
          style: const TextStyle(
              fontSize: 12, color: kRed, fontFamily: 'SpaceGrotesk'));
    } else if (_phase == KelimeAviPhase.play) {
      child = Text('${_guesses.length + 1}. hamle · $kKelimeAviLength harf gir',
          style: const TextStyle(
              fontSize: 12, color: kMuted, fontFamily: 'SpaceGrotesk'));
    } else {
      child = const SizedBox.shrink();
    }
    return SizedBox(
        height: 20,
        child: Center(key: const ValueKey('kelime-avi-durum'), child: child));
  }

  /// Sonuç: pencere YOK — satır (sonuç + SONRAKİ ›) ve anlam kartı tahta ile
  /// klavye arasında.
  Widget _result(double width) {
    final found = _phase == KelimeAviPhase.found;
    final boardW = width < 300 ? width : 300.0;
    final data = _meaning.data;
    return SizedBox(
      key: ValueKey('kelime-avi-sonuc-${found ? 'found' : 'missed'}'),
      width: boardW,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  found
                      ? 'Tebrikler! ${_guesses.length}. hamlede buldun 🎯'
                      : 'Bulamadın — serin sıfırlandı',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'SpaceGrotesk',
                      color: found ? kGreen : kRed),
                ),
              ),
              const SizedBox(width: 8),
              _miniButton(
                  'SONRAKİ ›', NeoButtonVariant.orange, () => _loadNext(true),
                  key: const ValueKey('kelime-avi-sonraki')),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('kelime-avi-anlam'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: kPanel,
              border: Border.all(color: kBorder),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(_answer,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              fontFamily: 'SpaceGrotesk',
                              color: kText)),
                      if (data?.pos != null) ...[
                        const SizedBox(width: 8),
                        Text(data!.pos!,
                            style: const TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: kMuted,
                                fontFamily: 'SpaceGrotesk')),
                      ],
                    ]),
                const SizedBox(height: 4),
                if (_meaning.loading)
                  const Text('Anlam yükleniyor…', style: _introStyle)
                else if (data != null && data.meanings.isNotEmpty) ...[
                  Text(data.meanings.join(' · '),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: kText,
                          fontFamily: 'SpaceGrotesk')),
                  GestureDetector(
                    onTap: _openMeaning,
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text('Tümünü gör ›',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: kAccent,
                              fontFamily: 'SpaceGrotesk')),
                    ),
                  ),
                ] else
                  const Text('Bu kelimenin anlamı bulunamadı.',
                      style: _introStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openMeaning() async {
    final store = widget.meanings;
    if (store == null) return;
    await showMeaningModal(context, store.lookup, [_answer],
        isUnavailable: () => store.unavailable);
  }

  Widget _keyboard() {
    // Alt sırada harf 2 pay, Sil/Gönder 3 pay alır (iç boşluk yok, kenarlar hizalı): harfler orta
    // sırayla AYNI genişlikte, Sil = Gönder. Web ikizi: KelimeAvi.tsx.
    Widget key(String l, {bool bottom = false}) {
      final st = _keyStates[l];
      final bg = switch (st) {
        KelimeAviLetter.ok => kAccent,
        KelimeAviLetter.near => kOrange,
        KelimeAviLetter.no => _kNoCell,
        null => kPanel,
      };
      final fg = switch (st) {
        KelimeAviLetter.ok || KelimeAviLetter.near => Colors.white,
        KelimeAviLetter.no => _kNoKeyText,
        null => kText,
      };
      return Flexible(
        flex: bottom ? 2 : 1,
        fit: bottom ? FlexFit.tight : FlexFit.loose,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: bottom ? double.infinity : 34),
          child: TapTarget(
            key: ValueKey('kelime-avi-tus-$l'),
            minWidth: 0,
            minHeight: 44,
            onTap: () => _typeLetter(l),
            child: Container(
              width: double.infinity,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: st == null ? kBorder : bg),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l,
                    style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: fg)),
              ),
            ),
          ),
        ),
      );
    }

    Widget special(Key k, String label, Widget face, Color bg, Color border,
            VoidCallback onTap) =>
        Expanded(
          flex: 3,
          child: Semantics(
            label: label,
            button: true,
            excludeSemantics: true,
            onTap: onTap,
            child: TapTarget(
              key: k,
              minWidth: 0,
              minHeight: 44,
              onTap: onTap,
              child: Container(
                width: double.infinity,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: border, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(fit: BoxFit.scaleDown, child: face),
                ),
              ),
            ),
          ),
        );

    Widget row(int i) {
      final bottom = i == 2;
      final keys = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (bottom) ...[
            special(
                const ValueKey('kelime-avi-sil'),
                'Sil',
                const CustomPaint(
                    size: Size(28, 22), painter: _BackspacePainter()),
                _kDelKey,
                kRed,
                _backspace),
            const SizedBox(width: 4),
          ],
          for (var k = 0; k < kKelimeAviKeyRows[i].length; k++) ...[
            if (k > 0) const SizedBox(width: 4),
            key(kKelimeAviKeyRows[i][k], bottom: bottom),
          ],
          if (bottom) ...[
            const SizedBox(width: 4),
            special(
                const ValueKey('kelime-avi-gonder'),
                'GÖNDER',
                const Text('GÖNDER',
                    style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontWeight: FontWeight.bold,
                        fontSize: 9,
                        color: Colors.white)),
                kOrange,
                kOrange,
                _submit),
          ],
        ],
      );
      if (!bottom) return keys;
      // 414 = 11 tuş × 34 + 10 aralık (orta sıranın en geniş hâli).
      return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 414), child: keys);
    }

    return Opacity(
      opacity: _phase == KelimeAviPhase.play ? 1 : 0.4,
      child: IgnorePointer(
        ignoring: _phase != KelimeAviPhase.play,
        child: Column(
          key: const ValueKey('kelime-avi-klavye'),
          children: [
            for (var i = 0; i < kKelimeAviKeyRows.length; i++) ...[
              if (i > 0) const SizedBox(height: 7),
              row(i),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (_loadError) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                      'Kelime listesi yüklenemedi. Bağlantını kontrol edip tekrar dene.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 14,
                          color: kText,
                          fontFamily: 'SpaceGrotesk')),
                  const SizedBox(height: 12),
                  _miniButton(
                      'GERİ DÖN', NeoButtonVariant.neutral, widget.onExit,
                      key: const ValueKey('kelime-avi-geri')),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleExit();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: IntrinsicHeight(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Column(
                          children: [
                            _header(w),
                            _scoreCard(),
                            const SizedBox(height: 12),
                            _board(_boardWidth(w - 24,
                                MediaQuery.sizeOf(context), c.maxHeight)),
                            if (_done) ...[
                              const SizedBox(height: 10),
                              _result(w - 24),
                            ] else ...[
                              const SizedBox(height: 8),
                              _statusLine(),
                              const SizedBox(height: 4),
                              _legend(),
                            ],
                            const Spacer(),
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(12, 16, 12, 16),
                              child: _keyboard(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sil ikonu: dolu etiket biçimi + beyaz ×. Web'deki SVG ile aynı koordinatlar (30×24).
class _BackspacePainter extends CustomPainter {
  const _BackspacePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 30, size.height / 24);
    final shape = Path()
      ..moveTo(9.5, 2)
      ..lineTo(27, 2)
      ..arcToPoint(const Offset(29, 4), radius: const Radius.circular(2))
      ..lineTo(29, 20)
      ..arcToPoint(const Offset(27, 22), radius: const Radius.circular(2))
      ..lineTo(9.5, 22)
      ..lineTo(1, 12)
      ..close();
    canvas.drawPath(shape, Paint()..color = kRed);
    final cross = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(14, 7.5), const Offset(23, 16.5), cross);
    canvas.drawLine(const Offset(23, 7.5), const Offset(14, 16.5), cross);
  }

  @override
  bool shouldRepaint(_BackspacePainter oldDelegate) => false;
}
