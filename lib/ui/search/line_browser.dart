import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/stroke_icon.dart';

/// Empty query: quick access to every line, grouped by system.
class LineBrowser extends StatelessWidget {
  const LineBrowser({super.key, required this.onLine});
  final ValueChanged<String> onLine;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom),
      children: [
        for (final m in c.net.modes.keys) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 10),
            child: Row(
              children: [
                ModeIcon(m, size: 22),
                const SizedBox(width: 8),
                Text(
                  c.net.modes[m]!,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final l in c.net.group(m))
                Tooltip(
                  message: l.ends,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => onLine(l.key),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 48),
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(color: l.color, borderRadius: BorderRadius.circular(9)),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          l.code,
                          style: TextStyle(color: l.onColor, fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
