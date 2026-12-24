import 'dart:math' as math;

import '../../core/text_normalize.dart';
import 'transit_line.dart';

class Station {
  Station(this.id, this.name, this.x, this.y, this.line) : search = normalizeText(name);

  final int id;
  final String name;
  final double x, y;
  final TransitLine line;
  final String search;
  bool term = false;
  bool transfer = false;
  int rank = 0;
  final List<int> trips = [];

  String get key => line.key;
  String get mode => line.mode;

  /// Opening not confirmed.
  bool get doubt => line.key == 'T11' && const {'Teotongo', 'La Virgen', 'Xico'}.contains(name);

  String get coords => '${(19.45 - y / 110700).toStringAsFixed(5)}, ${(x / 105000 - 99.1).toStringAsFixed(5)}';

  double distanceTo(Station o) => math.sqrt(math.pow(x - o.x, 2) + math.pow(y - o.y, 2));
}
