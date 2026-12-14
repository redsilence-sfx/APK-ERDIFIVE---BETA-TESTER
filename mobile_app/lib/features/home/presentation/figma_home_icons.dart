import 'dart:math' as math;
import 'package:flutter/material.dart';

enum FigmaHomeIconType {
  sliders,
  chatPointer,
  notifCard,
  gear,
  plus,
  globeStand,
  serverBox,
  userOutline,
  crown,
  calendarCode,
}

/// Crisp vector icons drawn 1:1 to match the user's Figma Home design.
class FigmaHomeIcon extends StatelessWidget {
  final FigmaHomeIconType type;
  final double size;
  final Color color;

  const FigmaHomeIcon(
    this.type, {
    super.key,
    this.size = 22,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FigmaIconPainter(type: type, color: color),
      ),
    );
  }
}

class _FigmaIconPainter extends CustomPainter {
  final FigmaHomeIconType type;
  final Color color;

  const _FigmaIconPainter({required this.type, required this.color});

  Paint _stroke(double w) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _fill() => Paint()
    ..color = color
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    switch (type) {
      case FigmaHomeIconType.sliders:
        final p = _stroke(1.4);
        canvas.drawLine(const Offset(3, 6), const Offset(11, 6), p);
        canvas.drawCircle(const Offset(13.5, 6), 2.1, p);
        canvas.drawLine(const Offset(15.6, 6), const Offset(21, 6), p);

        canvas.drawLine(const Offset(3, 12), const Offset(7.5, 12), p);
        canvas.drawCircle(const Offset(10, 12), 2.1, p);
        canvas.drawLine(const Offset(12.1, 12), const Offset(21, 12), p);

        canvas.drawLine(const Offset(3, 18), const Offset(13.5, 18), p);
        canvas.drawCircle(const Offset(16, 18), 2.1, p);
        canvas.drawLine(const Offset(18.1, 18), const Offset(21, 18), p);
        break;

      case FigmaHomeIconType.chatPointer:
        final p = _stroke(1.7);
        final path = Path()
          ..moveTo(11, 17)
          ..lineTo(6.5, 17)
          ..quadraticBezierTo(3.5, 17, 3.5, 14)
          ..lineTo(3.5, 7.5)
          ..quadraticBezierTo(3.5, 4.5, 6.5, 4.5)
          ..lineTo(17.5, 4.5)
          ..quadraticBezierTo(20.5, 4.5, 20.5, 7.5)
          ..lineTo(20.5, 11.5);
        canvas.drawPath(path, p);
        final f = _fill();
        canvas.drawCircle(const Offset(8.5, 10.5), 1.1, f);
        canvas.drawCircle(const Offset(12, 10.5), 1.1, f);
        canvas.drawCircle(const Offset(15.5, 10.5), 1.1, f);
        // Bottom-right cursor triangle
        final cursor = Path()
          ..moveTo(14.5, 13.8)
          ..lineTo(20.8, 16.0)
          ..lineTo(17.8, 17.5)
          ..lineTo(16.6, 20.4)
          ..close();
        canvas.drawPath(cursor, p);
        break;

      case FigmaHomeIconType.notifCard:
        final card = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(3.5, 4.8, 15.6, 14.8),
              const Radius.circular(4.2),
            ),
          );
        final dotGap = Path()
          ..addOval(Rect.fromCircle(center: const Offset(19.0, 6.2), radius: 4.5));
        final dashCut = Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(7.0, 14.6, 4.8, 1.6),
              const Radius.circular(1),
            ),
          );
        var body = Path.combine(PathOperation.difference, card, dotGap);
        body = Path.combine(PathOperation.difference, body, dashCut);
        final dot = Path()
          ..addOval(Rect.fromCircle(center: const Offset(19.0, 6.2), radius: 2.9));
        canvas.drawPath(body, _fill());
        canvas.drawPath(dot, _fill());
        break;

      case FigmaHomeIconType.gear:
        const cx = 12.0;
        const cy = 12.0;
        final gear = Path();
        const teeth = 6;
        const outerR = 9.5;
        const innerR = 6.9;
        for (var i = 0; i < teeth; i++) {
          final baseA = (i * 2 * math.pi / teeth) - math.pi / 2;
          final a1 = baseA - 0.24;
          final a2 = baseA + 0.24;
          final a3 = baseA + (math.pi / teeth) - 0.22;
          final a4 = baseA + (math.pi / teeth) + 0.22;
          final p1 = Offset(cx + outerR * math.cos(a1), cy + outerR * math.sin(a1));
          final p2 = Offset(cx + outerR * math.cos(a2), cy + outerR * math.sin(a2));
          final p3 = Offset(cx + innerR * math.cos(a3), cy + innerR * math.sin(a3));
          final p4 = Offset(cx + innerR * math.cos(a4), cy + innerR * math.sin(a4));
          if (i == 0) {
            gear.moveTo(p1.dx, p1.dy);
          } else {
            gear.lineTo(p1.dx, p1.dy);
          }
          gear.lineTo(p2.dx, p2.dy);
          gear.lineTo(p3.dx, p3.dy);
          gear.lineTo(p4.dx, p4.dy);
        }
        gear.close();
        final hole = Path()
          ..addOval(Rect.fromCircle(center: const Offset(cx, cy), radius: 3.1));
        final result = Path.combine(PathOperation.difference, gear, hole);
        canvas.drawPath(result, _fill());
        break;

      case FigmaHomeIconType.plus:
        final p = _stroke(1.7);
        canvas.drawLine(const Offset(12, 5), const Offset(12, 19), p);
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), p);
        break;

      case FigmaHomeIconType.globeStand:
        final p = _stroke(1.55);
        // Globe circle
        canvas.drawCircle(const Offset(12.2, 10.2), 5.6, p);
        // Subtle continent curve inside globe
        final land = Path()
          ..moveTo(9.8, 6.5)
          ..quadraticBezierTo(11.5, 9.2, 9.5, 12.2)
          ..moveTo(14.5, 7.2)
          ..quadraticBezierTo(13.2, 10.0, 15.6, 12.4);
        canvas.drawPath(land, p);
        // Tilted cradle arc around bottom-right
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(12.2, 10.2), radius: 8.2),
          0.35,
          2.25,
          false,
          p,
        );
        // Stand stem & base
        canvas.drawLine(const Offset(12, 18.4), const Offset(12, 21), p);
        canvas.drawLine(const Offset(8.5, 21), const Offset(15.5, 21), p);
        break;

      case FigmaHomeIconType.serverBox:
        final p = _stroke(1.55);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 4.5, 16, 15),
            const Radius.circular(4),
          ),
          p,
        );
        canvas.drawLine(const Offset(4, 12), const Offset(20, 12), p);
        canvas.drawLine(const Offset(7.5, 8.3), const Offset(11.5, 8.3), p);
        canvas.drawLine(const Offset(15.2, 8.3), const Offset(16.5, 8.3), p);
        canvas.drawLine(const Offset(7.5, 15.7), const Offset(11.5, 15.7), p);
        canvas.drawLine(const Offset(15.2, 15.7), const Offset(16.5, 15.7), p);
        break;

      case FigmaHomeIconType.userOutline:
        final p = _stroke(1.65);
        canvas.drawCircle(const Offset(12, 8), 3.6, p);
        final body = Path()
          ..moveTo(5.2, 19.2)
          ..quadraticBezierTo(5.2, 14.4, 12, 14.4)
          ..quadraticBezierTo(18.8, 14.4, 18.8, 19.2);
        canvas.drawPath(body, p);
        break;

      case FigmaHomeIconType.crown:
        final p = _stroke(1.65);
        final path = Path()
          ..moveTo(4.2, 17.5)
          ..lineTo(3.2, 8.2)
          ..lineTo(8.3, 12.2)
          ..lineTo(12, 6.2)
          ..lineTo(15.7, 12.2)
          ..lineTo(20.8, 8.2)
          ..lineTo(19.8, 17.5)
          ..close();
        canvas.drawPath(path, p);
        break;

      case FigmaHomeIconType.calendarCode:
        final p = _stroke(1.55);
        // Calendar top pins
        canvas.drawLine(const Offset(8, 3.5), const Offset(8, 6.2), p);
        canvas.drawLine(const Offset(16, 3.5), const Offset(16, 6.2), p);
        // Outer box open at bottom-right for <>
        final box = Path()
          ..moveTo(11.5, 19.5)
          ..lineTo(6.5, 19.5)
          ..quadraticBezierTo(4, 19.5, 4, 17)
          ..lineTo(4, 7.8)
          ..quadraticBezierTo(4, 5.3, 6.5, 5.3)
          ..lineTo(17.5, 5.3)
          ..quadraticBezierTo(20, 5.3, 20, 7.8)
          ..lineTo(20, 12);
        canvas.drawPath(box, p);
        canvas.drawLine(const Offset(4, 9.8), const Offset(20, 9.8), p);
        // Tiny <> code chevrons at bottom-right
        final chev = Path()
          ..moveTo(15.2, 14.6)
          ..lineTo(13.2, 16.6)
          ..lineTo(15.2, 18.6)
          ..moveTo(18.2, 14.6)
          ..lineTo(20.2, 16.6)
          ..lineTo(18.2, 18.6);
        canvas.drawPath(chev, p);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _FigmaIconPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.color != color;
}
