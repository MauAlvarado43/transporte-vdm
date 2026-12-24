import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/base_map/base_map.dart';
import '../data/transit/station.dart';
import 'app_state.dart';
import 'map_framing.dart';
import 'sheet_page.dart';
import 'sheet_sizes.dart';

/// Bottom sheet pages: home, line, station and info, and going back.
mixin PanelNavigation on AppStateBase, MapFraming {
  void openHome({bool all = false, bool collapse = false}) {
    if (all) display = {for (final l in net.lines) l.key};
    previewOnly = false;
    detail = null;
    dir = -1;
    chosen = null;
    pickedPoint = null;
    page = SheetPage.home;
    notifyListeners();
    if (collapse) animateSheetTo(peek);
  }

  void openLine(String k, {int dir = -1, bool focus = true}) {
    if (k != detail) previewOnly = false;
    detail = k;
    this.dir = dir;
    chosen = null;
    page = SheetPage.line;
    notifyListeners();
    if (focus) {
      animateSheetTo(SheetSizes.mid);
      if (visible(k)) fitRoute(k, dir, sheet: SheetSizes.mid);
    }
  }

  void pick(Station q, {bool fromMap = false}) {
    if (detail == q.key && dir >= 0 && !q.trips.contains(dir)) dir = -1;
    chosen = q;
    page = SheetPage.station;
    notifyListeners();
    final s = math.max(fromMap ? 0.36 : SheetSizes.mid, peek);
    animateSheetTo(s);
    focusOn(q, sheet: s);
  }

  void openInfo() {
    page = SheetPage.info;
    notifyListeners();
    animateSheetTo(full);
  }

  void addRoute(String k) {
    display.add(k);
    previewOnly = false;
    if (chosen != null) {
      pick(chosen!);
    } else {
      openLine(k, dir: dir);
    }
  }

  void switchPreview() {
    previewOnly = !previewOnly;
    notifyListeners();
    if (detail != null) fitRoute(detail!, dir);
  }

  void setDir(int i) {
    openLine(detail!, dir: i, focus: false);
    if (visible(detail!)) fitRoute(detail!, i);
  }

  /// Goes back one level. Returns false when already home.
  bool back() {
    switch (page) {
      case SheetPage.home:
        return false;
      case SheetPage.station:
        if (detail != null) {
          openLine(detail!, dir: dir, focus: false);
        } else {
          openHome();
        }
      case SheetPage.line:
      case SheetPage.info:
      case SheetPage.point:
      case SheetPage.routes:
        openHome();
      case SheetPage.plan:
        page = SheetPage.routes;
        notifyListeners();
    }
    return true;
  }

  /// Tap on the map away from any station.
  void tapEmpty() {
    if (page == SheetPage.point) {
      openHome();
      return;
    }
    if (chosen == null) return;
    if (detail != null) {
      openLine(detail!, dir: dir, focus: false);
    } else {
      openHome();
    }
  }

  void goToArea(AreaName a) {
    openHome();
    free();
    animateSheetTo(peek);
    camera.zoom = math.max(camera.zoom, 0.01);
    camera.focus(Offset(a.x, a.y), minZoom: 0.065, top: topInset, bottom: peek * screenH);
  }
}
