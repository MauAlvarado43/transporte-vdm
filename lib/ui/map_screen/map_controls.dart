import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../theme/app_colors.dart';
import '../widgets/glyphs.dart';
import '../widgets/round_button.dart';
import '../widgets/stroke_icon.dart';
import 'scale_bar.dart';

/// Controls floating above the sheet: location, framing, scale and credits.
class MapControls extends StatelessWidget {
  const MapControls({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return ValueListenableBuilder<double>(
      valueListenable: c.sheetPx,
      builder: (context, px, _) {
        final h = MediaQuery.sizeOf(context).height;
        final hidden = px > h * .62;
        return Stack(
          children: [
            Positioned(
              right: 12,
              bottom: px + 12,
              child: IgnorePointer(
                ignoring: hidden,
                child: AnimatedOpacity(
                  opacity: hidden ? 0 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: Column(
                    children: [
                      RoundButton(
                        size: 48,
                        tooltip: 'Mi ubicación',
                        onTap: () async {
                          final ok = await c.showMyLocation();
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(content: Text(c.locationError ?? 'Sin ubicación.')));
                          }
                        },
                        child: Icon(
                          c.myPos != null ? Icons.my_location_rounded : Icons.location_searching_rounded,
                          color: c.myPos != null ? const Color(0xFF1A73E8) : AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      RoundButton(
                        size: 48,
                        tooltip: c.fitLabel,
                        onTap: c.fitContext,
                        child: const StrokeIcon(Glyphs.fit, size: 22),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: px + 8,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: hidden ? 0 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScaleBar(camera: c),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xCCFFFFFF),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('© OpenStreetMap', style: TextStyle(fontSize: 11, color: Color(0xFF4F6377))),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
