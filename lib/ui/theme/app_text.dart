import 'package:flutter/material.dart';

import 'app_colors.dart';

const appFont = 'Barlow';

/// Type scale: two weights (400 and 700); size carries the hierarchy.
abstract final class AppText {
  static const title = TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.2, color: AppColors.ink);
  static const heading = TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.3, color: AppColors.ink);
  static const item = TextStyle(fontSize: 16, height: 1.3, color: AppColors.ink);
  static const itemStrong = TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.3, color: AppColors.ink);
  static const body = TextStyle(fontSize: 15, height: 1.5, color: AppColors.ink);
  static const meta = TextStyle(fontSize: 14, height: 1.4, color: AppColors.muted);
}
