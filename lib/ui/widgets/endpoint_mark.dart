import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Origin and destination marks, matching the ones on the map.
class EndpointMark extends StatelessWidget {
  const EndpointMark.origin({super.key}) : destination = false;
  const EndpointMark.destination({super.key}) : destination = true;
  final bool destination;

  @override
  Widget build(BuildContext context) => Container(
    width: destination ? 16 : 14,
    height: destination ? 16 : 14,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: destination ? AppColors.navy : Colors.white,
      border: Border.all(color: destination ? Colors.white : AppColors.navy, width: destination ? 0 : 3),
    ),
    child: destination
        ? Center(
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            ),
          )
        : null,
  );
}
