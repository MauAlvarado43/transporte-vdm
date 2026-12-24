import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/base_map/base_map.dart';
import '../data/transit/network.dart';
import '../state/app_controller.dart';
import '../state/app_scope.dart';
import '../ui/map_screen/map_screen.dart';
import '../ui/theme/app_theme.dart';
import '../ui/widgets/app_logo.dart';

class TransitApp extends StatefulWidget {
  const TransitApp({super.key});

  @override
  State<TransitApp> createState() => _TransitAppState();
}

class _TransitAppState extends State<TransitApp> {
  AppController? _controller;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final source = await rootBundle.loadString('assets/data/lines.json');
    final c = AppController(Network.parse(source));
    setState(() => _controller = c);
    // Streets and parks arrive later; the map is usable without them.
    c.setBase(await BaseMap.load());
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: 'Valle de México · Transporte',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: _controller == null ? const _Splash() : const MapScreen(),
    );
    final c = _controller;
    return c == null ? app : AppScope(controller: c, child: app);
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Colors.white,
    body: Center(child: AppLogo(size: 72)),
  );
}
