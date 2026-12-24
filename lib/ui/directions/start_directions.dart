import 'package:flutter/material.dart';

import '../../routing/place.dart';
import '../../state/app_scope.dart';
import 'planner_page.dart';

/// Starts the directions flow. With origin and destination already set, shows the routes.
void startDirections(BuildContext context, {Place? from, Place? to}) {
  final c = AppScope.read(context);
  if (from != null) c.setFrom(from);
  if (to != null) c.setTo(to);
  if (c.from == null && c.myPlace != null && c.to?.kind != PlaceKind.myLocation) c.setFrom(c.myPlace);
  if (c.from != null && c.to != null) {
    c.showRoutes();
  } else {
    openPlanner(context);
  }
}

void openPlanner(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PlannerPage()));
}
