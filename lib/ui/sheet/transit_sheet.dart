import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../../state/sheet_sizes.dart';
import '../theme/app_colors.dart';
import 'sheet_drag_area.dart';
import 'sheet_handle.dart';
import 'sheet_router.dart';

/// Draggable bottom sheet with three stops: peek, mid and full.
class TransitSheet extends StatelessWidget {
  const TransitSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return DraggableScrollableSheet(
      controller: c.sheet,
      initialChildSize: c.peek,
      minChildSize: c.peek,
      maxChildSize: c.full,
      snap: true,
      snapSizes: SheetSizes.snaps,
      builder: (context, scroll) {
        final content = buildSheetContent(context, c);
        final bottom = MediaQuery.paddingOf(context).bottom;
        return DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [BoxShadow(color: Color(0x240B1E33), blurRadius: 8, offset: Offset(0, -1))],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Column(
              children: [
                SheetDragArea(
                  controller: c,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [const SheetHandle(), content.header]),
                ),
                if (content.dividerBelowHeader) const Divider(),
                Expanded(
                  child: ListView(
                    key: ValueKey(content.id),
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    children: content.body,
                  ),
                ),
                // Content ends above the system navigation buttons.
                SizedBox(height: bottom),
              ],
            ),
          ),
        );
      },
    );
  }
}
