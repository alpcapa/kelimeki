// Kurulum ekranı — src/components/Setup.tsx'in portu. İskelet HomeScreen'in
// yerine geçer; kalıcılık akışı (LocalGameRepo süpürmesi, tek slot,
// anti-kaçış) oradan buraya taşındı.
//
// Web paritesi: logo, "Kime karşı" sekmeleri (Arkadaşınla = LiveGamesTab,
// davet/kabul akışı — 7 Ağustos 2026), Oyuncu sayısı 2/4 + tek satırlık
// kadro özeti, Zorluk, sözlük hazır olana dek "HAZIRLANIYOR…" gösteren
// turuncu Oyunu Başlat (1 Ekim 2026, ROADMAP #41 karar 2 — "Oyuncular"
// koltuk listesi ve altta yapışık başlat çubuğu kalktı); misafirin tekil kaydı varsa form yerine "Devam Eden
// Oyun" satırı (avatarlar + Sıra: + kalan süre) ve 7 gün paragrafı; misafirin
// her iki görünümünde de (Devam Eden Oyun / boş form) "Neden Ücretsiz Üye
// Olmalıyım?" kutusu (`MembershipPerksBox`, 7 Ağustos 2026). "Nasıl oynanır?"
// linki kurallar modalını açar (yanındaki "Tanıtım" linki 1 Ekim 2026'da
// kalktı — açılış tek sayfa).
//
// 17 Ağustos 2026 — GİRİŞLİ/MİSAFİR ekranı ikiye ayrıldı (web'deki aynı gün
// verilen kararla birebir): logonun altındaki tanıtım paragrafı + link satırı
// artık YALNIZCA MİSAFİRDE görünüyor; girişli kullanıcı doğrudan "KİME KARŞI"
// başlığını görüyor.
//
// 19 Ağustos 2026 (kullanıcı isteği) — iki değişiklik: (a) misafir link
// satırındaki "Arkadaşınla paylaş" FOOTER'a taşındı ve oradaki "Paylaş"
// artık GİRİŞTEN BAĞIMSIZ (web `Setup.tsx` de onu `user &&` koşuluna
// bağlamıyor); boşalan yere "Tanıtım" linki kondu. (b) Footer'ın altına
// web'in "Son çağrı" bölümündeki gibi bir "© Kelimeki" satırı eklendi.
//
// "Arkadaşınla" sekmesi web'in `liveActionCount` rozetini taşır (bekleyen
// davet + sırası çağıranda olan aktif oyun) ve girişte, dikkat bekleyen bir
// şey varsa, sekme otomatik "Arkadaşınla"ya geçer (web
// `appliedLoginDefaultRef`, hesap başına bir kez) — 7 Ağustos 2026.
import 'dart:async' show Timer, unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxParentData, RenderShiftedBox;
import 'package:kelimeki_core/kelimeki_core.dart';

import '../../data/analytics.dart';
import '../../bootstrap.dart';
import '../../config/env.dart';
import '../../data/cloud_save_repo.dart';
import '../../data/games_api.dart';
import '../../data/friend_invite_inbox.dart' show inviteTokensFromEvents;
import '../../storage/pending_event_store.dart' show friendInviteTokenKind;
import '../../data/error_reporter.dart';
import '../../data/friends_api.dart'
    show inviteAcceptErrorText, inviteAcceptKaliciRet;
import '../friends/friends_modal.dart' show showFriendInfoDialog;
import '../../game/game_controller.dart';
import '../../storage/app_storage.dart' show AppStorage;
import '../../storage/flags_store.dart';
import '../harf_agi/harf_agi_screen.dart';
import '../../storage/harf_agi_store.dart';
import '../kelime_avi/kelime_avi_screen.dart';
import '../../storage/kelime_avi_store.dart';
import '../../util/onboarding.dart';
import '../tutorial/tutorial_game.dart';
import '../hamle_avi/hamle_avi_screen.dart';
import '../../data/harf_agi_api.dart';
import '../../data/hamle_avi_api.dart';
import '../../data/kelime_avi_api.dart';
import '../../storage/hamle_avi_store.dart';
import '../../game/local_game_repo.dart';
import '../../game/game_session_host.dart';
import '../../storage/local_save_store.dart' show abandonTimeout;
import '../../util/share_board.dart';
import '../game/count_badge.dart';
import '../game/game_screen.dart';
import '../game/help_modal.dart';
import '../game/fluid.dart';
import '../game/neo_button.dart';
import '../game/player_avatar_row.dart';
import '../../util/game_list_order.dart';
import '../devam_eden_govde.dart';
import '../ai_level_badge.dart';
import '../../util/ai_level.dart';
import '../live/guest_live_sheet.dart';
import '../live/live_games_tab.dart';
import '../../util/live_game_request.dart';
import '../rank/league_rewards_host.dart';
import '../auth/account_button.dart';
import 'membership_perks_box.dart';
import 'setup_mode_cards.dart';
import 'recent_games_section.dart';
import '../tap_target.dart';
import '../tokens.dart';
import '../route_observer.dart';
import '../game/neo_box.dart';
import '../auth/legal_modals.dart';
import '../feedback/feedback_modal.dart';
import '../../data/feedback_api.dart';
import '../../util/offline_notice.dart';
import '../push/push_permission_flow.dart' show yarimOyunIzniAkisi;

const _panel = kPanel;
const _border = kBorder;
const _muted = kMuted;
const _text = kText;
const _accent = kAccent;

class SetupScreen extends StatefulWidget {
  final AppServices services;

  /// Test injection'ı için — bkz. `GameHistoryModal.share`'daki aynı
  /// desen. Verilmezse gerçek `shareBoard` (sistem paylaş sayfası) kullanılır.
  final ShareBoardFn? share;

  /// Alttaki teşhis satırı (`Derleme … · Sürüm … · depo …`)
  /// çizilsin mi. **Üretimde HER ZAMAN true** — satır bilinçli olarak
  /// kalıcı (bkz. `mobile/CLAUDE.md` → "Derleme kimliği": bir düzeltmenin
  /// cihazda gerçekten çalıştığını kanıtlayan tek yer orası).
  ///
  /// `false` verilen TEK yer mağaza ekran görüntüsü boru hattı
  /// (`integration_test/store_frames.dart`, kullanıcı isteği 11 Eylül
  /// 2026): sha/sürüm/kelime sayısı App Store vitrininde okunacak bir bilgi
  /// değil, ve karenin altını gereksiz teknik metinle dolduruyordu.
  /// ⚠ Bir ürün anahtarı DEĞİL — kullanıcıya açılan bir ayar yok, varsayılan
  /// dışına çıkan başka çağıran da olmamalı.
  final bool showDiagnostics;

  const SetupScreen({
    super.key,
    required this.services,
    this.share,
    this.showDiagnostics = true,
  });

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

/// "Yapay Zeka ile" liste görünümünün Devam Edenler/Son Oynananlar tabı —
/// web `localSubTab` ('active'|'recent'), `LiveGamesTab`'daki (Arkadaşınla)
/// BİREBİR AYNI çözüm (bkz. Setup.tsx: "çok sayıda devam eden YZ oyunu olan
/// biri için 'Son Oynadıklarım' listesi ekranın altına düşüp scroll
/// etmeden görünmüyordu"). "Oyun Davetleri" kavramı burada yok, yalnızca
/// iki sekme.
enum _LocalSubTab { active, recent }

/// Web `mainView` ('home' | 'local' | 'live') — Setup'ın HANGİ EKRANI (12
/// Aralık 2026 ana sayfa yeniden tasarımı, ROADMAP #55): `home` = dört kartlı
/// ana sayfa (HER açılışta; giriş varsayılanı KAPALI), `local` = "Yapay Zekaya
/// Karşı", `live` = "Arkadaşınla Canlı". Eskiden `bool _liveView`
/// (iki üst sekme) idi.
enum _MainView { home, local, live }

class _SetupScreenState extends State<SetupScreen>
    with WidgetsBindingObserver, RouteAware {
  int _count = 2;

  /// ZORLUK (ROADMAP #23 Faz 4 — web `Setup.tsx`in `level` state'i).
  /// Kullanıcının SEÇTİĞİ seviye; seçmediyse `null` ve varsayılan TÜRETİLİR
  /// (`_level`): misafire her zaman, girişliye ilk oyunda Kolay; sonrası
  /// Normal (ROADMAP #41 karar 7, web `chosenLevel ?? defaultAiLevel(…)`
  /// ile aynı — bulut
  /// kayıtları geç gelince kendiliğinden düzelir). Misafirde de var. Oyun
  /// BAŞINDA kilitlenir, 4 kişilikte üç YZ'ye birden uygulanır.
  AiLevel? _chosenLevel;

  AiLevel get _level =>
      _chosenLevel ??
      defaultAiLevel(_ilkOyunMu(), misafir: widget.services.auth.user == null);

  /// Depo açılınca doldurulur — zorluk varsayılanının "ilk oyun mu"
  /// sorusunu build içinde (senkron) cevaplayabilmek için.
  FlagsStore? _flags;

  /// Web `mainView` — hangi ekran (bkz. [_MainView]). Ekran değişimi
  /// yalnızca görünümü değiştirir; YZ tarafının state'i (kayıtlar/form)
  /// mount'ta kaldığından geçişte kaybolmaz.
  _MainView _mainView = _MainView.home;

  /// Web: sekme değişiminde (Arkadaşınla ↔ Yapay Zeka ile) her zaman
  /// "Devam Edenler"e döner (`useEffect(() => setLocalSubTab('active'),
  /// [mainView])`) — `_mainView`'i değiştiren HER yer bunu da sıfırlamalı.
  _LocalSubTab _localSubTab = _LocalSubTab.active;

  /// "Arkadaşınla (N)" rozeti — bekleyen davet + sırası çağıranda olan
  /// aktif oyun toplamı (web `liveActionCount`). LiveGamesTab kendi
  /// listesini ayrıca çeker — küçük bir tekrar fetch pahası web'in de
  /// kabul ettiği bir ödün.
  int _liveActionCount = 0;

  /// Bitişini GÖRMEDİĞİ Canlı oyunlar (3 Eylül 2026, kullanıcı isteği).
  /// Sahibi burası, çünkü aynı liste İKİ yeri birden besliyor:
  /// "Arkadaşınla" ÜST sekmesinin rozeti ve `LiveGamesTab`'ın
  /// "Son Oynananlar" ALT sekmesinin rozeti + satırlardaki "YENİ".
  ///
  /// ⚠ Rozet yalnızca UYGULAMA İÇİNDE: girişte hangi sekmenin açılacağına
  /// ([decideInitialMainView]) BİLEREK karışmıyor — o "yapacak işin var"
  /// demek, biten bir oyun ise haber. Kullanıcı kararı. Web ikizi:
  /// `Setup.tsx` → `finishedUnseen`.
  List<String> _finishedUnseen = const [];

  /// "Yapay Zeka ile (N)" rozeti — web `Setup.tsx`'teki `localSaveCount` ile
  /// BİREBİR aynı formül: girişli kullanıcıda devam eden bulut kaydı sayısı,
  /// misafirde tek slot olduğundan 0 ya da 1. Bu, "Devam Edenler" alt
  /// sekmesinin rozetiyle AYNI sayı olmak zorunda — kapsayan sekmenin
  /// rozeti kapsananların toplamıdır (kök `CLAUDE.md`, `CountBadge`
  /// "toplama kuralı"); ayrışırlarsa zincir kopar.
  int get _localSaveCount => widget.services.auth.user != null
      ? (_cloudSaves?.length ?? 0)
      : (_savedState != null ? 1 : 0);
  Timer? _liveBadgeDebounce;

  /// Öne dönüşte bulut senkronunun debounce'u — bekleyen timer dispose'ta
  /// iptal edilmezse widget söküldükten sonra ateşlenip "A Timer is still
  /// pending" flake'i üretir (Parça 11/21'in aynı dersi).
  Timer? _cloudSyncDebounce;
  void Function()? _unsubscribeLiveBadge;

  // ⚠ Girişte "bekleyen iş varsa Arkadaşınla'yı otomatik aç" kuralı KALDIRILDI
  // (web 12 Aralık 2026, kullanıcı: "otomatik açılış kapansın, ana sayfa hep
  // açılsın"; ROADMAP #55). `decideInitialMainView` (`online_games_api.dart`)
  // DURUYOR — `initial_main_view_parity_test` web golden'ına karşı kilitli
  // (fonksiyon web'de de duruyor, yalnızca çağrılmıyor); uzun aradan dönüşte
  // kararı yeniden silahlayan `AwayTracker` bağlantısı da buradan sökülü.

  /// Web `lastAuthUserIdRef` (`useRef<string|null>(null)`) — React'te bu
  /// ref'in effect'i mount'tan HEMEN sonra bir kez kendiliğinden çalışıp
  /// `current`'ı gerçek mount id'sine eşitliyor (`prev===null` olduğundan
  /// sıfırlamıyor). `ChangeNotifier.addListener` mount'ta ASLA otomatik
  /// tetiklenmediğinden, bu ilk-çalışma `initState`'te elle taklit ediliyor
  /// (aşağı bkz.) — aksi halde İLK gerçek `_onAuthEvent` (ör. gerçek bir
  /// çıkış) `prevAuthId==null` görüp yanlışlıkla "ilk çalışma" sanılırdı.
  /// Yalnızca GİRİŞLİDEN başka bir şeye geçiş (çıkış/hesap değişimi)
  /// `_liveView`'i sıfırlar — misafirken "Arkadaşınla"ya girip login olan
  /// kullanıcı (`prevAuthId==null`) o sekmede BİLEREK bırakılır (web 5
  /// Ağustos 2026 dersi: aksi halde biten bir hesabın "Arkadaşınla" seçimi
  /// bomboş bir sonraki hesaba taşınır).
  String? _lastAuthUserIdForLiveViewReset;

  /// Teşhis satırı için: depolama katmanı gerçekten açıldı mı ve sunucuya
  /// itilmeyi bekleyen kaç ayna var (10 Ağustos 2026 — depo açılamadığında
  /// offline hamleler sessizce kayboluyordu, cihazda görünür bir iz yoktu).
  String _diagStorage = 'depo…';
  int _diagPendingMirrors = 0;

  /// Yarım oyun hatırlatmasının platformdaki durumu (12 Ekim 2026,
  /// `YarimOyunHatirlatici.teshis`) — null ise satıra hiçbir şey eklenmez.
  String? _diagHatirlatma;

  LocalGameRepo? _repo;
  GamesRepo? _games;
  bool _saveChecked = false;
  GameState? _savedState; // null = kayıt yok
  int? _savedAtMs;

  // Girişli kullanıcının bulut kayıtları (web cloudSaves state'i) —
  // null: henüz çekilmedi/alınamadı. `_creatingLocal` web'in aynı adlı
  // state'i: kurulum formu yalnızca "+ Yeni Yapay Zeka Oyunu Aç" ile açılır.
  List<CloudSave>? _cloudSaves;
  bool _creatingLocal = false;
  final _liveFormBack = LiveFormBack();
  // Misafir kaydını hesaba taşıyan akışın mükerrer-çalışma kilidi (web
  // migratingSavedGameRef).
  bool _migratingGuest = false;
  // Oyun ekranı bu ekranın ÜSTÜNDE açık mı. Setup route'u o sırada ayakta
  // kalır (dispose olmaz), yani auth dinleyicisi de çalışmaya devam eder —
  // oyun ortasında giriş yapılınca `_syncCloud` tetiklenir. O anda misafir
  // slotu ÇALIŞAN OYUNUN defteridir ve devri `GameSessionHost` yapar;
  // migrasyon da aynı slota koşarsa aynı oyun hem buluta hem misafir slotuna
  // yazılır ve bulut kopyası bir daha güncellenmeyen bayat bir "Devam Eden
  // Oyun" olarak kalır (15 Eylül 2026 cihaz turunda görüldü).
  bool _gameRouteOpen = false;
  // Hesap değişimi kararı `user` REFERANSINA değil id'ye bakar — web dersi:
  // her onAuthStateChange (TOKEN_REFRESHED dahil) yeni bir User nesnesi
  // verir; referansa bakmak "bir kez"lik sıfırlamaları saatlik tekrara
  // çevirirdi. Mount'ta mevcut id ile başlar (mount yolu dokunulmaz).
  String? _lastUserId;
  // Son bildirimdeki `profileLoading` — yalnız true → false geçişi senkron
  // tetikler (bkz. `_onAuthEvent`, HA2-M1).
  bool _lastProfileLoading = false;

  // Davet linki işleme kilidi + girişsiz önizlemenin tek seferlik bayrağı.
  bool _processingInvites = false;

  /// Bulut kaydı listesi sunucuya ulaşamadı — YZ sekmesi elde gösterilecek
  /// kayıt yoksa çevrimdışı önerisini gösterir. (Kayıt VARSA liste aynen
  /// çizilir: devam eden YZ oyunları çevrimdışı da oynanabiliyor.)
  bool _cloudSavesFailed = false;
  String? _previewedInviteToken;

  int _lastLiveRequestSeq = 0;

  void _onLiveGameRequest() {
    if (liveGameRequests.seq == _lastLiveRequestSeq || !mounted) return;
    _lastLiveRequestSeq = liveGameRequests.seq;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) {
      Navigator.of(context).popUntil((r) => r == route);
    }
    setState(() {
      _mainView = _MainView.live;
      _localSubTab = _LocalSubTab.active;
    });
  }

