import '../../../core/format.dart';
import '../../../routing/route_plan.dart';

/// Short label to choose between options: first line and time.
String planLabel(RoutePlan p) {
  final first = p.rides.firstOrNull;
  return first == null ? 'A pie ${p.minutesLabel}' : '${first.line.code} ${p.minutesLabel}';
}

String planSummary(RoutePlan p) {
  if (p.walkOnly) return 'A pie, ${formatMeters(p.walkMeters)}';
  final t = switch (p.transfers) {
    0 => 'Sin transbordos',
    1 => '1 transbordo',
    final n => '$n transbordos',
  };
  return p.walkMeters >= 50 ? '$t, ${formatMeters(p.walkMeters)} a pie' : t;
}
