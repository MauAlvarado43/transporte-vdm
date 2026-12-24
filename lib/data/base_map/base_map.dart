import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'base_map_parser.dart';
import 'geo_set.dart';
import 'road_grid.dart';

typedef MapPlace = ({String kind, String name, double x, double y});

typedef AreaName = ({String name, double x, double y});

class BaseMap {
  BaseMap({
    required this.land,
    required this.borders,
    required this.roads,
    required this.grids,
    required this.names,
    required this.landSize,
    required this.landLabel,
    required this.places,
    required this.adm,
  });

  /// Parks (0), water (1) and other areas (2), largest first.
  final GeoSet land;

  /// Municipal (0) and state (1) borders.
  final GeoSet borders;

  /// Streets by class, 0 (motorways) to 5 (local).
  final GeoSet roads;
  final List<RoadGrid> grids;
  final List<String> names;
  final Float32List landSize;
  final Float32List landLabel;
  final List<MapPlace> places;
  final List<AreaName> adm;

  static const gridSizes = [7200.0, 7200.0, 7200.0, 3600.0, 1800.0, 1800.0];

  static Future<BaseMap> load() async {
    final bin = await rootBundle.load('assets/data/base.bin');
    final labels = await rootBundle.loadString('assets/data/labels.json');
    return compute(parseBaseMap, (bin, labels));
  }
}
