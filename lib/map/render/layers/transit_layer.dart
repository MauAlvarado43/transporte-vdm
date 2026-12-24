import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../data/transit/transit_line.dart';
import '../../../data/transit/trip.dart';
import '../dashes.dart';
import '../map_frame.dart';

/// Transit lines, by system, with casing.
extension TransitLayer on MapFrame {
  double lineWidth(String m) {
    final near = zoom > .085, med = zoom >= .036, wide = zoom < .014;
    const w = {'S': 4.7, 'M': 4.6, 'L': 4.1, 'C': 3.7, 'X': 3.6, 'B': 3.0, 'T': 2.5};
    return math.max(
      c.isolated ? 4.0 : 0.0,
      w[m]! *
          (wide
              ? .73
              : near
              ? 1.5
              : med
              ? 1.24
              : 1),
    );
  }

  List<(TransitLine, Trip)> paintLines() {
    final shown = <(TransitLine, Trip)>[
      for (final l in c.net.lines)
        if (c.inView(l.key))
          for (final t in l.trips)
            if (c.dir == -1 || l.key != c.detail || t.index == c.dir) (l, t),
    ];
    final near = zoom > .085;
    final view = c.camera.view.inflate(40 / zoom);
    for (final m in 'TBXMLCS'.split('')) {
      final layer = shown.where((e) => e.$1.mode == m).toList();
      if (layer.isEmpty) continue;
      final lw = lineWidth(m);
      final casing = stroke(const Color(0xEAFFFFFF), lw + (near ? 3 : 2));
      for (final (l, t) in layer) {
        canvas.drawPath(c.cache.trip(l.key, t), casing);
      }
      for (final (l, t) in layer) {
        canvas.drawPath(c.cache.trip(l.key, t), stroke(l.color, lw));
      }
      if (m == 'C' || m == 'L' || m == 'S') {
        final dashes = Path();
        final on = (m == 'C' ? 2 : 5) / zoom, off = (m == 'C' ? 5 : 3) / zoom;
        for (final (_, t) in layer) {
          for (final a in t.paths) {
            addDashed(dashes, a, 0, a.length, on, off, view);
          }
        }
        canvas.drawPath(dashes, stroke(const Color(0xFFFFFFFF), m == 'C' ? 1.25 : 1));
      }
    }
    final d = c.detail;
    if (d != null && c.inView(d) && !c.isolated) {
      final l = c.line(d);
      final w = lineWidth(l.mode) + 1;
      for (final (sl, t) in shown) {
        if (sl.key == d) canvas.drawPath(c.cache.trip(d, t), stroke(const Color(0xEEFFFFFF), w + 2.2));
      }
      for (final (sl, t) in shown) {
        if (sl.key == d) canvas.drawPath(c.cache.trip(d, t), stroke(l.color, w));
      }
    }
    return shown;
  }
}
