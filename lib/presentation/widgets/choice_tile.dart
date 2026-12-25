import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// A selectable answer: a checkbox, or a radio button when [singleChoice].
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.text,
    required this.selected,
    required this.singleChoice,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final bool singleChoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = switch ((singleChoice, selected)) {
      (true, true) => Icons.radio_button_checked,
      (true, false) => Icons.radio_button_unchecked,
      (false, true) => Icons.check_box,
      (false, false) => Icons.check_box_outline_blank,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MergeSemantics(
        child: Semantics(
          checked: selected,
          inMutuallyExclusiveGroup: singleChoice,
          child: Material(
            color: selected ? AppColors.surface : AppColors.glass,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(cornerRadius),
              side: BorderSide(
                color: selected ? AppColors.accent : AppColors.outline,
                width: selected ? 2 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        color: selected
                            ? AppColors.accent
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          text,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
