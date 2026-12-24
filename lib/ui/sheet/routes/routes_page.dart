import 'package:flutter/material.dart';

import '../../../state/app_controller.dart';
import '../../widgets/hint.dart';
import '../sheet_content.dart';
import 'plan_row.dart';
import 'route_endpoints.dart';

SheetContent routesSheet(BuildContext context, AppController c) {
  return SheetContent(
    id: 'routes-${c.from?.hashCode}-${c.to?.hashCode}',
    header: Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 8, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(onPressed: c.closeRoutes, tooltip: 'Cerrar rutas', icon: const Icon(Icons.close_rounded)),
          const SizedBox(width: 4),
          const Expanded(child: RouteEndpoints()),
        ],
      ),
    ),
    body: [
      if (c.plans.isEmpty)
        const Hint('No encontré una ruta entre estos dos puntos.', top: 16)
      else ...[
        for (var i = 0; i < c.plans.length; i++) PlanRow(plan: c.plans[i], index: i),
        const Hint('Tiempos estimados por distancia, sin horarios ni tráfico.', top: 14),
      ],
    ],
  );
}
