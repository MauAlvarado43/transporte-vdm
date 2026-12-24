import 'package:flutter/material.dart';

Path parseSvgPath(String d) {
  final tokens = RegExp(r'[A-Za-z]|-?\d*\.?\d+').allMatches(d).map((m) => m[0]!).toList();
  final p = Path();
  var i = 0;
  var cmd = '';
  double x = 0, y = 0, qx = 0, qy = 0, sx = 0, sy = 0;
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (RegExp(r'[A-Za-z]').hasMatch(tokens[i])) cmd = tokens[i++];
    switch (cmd) {
      case 'M':
        x = n();
        y = n();
        sx = x;
        sy = y;
        p.moveTo(x, y);
        cmd = 'L';
      case 'L':
        x = n();
        y = n();
        p.lineTo(x, y);
      case 'H':
        x = n();
        p.lineTo(x, y);
      case 'V':
        y = n();
        p.lineTo(x, y);
      case 'Q':
        qx = n();
        qy = n();
        x = n();
        y = n();
        p.quadraticBezierTo(qx, qy, x, y);
      case 'T':
        qx = 2 * x - qx;
        qy = 2 * y - qy;
        x = n();
        y = n();
        p.quadraticBezierTo(qx, qy, x, y);
      case 'Z':
        p.close();
        x = sx;
        y = sy;
      default:
        i++;
    }
    if (cmd != 'Q' && cmd != 'T') {
      qx = x;
      qy = y;
    }
  }
  return p;
}
