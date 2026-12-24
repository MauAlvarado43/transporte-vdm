import 'package:flutter/material.dart';

import '../theme/app_text.dart';

class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppText.item)),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}
