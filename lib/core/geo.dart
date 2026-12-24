import 'dart:ui';

/// Map units are roughly meters around Mexico City (local equirectangular projection).
Offset worldFromLatLng(double lat, double lng) => Offset((lng + 99.1) * 105000, (19.45 - lat) * 110700);
