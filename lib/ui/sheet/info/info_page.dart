import 'package:flutter/material.dart';

import '../../../state/app_controller.dart';
import '../../../version.dart';
import '../../theme/app_text.dart';
import '../../widgets/map_legend.dart';
import '../../widgets/section_label.dart';
import '../page_header.dart';
import '../sheet_content.dart';

SheetContent infoSheet(BuildContext context, AppController c) {
  Widget para(String s) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Text(s, style: AppText.body),
  );
  Widget bullet(String s) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('•  ', style: AppText.body),
        Expanded(child: SelectableText(s, style: AppText.body)),
      ],
    ),
  );
  return SheetContent(
    id: 'info',
    header: pageHeader(
      c,
      backLabel: 'Líneas',
      child: const Text('Datos y cobertura', style: AppText.title),
    ),
    body: [
      para(
        'Mapa de referencia del 23 de diciembre de 2026 con siete sistemas del Valle de México. '
        'Las líneas muestran infraestructura y recorridos principales. Los servicios exprés, variantes cortas, '
        'obras, horarios y cierres temporales pueden cambiar.',
      ),
      const SectionLabel('Símbolos'),
      const MapLegend(),
      para(
        'Las claves y los colores se adaptaron para distinguir las redes. S1 es el servicio a Cuautitlán '
        'y SA el servicio al AIFA. Las posiciones pueden representar el centro de una estación o un andén.',
      ),
      para(
        'Las paradas de T0, T13 y T14 se estimaron según los cruces y trazos disponibles; el recorrido de T14 '
        'es aproximado. Para Metrobús 4 se muestran por separado los tramos del Centro y del aeropuerto.',
      ),
      const SectionLabel('Fuentes'),
      bullet('GTFS de SEMOVI (datos.cdmx.gob.mx), consultado en Apimetro de H. G. Cabrera Garibaldi. Uso personal.'),
      bullet('Metro, Metrobús y Servicio de Transportes Eléctricos de la CDMX.'),
      bullet('SITRAMyTEM (Mexibús) y Tren Felipe Ángeles.'),
      bullet('Listas complementarias de Treep y Moovit.'),
      bullet(
        'Calles, límites, parques y parte de los recorridos y estaciones © colaboradores de OpenStreetMap '
        '(extracto de Geofabrik del 22 dic 2026), bajo licencia ODbL 1.0.',
      ),
      bullet('Tipografía Barlow, de Jeremy Tribby (SIL Open Font License).'),
      Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Text('Versión $appVersion ($appBuild)', style: AppText.meta),
      ),
    ],
  );
}
