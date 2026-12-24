import 'package:flutter/material.dart';

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 6),
    child: Center(
      child: Container(
        width: 38,
        height: 4.5,
        decoration: BoxDecoration(color: const Color(0xFFCDD5DD), borderRadius: BorderRadius.circular(3)),
      ),
    ),
  );
}
