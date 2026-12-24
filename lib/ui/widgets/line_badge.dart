import 'package:flutter/material.dart';

import '../../data/transit/transit_line.dart';

/// Badge in the line's color.
class LineBadge extends StatelessWidget {
  const LineBadge(this.line, {super.key, this.full = true, this.small = false});

  final TransitLine line;
  final bool full;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: small ? 34 : 40),
      height: small ? 22 : 28,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: line.color, borderRadius: BorderRadius.circular(small ? 5 : 7)),
      child: Center(
        widthFactor: 1,
        child: Text(
          full ? line.code : line.short,
          style: TextStyle(color: line.onColor, fontWeight: FontWeight.w700, fontSize: small ? 12 : 14),
        ),
      ),
    );
  }
}
