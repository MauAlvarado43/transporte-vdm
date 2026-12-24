import 'package:flutter/material.dart';

import '../theme/app_text.dart';

/// Tappable row: optional badge, text and a trailing fact.
class ResultTile extends StatelessWidget {
  const ResultTile({super.key, this.leading, required this.title, this.subtitle, this.trailing, required this.onTap});

  final Widget? leading;
  final String title;
  final String? subtitle;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              if (leading != null)
                SizedBox(
                  width: 62,
                  child: Align(alignment: Alignment.centerLeft, child: leading),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppText.item),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(subtitle!, style: AppText.meta),
                      ),
                  ],
                ),
              ),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(trailing!, style: AppText.meta),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
