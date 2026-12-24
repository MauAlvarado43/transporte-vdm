import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../state/app_controller.dart';
import '../../directions/start_directions.dart';
import '../../theme/app_text.dart';
import '../../widgets/line_badge.dart';
import '../../widgets/result_tile.dart';
import '../../widgets/section_label.dart';
import '../page_header.dart';
import '../sheet_content.dart';

SheetContent pointSheet(BuildContext context, AppController c) {
  final p = c.pickedPoint!;
  final near = c.placeNameNear(p);
  final place = c.pointPlace(p);
  final stations = c.net.stations.where((q) => c.visible(q.key) && (Offset(q.x, q.y) - p).distance < 800).toList()
    ..sort((a, b) => (Offset(a.x, a.y) - p).distance.compareTo((Offset(b.x, b.y) - p).distance));
  final seen = <String>{};
  final closest = [
    for (final q in stations)
      if (seen.add(q.search)) q,
  ].take(4);
  return SheetContent(
    id: 'point-${p.dx}-${p.dy}',
    header: pageHeader(
      c,
      backLabel: 'Líneas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(near ?? 'Punto en el mapa', style: AppText.title),
          if (near != null) const Text('Punto en el mapa', style: AppText.meta),
        ],
      ),
    ),
    body: [
      const SizedBox(height: 12),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: () => startDirections(context, to: place),
        child: const Text('Cómo llegar aquí'),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () {
            if (c.to == place) c.setTo(null);
            c.setFrom(place);
            openPlanner(context);
          },
          child: const Text('Salir de aquí'),
        ),
      ),
      if (closest.isNotEmpty) ...[
        const SectionLabel('Estaciones cercanas', top: 16),
        for (final q in closest)
          ResultTile(
            leading: LineBadge(q.line),
            title: q.name,
            trailing: formatMeters((Offset(q.x, q.y) - p).distance),
            onTap: () => c.pick(q),
          ),
      ],
    ],
  );
}
