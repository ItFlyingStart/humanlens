import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Width to height of story pictures.
const double sceneAspectRatio = 4 / 5;

/// A bundled picture. Hidden from screen readers, because the text next to it
/// describes everything the player needs.
class Artwork extends StatelessWidget {
  const Artwork(
    this.path, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.topCenter,
  });

  final String path;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Image.asset(
      path,
      fit: fit,
      alignment: alignment,
      width: constraints.maxWidth,
      height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
      excludeFromSemantics: true,
      // Small pictures, such as medals, are drawn far below their size.
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    ),
  );
}

/// Swaps pictures with a short dissolve in which the new one settles, or at
/// once when the player prefers less motion.
class ArtworkTransition extends StatelessWidget {
  const ArtworkTransition(this.path, {super.key});

  final String path;

  @override
  Widget build(BuildContext context) {
    final picture = SizedBox.expand(key: ValueKey(path), child: Artwork(path));
    if (MediaQuery.disableAnimationsOf(context)) return picture;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.easeOut,
      // The old picture stays opaque below, so the background never shows.
      switchOutCurve: const Threshold(0),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.05, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: picture,
    );
  }
}

/// Darkens artwork toward the bottom of the screen, where the panels are.
class ArtworkFade extends StatelessWidget {
  const ArtworkFade({super.key, this.stops = const [0, 0.16, 0.55, 1]});

  final List<double> stops;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.backgroundBottom.withValues(alpha: 0.7),
          AppColors.backgroundBottom.withValues(alpha: 0),
          AppColors.backgroundBottom.withValues(alpha: 0),
          AppColors.backgroundBottom,
        ],
        stops: stops,
      ),
    ),
    child: const SizedBox.expand(),
  );
}
