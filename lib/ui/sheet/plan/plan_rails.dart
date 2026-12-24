import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class PointRail extends CustomPainter {
  PointRail(this.origin);
  final bool origin;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, 22);
    if (origin) {
      canvas.drawCircle(c, 7, Paint()..color = Colors.white);
      canvas.drawCircle(
        c,
        7,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..color = AppColors.navy,
      );
    } else {
      canvas.drawCircle(c, 9, Paint()..color = AppColors.navy);
      canvas.drawCircle(c, 3, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(PointRail old) => old.origin != origin;
}

class WalkRail extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF8292A4);
    for (var y = 4.0; y < size.height; y += 9) {
      canvas.drawCircle(Offset(size.width / 2, y), 2.2, p);
    }
  }

  @override
  bool shouldRepaint(WalkRail old) => false;
}

class RideRail extends CustomPainter {
  RideRail(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    canvas.drawLine(
      Offset(x, 22),
      Offset(x, size.height - 20),
      Paint()
        ..color = color
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    for (final y in [22.0, size.height - 20]) {
      canvas.drawCircle(Offset(x, y), 6.5, Paint()..color = Colors.white);
      canvas.drawCircle(
        Offset(x, y),
        6.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = AppColors.ink,
      );
    }
  }

  @override
  bool shouldRepaint(RideRail old) => old.color != color;
}
