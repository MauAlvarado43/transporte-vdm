import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

/// The single shadow used by everything floating over the map.
const floatShadow = [BoxShadow(color: Color(0x2E0B1E33), blurRadius: 4, offset: Offset(0, 1))];

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.teal,
    primary: AppColors.navy,
    secondary: AppColors.teal,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: appFont,
    scaffoldBackgroundColor: AppColors.canvas,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink, fontFamily: appFont),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.link,
        minimumSize: const Size(48, 44),
        textStyle: const TextStyle(fontFamily: appFont, fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.teal : null),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, space: 1, thickness: 1),
    tooltipTheme: const TooltipThemeData(
      textStyle: TextStyle(fontFamily: appFont, color: Colors.white, fontSize: 13),
    ),
  );
}
