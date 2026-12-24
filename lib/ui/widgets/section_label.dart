import 'package:flutter/material.dart';

import '../theme/app_text.dart';

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.top = 24});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 4),
    child: Semantics(header: true, child: Text(text, style: AppText.heading)),
  );
}
