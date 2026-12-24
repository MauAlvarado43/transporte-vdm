import 'dart:math' as math;
import 'dart:ui';

import '../core/format.dart';
import 'legs.dart';
import 'ride_path.dart';

class RoutePlan {
  RoutePlan(this.legs)
    : minutes = legs.fold(0.0, (s, l) => s + l.minutes),
      transfers = math.max(0, legs.whereType<RideLeg>().length - 1),
      walkMeters = legs.whereType<WalkLeg>().fold(0.0, (s, l) => s + l.meters);

  final List<Leg> legs;
  final double minutes;
  final int transfers;
  final double walkMeters;

  Iterable<RideLeg> get rides => legs.whereType<RideLeg>();
  bool get walkOnly => rides.isEmpty;
  String get signature => rides.map((r) => '${r.line.key}:${r.board.id}>${r.alight.id}').join('|');

  /// Path per leg, for drawing (map coordinates).
  late final List<List<Offset>> paths = [
    for (final l in legs)
      switch (l) {
        WalkLeg w => [w.from, w.to],
        RideLeg r => ridePath(r),
      },
  ];

  Rect get bounds {
    final pts = paths.expand((p) => p);
    var l = double.infinity, t = l, r = -l, b = -l;
    for (final p in pts) {
      l = math.min(l, p.dx);
      t = math.min(t, p.dy);
      r = math.max(r, p.dx);
      b = math.max(b, p.dy);
    }
    return Rect.fromLTRB(l, t, r, b);
  }
}

extension RoutePlanFormat on RoutePlan {
  String get minutesLabel => formatMinutes(minutes);
}
