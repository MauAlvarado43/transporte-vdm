import 'package:flutter/material.dart';

import '../../../state/app_controller.dart';
import '../../directions/start_directions.dart';
import '../../theme/app_text.dart';
import '../../widgets/hint.dart';
import '../../widgets/line_badge.dart';
import '../../widgets/notice.dart';
import '../../widgets/result_tile.dart';
import '../../widgets/section_label.dart';
import '../hidden_line_notice.dart';
import '../page_header.dart';
import '../sheet_content.dart';

SheetContent stationSheet(BuildContext context, AppController c) {
  final q = c.chosen!;
  final l = q.line;
  final direct = c.transfers(q);
  final around = c.net.stations.where((p) => c.valid(p) && p.key != q.key && p.distanceTo(q) <= 450).toList()
    ..sort((a, b) => a.distanceTo(q).compareTo(b.distanceTo(q)));
  final seen = <String>{};
  final nearby = [
    for (final p in around)
      if (seen.add(p.key) && !direct.any((z) => z.key == p.key)) p,
  ];
  final warn = l.warning, note = l.note;
  final filtered = c.display.length < c.net.lines.length || c.previewOnly;

  return SheetContent(
    id: 'station-${q.id}',
    header: pageHeader(
      c,
      backLabel: c.detail != null ? 'Volver a la línea' : 'Líneas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LineBadge(l, small: true),
              const SizedBox(width: 8),
              Flexible(
                child: Text(l.title, overflow: TextOverflow.ellipsis, style: AppText.meta),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(q.name + (q.doubt ? ' *' : ''), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.title),
        ],
      ),
    ),
    body: [
      if (!c.visible(l.key)) HiddenLineNotice(line: l),
      if (warn != null) Notice(warn),
      if (note != null) Hint(note, top: 12),
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: () => startDirections(context, to: c.stationPlace(q)),
          icon: const Icon(Icons.directions_rounded, size: 20),
          label: const Text('Cómo llegar'),
        ),
      ),
      SectionLabel(q.trips.length > 1 ? 'Recorridos' : 'Recorrido', top: 20),
      for (final j in q.trips)
        ResultTile(
          title: l.trips[j].way,
          trailing: '${l.trips[j].stations.length} paradas',
          onTap: () => c.openLine(l.key, dir: j),
        ),
      if (direct.isNotEmpty) ...[
        const SectionLabel('Transbordo en Metro'),
        for (final p in direct) ResultTile(leading: LineBadge(p.line), title: p.name, onTap: () => c.pick(p)),
      ],
      if (nearby.isNotEmpty) ...[
        const SectionLabel('A menos de 450 m'),
        const Text('Distancia en línea recta', style: AppText.meta),
        for (final p in nearby)
          ResultTile(
            leading: LineBadge(p.line),
            title: p.name,
            trailing: '${(p.distanceTo(q) / 10).round() * 10} m',
            onTap: () => c.pick(p),
          ),
      ],
      if (direct.isEmpty && nearby.isEmpty) const Hint('Ninguna otra línea visible a menos de 450 m.', top: 20),
      if (filtered)
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () {
                c.openHome();
                c.expandSheet();
              },
              child: const Text('Cambiar líneas visibles'),
            ),
          ),
        ),
    ],
  );
}
