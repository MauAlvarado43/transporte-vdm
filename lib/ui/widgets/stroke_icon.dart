import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'glyphs.dart';
import 'svg_path.dart';

class StrokeIcon extends StatelessWidget {
  const StrokeIcon(this.path, {super.key, this.size = 22, this.color});

  final String path;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _StrokeIconPainter(path, color ?? IconTheme.of(context).color ?? AppColors.ink),
  );
}

class _StrokeIconPainter extends CustomPainter {
  _StrokeIconPainter(this.d, this.color);
  final String d;
  final Color color;
  static final _cache = <String, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    canvas.drawPath(
      _cache[d] ??= parseSvgPath(d),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_StrokeIconPainter old) => old.d != d || old.color != color;
}

class ModeIcon extends StatelessWidget {
  const ModeIcon(this.mode, {super.key, this.size = 22, this.color});
  final String mode;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => StrokeIcon(Glyphs.modes[mode]!, size: size, color: color);
}
