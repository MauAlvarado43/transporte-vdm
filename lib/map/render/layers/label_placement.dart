import '../label_job.dart';
import '../map_frame.dart';

/// Places label jobs without overlaps and keeps them steady between frames.
extension LabelPlacement on MapFrame {
  /// Places labels in two passes: first those already visible (in the same
  /// slot) and the important ones; then new ones, only where there is room.
  void placeLabels(List<LabelJob> jobs) {
    final cache = c.cache;
    var prev = cache.placed;
    final ratio = cache.placedZoom == 0 ? 99.0 : zoom / cache.placedZoom;
    if (ratio > 1.6 || ratio < 1 / 1.6) {
      prev = const {};
      cache.placedZoom = zoom;
    }
    final next = <String, int>{};
    for (final j in jobs) {
      final had = prev[j.key];
      if (had == null && !j.important) continue;
      final r = j.place(had);
      if (r >= 0) next[j.key] = r;
    }
    for (final j in jobs) {
      if (next.containsKey(j.key)) continue;
      final r = j.place(null);
      if (r >= 0) next[j.key] = r;
    }
    cache.placed = next;
  }
}
