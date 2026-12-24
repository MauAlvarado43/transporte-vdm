import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../state/sheet_sizes.dart';

/// Lets the sheet be dragged from its fixed header too.
class SheetDragArea extends StatelessWidget {
  const SheetDragArea({super.key, required this.controller, required this.child});

  final AppController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (c.sheet.isAttached && c.sheet.size < SheetSizes.mid - 0.02) {
          c.sheet.animateTo(SheetSizes.mid, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
        }
      },
      onVerticalDragUpdate: (d) {
        if (!c.sheet.isAttached) return;
        c.sheet.jumpTo((c.sheet.size - d.primaryDelta! / c.screenH).clamp(c.peek, c.full));
      },
      onVerticalDragEnd: (d) {
        if (!c.sheet.isAttached) return;
        final v = d.primaryVelocity ?? 0;
        final sizes = [c.peek, if (SheetSizes.mid > c.peek + 0.02) SheetSizes.mid, c.full];
        final cur = c.sheet.size;
        double target;
        if (v < -500) {
          target = sizes.firstWhere((s) => s > cur + 0.01, orElse: () => sizes.last);
        } else if (v > 500) {
          target = sizes.lastWhere((s) => s < cur - 0.01, orElse: () => sizes.first);
        } else {
          target = sizes.reduce((a, b) => (a - cur).abs() < (b - cur).abs() ? a : b);
        }
        c.sheet.animateTo(target, duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
      },
      child: child,
    );
  }
}
