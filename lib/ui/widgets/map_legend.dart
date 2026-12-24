import 'package:flutter/material.dart';

import '../theme/app_text.dart';

/// Stop symbols legend.
class MapLegend extends StatelessWidget {
  const MapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(_Symbol s, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 28, height: 22, child: CustomPaint(painter: _SymbolPainter(s))),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppText.item)),
        ],
      ),
    );
    return Column(
      children: [
        row(_Symbol.stop, 'Estación o parada'),
        row(_Symbol.terminal, 'Terminal o cabecera de tramo'),
        row(_Symbol.transfer, 'Correspondencia del Metro'),
        row(_Symbol.doubt, 'Apertura sin confirmar (Trolebús 11)'),
      ],
    );
  }
}

enum _Symbol { stop, terminal, transfer, doubt }

class _SymbolPainter extends CustomPainter {
  _SymbolPainter(this.s);
  final _Symbol s;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const ink = Color(0xFF25384C);
    final line = Paint()
      ..color = const Color(0xFF0666BB)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(2, c.dy), Offset(size.width - 2, c.dy), line);
    Paint stroke(Color col, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = col;
    switch (s) {
      case _Symbol.stop:
        canvas.drawCircle(c, 5, Paint()..color = Colors.white);
        canvas.drawCircle(c, 5, stroke(const Color(0xFF0666BB), 2));
      case _Symbol.terminal:
        canvas.drawCircle(c, 6.5, Paint()..color = const Color(0xFF0666BB));
        canvas.drawCircle(c, 6.5, stroke(Colors.white, 2));
      case _Symbol.transfer:
        canvas.drawCircle(c, 6, Paint()..color = Colors.white);
        canvas.drawCircle(c, 6, stroke(ink, 2.2));
        canvas.drawCircle(c, 2.7, Paint()..color = ink);
      case _Symbol.doubt:
        canvas.drawCircle(c, 6, Paint()..color = const Color(0xFFFFCE56));
        canvas.drawCircle(c, 6, stroke(const Color(0xFF694914), 1.6));
    }
  }

  @override
  bool shouldRepaint(_SymbolPainter old) => old.s != s;
}
