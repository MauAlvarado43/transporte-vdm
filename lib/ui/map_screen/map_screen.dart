import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/system_bars.dart';
import '../../map/map_view.dart';
import '../../state/app_controller.dart';
import '../../state/app_scope.dart';
import '../../state/sheet_page.dart';
import '../sheet/transit_sheet.dart';
import 'empty_map_notice.dart';
import 'map_controls.dart';
import 'top_bar.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late final AppController c;

  @override
  void initState() {
    super.initState();
    c = AppScope.read(context);
    c.camera.attach(this);
    c.sheet.addListener(_onSheet);
  }

  void _onSheet() {
    if (c.sheet.isAttached) c.sheetPx.value = c.sheet.size * c.screenH;
  }

  @override
  void dispose() {
    c.sheet.removeListener(_onSheet);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final pad = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBars,
      child: PopScope(
        canPop: c.page == SheetPage.home,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.back();
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: LayoutBuilder(
            builder: (context, box) {
              c.screenH = box.maxHeight;
              c.topInset = pad.top + topBarHeight;
              c.peekPx = 132 + pad.bottom;
              if (!c.sheet.isAttached) c.sheetPx.value = c.peek * c.screenH;
              return const Stack(
                children: [
                  Positioned.fill(child: TransitMapView()),
                  TopBar(),
                  Positioned.fill(child: MapControls()),
                  EmptyMapNotice(),
                  TransitSheet(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
