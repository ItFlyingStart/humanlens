import 'package:material_ui/material_ui.dart';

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
  });

  final String title;

  final List<Widget> children;
  final Widget action;

  @override
  Widget build(BuildContext context) => Semantics(
    scopesRoute: true,
    namesRoute: true,
    explicitChildNodes: true,
    label: title,
    child: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [ScreenHeading(title), ...children],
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
