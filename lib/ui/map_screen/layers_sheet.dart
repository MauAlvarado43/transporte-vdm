import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/map_legend.dart';
import '../widgets/section_label.dart';

void showLayersSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    builder: (ctx) {
      final c = AppScope.of(ctx);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Capas', style: AppText.title),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: c.labels,
                onChanged: c.setLabels,
                title: const Text('Nombres de paradas', style: AppText.item),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: c.streets,
                onChanged: c.setStreets,
                title: const Text('Calles y áreas verdes', style: AppText.item),
              ),
              const SectionLabel('Símbolos', top: 12),
              const MapLegend(),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  c.openInfo();
                },
                child: const SizedBox(
                  height: 48,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Datos y cobertura',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.link),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