  @override
  void initState() {
    super.initState();
    _lastUserId = widget.services.auth.user?.id;
    _lastProfileLoading = widget.services.auth.profileLoading;
    _lastAuthUserIdForLiveViewReset =
        _lastUserId; // React'in mount-anı effect'i
    widget.services.auth.addListener(_onAuthEvent);
    // Arkadaşlar penceresinin OYNA'sı (ROADMAP #41 karar 23): oyun ekranı
    // açıksa Setup'a dön (oyun kayıtlı) ve "Arkadaşınla"ya geç. İsteği
    // TÜKETMEZ — formu `LiveGamesTab` açar.
    _lastLiveRequestSeq = liveGameRequests.seq;
    liveGameRequests.addListener(_onLiveGameRequest);
    // "Canlı sekmesini aç" istekleri (Faz 3): bildirimdeki oyun tahta
    // olarak açılamadığında (davet beklemede / listede yok) _HomeGate bu
    // sayacı artırıyor — kullanıcı en azından doğru sekmeye insin.
    widget.services.liveTabRequests.addListener(_onLiveTabRequest);
    // Bağlantı durumu — çevrimdışı mesajı ANINDA çıksın (web
    // `useOnlineStatus`; portta önce ağ çağrısının düşmesi bekleniyordu).
    widget.services.onlineStatus.addListener(_onConnectivity);
    // Kuyruktaki geri bildirimleri tekrar dene — web App.tsx'in mount +
    // 'online' olayındaki flushPendingFeedback refleksi; mobil karşılığı
    // Setup'a her geliş. Oyun kayıtlarının aksine oturum BEKLEMEZ
    // (feedback_api.dart'taki not), bu yüzden _syncCloud'a değil buraya.
    unawaited(widget.services.feedback?.flushPending());
    final storage = widget.services.storage;
    // setState şart: "Son Oynadıklarım" bölümü bu repoya bağlı çizildiğinden
    // (5c), repo geldiğinde ekranın yeniden kurulması gerekiyor. Önceki
    // kullanımlar (kaydet/sürdür akışları) alanı yalnızca olay anında
    // okuduğundan bunu gerektirmiyordu.
    unawaited(widget.services.games?.then((g) {
      if (mounted) setState(() => _games = g);
    }));
    if (storage != null) {
      storage.then((s) async {
        if (mounted) {
          setState(() {
            _diagStorage = 'depo ok';
            _flags = s.flags;
          });
        }
        final repo = LocalGameRepo(s);
        _repo = repo;
        await _refreshSaveStatus(); // load süresi dolanı olaya çevirir
        await _sweepLocalAbandoned(); // web'in Setup süpürme refleksi
        unawaited(_syncCloud()); // girişliyse migrasyon + liste + flush
        unawaited(_processInvites()); // kuyruklanmış davet token'ları
      }).catchError((Object e) {
        // Depo AÇILAMADI: kalıcılık yok. Sessiz kalmak, kullanıcının
        // hamlelerini kaybettiğini fark etmemesi demek — teşhis satırında
        // görünür kıl.
        debugPrint('[Kelimeki] depolama açılamadı: $e');
        if (mounted) setState(() => _diagStorage = 'DEPO YOK');
      });
    } else {
      _saveChecked = true; // depo yok (test ortamı) — kalıcılıksız çalış
      unawaited(_syncCloud());
    }
    // Uygulama açıkken gelen davet linki (deep link) — inbox haber verir.
    widget.services.inviteInbox?.addListener(_onInviteEvent);

    // "Arkadaşınla (N)" rozeti — web `subscribeMyOnlineGames` + foreground
    // dinleyicileri deseni (LiveGamesTab'daki aynı desen); Realtime olayları
    // 300ms debounce ile tek tazelemeye iner.
    WidgetsBinding.instance.addObserver(this);
    // İkinci geçiş, kanalın KOPUP yeniden bağlanması: kopukken yayınlanan
    // olaylar KAYIPTIR, o yüzden yeniden bağlanmanın kendisi bir tazeleme
    // sinyalidir. `LiveGamesTab` bu kancayı baştan beri taşıyordu, rozet
    // taşımıyordu — 27 Ağustos 2026'da bunun bedeli ölçüldü (aşağı bkz.).
    _unsubscribeLiveBadge = widget.services.onlineGames?.gateway.subscribe(
        _scheduleLiveBadgeRefresh,
        onResubscribe: _scheduleLiveBadgeRefresh);
    // Bağlantı geri geldiğinde de tazele — web `Setup.tsx` bunun için
    // `window.addEventListener('online', …)` kuruyor (visibilitychange/focus
    // ile birlikte); portta yalnızca öne dönüş taşınmıştı, `online` karşılığı
    // EKSİKTİ. Yani bu bir parite kırılmasıydı.
    widget.services.onlineStatus.addListener(_onLiveBadgeConnectivity);
    unawaited(_refreshLiveBadge());
  }

