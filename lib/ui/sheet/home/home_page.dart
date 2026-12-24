import 'package:flutter/material.dart';

import '../../../state/app_controller.dart';
import '../../theme/app_text.dart';
import '../sheet_content.dart';
import 'mode_section.dart';

SheetContent homeSheet(BuildContext context, AppController c) {
  final total = c.net.lines.length, n = c.display.length;
  final all = n == total;
  return SheetContent(
    id: 'home',
    header: Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Líneas en el mapa', style: AppText.title),
                if (!all)
                  Text(
                    '$n de $total',
                    style: AppText.meta.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
              ],
            ),
          ),
          TextButton(onPressed: () => c.setAll(!all), child: Text(all ? 'Ocultar todas' : 'Mostrar todas')),
        ],
      ),
    ),
    body: [
      for (final m in c.net.modes.keys) ModeSection(mode: m),
      const SizedBox(height: 16),
      InkWell(
        onTap: c.openInfo,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Expanded(child: Text('Datos y cobertura', style: AppText.item)),
              Text('Dic. 2026', style: AppText.meta),
            ],
          ),
        ),
      ),
    ],
  );
}
