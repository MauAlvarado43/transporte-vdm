import 'app_state.dart';
import 'map_framing.dart';

/// Which lines are drawn, plus map layer toggles.
mixin LineFilters on AppStateBase, MapFraming {
  void toggleLine(String k) {
    if (!display.remove(k)) display.add(k);
    notifyListeners();
  }

  void setAll(bool on) {
    display = on ? {for (final l in net.lines) l.key} : {};
    notifyListeners();
  }

  void toggleMode(String m) {
    final ks = net.group(m).map((l) => l.key);
    final on = ks.any(visible);
    for (final k in ks) {
      on ? display.remove(k) : display.add(k);
    }
    notifyListeners();
  }

  void solo(String m) {
    display = net.group(m).map((l) => l.key).toSet();
    notifyListeners();
    animateSheetTo(peek);
    fitVisible(sheet: peek);
  }

  void setExpanded(String? m) {
    expandedMode = expandedMode == m ? null : m;
    notifyListeners();
  }

  void setLabels(bool v) {
    labels = v;
    notifyListeners();
  }

  void setStreets(bool v) {
    streets = v;
    notifyListeners();
  }
}
