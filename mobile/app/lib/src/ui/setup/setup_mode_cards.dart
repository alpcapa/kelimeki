// Setup ANA SAYFASININ iki asıl oyun kartı + alt ekran başlığı + geri logosu —
// web `SetupModeCards.tsx` / `SetupLogo.tsx` ikizi (web 12 Aralık
// 2026, #1045/#1046; port ROADMAP #55).
//
// Neden: Hamle Avı + Kelime Avı eklenince ana sayfa doldu ve asıl Kelimeki
// oyunlarını aşağı itti (kullanıcı). Yapay Zeka / Arkadaş "sekmeleri" mini
// oyunlarla AYNI kart biçimine geçti; kart kendi ekranını açar. Ana sayfa
// üstte iki asıl oyun + Hamle Avı ("Kelimeki oyna", 15 Ara 2026'dan beri), "Ya
// da bir mini oyun dene" ayırıcısının altında Kelime Avı + Harf Ağı.
//
// Metinler web'le BİREBİR (`setup_mode_cards_parity_test.dart` web kaynağını
// okur). Kart gövdesi `_AviGirisi`/`HamleAviButton` ile AYNI biçim (panel
// zemin, 56 px, kabartma gölge) — biri değişirse öteki de.
import 'package:flutter/material.dart';

import '../game/count_badge.dart';
import '../game/game_header.dart' show kBackFontSize, kBackGap;
import '../game/logo_mark.dart';
import '../game/neo_box.dart';
import '../live/live_games_tab.dart' show TurnTriangleBox;
import '../tap_target.dart';
import '../tokens.dart';

/// Web `ModeCard` başlıkları — CSS'te `uppercase`, burada büyük harf SABİT
/// yazılı (Türkçe: `i` → `İ`; `toUpperCase()` DEĞİL, bkz. kök CLAUDE.md).
const String kModeCardLocalTitle = 'YAPAY ZEKAYA KARŞI';
const String kModeCardLiveTitle = 'ARKADAŞINLA CANLI';

/// Web `ModeCard` ikonları (12 Aralık 2026, kullanıcı): sistem emojisi. Önce
/// favicon'daki altı çizgili k (`KIcon`) vardı, kaldırıldı. 🧑‍🤝‍🧑 iPhone'da
/// iki AYNI cinsiyetten kişi çizdiği için 👫'ye çevrildi (kullanıcı, 12 Ara).
const String kModeCardLocalIcon = '🤖';
const String kModeCardLiveIcon = '👫';

/// Web `SetupModeCards` ipucu satırları (büyük/küçük harf aynen).
const String kModeCardLocalHint = '2 ya da 4 kişilik · Kolay · Normal · Zor';
const String kModeCardLiveHint = 'Canlı oyun · davet et, sırayla oyna';

/// Web `Divider` etiketleri (CSS `uppercase` → sabit büyük harf).
const String kDividerPlay = 'KELİMEKİ OYNA';
const String kDividerMini = 'YA DA BİR MİNİ OYUN DENE';

/// Ortalı metin + iki yanında çizgi — web `Divider`. `decorative` = yalnızca
/// ayırıcı (ekran okuyucudan gizli).
class SetupDivider extends StatelessWidget {
  final String label;
  final bool decorative;
  const SetupDivider({super.key, required this.label, this.decorative = false});

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        const Expanded(child: Divider(height: 1, color: kBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          // Kalın + Kelimeki mavisi (14 Aralık 2026, kullanıcı isteği; web `Divider`
          // `font-bold text-accent`). Yalnızca ana sayfanın iki başlığı kullanır.
          child: Text(label,
              style: const TextStyle(
                  fontFamily: 'SpaceMono',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: kAccent)),
        ),
        const Expanded(child: Divider(height: 1, color: kBorder)),
      ],
    );
    return decorative ? ExcludeSemantics(child: row) : row;
  }
}

