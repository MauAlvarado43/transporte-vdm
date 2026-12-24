import 'package:flutter/material.dart';

import '../../../routing/legs.dart';
import '../../../routing/route_plan.dart';
import '../../../state/app_controller.dart';
import '../../theme/app_text.dart';
import '../../widgets/segmented_bar.dart';
import '../page_header.dart';
import '../routes/plan_text.dart';
import '../sheet_content.dart';
import 'plan_steps.dart';

SheetContent planSheet(BuildContext context, AppController c) {
  final plan = c.plans[c.planIndex];
  final steps = <Widget>[PointStep(origin: true, title: c.from!.label)];
  for (final l in plan.legs) {
    steps.add(switch (l) {
      WalkLeg() => WalkStep(leg: l, last: identical(l, plan.legs.last), to: c.to!.label),
      RideLeg() => RideStep(leg: l),
    });
  }
  // When the destination is the alighting station, "Bájate en …" already marks the arrival.
  final last = plan.legs.isEmpty ? null : plan.legs.last;
  final arrivesAtStation = last is RideLeg && c.to!.station != null && last.alight.search == c.to!.station!.search;
  if (!arrivesAtStation) steps.add(PointStep(origin: false, title: c.to!.label));
  return SheetContent(
    id: 'plan-${c.planIndex}-${plan.signature}',
    header: pageHeader(
      c,
      backLabel: 'Opciones',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (c.plans.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedBar(
                  labels: [for (final p in c.plans) planLabel(p)],
                  selected: c.planIndex,
                  onSelect: c.showPlan,
                ),
              ),
            )
          else
            Text(plan.minutesLabel, style: AppText.title),
          Text(planSummary(plan), style: AppText.meta),
        ],
      ),
    ),
    body: [const SizedBox(height: 8), ...steps],
  );
}
