import 'dart:ui';

import 'trip.dart';

class TransitLine {
  TransitLine({
    required this.key,
    required this.mode,
    required this.title,
    required this.code,
    required this.short,
    required this.ends,
    required this.color,
    required this.onColor,
  });

  final String key;
  final String mode;
  final String title;
  final String code;
  final String short;
  final String ends;
  final Color color;
  final Color onColor;
  final List<Trip> trips = [];

  /// Stops estimated from street crossings.
  bool get approx => const {'T0', 'T13', 'T14'}.contains(key);

  /// Data caveat shown in an amber notice (user-facing, Spanish).
  String? get warning {
    if (approx) {
      return 'Paradas aproximadas por cruce. ${key == 'T14' ? 'El trazo también es aproximado.' : 'Confirma el punto de ascenso en la calle.'}';
    }
    if (key == 'T11') {
      return '* Apertura sin confirmar en Teotongo, La Virgen y Xico. Consulta los avisos del operador.';
    }
    return null;
  }

  /// Extra context about how the line is drawn (user-facing, Spanish).
  String? get note {
    if (key == 'B4') {
      return 'La ruta Quetzalcóatl conecta Amajac con las dos terminales del AICM. El tramo al aeropuerto se muestra por separado desde San Lázaro.';
    }
    if (key.startsWith('S')) {
      return 'Desde Buenavista, los dos servicios comparten las primeras cinco estaciones hasta Lechería. Revisa el destino del tren antes de abordar.';
    }
    return null;
  }
}
