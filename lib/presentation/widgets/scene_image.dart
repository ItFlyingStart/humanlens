import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// The still image of a scene. Hidden from screen readers, because the
/// briefing and captions describe everything the player needs.
class SceneImage extends StatelessWidget {
  const SceneImage(this.assetPath, {super.key});

  final String assetPath;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(cornerRadius),
    child: AspectRatio(
      aspectRatio: 340 / 230,
      child: ColoredBox(
        color: AppColors.surface,
        child: SvgPicture.asset(
          assetPath,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );
}
