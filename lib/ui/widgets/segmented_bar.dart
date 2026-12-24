import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Segmented control: one surface with options; the selected one in navy.
class SegmentedBar extends StatelessWidget {
  const SegmentedBar({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.floating = false,
  });

  final List<String> labels;

  /// Selected index, or null for none.
  final int? selected;
  final ValueChanged<int> onSelect;

  /// Over the map: white with a shadow. Inside a sheet: light gray.
  final bool floating;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: floating ? Colors.white : const Color(0xFFEFF3F6),
        borderRadius: BorderRadius.circular(12),
        boxShadow: floating ? floatShadow : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++)
            Semantics(
              selected: i == selected,
              button: true,
              child: Material(
                color: i == selected ? AppColors.navy : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () => onSelect(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: i == selected ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