/// Alt ekran başlığı — web `SubScreenTitle`: iki yanda çizgi, ortada kart
/// başlığıyla AYNI stil (14 px, kalın, büyük harf, `text` rengi).
class SetupSubScreenTitle extends StatelessWidget {
  final String label;
  const SetupSubScreenTitle({super.key, required this.label});

  /// Başlığın iki yanında kalması gereken asgari çizgi genişliği.
  static const double _minRule = 24;
  static const double _gap = 12;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        // ⚠ Metin `Flexible` DEĞİL: `Row`da `Flexible(flex: 1)` iki `Expanded`
        // çizgiyle EŞİT pay (1/3 genişlik) alır ve "YAPAY ZEKAYA KARŞI" iPhone'da
        // 3, iPad'de 2 satıra kırılırdı (14 Ara 2026, 1.1.9 cihaz bildirimi).
        // Web'deki flex öğesi gibi DOĞAL genişliğinde durur; yalnızca satıra
        // sığmayacak kadar uzunsa çizgilere `_minRule` bırakıp o zaman kırılır.
        child: LayoutBuilder(
          builder: (context, c) => Row(
            children: [
              const Expanded(child: Divider(height: 1, color: kBorder)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _gap),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: (c.maxWidth - 2 * (_minRule + _gap))
                          .clamp(0.0, double.infinity)),
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: 'SpaceGrotesk',
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          height: 1.25,
                          letterSpacing: 0.5,
                          color: kText)),
                ),
              ),
              const Expanded(child: Divider(height: 1, color: kBorder)),
            ],
          ),
        ),
      );
}

/// "← Geri" etiketinin logonun altında kapladığı dikey bant (boşluk + yazı).
/// Etiket artık dokunma kutusunun İÇİNDE durduğundan logo birimi bu kadar
/// uzar; çağıran (`setup_screen.dart`) aynı miktarı altındaki boşluktan ve
/// yanındaki hesap düğmesinin altından kısarak düzeni BİREBİR korur.
const double kSetupBackExtra = kBackGap + kBackFontSize;

/// Setup üst satırındaki logo — web `SetupLogo`. Ana sayfada düz logo; alt
/// ekranlarda (`onBack != null`) logo bir DÜĞME olur ve altında tahtadaki
/// "← Çıkış" ile AYNI biçimde "← Geri" yazar. `GameHeader` bilerek
/// DEĞİŞTİRİLMEDİ (`layout_parity_test`).
///
/// ⚠ **Etiket dokunma kutusunun İÇİNDE olmak zorunda** (14 Ara 2026, 1.1.9
/// cihaz bildirimi: *"Android'de geri üstüne tıklayınca çalışmıyor, sadece
/// logo üstüne tıklayınca çalışıyor"*). Flutter'da bir kutunun DIŞINA taşan
/// çocuk dokunuş ALMAZ (`GameHeader`ın "← Geri"sinin 24 Ağustos 2026
/// geçmişiyle aynı hata). Web'de etiket `<button>`un DOM çocuğu olduğundan
/// taşsa da tıklanır; Dart'ta eşi yok. Bu yüzden logo birimi etiketin
/// bandı kadar (`kSetupBackExtra`) UZUYOR ve düzen dengesi çağıranda.
class SetupLogo extends StatelessWidget {
  final double height;
  final VoidCallback? onBack;
  const SetupLogo({super.key, required this.height, this.onBack});

