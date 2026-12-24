import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../routing/place.dart';
import 'app_state.dart';
import 'map_framing.dart';
import 'panel_navigation.dart';
import 'sheet_page.dart';
import 'sheet_sizes.dart';

/// Trip planning: picked map point, origin and destination, route options.
mixin Directions on AppStateBase, MapFraming, PanelNavigation {
  /// Long press on the map.
  void pickPoint(Offset world) {
    detail = null;
    dir = -1;
    chosen = null;
    previewOnly = false;
    pickedPoint = world;
    page = SheetPage.point;
    notifyListeners();
    animateSheetTo(math.max(peek, 0.3));
  }

  void setFrom(Place? p) {
    from = p;
    notifyListeners();
  }

  void setTo(Place? p) {
    to = p;
    notifyListeners();
  }

  void swapEndpoints() {
    final f = from;
    from = to;
    to = f;
    if (from != null && to != null) {
      showRoutes();
    } else {
      notifyListeners();
    }
  }

  /// Computes options between [from] and [to] and shows them in the sheet.
  void showRoutes() {
    final f = from, t = to;
    if (f == null || t == null) return;
    plans = router.plan(f, t);
    planIndex = 0;
    detail = null;
    dir = -1;
    chosen = null;
    previewOnly = false;
    pickedPoint = null;
    page = SheetPage.routes;
    notifyListeners();
    animateSheetTo(SheetSizes.mid);
    fitPlan(sheet: SheetSizes.mid);
  }

  /// Switches the route drawn on the map without leaving the current page.
  void showPlan(int i) {
    if (i == planIndex) return;
    planIndex = i;
    notifyListeners();
    fitPlan();
  }

  /// Opens the step-by-step view of a route.
  void selectPlan(int i) {
    planIndex = i;
    page = SheetPage.plan;
    notifyListeners();
    animateSheetTo(SheetSizes.mid);
    fitPlan(sheet: SheetSizes.mid);
  }

  /// Closes the routes and goes back home.
  void closeRoutes() {
    plans = const [];
    openHome();
  }
}
