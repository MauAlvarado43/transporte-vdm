import 'package:flutter/material.dart';

import '../core/text_normalize.dart';
import '../data/base_map/base_map.dart';
import '../data/transit/station.dart';
import '../routing/place.dart';
import 'app_state.dart';
import 'search_results.dart';

/// Search over stations, lines, areas and neighborhoods.
mixin PlaceSearch on AppStateBase {
  SearchResults search(String query) {
    final val = normalizeText(query)
        .replaceAll('santa martha', 'santa marta')
        .replaceAll('taxquena', 'tasquena')
        .replaceAll('tren suburbano', 'suburbano')
        .replaceAll('estadio banorte', 'estadio azteca');
    if (val.isEmpty) return SearchResults(const [], const [], const []);
    final lines = net.lines.where((l) {
      final n = l.key.substring(1), mode = net.modes[l.mode]!;
      final cands = [
        l.title,
        l.code,
        '$mode $n',
        'linea $n $mode',
        l.key == 'S2'
            ? 'tren felipe angeles aifa'
            : l.key == 'S1'
            ? 'tren suburbano cuautitlan'
            : '',
        '$mode linea $n',
        'linea $n',
        l.ends,
      ];
      return cands.any((c) => normalizeText(c).contains(val));
    }).toList();
    int score(Station q) => q.search == val
        ? 3
        : q.search.startsWith(val)
        ? 2
        : q.search.contains(val)
        ? 1
        : 0;
    final ranked = <(Station, int, int)>[];
    for (var i = 0; i < net.priority.length; i++) {
      final q = net.priority[i];
      final s = score(q);
      if (s > 0) ranked.add((q, s, i));
    }
    ranked.sort((a, b) {
      final d = b.$2 - a.$2;
      if (d != 0) return d;
      final v = (valid(b.$1) ? 1 : 0) - (valid(a.$1) ? 1 : 0);
      if (v != 0) return v;
      return a.$3 - b.$3;
    });
    final seen = <String>{};
    final stations = <Station>[];
    for (final (q, _, _) in ranked) {
      if (seen.add(q.key + q.search)) stations.add(q);
      if (stations.length >= 45) break;
    }
    final areas = (base?.adm ?? const <AreaName>[]).where((a) => normalizeText(a.name).contains(val)).take(5).toList();
    return SearchResults(stations, lines, areas);
  }

  /// Stations, neighborhoods and municipalities to pick an origin or destination.
  List<Place> searchPlaces(String query) {
    final val = normalizeText(query);
    if (val.isEmpty) return const [];
    final out = <Place>[];
    final r = search(query);
    final seen = <String>{};
    for (final q in r.stations) {
      if (seen.add(q.search)) out.add(stationPlace(q));
      if (out.length >= 12) break;
    }
    final b = base;
    if (b != null) {
      final hits = <(int, Place)>[];
      for (final p in b.places) {
        final n = normalizeText(p.name);
        final score = n == val
            ? 0
            : n.startsWith(val)
            ? 1
            : n.contains(val)
            ? 2
            : -1;
        if (score < 0) continue;
        hits.add((
          score,
          Place(label: p.name, detail: _placeKinds[p.kind] ?? 'Lugar', pos: Offset(p.x, p.y), kind: PlaceKind.area),
        ));
      }
      hits.sort((a, b) => a.$1.compareTo(b.$1));
      out.addAll(hits.take(15).map((h) => h.$2));
      for (final a in r.areas) {
        out.add(Place(label: a.name, detail: 'Municipio o alcaldía', pos: Offset(a.x, a.y), kind: PlaceKind.area));
      }
    }
    return out;
  }

  Place stationPlace(Station q) {
    final lines = _linesAt(q).map((s) => s.line.code).join(', ');
    return Place(label: q.name, detail: lines, pos: Offset(q.x, q.y), station: q, kind: PlaceKind.station);
  }

  /// Stations with the same name within 500 m (one station served by several lines).
  List<Station> _linesAt(Station q) {
    final out = <Station>[];
    for (final p in net.stations) {
      if (p.search == q.search && p.distanceTo(q) < 500 && !out.any((o) => o.key == p.key)) out.add(p);
    }
    return out;
  }

  static const _placeKinds = {
    'neighbourhood': 'Colonia',
    'suburb': 'Colonia',
    'village': 'Pueblo',
    'town': 'Localidad',
    'city': 'Ciudad',
  };

  /// Name of the closest neighborhood or place to [p], if one is within 1.5 km.
  String? placeNameNear(Offset p) {
    final b = base;
    if (b == null) return null;
    String? best;
    var bd = 1500.0;
    for (final q in b.places) {
      final d = (Offset(q.x, q.y) - p).distance;
      if (d < bd) {
        bd = d;
        best = q.name;
      }
    }
    return best;
  }

  Place pointPlace(Offset p) {
    final near = placeNameNear(p);
    return Place(label: near != null ? 'Punto en $near' : 'Punto en el mapa', pos: p, kind: PlaceKind.point);
  }
}
