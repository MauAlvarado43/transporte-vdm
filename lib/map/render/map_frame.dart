import 'package:flutter/material.dart';

import '../../data/transit/station.dart';
import '../../state/app_controller.dart';
import 'label_job.dart';
import 'layers/base_labels.dart';
import 'layers/base_layer.dart';
import 'layers/label_placement.dart';
import 'layers/route_layer.dart';
import 'layers/station_layer.dart';
import 'layers/transit_layer.dart';
import 'map_hits.dart';
import 'occupancy.dart';

/// One paint pass. Layers are extensions on this class, each in its own file.
class MapFrame {
  MapFrame(this.c, this.canvas, this.size)
    : width = size.width,
      height = size.height,
      occ = Occupancy(size.width, size.height);

  final AppController c;
  final Canvas canvas;
  final Size size;
  final double width, height;
  final Occupancy occ;

  double get zoom => c.camera.zoom;
  double sx(double x) => c.camera.sx(x);
  double sy(double y) => c.camera.sy(y);

  Paint stroke(Color color, double px) => Paint()
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = px / zoom
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void run() {
    if (size.isEmpty) return;
    final base = c.streets ? c.base : null;
    canvas.drawRect(Offset.zero & size, Paint()..color = Color(base != null ? 0xFFEEF0EE : 0xFFF7F7F4));
    final view = c.camera.view;
    mapHits.dots.clear();
    mapHits.texts.clear();

    // Top area covered by the search bar.
    occ.take(0, 0, width, c.topInset, force: true);

    final roadLabels = <(String, int, int)>[];
    final parkLabels = <(String, double, double, int)>[];

    canvas.save();
    canvas.translate(width / 2 - c.camera.cx * zoom, height / 2 - c.camera.cy * zoom);
    canvas.scale(zoom);
    if (base != null) paintBase(base, view, roadLabels, parkLabels);
    final plan = c.activePlan;
    // With a route open, the network fades into the background and the route goes on top.
    if (plan != null) canvas.saveLayer(view.inflate(100 / zoom), Paint()..color = const Color(0x40000000));
    final shown = paintLines();
    if (plan != null) {
      canvas.restore();
      paintRoute(plan, view);
    }
    canvas.restore();

    final jobs = <LabelJob>[];
    paintStations(shown, jobs, plan);
    paintMarkers(plan);
    if (c.base != null) collectBaseLabels(c.base!, base != null, roadLabels, parkLabels, jobs);
    placeLabels(jobs);
  }

  void dot(double x, double y, double r, Color fill, [Color? stroke, double w = 0]) {
    canvas.drawCircle(Offset(x, y), r, Paint()..color = fill);
    if (stroke != null && w > 0) {
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..color = stroke,
      );
    }
  }

  bool onScreen(Station q, [double pad = 15]) {
    final x = sx(q.x), y = sy(q.y);
    return x > -pad && y > -pad && x < width + pad && y < height + pad;
  }

  bool inside(double wx, double wy) {
    final x = sx(wx), y = sy(wy);
    return x >= 0 && x <= width && y >= 0 && y <= height;
  }
}
