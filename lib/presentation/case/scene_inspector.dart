import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/artwork.dart';

/// Shows a picture full screen, to zoom in on faces and details.
class SceneInspector extends StatefulWidget {
  const SceneInspector(this.path, {super.key});

  final String path;

  static Future<void> open(BuildContext context, String path) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => SceneInspector(path),
        ),
      );

  @override
  State<SceneInspector> createState() => _SceneInspectorState();
}

class _SceneInspectorState extends State<SceneInspector> {
  static const _maximumZoom = 4.0;

  final _view = TransformationController();

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  /// Zooms around the middle of what is visible now.
  void _zoomBy(double factor, Size size) {
    final current = _view.value.getMaxScaleOnAxis();
    final scale = (current * factor).clamp(1.0, _maximumZoom);
    final center = size.center(Offset.zero);
    final focus = _view.toScene(center);
    // The picture always keeps covering the whole view.
    final x = (center.dx - focus.dx * scale).clamp(size.width * (1 - scale), 0);
    final y = (center.dy - focus.dy * scale).clamp(
      size.height * (1 - scale),
      0,
    );
    _view.value = Matrix4.identity()
      ..translateByDouble(x.toDouble(), y.toDouble(), 0, 1)
      ..scaleByDouble(scale, scale, scale, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.backgroundBottom,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.inspectHint)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: l10n.close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Column(
                  children: [
                    Expanded(
                      child: ClipRect(
                        child: InteractiveViewer(
                          transformationController: _view,
                          maxScale: _maximumZoom,
                          minScale: 1,
                          child: Artwork(
                            widget.path,
                            fit: BoxFit.contain,
                            alignment: Alignment.center,
                          ),
                        ),
                      ),
                    ),
                    _ZoomButtons(
                      view: _view,
                      maximumZoom: _maximumZoom,
                      onZoom: (factor) => _zoomBy(
                        factor,
                        Size(
                          constraints.maxWidth,
                          constraints.maxHeight - _ZoomButtons.height,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomButtons extends StatelessWidget {
  const _ZoomButtons({
    required this.view,
    required this.maximumZoom,
    required this.onZoom,
  });

  static const height = 72.0;

  final TransformationController view;
  final double maximumZoom;
  final ValueChanged<double> onZoom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: height,
      child: ValueListenableBuilder(
        valueListenable: view,
        builder: (context, transform, _) {
          final scale = transform.getMaxScaleOnAxis();
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.outlined(
                onPressed: scale > 1.01 ? () => onZoom(1 / 1.6) : null,
                tooltip: l10n.inspectZoomOut,
                icon: const Icon(Icons.zoom_out),
              ),
              const SizedBox(width: 24),
              IconButton.outlined(
                onPressed: scale < maximumZoom - 0.01
                    ? () => onZoom(1.6)
                    : null,
                tooltip: l10n.inspectZoomIn,
                icon: const Icon(Icons.zoom_in),
              ),
            ],
          );
        },
      ),
    );
  }
}
