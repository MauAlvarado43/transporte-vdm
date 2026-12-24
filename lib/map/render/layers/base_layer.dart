import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../data/base_map/base_map.dart';
import '../../../data/base_map/road_grid.dart';
import '../dashes.dart';
import '../map_frame.dart';

/// Parks, water, borders and streets.
extension BaseLayer on MapFrame {
  void paintBase(
    BaseMap b,
    Rect view,
    List<(String, int, int)> roadLabels,
    List<(String, double, double, int)> parkLabels,
  ) {
    bool clipped(Float32List box, int i) =>
        box[i * 4] > view.right ||
        box[i * 4 + 1] > view.bottom ||
        box[i * 4 + 2] < view.left ||
        box[i * 4 + 3] < view.top;

    const landColors = [Color(0xFFCFE3D2), Color(0xFFBADCE7), Color(0xFFE1E4E9)];
    final fills = [for (final col in landColors) Paint()..color = col];
    final z2 = zoom * zoom;
    for (var i = 0; i < b.land.length; i++) {
      final s = b.landSize[i] * z2;
      if (s < 6 || clipped(b.land.box, i)) continue;
      canvas.drawPath(c.cache.land(b, i), fills[b.land.cls[i]]);
      final n = b.land.name[i];
      if (n >= 0 && s > 2800) {
        parkLabels.add((b.names[n], b.landLabel[i * 2], b.landLabel[i * 2 + 1], b.land.cls[i]));
      }
    }

    for (var k = 0; k < 2; k++) {
      final p = Path();
      final on = (k == 1 ? 6 : 2) / zoom, off = 4 / zoom;
      for (var i = 0; i < b.borders.length; i++) {
        if (b.borders.cls[i] != k || clipped(b.borders.box, i)) continue;
        addBorderDashes(p, b, i, on, off, view);
      }
      canvas.drawPath(p, stroke(k == 1 ? const Color(0xFF94A3A8) : const Color(0xFFBAC3C4), k == 1 ? 1.35 : 1));
    }

    const minZoom = [0.0, 0.0, 0.0, 0.022, 0.055, 0.145];
    const minW = [2.0, 1.8, 1.4, 1.15, .94, .8];
    const perZoom = [35.0, 21.0, 16.0, 12.0, 9.0, 6.0];
    final seen = <int>{};
    for (var k = 5; k >= 0; k--) {
      if (zoom < minZoom[k]) continue;
      final g = b.grids[k];
      final i0 = (view.left / g.size).floor(), i1 = (view.right / g.size).floor();
      final j0 = (view.top / g.size).floor(), j1 = (view.bottom / g.size).floor();
      final px = math.max(minW[k], math.min(15.0, zoom * perZoom[k]));
      final paint = stroke(
        k == 0
            ? const Color(0xFFC5CDD5)
            : k <= 2
            ? const Color(0xFFFFFFFF)
            : const Color(0xFFFEFEFE),
        px,
      );
      final wantLabels = zoom >= (k == 5 ? .52 : .105);
      for (var i = i0; i <= i1; i++) {
        for (var j = j0; j <= j1; j++) {
          final key = RoadGrid.cellKey(i, j);
          final items = g.cells[key];
          if (items == null) continue;
          canvas.drawPath(c.cache.cell(b, k, key, items), paint);
          if (!wantLabels) continue;
          for (final r in items) {
            final n = b.roads.name[r];
            if (n < 0 || clipped(b.roads.box, r) || !seen.add(r)) continue;
            final o = r * 4;
            final ext = math.max(b.roads.box[o + 2] - b.roads.box[o], b.roads.box[o + 3] - b.roads.box[o + 1]);
            if (ext * zoom > 60) roadLabels.add((b.names[n], r, k));
          }
        }
      }
    }
  }

  void addBorderDashes(Path p, BaseMap b, int i, double on, double off, Rect view) {
    final pad = 20 / zoom;
    addDashed(p, b.borders.coords, b.borders.start[i], b.borders.len[i], on, off, view.inflate(pad));
  }
}
