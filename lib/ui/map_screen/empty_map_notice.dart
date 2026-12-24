import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../theme/app_theme.dart';

/// Centered notice when no line is visible.
class EmptyMapNotice extends StatelessWidget {
  const EmptyMapNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    if (c.display.isNotEmpty) return const SizedBox.shrink();
    return ValueListenableBuilder<double>(
      valueListenable: c.sheetPx,
      builder: (context, px, _) => Positioned(
        left: 0,
        right: 0,
        top: c.topInset,
        bottom: px,
        child: Center(
          child: Container(
            width: 260,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: floatShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Todas las líneas están ocultas',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                TextButton(onPressed: () => c.setAll(true), child: const Text('Mostrar todas')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
