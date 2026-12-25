import 'dart:ui';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/game_case.dart';
import '../../domain/journey.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_art.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/artwork.dart';
import '../widgets/headings.dart';

IconData locationIcon(CaseLocation location) => switch (location) {
  CaseLocation.cafe => Icons.local_cafe,
  CaseLocation.office => Icons.work,
  CaseLocation.park => Icons.park,
};

/// An illustrated map with a marker per location. A golden route runs to the
/// locations that are open, and grows when a new one opens.
class CityMap extends StatelessWidget {
  const CityMap({
    super.key,
    required this.journey,
    required this.selected,
    required this.onSelect,
  });

  final Journey journey;
  final CaseLocation? selected;
  final ValueChanged<CaseLocation> onSelect;

  /// Where a location lies on the picture, as a share of its size.
  static Offset positionOf(CaseLocation location) => switch (location) {
    CaseLocation.cafe => const Offset(0.22, 0.16),
    CaseLocation.office => const Offset(0.7, 0.42),
    CaseLocation.park => const Offset(0.3, 0.76),
  };

  @override
  Widget build(BuildContext context) {
    final locations = journey.locations;
    final open = locations.where(journey.isUnlocked).length;
    return AspectRatio(
      aspectRatio: 0.9,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(cornerRadius),
          border: Border.all(color: AppColors.panelEdge),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(cornerRadius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Artwork(AppArt.cityMap, alignment: Alignment.center),
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0, end: open - 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 1200),
                curve: Curves.easeInOut,
                builder: (context, reached, _) => CustomPaint(
                  painter: _RoutePainter(
                    stops: [for (final l in locations) positionOf(l)],
                    reached: reached,
                  ),
                ),
              ),
              for (final location in locations)
                CustomSingleChildLayout(
                  delegate: _MarkerPosition(positionOf(location)),
                  child: _Marker(
                    location: location,
                    isOpen: journey.isUnlocked(location),
                    isSelected: location == selected,
                    onTap: () => onSelect(location),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Puts the middle of a marker's circle on [position].
class _MarkerPosition extends SingleChildLayoutDelegate {
  const _MarkerPosition(this.position);

  final Offset position;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    position.dx * size.width - childSize.width / 2,
    position.dy * size.height - _Marker.circleSize / 2,
  );

  @override
  bool shouldRelayout(_MarkerPosition oldDelegate) =>
      oldDelegate.position != position;
}

class _Marker extends StatelessWidget {
  const _Marker({
    required this.location,
    required this.isOpen,
    required this.isSelected,
    required this.onTap,
  });

  static const circleSize = 60.0;

  final CaseLocation location;
  final bool isOpen;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = locationName(l10n, location);
    final edge = isOpen ? AppColors.accent : AppColors.outline;
    return Semantics(
      button: true,
      // Read in the order the locations open, not by position on the map.
      sortKey: OrdinalSortKey(location.index.toDouble()),
      selected: isSelected,
      label: isOpen ? name : l10n.locationLocked(name),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 104,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.backgroundBottom,
                  border: Border.all(color: edge, width: isSelected ? 4 : 2),
                  boxShadow: [
                    if (isSelected)
                      const BoxShadow(
                        color: AppColors.accent,
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Icon(
                  isOpen ? locationIcon(location) : Icons.lock,
                  size: 28,
                  color: isOpen ? AppColors.accent : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.backgroundBottom,
                  borderRadius: BorderRadius.circular(cornerRadius),
                  border: Border.all(color: AppColors.panelEdge),
                ),
                // The full-size name is shown below the map once selected.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The route between [stops]: golden as far as [reached], dotted after that.
class _RoutePainter extends CustomPainter {
  const _RoutePainter({required this.stops, required this.reached});

  final List<Offset> stops;

  /// Number of sections travelled, with a fraction while it grows.
  final double reached;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i + 1 < stops.length; i++) {
      final from = stops[i].scale(size.width, size.height);
      final to = stops[i + 1].scale(size.width, size.height);
      final bend = Offset(size.width * 0.5, from.dy * 0.75 + to.dy * 0.25);
      final metric =
          (Path()
                ..moveTo(from.dx, from.dy)
                ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy))
              .computeMetrics()
              .single;
      final done = metric.length * clampDouble(reached - i, 0, 1);
      _drawGolden(canvas, metric.extractPath(0, done));
      final dot = Paint()..color = AppColors.textMuted;
      for (var at = done; at < metric.length; at += 12) {
        canvas.drawCircle(metric.getTangentForOffset(at)!.position, 2.2, dot);
      }
    }
  }

  void _drawGolden(Canvas canvas, Path path) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawPath(
        path,
        line
          ..color = AppColors.accent.withValues(alpha: 0.45)
          ..strokeWidth = 12
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      )
      ..drawPath(
        path,
        line
          ..color = AppColors.buttonStart
          ..strokeWidth = 4
          ..maskFilter = null,
      );
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.reached != reached ||
      oldDelegate.stops.length != stops.length;
}
