import '../data/transit/transit_line.dart';

class GraphEdge {
  const GraphEdge(this.to, this.walk, this.wait, this.ride, {this.line, this.trip = -1, this.forward = true});

  final int to;
  final double walk, wait, ride;
  final TransitLine? line;
  final int trip;
  final bool forward;
  bool get isRide => line != null;
}
