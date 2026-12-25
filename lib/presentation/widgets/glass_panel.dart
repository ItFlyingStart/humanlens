import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// A translucent panel with a thin gold edge, for text over artwork.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    this.padding = const EdgeInsets.all(16),
    required this.child,
  });

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.glass,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(cornerRadius),
      side: const BorderSide(color: AppColors.panelEdge),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: padding, child: child),
  );
}
