import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../state/sheet_page.dart';
import 'home/home_page.dart';
import 'info/info_page.dart';
import 'line/line_page.dart';
import 'plan/plan_page.dart';
import 'point/point_page.dart';
import 'routes/routes_page.dart';
import 'sheet_content.dart';
import 'station/station_page.dart';

SheetContent buildSheetContent(BuildContext context, AppController c) => switch (c.page) {
  SheetPage.home => homeSheet(context, c),
  SheetPage.line => lineSheet(context, c),
  SheetPage.station => stationSheet(context, c),
  SheetPage.info => infoSheet(context, c),
  SheetPage.point => pointSheet(context, c),
  SheetPage.routes => routesSheet(context, c),
  SheetPage.plan => planSheet(context, c),
};
