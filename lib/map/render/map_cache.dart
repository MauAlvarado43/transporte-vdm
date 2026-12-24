import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../data/base_map/base_map.dart';
import '../../data/base_map/geo_set.dart';
import '../../data/transit/trip.dart';
import 'label_text.dart';

/// Paths (in map coordinates) and texts reused across frames.
class MapCache {
  final _land = <int, Path>{};
  final _cells = <int, Path>{};
  final _trips = <String, Path>{};
  final _texts = <String, LabelText>{};

  /// Labels shown in the previous frame (key -> slot), so they do not jump around.
  Map<String, int> placed = {};
  double placedZoom = 0;

  Path land(BaseMap b, int i) => _land[i] ??= _polyline(b.land, i, close: true);

  Path cell(BaseMap b, int cls, int key, Int32List items) {
    final id = cls * 100000000 + key;
    final hit = _cells[id];
    if (hit != null) return hit;
    if (_cells.length > 1500) _cells.clear();
    final p = Path();
    for (final i in items) {
      _addPolyline(p, b.roads, i);
    }
    return _cells[id] = p;
  }

  Path trip(String k, Trip t) => _trips['$k#${t.index}'] ??= () {
    final p = Path();
    for (final a in t.paths) {
      p.moveTo(a[0], a[1]);
      for (var i = 2; i < a.length; i += 2) {
        p.lineTo(a[i], a[i + 1]);
      }
    }
    return p;
  }();

  LabelText text(
    String s,
    double size,
    Color color, {
    bool bold = false,
    Color? halo,
    double haloWidth = 3,
    double spacing = 0,
  }) {
    final key = '$s|$size|${color.toARGB32()}|$bold|${halo?.toARGB32()}|$haloWidth|$spacing';
    final hit = _texts[key];
    if (hit != null) return hit;
    if (_texts.length > 4000) _texts.clear();
    TextPainter make(TextStyle style) => TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final base = TextStyle(
      fontFamily: 'Barlow',
      fontSize: size,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      letterSpacing: spacing,
      height: 1.15,
    );
    final fill = make(base.copyWith(color: color));
    final h = halo == null
        ? null
        : make(
            base.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = haloWidth
                ..strokeJoin = StrokeJoin.round
                ..color = halo,
            ),
          );
    return _texts[key] = LabelText(fill, h);
  }

  static Path _polyline(GeoSet g, int i, {bool close = false}) {
    final p = Path();
    _addPolyline(p, g, i);
    if (close) p.close();
    return p;
  }

  static void _addPolyline(Path p, GeoSet g, int i) {
    final c = g.coords, s = g.start[i], e = s + g.len[i];
    p.moveTo(c[s], c[s + 1]);
    for (var j = s + 2; j < e; j += 2) {
      p.lineTo(c[j], c[j + 1]);
    }
  }
}
