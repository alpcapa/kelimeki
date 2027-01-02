// "Harf Ağı" ekranı — web `src/components/HarfAgi.tsx` portu (ROADMAP #57,
// 15 Aralık 2026). 4×4 ya da 5×5 harf tahtasında komşu harfleri sürükleyerek
// süre dolmadan kelime bul (4×4: 4 dk, 5×5: 5 dk). Kelime Avı'nın kardeşi: aynı üst şerit/kart düzeni,
// aynı tanıtım penceresi + "bir daha gösterme" (boy seçici kısa pencerede de
// var). Kurallar `util/harf_agi.dart`'ta; burada yalnızca çizim + akış.
//
// YALITIM (Hamle/Kelime Avı ve tanıtımla aynı): kayıt, bulut kaydı,
// `logGameStart`, `games` satırı, k-lig, istatistik, `funnel_events`, terk
// cezası ÇALIŞMAZ. Motora ve sunucuya DOKUNMAZ — rekor yalnızca cihazda.
//
// Sayfa web gibi KAYMAZ (`h-[100dvh] overflow-hidden`): tahtadaki sürükleme bir
// dış kaydırıcıyla jest yarışına girmesin diye. Sürükleme `Listener` ile (jest
// arenası YOK, ilk dokunuşta yol başlar); kaydırılan tek şey kelime kutusu.
import 'dart:async';
import 'dart:math' show Random, min, sqrt;

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:kelimeki_core/kelimeki_core.dart';

import '../../data/auth_service.dart';
import '../../data/chat_api.dart';
import '../../data/feedback_api.dart';
import '../../data/friends_api.dart';
import '../../data/games_api.dart';
import '../../data/harf_agi_api.dart';
import '../../data/meaning_store.dart';
import '../../data/stats_api.dart';
import '../../storage/harf_agi_store.dart';
import '../../util/harf_agi.dart';
import '../auth/account_button.dart';
import '../game/dialog_shell.dart';
import '../game/fluid.dart';
import '../game/logo_mark.dart';
import '../game/meaning_modal.dart';
import '../game/modal_shell.dart';
import '../game/neo_button.dart';
import '../tap_target.dart';
import '../text_scale.dart';
import '../tokens.dart';

enum HarfAgiPhase { loading, intro, play, done }

enum _Tone { ok, bad, info }

// Web tailwind `tile-bg` / `tile-border` (beyaz zemin + soluk gri çerçeve).
const Color _kTileBorder = Color(0xFFC7D0DC);

class HarfAgiScreen extends StatefulWidget {
  final Future<SetWordSource> words;
  final HarfAgiStore store;
  final VoidCallback onExit;
  final MeaningStore? meanings;
  final AuthService? auth;
  final StatsRepo? stats;
  final Future<GamesRepo>? games;
  final FeedbackRepo? feedback;
  final FriendsRepo? friends;
  final ChatRepo? chat;
  final Random? rng;

  /// Sonuç ölçümü (#57). `null` (Supabase yok/test) → ölçüm yok.
  final HarfAgiGateway? gateway;
  final Future<String?> Function()? anonId;

