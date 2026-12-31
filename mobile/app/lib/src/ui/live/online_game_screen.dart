// Canlı oyun tahtası — src/components/OnlineGameScreen.tsx portu. Yerel
// (GameScreen) ekranın AYNI bileşenlerini (BoardWidget/RackWidget/GameHeader)
// ve AYNI doğrulama/puanlama fonksiyonlarını (kelimeki_core validator)
// kullanır; fark, OYNA/PAS GEÇ/DEĞİŞTİR'in artık reducer'ın PLAY/PASS/
// CONFIRM_SWAP'ını değil `submit_move` RPC'sini çağırması ve tahtanın/
// skorların yerelden değil `online_game_states`'ten (Realtime abonelikle)
// gelmesi.
//
// **Bilinçli kod tekrarı (web'in kendi yapısıyla aynı):** sürükle-bırak
// katmanı ve tahta/raf/buton düzeni `game_screen.dart` ile neredeyse
// birebir aynı — web de App.tsx ↔ OnlineGameScreen.tsx olarak iki ayrı
// dosyada taşıyor ve kök CLAUDE.md bunu "ikisi deseni paylaşıyor, biri
// değişirse diğeri de güncellenmeli" diye kayda geçmiş. Port bu ayrımı
// KORUYOR ki web dosyaları ile mobil dosyalar bire bir eşleşsin; ortak bir
// kabuğa çıkarmak eşlemeyi dolaylı hale getirirdi. Kural: bu ikisinden
// birindeki sürükleme/joker/mesaj deseni değişirse ÖTEKİ de güncellenmeli
// (mobile/CLAUDE.md doküman-senkron tablosunda ayrı satır).
//
// Teslim olma manuel DEĞİL, zaman aşımlı: logo yalnızca Canlı listesine
// döner, oyunu bitirmez — sırası gelen 48 saat içinde oynamazsa
// `check_turn_timeout` onu otomatik teslim eder (kök CLAUDE.md "Canlı Oyun
// — Faz 3.6"); bu tarama aşağıdaki `_refresh()` döngüsünden çağrılır.
//
// **Web'den bilinçli SAPMA — kelime doğrulaması yerel:** web `handlePlay`'de
// her kelimeyi `is_valid_word` RPC'siyle sunucuya sorar (kelime başına bir
// gidiş-dönüş) ve hata durumunda yerel sözlüğe düşer. Mobil uygulamada TÜM
// sözlük zaten pakette (`words_tr.txt`, `public.words` ile aynı kaynaktan
// üretilir) ve tahtadaki canlı yeşil/kırmızı çerçeve de onu kullanıyor —
// mobil ağda N sıralı RPC hem yavaş hem de "çerçeve yeşil ama OYNA hata
// veriyor" gibi çelişkili bir ekran riski. Bu yüzden tek yerel
// `validatePlacement` çağrısı yeterli; sunucu zaten kelime doğrulamıyor
// (mimari karar, kök CLAUDE.md "Faz 3"), dolayısıyla güvenlik kaybı yok.
// Tek gerçek fark: `public.words`a uygulama sürümü çıkmadan eklenen bir
// kelimeyi web oynayabilir, mobil oynayamaz.
import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:kelimeki_core/kelimeki_core.dart';

import '../../data/auth_service.dart';
import '../../data/chat_api.dart';
import '../../data/feedback_api.dart';
import '../../data/friends_api.dart';
import '../../data/games_api.dart';
import '../../data/meaning_store.dart';
import '../../data/online_games_api.dart';
import '../../data/stats_api.dart';
import '../../game/game_controller.dart';
import '../../game/move_status.dart';
import '../../storage/app_storage.dart';
import '../auth/k_avatar.dart';
import '../chat/chat_modal.dart';
import '../chat/chat_settings_modal.dart';
import '../feedback/feedback_modal.dart';
import '../game/action_icons.dart';
import '../game/board_fit.dart';
import '../game/board_widget.dart';
import '../game/board_zoom.dart';
import '../game/dialog_shell.dart';
import '../game/drag_feel.dart';
import '../game/game_header.dart';
import '../game/game_over_modal.dart';
import '../game/help_modal.dart';
import '../game/hint_bubble.dart';
import '../game/onboarding_hints.dart';
import '../game/meaning_modal.dart';
import '../game/move_history_modal.dart';
import '../game/neo_box.dart';
import '../game/neo_button.dart';
import '../game/player_colors.dart';
import '../game/rack_widget.dart';
import '../game/remaining_tiles_modal.dart';
import '../game/tile_widget.dart';
import '../game/wild_letter_sheet.dart';
import '../score/player_score_card_modal.dart';
import '../../data/league_rewards_api.dart';
import '../rank/league_rewards_host.dart';
import '../loading_note.dart';
import '../tokens.dart';
import '../game/invasion_confirm.dart';
import '../friends/blocked_users_sheet.dart';
import '../../util/chat_read.dart';
import '../../util/friend_suggest.dart';
import 'friend_suggest_modal.dart';
import '../../util/offline_notice.dart';
import '../../util/uuid.dart';
import '../../util/online_status.dart';
import '../../util/onboarding.dart';
import '../../util/rematch_slots.dart';
import '../../data/error_reporter.dart';
import '../../data/store_review.dart';
import '../../util/error_message.dart';

const Color _muted = kMuted;
const Color _red = kRed;

/// Sohbet durumu — `_OnlineGameScreenState` sahibi, hem Board footer'ının
/// rozeti (kırmızı nokta) hem AÇIK duran ChatModal/ChatSettingsModal
/// dialoglarının canlı güncellenmesi için (web'de bu, React state'inin
/// tüm ağacı yeniden render etmesiyle bedavaya geliyordu — Flutter'da
/// `showDialog` ile açılan bir route ebeveyn rebuild'inden otomatik
/// haberdar olmadığından, açık dialog içeriği `ListenableBuilder` ile bu
/// nesneyi dinleyerek taze kalıyor).
class _ChatState extends ChangeNotifier {
  List<ChatMessage> messages = const [];
  Set<String> mutedUserIds = const {};
  Set<String> reportedUserIds = const {};
  int unreadCount = 0;
  ChatMessage? newMessagePopup;

  void update({
    List<ChatMessage>? messages,
    Set<String>? mutedUserIds,
    Set<String>? reportedUserIds,
    int? unreadCount,
    Object? newMessagePopup = _unset,
  }) {
    if (messages != null) this.messages = messages;
    if (mutedUserIds != null) this.mutedUserIds = mutedUserIds;
    if (reportedUserIds != null) this.reportedUserIds = reportedUserIds;
    if (unreadCount != null) this.unreadCount = unreadCount;
    if (!identical(newMessagePopup, _unset)) {
      this.newMessagePopup = newMessagePopup as ChatMessage?;
    }
    notifyListeners();
  }
}

const _unset = Object();

/// Web'in `refresh()` döngüsündeki periyodik taraması — ekran açık kalıp
/// hiçbir hamle/foreground olayı olmazsa zaman aşımı hiç taranmaz.
const Duration _periodicRefresh = Duration(minutes: 10);

/// Masaüstü/mobil ön plana dönüşte birden fazla olay (resume + online)
/// neredeyse aynı anda gelebilir — tek refresh'e indirger (web 1sn penceresi).
const Duration _foregroundDebounce = Duration(seconds: 1);

class OnlineGameScreen extends StatefulWidget {
  final OnlineGame game;
  final String myUserId;
  final OnlineGamesRepo onlineGames;
  final WordSource words;
  final MeaningStore? meanings;
  final AuthService? auth;
  final StatsRepo? stats;
  final Future<GamesRepo>? games;
  final FeedbackRepo? feedback;
  final FriendsRepo? friends;

  /// Oyun içi mesajlaşma — null iken Board footer'ında "Mesajlaşma" hiç
  /// çizilmez (Supabase yapılandırılmamış — teorik olarak bu ekrana hiç
  /// gelinemez, ama testler/önizlemeler için güvenlik ağı).
  final ChatRepo? chat;

  /// "Son görülen mesaj" damgası + "sohbet tanıtımını gördü mü" bayrağı
  /// için — null ise (test ortamı) ikisi de kalıcı olmadan çalışır
  /// (her açılışta tanıtım gösterilir, okunmamış sayacı hep 0'dan başlar).
  final Future<AppStorage>? storage;

  /// k-lig kutlama banner'ı — oyun SÜRERKEN bastırılır; oyun bitince
  /// (sunucu `games` satırlarını bitişle aynı transaction'da yazdığından)
  /// host kendiliğinden kontrol edip bekleyen kutlamayı gösterir. Web'in
  /// `<LeagueRewardsHost suppress={!state.isGameOver} />` mount'u.
  final LeagueRewardsRepo? leagueRewards;

  /// Bağlantı durumu — Board alt şeridindeki "Çevrimdışı" uyarısı için
  /// (web'de `Board.tsx` bunu `useOnlineStatus()` ile kendi içinde okuyor).
  final OnlineStatus? onlineStatus;

  const OnlineGameScreen({
    super.key,
    required this.game,
    required this.myUserId,
    required this.onlineGames,
    required this.words,
    this.meanings,
    this.auth,
    this.stats,
    this.games,
    this.feedback,
    this.friends,
    this.chat,
    this.storage,
    this.leagueRewards,
    this.onlineStatus,
  });

