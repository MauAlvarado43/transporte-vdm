import 'dart:math' as math;
import 'dart:ui';

import '../data/transit/network.dart';
import '../data/transit/station.dart';
import 'legs.dart';
import 'place.dart';
import 'route_plan.dart';
import 'route_search.dart';
import 'transit_graph.dart';

/// Plans trips on the network and offers a few distinct, useful options.
class TransitRouter {
  TransitRouter(Network net) : graph = TransitGraph(net);

  final TransitGraph graph;
  Network get net => graph.net;

  List<(Station, double)> _near(Offset p, Station? exact) {
    if (exact != null) {
      // From a station: that one plus those within walking distance.
      return [
        (exact, 0),
        for (final q in net.stations)
          if (q != exact && (Offset(q.x, q.y) - p).distance <= TransitGraph.transferRadius)
            (q, (Offset(q.x, q.y) - p).distance),
      ];
    }
    final all = [for (final q in net.stations) (q, (Offset(q.x, q.y) - p).distance)]
      ..sort((a, b) => a.$2.compareTo(b.$2));
    final within = all.where((e) => e.$2 <= TransitGraph.accessRadius).toList();
    return within.length >= 3 ? within : all.take(6).toList();
  }

  /// Up to [count] distinct options, best first.
  List<RoutePlan> plan(Place from, Place to, {int count = 3}) {
    if (from.station != null && from.station == to.station) return const [];
    final access = _near(from.pos, from.station);
    final egress = _near(to.pos, to.station);
    final direct = (from.pos - to.pos).distance;

    final found = <String, RoutePlan>{};
    void add(RoutePlan? p) {
      if (p != null) found.putIfAbsent(p.signature, () => p);
    }

    // Profiles: balanced, fewer transfers and less walking.
    const profiles = [(4.0, 1.5), (12.0, 1.5), (3.0, 3.0)];
    for (final (penalty, walk) in profiles) {
      add(searchRoute(graph, from, to, access, egress, direct, transferPenalty: penalty, walkWeight: walk));
    }
    // Alternatives: each option found spawns more by banning, one at a time, each line
    // it uses or its first boarding station. Bans accumulate (up to a search budget),
    // so combinations that a single search would never pick still show up.
    final pending = <(Set<String>, Set<String>, RoutePlan)>[for (final p in found.values) (const {}, const {}, p)];
    var searches = 0;
    while (pending.isNotEmpty && searches < 28) {
      final (lines, boards, p) = pending.removeAt(0);
      final first = p.rides.firstOrNull;
      final children = [
        for (final r in p.rides) ({...lines, r.line.key}, boards),
        if (first != null) (lines, {...boards, first.board.search}),
      ];
      for (final (l, b) in children) {
        if (searches >= 28) break;
        searches++;
        final alt = searchRoute(
          graph,
          from,
          to,
          access,
          egress,
          direct,
          banned: l,
          noBoard: b,
          walkWeight: b.isEmpty ? 1.5 : 2.5,
        );
        if (alt != null && !found.containsKey(alt.signature)) {
          found[alt.signature] = alt;
          pending.add((l, b, alt));
        }
      }
    }
    if (direct * TransitGraph.walkDetour <= 2500) add(walkingPlan(from.pos, to.pos, direct));

    // Sort by perceived cost: time plus a penalty per transfer and per meter walked.
    double score(RoutePlan p) => p.minutes + p.transfers * 3 + p.walkMeters / 250;
    final plans = found.values.toList()..sort((a, b) => score(a).compareTo(score(b)));
    if (plans.isEmpty) return plans;
    final fastest = plans.map((p) => p.minutes).reduce(math.min);
    final kept = <RoutePlan>[];
    final corridors = <String>{};
    for (final p in plans) {
      if (p.minutes > fastest * 1.5 + 8) continue;
      // The same stretch on another line (e.g. two trolleybuses on one street) merges into the kept option.
      final exact = p.rides.map((r) => '${r.line.mode}:${r.board.search}>${r.alight.search}').join('|');
      final twin = kept.where(
        (q) => q.rides.map((r) => '${r.line.mode}:${r.board.search}>${r.alight.search}').join('|') == exact,
      );
      if (twin.isNotEmpty && exact.isNotEmpty) {
        final q = twin.first.rides.toList(), mine = p.rides.toList();
        for (var i = 0; i < q.length; i++) {
          if (mine[i].line != q[i].line && !q[i].also.contains(mine[i].line)) q[i].also.add(mine[i].line);
        }
        continue;
      }
      // Variants that only change where you board: keep the best one.
      final corridor = '${p.rides.map((r) => r.alight.search).join('|')}#${p.rides.lastOrNull?.line.key ?? 'pie'}';
      if (!corridors.add(corridor)) continue;
      // Drop options that are clearly worse in every way than one already kept.
      final worse = kept.any(
        (q) => q.minutes + 15 < p.minutes && q.transfers <= p.transfers && q.walkMeters <= p.walkMeters + 200,
      );
      if (!worse) kept.add(p);
      if (kept.length == count) break;
    }
    return kept;
  }

  static RoutePlan walkingPlan(Offset a, Offset b, double d) =>
      RoutePlan([WalkLeg(a, b, d * TransitGraph.walkDetour, TransitGraph.walkMinutes(d))]);
}
