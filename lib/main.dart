import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/system_bars.dart';
import 'app/transit_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(systemBars);
  runApp(const TransitApp());
}