  void _onInviteEvent() => unawaited(_processInvites());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rota aboneliği initState'te KURULAMAZ — `ModalRoute.of` InheritedWidget
    // okuduğundan orada henüz hazır değil. Tekrar tekrar çağrılması zararsız:
    // `RouteObserver.subscribe` aynı (abone, rota) çiftini bir kez tutuyor.
    final route = ModalRoute.of(context);
    if (route is PageRoute) kRouteObserver.subscribe(this, route);
  }

  /// Üstümüzdeki tam ekran rota kapandı — Setup yeniden görünür.
  ///
  /// Web'in Setup'ı unmount edip remount ederek BEDAVA aldığı tazeleme; port
  /// Setup'ı `MaterialApp.home`da tuttuğundan onu elle vermek zorunda (gerekçe:
  /// `ui/route_observer.dart`). Canlı tahtayı açan HANGİ kapı olursa olsun —
  /// liste, ya da Sürüm B'nin bildirim kapısı — dönüş bu noktadan geçer.
  @override
  void didPopNext() => _scheduleLiveBadgeRefresh();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _scheduleLiveBadgeRefresh();
    // Bulut senkronu da öne dönüşte tazelenmeli — web'in `refreshCloudSaves`
    // için kurduğu visibilitychange/focus/online dinleyicilerinin karşılığı
    // (App.tsx, 4 Ağustos 2026). Mobilde bu HİÇ taşınmamıştı: Setup'ta
    // otururken ağ geri gelirse hiçbir şey `_syncCloud`u tetiklemiyordu,
    // yani offline'da biriken ayna ancak kullanıcı bir oyuna girip çıkınca
    // ya da uygulamayı yeniden başlatınca sunucuya itiliyordu. 10 Ağustos
    // 2026'da TESTING.md 8.3 koşulurken görüldü: oyun cihazda listedeydi
    // ama web'de dakikalarca görünmedi (veri kaybı değil, gecikme).
    // Ayrıca web'deki asıl gerekçe de geçerli: uygulama Setup'ta günlerce
    // arka planda kalırsa 7 günlük terk süpürmesi hiç çalışmıyordu.
    _scheduleCloudSync();
    // Geri bildirim kuyruğu da aynı gerekçeyle: initState'teki flush YALNIZCA
    // uygulama açılışında koşuyor (SetupScreen `MaterialApp.home`, oyunlar
    // `Navigator.push` ile açıldığından ekran hiç unmount OLMUYOR — "Setup'a
    // her geliş" notu bu yüzden yanıltıcıydı). Yani Setup'ta otururken ağ
    // dönerse kuyruk uygulama yeniden başlatılana kadar bekliyordu. Kuyruk
    // boşken `flushPending` ağa hiç dokunmadan erken dönüyor, bu yüzden her
    // öne dönüşte çağırmak bedelsiz — ayrı bir debounce'a gerek yok.
    unawaited(widget.services.feedback?.flushPending());
    // Davet kuyruğu da aynı gerekçeyle: ağ hatasında token geri konuyor
    // (bkz. `_processInvites`), ama onu yeniden deneyecek bir şey yoksa
    // kuyruk uygulama yeniden başlatılana kadar bekler. Kuyruk boşken
    // `takeAll` hiçbir şey döndürmeden çıkıyor, yani bu çağrı bedelsiz.
    unawaited(_processInvites());
  }

  /// KAÇIRILAN OLAY KALICI KAYBA DÖNÜŞÜYORDU (27 Ağustos 2026, kullanıcı
  /// bildirdi): zayıf bağlantıda Realtime kanalı kopunca kendi hamlelerinin
  /// yayınladığı olaylar kayboluyor; `pendingCounts()` de ağ hatasında `null`
  /// döndüğünden (bilinçli — bkz. `_refreshLiveBadge`) SON BİLİNEN rozet
  /// korunuyordu. Sonuç: "Arkadaşınla" rozeti 8'de takılı kalırken listedeki
  /// her satır "Rakibin hamlesi bekleniyor" diyordu — rozet ile liste
  /// birbiriyle ÇELİŞİYORDU, çünkü liste bu iki kancayı taşıyor, rozet
  /// taşımıyordu.
  ///
  /// Bu, bu projede kaçırılan olayın kalıcı kayba dönüştüğü DÖRDÜNCÜ yer
  /// (sohbet Realtime'ı, bulut senkronu, `useOnlineStatus` aynı çareyi
  /// almıştı). Olay tabanlı yeni bir durum eklerken ilk soru şu olmalı:
  /// "olay kaçarsa ne olur ve onu kim geri getirir?"
  void _onLiveBadgeConnectivity() {
    if (!mounted) return;
    if (widget.services.onlineStatus.online) _scheduleLiveBadgeRefresh();
  }

  void _scheduleLiveBadgeRefresh() {
    _liveBadgeDebounce?.cancel();
    _liveBadgeDebounce = Timer(const Duration(milliseconds: 300),
        () => unawaited(_refreshLiveBadge()));
  }

  void _scheduleCloudSync() {
    _cloudSyncDebounce?.cancel();
    _cloudSyncDebounce =
        Timer(const Duration(milliseconds: 300), () => unawaited(_syncCloud()));
  }

  /// Web `fetchPendingLiveGameCounts` + rozet birleşimi (`Setup.tsx`'teki
  /// aynı effect). Sayılar yalnızca ana sayfadaki iki kartın rozetini besler;
  /// kullanıcıyı hiçbir ekrana ZORLA çekmez (giriş varsayılanı kapalı).
  Future<void> _refreshLiveBadge() async {
    final repo = widget.services.onlineGames;
    final user = widget.services.auth.user;
    if (repo == null || user == null) {
      if (mounted && _liveActionCount != 0) {
        setState(() => _liveActionCount = 0);
      }
      return;
    }
    final counts = await repo.pendingCounts();
    if (!mounted || widget.services.auth.user?.id != user.id) return;
    // `null` = sayılar bilinmiyor (ağ): son bilinen rozet KORUNUR.
    if (counts == null) return;
    setState(() {
      _liveActionCount = counts.inviteCount + counts.myTurnCount;
      // ⚠ `null` = bilinmiyor → son bilineni KORU (yukarıdaki iki sayının
      // aynı doktrini). Boş liste yazmak rozeti sessizce kaybettirirdi.
      final unseen = counts.finishedUnseenIds;
      if (unseen != null) _finishedUnseen = unseen;
    });
  }

  /// Web `handleShare` — `?ref=arkadas` UTM etiketli site linki, sistem
  /// paylaş sayfasıyla. `shareBoard(png: null, ...)` zaten dosyasız/
  /// metin+link paylaşımını (`shareMessage`in web karşılığı burada sabit
  /// bir davet metni) yerleşik destekliyor — ikinci bir yardımcı yazmaya
  /// gerek yok. Web'in clipboard-fallback + "Link kopyalandı!" geçici
  /// durumu BİLİNÇLİ taşınmadı: `share_plus` iOS/Android'de her zaman
  /// native paylaş sayfasına düşer, "paylaşım API'si yok" durumu (yalnızca
  /// masaüstü tarayıcılara özgü) mobilde hiç oluşmaz.
  /// Terms/Privacy içindeki "Görüş Bildir formu" linki — AuthModal'daki
  /// aynı desen (web'de her iki modal da FeedbackModal'ı `general` ile açar).
  void _openFeedback() {
    final repo = widget.services.feedback;
    if (repo == null) return;
    showFeedbackModal(context,
        auth: widget.services.auth,
        feedback: repo,
        source: FeedbackSource.general);
  }

  /// Footer'daki "Paylaş" linkinin kendi kutusu — iPad popover ankrajı
  /// BURADAN alınmalı. `State.context` kullanmak ekranın TAMAMINI ankraj
  /// yapıyordu ve iPad'de paylaşım sessizce asılı kalıyordu (2 Eylül 2026,
  /// ölçüldü — bkz. `shareOriginFrom`). Desen oyun geçmişindeki
  /// `_captureKey.currentContext ?? context` ile aynı.
  final GlobalKey _shareLinkKey = GlobalKey();

  Future<void> _handleShare() {
    // GA4 `invite_link_shared` {source: setup_footer} — gerekçe ve ölçüm
    // sınırı friends_modal'daki eş çağrının yorumunda.
    analytics.log('invite_link_shared', {'source': 'setup_footer'});
    return (widget.share ?? shareBoard)(
      png: null,
      text: 'Hemen ücretsiz dene!',
      url: '$webOrigin/?ref=arkadas',
      origin: shareOriginFrom(_shareLinkKey.currentContext ?? context),
    );
  }

  /// Kuyruklanmış arkadaş daveti token'larını işler — web App.tsx'in
  /// `takePendingInviteToken` + `acceptFriendInvite` akışının karşılığı.
  /// Girişsizken kuyruk TÜKETİLMEZ (token giriş yapılana dek bekler; web'in
  /// e-posta-doğrulaması-açık senaryosuyla aynı gerekçe) — yalnızca son
  /// gelen link için bir kez "X seni eklemek istiyor" önizlemesi gösterilir
  /// (web'de bu önizleme /davet sayfasının işiydi; mobilde sayfa yok).
  /// Kabul BAŞARISIZSA token web'deki gibi DÜŞER (App.tsx da yalnızca
  /// loglar) — geçersiz/tükenmiş bir token'ın her açılışta yeniden
  /// denenmesi kilitlenme üretirdi. Kabulde web'in sessiz App.tsx yolundan
  /// BİLİNÇLİ sapma: sonuç diyaloğu gösterilir (linke tıklayan kullanıcı
  /// mobilde başka hiçbir geri bildirim almazdı; web'de onu /davet sayfası
  /// gösteriyor).
  Future<void> _processInvites() async {
    final friends = widget.services.friends;
    final storage = widget.services.storage;
    if (friends == null || storage == null || _processingInvites) return;
    final user = widget.services.auth.user;
    if (user == null) {
      final token = widget.services.inviteInbox?.lastToken;
      if (token == null || token == _previewedInviteToken) return;
      _previewedInviteToken = token;
      final name = await friends.inviteInfo(token);
      if (!mounted) return;
      if (name != null) {
        await showFriendInfoDialog(context,
            "$name seni Kelimeki'de arkadaş eklemek istiyor. Giriş yaptığında otomatik olarak ekleneceksiniz.");
        return;
      }
      // `inviteInfo` null döndü — SEBEBİ BİLİNMİYOR (`FriendsRepo.inviteInfo`
      // her hatayı null'a çeviriyor: geçersiz token de, düşen istek de).
      // Bu yüzden teşhis UYDURULMUYOR; bilinen tek sinyal olan bağlantı
      // durumuna bakılıyor — `offline_notice.dart`'ın "çevrimdışı DEĞİL,
      // yükleyemedik" ayrımıyla aynı disiplin. Öncesinde bu dal HİÇBİR ŞEY
      // göstermiyordu: misafir linke dokunuyor, ekranda hiçbir şey olmuyordu.
      if (!widget.services.onlineStatus.online) {
        // Çevrimdışıyken "bu token'ı zaten gösterdim" damgasını GERİ AL:
        // aksi halde bağlantı dönse bile aynı linke bir daha bakılmaz ve
        // kullanıcı çıkışsız bir uyarıda kalırdı (damga bu satırın üstünde,
        // istekten ÖNCE konuyor — mükerrer diyalogları önlemek için).
        _previewedInviteToken = null;
        await showFriendInfoDialog(
            context, 'Davet linkini açmak için internet bağlantısı gerekiyor.');
        return;
      }
      await showFriendInfoDialog(context,
          'Bu davet linki açılamadı — süresi dolmuş ya da geçersiz olabilir.');
      return;
    }
    _processingInvites = true;
    try {
      final s = await storage;
      // Mükerrer/bozuk kayıt elemesi saf yardımcıda (gerekçe orada —
      // soğuk başlangıçta aynı token iki kez kuyruğa girebiliyor).
      final events =
          inviteTokensFromEvents(await s.events.takeAll(friendInviteTokenKind));
      for (final token in events) {
        try {
          final name = await friends.acceptInvite(token);
          if (mounted) {
            await showFriendInfoDialog(
                context, '${name ?? 'Bir oyuncu'} ile artık arkadaşsınız.');
          }
        } catch (err) {
          // 26 Ağustos 2026 — ROADMAP madde 1'in "portta davet kabulü
          // SESSİZCE düşüyor" maddesi. Burası yalnızca `debugPrint`liyordu:
          // kişi kendi davet linkine (ya da süresi geçmiş bir linke)
          // dokununca ekranda HİÇBİR ŞEY olmuyordu. Web `FriendInvitePage`
          // bunu 25 Ağustos'ta çözdü; karar mantığı `inviteAcceptErrorText`e
          // çıkarıldı, iki taraf artık aynı kuralı okuyor.
          debugPrint('[Kelimeki] davet kabul edilemedi (token düştü): $err');
          // Beklenen retler (P0001 — "Kendi linkinle arkadaş olamazsın.") ve
          // ağ hataları telemetriye GİTMEZ: gürültü sinyali boğar
          // (`ErrorReporter`in "NE KAYDEDİLMEZ" kuralı; `report` varsayılan
          // `manual` türünde ağ filtresini kendisi UYGULAMAZ).
          if (!inviteAcceptKaliciRet(err) && !isNetworkError(err)) {
            errorReporter.report(err, context: 'setup._processInvites');
          }
          // AĞ HATASINDA TOKEN KUYRUĞA GERİ KONUYOR (26 Ağustos 2026,
          // kullanıcı kararı). `takeAll` YIKICI — okurken siliyor (tek
          // transaction: SELECT + DELETE) — yani istek tam o anda düşerse
          // davet hem kurulmuyor hem token kayboluyordu; kullanıcının tek
          // çaresi linke yeniden dokunmaktı, link elinde yoksa davet
          // tamamen kayıptı.
          //
          // YALNIZCA ağ hatası geri konuyor: sunucunun KALICI reddini
          // (P0001 — "Kendi linkinle arkadaş olamazsın.") geri koymak,
          // her açılışta aynı diyaloğu gösteren ölümsüz bir kayıt üretirdi.
          // Bilinmeyen hatalar da geri KONMUYOR — sebebini bilmediğimiz
          // bir şeyi sonsuza dek tekrarlatmak yanlış taraf; onlar zaten
          // telemetriye düşüyor (yukarıda).
          if (isNetworkError(err)) {
            await s.events.add(friendInviteTokenKind, {'token': token});
          }
          if (mounted) {
            await showFriendInfoDialog(context, inviteAcceptErrorText(err));
          }
        }
      }
    } finally {
      _processingInvites = false;
    }
  }

  /// Süresi dolan MİSAFİR kaydından doğan terk olaylarını -2 cezalı teslim
  /// kayıtlarına çevirir (girişsizken kayıt kuyruğa girer, kişi 7 gün içinde
  /// bu cihazda giriş yaparsa hesabına işlenir — web'in aynı akışı).
  Future<void> _sweepLocalAbandoned() async {
    final repo = _repo;
    if (repo == null) return;
    // `games` ÖNCE çözülüyor: drain yıkıcı (takeAll = SELECT+DELETE), yani
    // önce boşaltıp sonra "games yoksa dön" demek olayları kaybettirirdi.
    final games = _games ?? await widget.services.games;
    if (games == null) return;
    final events = await repo.drainAbandonedGames();
    if (events.isEmpty) return;
    for (final e in events) {
      await games.recordAbandoned(e.state, endedAtMs: e.savedAtMs);
    }
  }

  @override
  void dispose() {
    kRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    widget.services.auth.removeListener(_onAuthEvent);
    liveGameRequests.removeListener(_onLiveGameRequest);
    widget.services.liveTabRequests.removeListener(_onLiveTabRequest);
    widget.services.onlineStatus.removeListener(_onConnectivity);
    widget.services.inviteInbox?.removeListener(_onInviteEvent);
    _liveBadgeDebounce?.cancel();
    _cloudSyncDebounce?.cancel();
    widget.services.onlineStatus.removeListener(_onLiveBadgeConnectivity);
    _unsubscribeLiveBadge?.call();
    super.dispose();
  }

  /// Faz 3 — bildirim yönlendirmesinin sekme dalı. Sayaç her arttığında
  /// Arkadaşınla'ya geç; alt sekme kuralı (`_mainView` değişen her yer
  /// `_localSubTab`ı sıfırlar) burada da geçerli. "Oyun Davetleri" alt
  /// sekmesini AYRICA seçmek gerekmiyor: bekleyen davet varken LiveGamesTab
  /// zaten o alt sekmeyle açılıyor (kendi varsayılan-kova kuralı, testli).
  void _onLiveTabRequest() {
    if (!mounted) return;
    setState(() {
      _mainView = _MainView.live;
      _localSubTab = _LocalSubTab.active;
    });
  }

  void _onAuthEvent() {
    final id = widget.services.auth.user?.id;

    // Web `lastAuthUserIdRef`: yalnızca GİRİŞLİDEN başka bir şeye (çıkış/
    // hesap değişimi) geçişte `_mainView`'ı ANA SAYFAYA sıfırlar — `prev ==
    // null` iken (misafirken login olan kullanıcı) BİLEREK dokunmaz.
    final prevAuthId = _lastAuthUserIdForLiveViewReset;
    _lastAuthUserIdForLiveViewReset = id;
    if (prevAuthId != null && prevAuthId != id && _mainView != _MainView.home) {
      if (mounted) {
        setState(() {
          _mainView = _MainView.home;
          _localSubTab = _LocalSubTab.active;
        });
      }
    }

    final idDegisti = id != _lastUserId;
    if (idDegisti) {
      // Çıkış ya da hesap değişimi: önceki hesabın listesi/form durumu
      // yeni hesaba sızmasın (web mainView/cloudSaves sıfırlama dersleri).
      _lastUserId = id;
      if (mounted) {
        setState(() {
          _cloudSaves = null;
          _creatingLocal = false;
          _liveActionCount = 0;
          _finishedUnseen = const [];
        });
      }
    }
    // Ağa çıkan senkron YALNIZCA iki geçişte koşar — web'in iki bağımlılığı:
    // hesap değişimi (`user?.id`) ve profilin yüklenmesi (`profileLoading`
    // true → false; misafir migrasyonu `accountName`i bekliyor, `App.tsx`
    // `[user?.id, profileLoading]`). HA2-M1 (17 Aralık 2026): `AuthService`
    // aynı hesapta da bildirim yayınlıyor (saatlik `tokenRefreshed`,
    // `refreshProfile`); burası her birinde bulut listesini + Canlı rozetini
    // yeniden çekiyordu (ölçüldü: bildirim başına +1 liste isteği).
    final profilYuklendi =
        _lastProfileLoading && !widget.services.auth.profileLoading;
    _lastProfileLoading = widget.services.auth.profileLoading;
    if (!idDegisti && !profilYuklendi) return;
    unawaited(_syncCloud());
    // Giriş gerçekleşince kuyrukta bekleyen davet token'ları işlenir
    // (web'in `useEffect([user])` + takePendingInviteToken karşılığı).
    unawaited(_processInvites());
    unawaited(_refreshLiveBadge());
  }

  /// Girişliyse: önce misafir kaydını hesaba taşımayı dener (profil hazır
  /// olduğunda — accountName kesinleşmeden yüklenirse "Sıra: Misafir" kalıcı
  /// kalırdı, web'in profileLoading beklemesi), sonra listeyi tazeler.
  Future<void> _syncCloud() async {
    final auth = widget.services.auth;
    final cloud = widget.services.cloudSaves;
    final user = auth.user;
    if (user == null || cloud == null) return;
    // ⚠ BU ADIMLARIN HİÇBİRİ LİSTEYİ ENGELLEYEMEZ.
    // Web'de bunlar ÜÇ AYRI effect (misafir migrasyonu, `flushPendingGames`,
    // `refreshCloudSaves`); port hepsini tek fonksiyonda ardışık koşturuyor.
    // 13 Ağustos 2026'da bunun bedeli görüldü: kullanıcı "Yapay Zeka ile"
    // sekmesinde kalıcı "Yükleniyor…" bildirdi (hesabın SIFIR bulut kaydı
    // vardı, yani başarılı bir liste boş liste dönmeliydi). Buradaki bir
    // istisna `_syncCloud`'u yarıda kesiyor, `_cloudSaves` sonsuza dek null
    // kalıyor ve "Yükleniyor…" TERMİNAL bir duruma dönüşüyordu — üstelik
    // çağrı `unawaited` olduğundan hata da görünmüyordu.
    // Bağlantı YOKSA ağ adımlarının hiçbiri denenmez (17 Ekim 2026, uçakta
    // ölçüldü): her biri düşmek için 10+ sn bekliyor ve yerel aynadan kurulan
    // liste "Yükleniyor…" arkasında 20-30 sn gecikiyordu. Bağlantı dönünce
    // `_onConnectivity` senkronu yeniden koşturur; bekleyen ayna/kuyruk o
    // turda sunucuya iner, yani atlanan hiçbir şey kaybolmaz.
    final offline = !widget.services.onlineStatus.online;
    final repo = _repo;
    // ⚠ `_gameRouteOpen` iken migrasyon KOŞMAZ (bkz. alanın kendi notu):
    // o slot şu an oynanan oyunundur ve misafir→bulut devrini
    // `GameSessionHost` yapar. Ekrandan dönüşte `_openGame` `_syncCloud`'u
    // yeniden çağırdığından bekleyen gerçek bir misafir kaydı gecikmeli de
    // olsa taşınır.
    if (repo != null &&
        !offline &&
        !auth.profileLoading &&
        !_migratingGuest &&
        !_gameRouteOpen) {
      _migratingGuest = true;
      try {
        final moved = await cloud.migrateGuestSave(
          guestRepo: repo,
          userId: user.id,
          accountName: auth.accountName,
        );
        if (moved && mounted) await _refreshSaveStatus();
      } catch (e) {
        debugPrint('[Kelimeki] misafir kaydı taşınamadı, listeye devam: $e');
      } finally {
        _migratingGuest = false;
      }
    }
    // Kuyrukta bekleyen bitmiş/terk edilmiş oyun kayıtlarını (misafirken
    // ya da offline'da biriken) bu hesaba işle — web'in `flushPendingGames`
    // refleksi (açılış + giriş durumu değişimi).
    // `services.games` bir Future — açılışta çözülmediyse/fırladıysa liste
    // yine çekilmeli (yukarıdaki nota bkz.).
    GamesRepo? games;
    try {
      games = _games ?? await widget.services.games;
    } catch (e) {
      debugPrint('[Kelimeki] games deposu alınamadı, listeye devam: $e');
    }
    if (games != null && !offline) unawaited(games.flushPending());

    // Offline'da yerel aynada biriken devam eden oyunları ÖNCE sunucuya it
    // (Parça 38) — listeleme bunu beklemeli ki taze satırları görsün.
    // Başarısız olanlar aynada kalır; `list(userId:)` onları zaten
    // bindirdiğinden kullanıcı offline'da da güncel oyununu görür.
    // Flush FIRLARSA liste yine çekilmeli (10 Ağustos 2026): depo
    // açılamadığında `flushMirrored` hata veriyor ve bu satır tüm senkronu
    // — 7 günlük süpürme dahil — bloke ediyordu. Repo artık hatayı kendi
    // içinde yutuyor, bu try ikinci bir güvenlik ağı.
    try {
      if (!offline) await cloud.flushMirrored(user.id);
    } catch (e) {
      debugPrint('[Kelimeki] ayna itilemedi, listeye devam: $e');
    }
    CloudSaveList? list;
    try {
      list = await cloud.list(userId: user.id, offline: offline);
      if (list != null) {
        // 7 günü dolup bu turda iddia edilen kayıtlar → -2 cezalı teslim
        // (web refreshCloudSaves'in claim dalı). Ceza yazımı FIRLARSA liste
        // yine çizilmeli — aksi halde tek bir başarısız `games` yazması
        // ekranı kalıcı "Yükleniyor…"da bırakırdı.
        for (final a in list.abandoned) {
          await games?.recordAbandoned(a.state, endedAtMs: a.updatedAtMs);
        }
      }
    } catch (e) {
      debugPrint('[Kelimeki] bulut kaydı listesi/cezası hata verdi: $e');
    }
    if (!mounted || widget.services.auth.user?.id != user.id) return;
    var pending = 0;
    try {
      pending = await cloud.pendingMirrorCount(user.id);
    } catch (e) {
      debugPrint('[Kelimeki] bekleyen ayna sayısı alınamadı: $e');
    }
    if (!mounted) return;
    if (list == null && _cloudSaves != null) {
      setState(() {
        _cloudSavesFailed = true;
        _diagPendingMirrors = pending; // ağ hatası eskiyi ezmesin
      });
      return;
    }
    setState(() {
      _cloudSavesFailed = list == null;
      // Çevrimdışı + yerelde ne önbellek ne ayna var (ör. girişten sonraki
      // İLK açılış uçak modunda): liste "bilinmiyor" ama bekleyecek bir ağ
      // da yok. null bırakmak ekranı sonsuza dek "Yükleniyor…"da tutardı;
      // boş liste çevrimdışı bilgilendirmesini (YZ ile oyna) gösterir ve
      // bağlantı dönünce senkron gerçek listeyi getirir.
      _cloudSaves = list?.saves ?? (offline ? const <CloudSave>[] : null);
      _diagPendingMirrors = pending;
    });
  }

  /// Normal biten oyunun `games` kaydı + anonim bitiş telemetrisi
  /// (web'in oyun-bitti effect'i). Misafirse kayıt kuyruğa girer.
  Future<void> _recordFinishedGame(GameState state) async {
    final games = _games ?? await widget.services.games;
    await games?.recordFinished(state);
    // Kayıt sunucuya düştüğü an k-lig ödül kontrolü — `games` INSERT
    // trigger'ı (`games_award_league_rewards`) ödülü AYNI transaction'da
    // açtığından hemen ardından çekmek güvenli (web App.tsx'teki
    // `saveGameDurable(...).then(requestLeagueRewardCheck)` deseni). O anda
    // etkin host oyun ekranınınki; misafirde kayıt kuyruğa girer, kontrol
    // boş döner ve ödül girişten sonraki ilk kontrolde görünür.
    requestLeagueRewardCheck();
  }

  Future<void> _refreshSaveStatus() async {
    unawaited(_refreshReminderDiag());
    final repo = _repo;
    if (repo == null) return;
    final state = await repo.loadSave();
    final at = state != null ? await repo.savedAtMs() : null;
    if (!mounted) return;
    setState(() {
      _saveChecked = true;
      _savedState = state;
      _savedAtMs = at;
    });
  }

  Future<void> _refreshReminderDiag() async {
    final h = widget.services.yarimOyun;
    if (h == null || !widget.showDiagnostics) return;
    final t = await h.teshis();
    if (mounted && t != _diagHatirlatma) setState(() => _diagHatirlatma = t);
  }

  Future<void> _openGame(GameController controller, SetWordSource words,
      {String? resumeCloudId}) async {
    // Girişli kullanıcının oyunu SUNUCUYA yazılır (CloudGameSession),
    // misafir slotuna HİÇ dokunulmaz — web'in "girişliyken localStorage'a
    // yazılmaz" kuralının eşleniği (mükerrer terk cezası önlemi; giriş
    // öncesi eski misafir kaydı zaten migrasyonla taşınıp silinmiş olur).
    final cloud = widget.services.cloudSaves;
    // Oyun bittiği AN kaydı tutulur — web'in `[state.isGameOver]` effect'i
    // gibi (ekran açıkken, GameOver modalı kapatılmasa bile). Uygulama o
    // anda kill edilse bile kayıt kuyruğa/sunucuya çoktan gitmiş olur.
    var recorded = false;
    void recordOnGameOver() {
      if (!controller.state.isGameOver) {
        // Yeni bir oyun başladı — bayrak SIFIRLANMAK ZORUNDA. Ekran
        // eskiden yalnızca Setup'a dönerek terk edilebildiğinden (o da bu
        // closure'ı bitirdiğinden) tek seferlik bir bool yetiyordu; "TEKRAR
        // OYNA" (Parça 60) aynı ekranda ikinci bir oyun başlatabildiğinden
        // bayrak sıfırlanmazsa o oyun HİÇ kaydedilmezdi — ne `games` satırı
        // ne k-lig puanı (bkz. mobile/CLAUDE.md Parça 60).
        recorded = false;
        return;
      }
      if (recorded) return;
      recorded = true;
      unawaited(_recordFinishedGame(controller.state));
      // Biten oyun yarım değil — bekleyen hatırlatma (varsa) düşer.
      final hatirlatici = widget.services.yarimOyun;
      if (hatirlatici != null) unawaited(hatirlatici.oyunBitti());
    }

    controller.addListener(recordOnGameOver);

    // Yarım kalan oyun hatırlatması (1 Ekim 2026): oyun ekranı AÇIKKEN
    // uygulama arka plana giderse de kurulur — kullanıcıların çoğu oyunu
    // logoyla değil, telefonu bırakarak yarıda bırakıyor. Öne dönüşte
    // `_HomeGate` iptal eder. `onHide` iki platformda da arka plana gidişin
    // ortak olayı (Android: inactive→hidden→paused, iOS: inactive→hidden).
    final yarimOyun = widget.services.yarimOyun;
    final yasamDongusu = yarimOyun == null
        ? null
        : AppLifecycleListener(
            onHide: () => unawaited(yarimOyun.oyundanAyrildi(controller.state)),
          );

    // Kayıt oturumu (misafir slotu ↔ bulut satırı) ve 1. oyuncunun adı artık
    // OTURUMA CANLI bağlı — oyun ekranından giriş yapılabildiği için ikisi de
    // oyun ortasında değişebilir (15 Eylül 2026 cihaz turu; gerekçe ve vaka
    // `game_session_host.dart`ın başlığında). Hedefi burada bir kez seçmek
    // bulutta bayat bir hayalet satır bırakıyordu.
    final host = GameSessionHost(
      controller: controller,
      auth: widget.services.auth,
      guestRepo: _repo,
      cloud: cloud,
      resumeCloudId: resumeCloudId,
    );
    // Oyun ekranı açıkken misafir slotu ÇALIŞAN OYUNUN defteridir: Setup'ın
    // auth dinleyicisi (`_syncCloud`) o slotu buluta taşımaya kalkarsa devirle
    // yarışır ve aynı oyun iki yere birden yazılır. Devir `host`un işi.
    _gameRouteOpen = true;
    await Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'game'),
      builder: (_) => GameScreen(
        controller: controller,
        words: words,
        meanings: widget.services.meanings,
        auth: widget.services.auth,
        // Zoom tanıtım balonunun bayrakları (1 Eylül 2026) — verilmezse
        // balon hiç çıkmaz, yani bu satır özelliğin AÇMA anahtarı.
        storage: widget.services.storage,
        stats: widget.services.stats,
        games: widget.services.games,
        feedback: widget.services.feedback,
        friends: widget.services.friends,
        chat: widget.services.chat,
        leagueRewards: widget.services.leagueRewards,
        onlineStatus: widget.services.onlineStatus,
      ),
    ));
    _gameRouteOpen = false;
    yasamDongusu?.dispose();
    await host.end();
    controller.removeListener(recordOnGameOver);
    await _yarimOyunCikisi(controller.state);
    // Güvenlik ağı: dinleyici bir şekilde kaçırdıysa (ör. restore edilmiş
    // zaten bitmiş bir state) çıkışta bir kez daha denenir — `recorded`
    // bayrağı çift kaydı engeller (her çağrı YENİ bir id üretirdi).
    recordOnGameOver();
    controller.dispose();
    // Web'de oyun başlayınca Setup unmount olup `creatingLocal` kendiliğinden
    // sıfırlanıyor; burada ekran mount'ta kaldığından dönüşte elle sıfırlanır
    // — dönüş her zaman listeye (web "sonraki mount'ta sıfırlanır" davranışı).
    if (mounted && _creatingLocal) setState(() => _creatingLocal = false);
    await _refreshSaveStatus();
    await _syncCloud();
  }

  /// Yarım bir oyundan logoyla çıkıldı: gerekirse önce izin kartı (misafir
  /// dahil — `yarimOyunIzniAkisi`), sonra hatırlatma kurulur. Sıra önemli:
  /// izin bu turda verildiyse hatırlatma AYNI çıkışta kurulabilsin.
  /// Kurma kararının tamamı `YarimOyunHatirlatici`de (bitmiş/hiç
  /// oynanmamış/zaten hatırlatılmış oyun için hiçbir şey yapmaz).
  Future<void> _yarimOyunCikisi(GameState s) async {
    final hatirlatici = widget.services.yarimOyun;
    if (hatirlatici == null) return;
    final yarim =
        s.phase == GamePhase.play && !s.isGameOver && s.turnCount >= 2;
    if (!yarim) return;
    final messaging = widget.services.pushMessaging;
    final storage = widget.services.storage;
    if (messaging != null && storage != null && mounted) {
      try {
        final flags = (await storage).flags;
        if (mounted) {
          final ayaraGit = await yarimOyunIzniAkisi(context,
              messaging: messaging, flags: flags);
          // "Bildirimler kapalı" → ayarlar açılır, hatırlatma DÖNÜŞTE
          // denenir (`YarimOyunHatirlatici.uygulamaAcildi`).
          if (ayaraGit) {
            await hatirlatici.ayarlaraGonder(s);
            return;
          }
        }
      } catch (_) {
        // Depo açılamadıysa kart çıkmaz — akış durmaz.
      }
    }
    await hatirlatici.oyundanAyrildi(s);
  }

  /// OYUNU BAŞLAT — doğrudan başlatır. Misafire giriş uyarısı penceresi
  /// YOK (ROADMAP #41 karar 4; web 27 Eylül'de, port 1 Ekim 2026'da —
  /// kullanıcı: *"Biz insanların bir an evvel oyun başlatmasını istiyoruz"*).
  /// Üyeliğin faydaları zaten zorluk açıklamasında ve oyun sonunda anlatılıyor.
  Future<void> _handleStart(SetWordSource words) => _startNewGame(words);

  /// `game_starts` sayaç satırı. `StartAction` dispatch eden İKİ ekran var
  /// (burası ve oyun sonu "Tekrar Oyna" → `game_screen.dart`); ikisi de
  /// `GamesRepo.logStart`e gider — biri atlanırsa huninin "Başlayan" adımı
  /// sessizce eksik sayar.
  /// `logStart`in kendi try/catch'i gateway hatasını yutuyor; buradaki
  /// ikinci sarmalayıcı `services.games` FUTURE'ININ reddedilme ihtimali
  /// için — `unawaited` hatayı yutmaz, yakalanmamış bir async hata doğardı.
  Future<void> _logGameStart(int playerCount) async {
    try {
      final games = _games ?? await widget.services.games;
      await games?.logStart(playerCount: playerCount);
    } catch (_) {
      // Telemetri hiçbir koşulda oyun başlatmayı etkilemez.
    }
  }

  /// Tanıtım bu açılışta gösterilsin mi — web `Setup.tsx`in
  /// `shouldShowTutorial({...})` çağrısının eşi (Onboarding Faz 4). Dört
  /// sinyal: cihaz bayrağı (tanıtım) · cihaz bayrağı (eski pencere, salt
  /// okunur) · devam eden oyun (girişlide bulut listesi, misafirde yerel
  /// kayıt — web ile aynı ayrım) · hesap yaşı (Supabase oturumunun
  /// `createdAt`i; web profil satırının `created_at`ini okuyor, ikisi de
  /// hesabın açılış anı). Depo YOKSA gösterilmez — web'de localStorage
  /// kapalıyken `hasSeenTutorial` `true` döner, aynı "varsayılan gösterme"
  /// tarafı.
  Future<bool> _tanitimGosterilsinMi() async {
    final storage = widget.services.storage;
    if (storage == null) return false;
    final FlagsStore flags;
    try {
      flags = (await storage).flags;
    } catch (_) {
      return false;
    }
    return _ilkOyunMu(flags);
  }

  /// Tanıtım kapısının SENKRON hâli — hem tanıtım hem zorluk varsayılanı
  /// (`_level`) aynı "ilk oyun" tanımını kullansın diye tek yerde. Depo
  /// henüz açılmadıysa `false` (varsayılan GÖSTERME/Normal tarafı).
  bool _ilkOyunMu([FlagsStore? flags]) {
    final f = flags ?? _flags;
    if (f == null) return false;
    final user = widget.services.auth.user;
    return shouldShowTutorial(TutorialGateInput(
      seenTutorial: f.seenTutorial,
      seenLegacyQuickStart: f.seenQuickstart,
      hasPlayed:
          user != null ? (_cloudSaves?.length ?? 0) > 0 : _savedState != null,
      accountCreatedAt: user?.createdAt,
    ));
  }

  /// Tanıtımı kendi rotasında açar; bitirmek ve atlamak AYNI şeyi yapar
  /// (rota kapanır, çağıran gerçek oyunu başlatır). "Gösterildi" işareti
  /// tanıtım AÇILIRKEN konur, bitince değil — kullanıcı isteği "bir kere"
  /// ve yarıda kapatılan tanıtım sonsuz döngüye dönüşmemeli.
  Future<void> _runTutorial(String me, SetWordSource words,
      {String source = 'auto',
      ({AiLevel aiLevel, int playerCount})? next}) async {
    final storage = widget.services.storage;
    if (storage != null) {
      try {
        await (await storage).flags.markTutorialSeen();
      } catch (_) {
        // Bayrak yazılamadıysa tanıtım yine açılır; bir sonraki açılışta
        // kapı yeniden karar verir.
      }
    }
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'tutorial'),
      builder: (ctx) => TutorialGame(
        playerName: me,
        words: words,
        auth: widget.services.auth,
        source: source,
        games: widget.services.games,
        next: next,
        onFinish: () => Navigator.of(ctx).pop(),
        onSkip: () => Navigator.of(ctx).pop(),
      ),
    ));
  }

  /// Hamle Avı'nı kendi rotasında açar (web `App.tsx` `hamleAviOpen`).
  /// Tanıtımla aynı yalıtım: kayıt/k-lig/istatistik ÇALIŞMAZ. Depo
  /// açılamazsa (testler, Supabase'siz özel durumlar) ekran açılmaz.
  /// "Arkadaşınla Canlı" kartı (web `onOpenLive`). Misafir (auth
  /// yapılandırılmış) için ekran DEĞİŞMEZ: ana sayfanın üstünde giriş
  /// penceresi açılır; "Şimdi değil" ana sayfada bırakır, giriş tamamlanırsa
  /// Arkadaş ekranına geçilir (misafirken Canlı'yı seçip giriş yapan kişi onu
  /// görmek ister). Girişli kullanıcı doğrudan ekrana geçer.
  Future<void> _openLiveCard() async {
    final auth = widget.services.auth;
    if (auth.user != null || !auth.configured) {
      setState(() {
        _mainView = _MainView.live;
        _localSubTab = _LocalSubTab.active;
      });
      return;
    }
    await showGuestLiveSheet(context,
        auth: auth, feedback: widget.services.feedback, onSwitchToAi: () {});
    if (!mounted || auth.user == null) return;
    setState(() {
      _mainView = _MainView.live;
      _localSubTab = _LocalSubTab.active;
    });
  }

  /// Kelime Avı'nı kendi rotasında açar (web `App.tsx` `kelimeAviOpen`). Hamle
  /// Avı ile aynı yalıtım: kayıt/k-lig/istatistik ÇALIŞMAZ; rekor yalnızca
  /// cihazda. Depo açılamazsa ekran açılmaz.
  Future<void> _openKelimeAvi() async {
    final storage = widget.services.storage;
    if (storage == null) return;
    final AppStorage st;
    try {
      st = await storage;
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final sb = widget.services.supabase;
    await Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'kelime-avi'),
      builder: (ctx) => KelimeAviScreen(
        words: widget.services.dictionary,
        store: KelimeAviStore(st.flags.prefs),
        gateway: sb == null ? null : SupabaseKelimeAviGateway(sb),
        anonId: () => st.flags.anonId(),
        meanings: widget.services.meanings,
        auth: widget.services.auth,
        stats: widget.services.stats,
        games: widget.services.games,
        feedback: widget.services.feedback,
        friends: widget.services.friends,
        chat: widget.services.chat,
        onExit: () => Navigator.of(ctx).pop(),
      ),
    ));
  }

  /// Harf Ağı'nı kendi rotasında açar (web `App.tsx` `harfAgiOpen`, ROADMAP
  /// #57). Kelime Avı ile aynı yalıtım: kayıt/k-lig/istatistik/huni
  /// ÇALIŞMAZ; rekor yalnızca cihazda. Depo açılamazsa ekran açılmaz.
  Future<void> _openHarfAgi() async {
    final storage = widget.services.storage;
    if (storage == null) return;
    final AppStorage st;
    try {
      st = await storage;
    } catch (_) {
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'harf-agi'),
      builder: (ctx) => HarfAgiScreen(
        words: widget.services.dictionary,
        store: HarfAgiStore(st.flags.prefs),
        gateway: widget.services.supabase == null
            ? null
            : SupabaseHarfAgiGateway(widget.services.supabase!),
        anonId: () => st.flags.anonId(),
        meanings: widget.services.meanings,
        auth: widget.services.auth,
        stats: widget.services.stats,
        games: widget.services.games,
        feedback: widget.services.feedback,
        friends: widget.services.friends,
        chat: widget.services.chat,
        onExit: () => Navigator.of(ctx).pop(),
      ),
    ));
  }

  Future<void> _openHamleAvi() async {
    final storage = widget.services.storage;
    if (storage == null) return;
    final AppStorage st;
    try {
      st = await storage;
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final sb = widget.services.supabase;
    await Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'hamle-avi'),
      builder: (ctx) => HamleAviScreen(
        playerName: widget.services.auth.accountName ?? guestPlayerName,
        words: widget.services.dictionary,
        store: HamleAviStore(st.flags.prefs),
        gateway: sb == null ? null : SupabaseHamleAviGateway(sb),
        anonId: () => st.flags.anonId(),
        meanings: widget.services.meanings,
        auth: widget.services.auth,
        stats: widget.services.stats,
        games: widget.services.games,
        feedback: widget.services.feedback,
        friends: widget.services.friends,
        chat: widget.services.chat,
        onExit: () => Navigator.of(ctx).pop(),
      ),
    ));
  }

  /// "Nasıl oynanır?" penceresindeki "Tanıtım turunu oyna" (Onboarding
  /// Faz 3). Kadro YOK: rota kapanınca hiçbir oyun başlamaz, bu ekrana
  /// dönülür. "Görüldü" işareti burada da konur (`_runTutorial`) — yardımı
  /// OKUMAK tanıtımı tüketmez, ama OYNAMAK tüketir (web ile aynı karar).
  Future<void> _replayTutorial() async {
    final SetWordSource words;
    try {
      words = await widget.services.dictionary;
    } catch (_) {
      // Sözlük yüklenemediyse sessizce vazgeç — kullanıcı "Nasıl oynanır?"
      // penceresini zaten kapatmış olur, kuralları okumaya devam edebilir.
      return;
    }
    if (!mounted) return;
    await _runTutorial(
      widget.services.auth.accountName ?? guestPlayerName,
      words,
      source: 'replay',
    );
  }

  Future<void> _startNewGame(SetWordSource words) async {
    // Web doStart paritesi: 1. oyuncu her zaman gerçek kişi — oturum
    // açıksa hesap sahibi (accountName), değilse misafir; diğerleri
    // "Yapay Zeka N" adıyla YZ.
    final me = widget.services.auth.accountName ?? guestPlayerName;
    // Zorluk BASILDIĞI ANDA sabitlenir (web `onStart(list, isFirstGame,
    // level)` ile aynı): tanıtım açılırken "gördü" bayrağını yazdığından,
    // sonradan okunan `_level` ilk oyunu Kolay yerine Normal'e düşürürdü.
    final level = _level;
    // İlk oyun: ÖNCE tanıtım (web `App.onStart`: `startLocalGame` tanıtım
    // kapanmadan ÇAĞRILMAZ). Tanıtım bir oyun değildir — controller,
    // kayıt oturumu ve `game_starts` sayacı ancak buradan sonra kurulur.
    if (await _tanitimGosterilsinMi()) {
      await _runTutorial(me, words,
          next: (aiLevel: level, playerCount: _count));
      if (!mounted) return;
    }
    final controller = GameController(words: words);
    controller.dispatch(StartAction(
      [
        PlayerSetup(name: me, isAI: false),
        for (var i = 1; i < _count; i++)
          PlayerSetup(name: 'Yapay Zeka ${i + 1}', isAI: true),
      ],
      // Zorluk (ROADMAP #23 Faz 4): Normal payload'a GİRMEZ — web
      // `App.startLocalGame` ile aynı sözleşme ("alan yok = Normal": eski
      // kayıtlar, golden'lar, bulut kaydı, `games.ai_level` null). `normal`
      // yazmak aynı şeyi ikinci bir biçimde söylemek olurdu. Yalnızca
      // Kolay/Zor state'e yazılır; oyun boyunca değişmez.
      aiLevel: level == AiLevel.normal ? null : level,
    ));
    // Bu cihazda gerçek bir oyun oynandı → tanıtım bir daha "ilk oyun"
    // sayılmaz (2 Ekim 2026, web `App.startLocalGame` ikizi). Kapı misafirde
    // yalnızca cihaz bayrağına ve YARIM kayda bakıyor; üye olarak oynayıp
    // (hesap eski → tanıtım yok, bayrak da konmuyordu) çıkış yapan biri
    // misafir olarak tanıtımı görüyordu. Kayıt: `docs/decisions/onboarding.md`.
    unawaited(_tanitimiGorulduSay());
    // Anonim başlangıç sayacı (web `logGameStart` paritesi, ROADMAP #9).
    // Fire-and-forget ve AWAIT EDİLMEZ: telemetri oyunun açılmasını
    // geciktiremez, hatası da `logStart`ın içinde yutuluyor.
    unawaited(_logGameStart(_count));
    await _openGame(controller, words);
  }

  Future<void> _tanitimiGorulduSay() async {
    try {
      final storage = widget.services.storage;
      if (storage != null) await (await storage).flags.markTutorialSeen();
    } catch (_) {
      // Depo açılamadıysa kapı zaten "gösterme" tarafında.
    }
  }

  Future<void> _resumeSavedGame(SetWordSource words) async {
    final repo = _repo;
    if (repo == null) return;
    final state = await repo.loadSave();
    if (state == null) {
      // Tam bu anda süresi dolmuş/karantinaya düşmüş — görünümü tazele.
      // `_sweepLocalAbandoned()` çağrılmak ZORUNDA, çıplak
      // `drainAbandonedGames()` DEĞİL: drain `takeAll` ile olayları ATOMİK
      // olarak SİLİP döndürüyor, yani dönüşü atmak terk edilen oyunun tam
      // GameState'ini ve ondan üretilecek -2'li `games` kaydını kalıcı
      // olarak çöpe atardı (13 Ağustos 2026 denetimi, Parça 89).
      await _sweepLocalAbandoned();
      await _refreshSaveStatus();
      return;
    }
    final controller = GameController(words: words);
    controller.restore(state);
    await _openGame(controller, words);
  }

  Future<void> _resumeCloudSave(CloudSave save, SetWordSource words) async {
    // Web handleResumeCloudSave: satır id'si session'a DIŞARIDAN verilir ki
    // autosave yeni satır açmak yerine aynı satırı güncellesin. State olduğu
    // gibi uygulanır — web RESUME_SAVED de multiSession İŞARETLEMEZ (yalnızca
    // misafirin localStorage yükleyicisi işaretliyor; bilinçli aynı davranış).
    //
    // TEK sapma (16 Ağustos 2026): açmadan hemen önce, bu satır için aynada
    // DAHA YENİ bir state bekliyor mu diye sorulur. `_cloudSaves` bir anlık
    // görüntü; oyundan çıkışta tazelenmesi `_syncCloud`un ağ adımlarını
    // bekliyor ve uçak modunda o adımlar saniyelerce zaman aşımına oynuyor.
    // O pencerede aynı satıra tekrar dokunmak oyunu BAYAT state'le açıyor,
    // `CloudGameSession` da kurulur kurulmaz o bayat state'i aynaya geri
    // yazıp offline hamleleri KALICI olarak siliyordu (bkz.
    // `CloudSaveRepo.newerPendingState`). Liste tazeyse bu çağrı null döner
    // ve hiçbir şey değişmez.
    final user = widget.services.auth.user;
    final cloud = widget.services.cloudSaves;
    var state = save.state;
    if (user != null && cloud != null) {
      try {
        final fresher =
            await cloud.newerPendingState(save.id, user.id, save.updatedAtMs);
        if (fresher != null) state = fresher;
      } catch (e) {
        // Depo okunamadıysa elimizdekiyle devam — oyunu açmayı engelleme.
        debugPrint('[Kelimeki] taze ayna okunamadı, listedeki state ile: $e');
      }
    }
    if (!mounted) return;
    final controller = GameController(words: words);
    controller.restore(state);
    await _openGame(controller, words, resumeCloudId: save.id);
  }

  @override
  Widget build(BuildContext context) {
    final auth = widget.services.auth;
    // k-lig kutlama banner'ı — Setup'ta bastırma YOK (girişte / geçmişe
    // dönük backfill'de bekleyen ödüller burada çıkar). Oyun ekranları bu
    // ekranın ÜZERİNE push edildiğinden ve host'lar yığının en üstekini
    // etkin saydığından, oyun sırasında buradaki host kendiliğinden susar
    // (bkz. league_rewards_host.dart'ın mimari notu).
    return LeagueRewardsHost(
      rewards: widget.services.leagueRewards,
      auth: auth,
      stats: widget.services.stats,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          // Oturum/profil değişince (giriş, çıkış, profil gelmesi) tüm ekran
          // tazelenir — web'de useAuth context'inin yeniden render etmesiyle
          // aynı; auth yapılandırılmamışsa hiç notify etmez, maliyeti yok.
          child: ListenableBuilder(
            listenable: auth,
            builder: (context, _) => SingleChildScrollView(
              // YATAY dolgu BURADA DEĞİL, 460'lık kutunun İÇİNDE (aşağı bkz.).
              //
              // Dikey ASİMETRİK, çünkü web'de bu ekran İKİ ayrı kutu
              // (`App.tsx`): üstte `px-3.5 pt-3` ile GİRİŞ/avatar satırı
              // (12), altında `px-4 py-6` ile Setup içeriği (24). Portta
              // tek sütun olduğundan ÜST 12 (GİRİŞ satırının payı), ALT 24.
              // 13 Ağustos 2026: burada `vertical: 24` yazıyordu, yani GİRİŞ
              // web'dekinden 12px aşağıda duruyordu (kullanıcı yan yana
              // karşılaştırmayla bildirdi).
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              child: Center(
                child: ConstrainedBox(
                  // Web: `w-full max-w-[460px] px-4 py-6` (Setup.tsx ~536) —
                  // GameHeader/Board'un 680px'iyle KARIŞTIRILMAMALI, Setup
                  // kendi (daha dar) sabitini kullanıyor.
                  //
                  // ⚠ 460 PADDING'İ İÇERİR. Tailwind'in `box-sizing:
                  // border-box`'ı altında `max-w-[460px] px-4` demek "dış kutu
                  // en fazla 460, İÇERİK 460−32 = 428" demek. Port bunu iki
                  // turda da yanlış anladı: önce sabit 480'di (Parça 29'da
                  // 460'a çekildi), ama yatay dolgu kutunun DIŞINDA kaldığı
                  // için içerik hâlâ 460'tı — yani web'den 32px (%7.5) geniş.
                  // Kullanıcı aynı şikâyeti 13 Ağustos 2026'da tekrarladı
                  // ("hala düzelmedi"); ekran görüntüsünden ölçülen oran
                  // (780/725 = 1.076) bu 32px'le birebir örtüştü.
                  //
                  // Dar ekranda davranış değişmiyor: kutu ekran kadar (≤460),
                  // dolgu içeride → içerik = min(ekran, 460) − 32; web de aynı.
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16), // px-4
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 5 Kasım 2026 (kullanıcı isteği): logo SOL ÜSTE, GİRİŞ /
                        // avatar ile AYNI satırda — web `App.tsx` kurulum dalının
                        // üst satırı (`justify-between`). Boy oyun başlığındaki
                        // logonun 1,2 katı: `SETUP_LOGO_HEIGHT` ↔
                        // `fluidSize(w, 33.6, -6.4, 10.67, 43.2)` (kutu zaten
                        // Giriş düğmesiyle aynıydı ama yazı gövdesi kutuyu
                        // doldurmadığından küçük görünüyordu). `auth.configured`
                        // false iken (web'de de GİRİŞ yok) logo yine solda.
                        // "Nasıl oynanır?" bağlantısı kalktı → footer'daki
                        // "Yardım" (herkes için; eskiden yalnız misafire).
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // 12 Aralık 2026 (web `SetupLogo`): alt ekranlarda logo
                            // bir düğme olur ve altında "← Geri" yazar.
                            SetupLogo(
                                height: fluidSize(
                                    MediaQuery.sizeOf(context).width,
                                    33.6,
                                    -6.4,
                                    10.67,
                                    43.2),
                                onBack: _mainView == _MainView.home
                                    ? null
                                    : () {
                                        // Canlı kurulum formu açıksa önce o kapanır.
                                        if (_liveFormBack.tryClose?.call() ??
                                            false) {
                                          return;
                                        }
                                        // YZ kurulum formunda "← Geri" = Vazgeç.
                                        if (_formDurumu()
                                            case (form: true, cancel: true)) {
                                          setState(
                                              () => _creatingLocal = false);
                                          return;
                                        }
                                        setState(
                                            () => _mainView = _MainView.home);
                                      }),
                            if (auth.configured)
                              // Alt ekranda logo birimi "← Geri" bandı kadar
                              // uzuyor (`kSetupBackExtra`); hesap düğmesi
                              // aynı miktar alttan kısılır ki logoyla AYNI
                              // hizada kalsın.
                              Padding(
                                padding: EdgeInsets.only(
                                    bottom: _mainView == _MainView.home
                                        ? 0
                                        : kSetupBackExtra),
                                child: AccountButton(
                                    feedback: widget.services.feedback,
                                    friends: widget.services.friends,
                                    chat: widget.services.chat,
                                    auth: auth,
                                    stats: widget.services.stats,
                                    games: widget.services.games),
                              ),
                          ],
                        ),
                        // Web: Setup kabının `py-6`sı (24) — logo satırı ile ilk
                        // öğe arası (artık görünmez `<h1>` akışa girmiyor).
                        // Alt ekranda satır "← Geri" bandı kadar uzadığından
                        // (`kSetupBackExtra`) aynı miktar buradan düşer.
                        SizedBox(
                            height: _mainView == _MainView.home
                                ? 24
                                : 24 - kSetupBackExtra),
                        if (_mainView == _MainView.home) ...[
                          // ANA SAYFA (web `Setup.tsx`, 12 Aralık 2026): yalnızca
                          // dört kart. Asıl oyunlar üstte, mini oyunlar "Ya da bir
                          // mini oyun dene" ayırıcısının altında. Rozet zinciri
                          // aynen: Yapay Zeka = devam eden oyun sayısı; Arkadaş =
                          // sırası sende + davet + bitişini görmediğin oyun.
                          ...setupModeCards(
                            onOpenLocal: () =>
                                setState(() => _mainView = _MainView.local),
                            onOpenLive: _openLiveCard,
                            localBadge: _localSaveCount,
                            liveBadge:
                                _liveActionCount + _finishedUnseen.length,
                            hamleAvi: _AviGirisi.hamleAvi(_openHamleAvi),
                          ),
                          const SizedBox(height: 20),
                          _MiniOyunlar(
                              onOpenKelimeAvi: _openKelimeAvi,
                              onOpenHarfAgi: _openHarfAgi),
                        ] else ...[
                          SetupSubScreenTitle(
                              label: _mainView == _MainView.live
                                  ? kModeCardLiveTitle
                                  : kModeCardLocalTitle),
                          const SizedBox(height: 20),
                          if (_mainView == _MainView.live)
                            // Dönüşte rozet tazelemesi ARTIK BURADAN GEÇMİYOR:
                            // `didPopNext` (kRouteObserver) hangi kapıdan
                            // dönülürse dönülsün yakalıyor — gerekçe
                            // `ui/route_observer.dart`.
                            LiveGamesTab(
                              services: widget.services,
                              formBack: _liveFormBack,
                              newlyFinishedIds: _finishedUnseen,
                              onFinishesSeen: () {
                                if (mounted) {
                                  setState(() => _finishedUnseen = const []);
                                }
                              },
                              // Liste taze veriyle yüklendi → rozetin "bekleyen
                              // iş" yarısı ONUNLA hizalanır (gerekçe:
                              // `LiveGamesTab.onActionCount`).
                              onActionCount: (n) {
                                if (mounted && _liveActionCount != n) {
                                  setState(() => _liveActionCount = n);
                                }
                              },
                              // Girişsiz pencerenin "Şimdi değil"i / kapatılması
                              // (`?rastgele=1`/bildirim kapısıyla misafir bu
                              // ekrana düştüyse) → ANA SAYFA (web `onSwitchToAi`).
                              onSwitchToAi: () {
                                if (mounted) {
                                  setState(() {
                                    _mainView = _MainView.home;
                                    _localSubTab = _LocalSubTab.active;
                                  });
                                }
                              },
                            )
                          else
                            FutureBuilder<SetWordSource>(
                              future: widget.services.dictionary,
                              builder: (context, snap) {
                                if (snap.hasError) {
                                  return Text(
                                      'Sözlük yüklenemedi: ${snap.error}',
                                      style: const TextStyle(color: kRed));
                                }
                                final words = snap.data;
                                final durum = _formDurumu();
                                // Girişli kullanıcı: liste varsayılan görünüm, form
                                // yalnızca "+ Yeni" ile açılır (web creatingLocal).
                                if (auth.user != null &&
                                    widget.services.cloudSaves != null) {
                                  return durum.form
                                      ? _buildNewGameForm(words)
                                      : _buildCloudListView(words);
                                }
                                if (!_saveChecked) {
                                  return const _SectionLabel(
                                      'KAYITLAR KONTROL EDİLİYOR…');
                                }
                                return durum.form
                                    ? _buildNewGameForm(words)
                                    : _buildSavedGameView(words);
                              },
                            ),
                        ],
                        // 32 = 20 (akış) + 12 (footer `mt-3`; web 12 Aralık 2026,
                        // kullanıcı: önce "bir satır" → `mt-5`, sonra "yarım satır
                        // kısalt" → `mt-3`). "Paylaş · Yardım" satırının web'deki
                        // `-mt-4`ü (#1046) 15 Aralık 2026'ya kadar taşınmamıştı ve
                        // gerekçesi YANLIŞTI ("web `gap-3` = 12 → -4"): `gap-3`
                        // hukuki bloğu ©'den ayırıyor; iki satırın İÇİNDEKİ sütunda
                        // aralık YOK. Ölçü: web satır merkezleri 32 px, port 48 idi
                        // (kullanıcı cihazda yakaladı). Şimdi `_PullUp(16)`.
                        const SizedBox(height: 32),
                        // Web Setup'ın en altındaki hukuki link satırı
                        // (`text-[10px] font-mono text-muted gap-2`). Port bunu
                        // hiç taşımamıştı — modaller vardı ama Setup'tan
                        // ulaşılamıyordu, yalnızca kayıt formundan.
                        //
                        // 17 Ağustos 2026 — üçüncü bir madde eklendi: GİRİŞLİ
                        // kullanıcı için "Paylaş" (bkz. aşağı). Web'in flex-wrap
                        // güvenlik ağının Flutter karşılığı: `Row` yerine `Wrap`
                        // kullanılıyor ki üç madde de sığmayan dar bir ekranda
                        // satır TAŞMASI (Flutter'da bu debug'da sarı/siyah
                        // çubuk, release'de kırpma demek — web'in sessizce
                        // kaydırdığı bir taşmadan çok daha görünür bir hata)
                        // yerine ikinci satıra sarsın.
                        // İKİ SATIR (9 Kasım 2026, 1.1.6 turu, kullanıcı: "Footer'daki
                        // Yardım çok aşağıda gözüküyor"): dört madde tek `Wrap`teyken
                        // büyük yazıda "Yardım" kendi başına alt satıra düşüyor ve ilk
                        // satırın sonunda başıboş bir `·` kalıyordu. Artık BİLİNÇLİ iki
                        // satır: hukuki iki bağlantı + Paylaş · Yardım (web `Setup.tsx`
                        // aynı). Her satırda `Wrap` emniyet ağı olarak duruyor.
                        Column(children: [
                          Wrap(
                            alignment: WrapAlignment.center,
                            // Linkler artık 48px'lik dokunma hedefi
                            // (`TapTarget`); aradaki `·` `start` hizasında
                            // kalsaydı satırın ÜST kenarına yapışırdı.
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              _LegalLink('Kullanım Koşulları',
                                  onTap: () => showTermsModal(context,
                                      onFeedback: _openFeedback)),
                              const Text('·',
                                  style: TextStyle(
                                      fontFamily: 'SpaceMono',
                                      fontSize: 10,
                                      color: _muted)),
                              _LegalLink('Gizlilik Politikası',
                                  onTap: () => showPrivacyModal(context,
                                      onFeedback: _openFeedback)),
                            ],
                          ),
                          // Web `-mt-4`: ikinci satır 16 px yukarı biner (üstteki satırın
                          // dokunma alanıyla ÇAKIŞIR; metinler birbirini kapsamaz).
                          _PullUp(
                            pull: 16,
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                // 19 Ağustos 2026: "Paylaş" artık GİRİŞTEN
                                // BAĞIMSIZ — web `Setup.tsx` de onu `user &&`
                                // gibi bir koşula BAĞLAMIYOR (`handleShare`
                                // oturumdan bağımsız çalışıyor), yani misafir de
                                // girişli de aynı üç maddeli satırı görüyor.
                                // Ad BİLEREK "Arkadaşını Davet Et" DEĞİL — o,
                                // FriendsModal'daki AYRI bir özelliğin (kalıcı
                                // davet token'ı) adı; burada web'in mevcut
                                // `handleShare`'i (aynen çağrılıyor, yeni bir
                                // paylaşım fonksiyonu YAZILMADI) `?ref=arkadas`
                                // UTM'li genel bir tahta/site linki paylaşıyor —
                                // admin panelindeki "Kaynak Hunisi" bu parametreye
                                // bağlı, korunması şart. Ayraç stili yukarıdaki
                                // ilk ayraçla birebir aynı — yeni bir stil yazma.
                                // ⚠ Bu satır 24 Ağustos 2026'da bir kez ATLANDI:
                                // taramam "GestureDetector'ın DOĞRUDAN çocuğu
                                // Text mi" diye baktığından, çocuğu bir `Row`
                                // (ikon + metin) olan bu link gözden kaçtı ve
                                // kullanıcı Android'de tekrar bildirdi ("hâlâ
                                // yukarısına dokunmak gerekiyor"). Ders: hedef
                                // taraması çocuğun TÜRÜNE değil, kutuya bir
                                // ölçü veren bir şey olup olmadığına bakmalı.
                                TapTarget(
                                  key: _shareLinkKey,
                                  onTap: _handleShare,
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.share,
                                          size: 12, color: _muted),
                                      SizedBox(width: 4),
                                      Text(
                                        'Paylaş',
                                        style: TextStyle(
                                          fontFamily: 'SpaceMono',
                                          fontSize: 10,
                                          color: _muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Text('·',
                                    style: TextStyle(
                                        fontFamily: 'SpaceMono',
                                        fontSize: 10,
                                        color: _muted)),
                                // "Yardım" (5 Kasım 2026): eski "Nasıl oynanır?"
                                // bağlantısının yeni yeri — web `Setup.tsx` footer'ıyla
                                // AYNI sıra (… · Paylaş · Yardım: EN SONDA).
                                _LegalLink('Yardım',
                                    onTap: () => showHelpModal(
                                          context,
                                          onReplayTutorial: () {
                                            Navigator.of(context).pop();
                                            unawaited(_replayTutorial());
                                          },
                                        )),
                              ],
                            ),
                          ),
                        ]),
                        // Web'in "Son çağrı" footer'ıyla aynı telif satırı
                        // (`font-mono text-[10px] text-muted`). Hukuki
                        // satırla arası web'de `gap-3` = 12px (ÖLÇÜLDÜ) —
                        // aşağıdaki teşhis satırı web'de hiç yok, onun
                        // boşluğu eskisi gibi 12px kalıyor.
                        const SizedBox(height: 12),
                        // `textAlign` ŞART: kapsayıcı Column
                        // `CrossAxisAlignment.stretch` olduğundan bu Text tam
                        // genişliği kaplıyor ve varsayılan hizası `start`,
                        // yani SOLA yapışıyor (19 Ağustos 2026, kullanıcı
                        // cihazda bildirdi — web'de satır ortalı). Üstündeki
                        // hukuki satır `WrapAlignment.center` ile, altındaki
                        // teşhis satırı da `TextAlign.center` ile zaten
                        // ortalıydı; atlanan tek satır buydu.
                        const Text(
                          '© Kelimeki',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'SpaceMono',
                            fontSize: 10,
                            color: _muted,
                          ),
                        ),
                        if (widget.showDiagnostics) ...[
                          const SizedBox(height: 12),
                          // Teşhis alt satırı (iskelet HomeScreen'in durum
                          // panelinden kalan tek iz — cihazda ilk açılış doğrulaması
                          // için faydalı, göze batmayan tek satır).
                          Text(
                            [
                              // Derleme kimliği SÜRÜMDEN ÖNCE geliyor:
                              // ekran görüntüsünde ilk okunan şey "hangi
                              // kod çalışıyor" olmalı (bkz. env.dart,
                              // `buildSha`'nın varlık gerekçesi).
                              'Derleme $buildLabel',
                              'Sürüm $appVersion',
                              widget.services.supabase != null
                                  ? 'sunucu bağlı'
                                  : 'offline mod',
                              _diagStorage,
                              // -1 = sayaç OKUNAMADI (depo erişilemedi).
                              // "bekleyen 0" ile karıştırılmamalı: ilk
                              // sürümde ikisi de 0 görünüyordu ve cihazda
                              // "ayna gerçekten boş mu?" sorusu
                              // yanıtlanamıyordu (16 Ağustos 2026).
                              if (_diagPendingMirrors < 0) 'bekleyen ?',
                              if (_diagPendingMirrors > 0)
                                'bekleyen $_diagPendingMirrors',
                              if (_diagHatirlatma != null) _diagHatirlatma!,
                            ].join(' · '),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'SpaceMono',
                              fontSize: 9,
                              color: Color(0xFF8A93A2),
                            ),
                          ),
                        ],
                      ],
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

  /// Misafirin tekil kaydı — web'in anti-kaçış kuralı: bu görünümde yeni
  /// oyun formu HİÇ yok, kayıt bitene/silinene kadar tek yol devam etmek.
  Widget _buildSavedGameView(SetWordSource? words) {
    final state = _savedState!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('DEVAM EDEN OYUN'),
        const SizedBox(height: 8),
        _SavedGameRow(
          state: state,
          savedAtMs: _savedAtMs ?? 0,
          isGuest: true,
          onTap: words == null ? null : () => _resumeSavedGame(words),
        ),
        const SizedBox(height: 8),
        const Text(
          'Bu oyun 7 gün boyunca cihazınızın hafızasında saklanır ve bir '
          'sonraki gelişinizde devam edilebilir. Üye değilseniz bu oyunu '
          'bitirmeden yeni oyun açamazsınız.',
          style: TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 11,
            height: 1.5,
            color: _muted,
          ),
        ),
        // Web'de bu paragrafla kutu arasında iç kapsayıcının (`gap-2`, 8px)
        // verdiği taban boşluk var, `topMargin`in eklediği `mt-2` (8px) bunun
        // ÜSTÜNE biniyor (toplam 16px) — Flutter'da bu taban boşluk hiç
        // taşınmamıştı, yalnızca `topMargin`in kendi 8px'i uygulanıyordu.
        const SizedBox(height: 8),
        // Widget kendi içinde `auth.user == null` kontrolü yapıyor — bu
        // görünüme yalnızca misafirken düşüldüğünden burada koşul gerekmez,
        // ama üstteki tek çağıranla (auth) tutarlı kalsın diye geçiliyor.
        MembershipPerksBox(
            auth: widget.services.auth,
            feedback: widget.services.feedback,
            topMargin: true),
      ],
    );
  }

  /// "Yapay Zeka ile" sekmesinin çevrimdışı hâli — Canlı sekmesinin düz
  /// "İnternet bağlantısı yok"undan (live_games_tab) BİLİNÇLİ olarak farklı:
  /// burada gerçekten oynanabilir bir şey var, o yüzden kullanıcı bir
  /// çıkmaza değil bir seçeneğe yönlendiriliyor (14 Ağustos 2026, kullanıcı
  /// isteği). Link "+ YENİ YAPAY ZEKA OYUNU AÇ" ile AYNI şeyi yapar —
  /// ikisi de `_creatingLocal = true`; biri değişirse öteki de.
  void _onConnectivity() {
    if (!mounted) return;
    setState(() {});
    // Bağlantı DÖNÜNCE bulut senkronu yeniden koşar: çevrimdışıyken liste
    // yalnızca yerel aynadan kuruldu (`_syncCloud` → `offline`), bekleyen
    // ayna itilmedi, 7 günlük süpürme yapılmadı. Olay kaçarsa öne dönüş
    // (`_scheduleCloudSync` zaten orada) aynı işi yapar.
    if (widget.services.onlineStatus.online) _scheduleCloudSync();
  }

  Widget _offlineAiNotice() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cümlenin "İnternet bağlantısı yok" kısmı KIRMIZI, devamı normal
            // (9 Kasım 2026, kullanıcı; web ikizi `Setup.tsx`).
            Text.rich(
              TextSpan(children: [
                if (kOfflineAiSuggestion.startsWith(kOfflineNoConnection)) ...[
                  const TextSpan(
                      text: kOfflineNoConnection,
                      style: TextStyle(color: kRed)),
                  TextSpan(
                      text: kOfflineAiSuggestion
                          .substring(kOfflineNoConnection.length)),
                ] else
                  const TextSpan(text: kOfflineAiSuggestion),
              ]),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 11,
                  height: 1.6,
                  color: _muted),
            ),
            const SizedBox(height: 16),
            // Metin-içi link DEĞİL gerçek buton (kullanıcı isteği,
            // 14 Ağustos 2026) — dokunma hedefi tam boy ve "+ YENİ YAPAY
            // ZEKA OYUNU AÇ" ile aynı görsel ağırlıkta/varyantta.
            NeoButton(
              label: trUpper(kOfflineAiCta),
              variant: NeoButtonVariant.orange,
              onPressed: () => setState(() => _creatingLocal = true),
            ),
          ],
        ),
      );

  /// Girişli kullanıcının varsayılan görünümü — web Setup'ın `user &&
  /// !creatingLocal` dalı: üstte turuncu "+ Yeni Yapay Zeka Oyunu Aç",
  /// altında "Devam Edenler / Son Oynananlar" sekmeleri — `LiveGamesTab`
  /// (Arkadaşınla) ile BİREBİR AYNI çözüm (bkz. Setup.tsx, `_subTabBtn`
  /// deseni). 9 Ağustos 2026'da kullanıcı cihaz testinde eski (sekmesiz,
  /// listenin altına eklenmiş) sürümü bildirdi — Parça 28.
  Widget _buildCloudListView(SetWordSource? words) {
    // Silinmeye en yakın kayıt ÜSTTE (3 Eylül 2026, kullanıcı isteği).
    // Yerel kaydın 7 günü `updated_at`ten işliyor, yani EN ESKİ güncellenen
    // en yakın olandır — depo sorgusu `updated_at desc` döndüğü için burada
    // TERS çevriliyor. Kural web/port ortak: `util/game_list_order.dart`.
    final saves = _cloudSaves == null
        ? null
        : orderByExpiry(_cloudSaves!, (s) => s.updatedAtMs);
    final auth = widget.services.auth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Web: `text-sm` (14) + `py-2.5` (10) + satır 20 → kutu tam 40
        // (port 44'lük bir SizedBox'a sarıyordu); aradaki boşluklar
        // kapsayıcının `gap-5`inden (20), sekmelerin kendi arası `gap-2`
        // (8). `LiveGamesTab`'daki ikiziyle BİREBİR aynı (Parça 80).
        // ROADMAP #41 (web 27 Eylül 2026, #682): "+ Yeni Yapay Zeka Oyunu
        // Aç" → "Yeni Oyun Başlat"; web `PRIMARY_ACTION_BTN` (`min-h-[52px]
        // text-base tracking-[1px]`) — formdaki OYUNU BAŞLAT ile aynı kutu.
        SizedBox(
          height: 52,
          child: NeoButton(
            label: 'YENİ OYUN BAŞLAT',
            variant: NeoButtonVariant.orange,
            fontSize: 16,
            letterSpacing: 1,
            onPressed: () => setState(() => _creatingLocal = true),
          ),
        ),
        const SizedBox(height: 20),
        Row(children: [
          _localSubTabBtn(_LocalSubTab.active, 'Devam Edenler',
              badge: saves?.length ?? 0),
          const SizedBox(width: 8),
          _localSubTabBtn(_LocalSubTab.recent, 'Bitenler'),
        ]),
        const SizedBox(height: 20),
        switch (_localSubTab) {
          // Çevrimdışıyken GÖSTERİLECEK KAYIT VARSA liste aynen çizilir —
          // devam eden YZ oyunları çevrimdışı da oynanabiliyor (cloud save
          // aynası), o listeyi uyarıyla değiştirmek gerçek bir yeteneği
          // gizlerdi. Mesaj yalnızca elde bir şey yokken.
          // `saves == null` BİLEREK dışarıda: liste henüz bilinmiyorken
          // "hiç oyunun yok, yeni aç" demek erken bir yargı — çevrimdışıyken
          // ağ denemesi bitip AYNADAN gerçek liste geliyor ve kullanıcı önce
          // öneriyi, sonra listeyi görüyordu (14 Ağustos 2026, cihaz testi).
          _LocalSubTab.active
              when (_cloudSavesFailed ||
                      !widget.services.onlineStatus.online) &&
                  saves != null &&
                  saves.isEmpty =>
            _offlineAiNotice(),
          _LocalSubTab.active => saves == null
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('Yükleniyor…',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 11,
                          color: _muted)),
                )
              : saves.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('Devam eden bir Yapay Zeka oyunun yok.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: 'SpaceMono',
                              fontSize: 11,
                              color: _muted)),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _SectionLabel('DEVAM EDEN OYUNLAR'),
                        const SizedBox(height: 8),
                        for (final save in saves) ...[
                          _SavedGameRow(
                            state: save.state,
                            savedAtMs: save.updatedAtMs,
                            // Web: girişli kullanıcıda gerçekten başlamış
                            // oyun için süre dolunca -2'li teslim gerçek/
                            // anında sonuç → "teslim sayılacak".
                            willSurrender: save.state.turnCount >= 2,
                            accountAvatarUrl: auth.profile?.avatarUrl,
                            onTap: words == null
                                ? null
                                : () => _resumeCloudSave(save, words),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
          _LocalSubTab.recent => _games != null && auth.user != null
              ? RecentGamesSection(
                  games: _games!,
                  userId: auth.user!.id,
                  onlineOnly: false,
                  currentName: auth.accountName,
                  stats: widget.services.stats,
                  emptyMessage: 'Henüz bitmiş bir Yapay Zeka oyunun yok.',
                  // Yerel oyunda tek insan koltuk HER ZAMAN hesap sahibi —
                  // ada bakmadan kendi avatarı verilebiliyor (bkz.
                  // `util/recent_game_avatars.dart`).
                  ownAvatarUrl: auth.profile?.avatarUrl,
                  offlineNode: _offlineAiNotice(),
                  isOffline: !widget.services.onlineStatus.online,
                )
              : const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('Yükleniyor…',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 11,
                          color: _muted)),
                ),
        },
      ],
    );
  }

  /// `LiveGamesTab._subTabBtn` ile BİREBİR AYNI görsel — iki bağımsız
  /// kod tekrarı çifti (bkz. dosya başındaki "Etki Analizi" tablosu), biri
  /// değişirse öteki de güncellenmeli.
  Widget _localSubTabBtn(_LocalSubTab t, String label, {int badge = 0}) {
    final active = _localSubTab == t;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _localSubTab = t),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: ShapeDecorationWithCssShadows(
                color: active ? _accent : _panel,
                borderColor: active ? _accent : _border,
                radius: 6,
                // Web: seçili `btn-raised`, seçili değil `btn-raised-neutral`.
                shadows: active ? kRaisedAccentShadows : kRaisedShadows,
              ),
              alignment: Alignment.center,
              child: Text(
                trUpper(label),
                textAlign: TextAlign.center,
                style: TextStyle(
                  // Web `text-[11px] ... tracking-[0.5px] py-2.5` — ölçüldü:
                  // 11px punto, 16.5px satır (gövdeden miras 1.5), 38.5px
                  // kutu (bkz. Parça 37). `LiveGamesTab`'daki ikizi de aynı.
                  fontSize: 11,
                  height: 1.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color: active ? Colors.white : _text,
                ),
              ),
            ),
            if (badge > 0)
              Positioned(top: -4, right: -4, child: CountBadge(count: badge)),
          ],
        ),
      ),
    );
  }

  /// Zorluk seçici butonu — `_localSubTabBtn` ile AYNI kutu/gölge
  /// (rozetsiz); TEK FARK punto: burada 12 (web `text-[12px]`), sekmede 11. Web ikizi `Setup.tsx` ZORLUK
  /// radyogrubu (`LiveGamesTab` alt-sekme sınıfı).
  Widget _zorlukBtn(AiLevel lv) {
    final active = _level == lv;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _chosenLevel = lv),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: ShapeDecorationWithCssShadows(
            color: active ? _accent : _panel,
            borderColor: active ? _accent : _border,
            radius: 6,
            shadows: active ? kRaisedAccentShadows : kRaisedShadows,
          ),
          alignment: Alignment.center,
          child: Text(
            // Web `uppercase` — buton etiketi büyük, rozet küçük harf.
            trUpper(aiLevelLabel[lv]!),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: active ? Colors.white : _text,
            ),
          ),
        ),
      ),
    );
  }

  /// Yerel (YZ) sekmesinde ŞU AN yeni oyun formu mu görünüyor, ve o formda
  /// "VAZGEÇ" butonu var mı? Gövde hangi görünümün çizileceğini buradan
  /// okur, form da VAZGEÇ'i buradan alır — tek kaynak.
  ({bool form, bool cancel}) _formDurumu() {
    if (_mainView != _MainView.local) return (form: false, cancel: false);
    final auth = widget.services.auth;
    // Girişli kullanıcı: liste varsayılan, form yalnızca "+ Yeni" ile açılır
    // (web `creatingLocal`) — o yüzden VAZGEÇ yalnızca bu dalda var.
    if (auth.user != null && widget.services.cloudSaves != null) {
      return (form: _creatingLocal, cancel: true);
    }
    if (!_saveChecked) return (form: false, cancel: false);
    return (form: _savedState == null, cancel: false);
  }

  /// OYUNU BAŞLAT satırı — zorluğun HEMEN altında, AKIŞTA (ROADMAP #41
  /// karar 2; web `Setup.tsx` 27 Eylül 2026). Turuncu, 52 yüksek, 16 punto —
  /// web `btn-raised-orange min-h-[52px] text-base tracking-[1px]`.
  ///
  /// ⚠ 10 Eylül–1 Ekim 2026 arası bu düğme ekranın altına YAPIŞIK bir
  /// çubuktaydı: 375 pt'de "OYUNCULAR" koltuk listesi formu uzatıp düğmeyi
  /// ilk ekranın dışına itiyordu. Liste tek satırlık özete indi (karar 2),
  /// form kısaldı ve düğme web'le aynı yere, akışa döndü. Web'de yapışık
  /// şerit iOS Safari'nin yüzen çubuğunun arkasına düştüğü için zaten geri
  /// alınmıştı; iki taraf yine aynı düzende. İlk ekranda göründüğünü
  /// `setup_screen_test.dart` → *"375×812'de OYUNU BAŞLAT ilk ekranda"*
  /// kilitliyor (güvenli alan payıyla).
  Widget _baslatSatiri(SetWordSource? words, {required bool cancel}) {
    // Web: `disabled={!wordsReady || accountPending}` — girişli kullanıcıda
    // profil gelmeden basılırsa oyuncu adı kısa süreliğine "Misafir"
    // kaydedilebiliyordu.
    final hazir = words != null && !widget.services.auth.accountPending;
    return Row(
      children: [
        // Yalnızca girişli kullanıcının "Yeni Oyun Başlat" ile açtığı
        // formda — web'in creatingLocal "Vazgeç" butonu (Devam Eden Oyunlar
        // listesine döner); misafirde form tek yol.
        if (cancel) ...[
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 52,
              child: NeoButton(
                label: 'VAZGEÇ',
                variant: NeoButtonVariant.outline,
                fontSize: 14,
                letterSpacing: 1,
                onPressed: () => setState(() => _creatingLocal = false),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        // Web `flex-[1.5]` ↔ `flex-1` → 3:2 (Canlı formla aynı).
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 52,
            child: NeoButton(
              label: hazir ? 'OYUNU BAŞLAT' : 'HAZIRLANIYOR…',
              variant: NeoButtonVariant.orange,
              fontSize: 16,
              letterSpacing: 1,
              onPressed: hazir ? () => _handleStart(words) : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewGameForm(SetWordSource? words) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('OYUNCU SAYISI'),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final n in const [2, 4]) ...[
              if (n != 2) const SizedBox(width: 8),
              Expanded(
                child: _ChoiceButton(
                  label: '$n KİŞİ',
                  selected: _count == n,
                  onTap: () => setState(() => _count = n),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        // "OYUNCULAR" koltuk listesinin YERİNE tek satır (ROADMAP #41 karar
        // 2, web 27 Eylül 2026). Koltukların renkleri/adları oyun ekranında
        // zaten var; kurulumda soru yalnızca "kaç rakip". Metin web'le
        // BİREBİR (`setup_screen_test.dart` kilitliyor).
        Text(
          _count == 2
              ? '2 kişilik oyunda yapay zekaya karşı oynarsın.'
              : '4 kişilik oyunda 3 yapay zekaya karşı oynarsın.',
          style: const TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 11,
            height: 1.5,
            color: _muted,
          ),
        ),
        const SizedBox(height: 20),
        // ZORLUK (ROADMAP #23 Faz 4, web Faz 3'ün ikizi) — `OYUNCU SAYISI`
        // bloğunun altında, aynı sıra. Buton stili büyük `_ChoiceButton`
        // DEĞİL, Arkadaşınla sekmesinin alt-sekme pilleri (`_localSubTabBtn`
        // / `LiveGamesTab._subTabBtn`: 11px, dikey 10 dolgu) — kullanıcı
        // kararı (6 Eylül 2026 gece), web `Setup.tsx` aynı sınıf dizesine
        // geçti. Terminoloji TEK: "Zorluk: Kolay · Normal · Zor" (23.4).
        // Zor Faz 5'e kadar gösterilmez — her buton `Expanded`, üçüncüsü
        // gelince yerleşim kendiliğinden üçe bölünür (web `flex-1`).
        const _SectionLabel('ZORLUK'),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final lv in selectableAiLevels) ...[
              if (lv != selectableAiLevels.first) const SizedBox(width: 8),
              _zorlukBtn(lv),
            ],
          ],
        ),
        const SizedBox(height: 8),
        // Her seviyenin altında kullanıcıya hitap eden açıklama + o seviyenin
        // k-lig puanı (4 kişilikte ikincilik de). Metin `aiLevelDescription`
        // (core `leaguePoints`ten türetilir), web ikizi aynı şablon. Stil:
        // web `text-[11px] text-muted font-mono leading-relaxed` — misafir
        // formundaki "7 gün saklanır" paragrafıyla aynı.
        Text(
          aiLevelDescription(_level, _count,
              signedIn: widget.services.auth.user != null),
          style: const TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 11,
            height: 1.5,
            color: _muted,
          ),
        ),
        const SizedBox(height: 20),
        // OYUNU BAŞLAT zorluğun HEMEN altında, üyelik kutusu ONDAN SONRA
        // (ROADMAP #41 karar 2 — web `Setup.tsx` ile aynı sıra).
        _baslatSatiri(words, cancel: _formDurumu().cancel),
        const SizedBox(height: 20),
        // Web: `!user && <MembershipPerksBox .../>` — bu fonksiyon hem
        // misafirin boş formunda hem girişli kullanıcının "Yeni Oyun
        // Başlat" formunda çağrıldığından gate widget'ın kendi içinde
        // (`auth.user == null`); girişli çağrıda sessizce gizli kalır.
        MembershipPerksBox(
            auth: widget.services.auth, feedback: widget.services.feedback),
      ],
    );
  }
}

