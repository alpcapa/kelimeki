// Canlı oyun formunun arkadaş şeridi — web `components/FriendStrip.tsx` ikizi
// (25 Aralık 2026). "?" (Rastgele) + "+" (Davet et) kolonu SOLDA SABİT; TÜM
// arkadaşlar yanında iki satır hâlinde yana kayar. Kaydırıldığı yarım kolon, kenar solması ve konum
// çubuğuyla belli olur. Kolonlar tembel kurulur (`ListView.builder`).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/friends_api.dart';
import '../rank/league_rank.dart';
import '../auth/k_avatar.dart';
import '../game/player_colors.dart';
import '../rank/rank_seal.dart';
import '../tokens.dart';

/// Görünen tam kolon sayısına eklenen pay: bir sonraki kolon hep yarım görünür.
const double _kPeek = 0.6;
const double _kAvatar = 52;

class FriendStrip extends StatefulWidget {
  final List<FriendRow> friends;
  final List<String> selected;
  final void Function(String id) onToggle;
  final RankTier? Function(String id) tierOf;
  final int randomCount;
  final VoidCallback onRandom;

  /// Paylaşım ankrajı için düğmenin kendi context'i verilir.
  final void Function(BuildContext anchor) onInvite;

  const FriendStrip({
    super.key,
    required this.friends,
    required this.selected,
    required this.onToggle,
    required this.tierOf,
    required this.randomCount,
    required this.onRandom,
    required this.onInvite,
  });

  @override
  State<FriendStrip> createState() => _FriendStripState();
}

class _FriendStripState extends State<FriendStrip> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final yazi = MediaQuery.textScalerOf(context).scale(11) * 1.5;
    final kutu = _kAvatar + yazi + 14;
    final adet = (widget.friends.length + 1) ~/ 2;
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      final col = w / (math.max(3, (w / 80).floor()) + _kPeek);
      final gorunen = w - col; // sabit kolonun sağında kalan kayan alan
      final toplam = adet * col;
      final tasiyor = toplam - gorunen > 1;
      Widget kolon(List<Widget> hucre) => Column(children: [
            for (var k = 0; k < hucre.length; k++) ...[
              if (k > 0) const SizedBox(height: 8),
              SizedBox(height: kutu, width: col, child: hucre[k]),
            ],
          ]);
      return Column(
        key: const ValueKey('arkadas-seridi'),
        children: [
          SizedBox(
            height: kutu * 2 + 8,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: col, child: kolon([_random(), _invite()])),
              Expanded(
                child: AnimatedBuilder(
                  animation: _scroll,
                  builder: (context, child) {
                    final x = _scroll.hasClients ? _scroll.offset : 0.0;
                    return Stack(children: [
                      child!,
                      if (x > 1) _fade(left: true),
                      if (tasiyor && x < toplam - gorunen - 1)
                        _fade(left: false),
                    ]);
                  },
                  child: ListView.builder(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    itemExtent: col,
                    itemCount: adet,
                    itemBuilder: (context, i) => kolon([
                      for (final f in widget.friends.skip(i * 2).take(2))
                        _friend(f),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
          if (tasiyor) ...[
            const SizedBox(height: 4),
            SizedBox(
              width: 90,
              height: 4,
              child: AnimatedBuilder(
                animation: _scroll,
                builder: (context, _) {
                  final x = _scroll.hasClients ? _scroll.offset : 0.0;
                  final en = 90 * gorunen / toplam;
                  return Stack(children: [
                    const Positioned.fill(child: _Cubuk(kBorder)),
                    Positioned(
                      left: (90 * x / toplam).clamp(0, 90 - en),
                      width: en,
                      top: 0,
                      bottom: 0,
                      child: const _Cubuk(kMuted),
                    ),
                  ]);
                },
              ),
            ),
          ],
        ],
      );
    });
  }

  Widget _fade({required bool left}) => Positioned(
        left: left ? 0 : null,
        right: left ? null : 0,
        top: 0,
        bottom: 0,
        width: 28,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: left ? Alignment.centerLeft : Alignment.centerRight,
                end: left ? Alignment.centerRight : Alignment.centerLeft,
                colors: const [Colors.white, Color(0x00FFFFFF)],
              ),
            ),
          ),
        ),
      );

  Widget _tile({
    required Key key,
    required String semantics,
    required bool on,
    required VoidCallback onTap,
    required Widget circle,
    required String label,
  }) =>
      Semantics(
        button: true,
        selected: on,
        label: semantics,
        excludeSemantics: true,
        onTap: onTap,
        child: GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(children: [
              circle,
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: on ? kText : kMuted)),
              ),
            ]),
          ),
        ),
      );

  Widget _badge({Key? key, required Color color, required Widget child}) =>
      Container(
        key: key,
        width: 19,
        height: 19,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: child,
      );

  Widget _round(Color fill, Color border, String text, Color fg) => Container(
        width: _kAvatar,
        height: _kAvatar,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(color: border, width: 1.5),
        ),
        child: Text(text,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: fg)),
      );

  Widget _random() {
    final n = widget.randomCount;
    return _tile(
      key: const ValueKey('rastgele-satir'),
      semantics:
          'Rastgele Oyuncu — boş koltuğa ekle${n > 0 ? ' ($n seçili)' : ''}',
      on: n > 0,
      onTap: widget.onRandom,
      circle: Stack(clipBehavior: Clip.none, children: [
        _round(kBg, kMuted, '?', kMuted),
        if (n > 0)
          Positioned(
            right: -4,
            top: -4,
            child: _badge(
              color: kAccent,
              child: Text('×$n',
                  key: const ValueKey('rastgele-adet'),
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                      fontFamily: 'SpaceMono',
                      fontSize: 9,
                      height: 1,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          ),
      ]),
      label: 'Rastgele',
    );
  }

  Widget _invite() => Builder(
        builder: (anchor) => _tile(
          key: const ValueKey('serit-davet'),
          semantics: 'Arkadaşını davet et',
          on: false,
          onTap: () => widget.onInvite(anchor),
          circle: _round(const Color(0xFFEEF4FF), kAccent, '+', kAccent),
          label: 'Davet et',
        ),
      );

  Widget _friend(FriendRow f) {
    final sira = widget.selected.indexOf(f.friendId);
    final renk = sira >= 0 ? playerColors[sira + 1].base : null;
    final tier = widget.tierOf(f.friendId);
    return _tile(
      key: ValueKey('friend-${f.friendId}'),
      semantics: '${f.name} — ${sira >= 0 ? 'seçimi kaldır' : 'seç'}',
      on: sira >= 0,
      onTap: () => widget.onToggle(f.friendId),
      label: f.name,
      circle: Stack(clipBehavior: Clip.none, children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: renk == null
                ? null
                : Border.all(
                    color: renk,
                    width: 3,
                    strokeAlign: BorderSide.strokeAlignOutside),
          ),
          child: KAvatar(url: f.avatarUrl, name: f.name, size: _kAvatar),
        ),
        if (tier != null)
          Positioned(
            right: -4,
            bottom: -4,
            child: _badge(
                color: Colors.white, child: RankSeal(tier: tier, size: 15)),
          ),
        if (renk != null)
          Positioned(
            right: -4,
            top: -4,
            child: _badge(
                color: renk,
                child: const Icon(Icons.check, size: 11, color: Colors.white)),
          ),
      ]),
    );
  }
}

class _Cubuk extends StatelessWidget {
  final Color color;
  const _Cubuk(this.color);

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration:
            BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
      );
}
