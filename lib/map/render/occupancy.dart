import 'package:flutter/material.dart';

class Occupancy {
  Occupancy(this.w, this.h);
  final double w, h;
  final _cells = <int, List<Rect>>{};

  bool take(double x, double y, double rw, double rh, {bool force = false}) {
    if (!force && (x < 4 || y < 4 || x + rw > w - 4 || y + rh > h - 4)) return false;
    final rect = Rect.fromLTWH(x, y, rw, rh);
    final lists = <List<Rect>>[];
    for (var i = (x / 60).floor(); i <= ((x + rw) / 60).floor(); i++) {
      for (var j = (y / 35).floor(); j <= ((y + rh) / 35).floor(); j++) {
        final cell = _cells.putIfAbsent((i + 100) * 10000 + (j + 100), () => []);
        if (!force && cell.any((a) => a.overlaps(rect))) return false;
        lists.add(cell);
      }
    }
    for (final l in lists) {
      l.add(rect);
    }
    return true;
  }
}
