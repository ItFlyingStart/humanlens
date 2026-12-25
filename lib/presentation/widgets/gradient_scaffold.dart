import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A full-screen page, with [background] artwork behind the safe area.
class GradientScaffold extends StatelessWidget {
  const GradientScaffold({super.key, this.background, required this.child});

  final Widget? background;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.backgroundTop, AppColors.backgroundBottom],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ?background,
          SafeArea(child: child),
        ],
      ),
    ),
  );
}
