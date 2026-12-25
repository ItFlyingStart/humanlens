import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/game_case.dart';
import '../../domain/journey.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/headings.dart';

/// An illustrated map with one building per location.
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

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 350 / 280,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(cornerRadius),
      child: CustomPaint(
        painter: const _RoadPainter(),
        child: Stack(
          children: [
            for (final location in journey.locations)
              Align(
                alignment: switch (location) {
                  CaseLocation.cafe => const Alignment(-0.85, -0.75),
                  CaseLocation.office => const Alignment(0.85, -0.25),
                  CaseLocation.park => const Alignment(-0.5, 0.85),
                },
                child: FractionallySizedBox(
                  widthFactor: 0.4,
                  heightFactor: 0.4,
                  child: _Building(
                    location: location,
                    isOpen: journey.isUnlocked(location),
                    isSelected: location == selected,
                    onTap: () => onSelect(location),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Building extends StatelessWidget {
  const _Building({
    required this.location,
    required this.isOpen,
    required this.isSelected,
    required this.onTap,
  });

  final CaseLocation location;
  final bool isOpen;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = locationName(l10n, location);
    return Semantics(
      button: true,
      // Read in the order the locations open, not by position on the map.
      sortKey: OrdinalSortKey(location.index.toDouble()),
      selected: isSelected,
      label: isOpen ? name : l10n.locationLocked(name),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: switch (location) {
          CaseLocation.cafe => AppColors.cafe,
          CaseLocation.office => AppColors.office,
          CaseLocation.park => AppColors.park,
        },
        shape: _HouseShape(
          side: isSelected
              ? const BorderSide(color: AppColors.textPrimary, width: 4)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 34, 10, 10),
            // The full-size name is shown below the map once selected.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  if (!isOpen)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.lock,
                        size: 18,
                        color: AppColors.onLocation,
                      ),
                    ),
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.onLocation,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A box with a pointed roof.
class _HouseShape extends OutlinedBorder {
  const _HouseShape({super.side});

  static const _roofHeight = 28.0;

  @override
  _HouseShape copyWith({BorderSide? side}) =>
      _HouseShape(side: side ?? this.side);

  @override
  ShapeBorder scale(double t) => _HouseShape(side: side.scale(t));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()
    ..moveTo(rect.left, rect.top + _roofHeight)
    ..lineTo(rect.center.dx, rect.top)
    ..lineTo(rect.right, rect.top + _roofHeight)
    ..lineTo(rect.right, rect.bottom)
    ..lineTo(rect.left, rect.bottom)
    ..close();

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect.deflate(side.width / 2)), side.toPaint());
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(AppColors.cityGround, BlendMode.src);
    final road = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.66,
        size.width * 0.5,
        size.height * 0.36,
      )
      ..quadraticBezierTo(
        size.width * 0.54,
        size.height * 0.08,
        size.width,
        size.height * 0.1,
      )
      ..moveTo(size.width * 0.38, size.height * 0.6)
      ..quadraticBezierTo(
        size.width * 0.7,
        size.height * 0.82,
        size.width,
        size.height * 0.86,
      );
    canvas.drawPath(
      road,
      Paint()
        ..color = AppColors.cityRoad
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20,
    );
  }

  @override
  bool shouldRepaint(_RoadPainter oldDelegate) => false;
}
