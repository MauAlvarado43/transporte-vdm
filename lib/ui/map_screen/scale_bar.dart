import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../theme/app_text.dart';

class ScaleBar extends StatelessWidget {
  const ScaleBar({super.key, required this.camera});
  final AppController camera;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: camera.camera,
      builder: (context, _) {
        final z = camera.camera.zoom;
        const steps = [10, 20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 20000];
        final meters = steps.lastWhere((n) => n * z <= 90, orElse: () => 10);
        final bar = math.max(8.0, meters * z);
        final label = meters >= 1000 ? '${meters ~/ 1000} km' : '$meters m';
        return SizedBox(
          width: math.max(bar, 40) + 4,
          height: 24,
          child: CustomPaint(painter: _ScalePainter(bar, label)),
        );
      },
    );
  }
}

class _ScalePainter extends CustomPainter {
  _ScalePainter(this.bar, this.label);
  final double bar;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - 3;
    final path = Path()
      ..moveTo(2, y - 5)
      ..lineTo(2, y)
      ..lineTo(2 + bar, y)
      ..lineTo(2 + bar, y - 5);
    Paint p(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = c;
    canvas.drawPath(path, p(Colors.white, 4));
    canvas.drawPath(path, p(const Color(0xFF263B4D), 1.8));
    for (final halo in [true, false]) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: appFont,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: halo ? null : const Color(0xFF243A4C),
            foreground: halo
                ? (Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeWidth = 3
                    ..color = Colors.white)
                : null,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y - 8 - tp.height));
    }
  }

  @override
  bool shouldRepaint(_ScalePainter old) => old.bar != bar || old.label != label;
}
