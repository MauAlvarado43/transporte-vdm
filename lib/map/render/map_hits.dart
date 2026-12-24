import 'package:flutter/material.dart';

import '../../data/transit/station.dart';

/// Tappable spots from the last frame (to pick stations).
class MapHits {
  final dots = <(double, double, Station)>[];
  final texts = <(Rect, Station)>[];

  Station? nearest(Offset p, double radius) {
    Station? best;
    var d = radius;
    for (final (x, y, q) in dots) {
      final h = (Offset(x, y) - p).distance;
      if (h <= d) {
        d = h;
        best = q;
      }
    }
    if (best != null) return best;
    for (final (r, q) in texts) {
      if (r.contains(p)) return q;
    }
    return null;
  }
}

final mapHits = MapHits();
