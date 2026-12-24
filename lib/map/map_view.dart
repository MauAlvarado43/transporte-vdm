import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import 'render/map_hits.dart';
import 'render/map_painter.dart';

/// Interactive map: drag, pinch, double tap, tap on stations and long press on a point.
class TransitMapView extends StatefulWidget {
  const TransitMapView({super.key});

  @override
  State<TransitMapView> createState() => _TransitMapViewState();
}

class _TransitMapViewState extends State<TransitMapView> {
  double _lastScale = 1;
  bool _pinched = false;
  Offset? _lastTap;
  DateTime _lastTapAt = DateTime(0);

  @override
  Widget build(BuildContext context) {
    final c = AppScope.read(context);
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        if (c.camera.size != size) {
          final first = c.camera.size.isEmpty;
          c.camera.size = size;
          if (first) {
            WidgetsBinding.instance.addPostFrameCallback((_) => c.zone(c.area.isEmpty ? 'CDMX' : c.area));
          }
        }
        return Listener(
          onPointerSignal: (e) {
            if (e is PointerScrollEvent) {
              c.camera.stop();
              c.free();
              c.camera.zoomAt(math.exp(-e.scrollDelta.dy.clamp(-400, 400) * .0023), e.localPosition);
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: (d) {
              c.camera.stop();
              _lastScale = 1;
              _pinched = d.pointerCount > 1;
            },
            onScaleUpdate: (d) {
              if (d.pointerCount > 1) _pinched = true;
              if (d.focalPointDelta != Offset.zero || d.scale != _lastScale) c.free();
              c.camera.panBy(d.focalPointDelta);
              if (d.scale != _lastScale) {
                c.camera.zoomAt(d.scale / _lastScale, d.localFocalPoint);
                _lastScale = d.scale;
              }
            },
            onScaleEnd: (d) {
              if (!_pinched) c.camera.fling(d.velocity.pixelsPerSecond);
            },
            onLongPressStart: (d) {
              c.camera.stop();
              c.pickPoint(c.camera.toWorld(d.localPosition));
            },
            onTapUp: (d) {
              final p = d.localPosition;
              final now = DateTime.now();
              final isDouble =
                  _lastTap != null && now.difference(_lastTapAt).inMilliseconds < 300 && (p - _lastTap!).distance < 40;
              _lastTap = isDouble ? null : p;
              _lastTapAt = now;
              if (isDouble) {
                c.free();
                c.camera.stop();
                c.camera.zoomAt(1.75, p);
                return;
              }
              final q = mapHits.nearest(p, 22);
              if (q != null) {
                c.pick(q, fromMap: true);
              } else {
                c.tapEmpty();
              }
            },
            child: CustomPaint(painter: MapPainter(c), size: size),
          ),
        );
      },
    );
  }
}
