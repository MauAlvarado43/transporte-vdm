import 'package:flutter/material.dart';

import '../../../routing/route_plan.dart';
import '../../../state/app_scope.dart';
import '../../theme/app_text.dart';
import 'plan_strip.dart';
import 'plan_text.dart';

class PlanRow extends StatelessWidget {
  const PlanRow({super.key, required this.plan, required this.index});
  final RoutePlan plan;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final shown = c.planIndex == index;
    return Material(
      color: shown ? const Color(0xFFEFF4F7) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => shown ? c.selectPlan(index) : c.showPlan(index),
        child: Padding(
          padding: EdgeInsets.fromLTRB(10, 12, 10, shown ? 2 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PlanStrip(plan: plan),
                        const SizedBox(height: 6),
                        Text(planSummary(plan), style: AppText.meta),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(plan.minutesLabel, style: AppText.heading),
                ],
              ),
              if (shown)
                TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => c.selectPlan(index),
                  child: const Text('Ver pasos'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
