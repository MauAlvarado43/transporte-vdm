import 'package:geolocator/geolocator.dart';

import '../core/geo.dart';
import '../routing/place.dart';
import 'app_state.dart';

/// Device location through geolocator; asked for only when the user requests it.
mixin UserLocation on AppStateBase {
  /// If permission was already granted, shows the location without asking.
  Future<void> resumeLocation() async {
    try {
      final p = await Geolocator.checkPermission();
      if (p == LocationPermission.always || p == LocationPermission.whileInUse) await locate();
    } catch (_) {}
  }

  Place? get myPlace => myPos == null ? null : Place(label: 'Mi ubicación', pos: myPos!, kind: PlaceKind.myLocation);

  /// Gets the location (asking for permission the first time). Returns false on failure.
  Future<bool> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        locationError = 'La ubicación del teléfono está apagada.';
        return false;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        locationError = 'La app no tiene permiso para usar tu ubicación.';
        return false;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 20)),
      );
      _setPosition(pos);
      positionSubscription ??= Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 15),
      ).listen(_setPosition, onError: (_) {});
      locationError = null;
      return true;
    } catch (_) {
      locationError = 'No pude obtener tu ubicación.';
      return false;
    }
  }

  void _setPosition(Position p) {
    myPos = worldFromLatLng(p.latitude, p.longitude);
    myAccuracy = p.accuracy;
    notifyListeners();
  }

  /// Centers the map on the current location.
  Future<bool> showMyLocation() async {
    final ok = await locate();
    if (ok) {
      free();
      camera.focus(myPos!, minZoom: 0.12, top: topInset, bottom: sheetHeightFor(null));
    }
    return ok;
  }
}
