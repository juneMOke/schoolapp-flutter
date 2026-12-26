import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/labels/form_field_label.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une valeur en lecture : son libellé, puis sa boîte — « Non renseigné »
/// quand elle manque.
class StaffReadValue extends StatelessWidget {
  final String label;
  final String? value;

  /// Chasse fixe : un matricule, un code.
  final bool mono;

  const StaffReadValue({
    super.key,
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    final value = this.value?.trim() ?? '';
    final l10n = AppLocalizations.of(context)!;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormFieldLabel(
            label: label,
            matchesInputLabel: true,
            labelColor: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.tight),
          Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gridGap,
              vertical: AppSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: AppColors.papier,
              borderRadius: AppRadius.brMd,
            ),
            child: value.isEmpty
                ? Text(
                    l10n.staffValueNotSet,
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  )
                : Text(
                    value,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontFamily: mono ? AppTypography.money.fontFamily : null,
                      fontWeight: mono ? FontWeight.w400 : FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
