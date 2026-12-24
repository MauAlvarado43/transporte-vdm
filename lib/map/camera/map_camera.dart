import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'camera_motion.dart';

/// Map viewport: center (cx, cy) in map coordinates and scale in px per unit.
class MapCamera extends ChangeNotifier {
  double cx = -1500, cy = 5800, zoom = 0.012;
  Size size = Size.zero;

  static const minZoom = 0.004, maxZoom = 2.2;

  Ticker? _ticker;
  CameraMotion? _motion;

  /// Called when the user moves the map with gestures.
  VoidCallback? onUserMove;

  void attach(TickerProvider vsync) {
    _ticker?.dispose();
    _ticker = vsync.createTicker(_tick);
  }

  double sx(double x) => (x - cx) * zoom + size.width / 2;
  double sy(double y) => (y - cy) * zoom + size.height / 2;
  Offset toWorld(Offset p) => Offset((p.dx - size.width / 2) / zoom + cx, (p.dy - size.height / 2) / zoom + cy);

  Rect get view => Rect.fromLTRB(
    cx - size.width / 2 / zoom,
    cy - size.height / 2 / zoom,
    cx + size.width / 2 / zoom,
    cy + size.height / 2 / zoom,
  );

  void stop() {
    _motion = null;
    _ticker?.stop();
  }

  void panBy(Offset delta) {
    cx -= delta.dx / zoom;
    cy -= delta.dy / zoom;
    notifyListeners();
  }

  void zoomAt(double f, Offset focal) {
    final prev = zoom;
    zoom = (zoom * f).clamp(minZoom, maxZoom);
    cx += (focal.dx - size.width / 2) * (1 / prev - 1 / zoom);
    cy += (focal.dy - size.height / 2) * (1 / prev - 1 / zoom);
    notifyListeners();
  }

  /// Fits [r] in the free area between [top] and [bottom] (px covered by the UI).
  void fit(Rect r, {double top = 0, double bottom = 0, bool animate = true}) {
    final w = size.width, h = size.height;
    final availW = math.max(80.0, w - 56);
    final availH = math.max(80.0, h - top - bottom - 56);
    final z = math.min(availW / math.max(1, r.width), availH / math.max(1, r.height)).clamp(minZoom, 0.45).toDouble();
    _go(r.center.dx, r.center.dy, z, top, bottom, animate);
  }

  /// Centers a point in the unobstructed area.
  void focus(Offset p, {double minZoom = 0.34, double top = 0, double bottom = 0}) {
    _go(p.dx, p.dy, math.max(minZoom, zoom), top, bottom, true);
  }

  void _go(double x, double y, double z, double top, double bottom, bool animate) {
    final freeCenter = top + (size.height - top - bottom) / 2;
    final ty = y - (freeCenter - size.height / 2) / z;
    if (!animate || size.isEmpty || _ticker == null) {
      stop();
      cx = x;
      cy = ty;
      zoom = z;
      notifyListeners();
      return;
    }
    _motion = CameraMotion.to(this, x, ty, z);
    _restart();
  }

  void fling(Offset velocity) {
    if (velocity.distance < 150) return;
    _motion = CameraMotion.fling(velocity);
    _restart();
  }

  void _restart() {
    _ticker!
      ..stop()
      ..start();
  }

  void _tick(Duration elapsed) {
    final m = _motion;
    if (m == null) {
      _ticker?.stop();
      return;
    }
    final t = elapsed.inMicroseconds / 1e6;
    if (m.fling) {
      final dt = t - m.last;
      m.last = t;
      final decay = math.exp(-4.2 * dt);
      m.velocity *= decay;
      panBy(m.velocity * dt);
      if (m.velocity.distance < 20) stop();
      return;
    }
    final p = (t / m.duration).clamp(0.0, 1.0);
    final e = Curves.easeInOutCubic.transform(p);
    cx = lerpDouble(m.fromX, m.toX, e)!;
    cy = lerpDouble(m.fromY, m.toY, e)!;
    zoom = math.exp(lerpDouble(math.log(m.fromZ), math.log(m.toZ), e)!);
    notifyListeners();
    if (p >= 1) stop();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}
