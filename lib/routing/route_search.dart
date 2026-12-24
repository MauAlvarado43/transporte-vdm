import 'dart:ui';

import 'package:collection/collection.dart';

import '../data/transit/station.dart';
import '../data/transit/transit_line.dart';
import 'graph_edge.dart';
import 'legs.dart';
import 'place.dart';
import 'route_plan.dart';
import 'transit_graph.dart';
import 'transit_router.dart';

/// One Dijkstra run from a virtual origin to a virtual destination. Costs are minutes plus
/// [transferPenalty] per transfer; walking is weighted by [walkWeight]. The reported plan
/// uses real minutes, not weighted costs.
RoutePlan? searchRoute(
  TransitGraph graph,
  Place from,
  Place to,
  List<(Station, double)> access,
  List<(Station, double)> egress,
  double direct, {
  double transferPenalty = 4,
  double walkWeight = 1.5,
  Set<String> banned = const {},
  Set<String> noBoard = const {},
}) {
  final n = graph.net.stations.length;
  final sink = n;
  final dist = List.filled(n + 1, double.infinity);
  final prev = List<GraphEdge?>.filled(n + 1, null);
  final prevNode = List.filled(n + 1, -1);
  final egressCost = {for (final (q, d) in egress) q.id: d};
  final queue = PriorityQueue<(double, int)>((a, b) => a.$1.compareTo(b.$1));

  // Virtual origin (-1): walk to each nearby station and wait there.
  for (final (q, d) in access) {
    if (banned.contains(q.key) || noBoard.contains(q.search)) continue;
    final e = GraphEdge(q.id, TransitGraph.walkMinutes(d), TransitGraph.waitFor(q.line), 0);
    final cost = e.walk * walkWeight + e.wait;
    if (cost < dist[q.id]) {
      dist[q.id] = cost;
      prev[q.id] = e;
      prevNode[q.id] = -1;
      queue.add((cost, q.id));
    }
  }
  // Walking straight to the destination.
  final walkAll = TransitGraph.walkMinutes(direct);
  dist[sink] = direct * TransitGraph.walkDetour <= 3000 ? walkAll * walkWeight : double.infinity;

  while (queue.isNotEmpty) {
    final (d, u) = queue.removeFirst();
    if (d > dist[u] || u == sink) continue;
    final out = egressCost[u];
    if (out != null) {
      final c = d + TransitGraph.walkMinutes(out) * walkWeight;
      if (c < dist[sink]) {
        dist[sink] = c;
        prev[sink] = GraphEdge(sink, TransitGraph.walkMinutes(out), 0, 0);
        prevNode[sink] = u;
      }
    }
    for (final e in graph.edges[u]) {
      final target = graph.net.stations[e.to];
      if (banned.contains(target.key)) continue;
      final c = d + e.walk * walkWeight + e.wait + e.ride + (e.isRide ? 0 : transferPenalty);
      if (c < dist[e.to]) {
        dist[e.to] = c;
        prev[e.to] = e;
        prevNode[e.to] = u;
        queue.add((c, e.to));
      }
    }
  }
  if (prevNode[sink] < 0) {
    return direct * TransitGraph.walkDetour <= 3000 ? TransitRouter.walkingPlan(from.pos, to.pos, direct) : null;
  }

  // Rebuild the edge chain.
  final chain = <(int, GraphEdge)>[];
  var v = sink;
  while (v != -1) {
    chain.add((v, prev[v]!));
    v = prevNode[v];
  }
  final steps = chain.reversed.toList();

  final legs = <Leg>[];
  Offset posOf(int id) => id == sink ? to.pos : Offset(graph.net.stations[id].x, graph.net.stations[id].y);
  var here = from.pos;
  var pendingWait = 0.0;
  List<Station>? stops;
  TransitLine? line;
  GraphEdge? firstRide;
  var ride = 0.0;

  void closeRide() {
    if (stops == null) return;
    final t = line!.trips[firstRide!.trip];
    final head = firstRide!.forward ? t.stations.last.name : t.stations.first.name;
    legs.add(RideLeg(line!, stops!, head, ride, pendingWait));
    stops = null;
    line = null;
    firstRide = null;
    ride = 0;
    pendingWait = 0;
  }

  for (var i = 0; i < steps.length; i++) {
    final (node, e) = steps[i];
    if (e.isRide) {
      final fromId = i > 0 ? steps[i - 1].$1 : -1;
      if (stops == null) {
        stops = [graph.net.stations[fromId]];
        line = e.line;
        firstRide = e;
      }
      stops!.add(graph.net.stations[node]);
      ride += e.ride;
      here = posOf(node);
      continue;
    }
    closeRide();
    final target = posOf(node);
    final meters = (target - here).distance * TransitGraph.walkDetour;
    final st = node == sink ? null : graph.net.stations[node];
    final sameStation =
        st != null &&
        meters < 600 &&
        (legs.isEmpty
            ? from.station?.name == st.name
            : legs.last is RideLeg && (legs.last as RideLeg).alight.name == st.name);
    if (meters > 30 || (sameStation && legs.isNotEmpty)) {
      legs.add(WalkLeg(here, target, meters, e.walk, toStation: st, transfer: sameStation));
    }
    pendingWait = e.wait;
    here = target;
  }
  closeRide();
  return RoutePlan(legs);
}
