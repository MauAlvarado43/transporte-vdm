import '../data/base_map/base_map.dart';
import '../data/transit/station.dart';
import '../data/transit/transit_line.dart';

class SearchResults {
  SearchResults(this.stations, this.lines, this.areas);
  final List<Station> stations;
  final List<TransitLine> lines;
  final List<AreaName> areas;
  bool get isEmpty => stations.isEmpty && lines.isEmpty && areas.isEmpty;
}
