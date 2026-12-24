import 'package:flutter/material.dart';

import '../../../routing/legs.dart';
import '../../../routing/route_plan.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/line_badge.dart';

/// Route sequence: walking legs and line badges.
class PlanStrip extends StatelessWidget {
  const PlanStrip({super.key, required this.plan});
  final RoutePlan plan;

  @override
  Widget build(BuildContext context) {
    final parts = <Widget>[];
    for (final l in plan.legs) {
      final w = switch (l) {
        WalkLeg(:final meters, :final transfer) when meters >= 120 && !transfer || plan.walkOnly => const Icon(
          Icons.directions_walk_rounded,
          size: 20,
          color: AppColors.muted,
        ),
        RideLeg(:final line, :final also) when also.isEmpty => LineBadge(line, small: true),
        RideLeg(:final line, :final also) => Wrap(
          spacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LineBadge(line, small: true),
            for (final o in also) ...[const Text('o', style: AppText.meta), LineBadge(o, small: true)],
          ],
        ),
        _ => null,
      };
      if (w == null) continue;
      if (parts.isNotEmpty) {
        parts.add(const Icon(Icons.chevron_right_rounded, size: 16, color: AppColors.muted));
      }
      parts.add(w);
    }
    return Wrap(spacing: 2, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: parts);
  }
}
