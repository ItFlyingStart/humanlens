import 'package:material_ui/material_ui.dart';

import '../widgets/glass_panel.dart';
import '../widgets/headings.dart';

/// One step of a case: a heading and scrollable content, with the main
/// [action] always visible below it.
///
/// Screen readers announce [title] when the step appears, as they would for a
/// new screen, because the steps replace each other within one route.
class CaseStep extends StatelessWidget {
  const CaseStep({
    super.key,
    required this.title,
    required this.children,
    required this.action,
  }) : _inPanel = false;

  /// Puts everything in one panel at the bottom, so the picture behind it
  /// stays visible. The panel grows upward when the text is larger.
  const CaseStep.overPicture({
    super.key,
    required this.title,
    required this.children,
    required this.action,
  }) : _inPanel = true;

  final String title;
  final List<Widget> children;
  final Widget action;
  final bool _inPanel;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [ScreenHeading(title), ...children],
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Align(
                    alignment: _inPanel
                        ? Alignment.bottomCenter
                        : Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                      child: _inPanel ? GlassPanel(child: content) : content,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: action,
          ),
        ],
      ),
    );
  }
}
