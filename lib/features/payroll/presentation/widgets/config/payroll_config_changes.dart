import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Avant → après, un réglage par ligne : le récapitulatif et l'historique.
class PayrollConfigChanges extends StatelessWidget {
  final List<PayrollSettingChange> changes;

  const PayrollConfigChanges({super.key, required this.changes});

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, change) in changes.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.border),
          _row(context, change),
        ],
      ],
    ),
  );

  Widget _row(BuildContext context, PayrollSettingChange change) {
    final l10n = AppLocalizations.of(context)!;
    final label = PayrollConfigTexts.field(l10n, change.field);
    final before = PayrollConfigTexts.value(l10n, change.field, change.before);
    final after = PayrollConfigTexts.value(l10n, change.field, change.after);
    final name = Text(
      label,
      style: AppTypography.labelLarge.copyWith(
        color: AppColors.financeInk,
        fontWeight: FontWeight.w600,
      ),
    );
    final values = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: before,
            style: const TextStyle(
              color: AppColors.textMutedAa,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const TextSpan(
            text: '  →  ',
            style: TextStyle(color: AppColors.orDoux),
          ),
          TextSpan(
            text: after,
            style: const TextStyle(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      style: AppTypography.bodyMedium,
    );
    return Semantics(
      label: l10n.payrollCfgRecapArrow(label, before, after),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: PayrollWindow.isNarrow(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [name, values],
              )
            : Row(
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: name),
                  Expanded(child: values),
                ],
              ),
      ),
    );
  }
}
