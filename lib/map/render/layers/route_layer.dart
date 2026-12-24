import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../routing/legs.dart';
import '../../../routing/place.dart';
import '../../../routing/route_plan.dart';
import '../../../state/sheet_page.dart';
import '../dashes.dart';
import '../map_frame.dart';

/// The open route plan and the origin, destination and location marks.
extension RouteLayer on MapFrame {
  void paintRoute(RoutePlan plan, Rect view) {
    for (var i = 0; i < plan.legs.length; i++) {
      final leg = plan.legs[i], pts = plan.paths[i];
      if (pts.length < 2) continue;
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      switch (leg) {
        case WalkLeg():
          final flat = Float32List(pts.length * 2);
          for (var j = 0; j < pts.length; j++) {
            flat[j * 2] = pts[j].dx;
            flat[j * 2 + 1] = pts[j].dy;
          }
          final dots = Path();
          addDashed(dots, flat, 0, flat.length, .01 / zoom, 8 / zoom, view.inflate(50 / zoom));
          canvas.drawPath(dots, stroke(const Color(0xFFFFFFFF), 7));
          canvas.drawPath(dots, stroke(const Color(0xFF41566D), 4.5));
        case RideLeg(:final line):
          canvas.drawPath(path, stroke(const Color(0xFFFFFFFF), 10));
          canvas.drawPath(path, stroke(line.color, 6.5));
      }
    }
  }

  void paintMarkers(RoutePlan? plan) {
    void ring(Offset w, Color fill, Color edge, double r, double width) {
      final x = sx(w.dx), y = sy(w.dy);
      dot(x, y, r, fill, edge, width);
      occ.take(x - r - 2, y - r - 2, r * 2 + 4, r * 2 + 4, force: true);
    }

    final me = c.myPos;
    if (me != null) {
      final acc = c.myAccuracy * zoom;
      if (acc > 12) dot(sx(me.dx), sy(me.dy), acc, const Color(0x221A73E8), const Color(0x551A73E8), 1);
      ring(me, const Color(0xFF1A73E8), const Color(0xFFFFFFFF), 7.5, 3);
    }
    if (plan != null || c.page == SheetPage.routes) {
      final f = c.from, t = c.to;
      if (f != null && f.kind != PlaceKind.myLocation) {
        ring(f.pos, const Color(0xFFFFFFFF), const Color(0xFF152D46), 7, 3.5);
      }
      if (t != null) {
        ring(t.pos, const Color(0xFF152D46), const Color(0xFFFFFFFF), 9, 3);
        dot(sx(t.pos.dx), sy(t.pos.dy), 3, const Color(0xFFFFFFFF));
      }
    }
    final pick = c.pickedPoint;
    if (pick != null && c.page == SheetPage.point) {
      ring(pick, const Color(0xFF152D46), const Color(0xFFFFFFFF), 9, 3);
      dot(sx(pick.dx), sy(pick.dy), 3, const Color(0xFFFFFFFF));
    }
  }
}
