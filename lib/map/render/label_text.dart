import 'package:flutter/material.dart';

/// Pre-measured text with an optional halo, ready to paint centered.
class LabelText {
  LabelText(this.fill, this.halo);

  final TextPainter fill;
  final TextPainter? halo;

  double get width => fill.width;
  double get height => fill.height;

  void paintCentered(Canvas canvas, double x, double y) {
    final o = Offset(x - width / 2, y - height / 2);
    halo?.paint(canvas, o);
    fill.paint(canvas, o);
  }
}
