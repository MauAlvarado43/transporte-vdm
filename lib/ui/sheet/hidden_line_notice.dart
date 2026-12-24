import 'package:flutter/material.dart';

import '../../data/transit/transit_line.dart';
import '../../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/notice.dart';

class HiddenLineNotice extends StatelessWidget {
  const HiddenLineNotice({super.key, required this.line});
  final TransitLine line;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return Notice(
      'Esta línea está oculta en el mapa.',
      action: Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: AppColors.warnFg),
          onPressed: () => c.addRoute(line.key),
          child: const Text('Mostrarla'),
        ),
      ),
    );
  }
}
