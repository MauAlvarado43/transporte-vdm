import 'package:flutter/material.dart';

import '../../../data/transit/transit_line.dart';
import '../../../data/transit/trip.dart';
import '../../../state/app_controller.dart';
import '../../theme/app_text.dart';
import '../../widgets/hint.dart';
import '../../widgets/line_badge.dart';
import '../../widgets/notice.dart';
import '../../widgets/switch_row.dart';
import '../hidden_line_notice.dart';
import '../page_header.dart';
import '../sheet_content.dart';
import 'stop_row.dart';
import 'trip_selector.dart';

SheetContent lineSheet(BuildContext context, AppController c) {
  final l = c.line(c.detail!);
  final shown = c.visible(l.key);
  final warn = l.warning, note = l.note;
  return SheetContent(
    id: 'line-${l.key}-${c.dir}',
    header: pageHeader(
      c,
      backLabel: 'Líneas',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LineBadge(l),
              const SizedBox(width: 10),
              Flexible(
                child: Text(l.title, style: AppText.title, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(l.ends, style: AppText.meta),
        ],
      ),
    ),
    body: [
      const SizedBox(height: 12),
      if (l.trips.length > 1) TripSelector(line: l),
      if (!shown)
        HiddenLineNotice(line: l)
      else if (c.display.length > 1)
        SwitchRow(label: 'Solo esta línea en el mapa', value: c.previewOnly, onChanged: (_) => c.switchPreview()),
      if (warn != null) Notice(warn),
      if (note != null) Hint(note, top: 12),
      for (final t in l.trips)
        if (c.dir == -1 || c.dir == t.index) ..._tripStops(c, l, t),
    ],
  );
}

List<Widget> _tripStops(AppController c, TransitLine l, Trip t) {
  final single = l.trips.length == 1;
  return [
    Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.way, style: AppText.heading),
          Text(
            '${t.stations.length} paradas${single && l.key != 'T8' ? ', en ambos sentidos' : ''}',
            style: AppText.meta,
          ),
        ],
      ),
    ),
    for (var i = 0; i < t.stations.length; i++)
      StopRow(
        station: t.stations[i],
        first: i == 0,
        last: i == t.stations.length - 1,
        transfers: c.transfers(t.stations[i]),
        onTap: () => c.pick(t.stations[i]),
      ),
  ];
}