  const HarfAgiScreen({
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
  State<HarfAgiScreen> createState() => _HarfAgiScreenState();
}

class _HarfAgiScreenState extends State<HarfAgiScreen> {
  HarfAgiPhase _phase = HarfAgiPhase.loading;
  SetWordSource? _words;
  bool _loadError = false;
  late int _size = widget.store.load().size;
  late Map<int, HarfAgiRecord> _best = {...widget.store.load().best};
  List<String> _letters = const [];
  Set<String> _solutions = const {};
  List<String> _found = const [];
  List<int> _path = const [];
  List<int> _bad = const [];
  late int _remainingMs = kHarfAgiSeconds[_size]! * 1000;
  ({String text, _Tone tone})? _note;
  bool _leaveOpen = false;
  bool _finishOpen = false;
  bool _endByTime = true;
  bool _newRecord = false;
  bool _dragging = false;

  /// Kelimeyi çizen TEK parmak (HA2-B3, 17 Ara 2026): öteki işaretçiler yok
  /// sayılır. Yoksa ikinci parmağın hareketi yolu bozar, kalkması kelimeyi
  /// erken gönderir. Web ikizi `HarfAgi.tsx` `pointerRef`.
  int? _pointer;
  late final Random _rng = widget.rng ?? Random();
  DateTime _endsAt = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _ticker;
  Timer? _noteTimer;
  Timer? _badTimer;
  bool _alive = true;
  // Ölçüm (#57): her tur için TEK sonuç olayı; bayrak her turun başında sıfırlanır.
  bool _loggedRound = false;
  final ScrollController _listScroll = ScrollController();

  /// En son bulunan kelime — kutu ona kayar.
  final GlobalKey _newestKey = GlobalKey();

  bool get _canPlay =>
      _phase == HarfAgiPhase.play && !_leaveOpen && !_finishOpen;

  String? get _userId => widget.auth?.user?.id;

  @override
  void initState() {
    super.initState();
    // Cihaz rekorları bu oturuma bağlanır — `_best`in ilk okumasından ÖNCE
    // (ROADMAP #58; web `claimHarfAgiFor`). `late` alanlar tembel: ilk erişim
    // aşağıdaki `build`te, yani bu çağrıdan SONRA.
    widget.store.claimFor(_userId);
    unawaited(_load());
    unawaited(_syncRecords());
  }

  /// Hesaba bağlı rekor (ROADMAP #58): sunucu yavaşsa 2,5 sn sonra cihaz
  /// değeriyle devam edilir; cihaz sunucudan ilerideyse (çevrimdışı
  /// oynanmışsa) arka planda gönderilir. Misafirde hiçbir şey yapmaz.
  Future<void> _syncRecords() async {
    final g = widget.gateway;
    if (_userId == null || g == null) return;
    final server = await g
        .fetchRecords()
        .timeout(const Duration(milliseconds: 2500), onTimeout: () => null);
    if (!_alive) return;
    final merged = server != null
        ? await widget.store.mergeWithServer(server)
        : widget.store.load();
    if (!_alive) return;
    setState(() => _best = {...merged.best});
    unawaited(g.reportRecords(merged.best));
  }

  @override
  void dispose() {
    _alive = false;
    _ticker?.cancel();
    _noteTimer?.cancel();
    _badTimer?.cancel();
    _listScroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final words = await widget.words;
      if (!_alive) return;
      _words = words;
      harfAgiWarm(words);
      _setPhase(HarfAgiPhase.intro);
    } catch (_) {
      if (_alive) setState(() => _loadError = true);
    }
  }

  void _setPhase(HarfAgiPhase p) {
    if (!_alive) return;
    setState(() => _phase = p);
    _syncTicker();
    if (p == HarfAgiPhase.intro) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_alive && _phase == HarfAgiPhase.intro) unawaited(_showIntro());
      });
    }
  }

  /// Yeni tahta üretir ve süreyi başlatır (üretim ms düzeyinde).
  void _startRound(int size) {
    final words = _words;
    if (words == null) return;
    final g = harfAgiGenerateBoard(size, words, _rng.nextDouble);
    _ticker?.cancel();
    _ticker = null;
    setState(() {
      _size = size;
      _letters = g.letters;
      _solutions = g.solutions;
      _found = const [];
      _path = const [];
      _bad = const [];
      _note = null;
      _newRecord = false;
      _remainingMs = kHarfAgiSeconds[size]! * 1000;
    });
    _loggedRound = false;
    _setPhase(HarfAgiPhase.play);
  }

  /// Geçen süre: duraklatılmışken (onay penceresi) `_remainingMs` durur.
  int get _elapsedSeconds =>
      (kHarfAgiSeconds[_size]! - (_remainingMs < 0 ? 0 : _remainingMs) / 1000)
          .round();

  /// Tur sonucunu bir kez yazar (web `logRound`). Hesap kimliği/kelimeler YOK.
  void _logRound(String result, int seconds, bool newRecord) {
    if (_loggedRound) return;
    _loggedRound = true;
    final gw = widget.gateway;
    if (gw == null) return;
    final rec = harfAgiRecordOf(_found, _size);
    final solutions = _solutions.length;
    final size = _size;
    unawaited(() async {
      final anon = await widget.anonId?.call();
      await gw.logEvent(
        anonId: anon,
        size: size,
        result: result,
        words: rec.words,
        score: rec.score,
        longest: rec.longest,
        totalWords: solutions,
        seconds: seconds,
        newRecord: newRecord,
      );
    }());
  }

  /// Tur bitti (süre doldu ya da BİTİR): puan sayılır, rekorsa cihaza yazılır.
  void _finishRound({required bool byTime}) {
    _dragging = false;
    final rec = harfAgiRecordOf(_found, _size);
    final isNew = _found.isNotEmpty &&
        harfAgiIsBetterRecord(rec, _best[_size] ?? kHarfAgiNoRecord);
    if (isNew) {
      _best = {..._best, _size: rec};
      unawaited(widget.store.save(best: _best));
      if (_userId != null) unawaited(widget.gateway?.reportRecords(_best));
    }
    _logRound(byTime ? 'time' : 'finish',
        byTime ? kHarfAgiSeconds[_size]! : _elapsedSeconds, isNew);
    setState(() {
      _path = const [];
      _endByTime = byTime;
      _newRecord = isNew;
    });
    _setPhase(HarfAgiPhase.done);
    // Sonuç listesi baştan (en uzunlardan) başlar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_alive && _listScroll.hasClients) _listScroll.jumpTo(0);
    });
  }

  // ── Geri sayım ─────────────────────────────────────────────────────────
  void _syncTicker() {
    final running = _canPlay;
    if (running && _ticker == null) {
      _endsAt = clock.now().add(Duration(milliseconds: _remainingMs));
      _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
        final left = _endsAt.difference(clock.now()).inMilliseconds;
        if (left <= 0) {
          _ticker?.cancel();
          _ticker = null;
          setState(() => _remainingMs = 0);
          _finishRound(byTime: true);
        } else {
          setState(() => _remainingMs = left);
        }
      });
    } else if (!running && _ticker != null) {
      _ticker!.cancel();
      _ticker = null;
    }
  }

  void _flash(String text, _Tone tone) {
    setState(() => _note = (text: text, tone: tone));
    _noteTimer?.cancel();
    _noteTimer = Timer(const Duration(milliseconds: 1600), () {
      if (_alive) setState(() => _note = null);
    });
  }

  // ── Sürükleme ──────────────────────────────────────────────────────────
  /// Parmağın altındaki hücre; merkezdeki ~%72'lik dairenin dışı sayılmaz
  /// (çapraz geçişte yandaki taş yakalanmasın) — web `cellAt` ile aynı.
  int _cellAt(Offset p, double boardW) {
    final cw = boardW / _size;
    final col = (p.dx / cw).floor();
    final row = (p.dy / cw).floor();
    if (col < 0 || row < 0 || col >= _size || row >= _size) return -1;
    final dx = p.dx - (col + 0.5) * cw;
    final dy = p.dy - (row + 0.5) * cw;
    return sqrt(dx * dx + dy * dy) <= cw * 0.36 ? row * _size + col : -1;
  }

  void _onDown(PointerDownEvent e, double boardW) {
    if (!_canPlay || _dragging) return;
    final c = _cellAt(e.localPosition, boardW);
    if (c < 0) return;
    _dragging = true;
    _pointer = e.pointer;
    setState(() => _path = [c]);
  }

  void _onMove(PointerMoveEvent e, double boardW) {
    if (!_dragging || e.pointer != _pointer) return;
    final c = _cellAt(e.localPosition, boardW);
    if (c < 0) return;
    final next = harfAgiExtendPath(_path, c, _size);
    if (next.length != _path.length || next.last != _path.last) {
      setState(() => _path = next);
    }
  }

  void _onUp(PointerEvent e) {
    if (!_dragging || e.pointer != _pointer) return;
    _dragging = false;
    _pointer = null;
    final p = _path;
    setState(() => _path = const []);
    if (p.length < 2 || _phase != HarfAgiPhase.play) return;
    final r = harfAgiJudgeWord(_letters, p, _size, _solutions, _found);
    switch (r.kind) {
      case HarfAgiResultKind.ok:
        setState(() => _found = [..._found, r.word]);
        _flash('${r.word} +${r.points} puan', _Tone.ok);
        // Yeni kelime kendi satırının başına yazılır; görünmüyorsa YALNIZCA
        // kutu oraya kayar (web effect'inin ikizi).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final w = _newestKey.currentContext?.findRenderObject();
          if (!_alive || w == null || !_listScroll.hasClients) return;
          for (final policy in const [
            ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
            ScrollPositionAlignmentPolicy.keepVisibleAtStart,
          ]) {
            _listScroll.position.ensureVisible(w, alignmentPolicy: policy);
          }
        });
      case HarfAgiResultKind.repeat:
        _flash('Zaten buldun', _Tone.info);
      case HarfAgiResultKind.short:
        _flash('En az ${kHarfAgiMinLen[_size]} harf', _Tone.info);
      case HarfAgiResultKind.unknown:
        _flash('Sözlükte yok', _Tone.bad);
        setState(() => _bad = p);
        _badTimer?.cancel();
        _badTimer = Timer(const Duration(milliseconds: 400), () {
          if (_alive) setState(() => _bad = const []);
        });
    }
  }

  // ── Çıkış / bitir / tanıtım ────────────────────────────────────────────
  Future<void> _handleExit() async {
    if (_phase == HarfAgiPhase.play && _found.isNotEmpty) {
      await _confirmLeave();
      return;
    }
    // Kelime yokken onaysız çıkış: tur sürüyorsa 'left' (açılış/sonuç ekranından çıkış ölçülmez).
    if (_phase == HarfAgiPhase.play) _logRound('left', _elapsedSeconds, false);
    widget.onExit();
  }

  int get _score => harfAgiRecordOf(_found, _size).score;

  Future<void> _confirmLeave() async {
    setState(() => _leaveOpen = true);
    _syncTicker();
    final leave = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x800F172A),
      builder: (ctx) => KDialogCard(
        title: const Text('Çıkmak istiyor musun?', style: kDialogTitleStyle),
        content: Text.rich(TextSpan(style: kDialogBodyStyle, children: [
          const TextSpan(text: 'Çıkarsan bu tur sayılmaz ('),
          TextSpan(
              text: '$_score',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(
              text: ' puan). Rekorun (${_best[_size]?.score ?? 0}) korunur.'),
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
      _logRound('left', _elapsedSeconds, false);
      widget.onExit();
      return;
    }
    setState(() => _leaveOpen = false);
    _syncTicker();
  }

  Future<void> _confirmFinish() async {
    if (_phase != HarfAgiPhase.play) return;
    setState(() => _finishOpen = true);
    _syncTicker();
    final finish = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x800F172A),
      builder: (ctx) => KDialogCard(
        title: const Text('Tur bitsin mi?', style: kDialogTitleStyle),
        content: Text.rich(TextSpan(style: kDialogBodyStyle, children: [
          const TextSpan(text: 'Puanın sayılır: '),
          TextSpan(
              text: '$_score',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          TextSpan(text: ' puan, ${_found.length} kelime.'),
        ])),
        actions: [
          KeyedSubtree(
            key: const ValueKey('harf-agi-bitir-onay'),
            child: kDialogButton(
                label: 'BİTİR',
                variant: NeoButtonVariant.orange,
                onPressed: () => Navigator.of(ctx).pop(true)),
          ),
          kDialogButton(
              label: 'DEVAM', onPressed: () => Navigator.of(ctx).pop(false)),
        ],
      ),
    );
    if (!_alive) return;
    _finishOpen = false;
    if (finish == true && _phase == HarfAgiPhase.play) {
      _finishRound(byTime: false);
      return;
    }
    setState(() {});
    _syncTicker();
  }

  /// Web ile AYNI akış: ✕ / dışarı dokunma = Vazgeç. "Bir daha gösterme"
  /// işaretliyse madde listesi çıkmaz, BOY SEÇİCİ yine görünür, oyun
  /// kendiliğinden BAŞLAMAZ.
  Future<void> _showIntro() async {
    final compact = widget.store.load().introHidden;
    var dontShow = false;
    var size = _size;
    final start = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => KModal(
          title: 'Harf Ağı',
          titleWidget: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('🔠', style: TextStyle(fontSize: 16)),
            SizedBox(width: 8),
            Text('Harf Ağı', style: kDialogTitleStyle),
          ]),
          onClose: () => Navigator.of(ctx).pop(false),
          child: Column(
            key: const ValueKey('harf-agi-intro'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${kHarfAgiSeconds[size]! ~/ 60} dakikada tahtadaki kelimeleri bul!',
                style: kDialogBodyStyle.copyWith(
                    fontFamily: 'SpaceGrotesk', fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (!compact) ...[
                for (final t in harfAgiIntroPoints(size))
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 2),
                    child: Text('•  $t', style: _introStyle),
                  ),
                const SizedBox(height: 12),
              ],
              Row(children: [
                for (final s in kHarfAgiSizes) ...[
                  if (s != kHarfAgiSizes.first) const SizedBox(width: 8),
                  Expanded(
                    child: _sizeOption(
                        s, size == s, () => setLocal(() => size = s)),
                  ),
                ],
              ]),
              const SizedBox(height: 12),
              _pointTable(size),
              const SizedBox(height: 12),
              if (!compact) ...[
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
                        key: const ValueKey('harf-agi-basla'),
                        child: kDialogButton(
                            label: 'BAŞLA',
                            variant: NeoButtonVariant.orange,
                            onPressed: () {
                              unawaited(widget.store.save(
                                  size: size,
                                  introHidden: dontShow ? true : null));
                              _size = size;
                              Navigator.of(ctx).pop(true);
                            }))),
              ]),
            ],
          ),
        ),
      ),
    );
    if (!_alive || _phase != HarfAgiPhase.intro) return;
    if (start == true) {
      _startRound(_size);
    } else {
      widget.onExit();
    }
  }

  /// Seçili boyun puan tablosu (açılış penceresi); web `PointTable`.
  Widget _pointTable(int size) {
    final lengths = [
      for (final n in const [3, 4, 5, 6, 7, 8])
        if (n >= kHarfAgiMinLen[size]!) n
    ];
    const label =
        TextStyle(fontFamily: 'SpaceMono', fontSize: 12, color: kMuted);
    const value = TextStyle(
        fontFamily: 'SpaceMono',
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: kText);
    TableRow row(String head, List<String> cells, TextStyle style) =>
        TableRow(children: [
          Text(head, style: label),
          for (final c in cells)
            Text(c, textAlign: TextAlign.center, style: style),
        ]);
    return Table(
      key: const ValueKey('harf-agi-puanlar'),
      children: [
        row('Harf', [for (final n in lengths) n == 8 ? '8+' : '$n'], label),
        row('Puan', [for (final n in lengths) '${harfAgiWordPoints(n, size)}'],
            value),
      ],
    );
  }

  Widget _sizeOption(int s, bool selected, VoidCallback onTap) {
    final rec = _best[s]?.score ?? 0;
    return TapTarget(
      key: ValueKey('harf-agi-boy-$s'),
      minHeight: 48,
      onTap: onTap,
      // Web `grid grid-cols-2`: kutu satırın YARISINI doldurur. `TapTarget`
      // çocuğu `Align(widthFactor: 1)` ile sardığından sınır gevşer ve kutu
      // yazı genişliğine büzülürdü (16 Ara 2026, iPhone ekran görüntüsü:
      // "Rekor 22" kenara yapışıyordu) → genişlik açıkça tam.
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? kBg : kVoid,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: selected ? kAccent : kBorder, width: 1.5),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$s×$s',
              style: TextStyle(
                  fontFamily: 'SpaceGrotesk',
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: selected ? kAccent : kText)),
          Text('Rekor ${rec > 0 ? rec : '—'}',
              style: const TextStyle(
                  fontFamily: 'SpaceMono', fontSize: 10, color: kMuted)),
        ]),
      ),
    );
  }

  static const TextStyle _introStyle =
      TextStyle(fontSize: 12, color: kMuted, fontFamily: 'SpaceGrotesk');

  Future<void> _openMeaning(String word) async {
    final store = widget.meanings;
    if (store == null) return;
    await showMeaningModal(context, store.lookup, [word],
        isUnavailable: () => store.unavailable);
  }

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
                key: const ValueKey('harf-agi-logo'),
                minHeight: 36,
                alignment: Alignment.centerLeft,
                onTap: _handleExit,
                child: LogoMark(height: logoHeight),
              ),
            ),
          ),
          Text(
            '🔠 HARF AĞI',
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
    final warn = _remainingMs <= kHarfAgiWarnSeconds * 1000;
    const small = TextStyle(
        fontFamily: 'SpaceMono', fontSize: 10, color: kMuted, height: 1.3);
    final canFinish = _phase == HarfAgiPhase.play;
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
                          Text('PUAN · $_size×$_size', style: small),
                          Text('$_score',
                              key: const ValueKey('harf-agi-puan'),
                              style: const TextStyle(
                                  fontFamily: 'SpaceMono',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  height: 1,
                                  color: kText)),
                          Text('Rekor ${_best[_size]?.score ?? 0}',
                              key: const ValueKey('harf-agi-rekor-deger'),
                              style: small),
                        ],
                      ),
                      Flexible(
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('KALAN SÜRE', style: small),
                                Text(
                                  _fmt(_remainingMs),
                                  key: const ValueKey('harf-agi-sure'),
                                  style: TextStyle(
                                    fontFamily: 'SpaceMono',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 34,
                                    height: 1,
                                    color: warn && _phase == HarfAgiPhase.play
                                        ? kRed
                                        : kText,
                                  ),
                                ),
                              ],
                            )),
                      ),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        // BİTİR, Kelime Avı'ndaki PAS'ın yeri (kullanıcı
                        // kararı, 15 Ara 2026): puan sayılır.
                        _miniButton('BİTİR', NeoButtonVariant.orange,
                            canFinish ? _confirmFinish : null,
                            key: const ValueKey('harf-agi-bitir')),
                        const SizedBox(width: 2),
                        _miniButton(
                            'ÇIK ✕', NeoButtonVariant.neutral, _handleExit,
                            key: const ValueKey('harf-agi-cik')),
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

  Widget _board(double boardW, double screenW) {
    final cells = _letters.length == _size * _size
        ? _letters
        : List<String>.filled(_size * _size, '');
    final cw = boardW / _size;
    final fontSize = _size == 4
        ? fluidSize(screenW, 22, 0, 8, 32)
        : fluidSize(screenW, 18, 0, 6.4, 27);
    return Opacity(
      opacity: _phase == HarfAgiPhase.done ? 0.45 : 1,
      child: Listener(
        key: const ValueKey('harf-agi-tahta'),
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => _onDown(e, boardW),
        onPointerMove: (e) => _onMove(e, boardW),
        onPointerUp: _onUp,
        onPointerCancel: _onUp,
        child: SizedBox(
          width: boardW,
          height: boardW,
          child: Stack(children: [
            for (var i = 0; i < cells.length; i++)
              Positioned(
                left: (i % _size) * cw,
                top: (i ~/ _size) * cw,
                width: cw,
                height: cw,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: _cell(i, cells[i], fontSize),
                ),
              ),
            if (_path.length > 1)
              Positioned.fill(
                child: IgnorePointer(
                  child:
                      CustomPaint(painter: _PathPainter(_path, _size, kOrange)),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _cell(int i, String ch, double fontSize) {
    final bad = _bad.contains(i);
    final on = _path.contains(i);
    final bg = bad ? kRed : (on ? kAccent : kBg);
    final border = bad ? kRed : (on ? kAccent : _kTileBorder);
    final fg = bad || on ? Colors.white : kText;
    return Container(
      key: ValueKey('harf-agi-hucre-$i'),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border(
          top: BorderSide(color: border, width: 1.5),
          left: BorderSide(color: border, width: 1.5),
          right: BorderSide(color: border, width: 1.5),
          bottom: BorderSide(color: border, width: 3),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(ch,
            style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w800,
                fontSize: fontSize,
                height: 1,
                color: fg)),
      ),
    );
  }

  Widget _statusLine() {
    final cur = _path.map((i) => _letters[i]).join();
    final Widget child;
    if (cur.isNotEmpty) {
      child = Text(cur,
          style: const TextStyle(
              fontFamily: 'SpaceMono',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              letterSpacing: 2,
              color: kText));
    } else if (_note != null) {
      final n = _note!;
      child = Text(n.text,
          style: TextStyle(
              fontSize: 12,
              fontFamily: 'SpaceGrotesk',
              fontWeight: n.tone == _Tone.ok ? FontWeight.bold : null,
              color: switch (n.tone) {
                _Tone.ok => kAccent,
                _Tone.bad => kRed,
                _Tone.info => kMuted,
              }));
    } else if (_phase == HarfAgiPhase.play) {
      child = const Text('Komşu harfleri sürükle, parmağını kaldır',
          style: TextStyle(
              fontSize: 12, color: kMuted, fontFamily: 'SpaceGrotesk'));
    } else {
      child = const SizedBox.shrink();
    }
    return SizedBox(
        height: 32,
        child: Center(key: const ValueKey('harf-agi-durum'), child: child));
  }

  Widget _resultRow() {
    return Row(
      key: const ValueKey('harf-agi-sonuc'),
      children: [
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Text(
                '${_endByTime ? 'Süre doldu!' : 'Tur bitti!'} '
                '${_found.length} kelime · $_score puan',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'SpaceGrotesk',
                    color: kText),
              ),
              if (_newRecord)
                Container(
                  key: const ValueKey('harf-agi-rekor'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  // Açık sarı (web amber-100/300/800): turuncu YENİ TUR ile
                  // karışmasın (kullanıcı, 2 Oca 2027).
                  decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      border: Border.all(color: const Color(0xFFFCD34D)),
                      borderRadius: BorderRadius.circular(99)),
                  child: const Text('YENİ REKOR! 🎉',
                      style: TextStyle(
                          fontSize: 10,
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF92400E))),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _miniButton(
            'YENİ TUR ›', NeoButtonVariant.orange, () => _startRound(_size),
            key: const ValueKey('harf-agi-yeni-tur')),
      ],
    );
  }

  static const List<int> _lengthGroups = [8, 7, 6, 5, 4, 3];
  static int _lengthGroup(String w) => min(8, w.runes.length);

  /// Tek kelime; virgül kelimeye yapışık (satır başına düşmesin). Mavi =
  /// bulunan, gri = kaçırılan. Anlam yalnızca sonuçta açılır (oyunda süre
  /// akıyor).
  Widget _word(String w,
      {required bool done, required bool missed, required bool comma}) {
    final text = Text.rich(
      TextSpan(children: [
        TextSpan(
            text: w,
            style: TextStyle(
                fontWeight: missed ? FontWeight.w500 : FontWeight.bold,
                color: missed ? kMuted : kAccent)),
        if (comma) const TextSpan(text: ','),
      ]),
      key: !done && _found.isNotEmpty && w == _found.last ? _newestKey : null,
      style: TextStyle(
          fontSize: 13,
          fontFamily: 'SpaceGrotesk',
          color: kMuted,
          height: (done ? 19 : 20) / 13),
    );
    return GestureDetector(
      key: ValueKey('harf-agi-kelime-$w'),
      behavior: HitTestBehavior.opaque,
      onTap: done ? () => _openMeaning(w) : null,
      child: text,
    );
  }

  /// Bir uzunluğun satırı: `5 harf  KALEM, …`. En son bulunan başta,
  /// kaçırılanlar (yalnız sonuçta) bulunanların ardında. Kelime yoksa null.
  Widget? _lengthRow(int n, List<String> missed, {required bool done}) {
    final mine = [
      for (final w in _found.reversed)
        if (_lengthGroup(w) == n) w
    ];
    final words = [
      ...mine,
      for (final w in missed)
        if (_lengthGroup(w) == n) w
    ];
    if (words.isEmpty) return null;
    return Padding(
      key: ValueKey('harf-agi-uzunluk-$n'),
      padding: EdgeInsets.symmetric(vertical: done ? 4 : 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: scaledWidth(context, 52),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('${n == 8 ? '8+' : n} harf',
                  softWrap: false,
                  style: TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 11,
                      color: kMuted,
                      height: (done ? 19 : 20) / 11)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(spacing: 4, children: [
              for (var i = 0; i < words.length; i++)
                _word(words[i],
                    done: done,
                    missed: i >= mine.length,
                    comma: i < words.length - 1),
            ]),
          ),
        ],
      ),
    );
  }

  /// Bulunan kelimeler, harf sayısına göre gruplu (web ikizi; kullanıcı
  /// kararı, 2 Oca 2027). ⚠ Oyunda bir satır ancak o uzunlukta ilk kelime
  /// BULUNUNCA çıkar ve kalan sayısı hiçbir yerde yazmaz: boş satır ya da
  /// sayı, tahtada uzun kelime olup olmadığını ele verirdi.
  Widget _foundBox() {
    final done = _phase == HarfAgiPhase.done;
    final missed = done
        ? harfAgiMissedWords(_solutions, _found, _solutions.length)
        : const <String>[];
    final rows = [
      for (final n in _lengthGroups) _lengthRow(n, missed, done: done),
    ].whereType<Widget>().toList();
    const label = TextStyle(
        fontFamily: 'SpaceMono', fontSize: 10, color: kMuted, height: 1.4);
    return Container(
      key: const ValueKey('harf-agi-kelimeler'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: kPanel,
        border: Border.all(color: kBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SingleChildScrollView(
        controller: _listScroll,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'BULUNANLAR (${_found.length})'
                '${missed.isNotEmpty ? ' · GRİ: KAÇIRDIKLARIN (${missed.length})' : ''}',
                style: label),
            if (_found.isEmpty)
              Text(done ? 'Bu turda kelime bulamadın.' : 'Henüz kelime yok.',
                  style: const TextStyle(
                      fontSize: 12, color: kMuted, fontFamily: 'SpaceGrotesk')),
            for (var i = 0; i < rows.length; i++) ...[
              if (done && i > 0)
                const Divider(height: 1, thickness: 1, color: kBorder),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final w = screen.width;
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
                      key: const ValueKey('harf-agi-geri')),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final done = _phase == HarfAgiPhase.done;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleExit();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              // Web: `min(boardMax, max(200px, 100dvh − 330px))`, boardMax
              // 4×4'te 300, 5×5'te 330; dikeyde de ekran genişliğiyle sınırlı.
              final boardMax = _size == 4 ? 300.0 : 330.0;
              final byHeight = (c.maxHeight - 330).clamp(200.0, boardMax);
              final available = (w > 680 ? 680.0 : w) - 24;
              final boardW = [boardMax, byHeight, available]
                  .reduce((a, b) => a < b ? a : b);
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    children: [
                      _header(w),
                      _scoreCard(),
                      const SizedBox(height: 12),
                      _board(boardW, w),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                          child: SizedBox(
                            width: boardMax < available ? boardMax : available,
                            child: Column(
                              children: [
                                if (done) ...[
                                  const SizedBox(height: 10),
                                  _resultRow(),
                                  const SizedBox(height: 10),
                                  Expanded(child: _foundBox()),
                                ] else ...[
                                  const SizedBox(height: 6),
                                  _statusLine(),
                                  // Boş yeri doldurur, en çok 220 (web).
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: SizedBox(
                                          height: 220, child: _foundBox()),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Seçili hücreleri birleştiren yarı saydam turuncu çizgi — web SVG
/// `polyline` (`stroke-opacity .6`, kalınlık hücrenin %12'si, yuvarlak uç).
class _PathPainter extends CustomPainter {
  final List<int> path;
  final int size;
  final Color color;
  _PathPainter(this.path, this.size, this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final cw = s.width / size;
    final p = Path();
    for (var k = 0; k < path.length; k++) {
      final i = path[k];
      final o = Offset((i % size + 0.5) * cw, (i ~/ size + 0.5) * cw);
      if (k == 0) {
        p.moveTo(o.dx, o.dy);
      } else {
        p.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = color.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cw * 0.12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.path != path || old.size != size;
}
