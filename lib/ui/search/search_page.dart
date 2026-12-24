import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/line_badge.dart';
import '../widgets/result_tile.dart';
import '../widgets/section_label.dart';
import 'line_browser.dart';

void openSearch(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => const SearchPage(),
      transitionsBuilder: (_, a, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, .03),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    ),
  );
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _text = TextEditingController();
  VoidCallback? _first;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _go(VoidCallback action) {
    FocusScope.of(context).unfocus();
    Navigator.pop(context);
    // A search result starts fresh, without the previously open line.
    AppScope.read(context).openHome();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final q = _text.text;
    final r = c.search(q);
    _first = r.stations.isNotEmpty
        ? () => _go(() => c.pick(r.stations.first))
        : r.lines.isNotEmpty
        ? () => _go(() => c.openLine(r.lines.first.key))
        : r.areas.isNotEmpty
        ? () => _go(() => c.goToArea(r.areas.first))
        : null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        titleSpacing: 0,
        shape: const Border(bottom: BorderSide(color: AppColors.line)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Volver al mapa',
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _text,
          autofocus: true,
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 17, color: AppColors.ink),
          decoration: const InputDecoration(hintText: 'Estación, línea o zona', border: InputBorder.none),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _first?.call(),
        ),
        actions: [
          if (q.isNotEmpty)
            IconButton(
              tooltip: 'Borrar',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(_text.clear),
            ),
        ],
      ),
      body: q.trim().isEmpty
          ? LineBrowser(onLine: (k) => _go(() => c.openLine(k)))
          : r.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Sin resultados. Prueba con otra parte del nombre o con una clave como MB4.',
                style: TextStyle(fontSize: 15, color: AppColors.muted, height: 1.5),
              ),
            )
          : ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                if (r.stations.isNotEmpty) ...[
                  const SectionLabel('Estaciones y paradas', top: 16),
                  for (final s in r.stations)
                    ResultTile(
                      leading: LineBadge(s.line),
                      title: s.name,
                      subtitle: s.line.ends,
                      onTap: () => _go(() => c.pick(s)),
                    ),
                ],
                if (r.lines.isNotEmpty) ...[
                  const SectionLabel('Líneas'),
                  for (final l in r.lines)
                    ResultTile(
                      leading: LineBadge(l),
                      title: l.title,
                      subtitle: l.ends,
                      onTap: () => _go(() => c.openLine(l.key)),
                    ),
                ],
                if (r.areas.isNotEmpty) ...[
                  const SectionLabel('Alcaldías y municipios'),
                  for (final a in r.areas)
                    ResultTile(
                      leading: const SizedBox(width: 40, child: Icon(Icons.place_outlined, color: AppColors.muted)),
                      title: a.name,
                      onTap: () => _go(() => c.goToArea(a)),
                    ),
                ],
              ],
            ),
    );
  }
}
