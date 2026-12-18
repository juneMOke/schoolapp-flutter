import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un choix exclusif en pastilles qui passent à la ligne (moyen, opérateur).
class CollectChoiceRow<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  const CollectChoiceRow({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final (v, label) in options)
        ChoiceChip(
          label: Text(label),
          selected: v == value,
          onSelected: (_) => onChanged(v),
          showCheckmark: false,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          labelStyle: AppTypography.labelMedium.copyWith(
            color: v == value ? AppColors.textOnDark : AppColors.textPrimary,
            fontWeight: v == value ? FontWeight.w700 : FontWeight.w500,
          ),
          selectedColor: AppColors.bleuArdoise,
          backgroundColor: AppColors.surfaceAlt,
          side: const BorderSide(color: AppColors.border),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
          visualDensity: VisualDensity.standard,
        ),
    ],
  );
}
