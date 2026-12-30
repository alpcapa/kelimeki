// Rastgele Oyuncu (3 Ekim 2026) — "Devam Edenler"in üstündeki yatay kayan
// ilan şeridi + benim bekleyen ilanım için "Bekliyor n/N" satırı. Web
// `src/components/RandomGamesStrip.tsx` portu; tasarım ve gerekçeler:
// `docs/decisions/random-opponent.md` (§4, §11, §15). §15 (4 Ekim 2026): şerit BENİM bekleyen ilanımı da kart
// olarak gösterir. Saf kurallar (süzgeç,
// metinler, aralıklar): `util/random_games.dart`.
//
// ⚠ Şerit Realtime ile BESLENEMEZ: Realtime RLS'e uyar ve başkasının açtığı
// ilan bana olay olarak gelmez (§11). Bu yüzden ekran GÖRÜNÜRKEN (uygulama
// ön planda) ve yalnızca bu widget takılıyken (Devam Edenler açıkken)
// yoklanır; öne dönüşte/çevrimiçine dönüşte de bir kez. Yalnızca ilk sayfa
// (20) — offset sayfalaması kayar, id ile tekilleştirilir.
//
// ⚠ Liste boşken şerit artık GİZLENMEZ (12 Ekim 2026, kullanıcı): sunucu
// BAŞARIYLA boş dediyse tek satır "Rastgele oyun aç, isteyen katılsın." çıkar
// (`randomStripMode`); ilk çekim sürerken/ağ hatasında gizli kalır (yalan
// "yok" demesin). Widget her durumda BAĞLI (yoklama sürsün). Başlıktaki
// tek seferlik tanıtım balonu (`kRandomHintText`) bu hep-görünür başlığa
// çapalı. Web `RandomGamesStrip.tsx` ikizi.
//
// ⚠ Yatay kaydırma + SABİT yükseklik, iç içe DİKEY liste YOK
// (`mobile/CLAUDE.md` → "KModal'ın gövdesi ZATEN kaydırılabilir"): şerit
// ilan sayısı kaç olursa olsun sayfayı uzatmaz (isteğin asıl derdi) ve
// dikey kaydırmayı çalmaz — yatay `ListView` ayrı eksen.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kelimeki_core/kelimeki_core.dart'
    show cornerSize, cornersFor, trUpper;

import '../../data/online_games_api.dart';
import '../../storage/flags_store.dart';
import '../../util/error_message.dart';
import '../../util/online_status.dart';
import '../../util/random_games.dart';
import '../auth/k_avatar.dart';
import '../game/neo_box.dart';
import '../game/hint_bubble.dart';
import '../game/neo_button.dart';
import '../game/player_colors.dart';
import '../game/player_avatar_row.dart';
import '../tap_target.dart';
import '../tokens.dart';

const Color _text = kText;
const Color _muted = kMuted;
const Color _accent = kAccent;
const Color _border = kBorder;
const Color _panel = kPanel;
const Color _tileBorder = Color(0xFFC7D0DC);

/// `user.id` → son çekilen ilanlar. Sekme değişince yeniden mount'ta şerit
/// boş başlamasın (web `stripCache`).
final Map<String, List<RandomListing>> _stripCache = {};

/// Testler arası sızıntıyı kesmek için.
void resetRandomStripCache() => _stripCache.clear();

/// KARE kart (4 Ekim 2026, kullanıcı): eni web
/// `basis-[min(7rem,calc((100%-24px)/3.25))] min-w-[84px]` — 3 TAM kart +
/// dördüncünün ~1/4'ü görünür (devamı olduğu belli olsun). 3 aralık = 24.
double randomCardWidth(double listWidth) {
  final w = (listWidth - 24) / 3.25;
  final capped = w > 112 ? 112.0 : w;
  return capped < 84 ? 84 : capped;
}

/// İçeriğin (avatar satırı + rozet/nokta satırı + durum + 32 px eylem +
/// dolgu/çerçeve) 1,0 ölçekte sığdığı alt sınır. Web `aspect-square` içerik
/// sığmazsa uzar (390 px'te ölçüldü: 103×108); Flutter yatay listede sonlu
/// yükseklik ister, bu yüzden `max(en, bu × yazı ölçeği)`.
const double kRandomCardMinHeight = 108;

/// Kart yüksekliği: kare; içerik sığmazsa ya da yazı ölçeği büyürse uzar.
double randomCardHeight(double width, double textScale) {
  final min = kRandomCardMinHeight * textScale;
  return width > min ? width : min;
}

