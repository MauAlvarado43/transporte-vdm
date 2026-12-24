import 'package:flutter/material.dart';

import '../../state/app_controller.dart';

Widget pageHeader(AppController c, {required String backLabel, required Widget child}) => Padding(
  padding: const EdgeInsets.fromLTRB(4, 0, 16, 12),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      IconButton(onPressed: c.back, tooltip: backLabel, icon: const Icon(Icons.arrow_back_rounded)),
      const SizedBox(width: 4),
      Expanded(
        child: Padding(padding: const EdgeInsets.only(top: 6), child: child),
      ),
    ],
  ),
);
