import 'dart:ui';

import '../data/transit/station.dart';

enum PlaceKind { myLocation, station, area, point }

/// Origin or destination of a trip.
class Place {
  const Place({required this.label, required this.pos, this.detail, this.station, this.kind = PlaceKind.point});

  final String label;
  final String? detail;
  final Offset pos;
  final Station? station;
  final PlaceKind kind;

  @override
  bool operator ==(Object other) =>
      other is Place && other.kind == kind && other.pos == pos && other.station == station;

  @override
  int get hashCode => Object.hash(kind, pos, station);
}