/// Ana sayfadaki mini oyunlar — "Ya da bir mini oyun dene" ayırıcısının
/// altında Kelime Avı + Harf Ağı (web `Setup.tsx` → `KelimeAviButton` +
/// `HarfAgiButton`, kabın `gap-5`i = 20). Hamle Avı 15 Aralık 2026'dan beri
/// "Kelimeki oyna" bölümünde (`setupModeCards(hamleAvi:)`). "YENİ" balonu
/// HEPSİNDE kalır (kullanıcı, 15 Ara 2026: "hepsinde kalsın şimdilik").
class _MiniOyunlar extends StatelessWidget {
  final VoidCallback onOpenKelimeAvi;
  final VoidCallback onOpenHarfAgi;
  const _MiniOyunlar(
      {required this.onOpenKelimeAvi, required this.onOpenHarfAgi});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AviGirisi(
          emoji: '🔎',
          title: 'KELİME AVI',
          subtitle: '5 dakikada 5 harfli kelimeyi bul!',
          buttonKey: 'kelime-avi-buton',
          badgeKey: 'kelime-avi-yeni',
          arrowKey: 'kelime-avi-ok',
          onOpen: onOpenKelimeAvi,
        ),
        const SizedBox(height: 20),
        _AviGirisi(
          emoji: '🔠',
          title: 'HARF AĞI',
          subtitle: '4-5 dakikada tahtadaki kelimeleri bul!',
          buttonKey: 'harf-agi-buton',
          badgeKey: 'harf-agi-yeni',
          arrowKey: 'harf-agi-ok',
          onOpen: onOpenHarfAgi,
        ),
      ],
    );
  }
}

