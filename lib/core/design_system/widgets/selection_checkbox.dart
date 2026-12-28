import 'package:material_ui/material_ui.dart';
import 'package:melora/core/design_system/radius/app_radius.dart';
import 'package:melora/core/design_system/spacing/app_spacing.dart';
import 'package:melora/core/design_system/theme/melora_theme_extension.dart';

class SelectionCheckbox extends StatelessWidget {
  const SelectionCheckbox({
    super.key,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool selected;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.meloraColors;

    return Semantics(
      checked: selected,
      label: semanticLabel,
      child: InkWell(
        onTap: () => onChanged(!selected),
        borderRadius: AppRadius.checkboxRadius,
        child: SizedBox(
          width: AppSpacing.minTouchTarget,
          height: AppSpacing.minTouchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              width: AppSpacing.checkboxSize,
              height: AppSpacing.checkboxSize,
              decoration: BoxDecoration(
                color: selected ? colors.primary : colors.surfaceSubtle,
                borderRadius: AppRadius.checkboxRadius,
              ),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: colors.onPrimary,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
