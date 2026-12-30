// Web'in components/ActionIcons.tsx ikizi: oyun ekranı alt buton satırının
// ikonları (ikon üstte, yazı altta; 30 Aralık 2026). Yol verisi web'in 24×24
// SVG'leriyle BİREBİR — biri değişirse öteki de.
import 'package:flutter/material.dart';

import '../tokens.dart';
import 'neo_button.dart';

enum ActionIconKind { pas, degistir, karistir, geriAl, torba }

/// Alt satır butonu: 48 yükseklik (web `h-12`), 18'lik ikon + 10'luk yazı.
class ActionBarButton extends StatelessWidget {
  final ActionIconKind icon;
  final String label;
  final VoidCallback? onPressed;
  final List<InlineSpan>? richLabel;

  const ActionBarButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.richLabel,
  });

  @override
  Widget build(BuildContext context) => NeoButton(
        label: label,
        richLabel: richLabel,
        onPressed: onPressed,
        fontSize: 10,
        letterSpacing: 0.6,
        lineHeight: 1.2,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 7.5),
        icon: CustomPaint(
          size: const Size.square(18),
          painter: ActionIconPainter(icon),
        ),
      );
}

class ActionIconPainter extends CustomPainter {
  final ActionIconKind kind;
  const ActionIconPainter(this.kind);

  Path _path() {
    final p = Path();
    void arc(double x, double y, double r, {bool cw = true}) =>
        p.arcToPoint(Offset(x, y), radius: Radius.circular(r), clockwise: cw);
    switch (kind) {
      case ActionIconKind.pas:
        p
          ..moveTo(5, 5)
          ..lineTo(14, 12)
          ..lineTo(5, 19)
          ..close()
          ..moveTo(18, 5)
          ..lineTo(18, 19);
      case ActionIconKind.degistir:
        p
          ..moveTo(4, 8)
          ..lineTo(18, 8)
          ..lineTo(14.5, 4.5)
          ..moveTo(20, 16)
          ..lineTo(6, 16)
          ..lineTo(9.5, 19.5);
      case ActionIconKind.karistir:
        p
          ..moveTo(3, 7)
          ..lineTo(6, 7)
          ..cubicTo(11, 7, 13, 17, 18, 17)
          ..lineTo(21, 17)
          ..moveTo(3, 17)
          ..lineTo(6, 17)
          ..cubicTo(11, 17, 13, 7, 18, 7)
          ..lineTo(21, 7)
          ..moveTo(18.5, 4.5)
          ..lineTo(21, 7)
          ..lineTo(18.5, 9.5)
          ..moveTo(18.5, 14.5)
          ..lineTo(21, 17)
          ..lineTo(18.5, 19.5);
      case ActionIconKind.geriAl:
        p
          ..moveTo(9, 5)
          ..lineTo(4, 10)
          ..lineTo(9, 15)
          // Web: ikinci yol translate(0 -2) ile.
          ..moveTo(4, 8)
          ..lineTo(14, 8);
        arc(14, 20, 6);
        p.lineTo(11, 20);
      case ActionIconKind.torba:
        p
          ..moveTo(9.5, 8)
          ..lineTo(8, 5)
          ..lineTo(16, 5)
          ..lineTo(14.5, 8)
          ..moveTo(9.5, 8)
          ..lineTo(14.5, 8)
          ..cubicTo(17.5, 10.5, 19, 12.5, 19, 15)
          ..cubicTo(19, 18, 16.5, 19, 12, 19)
          ..cubicTo(7.5, 19, 5, 18, 5, 15)
          ..cubicTo(5, 12.5, 6.5, 10.5, 9.5, 8)
          ..close();
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(
      _path(),
      Paint()
        ..color = kAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(ActionIconPainter oldDelegate) => oldDelegate.kind != kind;
}
