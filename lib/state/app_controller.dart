import 'app_state.dart';
import 'directions.dart';
import 'line_filters.dart';
import 'map_framing.dart';
import 'panel_navigation.dart';
import 'place_search.dart';
import 'user_location.dart';

/// App state plus every action, split by feature into mixins.
class AppController extends AppStateBase
    with MapFraming, LineFilters, PanelNavigation, Directions, UserLocation, PlaceSearch {
  AppController(super.net) {
    camera.onUserMove = free;
    resumeLocation();
  }
}
