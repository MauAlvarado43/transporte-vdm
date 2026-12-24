import 'dart:math' as math;

import '../data/transit/network.dart';
import '../data/transit/station.dart';
import '../data/transit/transit_line.dart';
import 'graph_edge.dart';

/// Station graph: ride edges along each trip and walking transfers between nearby lines.
/// No timetables: travel time comes from distance, each system's commercial speed and an
/// average boarding wait.
class TransitGraph {
  TransitGraph(this.net) {
    _build();
  }

  final Network net;

  static const walkSpeed = 75.0; // m/min (4.5 km/h)
  static const walkDetour = 1.3; // las calles no van en línea recta
  static const accessRadius = 1200.0;
  static const transferRadius = 350.0;

  // Commercial speed in m/min and average wait in minutes.
  static const _speed = {'M': 580.0, 'S': 830.0, 'L': 370.0, 'B': 330.0, 'X': 350.0, 'T': 240.0, 'C': 290.0};
  static const _wait = {'M': 3.0, 'S': 7.0, 'L': 5.0, 'B': 4.0, 'X': 5.0, 'T': 7.0, 'C': 2.0};

  late final List<List<GraphEdge>> edges;

  static double walkMinutes(double meters) => meters * walkDetour / walkSpeed;
  static double waitFor(TransitLine l) => _wait[l.mode]!;

  void _build() {
    final n = net.stations.length;
    edges = List.generate(n, (_) => <GraphEdge>[]);
    for (final l in net.lines) {
      final both = l.trips.length == 1;
      for (final t in l.trips) {
        for (var j = 0; j + 1 < t.stations.length; j++) {
          final a = t.stations[j], b = t.stations[j + 1];
          if (a == b) continue;
          final ride = a.distanceTo(b) * 1.15 / _speed[l.mode]! + 0.4;
          edges[a.id].add(GraphEdge(b.id, 0, 0, ride, line: l, trip: t.index));
          if (both) edges[b.id].add(GraphEdge(a.id, 0, 0, ride, line: l, trip: t.index, forward: false));
        }
      }
    }
    // Walking transfers between different lines.
    const cell = 400.0;
    final grid = <int, List<Station>>{};
    int key(double x, double y) => ((x / cell).floor() + 1000) * 4096 + (y / cell).floor() + 1000;
    for (final q in net.stations) {
      (grid[key(q.x, q.y)] ??= []).add(q);
    }
    for (final a in net.stations) {
      final ci = (a.x / cell).floor(), cj = (a.y / cell).floor();
      for (var i = ci - 1; i <= ci + 1; i++) {
        for (var j = cj - 1; j <= cj + 1; j++) {
          for (final b in grid[(i + 1000) * 4096 + j + 1000] ?? const <Station>[]) {
            if (b.line == a.line) continue;
            final d = a.distanceTo(b);
            final sameStation = a.transfer && b.transfer && a.name == b.name;
            if (d > TransitGraph.transferRadius && !sameStation) continue;
            final walk = math.max(sameStation ? 3.0 : 1.5, TransitGraph.walkMinutes(d) + 1);
            edges[a.id].add(GraphEdge(b.id, walk, TransitGraph.waitFor(b.line), 0));
          }
        }
      }
      // Long Metro transfers (same name, more than 400 m apart).
      if (a.transfer) {
        for (final b in net.clusters[a.name]!) {
          if (b == a || a.distanceTo(b) <= cell) continue;
          edges[a.id].add(
            GraphEdge(
              b.id,
              math.max(3.0, TransitGraph.walkMinutes(a.distanceTo(b)) + 1),
              TransitGraph.waitFor(b.line),
              0,
            ),
          );
        }
      }
    }
  }
}
