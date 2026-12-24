import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../data/base_map/base_map.dart';
import '../label_job.dart';
import '../map_frame.dart';

/// Label jobs for areas, parks, neighborhoods and streets.
extension BaseLabels on MapFrame {
  LabelJob textJob(
    String key,
    String n,
    double wx,
    double wy,
    double fs,
    Color col, {
    bool bold = false,
    Color halo = const Color(0xEDF5F8F5),
    double spacing = 0,
  }) => LabelJob(key, false, (_) {
    final x = sx(wx), y = sy(wy);
    final t = c.cache.text(n, fs, col, bold: bold, halo: halo, spacing: spacing);
    if (!occ.take(x - t.width / 2 - 6, y - fs / 2 - 5, t.width + 12, fs + 10)) return -1;
    t.paintCentered(canvas, x, y);
    return 0;
  });

  void collectBaseLabels(
    BaseMap b,
    bool streets,
    List<(String, int, int)> roadLabels,
    List<(String, double, double, int)> parkLabels,
    List<LabelJob> jobs,
  ) {
    if (zoom < .20) {
      for (final a in b.adm) {
        if (!inside(a.x, a.y)) continue;
        jobs.add(
          textJob(
            'a${a.name}',
            a.name.toUpperCase(),
            a.x,
            a.y,
            zoom > .035 ? 14 : 11,
            const Color(0xFF76848E),
            bold: true,
            spacing: 1.35,
          ),
        );
      }
    }
    if (!streets) return;
    for (final (n, x, y, i) in parkLabels) {
      if (n.length >= 42 || !inside(x, y)) continue;
      jobs.add(
        textJob(
          'k$n',
          n,
          x,
          y,
          11,
          i == 0 ? const Color(0xFF507968) : const Color(0xFF45788E),
          halo: const Color(0xFFEFF7EF),
        ),
      );
    }
    if (zoom > .05) {
      for (final p in b.places) {
        if ((p.kind == 'neighbourhood' && zoom <= .12) || !inside(p.x, p.y)) continue;
        jobs.add(textJob('p${p.name}', p.name, p.x, p.y, zoom > .16 ? 13 : 11, const Color(0xFF778490), bold: true));
      }
    }
    final seen = <String, Offset>{};
    final co = b.roads.coords;
    for (final (n, r, k) in roadLabels.reversed) {
      final s = b.roads.start[r], len = b.roads.len[r];
      final j = 2 * (len / 4).floor();
      final u = math.max(0, j - 2), v = math.min(len - 2, j + 2);
      final wx = (co[s + u] + co[s + v]) / 2, wy = (co[s + u + 1] + co[s + v + 1]) / 2;
      if (!inside(wx, wy)) continue;
      jobs.add(
        LabelJob('r$n#$r', false, (_) {
          final x = sx(wx), y = sy(wy);
          final prev = seen[n];
          if (prev != null && (prev - Offset(x, y)).distance < 350) return -1;
          var ang = math.atan2(co[s + v + 1] - co[s + u + 1], co[s + v] - co[s + u]);
          if (ang.abs() > math.pi / 2) ang += math.pi;
          final txt = n
              .replaceFirst(RegExp(r'^Avenida '), 'Av. ')
              .replaceFirst(RegExp(r'^Calle '), '')
              .replaceFirst(RegExp(r'^Calzada '), 'Calz. ');
          final t = c.cache.text(
            txt,
            k < 3 ? 11 : 10.5,
            k < 3 ? const Color(0xFF738393) : const Color(0xFF89949C),
            bold: k < 3,
            halo: const Color(0xD9FFFFFF),
          );
          final mw = (math.cos(ang) * t.width).abs() + 13, mh = (math.sin(ang) * t.width).abs() + 12;
          if (!occ.take(x - mw / 2, y - mh / 2, mw, mh)) return -1;
          seen[n] = Offset(x, y);
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(ang);
          t.paintCentered(canvas, 0, 0);
          canvas.restore();
          return 0;
        }),
      );
    }
  }
}
