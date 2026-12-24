import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.child, required this.onTap, required this.tooltip, this.size = 52});
  final Widget child;
  final VoidCallback onTap;
  final String tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: floatShadow),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
