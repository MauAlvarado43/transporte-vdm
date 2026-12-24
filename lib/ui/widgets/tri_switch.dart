import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum TriState { off, some, on }

/// Switch with an intermediate state (system partially visible).
class TriSwitch extends StatelessWidget {
  const TriSwitch({super.key, required this.state, required this.onTap, required this.label});

  final TriState state;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final track = switch (state) {
      TriState.on => AppColors.teal,
      TriState.some => const Color(0xFF397D7A),
      TriState.off => const Color(0xFFCDD5DD),
    };
    final align = switch (state) {
      TriState.on => Alignment.centerRight,
      TriState.some => Alignment.center,
      TriState.off => Alignment.centerLeft,
    };
    return Semantics(
      label: label,
      checked: state == TriState.on,
      mixed: state == TriState.some,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: SizedBox(
          width: 56,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 44,
              height: 26,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(13)),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                alignment: align,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Color(0x42223246), blurRadius: 3, offset: Offset(0, 1))],
                  ),
                  child: state == TriState.some
                      ? Center(child: Container(width: 9, height: 2, color: const Color(0xFF397D7A)))
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
