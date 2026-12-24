import 'package:flutter/material.dart';

import '../../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/line_badge.dart';
import '../../widgets/line_toggle_chip.dart';
import '../../widgets/result_tile.dart';
import '../../widgets/stroke_icon.dart';
import '../../widgets/tri_switch.dart';

class ModeSection extends StatelessWidget {
  const ModeSection({super.key, required this.mode});
  final String mode;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final name = c.net.modes[mode]!;
    final lines = c.net.group(mode);
    final on = lines.where((l) => c.visible(l.key)).length;
    final state = on == lines.length
        ? TriState.on
        : on == 0
        ? TriState.off
        : TriState.some;
    final open = c.expandedMode == mode;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  expanded: open,
                  label: '$name, recorridos',
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => c.setExpanded(mode),
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          ModeIcon(mode, size: 24),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(name, style: AppText.heading, overflow: TextOverflow.ellipsis),
                          ),
                          const SizedBox(width: 2),
                          AnimatedRotation(
                            turns: open ? .5 : 0,
                            duration: const Duration(milliseconds: 150),
                            child: const Icon(Icons.expand_more_rounded, size: 22, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              TriSwitch(
                state: state,
                label: '$name, $on de ${lines.length} líneas en el mapa',
                onTap: () => c.toggleMode(mode),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final l in lines)
                LineToggleChip(
                  line: l,
                  on: c.visible(l.key),
                  onTap: () => c.toggleLine(l.key),
                  onLongPress: () => c.openLine(l.key),
                ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final l in lines)
                          ResultTile(leading: LineBadge(l), title: l.ends, onTap: () => c.openLine(l.key)),
                        if (lines.length > 1)
                          TextButton(
                            onPressed: () => c.solo(mode),
                            style: TextButton.styleFrom(padding: EdgeInsets.zero),
                            child: Text('Mostrar solo $name'),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
