import 'package:flutter/material.dart';

import '../../../data/transit/station.dart';
import '../../theme/app_text.dart';
import '../../widgets/line_badge.dart';

class StopRow extends StatelessWidget {
  const StopRow({
    super.key,
    required this.station,
    required this.first,
    required this.last,
    required this.transfers,
    required this.onTap,
  });

  final Station station;
  final bool first, last;
  final List<Station> transfers;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final end = first || last;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 48,
              child: CustomPaint(painter: _TimelinePainter(station.line.color, first, last)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                station.name + (station.doubt ? ' *' : ''),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: end ? AppText.itemStrong : AppText.item,
              ),
            ),
            for (final p in transfers.take(4))
              Padding(padding: const EdgeInsets.only(left: 4), child: LineBadge(p.line, small: true)),
          ],
        ),
      ),
    );
  }
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter(this.color, this.first, this.last);
  final Color color;
  final bool first, last;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final line = Paint()
      ..color = color
      ..strokeWidth = 4;
    if (!first) canvas.drawLine(Offset(cx, 0), Offset(cx, cy), line);
    if (!last) canvas.drawLine(Offset(cx, cy), Offset(cx, size.height), line);
    final end = first || last;
    canvas.drawCircle(Offset(cx, cy), end ? 7 : 5.5, Paint()..color = end ? color : Colors.white);
    if (!end) {
      canvas.drawCircle(
        Offset(cx, cy),
        5.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_TimelinePainter old) => old.color != color || old.first != first || old.last != last;
}
