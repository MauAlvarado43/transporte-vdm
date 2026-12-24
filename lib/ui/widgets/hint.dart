import 'package:flutter/material.dart';

import '../theme/app_text.dart';

class Hint extends StatelessWidget {
  const Hint(this.text, {super.key, this.top = 8});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Text(text, style: AppText.meta),
  );
}
