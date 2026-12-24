import 'package:flutter/material.dart';

class SheetContent {
  SheetContent({required this.id, required this.header, required this.body, this.dividerBelowHeader = true});

  /// Changes with the page, so scrolling restarts at the top.
  final String id;
  final Widget header;
  final List<Widget> body;
  final bool dividerBelowHeader;
}
