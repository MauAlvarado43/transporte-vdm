import 'package:flutter/material.dart';

import '../../../data/transit/transit_line.dart';
import '../../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';

class TripSelector extends StatelessWidget {
  const TripSelector({super.key, required this.line});
  final TransitLine line;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final label = c.dir < 0 ? 'Todos' : line.trips[c.dir].way;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFFC6D1DC)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          final picked = await showModalBottomSheet<int>(
            context: context,
            showDragHandle: true,
            backgroundColor: Colors.white,
            isScrollControlled: true,
            builder: (ctx) => SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .7),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 12),
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
                      child: Text('Sentido o ramal', style: AppText.title),
                    ),
                    for (final i in [-1, ...line.trips.map((t) => t.index)])
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                        title: Text(i < 0 ? 'Todos' : line.trips[i].way, style: AppText.item),
                        subtitle: i < 0 ? null : Text('${line.trips[i].stations.length} paradas', style: AppText.meta),
                        trailing: c.dir == i ? const Icon(Icons.check_rounded, color: AppColors.teal) : null,
                        selected: c.dir == i,
                        selectedTileColor: const Color(0xFFE6F3F0),
                        onTap: () => Navigator.pop(ctx, i),
                      ),
                  ],
                ),
              ),
            ),
          );
          if (picked != null && picked != c.dir) c.setDir(picked);
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Sentido', style: AppText.meta),
                    Text(label, style: AppText.item),
                  ],
                ),
              ),
              const Icon(Icons.unfold_more_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
