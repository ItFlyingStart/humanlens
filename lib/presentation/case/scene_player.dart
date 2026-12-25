import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/game_case.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../widgets/localized.dart';
import '../widgets/scene_image.dart';
import 'case_step.dart';

/// Shows a scene as captioned moments over a still image.
///
/// Moments advance by themselves or by tapping. With reduced motion or a
/// screen reader they only advance by tapping, so nothing is missed.
class ScenePlayer extends StatefulWidget {
  const ScenePlayer({
    super.key,
    required this.beats,
    required this.assetPath,
    required this.isReplay,
    required this.onDone,
  });

  final List<SceneBeat> beats;
  final String assetPath;
  final bool isReplay;
  final VoidCallback onDone;

  @override
  State<ScenePlayer> createState() => _ScenePlayerState();
}

class _ScenePlayerState extends State<ScenePlayer> {
  int _index = 0;
  bool _playing = true;
  bool _tapOnly = false;
  Timer? _timer;

  /// Runs briefly after a moment advanced by itself. A tap in that time was
  /// aimed at the previous moment, and would skip the new one unseen.
  Timer? _tapGuard;

  bool get _isLast => _index == widget.beats.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tapOnly =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tapGuard?.cancel();
    super.dispose();
  }

  void _schedule() {
    _timer?.cancel();
    if (_tapOnly || !_playing || _isLast) return;
    final caption = context.tr(widget.beats[_index].text);
    _timer = Timer(
      Duration(milliseconds: 2000 + 60 * caption.length),
      _advanceAutomatically,
    );
  }

  void _advanceAutomatically() {
    _tapGuard?.cancel();
    _tapGuard = Timer(const Duration(milliseconds: 700), () {});
    _advance();
  }

  void _onAction() {
    if (_tapGuard?.isActive ?? false) return;
    _isLast ? widget.onDone() : _advance();
  }

  void _advance() {
    setState(() => _index++);
    _schedule();
  }

  void _togglePlaying() {
    setState(() => _playing = !_playing);
    _schedule();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return CaseStep(
      title: l10n.sceneTitle,
      action: FilledButton(
        onPressed: _onAction,
        child: Text(
          !_isLast
              ? l10n.sceneNext
              : widget.isReplay
              ? l10n.sceneReturn
              : l10n.sceneDone,
        ),
      ),
      children: [
        const SizedBox(height: 16),
        SceneImage(widget.assetPath),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Semantics(
              liveRegion: true,
              child: Text(
                context.tr(widget.beats[_index].text),
                style: text.titleMedium,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.sceneProgress(_index + 1, widget.beats.length),
                  style: text.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
              ),
              if (!_tapOnly && !_isLast)
                IconButton(
                  onPressed: _togglePlaying,
                  tooltip: _playing ? l10n.scenePause : l10n.scenePlay,
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