/// Hamle Avı / Kelime Avı / Harf Ağı giriş düğmesi (web `HamleAviButton.tsx`in
/// üç düğmesi aynı sınıfları paylaşıyor): panel zemin, solda emoji + iki satır,
/// sağda oynat üçgeni, sağ üstte "YENİ" balonu (`badgeKey` verilmişse;
/// Hamle Avı'nda 16 Aralık 2026'da kaldırıldı).
class _AviGirisi extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String buttonKey;
  final String? badgeKey;
  final String arrowKey;
  final VoidCallback onOpen;
  const _AviGirisi({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.buttonKey,
    this.badgeKey,
    required this.arrowKey,
    required this.onOpen,
  });

  /// Setup'taki "Hamle Avı" girişi — web `HamleAviButton` (3 Kasım 2026;
  /// 15 Aralık 2026'dan beri "Kelimeki oyna" bölümünde, Arkadaş kartının
  /// altında). 🎯 kullanıcı onaylı.
  static Widget hamleAvi(VoidCallback onOpen) => _AviGirisi(
        emoji: '🎯',
        title: 'HAMLE AVI',
        subtitle: '3 dakikada en iyi hamleyi bul!',
        buttonKey: 'hamle-avi-buton',
        arrowKey: 'hamle-avi-ok',
        onOpen: onOpen,
      );

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        TapTarget(
          key: ValueKey(buttonKey),
          minHeight: 56,
          onTap: onOpen,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: ShapeDecorationWithCssShadows(
              color: kPanel,
              radius: 6,
              shadows: const [
                CssShadow(
                    color: Color(0x80A3B1C6), offset: Offset(2, 2), blur: 6),
                CssShadow(
                    color: Color(0xD9FFFFFF), offset: Offset(-2, -2), blur: 5),
              ],
            ),
            foregroundDecoration: BoxDecoration(
              border: Border.all(color: kBorder),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                // emoji kabıyla AYNI (w-7 + 26 px; web `HamleAviButton`) — küçükken
                // başlıklar iki kart tipi arasında hizasızdı (12 Ara 2026).
                SizedBox(
                  width: 28,
                  child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 26))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontFamily: 'SpaceGrotesk',
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 0.5,
                              color: kText)),
                      Text(subtitle,
                          style: const TextStyle(
                              fontFamily: 'SpaceMono',
                              fontSize: 10,
                              color: kMuted)),
                    ],
                  ),
                ),
                TurnTriangleBox(key: ValueKey(arrowKey), color: kGreen),
              ],
            ),
          ),
        ),
        if (badgeKey != null)
          Positioned(
            top: -8,
            right: -4,
            child: IgnorePointer(
              child: Container(
                key: ValueKey(badgeKey!),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                    color: kRed, borderRadius: BorderRadius.circular(99)),
                child: const Text('YENİ',
                    style: TextStyle(
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 9,
                        letterSpacing: 0.5,
                        color: Colors.white)),
              ),
            ),
          ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'SpaceMono',
        fontSize: 10,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w700,
        color: _muted,
      ),
    );
  }
}

