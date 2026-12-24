import 'package:flutter/material.dart';

import 'map_camera.dart';

class CameraMotion {
  CameraMotion.to(MapCamera c, this.toX, this.toY, this.toZ)
    : fling = false,
      fromX = c.cx,
      fromY = c.cy,
      fromZ = c.zoom,
      velocity = Offset.zero,
      duration = 0.45;

  CameraMotion.fling(this.velocity)
    : fling = true,
      fromX = 0,
      fromY = 0,
      fromZ = 1,
      toX = 0,
      toY = 0,
      toZ = 1,
      duration = 0;

  final bool fling;
  final double fromX, fromY, fromZ, toX, toY, toZ, duration;
  Offset velocity;
  double last = 0;
}
