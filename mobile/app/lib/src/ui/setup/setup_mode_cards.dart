// Setup ANA SAYFASININ iki asıl oyun kartı + alt ekran başlığı + geri logosu —
// web `SetupModeCards.tsx` / `KIcon.tsx` / `SetupLogo.tsx` ikizi (web 12 Aralık
// 2026, #1045/#1046; port ROADMAP #55).
//
// Neden: Hamle Avı + Kelime Avı eklenince ana sayfa doldu ve asıl Kelimeki
// oyunlarını aşağı itti (kullanıcı). Yapay Zeka / Arkadaş "sekmeleri" mini
// oyunlarla AYNI kart biçimine geçti; kart kendi ekranını açar. Ana sayfa
// yalnızca dört kart: üstte iki asıl oyun, "Ya da bir mini oyun dene"
// ayırıcısının altında Hamle Avı + Kelime Avı.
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
import 'k_icon_data.dart';

/// Web `ModeCard` başlıkları — CSS'te `uppercase`, burada büyük harf SABİT
/// yazılı (Türkçe: `i` → `İ`; `toUpperCase()` DEĞİL, bkz. kök CLAUDE.md).
const String kModeCardLocalTitle = 'YAPAY ZEKAYA KARŞI OYNA';
const String kModeCardLiveTitle = 'ARKADAŞINA KARŞI OYNA';

/// Web `SetupModeCards` ipucu satırları (büyük/küçük harf aynen).
const String kModeCardLocalHint = '2 ya da 4 kişilik · Kolay · Normal · Zor';
const String kModeCardLiveHint = 'Canlı oyun · davet et, sırayla oyna';

/// Web `Divider` etiketleri (CSS `uppercase` → sabit büyük harf).
const String kDividerPlay = 'KELİMEKİ OYNA';
const String kDividerMini = 'YA DA BİR MİNİ OYUN DENE';

/// Altı çizgili "k" — web `KIcon` (height 38). Path verisi `k_icon_data.dart`.
class KIcon extends StatelessWidget {
  final double height;
  const KIcon({super.key, this.height = 38});

  @override
  Widget build(BuildContext context) {
    final vb = kIconViewBox.split(' ').map(double.parse).toList();
    return SizedBox(
      height: height,
      width: height * vb[2] / vb[3],
      child: CustomPaint(painter: _KIconPainter()),
    );
  }
}

class _KIconPainter extends CustomPainter {
  static const _blue = kAccent;

  @override
  void paint(Canvas canvas, Size size) {
    final vb = kIconViewBox.split(' ').map(double.parse).toList();
    canvas.save();
    canvas.scale(size.height / vb[3]);
    canvas.translate(-vb[0], -vb[1]);
    // SVG `transform="translate(tx ty) scale(s)"`: önce ölçek, sonra öteleme.
    canvas.save();
    canvas.translate(kIconKTx, kIconKTy);
    canvas.scale(kIconKScale);
    canvas.drawPath(parseSvgPath(kIconKPath), Paint()..color = _blue);
    canvas.restore();
    canvas.drawPath(
      parseSvgPath(kIconUnderlinePath),
      Paint()
        ..color = _blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = kIconUnderlineStroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KIconPainter old) => false;
}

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
          child: Text(label,
              style: const TextStyle(
                  fontFamily: 'SpaceMono', fontSize: 10, color: kMuted)),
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

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Row(
          children: [
            const Expanded(child: Divider(height: 1, color: kBorder)),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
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
      );
}

/// Setup üst satırındaki logo — web `SetupLogo`. Ana sayfada düz logo; alt
/// ekranlarda (`onBack != null`) logo bir DÜĞME olur ve altında tahtadaki
/// "← Çıkış" ile AYNI biçimde "← Geri" yazar (AKIŞ DIŞI, satır yüksekliğini
/// değiştirmez). `GameHeader` bilerek DEĞİŞTİRİLMEDİ (`layout_parity_test`).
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
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        label: 'Ana sayfaya dön',
        excludeSemantics: true,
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
}) =>
    [
      const SetupDivider(label: kDividerPlay),
      const SizedBox(height: 20),
      _ModeCard(
        testKey: 'mod-karti-yapay-zeka',
        title: kModeCardLocalTitle,
        hint: kModeCardLocalHint,
        badge: localBadge,
        onTap: onOpenLocal,
      ),
      const SizedBox(height: 20),
      _ModeCard(
        testKey: 'mod-karti-arkadas',
        title: kModeCardLiveTitle,
        hint: kModeCardLiveHint,
        badge: liveBadge,
        onTap: onOpenLive,
      ),
      const SizedBox(height: 20),
      const SetupDivider(label: kDividerMini, decorative: true),
    ];

class _ModeCard extends StatelessWidget {
  final String testKey;
  final String title;
  final String hint;
  final int badge;
  final VoidCallback onTap;
  const _ModeCard({
    required this.testKey,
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
                // Web `w-7 flex justify-center` (28 px) içinde 38 px'lik simge
                // (genişliği 28,5; 0,5 px taşma görünmez).
                const SizedBox(
                  width: 28,
                  child: ExcludeSemantics(
                    child: Center(child: KIcon()),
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