  @override
  State<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

sealed class _DragSource {
  Tile get tile;
}

class _RackSource implements _DragSource {
  final int index;
  @override
  final Tile tile;
  const _RackSource(this.index, this.tile);
}

class _PlacedSource implements _DragSource {
  final int r, c;
  @override
  final Tile tile;
  const _PlacedSource(this.r, this.c, this.tile);
}

class _DragRef {
  final _DragSource source;
  final Offset start;
  final bool enabled;
  bool moved = false;
  _DragRef({required this.source, required this.start, required this.enabled});
}

class _Ghost {
  final Offset global;
  final _DragSource source;
  final String? overKey;
  final bool overValid;
  const _Ghost({
    required this.global,
    required this.source,
    required this.overKey,
    required this.overValid,
  });
}

class _OnlineGameScreenState extends State<OnlineGameScreen>
    with WidgetsBindingObserver {
  /// Koltuk indeksi POZİSYONELDİR: `slots` dizisindeki sıra = oyuncunun
  /// koltuğu. Bu yüzden dizinin uzunluğu `playerCount` ile birebir olmak
  /// ZORUNDA — aşağıdaki nöbetçi bunu kontrol ediyor.
  late final int _mySlot = widget.game.slots
      .indexWhere((s) => s.isHuman && s.userId == widget.myUserId);
  late final GameController _controller = GameController(
    words: widget.words,
    // YZ'nin hamlesi SUNUCUDA hesaplanır (play-ai-turn) — istemci asla
    // yerel bir AI_PLAY dispatch etmemeli, yoksa iki taraf ayrışır.
    autoPlayAi: false,
    // Sıra bende olmasa da düzenleme yapabildiğimden (canEdit) reducer'ın
    // yerel action'ları BENİM koltuğum üzerinden işlemeli.
    actingSeat: _mySlot,
  );

  GameState get state => _controller.state;

  /// Hamle geçmişi ekranlarına verilecek state — web `OnlineGameScreen.tsx`'in
  /// `historyState`inin birebir karşılığı.
  ///
  /// Canlı oyunda reducer'ın `moveHistory`si BOŞTUR (hamleler sunucudan
  /// `online_game_moves` ile geliyor, `SyncOnlineStateAction` geçmişi
  /// taşımıyor) — geçmişi gösteren HER çağrı yeri bu getter'ı kullanmalı,
  /// ham `state`i DEĞİL. Tahta altındaki "Hamleler" linki bunu baştan doğru
  /// yapıyordu, oyun sonu modalı yapmıyordu (14 Ağustos 2026, cihaz testi).
  GameState get _historyState =>
      state.copyWith(moveHistory: buildMoveHistory(_moves));

  /// Oyun sonu kutlaması — Canlı ekranda YALNIZCA üye dalı.
  ///
  /// Canlı oyunun `games` satırını SUNUCU yazıyor (bitiren hamlenin
  /// `submit_move`'u), yani istemcinin bekleyeceği bir kayıt yok —
  /// istatistik doğrudan okunuyor ve `wins` bu oyunu zaten sayıyor.
  /// ⚠ `earnedPoints` üye dalında OKUNMUYOR (yalnız misafir dalının ölçütü),
  /// `false` geçiliyor.
  Future<FirstWinCelebrationId?> _ilkKutlama() async {
    final user = widget.auth?.user;
    if (user == null || _mySlot < 0) return null;
    final ranked = rankPlayers(state.players);
    final meRank = ranked
            .where((r) => r.index == _mySlot)
            .map((r) => r.rank)
            .firstOrNull ??
        0;
    final me = _mySlot < state.players.length ? state.players[_mySlot] : null;
    final won = meRank == 1 && !(me?.surrendered ?? false);
    final stats = await widget.stats?.playerStats(user.id, StatsTab.all);
    return pickFirstWinCelebration(FirstWinCelebrationInput(
      signedIn: true,
      won: won,
      earnedPoints: false,
      totalWins: stats?.wins,
      guestCelebrated: true,
    ));
  }

  /// Oyun sonu puan isteği (ROADMAP #42) — yerel ekranın `_puanIstegi`siyle
  /// aynı kural (iki ekran deseni paylaşıyor, biri değişirse öteki de).
  Future<void> _puanIstegi(bool kutlamaVar) async {
    final storageFuture = widget.storage;
    if (storageFuture == null || _mySlot < 0) return;
    final ranked = rankPlayers(state.players);
    final meRank = ranked
            .where((r) => r.index == _mySlot)
            .map((r) => r.rank)
            .firstOrNull ??
        0;
    final me = _mySlot < state.players.length ? state.players[_mySlot] : null;
    final won = meRank == 1 && !(me?.surrendered ?? false);
    final storage = await storageFuture;
    await maybeAskStoreReview(
        flags: storage.flags, won: won, celebrationShown: kutlamaVar);
  }

  bool _loaded = false;

  /// İlk yükleme sunucuya ulaşamadı — "Yükleniyor…" yerine ne olduğunu
  /// anlatan panel gösterilir (bkz. `_refresh`).
  bool _loadFailed = false;
  bool _busy = false;

  /// SON gönderim denememin sonucu — reducer'ın `state.message`'ından AYRI
  /// (web `OnlineGameScreen.tsx` `submitError`; oradaki uzun gerekçe geçerli).
  ///
  /// Özet: `myTurnNote` "geçerli taslak + sıra sende" iken mesaj satırını
  /// koşulsuz türetiyor. Hamle reddedilince taşlar tahtada kaldığından taslak
  /// hâlâ geçerli oluyor ve `_setMessage` ile yazılan hata hiçbir zaman
  /// görünmüyordu — uçak modunda OYNA "GÖNDERİLİYOR" deyip sessizce eski
  /// hâline dönüyordu (14 Ağustos 2026, cihaz testi). Hata bayat değil,
  /// kullanıcının az önce bastığı butonun sonucu.
  String? _submitError;

  /// Taslağın imzası — değiştiği an [_submitError] geçmişe aittir.
  String get _placedSignature {
    final parts = [
      for (final e in state.placed.entries)
        '${e.key}:${e.value.letter}${e.value.wildLetter ?? ''}'
    ]..sort();
    return parts.join('|');
  }

  String? _lastPlacedSignature;

  /// Taslak, rakibin hamlesiyle ÇAKIŞTIĞI için atıldıysa tek satır bilgi —
  /// sessiz kayıp "unutmak" sorununun tersi olurdu (web `draftNote`). Yeni taş
  /// konunca silinir.
  String? _draftNote;

  /// Son kaydedilen taslağın imzası — aynı taslağı her bildirimde yeniden
  /// yazmayalım (controller çok sık bildiriyor).
  String? _draftSavedSignature;
  List<OnlineMoveRow> _moves = const [];
  bool _gameOverShown = false;

  /// Oyun sonu arkadaş önerisi (4 Ekim 2026) — GameOver kapanınca, arkadaşı
  /// OLMAYAN insan katılımcılar varsa bir kez sorulur. Web ikizi:
  /// `OnlineGameScreen.tsx` (`friendSuggestCandidates`).
  Future<void> _askFriendSuggest() async {
    final repo = widget.friends;
    final storageFuture = widget.storage;
    if (repo == null || storageFuture == null) return;
    final flags = (await storageFuture).flags;
    if (flags.friendSuggestAskedGame == widget.game.id) return;
    final rows = await repo.friends();
    if (rows == null || !mounted) return;
    final candidates = friendSuggestCandidates(
        widget.game.slots, widget.myUserId, {for (final r in rows) r.friendId});
    if (candidates.isEmpty) return;
    await flags.markFriendSuggestAsked(widget.game.id);
    if (!mounted) return;
    await showFriendSuggestModal(context, friends: repo, candidates: [
      for (final s in candidates)
        SuggestCandidate(
            userId: s.userId!, name: s.name, avatarUrl: s.avatarUrl)
    ]);
  }

  // Web aiTriggeringRef/timeoutCheckingRef: aynı sekmenin ardışık
  // refresh'lerinin henüz sonuçlanmamış aynı isteği tekrar tetiklemesini
  // önler (repo çağrıları 20sn tavanlı, bayrak sonsuza dek asılı kalamaz).
  bool _aiTriggering = false;
  bool _timeoutChecking = false;

  void Function()? _unsubscribe;
  Timer? _periodic;
  DateTime? _lastForeground;

  // ── Sürükle-bırak (game_screen.dart ile bilinçli aynı; bkz. dosya başı —
  // performans düzeltmesi de dahil, 8 Ağustos 2026, mobile/CLAUDE.md Parça 23)
  // Jestin HİSSİ `drag_feel.dart`ta (üç ekranın ortak kaynağı, 7 Eylül 2026);
  // mantık burada, `game_screen.dart` ile bilinçli ayrı.
  final GlobalKey _gridKey = GlobalKey();
  final GlobalKey _rackKey = GlobalKey();
  final GlobalKey _stackKey = GlobalKey();

  // ── Tahta yakınlaştırması (1.0.5) — game_screen.dart ile bilinçli aynı;
  // tasarımın tamamı board_zoom.dart'ta. ────────────────────────────────
  final BoardZoomController _zoom = BoardZoomController();
  final GlobalKey _viewportKey = GlobalKey();
  BoardPanRef? _panRef;

  /// Zoom tanıtım balonu (1 Eylül 2026) — `game_screen.dart` ile aynı kural;
  /// 1 Ekim 2026'dan beri eğitim balonu SIRASININ bir halkası (`_hints`).
  bool _zoomHint = false;

  // ── Eğitim balonları (sıra 1 Ekim 2026) — `game_screen.dart` ile AYNI
  // sayaç ve kural (`OnboardingHintScheduler`). Canlı'da `anlam` ÇİZİLMEZ
  // (sırası burada atlanır, yerel oyunda çıkar), `mesaj` yalnız burada
  // çizilebilir. Web ikizi: `OnlineGameScreen.tsx` + `useOnboardingHints`.
  final _hints = OnboardingHintScheduler();
  OnboardingHintId? _uiHint;
  Timer? _hintTimer;

  /// Balonun kendi kendine kapanma zamanlayıcısı — `dispose`'da ve "zoom
  /// denendi" dalında iptal edilir (sökülmüş State'te `setState` olmasın).
  Timer? _zoomHintTimer;

  /// Tahta dokunuş ADAYI: `_dragRef` yokken inen parmağın konumu. Eşik
  /// aşılırsa (pan/scroll/sürükleme) düşer; kalkışta hücre kutusu DIŞINA
  /// düşen dokunuşlar zoom'un çift dokunuş jestine sayılır.
  Offset? _boardTapDown;
  DateTime _swallowTapsUntil = DateTime.fromMillisecondsSinceEpoch(0);
  _DragRef? _dragRef;

  /// Sürüklenen kaynak — YALNIZCA eşik aşıldığında/bittiğinde değişir
  /// (game_screen.dart'taki `_hiddenSource` ile aynı gerekçe — kaynağı
  /// pointer-down anında değil, gerçek sürükleme başladığında gizle).
  _DragSource? _hiddenSource;

  /// Hover hedefi (`_Ghost.overKey`/`overValid`) HER pointer hareketinde
  /// değişir — `setState`'e değil bağımsız bir `ValueNotifier`'a yazılıyor,
  /// yalnızca küçük bir `ValueListenableBuilder` overlay'i bunu dinliyor
  /// (game_screen.dart'taki `_dragNotifier` ile birebir aynı düzeltme).
  final ValueNotifier<_Ghost?> _dragNotifier = ValueNotifier(null);

  // ── Oyun İçi Mesajlaşma (Faz 1 + 2) ─────────────────────────────────────
  final _chatState = _ChatState();
  void Function()? _unsubscribeChat;
  bool _chatOpen = false;
  bool _popupDialogActive = false;

  List<ChatParticipant> get _chatParticipants => [
        for (var i = 0; i < widget.game.slots.length; i++)
          if (!widget.game.slots[i].isAi && widget.game.slots[i].userId != null)
            ChatParticipant(
              userId: widget.game.slots[i].userId!,
              name: widget.game.slots[i].name ?? 'Oyuncu',
              avatarUrl: widget.game.slots[i].avatarUrl,
              // Renk sunucudaki güncel `state.players`'tan — koltuk indeksi
              // `game.slots` ile `state.players` arasında AYNIDIR (web notu).
              colorIndex:
                  i < state.players.length ? state.players[i].colorIndex : i,
            ),
      ];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_taslakKontrol);
    // NÖBETÇİ (27 Ağustos 2026) — 27 Ağustos'ta `list_my_online_games` bir
    // slotu ÇOĞALTIYORDU (`friend_requests` karşılıklı çift → `jsonb_agg`
    // aynı slotu iki kez yazıyordu) ve sonraki TÜM koltuk indeksleri
    // kayıyordu: oyuncu KENDİ köşesine taş koyamıyor, BAŞKASININ köşesine
    // koyunca "geçerli" görüyor ama OYNA pasif kalıyordu (sunucu ham
    // `og.slots`'u okuduğundan doğru koltuğu biliyor — pasif kalması DOĞRU
    // yarısıydı). Hata SESSİZDİ: hiçbir yerde iz bırakmadı, teşhis elle SQL
    // koşularak yapıldı. RPC düzeltildi; bu kontrol tekrarını GÖRÜNÜR kılar.
    if (widget.game.slots.length != widget.game.playerCount) {
      errorReporter.report(
        StateError('online_game slots uzunluğu playerCount ile uyuşmuyor: '
            '${widget.game.slots.length} != ${widget.game.playerCount} '
            '(oyun ${widget.game.id})'),
        context: 'online_game.slot_count_mismatch',
      );
    }
    if (_mySlot < 0) return;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh());
    _unsubscribe =
        widget.onlineGames.subscribeGame(widget.game.id, () => _refresh());
    _periodic = Timer.periodic(_periodicRefresh, (_) => _refresh());
    unawaited(_loadChat());
    // Platform telemetrisi — bu oyunda BU kullanıcının hangi istemciden
    // (ios/android/app-web) oynadığını oyun başına bir kez yazar. Yerelde bu
    // bilgi `games.platform` ile gidiyor ama Canlı'da o satırı sunucu
    // yazdığından istemci oraya hiç ulaşamıyor; mobil lansmanı ölçülebilsin
    // diye ayrı bir tablo kullanılıyor (web `setOnlineGamePlatform` ile aynı).
    // BİLEREK `_refresh()` döngüsünün DIŞINDA: telemetri, oyun durumu
    // senkronuyla aynı kod yolunu paylaşmamalı (hatası oyunu etkilemesin) ve
    // her Realtime olayında tekrar yazmanın anlamı yok — upsert olduğundan
    // mükerrer çağrı zararsız, sadece gereksiz.
    unawaited(widget.onlineGames.reportPlatform(widget.game.id));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    // Web'in `clearStuckDrag`i (OnlineGameScreen.tsx — `visibilitychange`/
    // `blur`) porta hiç girmemişti: sürükleme ORTASINDA arka plana alınırsa
    // `PointerUpEvent` bir daha hiç gelmeyebiliyor ve `_dragRef` asılı
    // kalıyor — sayfa `NeverScrollableScrollPhysics`te kilitli kalıyor
    // (bkz. mobile/CLAUDE.md, Parça 58).
    if (lifecycle != AppLifecycleState.resumed && _dragRef != null) {
      _cancelTileDrag();
    }
    // Arka planda websocket askıya alınabildiğinden (özellikle iOS) o sırada
    // gelen bir hamle olayı sessizce kaçırılır — Realtime canlı bir akış,
    // kaçırılan olayı tekrar oynatmaz. Ön plana dönüşte emniyet senkronu.
    if (lifecycle != AppLifecycleState.resumed) return;
    final now = DateTime.now();
    final last = _lastForeground;
    if (last != null && now.difference(last) < _foregroundDebounce) return;
    _lastForeground = now;
    unawaited(_refresh());
    unawaited(_fetchChat());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _periodic?.cancel();
    _unsubscribe?.call();
    _unsubscribeChat?.call();
    _controller.dispose();
    _chatState.dispose();
    _dragNotifier.dispose();
    _zoomHintTimer?.cancel();
    _hintTimer?.cancel();
    _zoom.dispose();
    super.dispose();
  }

  /// Oyuncu taş koymaya başladı — eğitim balonu o an kalksın (web
  /// `hasDraft` effect'i).
  void _taslakKontrol() {
    if (_uiHint != null && _controller.state.placed.isNotEmpty) {
      _hintTimer?.cancel();
      setState(() => _uiHint = null);
    }
    if (_draftNote != null && _controller.state.placed.isNotEmpty) {
      setState(() => _draftNote = null);
    }
    unawaited(_persistDraft());
  }

  /// Taslağı BU cihaza kaydeder (`storage/live_draft_store.dart`): ekrandan
  /// çıkıp girince ya da rakip oynayınca bulunan hamle kaybolmasın. İlk senkron
  /// BİTMEDEN yazmıyoruz (boş taslak kayıtlı olanı silerdi); taslak boşalınca
  /// satır silinir; oyun bitince temizlenir. Karar (geri yükle/at) çekirdekte.
  Future<void> _persistDraft() async {
    final storageFuture = widget.storage;
    if (storageFuture == null || !_loaded || _mySlot < 0) return;
    final s = _controller.state;
    final sig = s.isGameOver ? '' : _placedSignature;
    if (sig == _draftSavedSignature) return;
    _draftSavedSignature = sig;
    final store = (await storageFuture).liveDrafts;
    if (s.isGameOver || s.placed.isEmpty) {
      await store.clear(widget.myUserId, widget.game.id);
    } else {
      await store.save(widget.myUserId, widget.game.id, s.placed);
    }
  }

  /// Yeni senkron geldi: hamle sayısı arttıysa eğitim balonu sırasına sor.
  /// İLK senkron sayacı KURAR (geçmişin tamamı "az önce oynanmış" sayılmaz).
  Future<void> _ipucuKarar() async {
    final s = _controller.state;
    if (s.isGameOver) {
      _hints.disarm();
      return;
    }
    final storageFuture = widget.storage;
    if (storageFuture == null) return;
    final flags = (await storageFuture).flags;
    if (!mounted) return;
    // Son-raf joker balonu (25 Kasım 2026, web `OnlineGameScreen.tsx` ikizi):
    // sıra bende, torba boş, rafımda joker.
    final ben =
        _mySlot >= 0 && _mySlot < s.players.length ? s.players[_mySlot] : null;
    final jokerSonu = ben != null &&
        s.current == _mySlot &&
        hasJokerEndgame(s.bag.length, ben.rack.map((t) => t.letter));
    final secilen = await _hints.onMoves(
      moves: _moves.length,
      playerCount: s.players.length,
      wordPlaced: false,
      available: {
        OnboardingHintId.menu,
        if (zoomHintTarget((r, c) =>
                s.board[r][c] == null && s.placed[cellKey(r, c)] == null) !=
            null)
          OnboardingHintId.zoom,
        OnboardingHintId.hamleler,
        OnboardingHintId.torba,
        OnboardingHintId.mesaj,
        OnboardingHintId.joker,
      },
      jokerEndgame: jokerSonu,
      flags: flags,
    );
    if (secilen == null || !mounted) return;
    if (secilen == OnboardingHintId.zoom) {
      _zoomHintGoster();
      return;
    }
    _hintTimer?.cancel();
    setState(() => _uiHint = secilen);
    _hintTimer = Timer(onboardingHintMs(secilen), () {
      if (mounted) setState(() => _uiHint = null);
    });
  }

  // ── Oyun İçi Mesajlaşma — veri yükleme + Realtime ────────────────────────

  /// `online_game_states`'in aboneliğinden BAĞIMSIZ ayrı bir kanal (farklı
  /// tablo) — ilk yükte tüm sohbeti + mute/rapor setlerini çeker, sonrasında
  /// yeni mesajları INSERT olayıyla dinler (web'in aynı ayrımı).
  Future<void> _loadChat() async {
    await _fetchChat();
    final chat = widget.chat;
    if (chat == null || _mySlot < 0 || !mounted) return;
    _unsubscribeChat = chat.subscribe(widget.game.id, _onChatMessage);
  }

  /// Yalnızca VERİYİ tazeler — aboneliğe dokunmaz, bu yüzden ön plana
  /// dönüşte tekrar tekrar çağrılabilir.
  ///
  /// Oyun state'i üç yoldan kurtarılıyordu (Realtime + periyodik + resume,
  /// bkz. `didChangeAppLifecycleState`) ama sohbet YALNIZCA Realtime'a
  /// bağlıydı; oysa kaçırılan olayın kalıcı kaybolması iki tablo için de
  /// geçerli. Arka planda websocket askıya alınınca gelen mesaj hiç
  /// görünmüyor, tek çare ekrandan çıkıp girmekti — kullanıcı bunu iki
  /// cihazla yazışırken bildirdi (14 Ağustos 2026). Popup BİLEREK
  /// tetiklenmiyor (yalnızca `_onChatMessage` açar): arka planda biriken beş
  /// mesaj için beş popup değil, tek bir okunmamış rozeti.
  Future<void> _fetchChat() async {
    final chat = widget.chat;
    if (chat == null || _mySlot < 0) return;
    final results = await Future.wait<Object?>([
      chat.myMutes(),
      chat.myActiveReports(),
      chat.messages(widget.game.id),
      chat.chatLastReadAt(widget.game.id),
    ]);
    if (!mounted) return;
    final mutes = results[0] as Set<String>;
    final reported = results[1] as Set<String>;
    final rows = results[2] as List<OnlineGameMessageRow>?;
    final server = results[3] as ServerChatRead?;
    // Mesaj listesi okunamadıysa (null) eski liste KORUNUR ve okundu kararı
    // verilmez (`decideChatRead` → `rows: null`). 26 Eylül 2026'ya kadar
    // boş listeyle değiştiriliyordu: ön plana dönüş tazelemesi düşünce
    // ekrandaki sohbet siliniyordu (`ChatRepo.messages`in "UI eski listeyi
    // korur" sözleşmesi burada tutulmuyordu). Web ikizi aynı düzeltme.
    final msgs = rows == null
        ? null
        : [
            for (final r in rows)
              ChatMessage(
                  id: r.id,
                  senderUserId: r.senderUserId,
                  message: r.message,
                  createdAt: r.createdAt),
          ];
    _chatState.update(
        messages: msgs, mutedUserIds: mutes, reportedUserIds: reported);
    await _applyChatRead(msgs, server);
  }

  /// Okundu damgası 23 Eylül 2026'dan beri SUNUCUDA da (ROADMAP #34, web
  /// `OnlineGameScreen` → `decideChatRead`): iki kaynağın büyüğü alınır,
  /// geride kalan yetiştirilir. Eskiden yalnızca cihazdaydı — oyun bir
  /// cihazda ilk kez açılınca "ilk ziyaret" tohumu yeni gelmiş mesajları da
  /// okunmuş sayıyordu, bir cihazda okumak da ötekine ulaşmıyordu. Karar
  /// `util/chat_read.dart`te (saf fonksiyon, web ile aynı vakalar).
  ///
  /// Sessize alma kırmızı noktayı ETKİLEMEZ (15 Ağustos 2026, kullanıcı
  /// kararı) — mute yalnızca POPUP'ı bastırır. Gerekçe: oyunu bölen ve taciz
  /// vektörü olan şey popup; alttaki nokta rahatsız etmiyor ve kullanıcı
  /// susturduğu kişinin ne yazdığını görmek isteyebilir (şikayet için bile).
  Future<void> _applyChatRead(
      List<ChatMessage>? msgs, ServerChatRead? server) async {
    final storageFuture = widget.storage;
    final store = storageFuture == null ? null : (await storageFuture).chatRead;
    final localMs =
        store == null ? null : await store.lastReadAt(widget.game.id);
    final d = decideChatRead(
      server: server,
      localAt: localStampIso(localMs),
      rows: msgs == null
          ? null
          : [
              for (final m in msgs)
                ChatReadRow(
                    senderUserId: m.senderUserId, createdAt: m.createdAt)
            ],
      myUserId: widget.myUserId,
      nowIso: clock.now().toUtc().toIso8601String(),
      gameCreatedAt: widget.game.createdAt,
    );
    final writeLocal = d.writeLocal;
    if (writeLocal != null) {
      await store?.markRead(
          widget.game.id, DateTime.parse(writeLocal).millisecondsSinceEpoch);
    }
    final push = d.pushToServer;
    if (push != null) {
      unawaited(widget.chat?.markChatRead(widget.game.id, push));
    }
    final unread = d.unread;
    if (unread != null && mounted) _chatState.update(unreadCount: unread);
  }

  void _onChatMessage(OnlineGameMessageRow row) {
    if (!mounted) return;
    if (_chatState.messages.any((m) => m.id == row.id)) return;
    final msg = ChatMessage(
        id: row.id,
        senderUserId: row.senderUserId,
        message: row.message,
        createdAt: row.createdAt);
    _chatState.update(messages: [..._chatState.messages, msg]);

    if (_chatOpen) {
      unawaited(_markChatReadTo(row.createdAt));
      return;
    }
    // Nokta HER gönderen için artar; popup yalnızca susturulmamış kişiler
    // için açılır (bkz. _applyChatRead'deki gerekçe).
    _chatState.update(unreadCount: _chatState.unreadCount + 1);
    if (_chatState.mutedUserIds.contains(row.senderUserId)) return;
    _chatState.update(newMessagePopup: msg);
    if (!_popupDialogActive) unawaited(_showNewMessagePopup());
  }

  /// Okundu damgası hem cihaza hem sunucuya (web `markChatRead`). Sunucuya
  /// mesajın KENDİ `created_at`i gider (mikro saniyesiyle) — cihazdaki
  /// milisaniyeye kırpılmış hâli değil.
  ///
  /// [remote] `false`: damga bir mesajdan değil saatten geliyor (sohbet boş)
  /// — sunucuya GİTMEZ, web de boş sohbette yazmıyor. Cihaz saati sunucunun
  /// henüz ulaşmamış bir mesajını okunmuş saydırabilirdi.
  Future<void> _markChatReadTo(String iso, {bool remote = true}) async {
    if (remote) unawaited(widget.chat?.markChatRead(widget.game.id, iso));
    final storageFuture = widget.storage;
    if (storageFuture == null) return;
    final store = (await storageFuture).chatRead;
    await store.markRead(
        widget.game.id, DateTime.parse(iso).millisecondsSinceEpoch);
  }

  /// Sohbet penceresini açar — web `handleOpenMessaging`: tanıtımı hiç
  /// görmediyse önce kısa bir hoşgeldin diyaloğu (web `showChatIntro`).
  Future<void> _openMessaging() async {
    final storageFuture = widget.storage;
    final flags = storageFuture == null ? null : (await storageFuture).flags;
    if (!mounted) return;
    if (flags != null && !flags.seenChatIntro) {
      // Tek butonlu kart — web'de de buton TAM GENİŞLİK (showKInfo).
      await showKInfo(
        context,
        title: 'Oyun içi mesajlaşmaya hoşgeldiniz!',
        message: 'Buradan gruba mesaj atabilirsiniz. Mesaj herkesin ekranında '
            'popup şeklinde gözükür. Haydi, ilk mesajını gönder!',
        buttonLabel: 'DEVAM',
      );
      if (!mounted) return;
      await flags.markChatIntroSeen();
    }
    _openChatModal();
  }

  void _openChatModal() {
    setState(() => _chatOpen = true);
    _chatState.update(unreadCount: 0);
    final empty = _chatState.messages.isEmpty;
    final latest = empty
        ? DateTime.now().toUtc().toIso8601String()
        : _chatState.messages
            .reduce((a, b) => a.createdAt.compareTo(b.createdAt) > 0 ? a : b)
            .createdAt;
    unawaited(_markChatReadTo(latest, remote: !empty));
    showDialog<void>(
      context: context,
      builder: (_) => ListenableBuilder(
        listenable: _chatState,
        builder: (context, _) => ChatModal(
          messages: _chatState.messages,
          participants: _chatParticipants,
          myUserId: widget.myUserId,
          onSend: (text) => widget.chat!.send(widget.game.id, text),
          onOpenSettings: () => _openChatSettings(null),
          mutedUserIds: _chatState.mutedUserIds,
          reportedUserIds: _chatState.reportedUserIds,
          onOpenParticipantSettings: (id) => _openChatSettings(id),
          loadChatRulesVersion: () => widget.chat!.chatRulesVersion(),
          acceptChatRules: (v) => widget.chat!.acceptChatRules(v),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() => _chatOpen = false);
    });
  }

  void _openChatSettings(String? initialParticipantId) {
    showDialog<void>(
      context: context,
      builder: (_) => ListenableBuilder(
        listenable: _chatState,
        builder: (context, _) => ChatSettingsModal(
          gameId: widget.game.id,
          chat: widget.chat!,
          participants: [
            for (final p in _chatParticipants)
              if (p.userId != widget.myUserId) p
          ],
          mutedUserIds: _chatState.mutedUserIds,
          reportedUserIds: _chatState.reportedUserIds,
          initialParticipantId: initialParticipantId,
          onMuteChange: (targetUserId, muted) {
            final next = Set<String>.of(_chatState.mutedUserIds);
            muted ? next.add(targetUserId) : next.remove(targetUserId);
            _chatState.update(mutedUserIds: next);
          },
          onReported: (targetUserId) {
            // Rapor otomatik olarak hedefi de sessize alır (sunucu tarafı).
            final nextReported = Set<String>.of(_chatState.reportedUserIds)
              ..add(targetUserId);
            final nextMuted = Set<String>.of(_chatState.mutedUserIds)
              ..add(targetUserId);
            _chatState.update(
                reportedUserIds: nextReported, mutedUserIds: nextMuted);
          },
          onWithdrawn: (targetUserId) {
            final next = Set<String>.of(_chatState.reportedUserIds)
              ..remove(targetUserId);
            _chatState.update(reportedUserIds: next);
          },
        ),
      ),
    );
  }

  /// Yeni mesaj popup'ı — kapalıyken gelen bir mesajı gösterir. Popup
  /// AÇIKKEN bir mesaj daha gelirse yeni bir dialog route AÇILMAZ, aynı
  /// (Listenable ile canlı) dialog içeriği güncellenir (web'in tek
  /// `newMessagePopup` state alanının davranışı).
  Future<void> _showNewMessagePopup() async {
    _popupDialogActive = true;
    final result = await showDialog<String>(
      context: context,
      // Web'de bu popup'ın zemini TIKLANAMAZ (`fixed inset-0` kabında hiç
      // `onClick` yok) — kapatmanın tek yolu ✕ / CEVAP VER / KAPAT.
      // Flutter'ın varsayılanı ise `barrierDismissible: true`, yani ekranın
      // herhangi bir yerine dokunmak popup'ı kapatıyordu: kullanıcı için
      // bu, mesajın "kendiliğinden gidiyor" gibi görünmesi demek. İki
      // görünür buton olduğundan kapana kısılma riski YOK (bkz. Parça 85 —
      // ActionSheet'te zemin dokunuşu bilerek AÇIK bırakılmıştı, orada
      // aksiyonsuz çıkış için başka yol kalmıyordu).
      barrierDismissible: false,
      builder: (_) => ListenableBuilder(
        listenable: _chatState,
        builder: (context, _) {
          final popup = _chatState.newMessagePopup;
          final sender = popup == null
              ? null
              : _chatParticipants
                  .where((p) => p.userId == popup.senderUserId)
                  .firstOrNull;
          // Web'de başlık avatar + isim satırı (28px avatar, 14px kalın
          // isim), gövde düz mesaj metni, altta CEVAP VER (accent) + KAPAT.
          return KDialogCard(
            title: Row(children: [
              KAvatar(
                  url: sender?.avatarUrl,
                  name: sender?.name ?? 'Oyuncu',
                  size: 28),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(sender?.name ?? 'Oyuncu',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: kText))),
            ]),
            content: Text(popup?.message ?? '', style: kDialogBodyStyle),
            actions: [
              kDialogButton(
                label: 'KAPAT',
                onPressed: () => Navigator.of(context).pop('close'),
              ),
              kDialogButton(
                label: 'CEVAP VER',
                variant: NeoButtonVariant.accent,
                onPressed: () => Navigator.of(context).pop('reply'),
              ),
            ],
          );
        },
      ),
    );
    _popupDialogActive = false;
    final closedPopup = _chatState.newMessagePopup;
    _chatState.update(unreadCount: 0, newMessagePopup: null);
    if (closedPopup != null) {
      unawaited(_markChatReadTo(closedPopup.createdAt));
    }
    if (result == 'reply' && mounted) _openChatModal();
  }

  // HA2-W1 (17 Ara 2026): üst üste binen `_refresh`ler (Realtime + ön plan +
  // gönderim sonrası) SIRASIZ dönebiliyor; geç dönen ESKİ yanıt, ondan sonra
  // başlamış ve uygulanmış YENİ yanıtın üstüne yazıp tahtayı bir hamle geri
  // götürüyordu. Başlama numarası uygulanmış en büyükten küçük olan yanıt
  // hiçbir şeye dokunmaz (YZ/zaman aşımı tetiklemesi dahil). Web ikizi
  // `OnlineGameScreen.tsx` `refresh` (`refreshSeq`/`appliedSeq`).
  int _refreshSeq = 0;
  int _appliedSeq = 0;

  Future<void> _refresh() async {
    if (_mySlot < 0) return;
    final mySeq = ++_refreshSeq;
    final snap = await widget.onlineGames.loadGame(widget.game.id);
    if (!mounted) return;
    if (mySeq < _appliedSeq) return;
    if (snap == null) {
      // Sunucuya ulaşılamadı. Zaten yüklenmiş bir ekran varsa ona
      // DOKUNMUYORUZ (bayat veri, hiç veriden iyidir) — ama ilk yüklemede
      // korunacak bir şey YOK ve ekran sonsuz "Yükleniyor…"da asılı
      // kalıyordu (14 Ağustos 2026, cihaz testi: uçak modunda listeden
      // Canlı bir oyuna dokunmak).
      if (!_loaded) setState(() => _loadFailed = true);
      return;
    }
    final turnAdvanced = snap.state.turnCount > state.turnCount;
    // Taslak kuralı (kelimeki_core `engine/live_draft.dart`): İLK senkronda bu
    // cihazdaki kayıtlı taslak, sonrakilerde ekrandaki taslak aynı kuralla
    // sınanır — YALNIZCA hücre çakışması ya da raf uyuşmazlığı atar.
    Placed? savedDraft;
    final storageFuture = widget.storage;
    if (!_loaded && storageFuture != null) {
      try {
        savedDraft = await (await storageFuture)
            .liveDrafts
            .load(widget.myUserId, widget.game.id);
      } catch (e) {
        debugPrint('[Kelimeki] taslak okunamadı: $e');
      }
      if (!mounted) return;
      if (mySeq < _appliedSeq) return;
    }
    _appliedSeq = mySeq;
    final draftBefore = state.placed.isNotEmpty ? state.placed : savedDraft;
    if (draftBefore != null &&
        !shouldKeepDraft(draftBefore, snap.state.board, snap.myRack) &&
        discardedByOpponent(draftBefore, snap.state.board, _mySlot)) {
      _draftNote = 'Rakibin hamlesi taslağınla çakıştı, taşların rafa döndü.';
    }
    _controller.dispatch(SyncOnlineStateAction(
      publicState: snap.state,
      myRack: snap.myRack,
      mySlotIndex: _mySlot,
      savedDraft: savedDraft,
    ));
    // Rakip AYNI ANDA oynadıysa reducer'ın `turnAdvanced` dalı deneme
    // taşlarını rafa geri döndürüp rafı sunucudakiyle değiştiriyor — yani
    // sürüklenen kaynak (tahtadaki taslak taş ya da rafın o slotu) artık
    // ilk seçildiği şey olmayabilir. Sürüklemeyi burada bitirmezsek hayalet
    // taş silinmiş bir taslağı göstermeye devam eder. Kullanıcı gerçek bir
    // oyunda tam bunu bildirdi (bkz. mobile/CLAUDE.md, Parça 58).
    if (turnAdvanced && _dragRef != null) _cancelTileDrag();
    setState(() {
      _moves = snap.moves;
      _loaded = true;
      _loadFailed = false;
    });
    unawaited(_persistDraft());
    unawaited(_ipucuKarar());

    if (snap.state.isGameOver) return;

    // YZ turunu tetiklemenin TEK yolu burası (web kararı): sıra bir YZ
    // koltuğuna geçtiği an, o değişikliği yapan oyuncunun ekranı zaten
    // abone olduğundan kendi hamlesinin Realtime yankısı bunu hemen
    // çalıştırır. Birden fazla istemci tetiklese de submit_move'un satır
    // kilidi çifte oynamayı engelliyor.
    final cur = snap.state.current;
    final currentSlot = (cur >= 0 && cur < widget.game.slots.length)
        ? widget.game.slots[cur]
        : null;
    if (currentSlot != null && currentSlot.isAi && !_aiTriggering) {
      _aiTriggering = true;
      widget.onlineGames
          .triggerAiTurn(widget.game.id)
          .catchError((Object e) => debugPrint('[Kelimeki] YZ turu: $e'))
          .whenComplete(() => _aiTriggering = false);
    }

    // Sırası gelenin 48 saatlik süresi dolduysa otomatik teslim (dolmadıysa
    // no-op) — herhangi bir katılımcının ekranı açıkken taraması, oyunun
    // kalıcı asılı kalmasını önler.
    if (!_timeoutChecking) {
      _timeoutChecking = true;
      widget.onlineGames
          .sweepTurnTimeout(widget.game.id)
          .catchError((Object e) => debugPrint('[Kelimeki] süre taraması: $e'))
          .whenComplete(() => _timeoutChecking = false);
    }
  }

  // ── Politika ────────────────────────────────────────────────────────────

  Player? get _me => (_mySlot >= 0 && _mySlot < state.players.length)
      ? state.players[_mySlot]
      : null;

  /// Sunucuya GÖNDERİM yapan eylemler (OYNA/PAS GEÇ/DEĞİŞTİR) — gerçekten
  /// sıra bende mi.
  bool get _canAct =>
      _loaded && !state.isGameOver && state.current == _mySlot && _me != null;

  /// Salt YEREL düzenleme (taş koy/geri al/karıştır) — sıra bende olmasa da
  /// serbest: rakibi/YZ'yi beklerken kelime denemek (web "egzersiz" kararı).
  /// Rakip oynayınca SYNC_ONLINE_STATE'in turnAdvanced dalı deneme taşlarını
  /// rafa geri döndürür.
  bool get _canEdit => _loaded && !state.isGameOver && _me != null;

  bool get _isAiTurn {
    if (_canAct || state.isGameOver) return false;
    final cur = state.current;
    if (cur < 0 || cur >= widget.game.slots.length) return false;
    return widget.game.slots[cur].isAi;
  }

  String get _currentName {
    final cur = state.current;
    if (cur < 0 || cur >= state.players.length) {
      return _isAiTurn ? 'Yapay Zeka' : 'Rakip';
    }
    return state.players[cur].name;
  }

  PlayerColor _colorOf(int i) =>
      playerColors[state.players[i].colorIndex % playerColors.length];

  /// Web `moveStatus` — köşe/ilk-hamle kontrolleri HER ZAMAN benim koltuğuma
  /// göre (sıra bende olmasa da doğru geri bildirim), bu yüzden `current`
  /// geçici olarak sabitlenmiş bir kopya üzerinden hesaplanır.
  MoveStatus? get _moveStatus => _mySlot < 0
      ? null
      : computeMoveStatus(state.copyWith(current: _mySlot), widget.words);

  /// `online_game_states` mesaj taşımaz (SYNC her senkronda siler) — yerel
  /// oyundaki gibi anlamlı bir satır göstermek için son hamle
  /// `online_game_moves`'tan reducer'ın AYNI şablonlarıyla metne çevrilir.
  ({String text, MessageKind kind}) get _lastMoveMessage {
    if (_moves.isEmpty) {
      final starter = state.players.isEmpty ? '' : state.players[0].name;
      return (
        text: '$starter, kendi köşenden bir kelime kur.',
        kind: MessageKind.none
      );
    }
    final row = _moves.last;
    final mover =
        (row.playerIndex >= 0 && row.playerIndex < state.players.length)
            ? state.players[row.playerIndex].name
            : 'Oyuncu';
    switch (row.action) {
      case 'pass':
        return (text: '$mover pas geçti.', kind: MessageKind.warn);
      case 'exchange':
        return (
          text: '$mover ${row.tileCount} taş değiştirdi ve sırasını kullandı.',
          kind: MessageKind.warn
        );
      case 'surrender':
        return (text: '$mover teslim oldu.', kind: MessageKind.warn);
    }
    final finishBonus = jokerFinishBonus(row.finishJokerCount);
    final finishNote =
        finishBonus > 0 ? ' (jokerli bitiş bonusu +$finishBonus)' : '';
    // Bingo notu — reducer'ın PLAY şablonuyla BİREBİR aynı olmak zorunda
    // (bkz. kelimeki_core/lib/src/engine/reducer.dart). Bayrak zaten satırda
    // geliyor; `bingoBonus` puanı `row.points`'in içinde, not onu açıklıyor.
    final bingoNote = row.bingo ? ' (Bingo bonusu +$bingoBonus)' : '';
    final shares = row.lostShares;
    final bonusNote = shares.isEmpty
        ? ''
        : ' (${shares.map((s) => '${s.amount} puanı ${s.to >= 0 && s.to < state.players.length ? state.players[s.to].name : 'Oyuncu'} kaptı').join(', ')})';
    final pts = row.points - finishBonus;
    return (
      text:
          '$mover: +$pts puan$bonusNote$bingoNote$finishNote Kelimeler: ${row.words.join(', ')}',
      kind: MessageKind.ok
    );
  }

  // ── Eylemler ────────────────────────────────────────────────────────────

  // `_setMessage` kaldırıldı (14 Ağustos 2026): bu ekranın YAZDIĞI her mesaj
  // bir gönderim/doğrulama sonucuydu ve hepsi artık `_submitError`e gidiyor.
  // `state.message` yalnızca reducer'ın kendi anlatımını taşıyor.

  Future<void> _handlePlay() async {
    final me = _me;
    // `state.placed.isEmpty` BİLEREK burada YOK: boş taslakta sessizce
    // dönmek, bir alttaki `validatePlacement`ın ürettiği "Harf
    // yerleştirilmedi." mesajını ulaşılamaz kılardı (web'de o mesaj
    // görünüyor). Yerel ekranın karşılığı reducer'ın PLAY dalı.
    if (!_canAct || _busy || me == null) return;

    // Tek yerel doğrulama — web'in structural+remote iki adımının mobil
    // karşılığı (bkz. dosya başındaki "bilinçli sapma" notu).
    final pinned = state.copyWith(current: _mySlot);
    final result = validatePlacement(state.board, state.placed, _mySlot,
        me.corners, isFirstMove(pinned), widget.words);
    if (!result.valid) {
      setState(() => _submitError = result.reason ?? 'Geçersiz hamle.');
      return;
    }

    final basePts = calcScore(state.board, state.placed, state.bonuses);
    final placedCoords = [for (final k in state.placed.keys) parseKey(k)];
    final split = computeInvasionSplit(
        placedCoords, _mySlot, state.players, basePts, state.board);

    if (split.shares.isNotEmpty) {
      final ok = await showInvasionConfirm(context,
          score: basePts, shares: split.shares, players: state.players);
      if (!ok || !mounted) return;
    }

    final wordScores =
        calcWordRawScores(state.board, state.placed, state.bonuses);
    final placements = [
      for (final e in state.placed.entries)
        () {
          final (r, c) = parseKey(e.key);
          return <String, Object?>{
            'r': r,
            'c': c,
            'letter': e.value.letter,
            if (e.value.wild) 'wild': true,
            if (e.value.wildLetter != null) 'wildLetter': e.value.wildLetter,
          };
        }(),
    ];

    setState(() => _busy = true);
    try {
      await widget.onlineGames.submitMove(
        gameId: widget.game.id,
        action: 'play',
        placements: placements,
        words: result.words ?? const [],
        wordScores: [for (final w in wordScores) w.toJson()],
        basePoints: basePts,
        lostShares: [
          for (final s in split.shares) {'to': s.index, 'amount': s.amount}
        ],
        // Anahtar TURU ve TAŞLARI birlikte kodluyor: aynı hamlenin ikinci
        // denemesi aynı id'yi taşır, değiştirilen hamle yeni id alır.
        moveId: _moveIdFor('play|${state.turnCount}|'
            '${placements.map((p) => '${p['r']},${p['c']},${p['letter']},'
                '${p['wildLetter'] ?? ''}').join(';')}'),
      );
      _moveIdTemizle();
      await _syncAfterSubmit();
    } catch (e) {
      if (mounted) setState(() => _submitError = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handlePass() async {
    if (!_canAct || _busy) return;
    final ok = await showKConfirm(
      context,
      title: 'Pas Geçiyorsun!',
      message:
          'Pas geçmek istediğinden emin misin? Sıran diğer oyuncuya geçer.',
      confirmLabel: 'PAS GEÇ',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.onlineGames.submitMove(
        gameId: widget.game.id,
        action: 'pass',
        moveId: _moveIdFor('pass|${state.turnCount}'),
      );
      _moveIdTemizle();
      await _syncAfterSubmit();
    } catch (e) {
      if (mounted) setState(() => _submitError = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Oyun bitince OYNA'nın yerini alan "TEKRAR OYNA": onay → biten oyunun
  /// kadrosuyla (bkz. `rematchSlots`) yeni bir Canlı oyun → insan koltuklarına
  /// davet gider (`create_online_game` + `notify-game-invite`). Sunucu reddi
  /// (ör. artık arkadaş değilsiniz) olduğu gibi gösterilir.
  Future<void> _handleRematch() async {
    if (_busy) return;
    final withAi = widget.game.slots.any((s) => s.isAi);
    // Plan (13 Ekim 2026, S2; web `openRematch`): rakipler arkadaş mı? Hepsi
    // arkadaşsa bugünkü akış, değilse yabancı koltukları açık koltuğa döner
    // (`create_random_game`). Liste OKUNAMAZSA (`null`) bugünkü akış. Okuma
    // sürerken `_busy` yeniden girişi (çift dokunuş) engeller.
    setState(() => _busy = true);
    Map<String, String>? friends;
    try {
      friends = await widget.friends?.rematchFriends();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    final plan = buildRematchPlan(widget.game.slots, widget.myUserId, friends);
    // Eylem SAĞDA, Vazgeç solda (Parça 284) — showKConfirm bunu garanti eder.
    final ok = await showKConfirm(
      context,
      title: 'Tekrar Oyna',
      message: rematchConfirmText(plan, hasAi: withAi),
      confirmLabel: 'TEKRAR OYNA',
    );
    if (!ok || !mounted) return;
    // Engellediğim biri kadrodaysa oyun KURULMAZ (13 Ekim 2026, kullanıcı
    // kararı; web `OnlineGameScreen.tsx` → `blocked` fazı): önce engel
    // kaldırılır. Engel Ayarları kapanınca liste YENİDEN okunur — kalktıysa
    // rövanş devam eder, hâlâ engelli biri varsa aynı uyarı döner (web ile
    // aynı). Kural `rematchBlockedOpponents`ta.
    final chat = widget.chat;
    while (chat != null) {
      final blocked =
          await chat.rematchBlockedNames(widget.game.slots, widget.myUserId);
      if (!mounted) return;
      if (blocked.isEmpty) break;
      final openSettings = await showKConfirm(
        context,
        title: 'Tekrar Oyna',
        message: rematchBlockedMessage(blocked),
        confirmLabel: 'ENGEL AYARLARI',
      );
      if (!openSettings || !mounted) return;
      await showBlockedUsers(context, chat: chat);
      if (!mounted) return;
    }
    setState(() => _busy = true);
    String? error;
    ({String title, String body})? notice;
    try {
      if (plan.random) {
        // Sunucu saf rastgele kadroda uygun ilana KATILABİLİR; sonuç metni iki
        // dalı ayırır (web `rematchSentNotice`).
        final r = await widget.onlineGames
            .createRandom(widget.game.playerCount, plan.slots);
        notice = rematchSentNotice(plan, joined: r.joined, started: r.started);
      } else {
        await widget.onlineGames.create(widget.game.playerCount, plan.slots);
      }
    } catch (e) {
      // LiveGameCreateForm ile AYNI helper: `create_online_game`in Türkçe
      // reddini (PostgrestException.message) ham `toString()` gürültüsü
      // olmadan gösterir.
      error = friendErrorText(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    await showKInfo(
      context,
      title: error == null && notice != null ? notice.title : 'Tekrar Oyna',
      message: error ??
          notice?.body ??
          'Davetiniz gönderilmiştir.\n\n'
              '${plan.friendNames.join(', ')} yanıt verince oyun başlayacak.'
              '${withAi ? ' 4. koltuk Yapay Zeka.' : ''}',
      // web'de bu iki durum AYRI dallar: gönderim başarılıysa "Tamam",
      // sunucu reddettiyse "Kapat" (OnlineGameScreen.tsx, `sent` vs `error`
      // fazı). Port ikisini tek diyalogda birleştirdiğinden etiket içeriğe
      // göre seçiliyor.
      buttonLabel: error == null ? 'TAMAM' : 'KAPAT',
    );
    // Başarıda listeye dön — yeni oyun "Rakip Bekleniyor" kovasında görünür.
    if (error == null && mounted) Navigator.of(context).pop();
  }

  Future<void> _handleConfirmSwap() async {
    final me = _me;
    if (!_canAct || _busy || me == null || state.swapSelection.isEmpty) return;
    // ⚠ Aynı sınıf yarış: `swapSelection` seçildiği andaki rafın
    // indeksleri. Aradan sunucudan bir durum güncellemesi geçtiyse (ör.
    // zaman aşımı teslimi) indeks sınır dışına düşebilir. Eksik harfle
    // göndermek YANLIŞ olurdu — o yüzden filtrelemiyoruz, gönderimi
    // İPTAL ediyoruz; kullanıcı güncel rafta yeniden seçer.
    if (state.swapSelection.any((i) => i < 0 || i >= me.rack.length)) return;
    final letters = [for (final i in state.swapSelection) me.rack[i].letter];
    setState(() => _busy = true);
    try {
      await widget.onlineGames.submitMove(
        gameId: widget.game.id,
        action: 'exchange',
        exchangeLetters: letters,
        moveId: _moveIdFor('exchange|${state.turnCount}|${letters.join()}'),
      );
      _moveIdTemizle();
      // Başarılı gönderimde swap modundan çık — sunucu senkronu zaten
      // rafı yenileyecek (web aynı sırayı izliyor). ⚠ Çıkış senkrondan
      // ÖNCE: senkron swap modunu kendisi sıfırlıyorsa, sonradan gelen
      // toggle modu yeniden AÇARDI. HA2-W2 (17 Ara 2026): `await
      // submitMove` sürerken araya bir Realtime/ön plan senkronu girip modu
      // ZATEN kapatmış olabilir — toggle onu rakibin sırasında yeniden
      // açıyordu. Koşullu: denetleyicinin state'i eşzamanlı, okuma yarışsız
      // (web aynı kararı sarmalayıcıdaki `EXIT_SWAP_MODE` ile veriyor).
      if (mounted && state.swapMode) {
        _controller.dispatch(const ToggleSwapModeAction());
      }
      await _syncAfterSubmit();
    } catch (e) {
      if (mounted) setState(() => _submitError = _errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Ağ katmanı hatası → ne olduğunu anlatan metin; sunucunun KENDİ reddi
  /// ("Sıra sende değil." gibi) olduğu gibi gösterilir (bkz.
  /// `util/offline_notice.dart`, web ile aynı ayrım).
  String _errorText(Object e) {
    if (isNetworkError(e)) return kOfflineMoveNotice;
    // ⚠ Sunucunun kendi reddi buraya `ServerRejection` olarak geliyor ve
    // `toString()`i YALNIZCA mesajı veriyor (bkz. `data/online_api.dart`).
    // 11 Eylül 2026'ya kadar ham `PostgrestException` dökümü ekrana
    // düşüyordu: *"PostgrestException(message: Sıra sende değil., code:
    // P0001, details: Bad Request…)"* — kullanıcı iPhone'da gördü.
    return friendlyErrorMessage(e,
        surface: 'hamle', fallback: 'Hamle gönderilemedi.');
  }

  /// Bekleyen gönderimin idempotency anahtarı ve hangi hamleye ait olduğu.
  ///
  /// NEDEN VAR (11 Eylül 2026): kullanıcı taşları koyup OYNA'ya bastı,
  /// ekranda "Sıra sende değil." gördü, ama hamle SUNUCUDA İŞLENMİŞTİ.
  /// Sunucunun idempotency kontrolü doğru yerde duruyor (turn kontrolünden
  /// ÖNCE), ama her gönderim taze bir UUID ürettiğinden ikinci deneme
  /// sunucuya YENİ bir hamle gibi görünüyordu → sıra çoktan geçtiği için
  /// sahte ret.
  ///
  /// ⚠ Anahtar hamleye BAĞLI: aynı taşlar yeniden gönderilirse aynı id
  /// (sunucu "zaten işledim" der), oyuncu taşları DEĞİŞTİRİRSE yeni id
  /// (o gerçekten yeni bir hamledir). Başarıda temizlenir.
  String? _moveId;
  String? _moveKey;

  String _moveIdFor(String key) {
    if (_moveKey != key) {
      _moveKey = key;
      _moveId = uuidV4();
    }
    return _moveId!;
  }

  /// Başarılı gönderimden SONRA sunucu durumunu hemen okur; `_busy` ancak
  /// ondan sonra düşer (29 Eylül 2026, web ikizi `syncAfterSubmit`,
  /// `OnlineGameScreen.tsx`). Kullanıcı web'de bildirdi: hamle sunucuya TEK
  /// kez yazılmıştı ama ekran yalnızca Realtime yankısını beklediğinden,
  /// soket arka planda düşmüşse taslak taşlar tahtada ve OYNA etkin
  /// kalıyordu; ikinci basış (yeni `move_id`) gerçek bir "Sıra sende
  /// değil." alıyordu. `_refresh` → `loadGame` kendi zaman aşımını taşıyor
  /// ve hata fırlatmıyor, bekleme sonsuz olamaz.
  Future<void> _syncAfterSubmit() async {
    if (!mounted) return;
    await _refresh();
  }

  void _moveIdTemizle() {
    _moveKey = null;
    _moveId = null;
  }

  void _openPlayerCard(int index) {
    final stats = widget.stats;
    if (stats == null) return;
    if (index < 0 || index >= widget.game.slots.length) return;
    final slot = widget.game.slots[index];
    if (slot.isAi || slot.userId == null) return;
    unawaited(showPlayerScoreCard(
      context,
      stats: stats,
      userId: slot.userId!,
      name: slot.name ??
          (index < state.players.length ? state.players[index].name : 'Oyuncu'),
      avatarUrl: slot.avatarUrl,
      games: widget.games,
      friends: widget.friends,
      auth: widget.auth,
    ));
  }

  // ── Dokunuş/sürükleme (game_screen.dart ile bilinçli aynı) ──────────────

  Future<void> _tapPlacedTile(int r, int c, Tile placedTile) async {
    if (!_canEdit) return;
    // Taşa dokunuş çift BAŞLATAMAZ; joker penceresi ANINDA açılır —
    // gerekçe game_screen.dart'ın aynı dalında.
    _zoom.markUnpairableTap();
    if (placedTile.wild) {
      final choice = await showWildLetterSheet(context, editing: true);
      if (choice == null) return;
      if (choice.recallRequested) {
        _controller.dispatch(RecallCellAction(r: r, c: c));
      } else if (choice.letter != null) {
        _controller.dispatch(
            SetWildLetterAction(r: r, c: c, wildLetter: choice.letter!));
      }
    } else {
      _controller.dispatch(RecallCellAction(r: r, c: c));
    }
  }

  /// **Iskalanan dokunuşu kurtarır** — taslak sürerken oynanmış bir taşa
  /// dokunulduğunda, komşusundaki taslak taşını hedef sayar.
  ///
  /// NEDEN (24 Ağustos 2026, kullanıcı Android'de bildirdi): tahta hücresi
  /// ~24 px ve parmağın bildirdiği temas MERKEZİ nişan alınan noktanın
  /// altında kalıyor, yani taslak taşını geri almak için dokunan kullanıcı
  /// sık sık komşu (oynanmış) taşa isabet ediyor. Hücreyi büyütmek mümkün
  /// değil — ama taslak sürerken oynanmış taşlar ZATEN ölü (anlam penceresi
  /// o sırada açılmıyor), yani onların alanını taslak taşına devretmek
  /// bedava.
  ///
  /// ⚠ YALNIZCA OYNANMIŞ hücrelerden çağrılır; BOŞ hücrelere hiç
  /// dokunulmaz — yoksa kelimeyi dizerken bir sonraki harfi yan hücreye
  /// koymak zorlaşırdı.
  ///
  /// Belirsizlikte TAHMİN ETMEZ: bir oynanmış taşın İKİ yanında birden
  /// taslak olabilir (tam da "iki kelimenin birleştiği yer" durumu —
  /// mevcut bir taşın altına ve üstüne harf koymak). O zaman dokunuş
  /// noktasına en yakın olan seçilir; mesafeler eşitse ya da ızgara
  /// ölçülemiyorsa hiçbir şey yapılmaz.
  (int, int)? _nearbyDraftCell(int r, int c, Offset global) {
    final adaylar = <(int, int)>[];
    void ekle(int rr, int cc) {
      if (rr < 0 || rr >= boardSize || cc < 0 || cc >= boardSize) return;
      if (state.placed[cellKey(rr, cc)] != null) adaylar.add((rr, cc));
    }

    ekle(r - 1, c);
    ekle(r + 1, c);
    ekle(r, c - 1);
    ekle(r, c + 1);
    if (adaylar.isEmpty) return null;
    if (adaylar.length == 1) return adaylar.first;

    final grid = _boxOf(_gridKey);
    if (grid == null) return null;
    final local = grid.globalToLocal(global);
    const gap = 3.0;
    final strideX = (grid.size.width + gap) / boardSize;
    final strideY = (grid.size.height + gap) / boardSize;
    double uzaklik((int, int) a) {
      final cx = a.$2 * strideX + (strideX - gap) / 2;
      final cy = a.$1 * strideY + (strideY - gap) / 2;
      return (local - Offset(cx, cy)).distanceSquared;
    }

    adaylar.sort((a, b) => uzaklik(a).compareTo(uzaklik(b)));
    // ⚠ PAY ŞART, çıplak `<` DEĞİL — CI yakaladı (24 Ağustos 2026): hücrenin
    // TAM ORTASINA dokunulduğunda iki mesafe matematiksel olarak eşit ama
    // kayan noktada ~1e-13 farkla biri "daha yakın" çıkıyor ve tahmin
    // etmeme kuralı sessizce deliniyordu. 0.8 (kare mesafede) ≈ 1.5 px'lik
    // gerçek bir kayma demek: gürültü altta kalır, kasıtlı bir kayma geçer.
    return uzaklik(adaylar[0]) < uzaklik(adaylar[1]) * 0.8 ? adaylar[0] : null;
  }

  Future<void> _handleCellTap(int r, int c, Offset global) async {
    final k = cellKey(r, c);
    // Çift dokunuşla zoom — kapsam/gerekçe game_screen.dart'ın aynı
    // dalında: çiftin İKİNCİSİ yutulur, İLKİNİN yaptığı iş kalır; çift
    // yalnızca boş kareye dokunuşla başlar.
    if (state.board[r][c] == null) {
      if (_registerZoomTap(global)) return;
      if (state.placed[k] == null) _zoom.registerPairableTap(global);
    } else {
      _zoom.markUnpairableTap();
    }
    if (state.board[r][c] != null) {
      // Taslak hamle sürerken anlam penceresi AÇILMAZ, onun yerine
      // ıskalama kurtarma çalışır — gerekçe ve kullanıcının bildirimi
      // `game_screen.dart`'ın aynı dalında (iki ekran deseni paylaşıyor).
      if (state.placed.isNotEmpty) {
        final hedef = _nearbyDraftCell(r, c, global);
        if (hedef != null) {
          await _tapPlacedTile(
              hedef.$1, hedef.$2, state.placed[cellKey(hedef.$1, hedef.$2)]!);
        }
        return;
      }
      final store = widget.meanings;
      if (store == null) return;
      await showMeaningModal(
          context,
          store.lookup,
          isUnavailable: () => store.unavailable,
          [
            fullWordAt(state.board, const {}, r, c, 0, 1),
            fullWordAt(state.board, const {}, r, c, 1, 0),
          ]);
      return;
    }
    final placedTile = state.placed[k];
    if (placedTile != null) {
      await _tapPlacedTile(r, c, placedTile);
      return;
    }
    if (!_canEdit || state.swapMode) return;

    // BOŞ hücreye ıskalayan dokunuş da kurtarılır — YALNIZCA seçim yokken
    // (`game_screen.dart`'taki aynı gerekçe ve aynı dar koşul; 27 Ağustos
    // 2026, kullanıcı: *"tahtaya konan taşı kaldırmak için ilk tıklama
    // yakalamıyor"*). Seçili taş varken davranış DEĞİŞMEZ, yoksa kelimeyi
    // dizerken komşu hücreye harf koymak zorlaşırdı.
    if (state.selectedTile == null && state.placed.isNotEmpty) {
      final hedef = _nearbyDraftCell(r, c, global);
      if (hedef != null) {
        await _tapPlacedTile(
            hedef.$1, hedef.$2, state.placed[cellKey(hedef.$1, hedef.$2)]!);
        return;
      }
    }

    final me = _me!;
    final selIdx = state.selectedTile;
    final sel = (selIdx != null && selIdx >= 0 && selIdx < me.rack.length)
        ? me.rack[selIdx]
        : null;
    if (sel != null && sel.letter == '?') {
      // Joker penceresi ANINDA açılır, zoom'la ilişkisi yok — gerekçe
      // game_screen.dart'ın aynı dalında. Modal açıldı → zincir kır.
      _zoom.markUnpairableTap();
      final choice = await showWildLetterSheet(context);
      if (choice?.letter == null) return;
      _controller
          .dispatch(PlaceTileAction(r: r, c: c, wildLetter: choice!.letter));
      return;
    }
    _controller.dispatch(PlaceTileAction(r: r, c: c));
  }

  /// Çift dokunuş kontrolü — game_screen.dart'taki eşinin aynısı.
  bool _registerZoomTap(Offset global) {
    if (clock.now().isBefore(_swallowTapsUntil)) return true;
    if (!_zoom.tryCompletePair(global)) return false;
    _toggleZoomAt(global);
    return true;
  }

  /// Zoom balonunu göster — karar ve sayaç eğitim balonu sırasında
  /// (`_ipucuKarar`); `game_screen.dart`'ın aynı dalı.
  void _zoomHintGoster() {
    setState(() => _zoomHint = true);
    // Balon kendi kendine kapanır (16 Eylül 2026) — gerekçe ve "denedi
    // SAYILMAZ" kuralı `kZoomHintAutoHide`ın başında.
    _zoomHintTimer?.cancel();
    _zoomHintTimer = Timer(kZoomHintAutoHide, () {
      if (!mounted) return;
      setState(() => _zoomHint = false);
    });
  }

  void _zoomDenendiIsaretle() {
    _zoomHintTimer?.cancel();
    _zoomHintTimer = null;
    if (_zoomHint) setState(() => _zoomHint = false);
    final storageFuture = widget.storage;
    if (storageFuture == null) return;
    unawaited(storageFuture.then((s) => s.flags.markZoomTried()));
  }

  void _toggleZoomAt(Offset global) {
    _zoomDenendiIsaretle();
    final grid = _boxOf(_gridKey);
    if (grid == null) return;
    // ⚠ Ölçeklenen kutu ızgara DEĞİL tahtanın kendisi — gerekçe
    // game_screen.dart'ın ikizindeki not (2 Eylül 2026).
    final vp = _boxOf(_viewportKey);
    _zoom.toggleAt(
      grid.globalToLocal(global) + const Offset(kBoardPad, kBoardPad),
      vp?.size ?? grid.size,
    );
  }

  RenderBox? _boxOf(GlobalKey key) =>
      key.currentContext?.findRenderObject() as RenderBox?;

  double _liftedY(double y) {
    // Görünür kare varsa ONUN üstüne kırp (zoom — bkz. game_screen.dart).
    final box = _boxOf(_viewportKey) ?? _boxOf(_gridKey);
    final lifted = y - kDragLift;
    if (box == null) return lifted;
    final top = box.localToGlobal(Offset.zero).dy;
    return lifted < top + 1 ? top + 1 : lifted;
  }

  (int, int)? _cellAtGlobal(Offset global) {
    final grid = _boxOf(_gridKey);
    if (grid == null) return null;
    // ZOOM KAPISI — gerekçe game_screen.dart'ın aynı dalında: görünür kare
    // dışına düşen nokta hücre DEĞİLDİR (raf-üstü bırakma tuzağı).
    final vp = _boxOf(_viewportKey);
    if (vp != null) {
      final vLocal = vp.globalToLocal(global);
      if (vLocal.dx < 0 ||
          vLocal.dy < 0 ||
          vLocal.dx >= vp.size.width ||
          vLocal.dy >= vp.size.height) {
        return null;
      }
    }
    final local = grid.globalToLocal(global);
    if (local.dx < 0 ||
        local.dy < 0 ||
        local.dx >= grid.size.width ||
        local.dy >= grid.size.height) {
      return null;
    }
    const gap = 3.0;
    final strideX = (grid.size.width + gap) / boardSize;
    final strideY = (grid.size.height + gap) / boardSize;
    final c = (local.dx / strideX).floor().clamp(0, boardSize - 1);
    final r = (local.dy / strideY).floor().clamp(0, boardSize - 1);
    return (r, c);
  }

  bool _rackContains(Offset global) {
    final box = _boxOf(_rackKey);
    if (box == null) return false;
    return (box.localToGlobal(Offset.zero) & box.size).contains(global);
  }

  bool _isCellFreeFor(_DragSource source, int r, int c) {
    if (source is _PlacedSource && source.r == r && source.c == c) return false;
    return state.board[r][c] == null && state.placed[cellKey(r, c)] == null;
  }

  // ── Tahta pan'i + kenar/boşluk dokunuşları — game_screen.dart ile aynı ─
  void _boardPointerDown(PointerDownEvent e) {
    if (_dragRef != null) return;
    // Dokunuş adayı: hücre dışına (boşluk/çerçeve) düşen dokunuşlar da
    // zoom jestine sayılır — gerekçe game_screen.dart'ın aynı dalında.
    _boardTapDown = e.position;
    if (!_zoom.zoomed || _panRef != null) return;
    setState(() => _panRef = BoardPanRef(e.position));
  }

  void _boardPointerMove(PointerMoveEvent e) {
    final down = _boardTapDown;
    if (down != null &&
        (e.position - down).distance >= dragThresholdFor(e.kind)) {
      _boardTapDown = null;
    }
    final p = _panRef;
    if (p == null) return;
    if (!p.moved) {
      if ((e.position - p.start).distance < dragThresholdFor(e.kind)) return;
      p.moved = true;
    }
    final grid = _boxOf(_gridKey);
    if (grid == null) return;
    _zoom.panBy(e.delta, _boxOf(_viewportKey)?.size ?? grid.size);
  }

  void _boardPointerUp(PointerUpEvent e) {
    final down = _boardTapDown;
    _boardTapDown = null;
    _endBoardPan();
    if (down == null) return;
    // Karar İNİŞ noktasına göre: hücrenin tap tanıyıcısı jestin sahibi
    // olup olmadığına inişte karar verir — parmak hücrede inip boşlukta
    // kalkarsa hücre tanıyıcısı YİNE ateşler; burada kalkış noktasına
    // bakılsaydı aynı dokunuş iki kez sayılır, tek dokunuş "çift" olurdu.
    if (_pointHitsCellBox(down)) return;
    if (_registerZoomTap(down)) return;
    _zoom.registerPairableTap(down);
  }

  void _endBoardPan() {
    _boardTapDown = null;
    final p = _panRef;
    if (p == null) return;
    setState(() => _panRef = null);
    if (p.moved) {
      _swallowTapsUntil = clock.now().add(const Duration(milliseconds: 120));
      _zoom.markUnpairableTap();
    }
  }

  /// Hücrenin gerçek dokunma kutusu mu (boşluk/çerçeve hariç)? —
  /// game_screen.dart'taki eşinin aynısı, gerekçesi orada.
  bool _pointHitsCellBox(Offset global) {
    final grid = _boxOf(_gridKey);
    if (grid == null) return true;
    final local = grid.globalToLocal(global);
    if (local.dx < 0 ||
        local.dy < 0 ||
        local.dx >= grid.size.width ||
        local.dy >= grid.size.height) {
      return false;
    }
    const gap = 3.0;
    final strideX = (grid.size.width + gap) / boardSize;
    final strideY = (grid.size.height + gap) / boardSize;
    const eps = 0.5;
    return (local.dx % strideX) < strideX - gap + eps &&
        (local.dy % strideY) < strideY - gap + eps;
  }

  void _beginTileDrag(_DragSource source, PointerDownEvent e) {
    // setState şart: aşağıdaki SingleChildScrollView'ın `physics`i buna bağlı
    // (bkz. build() — sürükleme sırasında sayfa kaymasın diye, game_screen.dart
    // ile aynı düzeltme — bkz. mobile/CLAUDE.md).
    setState(() {
      _dragRef = _DragRef(
        source: source,
        start: e.position,
        // Yerel ekranın `canAct`i yerine `canEdit`: sıra bende olmasa da
        // sürükleyip deneyebilirim (swap modunda kapalı, web ile aynı).
        enabled: _canEdit && !state.swapMode,
      );
    });
  }

  void _moveTileDrag(PointerMoveEvent e) {
    final d = _dragRef;
    if (d == null) return;
    if (!d.moved) {
      if ((e.position - d.start).distance < dragThresholdFor(e.kind)) return;
      d.moved = true;
      // Eşik İLK kez aşıldı — kaynak artık "sürükleniyor" sayılır ve
      // gizlenir (game_screen.dart ile aynı düzeltme — bkz. orada).
      setState(() => _hiddenSource = d.source);
    }
    if (!d.enabled) return;
    final lifted = Offset(e.position.dx, _liftedY(e.position.dy));
    final cell = _cellAtGlobal(lifted);
    String? overKey;
    var overValid = false;
    if (cell != null) {
      overKey = cellKey(cell.$1, cell.$2);
      overValid = _isCellFreeFor(d.source, cell.$1, cell.$2);
    }
    // BİLEREK setState DEĞİL (game_screen.dart ile aynı düzeltme — bkz.
    // orada, `_dragNotifier` notu).
    _dragNotifier.value = _Ghost(
      global: lifted,
      source: d.source,
      overKey: overKey,
      overValid: overValid,
    );
  }

  Future<void> _endTileDrag(PointerUpEvent e) async {
    final d = _dragRef;
    setState(() {
      _dragRef = null;
      _hiddenSource = null;
    });
    _dragNotifier.value = null;
    if (d == null) return;

    if (!d.moved) {
      await _dokunusOlarakIsle(d.source, e.position);
      return;
    }

    // TİTREŞİMLİ DOKUNUŞ — `game_screen.dart`'taki AYNI düzeltme, gerekçe ve
    // ölçümler orada. Özet: 10 px hayaleti göstermek için doğru eşik ama
    // bırakma kararı için fazla dar; parmak o kadarını istemeden aşıyor ve
    // dokunuş sessizce kayboluyordu.
    final s = d.source;
    final rafinUstunde = s is _RackSource && _rackContains(e.position);
    // İSTİSNA (23 Ekim 2026): konmuş taş hayaletin gösterdiği boş hücreye
    // bırakıldıysa TAŞIMA — `game_screen.dart`'taki aynı kural.
    var tasimaHedefi = false;
    if (s is _PlacedSource) {
      final hedef =
          _cellAtGlobal(Offset(e.position.dx, _liftedY(e.position.dy)));
      tasimaHedefi = hedef != null && _isCellFreeFor(s, hedef.$1, hedef.$2);
    }
    if (rafinUstunde ||
        (!tasimaHedefi &&
            (e.position - d.start).distance < kTapSlopOnRelease)) {
      await _dokunusOlarakIsle(s, e.position);
      return;
    }

    // Gerçek sürükleme tamamlandı — önceki dokunuş kaydı bayat.
    _zoom.markUnpairableTap();
    if (!d.enabled) return;

    final lifted = Offset(e.position.dx, _liftedY(e.position.dy));
    final cell = _cellAtGlobal(lifted);
    if (cell != null) {
      final (r, c) = cell;
      if (!_isCellFreeFor(s, r, c)) return;
      if (s is _RackSource) {
        if (s.tile.letter == '?') {
          final choice = await showWildLetterSheet(context);
          if (choice?.letter == null) return;
          _controller.dispatch(PlaceTileAction(
              r: r, c: c, wildLetter: choice!.letter, rackIndex: s.index));
        } else {
          _controller.dispatch(PlaceTileAction(r: r, c: c, rackIndex: s.index));
        }
      } else if (s is _PlacedSource) {
        _controller.dispatch(
            MovePlacedTileAction(fromR: s.r, fromC: s.c, toR: r, toC: c));
      }
    } else if (s is _PlacedSource && _rackContains(lifted)) {
      _controller.dispatch(RecallCellAction(r: s.r, c: s.c));
    }
  }

  /// Sürükleme değil DOKUNUŞ olarak işle — iki dal da buradan geçer
  /// (`game_screen.dart`'taki aynı ortaklaştırma).
  Future<void> _dokunusOlarakIsle(_DragSource s, Offset globalPos) async {
    if (s is _RackSource) {
      // Raf dokunuşu tahta çifti oluşturamaz (zoom kapsamı yalnızca tahta).
      _zoom.markUnpairableTap();
      if (state.swapMode) {
        // Taş değiştirme gerçekten sıra gerektirir (sunucuya gider).
        if (!_canAct) return;
        _controller.dispatch(ToggleSwapTileAction(s.index));
      } else {
        if (!_canEdit) return;
        _controller.dispatch(SelectTileAction(s.index));
      }
    } else if (s is _PlacedSource) {
      // Çiftin İKİNCİSİYSE geri alma yutulur (ilk dokunuşun koyduğu taş
      // kalır) — game_screen.dart'taki aynı kural.
      if (_registerZoomTap(globalPos)) return;
      await _tapPlacedTile(s.r, s.c, s.tile);
    }
  }

  void _cancelTileDrag() {
    setState(() {
      _dragRef = null;
      _hiddenSource = null;
    });
    _dragNotifier.value = null;
  }

  Widget _buildGhost(_Ghost g) {
    final box = _boxOf(_stackKey);
    final local = box == null ? g.global : box.globalToLocal(g.global);
    final isRack = g.source is _RackSource;
    return Positioned(
      left: local.dx - kGhostTileSize / 2,
      top: local.dy - kGhostTileSize / 2,
      child: IgnorePointer(
        child: Transform.scale(
          scale: kGhostTileScale,
          child: SizedBox(
            width: kGhostTileSize,
            height: kGhostTileSize,
            child: TileWidget(
              tile: g.source.tile,
              variant: isRack ? TileVariant.rack : TileVariant.placed,
              color: isRack ? null : _colorOf(_mySlot),
            ),
          ),
        ),
      ),
    );
  }

  /// Bırakma hedefinin kesikli çerçevesi — game_screen.dart'taki
  /// `_hoverHighlight` ile birebir aynı (bkz. orada, geometri VE
  /// "erken dönüşler de Positioned olmalı" kırpma notu — Parça 27).
  Widget _hoverHighlight(_Ghost g) {
    final key = g.overKey;
    if (key == null) {
      return const Positioned(left: 0, top: 0, child: SizedBox.shrink());
    }
    final grid = _boxOf(_gridKey);
    final stack = _boxOf(_stackKey);
    if (grid == null || stack == null) {
      return const Positioned(left: 0, top: 0, child: SizedBox.shrink());
    }
    final (r, c) = parseKey(key);
    const gap = 3.0;
    final strideX = (grid.size.width + gap) / boardSize;
    final strideY = (grid.size.height + gap) / boardSize;
    // Köşeler ızgaranın YEREL uzayından `localToGlobal` ile — zoom
    // transformu ne olursa olsun doğru (game_screen.dart'taki aynı düzeltme).
    final tl = stack
        .globalToLocal(grid.localToGlobal(Offset(c * strideX, r * strideY)));
    final br = stack.globalToLocal(grid.localToGlobal(
        Offset(c * strideX + (strideX - gap), r * strideY + (strideY - gap))));
    return Positioned(
      left: tl.dx,
      top: tl.dy,
      width: br.dx - tl.dx,
      height: br.dy - tl.dy,
      child: IgnorePointer(
        child: CustomPaint(
          painter: DashedBorderPainter(
            g.overValid ? kMoveValid : kMoveInvalid,
          ),
        ),
      ),
    );
  }

  // Web `OnlineGameScreen.tsx`'teki MESSAGE_COLORS — `game_screen.dart`
  // ile BİREBİR aynı olmalı (bilinçli kod tekrarı çifti).
  Color _messageColor(MessageKind kind) => switch (kind) {
        MessageKind.err => kRed,
        MessageKind.ok => kGreen,
        MessageKind.warn => kGold,
        MessageKind.none => kMuted,
      };

  // ── Render ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_mySlot < 0) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Bu oyunun katılımcısı değilsin.',
                    style: TextStyle(
                        fontFamily: 'SpaceMono', fontSize: 13, color: _muted)),
                const SizedBox(height: 16),
                NeoButton(
                  label: 'GERİ DÖN',
                  variant: NeoButtonVariant.accent,
                  fontSize: 12,
                  letterSpacing: 1,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListenableBuilder(
      // `_chatState` de dinleniyor: Board footer'ının okunmamış-mesaj rozeti
      // (`unreadMessageCount`) sohbet kapalıyken gelen bir mesajla tetiklenir,
      // bu tetiklemenin ekrana yansıması için tahta oyun motorundan bağımsız
      // da yeniden çizilebilmeli.
      listenable: Listenable.merge([_controller, _chatState]),
      builder: (context, _) {
        // Taslak değiştiyse son gönderimin hatası artık geçmişe ait (web'in
        // `placedSignature` effect'inin karşılığı). `setState` YOK: değer bu
        // build'in kendi çıktısında kullanılıyor, ayrıca bir kare gerekmiyor
        // — bu builder zaten taslağı değiştiren dispatch yüzünden çalışıyor.
        final signature = _placedSignature;
        if (_lastPlacedSignature != null && _lastPlacedSignature != signature) {
          _submitError = null;
        }
        _lastPlacedSignature = signature;

        final me = _me;
        if (!_loaded || me == null) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Center(
                child: _loadFailed
                    ? _OfflinePanel(
                        onRetry: () {
                          setState(() => _loadFailed = false);
                          unawaited(_refresh());
                        },
                        onBack: () => Navigator.of(context).pop(),
                      )
                    // Yerel oyun ekranı (`game_screen.dart`) geçiş
                    // sırasında AYNI göstergeyi kullanıyor — kullanıcı
                    // isteği: "her yerde aynı deneyim".
                    : const KLoadingNote(),
              ),
            ),
          );
        }

        if (state.isGameOver && !_gameOverShown) {
          _gameOverShown = true;
          // Bitiş modalını GÖRDÜ → bu oyun için "Son Oynananlar"da "YENİ"
          // rozeti çıkmasın (3 Eylül 2026). Bunu yapmazsak oyunu bitiren
          // hamleyi yapan kişi — yani modalı gözüyle gören kişi — kendi
          // oyunu için de haber rozeti alırdı.
          //
          // ⚠ TEK oyun işaretleniyor, toplu DEĞİL: o sırada görülmemiş
          // BAŞKA oyunları da temizlemek, kullanıcının hiç görmediği
          // haberleri sessizce yutardı.
          //
          // Sonucuna bakılmıyor: düşerse işaret sunucuda durur ve kullanıcı
          // bu oyun için bir kez fazladan "YENİ" görür — zararsız yön.
          // Tersi (görmediğini görülmüş saymak) bilgi kaybı olurdu.
          widget.onlineGames.markFinishesSeen(onlineGameId: widget.game.id);
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) return;
            final auth = widget.auth;
            // game_screen.dart ile BİREBİR aynı kural: "Görüş Bildir" formu
            // yalnızca modalın içindeki linkle açılır; kapatınca kendiliğinden
            // açılması 26 Eylül 2026'da kaldırıldı (kullanıcı kararı). İkisi
            // bilinçli kod tekrarı çifti, biri değişirse öteki de.
            void openFeedback() => showFeedbackModal(context,
                auth: auth!,
                feedback: widget.feedback,
                source: FeedbackSource.gameEnd);
            // Oyun sonu kutlaması (12 Eylül 2026). ⚠ Burada YALNIZCA üye
            // dalı olabilir — Canlı oyun hesap gerektiriyor, misafir dalı
            // bu ekranda hiç doğmaz. Karar yine `pickFirstWinCelebration`da
            // (yerel ekranla TEK kaynak).
            final kutlama = await _ilkKutlama();
            if (!mounted || !context.mounted) return;
            await showGameOverModal(context, state,
                onOpenHistory: () => showMoveHistoryModal(
                    context, _historyState,
                    myIndex: _mySlot),
                onFeedback: auth == null ? null : openFeedback,
                celebration: kutlama);
            // Uygulama içi puan isteği (ROADMAP #42) — yerel ekranla aynı kural.
            unawaited(_puanIstegi(kutlama != null));
            if (!mounted || !context.mounted) return;
            await _askFriendSuggest();
          });
        }

        final moveStatus = _moveStatus;
        final invalid = moveStatus != null &&
            !moveStatus.valid &&
            moveStatus.reason != null;
        final valid = moveStatus?.valid ?? false;

        // Sıra bende DEĞİLKEN geçerli kelime: "Oyna" pasif olduğundan
        // kullanıcıyı pasif bir butona çağırmak yerine sebebi yazılır.
        final offTurnNote = valid && !_canAct && !state.isGameOver
            ? (_isAiTurn
                ? 'Kelime geçerli — $_currentName hamlesini hesaplıyor…'
                : 'Kelime geçerli — Sıra: $_currentName')
            : null;
        // Sıra BENDEYKEN geçerli taslak: metin state.message'tan okunmaz,
        // TÜRETİLİR (bayat "Önce bir harf seç." / senkron sonrası rakibin son
        // hamlesi aynı tahta için farklı şeyler söyleyebiliyordu).
        final myTurnNote = valid && _canAct && !state.isGameOver
            ? 'Oyna tuşuyla kelimeyi onayla.'
            : null;
        final last = _lastMoveMessage;
        // `_submitError` türetilmiş notlardan ÖNCE gelir (bkz. alanın
        // tanımındaki gerekçe) — taslak geçerli kalsa bile son gönderimin
        // hatası görünmek zorunda. Web'deki sıralamanın birebir aynısı.
        final submitError = _submitError;
        final liveMessage = invalid
            ? moveStatus.reason!
            : state.isGameOver
                ? 'Oyun bitti.'
                : submitError ??
                    offTurnNote ??
                    myTurnNote ??
                    _draftNote ??
                    (state.message.isNotEmpty ? state.message : last.text);
        final liveKind = invalid
            ? MessageKind.err
            : state.isGameOver
                ? MessageKind.none
                : submitError != null
                    ? MessageKind.err
                    : offTurnNote != null
                        ? MessageKind.warn
                        : valid
                            ? MessageKind.ok
                            : _draftNote != null
                                ? MessageKind.warn
                                : state.message.isNotEmpty
                                    ? state.messageType
                                    : last.kind;

        return LeagueRewardsHost(
          rewards: widget.leagueRewards,
          auth: widget.auth,
          stats: widget.stats,
          suppress: !state.isGameOver,
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Stack(
                key: _stackKey,
                children: [
                  // game_screen.dart'taki aynı 680px kart sınırı (bkz. orada,
                  // "web'in tamamı max-w-[680px]" notu) — geniş/yatay ekranda
                  // tahtanın/rafın gölgesi kenardan kırpılmasın diye.
                  // ⚡ REPAINT SINIRI (26 Ağustos 2026 — kapalı testin ilk
                  // gerçek kullanıcıları bildirdi: *"taşları sürerken ağır
                  // çekim, akıcı değil, takılmalar oluyor. Web'de çok hızlı"*).
                  //
                  // Parça 23 sürüklemede REBUILD'i durdurmuştu (hayalet taş
                  // `_dragNotifier` üzerinden kendi küçük alt ağacını
                  // güncelliyor, `BoardWidget.build()` tetiklenmiyor) — ve o
                  // testle kilitli. Ama REPAINT durmuyordu: hayalet, tahtayla
                  // AYNI katmanda duran bir kardeş; hareket ettiği her karede
                  // Flutter bu `Stack`in tamamını yeniden BOYUYOR.
                  //
                  // Bu tahtada boyamanın bedeli olağanüstü: 169 hücrenin
                  // ikişer `MaskFilter.blur`lu iç gölgesi + kartın 20/14/60'lık
                  // üçlüsü ≈ **340 bulanıklaştırma**. Bu sayı zaten bu dosyada
                  // yazılıydı (`_ready` notu) ama yalnızca AÇILIŞ karesi için
                  // çözülmüştü ("Yükleniyor…" ile hareketli karelerin dışına
                  // taşınarak); sürükleme sırasında aynı bedel HER KARE
                  // ödeniyordu.
                  //
                  // `RepaintBoundary` tahtayı kendi katmanına alıyor: sürükleme
                  // boyunca içerik değişmediğinden bir kez boyanıp doku olarak
                  // yeniden kullanılıyor, hayalet üstünde süzülüyor.
                  //
                  // ⚠ Mevcut `BoardWidget.build()` sayacı bunu GÖREMEZ —
                  // `build` ile `paint` ayrı şeyler; sayaç 1 derken cihaz
                  // saniyede 340 blur çiziyordu. Yeni test paint sayıyor.
                  RepaintBoundary(
                    child: Column(
                      children: [
                        // Web'de `min-h-[100dvh] flex flex-col` sayfanın TAMAMI akıyor
                        // ve 680'lik sınır her bölümün KENDİ üzerinde (GameHeader.tsx,
                        // Board.tsx, App.tsx'in alt container'ı) — yani hiçbir yerde
                        // 680 genişliğinde bir KIRPMA kabı yok. Port bir dönem 680'i
                        // her şeyi saran tek bir kaba koymuştu; kaydırma görünümü o
                        // kap kadar (680) dar olduğundan tahtanın ~30px taşan gölgesi
                        // kırpılıyor ve gölge bıçak gibi kesiliyordu (kullanıcı iPad'de
                        // web ile yan yana koyup bildirdi, 9 Ağustos 2026 — Parça 40).
                        // Artık web'in deseni birebir: kaydırma görünümü TAM GENİŞLİK,
                        // 680 sınırı header'ın ve içerik sütununun kendi üzerinde.
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 680),
                            child: GameHeader(
                              state: state,
                              menuHint: _uiHint == OnboardingHintId.menu,
                              auth: widget.auth,
                              stats: widget.stats,
                              games: widget.games,
                              feedback: widget.feedback,
                              friends: widget.friends,
                              chat: widget.chat,
                              // Logo yalnızca listeye döner — oyunu BİTİRMEZ.
                              onLogoTap: () => Navigator.of(context).pop(),
                              onPlayerTap:
                                  widget.stats == null ? null : _openPlayerCard,
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            // Aktif bir taş sürüklemesi varken kaydırma kilitleniyor
                            // — game_screen.dart'taki aynı düzeltme (bkz. orada,
                            // "Listener jest arenasına katılmıyor" notu).
                            physics: ((_dragRef?.enabled ?? false) ||
                                    _panRef != null)
                                ? const NeverScrollableScrollPhysics()
                                : null,
                            // İçerik sütunu web'in her bölümdeki
                            // `max-w-[680px] mx-auto`sı gibi BURADA sınırlanıyor
                            // — kaydırma görünümünün KENDİSİ tam genişlik kalmalı
                            // ki tahtanın taşan gölgesi kırpılmasın (Parça 40).
                            child: Center(
                              child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 680),
                                  child: Column(
                                    children: [
                                      ConstrainedBox(
                                        // Yükseklik bütçesi (ROADMAP #38) — web `Board`un
                                        // `fitHeight`i; gerekçe ve ölçümler `board_fit.dart`ta.
                                        constraints: BoxConstraints(
                                            maxWidth: boardMaxWidth(
                                                boardViewportHeight(context))),
                                        child: Padding(
                                          // Web `Board.tsx`'in dış sarmalayıcısı:
                                          // `px-3 pt-1.5 pb-3` — port yalnızca yatayı
                                          // taşımıştı, alttaki 12px hiç yoktu.
                                          padding: const EdgeInsets.fromLTRB(
                                              12, 6, 12, 12),
                                          child: BoardWidget(
                                            state: state,
                                            // "Buradan başla" balonu, taş
                                            // KALDIRILDIĞI anda kaybolsun diye
                                            // sürükleme sinyalini alıyor. Bool
                                            // bir prop olsaydı sürüklemenin
                                            // başında/sonunda tüm ekranı
                                            // setState'lemek gerekirdi; böyle
                                            // yalnızca balon katmanı dinliyor
                                            // (Parça 23'ün kuralı korunuyor).
                                            dragListenable: _dragNotifier,
                                            moveOverlay: moveStatus == null
                                                ? null
                                                : MoveOverlay(
                                                    valid: moveStatus.valid,
                                                    cells: moveStatus.cells,
                                                    score: moveStatus.score,
                                                  ),
                                            onCellTap: _handleCellTap,
                                            gridKey: _gridKey,
                                            zoomHint: _zoomHint,
                                            stripHint: _uiHint ==
                                                        OnboardingHintId
                                                            .hamleler ||
                                                    _uiHint ==
                                                        OnboardingHintId.mesaj
                                                ? _uiHint
                                                : null,
                                            zoom: _zoom,
                                            viewportKey: _viewportKey,
                                            onBoardPointerDown:
                                                _boardPointerDown,
                                            onBoardPointerMove:
                                                _boardPointerMove,
                                            onBoardPointerUp: _boardPointerUp,
                                            onBoardPointerCancel: _endBoardPan,
                                            onOpenHistory: () =>
                                                showMoveHistoryModal(
                                                    context, _historyState,
                                                    myIndex: _mySlot),
                                            onOpenHelp: () =>
                                                showHelpModal(context),
                                            onOpenMessaging: widget.chat == null
                                                ? null
                                                : _openMessaging,
                                            unreadMessageCount:
                                                _chatState.unreadCount,
                                            onlineStatus: widget.onlineStatus,
                                            dragHiddenKey: _hiddenSource
                                                    is _PlacedSource
                                                ? cellKey(
                                                    (_hiddenSource
                                                            as _PlacedSource)
                                                        .r,
                                                    (_hiddenSource
                                                            as _PlacedSource)
                                                        .c)
                                                : null,
                                            onTilePointerDown: (r, c, e) {
                                              final t =
                                                  state.placed[cellKey(r, c)];
                                              if (t != null) {
                                                _beginTileDrag(
                                                    _PlacedSource(r, c, t), e);
                                              }
                                            },
                                            onTilePointerMove: _moveTileDrag,
                                            onTilePointerUp: _endTileDrag,
                                            onTilePointerCancel:
                                                _cancelTileDrag,
                                          ),
                                        ),
                                      ),
                                      // Web: <main> içinde Board'dan hemen sonra mesaj
                                      // bloğu geliyor ve tek boşluk onun `pt-1`i (4px,
                                      // aşağıdaki Padding'de) — yani BURADA ek boşluk
                                      // YOK. Parça 16'da buraya 56px konmuştu ("tahta
                                      // gölgesi raf kartının opak zemini tarafından
                                      // eziliyor" gerekçesiyle); ama web de aynı
                                      // yapıya sahip ve orada sorun yok — gerçek kök
                                      // sebep Parça 17'de bulundu (max-width 680 hiç
                                      // uygulanmamış, tahta kenardan kenara gerilip
                                      // gölgeye yer kalmıyordu). O düzeltmeden sonra
                                      // bu 56px yalnızca web'den sapan görünür bir
                                      // boşluk olarak kaldı (kullanıcı 9 Ağustos
                                      // 2026'da bildirdi).
                                      // Sıra bende değil VE henüz taş koymadıysam
                                      // banner (kimin sırası olduğu net kalsın); taş
                                      // koyunca yerini normal mesaj satırına bırakır.
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            12, 4, 12, 0),
                                        child: (!_canAct &&
                                                !state.isGameOver &&
                                                moveStatus == null)
                                            ? _TurnBanner(
                                                isAiTurn: _isAiTurn,
                                                name: _currentName)
                                            // ⚠ SABİT YÜKSEKLİK DEĞİL, ASGARİ
                                            // — web ikizi (`OnlineGameScreen
                                            // .tsx`) `min-h-[30px]` diyor.
                                            // Sistem yazı ölçeğinde iki
                                            // satır 30 px kutuda KESİLİYORDU
                                            // (12 Eylül 2026, kullanıcı
                                            // iPhone'da: mesajın 2. satırı
                                            // yarım görünüyor). `maxLines`/
                                            // `ellipsis` de kaldırıldı:
                                            // web'de sınır yok, uzun mesaj
                                            // satır sayısı kadar yer kaplar.
                                            // ⚠ YEREL oyun ekranı bunu
                                            // 2 Eylül 2026'da AYNI hatayla
                                            // öğrenmişti (`game_screen.dart`,
                                            // `message_line_test.dart`);
                                            // Canlı ikizi o turda atlandı —
                                            // iki ekranın paylaştığı desen
                                            // kuralı (kök `CLAUDE.md`).
                                            : ConstrainedBox(
                                                key: const ValueKey(
                                                    'message-line'),
                                                constraints:
                                                    const BoxConstraints(
                                                        minHeight: 30),
                                                child: Center(
                                                  child: Text(
                                                    liveMessage,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontFamily: 'SpaceMono',
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: _messageColor(
                                                          liveKind),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            12, 6, 12, 0),
                                        child: IntrinsicHeight(
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Expanded(
                                                child: HintAnchor(
                                                  show: _uiHint ==
                                                      OnboardingHintId.joker,
                                                  text: onboardingHintTexts[
                                                      OnboardingHintId.joker]!,
                                                  yon: HintBubbleYon.ust,
                                                  hiza: HintBubbleHiza.orta,
                                                  child: KeyedSubtree(
                                                    key: _rackKey,
                                                    child: RackWidget(
                                                      tiles: me.rack,
                                                      selectedTile:
                                                          state.selectedTile,
                                                      onSelect: (i) {
                                                        if (state.swapMode) {
                                                          if (!_canAct) return;
                                                          _controller.dispatch(
                                                              ToggleSwapTileAction(
                                                                  i));
                                                        } else {
                                                          if (!_canEdit) return;
                                                          _controller.dispatch(
                                                              SelectTileAction(
                                                                  i));
                                                        }
                                                      },
                                                      title: me.name,
                                                      color: _colorOf(_mySlot),
                                                      swapMode: state.swapMode,
                                                      swapSelection:
                                                          state.swapSelection,
                                                      dragHiddenIndex: _hiddenSource
                                                              is _RackSource
                                                          ? (_hiddenSource
                                                                  as _RackSource)
                                                              .index
                                                          : null,
                                                      onTilePointerDown:
                                                          (i, e) {
                                                        // ⚠ game_screen.dart'takiyle AYNI
                                                        // yarış ve aynı gerekçe (26 Ağustos
                                                        // 2026 saha çökmesi). Burada risk
                                                        // DAHA YÜKSEK: yerel oyunda rafı
                                                        // yalnızca sen kısaltırsın, Canlı
                                                        // oyunda sunucudan gelen realtime
                                                        // güncelleme parmağın altında
                                                        // kısaltabilir.
                                                        if (i < 0 ||
                                                            i >=
                                                                me.rack
                                                                    .length) {
                                                          return;
                                                        }
                                                        _beginTileDrag(
                                                            _RackSource(
                                                                i, me.rack[i]),
                                                            e);
                                                      },
                                                      onTilePointerMove:
                                                          _moveTileDrag,
                                                      onTilePointerUp:
                                                          _endTileDrag,
                                                      onTilePointerCancel:
                                                          _cancelTileDrag,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              if (!state.swapMode) ...[
                                                const SizedBox(width: 6),
                                                state.isGameOver
                                                    // Web (OnlineGameScreen.tsx
                                                    // ~1018): tek satır,
                                                    // `text-[15px]` + `px-5` —
                                                    // OYNA'dan (12px) belirgin
                                                    // BÜYÜK olması bilinçli, raf
                                                    // (`flex-1 min-w-0`) buna
                                                    // göre daralıyor. Port
                                                    // `\n` ile iki satıra bölüp
                                                    // 12px'te bırakmıştı.
                                                    ? NeoButton(
                                                        label: 'TEKRAR OYNA',
                                                        variant:
                                                            NeoButtonVariant
                                                                .accent,
                                                        fontSize: 15,
                                                        letterSpacing: 1.2,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 20),
                                                        onPressed:
                                                            _handleRematch,
                                                      )
                                                    : NeoButton(
                                                        label: _busy
                                                            ? 'GÖNDERİLİYOR…'
                                                            : 'OYNA',
                                                        variant:
                                                            NeoButtonVariant
                                                                .accent,
                                                        fontSize:
                                                            12, // web text-[12px]
                                                        letterSpacing: 1.2,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 20),
                                                        // Boş taslakta da aktif —
                                                        // gerekçe game_screen.dart'ın
                                                        // aynı satırında (kardeş
                                                        // ekran çifti).
                                                        onPressed:
                                                            _canAct && !_busy
                                                                ? _handlePlay
                                                                : null,
                                                      ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        // Üst boşluk 8→24: raf kartının kendi gölgesi
                                        // game_screen.dart ile AYNI sebeple (bkz. orada).
                                        padding: const EdgeInsets.fromLTRB(
                                            12, 6, 12, 12),
                                        child: state.swapMode
                                            ? SizedBox(
                                                height:
                                                    48, // web `h-12`: kip değişince satır zıplamasın
                                                child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .stretch,
                                                    children: [
                                                      Expanded(
                                                        child: NeoButton(
                                                          letterSpacing: 1.2,
                                                          lineHeight: 1.5,
                                                          label: 'VAZGEÇ', variant: NeoButtonVariant.outline,
                                                          onPressed: _canAct
                                                              ? () => _controller
                                                                  .dispatch(
                                                                      const ToggleSwapModeAction())
                                                              : null,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Expanded(
                                                        child: NeoButton(
                                                          letterSpacing: 1.2,
                                                          lineHeight: 1.5,
                                                          label: state
                                                                  .swapSelection
                                                                  .isNotEmpty
                                                              ? 'DEĞİŞTİR (${state.swapSelection.length})'
                                                              : 'DEĞİŞTİR',
                                                          variant:
                                                              NeoButtonVariant
                                                                  .gold,
                                                          onPressed: _canAct &&
                                                                  !_busy &&
                                                                  state
                                                                      .swapSelection
                                                                      .isNotEmpty
                                                              ? _handleConfirmSwap
                                                              : null,
                                                        ),
                                                      ),
                                                    ]))
                                            // IntrinsicHeight + stretch: game_screen.dart ile AYNI sebep — web'in
                                            // flex satırı butonları EN UZUNA (TORBA'nın 13px sayacı) eşitliyor,
                                            // Flutter Row varsayılanı `center` bunu yapmıyor (bkz. orada).
                                            : IntrinsicHeight(
                                                child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .stretch,
                                                    children: [
                                                    Expanded(
                                                      child: ActionBarButton(
                                                        icon:
                                                            ActionIconKind.pas,
                                                        label: 'PAS GEÇ',
                                                        onPressed:
                                                            _canAct && !_busy
                                                                ? _handlePass
                                                                : null,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: ActionBarButton(
                                                        icon: ActionIconKind
                                                            .degistir,
                                                        label: 'DEĞİŞTİR',
                                                        onPressed: _canAct &&
                                                                state.bag
                                                                    .isNotEmpty
                                                            ? () => _controller
                                                                .dispatch(
                                                                    const ToggleSwapModeAction())
                                                            : null,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: ActionBarButton(
                                                        icon: ActionIconKind
                                                            .karistir,
                                                        label: 'KARIŞTIR',
                                                        onPressed: _canEdit
                                                            ? () => _controller
                                                                .dispatch(
                                                                    const ShuffleRackAction())
                                                            : null,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: ActionBarButton(
                                                        icon: ActionIconKind
                                                            .geriAl,
                                                        label: 'GERİ AL',
                                                        // Boş taslakta da aktif (web
                                                        // `disabled={!canAct}`).
                                                        onPressed: _canEdit
                                                            ? () => _controller
                                                                .dispatch(
                                                                    const RecallAllAction())
                                                            : null,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Expanded(
                                                      child: HintAnchor(
                                                        show: _uiHint ==
                                                            OnboardingHintId
                                                                .torba,
                                                        text:
                                                            onboardingHintTexts[
                                                                OnboardingHintId
                                                                    .torba]!,
                                                        yon: HintBubbleYon.ust,
                                                        hiza:
                                                            HintBubbleHiza.son,
                                                        child: ActionBarButton(
                                                          icon: ActionIconKind
                                                              .torba,
                                                          label:
                                                              'TORBA ${state.bag.length}',
                                                          // Web App.tsx ~1360 (bkz.
                                                          // game_screen.dart'taki aynı
                                                          // NeoButton çağrısı — ikisi de
                                                          // AYNI PR'da güncellenmeli).
                                                          richLabel: [
                                                            const TextSpan(
                                                                text: 'TORBA '),
                                                            TextSpan(
                                                              text:
                                                                  '${state.bag.length}',
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 11,
                                                                height: 12 /
                                                                    11, // web: satır 12px kalır
                                                                color: kAccent,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                          ],
                                                          onPressed: () =>
                                                              showRemainingTilesModal(
                                                                  context,
                                                                  state,
                                                                  _mySlot),
                                                        ),
                                                      ),
                                                    ),
                                                  ])),
                                      ),
                                    ],
                                  )),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // game_screen.dart ile birebir aynı overlay deseni (bkz.
                  // orada) — `_dragNotifier`'ı dinleyen tek, koşulsuz duran
                  // ValueListenableBuilder.
                  ValueListenableBuilder<_Ghost?>(
                    valueListenable: _dragNotifier,
                    builder: (context, ghost, _) {
                      if (ghost == null) return const SizedBox.shrink();
                      return Stack(children: [
                        _hoverHighlight(ghost),
                        _buildGhost(ghost),
                      ]);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "Sıra: X bekleniyor" bandı; sıra bir YZ koltuğundaysa hamle
/// sunucuda hesaplandığından (birkaç saniye sürebilir) nabız atan bir nokta
/// ile insan beklemesinden ayrışır (web aynı ayrım).
class _TurnBanner extends StatefulWidget {
  final bool isAiTurn;
  final String name;
  const _TurnBanner({required this.isAiTurn, required this.name});

  @override
  State<_TurnBanner> createState() => _TurnBannerState();
}

class _TurnBannerState extends State<_TurnBanner>
    with SingleTickerProviderStateMixin {
  // DİKKAT: `late final _pulse = AnimationController(...)` YAZMA — `late`
  // TEMBEL değerlendirilir; isAiTurn false iken alan hiç okunmaz ve ilk
  // erişim dispose()'ta olur, orada `createTicker` sökülmüş bir elemanın
  // ata aramasına düşüp "Looking up a deactivated widget's ancestor is
  // unsafe" ile patlar (feedback_modal'daki `late final _openedAt` dersinin
  // kardeşi — kurulum initState'te yapılmalı).
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.isAiTurn) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_TurnBanner old) {
    super.didUpdateWidget(old);
    if (widget.isAiTurn && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.isAiTurn && _pulse.isAnimating) {
      _pulse.stop();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // web: `shadow-raised … border border-red/40 bg-red/10 px-4 py-3`
      // Renkler `_red` (= tailwind token `#DC2626`) TÜREVİ olmak zorunda:
      // 13 Ağustos 2026'ya kadar burada `#E0483A` (kMoveInvalid — TAHTAYA
      // özel kırmızı) sabit yazılıydı, yorumu ise doğru şekilde "bg-red/10"
      // diyordu. Sonuç, kendi içinde tutarsız bir bant: zemin/çerçeve bir
      // kırmızı, nabız noktası ve metin (ikisi de `_red`) BAŞKA bir kırmızı.
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: ShapeDecorationWithCssShadows(
        color: _red.withValues(alpha: 0.1), // web bg-red/10
        radius: 6,
        borderColor: _red.withValues(alpha: 0.4), // border-red/40
        shadows: kRaisedShadows,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (widget.isAiTurn) ...[
            FadeTransition(
              opacity: Tween<double>(begin: 1, end: 0.25).animate(_pulse),
              child: Container(
                width: 8,
                height: 8,
                decoration:
                    const BoxDecoration(color: _red, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              widget.isAiTurn
                  ? trUpper('${widget.name} hamlesini hesaplıyor…')
                  : trUpper('Sıra: ${widget.name} bekleniyor'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'SpaceMono',
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: _red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Canlı oyun hiç yüklenemediğinde gösterilen panel — web
/// `OnlineGameScreen.tsx`'in `loadFailed` dalının karşılığı.
///
/// Metinler `util/offline_notice.dart`'tan; iki platformda AYNI olmak
/// zorunda (bkz. o dosyanın başlığı).
class _OfflinePanel extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const _OfflinePanel({required this.onRetry, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        // NeoBox KULLANILMIYOR: çocuğunu `SizedBox.expand` ile sarıyor, yani
        // gelen kısıtları DOLDURUYOR — boyutu dışarıdan belli olan yerler
        // için tasarlanmış. `Center` altında bu, kartı ekran boyu bir beyaz
        // dikdörtgene çeviriyordu (14 Ağustos 2026, kullanıcı cihazda
        // "bozuk" diye bildirdi). Burada kart İÇERİĞİNE göre küçülmeli.
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: kPanel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorder),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x8015233F),
                  blurRadius: 45,
                  offset: Offset(0, 20)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  kOfflineLiveTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold, color: kText),
                ),
                const SizedBox(height: 12),
                const Text(
                  kOfflineLiveBody,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.5, color: kText),
                ),
                const SizedBox(height: 16),
                NeoButton(
                  label: 'TEKRAR DENE',
                  variant: NeoButtonVariant.accent,
                  onPressed: onRetry,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: onBack,
                    child: Text(
                      '← ${trUpper(kOfflineBackLabel)}',
                      style: const TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: kMuted),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
