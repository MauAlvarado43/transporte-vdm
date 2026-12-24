import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Appends a dashed version of the polyline to [out], in map coordinates,
/// skipping segments outside [view].
void addDashed(Path out, Float32List c, int start, int len, double on, double off, Rect view) {
  final period = on + off;
  var pos = 0.0; // posición dentro del patrón
  var x0 = c[start], y0 = c[start + 1];
  final end = start + len;
  for (var j = start + 2; j < end; j += 2) {
    final x1 = c[j], y1 = c[j + 1];
    final dx = x1 - x0, dy = y1 - y0;
    final seg = Offset(dx, dy).distance;
    if (seg == 0) continue;
    final outside =
        (x0 < view.left && x1 < view.left) ||
        (x0 > view.right && x1 > view.right) ||
        (y0 < view.top && y1 < view.top) ||
        (y0 > view.bottom && y1 > view.bottom);
    if (outside) {
      pos = (pos + seg) % period;
    } else {
      var t = 0.0;
      while (t < seg) {
        final inDash = pos < on;
        final step = (inDash ? on - pos : period - pos).clamp(0.0, seg - t);
        if (inDash) {
          out.moveTo(x0 + dx * t / seg, y0 + dy * t / seg);
          out.lineTo(x0 + dx * (t + step) / seg, y0 + dy * (t + step) / seg);
        }
        t += step;
        pos = (pos + step) % period;
        if (step == 0) break;
      }
    }
    x0 = x1;
    y0 = y1;
  }
}
