class LabelJob {
  LabelJob(this.key, this.important, this.place);

  final String key;
  final bool important;

  /// Tries to draw the label; [prefer] is the slot from the previous frame.
  /// Returns the slot used, or -1 if it did not fit.
  final int Function(int? prefer) place;
}