/// Gölge (web `shadow-raised`: ~8 px aşağı/sağ taşar) liste kırpmasına
/// girmesin diye şeridin dikey dolgusu.
const double kRandomStripShadowPad = 8;

class RandomGamesStrip extends StatefulWidget {
  final OnlineGamesRepo repo;
  final OnlineStatus onlineStatus;

  /// Oturumun kullanıcı kimliği (STRING — `user` nesnesi değil).
  final String userId;

  /// `list_my_random_games` sonucu (`null` = alınamadı). Bekleyen creator/
  /// random ilanlarım şeride KART olarak eklenir (§15); kimlikleri
  /// başkaları listesinden düşülür.
  final List<MyRandomGame>? myRandom;

  /// İptal/Ayrıl sürerken o ilanın id'si (düğme kilitli).
  final String? busyRandomId;

  /// Kartımdaki "İptal" (kurucu) / "Ayrıl" (kabul eden).
  final void Function(MyRandomGame game) onLeaveMine;

  /// Başlıktaki "Rastgele oyun aç" — "Yeni Oyun Başlat" ile AYNI: kurulum
  /// ekranını açar.
  final VoidCallback onOpenCreate;

  /// Kabul başarılı: üst bileşen iletiyi gösterir, listeyi tazeler.
  final void Function(RandomGameResult result) onAccepted;

  /// Kabul reddedildi (ör. "Bu oyun doldu."): sunucunun Türkçe metni.
  final void Function(String text) onNotice;

  /// Test kancası — saat.
  final int Function()? nowMs;

  /// Bayrak deposu (tek seferlik tanıtım balonu için). `null` = depo yok →
  /// balon HİÇ çıkmaz (web: depolama kapalıysa "görüldü" varsayılır).
  final Future<FlagsStore>? flags;

  const RandomGamesStrip({
    super.key,
    required this.repo,
    required this.onlineStatus,
    required this.userId,
    required this.myRandom,
    this.busyRandomId,
    required this.onLeaveMine,
    required this.onOpenCreate,
    required this.onAccepted,
    required this.onNotice,
    this.nowMs,
    this.flags,
  });

  @override
  State<RandomGamesStrip> createState() => _RandomGamesStripState();
}

