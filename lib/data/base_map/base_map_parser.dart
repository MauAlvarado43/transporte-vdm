import 'dart:convert';
import 'dart:typed_data';

import 'base_map.dart';
import 'geo_set.dart';
import 'road_grid.dart';

BaseMap parseBaseMap((ByteData, String) args) {
  final (bd, labelsJson) = args;
  var o = 8;
  GeoSet readSet() {
    final n = bd.getUint32(o, Endian.little);
    o += 4;
    final cls = Int32List(n), name = Int32List(n), start = Int32List(n), len = Int32List(n);
    for (var i = 0; i < n; i++) {
      cls[i] = bd.getInt32(o, Endian.little);
      name[i] = bd.getInt32(o + 4, Endian.little);
      start[i] = bd.getInt32(o + 8, Endian.little);
      len[i] = bd.getInt32(o + 12, Endian.little);
      o += 16;
    }
    final total = bd.getUint32(o, Endian.little);
    o += 4;
    final coords = Float32List(total);
    for (var i = 0; i < total; i++) {
      coords[i] = bd.getInt32(o, Endian.little).toDouble();
      o += 4;
    }
    return GeoSet(cls, name, start, len, coords);
  }

  final land = readSet(), borders = readSet(), roads = readSet();

  final buckets = List.generate(6, (_) => <int, List<int>>{});
  for (var i = 0; i < roads.length; i++) {
    final c = roads.cls[i];
    final size = BaseMap.gridSizes[c];
    final b = i * 4;
    final i0 = (roads.box[b] / size).floor(), i1 = (roads.box[b + 2] / size).floor();
    final j0 = (roads.box[b + 1] / size).floor(), j1 = (roads.box[b + 3] / size).floor();
    for (var x = i0; x <= i1; x++) {
      for (var y = j0; y <= j1; y++) {
        (buckets[c][RoadGrid.cellKey(x, y)] ??= []).add(i);
      }
    }
  }
  final grids = [
    for (var c = 0; c < 6; c++)
      RoadGrid(BaseMap.gridSizes[c], {for (final e in buckets[c].entries) e.key: Int32List.fromList(e.value)}),
  ];

  final json = jsonDecode(labelsJson) as Map<String, dynamic>;
  final landRows = json['land'] as List;
  final landSize = Float32List(landRows.length), landLabel = Float32List(landRows.length * 2);
  for (var i = 0; i < landRows.length; i++) {
    landSize[i] = (landRows[i][0] as num).toDouble();
    landLabel[i * 2] = (landRows[i][1] as num).toDouble();
    landLabel[i * 2 + 1] = (landRows[i][2] as num).toDouble();
  }
  return BaseMap(
    land: land,
    borders: borders,
    roads: roads,
    grids: grids,
    names: (json['names'] as List).cast<String>(),
    landSize: landSize,
    landLabel: landLabel,
    places: [
      for (final p in json['places'] as List)
        (kind: p[0] as String, name: p[1] as String, x: (p[2] as num).toDouble(), y: (p[3] as num).toDouble()),
    ],
    adm: [
      for (final p in json['adm'] as List)
        (name: p[0] as String, x: (p[1] as num).toDouble(), y: (p[2] as num).toDouble()),
    ],
  );
}
