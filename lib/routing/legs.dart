import 'dart:ui';

import '../data/transit/station.dart';
import '../data/transit/transit_line.dart';

sealed class Leg {
  /// Minutes for this leg, not counting the wait for the next one.
  double get minutes;
}

class WalkLeg extends Leg {
  WalkLeg(this.from, this.to, this.meters, this.minutes, {this.toStation, this.transfer = false});

  final Offset from, to;
  final double meters;
  @override
  final double minutes;
  final Station? toStation;

  /// Line change inside the same Metro station.
  final bool transfer;
}

class RideLeg extends Leg {
  RideLeg(this.line, this.stops, this.headsign, this.ride, this.wait);

  final TransitLine line;

  /// Stops in travel order, from boarding to alighting.
  final List<Station> stops;
  final String headsign;
  final double ride;
  final double wait;

  /// Other lines covering the same stretch (same boarding and alighting stops).
  final List<TransitLine> also = [];

  @override
  double get minutes => ride + wait;
  Station get board => stops.first;
  Station get alight => stops.last;
}