class _RandomGamesStripState extends State<RandomGamesStrip>
    with WidgetsBindingObserver {
  late List<RandomListing> _listings =
      List.of(_stripCache[widget.userId] ?? const []);
  String? _busyId;
  bool _inflight = false;
  int _last = 0;
  Timer? _timer;
  // Sunucu en az bir kez BAŞARIYLA yanıt verdi mi (önbellek de sayılır): boş
  // durum yalnızca o zaman gösterilir.
  late bool _loaded = _stripCache.containsKey(widget.userId);
  bool _hintOn = false;
  bool _hintDecided = false;
  Timer? _hintTimer;

  int _now() => (widget.nowMs ?? () => DateTime.now().millisecondsSinceEpoch)();

  /// Uygulama ön planda mı — web `document.visibilityState === 'visible'`.
  /// `null` (henüz bildirilmedi) görünür sayılır.
  bool get _foreground {
    final s = WidgetsBinding.instance.lifecycleState;
    return s == null || s == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.onlineStatus.addListener(_onConnectivity);
    unawaited(_load(force: true));
    _timer = Timer.periodic(kRandomStripPoll, (_) => unawaited(_load()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.onlineStatus.removeListener(_onConnectivity);
    _timer?.cancel();
    _hintTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Öne dönüş: bir kez yokla (en az `kRandomStripMinGap` aralıkla).
    if (state == AppLifecycleState.resumed) unawaited(_load());
  }

  void _onConnectivity() {
    if (widget.onlineStatus.online) unawaited(_load());
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted || _inflight) return;
    if (!_foreground) return;
    if (!widget.onlineStatus.online) return;
    final now = _now();
    if (!force && now - _last < kRandomStripMinGap.inMilliseconds) return;
    _inflight = true;
    _last = now;
    final rows =
        await widget.repo.fetchRandomListings(limit: kRandomStripLimit);
    _inflight = false;
    if (!mounted) return;
    // `null` = bilmiyoruz: ELDEKİ listeyi koru (boşla ezmek şeridi
    // sessizce kaldırırdı).
    if (rows != null) {
      _stripCache[widget.userId] = rows;
      setState(() {
        _listings = rows;
        _loaded = true;
      });
    }
  }

  /// Tek seferlik tanıtım balonu: şerit görünür olduğu ilk anda KARAR verilir
  /// (işaretlenir), [kRandomHintDuration] sonra kendiliğinden kapanır. Karar ile
  /// kapanış ayrı: mod değişince (boş → kartlar) kapanış sayacı sıfırlanmaz.
  Future<void> _decideHint() async {
    final f = widget.flags;
    if (f == null) return;
    final flags = await f;
    if (!mounted || flags.seenRandomHint) return;
    await flags.markRandomHintSeen();
    if (!mounted) return;
    setState(() => _hintOn = true);
    _hintTimer = Timer(kRandomHintDuration, () {
      if (mounted) setState(() => _hintOn = false);
    });
  }

  Future<void> _accept(RandomListing l) async {
    if (_busyId != null) return;
    setState(() => _busyId = l.id);
    try {
      final sonuc = await widget.repo.acceptRandom(l.id);
      // Kabul edilen ilan şeritten hemen kalkar (yoklamayı beklemeden).
      if (mounted) {
        setState(() => _listings = [
              for (final x in _listings)
                if (x.id != l.id) x
            ]);
      }
      widget.onAccepted(sonuc);
    } catch (e) {
      widget.onNotice(friendlyErrorMessage(e,
          surface: 'rastgele-kabul', fallback: kRandomAcceptFallback));
    } finally {
      if (mounted) setState(() => _busyId = null);
      // Başarıda da başarısızlıkta da (ör. "Bu oyun doldu.") şeridi tazele.
      unawaited(_load(force: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = stripListings(_listings, widget.myRandom);
    final mode = randomStripMode(_loaded, visible.length);
    if (mode == RandomStripMode.hidden) return const SizedBox.shrink();
    if (!_hintDecided) {
      _hintDecided = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_decideHint());
      });
    }
    final olcek = MediaQuery.textScalerOf(context).scale(1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                // Balon bu başlığa çapalı, başlığın ÜSTÜNDE (aşağıda açılınca
                // anlattığı satırı/kartları örterdi). Başlık metni kadar yer
                // kaplasın diye `Align` + hedef sarmalayıcı.
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: HintAnchor(
                    show: _hintOn,
                    text: kRandomHintText,
                    yon: HintBubbleYon.ust,
                    hiza: HintBubbleHiza.bas,
                    child: Text(
                      trUpper(mode == RandomStripMode.cards
                          ? '$kRandomStripTitle · ${visible.length}'
                          : kRandomStripTitle),
                      style: const TextStyle(
                          fontFamily: 'SpaceMono',
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                          color: _muted),
                    ),
                  ),
                ),
              ),
              if (mode == RandomStripMode.cards)
                TapTarget(
                  onTap: widget.onOpenCreate,
                  minHeight: 36,
                  minWidth: 36,
                  // Başlıkla AYNI boy/yazı (10 px mono, büyük harf, harf
                  // aralıklı), turuncu + kalın, altı çizili DEĞİL — Arkadaşlar
                  // penceresinin "Tüm oyuncular →" bağlantısıyla aynı desen.
                  child: Text(
                    trUpper(kRandomStripCreate),
                    style: const TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 10,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                      color: kOrange,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (mode == RandomStripMode.empty)
            // Boş durum: tek satır (kare kart DEĞİL — alttaki Devam Eden
            // Oyunlar'ı itmesin, 4 Ekim kararı). Tamamı düğme:
            // başlıktaki "Rastgele oyun aç" ile AYNI eylem (boşken o bağlantı
            // gizli). Web: `min-h-[44px] rounded-[10px] border bg-panel`.
            Semantics(
              button: true,
              label: '$kRandomEmptyLink$kRandomEmptyText',
              excludeSemantics: true,
              child: TapTarget(
                key: const Key('random-strip-empty'),
                onTap: widget.onOpenCreate,
                minHeight: 44,
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const ShapeDecorationWithCssShadows(
                    color: _panel,
                    borderColor: _border,
                    radius: 10,
                    shadows: kRaisedShadows, // web shadow-raised
                  ),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                          fontFamily: 'SpaceMono', fontSize: 12, color: _muted),
                      children: [
                        TextSpan(
                          text: kRandomEmptyLink,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: kOrange,
                          ),
                        ),
                        const TextSpan(text: kRandomEmptyText),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(builder: (context, c) {
              final w = randomCardWidth(c.maxWidth);
              final h = randomCardHeight(w, olcek);
              return SizedBox(
                key: const Key('random-strip-list'),
                height: h + kRandomStripShadowPad * 2,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                      vertical: kRandomStripShadowPad),
                  clipBehavior: Clip.hardEdge,
                  scrollDirection: Axis.horizontal,
                  itemCount: visible.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => SizedBox(
                    width: w,
                    height: h,
                    child: _ListingCard(
                      key: ValueKey('ilan-${visible[i].id}'),
                      listing: visible[i],
                      busy: _busyId != null,
                      leaveBusy: widget.busyRandomId == visible[i].id,
                      onAccept: () => _accept(visible[i]),
                      onLeave: () {
                        for (final g
                            in widget.myRandom ?? const <MyRandomGame>[]) {
                          if (g.id == visible[i].id) {
                            widget.onLeaveMine(g);
                            return;
                          }
                        }
                      },
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

/// Koltuk göstergesi = mini tahta (web `SeatBoard`): koltuk `i`, oyunda
/// oturacağı köşede (`cornersFor`) ve o oyuncunun renginde. Dolu = dolu nokta;
/// boş (açık / henüz yanıtlamamış davetli) = ince halka. Ölçüler web SVG'sinin
/// birimleriyle: 13×13 tahta + her yanda 0,3 pay = 13,6.
class _SeatBoard extends StatelessWidget {
  final List<String> seats;
  const _SeatBoard({required this.seats});

  static const double _size = 36; // web `w-9 h-9`
  static const double _u = _size / 13.6;

  Widget _square(double x, double y, double w, Color color, double radius,
          {Color? border, double borderWidth = 0}) =>
      Positioned(
        left: (x + 0.3) * _u,
        top: (y + 0.3) * _u,
        width: w * _u,
        height: w * _u,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius * _u),
            border: border == null
                ? null
                : Border.all(color: border, width: borderWidth * _u),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final dolu = seats.where(seatDotFilled).length;
    final corners = cornersFor(seats.length);
    const far = 13.0 - cornerSize;
    final children = <Widget>[
      // Web'de çizgi kenarın ORTASINDA (0,45): kutu yarım çizgi dışa taşar.
      _square(-0.225, -0.225, 13.45, Colors.white, 1.4,
          border: _tileBorder, borderWidth: 0.45),
      _square(4.4, 4.4, 4.2, kVoid, 0.6),
    ];
    for (var i = 0; i < seats.length; i++) {
      final corner = corners[i].first;
      final x = corner.isOdd ? far : 0.0;
      final y = corner >= 2 ? far : 0.0;
      final color = playerColors[i];
      final full = seatDotFilled(seats[i]);
      const d = 2.6; // dolu r=1,3 · boş r=1,15 + yarım çizgi
      children
        ..add(_square(x, y, cornerSize.toDouble(), color.tint, 0.8))
        ..add(Positioned(
          left: (x + cornerSize / 2 - d / 2 + 0.3) * _u,
          top: (y + cornerSize / 2 - d / 2 + 0.3) * _u,
          width: d * _u,
          height: d * _u,
          child: DecoratedBox(
            key: ValueKey('nokta-$i-${full ? 'dolu' : 'bos'}'),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: full ? color.base : Colors.white,
              border:
                  full ? null : Border.all(color: color.base, width: 0.3 * _u),
            ),
          ),
        ));
    }
    return Semantics(
      label: '${seats.length} kişilik, $dolu koltuk dolu',
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: _size,
        height: _size,
        child: Stack(clipBehavior: Clip.none, children: children),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final StripListing listing;
  final bool busy;
  final bool leaveBusy;
  final VoidCallback onAccept;
  final VoidCallback onLeave;
  const _ListingCard(
      {super.key,
      required this.listing,
      required this.busy,
      required this.leaveBusy,
      required this.onAccept,
      required this.onLeave});

  @override
  Widget build(BuildContext context) {
    final l = listing;
    final ad = l.creatorName ?? 'Oyuncu';
    final mine = l.mine;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: ShapeDecorationWithCssShadows(
        // Benim ilanım: web `border-accent/30 bg-accent/5`.
        color: mine != null ? _accent.withValues(alpha: 0.05) : _panel,
        borderColor: mine != null ? _accent.withValues(alpha: 0.3) : _border,
        radius: 10,
        shadows: kRaisedShadows, // web shadow-raised
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            KAvatar(url: l.creatorAvatarUrl, name: l.creatorName, size: 20),
            const SizedBox(width: 4),
            Expanded(
              child: Text(ad,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.bold, color: _text)),
            ),
          ]),
          // Mini tahta + kalan koltuk (HER kartta). Benim ilanımda dolmamış
          // koltuk sayısı (`cardSeatsLeft`/`unfilledSeatCount`), başkasınınkinde
          // açık koltuk. Büyük yazı ölçeğinde metin küçülür, taşmaz.
          Row(children: [
            _SeatBoard(seats: l.seats),
            const SizedBox(width: 2),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                        text: '${cardSeatsLeft(l)}\n',
                        style: const TextStyle(
                            fontSize: 15,
                            height: 1,
                            fontWeight: FontWeight.bold,
                            color: _text)),
                    const TextSpan(text: 'koltuk\nkaldı'),
                  ]),
                  key: const Key('ilan-kalan'),
                  semanticsLabel: seatsLeftLabel(cardSeatsLeft(l)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 9,
                      height: 1.25,
                      color: _muted),
                ),
              ),
            ),
          ]),
          if (mine != null)
            // Benim ilanım (§15): "Katıl" YOK; kırmızı buton.
            Semantics(
              button: true,
              label: mine == 'creator' ? kRandomCancelLabel : 'İlandan vazgeç',
              excludeSemantics: true,
              child: _CardButton(
                key: const Key('ilan-benim-eylem'),
                label:
                    mine == 'creator' ? kRandomMineCancel : kRandomLeaveLabel,
                variant: NeoButtonVariant.red,
                onPressed: leaveBusy ? null : onLeave,
              ),
            )
          else
            Semantics(
              button: true,
              label: '$ad ilanına katıl',
              excludeSemantics: true,
              child: _CardButton(
                label: kRandomAcceptLabel,
                variant: NeoButtonVariant.accent,
                onPressed: busy ? null : onAccept,
              ),
            ),
        ],
      ),
    );
  }
}

