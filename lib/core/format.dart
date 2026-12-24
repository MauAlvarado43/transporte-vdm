import 'dart:math' as math;

String formatMinutes(double m) {
  final r = math.max(1, m.round());
  if (r < 60) return '$r min';
  final h = r ~/ 60, rem = r % 60;
  return rem == 0 ? '$h h' : '$h h $rem min';
}

String formatMeters(double m) => m < 950 ? '${(m / 10).round() * 10} m' : '${(m / 1000).toStringAsFixed(1)} km';
