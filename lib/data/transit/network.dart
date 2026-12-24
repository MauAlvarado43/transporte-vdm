import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'station.dart';
import 'transit_line.dart';
import 'trip.dart';

class Network {
  Network._(this.modes, this.lines) : byKey = {for (final l in lines) l.key: l};

  /// Systems in display order: key -> name.
  final Map<String, String> modes;
  final List<TransitLine> lines;
  final Map<String, TransitLine> byKey;
  final List<Station> stations = [];

  /// Metro stations grouped by name (for transfers).
  final Map<String, List<Station>> clusters = {};

  /// Stations sorted by importance, for label drawing.
  late final List<Station> priority;
  late final Rect bounds;

  List<TransitLine> group(String mode) => lines.where((l) => l.mode == mode).toList();

  static Network parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final modes = (json['modes'] as Map).cast<String, String>();
    final lines = <TransitLine>[];
    for (final raw in json['lines'] as List) {
      lines.add(
        TransitLine(
          key: raw['k'],
          mode: raw['m'],
          title: raw['title'],
          code: raw['code'],
          short: raw['short'],
          ends: raw['ends'],
          color: Color(int.parse('ff${raw['color']}', radix: 16)),
          onColor: raw['darkText'] == true ? const Color(0xFF14233A) : const Color(0xFFFFFFFF),
        ),
      );
    }
    final net = Network._(modes, lines);
    final lookup = <String, Station>{};
    final rawLines = json['lines'] as List;
    for (var li = 0; li < lines.length; li++) {
      final line = lines[li];
      final trips = rawLines[li]['trips'] as List;
      for (var i = 0; i < trips.length; i++) {
        final t = trips[i];
        final s = t['s'] as List;
        final stops = <Station>[];
        for (var j = 0; j < s.length; j++) {
          final n = s[j][0] as String;
          final x = (s[j][1] as num).toDouble(), y = (s[j][2] as num).toDouble();
          final id = '${line.key}|$n|$x|$y';
          var q = lookup[id];
          if (q == null) {
            q = Station(net.stations.length, n, x, y, line);
            lookup[id] = q;
            net.stations.add(q);
            if (line.mode == 'M') (net.clusters[n] ??= []).add(q);
          }
          q.term = q.term || j == 0 || j == s.length - 1;
          if (!q.trips.contains(i)) q.trips.add(i);
          stops.add(q);
        }
        final paths = [
          for (final p in t['p'] as List) Float32List.fromList([for (final v in p as List) (v as num).toDouble()]),
        ];
        line.trips.add(Trip(i, t['v'] as String?, stops, paths));
      }
    }
    const modeRank = {'S': 38, 'M': 36, 'X': 28, 'C': 32, 'L': 26, 'B': 19, 'T': 10};
    for (final q in net.stations) {
      q.transfer = q.mode == 'M' && net.clusters[q.name]!.length > 1;
      q.rank = (q.term ? 80 : 0) + (q.transfer ? 65 : 0) + modeRank[q.mode]! + (q.key == 'T11' ? 8 : 0);
    }
    net.priority = [...net.stations]
      ..sort((a, b) {
        final r = b.rank - a.rank;
        return r != 0 ? r : (a.id % 11 - b.id % 11 != 0 ? a.id % 11 - b.id % 11 : a.id - b.id);
      });
    net.bounds = boundsOf(net.stations);
    return net;
  }

  static Rect boundsOf(Iterable<Station> s) {
    var l = double.infinity, t = l, r = -l, b = -l;
    for (final q in s) {
      l = math.min(l, q.x);
      t = math.min(t, q.y);
      r = math.max(r, q.x);
      b = math.max(b, q.y);
    }
    return Rect.fromLTRB(l, t, r, b);
  }
}
