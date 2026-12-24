import 'package:flutter/material.dart';

import '../../../state/app_scope.dart';
import '../../directions/start_directions.dart';
import '../../theme/app_text.dart';
import '../../widgets/endpoint_mark.dart';

class RouteEndpoints extends StatelessWidget {
  const RouteEndpoints({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    Widget row(Widget mark, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 22, child: Center(child: mark)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.item),
          ),
        ],
      ),
    );
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => openPlanner(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                children: [
                  row(const EndpointMark.origin(), c.from?.label ?? 'Elegir origen'),
                  row(const EndpointMark.destination(), c.to?.label ?? 'Elegir destino'),
                ],
              ),
            ),
          ),
        ),
        IconButton(tooltip: 'Invertir', onPressed: c.swapEndpoints, icon: const Icon(Icons.swap_vert_rounded)),
      ],
    );
  }
}
