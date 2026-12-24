import 'package:flutter/material.dart';

import '../data/transit/network.dart';
import '../data/transit/station.dart';
import 'app_state.dart';
import 'map_zones.dart';
import 'sheet_page.dart';

/// Camera moves: zones, fitting lines and routes, centering on a station.
mixin MapFraming on AppStateBase {
  void zone(String name) {
    area = name;
    notifyListeners();
    camera.fit(mapZones[name]!, top: topInset, bottom: sheetHeightFor(null));
  }

  void fitVisible({double? sheet}) {
    free();
    final all = net.stations.where(valid);
    if (all.isEmpty) {
      zone('CDMX');
    } else {
      camera.fit(Network.boundsOf(all), top: topInset, bottom: sheetHeightFor(sheet));
    }
  }

  void fitRoute(String k, int i, {double? sheet}) {
    free();
    final l = line(k);
    final stops = i < 0 ? l.trips.expand((t) => t.stations) : l.trips[i].stations;
    camera.fit(Network.boundsOf(stops), top: topInset, bottom: sheetHeightFor(sheet));
  }

  void focusOn(Station q, {double? sheet}) {
    free();
    camera.focus(Offset(q.x, q.y), top: topInset, bottom: sheetHeightFor(sheet));
  }

  /// Context-aware framing: the route, the picked point, the station, the open line or every visible line.
  void fitContext() {
    final q = chosen, d = detail, plan = activePlan;
    if (plan != null) {
      fitPlan();
    } else if (page == SheetPage.point && pickedPoint != null) {
      free();
      camera.focus(pickedPoint!, minZoom: camera.zoom, top: topInset, bottom: sheetHeightFor(null));
    } else if (q != null) {
      focusOn(q);
    } else if (d != null && visible(d)) {
      fitRoute(d, dir);
    } else {
      fitVisible();
    }
  }

  String get fitLabel => activePlan != null
      ? 'Encuadrar ruta'
      : chosen != null
      ? 'Centrar estación'
      : detail != null && visible(detail!)
      ? 'Encuadrar recorrido'
      : 'Encuadrar líneas visibles';

  void fitPlan({double? sheet}) {
    final plan = activePlan;
    final f = from, t = to;
    if (f == null || t == null) return;
    free();
    final r = plan?.bounds ?? Rect.fromPoints(f.pos, t.pos);
    camera.fit(r.expandToInclude(Rect.fromPoints(f.pos, t.pos)), top: topInset, bottom: sheetHeightFor(sheet));
  }
}