/// Web'in btn-raised/btn-raised-neutral sekme/seçim butonu: seçili = accent
/// zemin + beyaz, değil = panel zemin + çerçeve — gölgeler NeoButton'dan
/// (index.css btn-raised / btn-raised-neutral değerleri).
class _ChoiceButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final button = NeoButton(
      label: label,
      variant: selected ? NeoButtonVariant.accent : NeoButtonVariant.neutral,
      // Web `text-sm font-bold tracking-[1px] py-3` — Chromium'da derlenmiş
      // CSS ile ÖLÇÜLDÜ: 14px punto, 20px satır, 46px kutu (bkz. Parça 37).
      // Önceki 13px + doğal satır yüksekliği kutuyu ~41px'e düşürüyordu.
      fontSize: 14,
      lineHeight: 20 / 14,
      letterSpacing: 1,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      onPressed: onTap,
    );
    return button;
  }
}

/// Web'in `font-mono text-[11px] font-bold text-accent hover:underline`
/// linkleri — "Nasıl oynanır?" satırı.
/// Setup'ın en altındaki hukuki linkler — web `text-[10px] font-mono
/// text-muted` (accent DEĞİL, `_InlineLink`'ten bu yüzden ayrı).
/// Web'deki negatif üst kenar boşluğu (`-mt-4`): çocuğu [pull] px YUKARI çeker ve
/// kapladığı yüksekliği de o kadar azaltır (Flutter'da `Padding`/`Container` negatif
/// değer kabul etmez). Çocuk üst komşusunun üstüne biner; çakışan bölgenin dokunuşu
/// üst komşuya gider, çocuğun görünen/dokunulur alanı ≥ 32 px kalır.
class _PullUp extends SingleChildRenderObjectWidget {
  final double pull;
  const _PullUp({required this.pull, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPullUp(pull);

  @override
  void updateRenderObject(BuildContext context, _RenderPullUp renderObject) {
    renderObject.pull = pull;
  }
}

class _RenderPullUp extends RenderShiftedBox {
  _RenderPullUp(this._pull) : super(null);
  double _pull;
  set pull(double v) {
    if (v == _pull) return;
    _pull = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final c = child!;
    c.layout(constraints, parentUsesSize: true);
    final h = (c.size.height - _pull).clamp(0.0, double.infinity);
    size = constraints.constrain(Size(c.size.width, h));
    (c.parentData! as BoxParentData).offset = Offset(0, -_pull);
  }
}

class _LegalLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const _LegalLink(this.text, {required this.onTap});

  @override
  Widget build(BuildContext context) => TapTarget(
        onTap: onTap,
        child: Text(text,
            style: const TextStyle(
                fontFamily: 'SpaceMono', fontSize: 10, color: _muted)),
      );
}

/// Web SavedGameRow portu: solda katılımcı avatarları (misafir "?" + robot),
/// sağda yeşil "SIRA SENDE", altta kalan süre.
///
/// **"Sıra: X" alt satırı KALDIRILDI (2 Eylül 2026, kullanıcı isteği):**
/// yanındaki `SIRA SENDE` ile aynı şeyi söylüyordu. ⚠ Canlı oyun kartının
/// aynı yerdeki "X açtı" satırı buna BENZEMEZ ve kalır — o kimin açtığını
/// söylüyor, sıra bilgisi değil.
class _SavedGameRow extends StatelessWidget {
  final GameState state;
  final int savedAtMs;

