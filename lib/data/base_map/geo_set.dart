import 'dart:typed_data';

/// Polylines or polygons stored in one shared coordinate array.
class GeoSet {
  GeoSet(this.cls, this.name, this.start, this.len, this.coords) : box = Float32List(cls.length * 4) {
    for (var i = 0; i < cls.length; i++) {
      var l = double.infinity, t = l, r = -l, b = -l;
      final s = start[i], e = s + len[i];
      for (var j = s; j < e; j += 2) {
        final x = coords[j], y = coords[j + 1];
        if (x < l) l = x;
        if (x > r) r = x;
        if (y < t) t = y;
        if (y > b) b = y;
      }
      box[i * 4] = l;
      box[i * 4 + 1] = t;
      box[i * 4 + 2] = r;
      box[i * 4 + 3] = b;
    }
  }

  final Int32List cls, name, start, len;
  final Float32List coords;

  /// [l, t, r, b] per item.
  final Float32List box;

  int get length => cls.length;
}
