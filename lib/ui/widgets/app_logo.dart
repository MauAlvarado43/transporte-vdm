import 'package:flutter/material.dart';

/// App logo.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 44);
    const navy = Color(0xFF142F48);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 44, 44), const Radius.circular(12)),
      Paint()..color = navy,
    );
    Paint stroke(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeJoin = StrokeJoin.round
      ..color = c;
    canvas.drawPath(
      Path()
        ..moveTo(10, 32)
        ..lineTo(10, 12)
        ..lineTo(32, 32)
        ..lineTo(32, 12),
      stroke(const Color(0xFF60E2BB), 4.6),
    );
    canvas.drawLine(const Offset(10, 32), const Offset(32, 12), stroke(Colors.white, 4.5));
    for (final o in const [Offset(10, 32), Offset(32, 12)]) {
      canvas.drawCircle(o, 3.3, Paint()..color = navy);
      canvas.drawCircle(o, 3.3, stroke(Colors.white, 2.5));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