  /// Web remainingTime'ın aynı ayrımı: misafirde kesin sonuç silinme
  /// ("silinecek"); girişli kullanıcının başlamış (turnCount>=2) oyununda
  /// süre dolunca -2'li teslim gerçek/anında sonuç ("teslim sayılacak").
  final bool willSurrender;

  /// Girişli kullanıcının satırında insan koltuğun avatarı (web
  /// savedGameAvatars: profil fotoğrafı ya da baş harfler); null + misafir
  /// satırında "?" çemberi.
  final String? accountAvatarUrl;
  final bool isGuest;
  final VoidCallback? onTap;
  const _SavedGameRow({
    required this.state,
    required this.savedAtMs,
    this.willSurrender = false,
    this.accountAvatarUrl,
    this.isGuest = false,
    this.onTap,
  });

  /// Web remainingTime portu (<24 saatte kırmızı + dakika hassasiyeti).
  ({String text, bool urgent}) _remaining() {
    final verb = willSurrender ? 'teslim sayılacak' : 'silinecek';
    final ms = savedAtMs +
        abandonTimeout.inMilliseconds -
        DateTime.now().millisecondsSinceEpoch;
    // ⚠ Fiil (`verb`) YALNIZCA süre dolduğunda görünüyor — 30 Ağustos 2026,
    // kullanıcı isteği; gerekçe web ikizinde (Setup.tsx `remainingTime`).
    if (ms <= 0) return (text: 'Bugün $verb', urgent: true);
    final totalMinutes = (ms / (60 * 1000)).ceil();
    final totalHours = totalMinutes ~/ 60;
    final days = totalHours ~/ 24;
    final hours = totalHours % 24;
    final minutes = totalMinutes % 60;
    // ⚠ İki dal AYRI: `willSurrender` false iken -2 diye bir ceza YOK,
    // o kayıt yalnızca siliniyor (gerekçe web ikizinde).
    final sonuc = willSurrender ? 'teslim (-2 puan)' : 'silinecek';
    final text = days > 0
        ? '$days gün $hours saat sonra $sonuc'
        : '$hours saat $minutes dk sonra $sonuc';
    return (text: text, urgent: days < 1);
  }

