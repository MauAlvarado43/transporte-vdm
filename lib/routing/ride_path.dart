import 'dart:ui';

import '../data/transit/station.dart';
import 'legs.dart';

/// Path of a ride leg along the line geometry; falls back to joining the stops.
List<Offset> ridePath(RideLeg r) {
  final straight = [for (final s in r.stops) Offset(s.x, s.y)];
  var straightLen = 0.0;
  for (var i = 1; i < straight.length; i++) {
    straightLen += (straight[i] - straight[i - 1]).distance;
  }
  List<Offset>? best;
  var bestErr = double.infinity;
  for (final t in r.line.trips) {
    for (final a in t.paths) {
      int nearest(Station s) {
        var bi = 0;
        var bd = double.infinity;
        for (var i = 0; i < a.length; i += 2) {
          final d = (a[i] - s.x) * (a[i] - s.x) + (a[i + 1] - s.y) * (a[i + 1] - s.y);
          if (d < bd) {
            bd = d;
            bi = i;
          }
        }
        return bi;
      }

      final ib = nearest(r.board), ia = nearest(r.alight);
      final err =
          (Offset(a[ib], a[ib + 1]) - Offset(r.board.x, r.board.y)).distance +
          (Offset(a[ia], a[ia + 1]) - Offset(r.alight.x, r.alight.y)).distance;
      if (err >= bestErr || err > 400) continue;
      final pts = <Offset>[];
      if (ib <= ia) {
        for (var i = ib; i <= ia; i += 2) {
          pts.add(Offset(a[i], a[i + 1]));
        }
      } else {
        for (var i = ib; i >= ia; i -= 2) {
          pts.add(Offset(a[i], a[i + 1]));
        }
      }
      var len = 0.0;
      for (var i = 1; i < pts.length; i++) {
        len += (pts[i] - pts[i - 1]).distance;
      }
      // Rejects paths that go the wrong way around a loop.
      if (straightLen > 0 && (len < straightLen * .7 || len > straightLen * 2)) continue;
      best = pts;
      bestErr = err;
    }
  }
  if (best == null) return straight;
  return [straight.first, ...best, straight.last];
}
