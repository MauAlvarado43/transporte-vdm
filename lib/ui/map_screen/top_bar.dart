import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../../state/map_zones.dart';
import '../directions/start_directions.dart';
import '../search/search_page.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/glyphs.dart';
import '../widgets/round_button.dart';
import '../widgets/segmented_bar.dart';
import '../widgets/stroke_icon.dart';
import 'layers_sheet.dart';

/// Height taken by the top bar below the safe area.
const topBarHeight = 8 + 52 + 10 + 44 + 8.0;

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _SearchField(onTap: () => openSearch(context))),
                const SizedBox(width: 10),
                RoundButton(
                  tooltip: 'Capas',
                  onTap: () => showLayersSheet(context),
                  child: const StrokeIcon(Glyphs.layers, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedBar(
              floating: true,
              labels: mapZones.keys.toList(),
              selected: mapZones.containsKey(c.area) ? mapZones.keys.toList().indexOf(c.area) : null,
              onSelect: (i) => c.zone(mapZones.keys.elementAt(i)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: const ShapeDecoration(shape: StadiumBorder(), shadows: floatShadow, color: Colors.white),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: 'Buscar estación, línea o zona',
              excludeSemantics: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onTap,
                  child: const Padding(
                    padding: EdgeInsets.only(left: 16, right: 8),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: AppColors.ink),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Estación, línea o zona',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(fontSize: 16, color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(width: 1, height: 26, color: AppColors.line),
          IconButton(
            tooltip: 'Cómo llegar',
            onPressed: () => startDirections(context),
            icon: const Icon(Icons.directions_rounded, color: AppColors.teal, size: 26),
          ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}
