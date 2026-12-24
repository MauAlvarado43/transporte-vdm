import 'package:flutter/material.dart';

import '../../../data/transit/station.dart';
import '../../../data/transit/transit_line.dart';
import '../../../data/transit/trip.dart';
import '../../../routing/route_plan.dart';
import '../label_job.dart';
import '../map_frame.dart';
import '../map_hits.dart';

/// Fixed slots around a stop. New labels try them in an order that depends on the
/// side of the screen; a label already shown keeps its slot.
const _rightFirst = [0, 1, 2, 3, 4, 5, 6, 7], _leftFirst = [1, 0, 2, 3, 7, 6, 5, 4];

const labelInk = Color(0xFF11273C);

/// Station dots and their label jobs.
extension StationLayer on MapFrame {
  void paintStations(List<(TransitLine, Trip)> shown, List<LabelJob> jobs, RoutePlan? plan) {
    final near = zoom > .085, med = zoom >= .036, wide = zoom < .014;
    final isolated = c.isolated, detail = c.detail, n = c.display.length;

    if (plan != null) {
      // Only the route stops; boarding and alighting highlighted.
      final ends = <Station>{};
      final stops = <Station>[];
      for (final r in plan.rides) {
        ends
          ..add(r.board)
          ..add(r.alight);
        stops.addAll(r.stops);
      }
      for (final q in stops) {
        if (!onScreen(q)) continue;
        final x = sx(q.x), y = sy(q.y);
        final end = ends.contains(q);
        if (end) {
          dot(x, y, 6.5, const Color(0xFFFFFFFF), const Color(0xFF13263A), 3);
          occ.take(x - 7, y - 7, 14, 14, force: true);
        } else {
          dot(x, y, 3.6, const Color(0xFFFFFFFF), q.line.color, 2);
        }
        mapHits.dots.add((x, y, q));
      }
      if (!c.labels) return;
      final ordered = [...ends, ...stops.where((q) => !ends.contains(q))];
      final printed = <String, List<Offset>>{};
      for (final q in ordered) {
        if (!onScreen(q, 0)) continue;
        final main = ends.contains(q);
        if (!main && zoom < .06) continue;
        jobs.add(stationJob(q, main, false, near, wide, true, printed));
      }
      return;
    }

    bool showDot(Station q) =>
        q.key == detail ||
        near ||
        isolated ||
        q.term ||
        q.transfer ||
        'CXSML'.contains(q.mode) ||
        (q.mode == 'B' && zoom > .023) ||
        zoom > .046 ||
        n < 16;

    var pool = c.net.priority.where((q) => c.valid(q) && onScreen(q)).toList();
    if (detail != null) {
      pool = [...pool.where((q) => q.key == detail), ...pool.where((q) => q.key != detail)];
    }

    for (final q in pool.reversed) {
      if (!showDot(q)) continue;
      final x = sx(q.x), y = sy(q.y);
      var rad = q.term
          ? 5.0
          : q.transfer
          ? 4.2
          : q.mode == 'M'
          ? 3.1
          : q.mode == 'T'
          ? 2.3
          : 2.7;
      rad *= near
          ? 1.45
          : med
          ? 1.12
          : wide
          ? .76
          : .92;
      if (q.term) {
        dot(x, y, rad, q.line.color, const Color(0xFFFFFFFF), 1.65);
      } else {
        dot(
          x,
          y,
          rad,
          const Color(0xFFFFFFFF),
          q.transfer ? const Color(0xFF1B2E43) : q.line.color,
          q.transfer ? 2 : 1.55,
        );
      }
      if (q.transfer) dot(x, y, rad * .45, const Color(0xFF13263A));
      if (q.doubt) dot(x, y, rad + 1, const Color(0xFFFFCE56), const Color(0xFF694914), 1.4);
      if (q.term || q.transfer || near || isolated) occ.take(x - rad, y - rad, rad * 2, rad * 2, force: true);
      mapHits.dots.add((x, y, q));
    }

    final chosen = c.chosen;
    if (chosen != null) {
      final x = sx(chosen.x), y = sy(chosen.y);
      dot(x, y, 15, const Color(0x2A153351), const Color(0xFF132A43), 1.7);
      dot(x, y, 7.5, c.valid(chosen) ? chosen.line.color : const Color(0xFF54667A), const Color(0xFFFFFFFF), 3);
    }

    if (!c.labels) return;
    const minZoom = {'S': .009, 'M': .033, 'X': .017, 'L': .029, 'C': .018, 'T': .072, 'B': .052};
    final printed = <String, List<Offset>>{};
    for (final q in [?chosen, ...pool]) {
      final x = sx(q.x), y = sy(q.y);
      final main = q.term || q.transfer || q == chosen;
      if (x < 0 || x > width || y < 0 || y > height || !showDot(q)) continue;
      if (q.key != detail && !main && !isolated && zoom < minZoom[q.mode]! && n > 15) continue;
      if (q.key != detail && !main && wide && !isolated && q.mode != 'S') continue;
      final tag = c.valid(q) && q.term && !isolated && (zoom > .014 || q.mode == 'X');
      jobs.add(stationJob(q, main, tag, near, wide, isolated, printed));
    }
  }

