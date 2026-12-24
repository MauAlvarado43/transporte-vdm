import 'dart:typed_data';

/// Spatial index of streets per class: cell -> indices into [BaseMap.roads].
class RoadGrid {
  RoadGrid(this.size, this.cells);

  final double size;
  final Map<int, Int32List> cells;

  static int cellKey(int i, int j) => (i + 1000) * 4096 + (j + 1000);
}
