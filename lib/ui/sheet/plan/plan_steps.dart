import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../routing/legs.dart';
import '../../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/line_badge.dart';
import 'plan_rails.dart';

/// Itinerary row with its rail on the left.
class _Step extends StatelessWidget {
  const _Step({required this.rail, required this.child});
  final CustomPainter rail;
  final Widget child;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 28, child: CustomPaint(painter: rail)),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    ),
  );
}

class PointStep extends StatelessWidget {
  const PointStep({super.key, required this.origin, required this.title});
  final bool origin;
  final String title;

  @override
  Widget build(BuildContext context) => _Step(
    rail: PointRail(origin),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(title, style: AppText.itemStrong),
    ),
  );
}

class WalkStep extends StatelessWidget {
  const WalkStep({super.key, required this.leg, required this.last, required this.to});
  final WalkLeg leg;
  final bool last;
  final String to;

  @override
  Widget build(BuildContext context) {
    final where = leg.toStation?.name ?? to;
    final text = leg.transfer
        ? 'Transbordo en $where'
        : last
        ? 'Camina hasta tu destino'
        : 'Camina hasta $where';
    return _Step(
      rail: WalkRail(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: AppText.item),
            Text('${formatMinutes(leg.minutes)}, ${formatMeters(leg.meters)}', style: AppText.meta),
          ],
        ),
      ),
    );
  }
}

class RideStep extends StatefulWidget {
  const RideStep({super.key, required this.leg});
  final RideLeg leg;

  @override
  State<RideStep> createState() => _RideStepState();
}

class _RideStepState extends State<RideStep> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    final l = widget.leg;
    final middle = l.stops.length - 2;
    final c = AppScope.read(context);
    return _Step(
      rail: RideRail(l.line.color),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => c.pick(l.board),
              child: Text(l.board.name, style: AppText.itemStrong),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                LineBadge(l.line, small: true),
                const SizedBox(width: 8),
                Expanded(child: Text('Dirección ${l.headsign}', style: AppText.item)),
              ],
            ),
            if (l.also.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('También sirve ${l.also.map((o) => o.code).join(' o ')}', style: AppText.meta),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '${formatMinutes(l.ride)} de viaje, espera de unos ${l.wait.round()} min',
                style: AppText.meta,
              ),
            ),
            if (middle > 0)
              TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 40)),
                onPressed: () => setState(() => open = !open),
                child: Text(
                  open
                      ? 'Ocultar paradas'
                      : middle == 1
                      ? '1 parada intermedia'
                      : '$middle paradas intermedias',
                ),
              ),
            AnimatedSize(
              duration: const Duration(milliseconds: 160),
              alignment: Alignment.topCenter,
              child: open
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final s in l.stops.sublist(1, l.stops.length - 1))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(s.name, style: AppText.meta.copyWith(color: AppColors.ink)),
                          ),
                        const SizedBox(height: 4),
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => c.pick(l.alight),
              child: Text('Bájate en ${l.alight.name}', style: AppText.itemStrong),
            ),
          ],
        ),
      ),
    );
  }
}