  LabelJob stationJob(
    Station q,
    bool main,
    bool tag,
    bool near,
    bool wide,
    bool isolated,
    Map<String, List<Offset>> printed,
  ) {
    return LabelJob('s${q.id}', main, (prefer) {
      final x = sx(q.x), y = sy(q.y);
      final prev = printed[q.name];
      if (prev != null && prev.any((p) => (p - Offset(x, y)).distance < (near ? 110 : 185))) return -1;
      var txt = q.name + (q.doubt ? ' *' : '');
      final fs = main
          ? (near
                ? 14.0
                : wide
                ? 11.5
                : 12.5)
          : (near ? 12.0 : 11.0);
      if (!near && !isolated && txt.contains('/')) txt = txt.split('/')[0].trim();
      if (zoom < .06 && txt.length > 23) {
        txt = txt
            .replaceAll('Ciudad Universitaria - Estadio C.U.', 'Estadio C.U.')
            .replaceAll('Terminal de Pasajeros · AIFA', 'AIFA')
            .replaceAll('Constitución de Apatzingán', 'Const. de Apatzingán');
      }
      final label = c.cache.text(
        txt,
        fs,
        main ? labelInk : const Color(0xFF263B4E),
        bold: main,
        halo: const Color(0xFFFFFFFF),
        haloWidth: main ? 4 : 3.5,
      );
      final tw = tag ? q.line.code.length * 6.4 + 11 : 0.0;
      final w = label.width + tw, h = fs + 4;
      final dx = w / 2 + (near ? 12 : 8), dy = h / 2 + (near ? 12 : 8);
      final spots = [(dx, 0.0), (-dx, 0.0), (0.0, -dy), (0.0, dy), (dx, -dy), (-dx, dy), (dx, dy), (-dx, -dy)];
      final order = prefer != null ? [prefer] : (x < width * .49 ? _leftFirst : _rightFirst);
      for (final i in order) {
        final (ox, oy) = spots[i];
        final u = x + ox, v = y + oy;
        if (!occ.take(u - w / 2 - 3, v - h / 2 - 1, w + 6, h + 2)) continue;
        if (tag) {
          final r = RRect.fromRectAndRadius(Rect.fromLTWH(u - w / 2, v - 8, tw - 4, 16), const Radius.circular(4));
          canvas.drawRRect(r, Paint()..color = q.line.color);
          canvas.drawRRect(
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.1
              ..color = const Color(0xFFFFFFFF),
          );
          c.cache
              .text(q.line.code, 10, q.line.onColor, bold: true)
              .paintCentered(canvas, u - w / 2 + (tw - 4) / 2, v + .6);
        }
        label.paintCentered(canvas, u + tw / 2, v + .6);
        (printed[q.name] ??= []).add(Offset(x, y));
        mapHits.texts.add((Rect.fromLTWH(u - w / 2, v - h / 2, w, h), q));
        return i;
      }
      return -1;
    });
  }
}
