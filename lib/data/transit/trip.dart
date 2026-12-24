import 'dart:typed_data';

import 'station.dart';

class Trip {
  Trip(this.index, this.variant, this.stations, this.paths);

  final int index;
  final String? variant;
  final List<Station> stations;

  /// Trip polylines in map coordinates: [x0, y0, x1, y1, …].
  final List<Float32List> paths;

  String get way {
    final first = stations.first.name, last = stations.last.name;
    return (variant != null ? '$variant · ' : '') + (first == last ? 'Circuito desde $first' : '$first → $last');
  }
}
