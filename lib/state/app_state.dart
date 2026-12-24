import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../data/base_map/base_map.dart';
import '../data/transit/network.dart';
import '../data/transit/station.dart';
import '../data/transit/transit_line.dart';
import '../map/camera/map_camera.dart';
import '../map/render/map_cache.dart';
import '../routing/place.dart';
import '../routing/route_plan.dart';
import '../routing/transit_router.dart';
import 'sheet_page.dart';
import 'sheet_sizes.dart';

/// All app state in one place. Behavior lives in the mixins that [AppController] combines.
abstract class AppStateBase extends ChangeNotifier {
  AppStateBase(this.net) : display = {for (final l in net.lines) l.key};

  // ---- Data ----
  final Network net;

  /// Streets, parks and labels; null until the background load finishes.
  BaseMap? base;

  late final router = TransitRouter(net);
  final camera = MapCamera();
  final cache = MapCache();

  // ---- Map filters and selection ----
  /// Keys of the lines drawn on the map.
  Set<String> display;

  /// Line open in the sheet, and the trip (direction or branch) shown; -1 means all.
  String? detail;
  int dir = -1;

  /// Station open in the sheet.
  Station? chosen;

  /// Temporarily show only [detail], keeping [display] for later.
  bool previewOnly = false;

  bool labels = true;
  bool streets = true;

  /// Selected framing preset (see `mapZones`); empty once the user moves the map.
  String area = 'CDMX';

  // ---- Sheet ----
  final sheet = DraggableScrollableController();
  SheetPage page = SheetPage.home;

  /// System whose route list is expanded on the home page.
  String? expandedMode;

  /// Current sheet height in px.
  final sheetPx = ValueNotifier<double>(120);

  // ---- Directions ----
  Place? from, to;
  List<RoutePlan> plans = const [];
  int planIndex = 0;

  /// Point picked with a long press on the map.
  Offset? pickedPoint;

  // ---- Location ----
  Offset? myPos;
  double myAccuracy = 0;
  String? locationError;
  StreamSubscription<Position>? positionSubscription;

  // ---- Layout measurements (px), set by the map screen ----
  double topInset = 0;
  double screenH = 1;
  double peekPx = 120;

  double get peek => (peekPx / screenH).clamp(0.08, 0.5);
  double get full => SheetSizes.full;

  // ---- Derived state ----
  TransitLine line(String k) => net.byKey[k]!;
  bool visible(String k) => display.contains(k);
  bool inView(String k) => visible(k) && (!previewOnly || k == detail);

  /// Whether a station is drawn with the current filters and trip selection.
  bool valid(Station q) => inView(q.key) && (dir < 0 || detail != q.key || q.trips.contains(dir));

  /// Other visible lines at the same Metro station.
  List<Station> transfers(Station q) =>
      q.transfer ? net.clusters[q.name]!.where((p) => p != q && valid(p)).toList() : const [];

  /// Only one line on screen: draw it thicker and label every stop.
  bool get isolated => previewOnly || display.length == 1;

  /// The route drawn on the map while routes are open.
  RoutePlan? get activePlan =>
      (page == SheetPage.routes || page == SheetPage.plan) && plans.isNotEmpty ? plans[planIndex] : null;

  // ---- Shared helpers for the feature mixins ----
  void setBase(BaseMap b) {
    base = b;
    notifyListeners();
  }

  /// Sheet height in px for a given size fraction (the current one when null).
  double sheetHeightFor(double? size) => (size ?? (sheet.isAttached ? sheet.size : peek)) * screenH;

  /// Clears the framing preset once the map is moved some other way.
  void free() {
    if (area.isEmpty) return;
    area = '';
    notifyListeners();
  }

  void animateSheetTo(double size) {
    // Animate after the frame that swaps the sheet content; otherwise the
    // list swap interrupts the animation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!sheet.isAttached) return;
      sheet.animateTo(size.clamp(peek, full), duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void expandSheet() => animateSheetTo(full);

  @override
  void dispose() {
    positionSubscription?.cancel();
    camera.dispose();
    sheet.dispose();
    sheetPx.dispose();
    super.dispose();
  }
}
