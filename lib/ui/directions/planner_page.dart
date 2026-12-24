import 'package:flutter/material.dart';

import '../../routing/place.dart';
import '../../state/app_controller.dart';
import '../../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../widgets/endpoint_mark.dart';
import '../widgets/hint.dart';
import '../widgets/line_badge.dart';
import '../widgets/result_tile.dart';

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key});

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  final _fromText = TextEditingController();
  final _toText = TextEditingController();
  final _fromFocus = FocusNode();
  final _toFocus = FocusNode();
  bool _editingFrom = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    final c = AppScope.read(context);
    _fromText.text = c.from?.label ?? '';
    _toText.text = c.to?.label ?? '';
    _editingFrom = c.from == null && c.to != null;
    _fromFocus.addListener(() {
      if (_fromFocus.hasFocus) setState(() => _editingFrom = true);
    });
    _toFocus.addListener(() {
      if (_toFocus.hasFocus) setState(() => _editingFrom = false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final node = _editingFrom ? _fromFocus : _toFocus;
      node.requestFocus();
      final t = _editingFrom ? _fromText : _toText;
      t.selection = TextSelection(baseOffset: 0, extentOffset: t.text.length);
    });
  }

  @override
  void dispose() {
    _fromText.dispose();
    _toText.dispose();
    _fromFocus.dispose();
    _toFocus.dispose();
    super.dispose();
  }

  TextEditingController get _active => _editingFrom ? _fromText : _toText;

  /// Typed text, or empty when the field only shows the chosen place.
  String _query(AppController c) {
    final chosen = _editingFrom ? c.from : c.to;
    final t = _active.text;
    return chosen != null && t == chosen.label ? '' : t;
  }

  void _choose(Place p) {
    final c = AppScope.read(context);
    if (_editingFrom) {
      c.setFrom(p);
      _fromText.text = p.label;
    } else {
      c.setTo(p);
      _toText.text = p.label;
    }
    if (c.from != null && c.to != null) {
      FocusScope.of(context).unfocus();
      Navigator.pop(context);
      c.showRoutes();
      return;
    }
    final next = c.from == null ? _fromFocus : _toFocus;
    next.requestFocus();
    setState(() {});
  }

  Future<void> _useMyLocation() async {
    final c = AppScope.read(context);
    setState(() => _locating = true);
    final ok = await c.locate();
    if (!mounted) return;
    setState(() => _locating = false);
    if (ok) {
      _choose(c.myPlace!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(c.locationError ?? 'Sin ubicación.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final q = _query(c);
    final results = c.searchPlaces(q);
    final other = _editingFrom ? c.to : c.from;

    Widget field(TextEditingController t, FocusNode f, String hint, Widget mark) => Row(
      children: [
        SizedBox(width: 24, child: Center(child: mark)),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: t,
            focusNode: f,
            textInputAction: TextInputAction.search,
            style: AppText.item,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (results.isNotEmpty) _choose(results.first);
            },
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              filled: true,
              fillColor: const Color(0xFFF2F5F8),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.teal, width: 2),
              ),
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Cómo llegar', style: AppText.heading),
        actions: [
          IconButton(
            tooltip: 'Invertir',
            icon: const Icon(Icons.swap_vert_rounded),
            onPressed: () {
              final f = c.from, t = c.to;
              c.setFrom(t);
              c.setTo(f);
              setState(() {
                _fromText.text = t?.label ?? '';
                _toText.text = f?.label ?? '';
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 16, 12),
            child: Column(
              children: [
                field(_fromText, _fromFocus, 'Desde', const EndpointMark.origin()),
                const SizedBox(height: 8),
                field(_toText, _toFocus, 'Hasta', const EndpointMark.destination()),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                if (q.isEmpty && other?.kind != PlaceKind.myLocation)
                  ResultTile(
                    leading: _locating
                        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                        : const Icon(Icons.my_location_rounded, color: Color(0xFF1A73E8)),
                    title: 'Mi ubicación',
                    onTap: _locating ? () {} : _useMyLocation,
                  ),
                for (final p in results)
                  ResultTile(
                    leading: p.kind == PlaceKind.station
                        ? LineBadge(p.station!.line)
                        : const Icon(Icons.place_outlined, color: AppColors.muted),
                    title: p.label,
                    subtitle: p.detail,
                    onTap: () => _choose(p),
                  ),
                if (q.isNotEmpty && results.isEmpty)
                  const Hint('Sin resultados. Prueba con una estación, colonia o municipio.', top: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