/// Kart butonu: web `w-full min-h-[26px]` (yazı ölçeğinde uzar).
class _CardButton extends StatelessWidget {
  final String label;
  final NeoButtonVariant variant;
  final VoidCallback? onPressed;
  const _CardButton(
      {super.key,
      required this.label,
      required this.variant,
      required this.onPressed});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints:
            const BoxConstraints(minWidth: double.infinity, minHeight: 26),
        child: NeoButton(
          label: trUpper(label),
          variant: variant,
          fontSize: 11,
          letterSpacing: 0.5,
          padding: const EdgeInsets.symmetric(vertical: 4),
          onPressed: onPressed,
        ),
      );
}

/// Benim bekleyen ilanım ("Devam Edenler" listesinde, oyun satırlarının
/// altında): koltuk avatarları (dolu = avatar, açık = kesik çerçeveli "?"),
/// "N koltuk kaldı" (eskiden "Bekliyor n/N"), kurucu için "İlanı iptal et", katılan için "Vazgeç"
/// (ceza yok). Satıra dokunmak bir şey açmaz — oyun henüz başlamadı. Web
/// `RandomWaitingRow`.
class RandomWaitingRow extends StatelessWidget {
  final MyRandomGame game;
  final bool busy;
  final VoidCallback onLeave;
  const RandomWaitingRow({
    super.key,
    required this.game,
    required this.busy,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final creator = game.myRole == 'creator';
    final dolu = filledSeatCount(game.slots);
    final acik = game.slots.where(isOpenSeat).length;
    final bekleyenDavetli =
        game.slots.any((s) => s.isHuman && s.inviteStatus == 'pending');
    final durum = acik > 0
        ? kRandomWaitingSeat
        : bekleyenDavetli
            ? kRandomWaitingFriend
            : kRandomWaitingStarting;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const ShapeDecorationWithCssShadows(
        color: _panel,
        borderColor: _border,
        radius: 6,
        shadows: kRaisedShadows, // web shadow-raised
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: PlayerAvatarRow(players: [
                  for (final s in game.slots)
                    s.isHuman
                        ? AvatarRowPlayer(
                            name: s.name ?? 'Oyuncu', avatarUrl: s.avatarUrl)
                        : isOpenSeat(s)
                            ? const AvatarRowPlayer(
                                name: kRandomWaitingSeat, isOpen: true)
                            : const AvatarRowPlayer(
                                name: 'Yapay Zeka', isAi: true),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            // "N koltuk kaldı" (12 Ekim 2026; eskiden "Bekliyor n/N"): N − dolu
            // = açık + yanıtı beklenen davetli (kart sayısıyla AYNI).
            Text(
              seatsLeftLabel(game.playerCount - dolu),
              style: const TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 13,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.bold,
                  color: kOrange),
            ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
              child: Text(durum,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontFamily: 'SpaceMono', fontSize: 11, color: _muted)),
            ),
            TapTarget(
              onTap: busy ? null : onLeave,
              minHeight: 36,
              child: Opacity(
                opacity: busy ? 0.5 : 1,
                child: Text(
                  creator ? kRandomCancelLabel : kRandomLeaveLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: kRed,
                    decoration: TextDecoration.underline,
                    decorationColor: kRed,
                  ),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