  @override
  Widget build(BuildContext context) {
    if (onBack == null) return LogoMark(height: height);
    return TapTarget(
      key: const ValueKey('setup-geri'),
      onTap: onBack,
      alignment: Alignment.topLeft,
      // Asgari 48 yükseklik birimi (height + 14 ≈ 48-57) olduğundan
      // zaten karşılanıyor; zorlanırsa düzen kayar.
      minHeight: 0,
      child: Semantics(
        button: true,
        label: 'Ana sayfaya dön',
        excludeSemantics: true,
        child: SizedBox(
          height: height + kSetupBackExtra,
          // ⚠ `clipBehavior: Clip.none` ZORUNLU (16 Ara 2026, iPad TestFlight
          // ekran görüntüsü: "← Geri"nin alt kenarı kesikti, YZ + Canlı
          // ekranlarında). `Stack` varsayılanı `hardEdge`: etiketin satır kutusu
          // (`height: 1`) kutunun alt sınırında BİTİYOR (testte 69,2 = 69,2);
          // gerçek cihazda glif çizimi sınırı alt-piksel aşınca kırpılıyor.
          // Yalnızca BOYAMA kırpması — dokunma alanı (hit test) değişmez.
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              LogoMark(height: height),
              Positioned(
                left: 0,
                top: height + kBackGap,
                child: const Text(
                  '← Geri',
                  softWrap: false,
                  // Web'deki etiket sabit 11 px (sistem yazı ölçeğiyle
                  // büyümez). Ölçek büyürse etiket sabit yükseklikli kutuyu
                  // taşar; iPad ekran görüntüsünde kesik ~3 px idi.
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontFamily: 'SpaceMono',
                    fontSize: kBackFontSize,
                    height: 1,
                    color: kText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// İki asıl oyun kartı + "Kelimeki oyna" başlığı + mini oyun ayırıcısı —
/// web `SetupModeCards` (dört parça tek `Column` çocuğu olarak dizilir; aralar
/// çağıranın 20 px'lik akışında).
List<Widget> setupModeCards({
  required VoidCallback onOpenLocal,
  required VoidCallback onOpenLive,
  required int localBadge,
  required int liveBadge,
  required Widget hamleAvi,
}) =>
    [
      const SetupDivider(label: kDividerPlay),
      const SizedBox(height: 20),
      _ModeCard(
        testKey: 'mod-karti-yapay-zeka',
        icon: kModeCardLocalIcon,
        title: kModeCardLocalTitle,
        hint: kModeCardLocalHint,
        badge: localBadge,
        onTap: onOpenLocal,
      ),
      const SizedBox(height: 20),
      _ModeCard(
        testKey: 'mod-karti-arkadas',
        icon: kModeCardLiveIcon,
        title: kModeCardLiveTitle,
        hint: kModeCardLiveHint,
        badge: liveBadge,
        onTap: onOpenLive,
      ),
      // Hamle Avı "Kelimeki oyna" bölümünde, Arkadaş kartının ALTINDA (web
      // `SetupModeCards` → `<HamleAviButton />`, 15 Ara 2026, kullanıcı: "o
      // kelimeki oyun formatında, diğerleri farklı").
      const SizedBox(height: 20),
      hamleAvi,
      const SizedBox(height: 20),
      const SetupDivider(label: kDividerMini, decorative: true),
    ];

class _ModeCard extends StatelessWidget {
  final String testKey;
  final String icon;
  final String title;
  final String hint;
  final int badge;
  final VoidCallback onTap;
  const _ModeCard({
    required this.testKey,
    required this.icon,
    required this.title,
    required this.hint,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        TapTarget(
          key: ValueKey(testKey),
          minHeight: 56,
          onTap: onTap,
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
                // Web `w-7 flex justify-center text-[26px]`: 28 px kap + 26 px emoji;
                // dört kartta (iki asıl + iki mini oyun) AYNI.
                SizedBox(
                  width: 28,
                  child: ExcludeSemantics(
                    child: Center(
                        child:
                            Text(icon, style: const TextStyle(fontSize: 26))),
                  ),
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
                              height: 1.25,
                              letterSpacing: 0.5,
                              color: kText)),
                      Text(hint,
                          style: const TextStyle(
                              fontFamily: 'SpaceMono',
                              fontSize: 10,
                              color: kMuted)),
                    ],
                  ),
                ),
                const TurnTriangleBox(color: kGreen),
              ],
            ),
          ),
        ),
        if (badge > 0)
          Positioned(
              top: -4,
              right: -4,
              child: IgnorePointer(child: CountBadge(count: badge))),
      ],
    );
  }
}
