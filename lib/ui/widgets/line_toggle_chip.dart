import 'package:flutter/material.dart';

import '../../data/transit/transit_line.dart';
import '../theme/app_colors.dart';

/// Line button that shows or hides it on the map.
class LineToggleChip extends StatelessWidget {
  const LineToggleChip({super.key, required this.line, required this.on, required this.onTap, this.onLongPress});

  final TransitLine line;
  final bool on;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: on,
      label: '${line.title}, ${line.ends}',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            constraints: const BoxConstraints(minWidth: 44),
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: on ? line.color : AppColors.chipOffBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: on ? line.color : AppColors.chipOffBorder),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                line.short,
                style: TextStyle(
                  color: on ? line.onColor : AppColors.chipOffFg,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
