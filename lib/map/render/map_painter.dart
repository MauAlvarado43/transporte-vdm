import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import 'map_frame.dart';

/// Paints the whole map, following the visual rules of the original web map:
/// base layers, lines by system, stops and non-overlapping labels.
class MapPainter extends CustomPainter {
  MapPainter(this.c) : super(repaint: Listenable.merge([c, c.camera]));

  final AppController c;

  @override
  void paint(Canvas canvas, Size size) => MapFrame(c, canvas, size).run();

  @override
  bool shouldRepaint(covariant MapPainter old) => old.c != c;
}