  /// Sol sütun: avatar şeridi + hemen sağında zorluk rozeti (ROADMAP #23
  /// Faz 4 — web `SavedGameRow`ın `flex items-center gap-1.5` bloğu; 6 Eylül
  /// gece: alt satırdaydı, kullanıcı "avatarların yanına" dedi), altında
  /// HİZALI puan satırı (6 Eylül 2026: her sayı kendi avatarının tam
  /// altında — `AvatarScoreRow`). Yerel kayıt
  /// her zaman YZ oyunu → rozet her seviyede (Normal turuncu da çizilir).
  /// ⚠ Aynı gövdeyi paylaşan Canlı oyun kartı (`live_games_tab.dart`)
  /// rozetten ETKİLENMEZ (orada seviye yok) ama puan satırını O DA çizer.
  Widget _solBlok() {
    final avatarlar = PlayerAvatarRow(players: [
      for (final p in state.players)
        AvatarRowPlayer(
          name: p.name,
          isAi: p.isAI,
          // Yerel oyunda insan koltuk HER ZAMAN bu cihazdaki kişi;
          // misafirse profil/ad yok → "?" yedeği.
          isGuest: !p.isAI && isGuest,
          avatarUrl: p.isAI ? null : accountAvatarUrl,
        ),
    ]);
    final ustSatir = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatarlar,
        const SizedBox(width: 6), // web gap-1.5
        // SINIF 3 (sarma/taşma) koruması: sol sütun dar ekranda + yazı
        // ölçeği tavanında 92 px'e iniyor (setup_screen_test "isim alanı
        // sıkışmaz"); rozet sığmazsa `FittedBox` küçültür, satır kırmaz,
        // taşmaz — `mobile/CLAUDE.md` "Sistem Yazı Boyutu" kuralı.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AiLevelBadge(
                level: aiLevelForBadge(state.aiLevel, isAiGame: true)),
          ),
        ),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ustSatir,
        const SizedBox(height: 2), // web gap-0.5
        AvatarScoreRow(scores: [for (final p in state.players) p.score]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = _remaining();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: const ShapeDecorationWithCssShadows(
          color: _panel, borderColor: _border, radius: 6,
          shadows: kRaisedShadows, // web shadow-raised
        ),
        // Düzenin GEREKÇESİ ve ölçümleri ortak gövdenin kendisinde
        // (`devam_eden_govde.dart`) — Canlı oyun kartı da aynı dosyadan
        // besleniyor, açıklamanın tek kopyası orada.
        child: DevamEdenGovde(
          sol: _solBlok(),
          // Koşul YOK: yerel kayıt her zaman hesap sahibinin sırasında
          // duruyor (Canlı kartının aksine, orası "SIRA RAKİPTE" de olabilir).
          durum: Text.rich(
            TextSpan(text: 'SIRA SENDE', children: [turnTriangleSpan(kGreen)]),
            style: devamEdenDurumStil(kGreen),
          ),
          sure: Text(
            // trUpper ŞART — native toUpperCase 'dakika'yı noktasız I ile
            // 'DAKIKA' yapar (test yakaladı; web'de CSS uppercase tr locale
            // ile doğruydu). Süre dolunca metne geri gelen 'silinecek' de
            // aynı tuzağı taşıyor.
            trUpper(remaining.text),
            textAlign: TextAlign.right,
            style: devamEdenSureStil(remaining.urgent ? kRed : _muted),
          ),
        ),
      ),
    );
  }
}
