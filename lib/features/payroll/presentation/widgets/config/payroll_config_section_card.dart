import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_cost_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une rubrique : liseré de sa couleur, son icône, ce qui y est modifié, et
/// « Valeurs par défaut » pour qui modifie.
class PayrollConfigSectionCard extends StatelessWidget {
  final PayrollSettingsSection section;
  final PayrollConfigForm form;
  final List<Widget> children;

  const PayrollConfigSectionCard({
    super.key,
    required this.section,
    required this.form,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = PayrollConfigTexts.section(l10n, section);
    final count = form.draft.countOf(section);
    final resets = !form.readOnly && section != PayrollSettingsSection.history;
    return PayrollEdgeCard(
      edge: look.tone,
      fill: AppColors.surfaceRaised,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              Container(
                width: AppDimensions.payrollCfgIcon,
                height: AppDimensions.payrollCfgIcon,
                decoration: BoxDecoration(
                  color: look.tone.withValues(alpha: 0.12),
                  borderRadius: AppRadius.brMd,
                ),
                child: Icon(look.icon, size: AppSpacing.lg, color: look.tone),
              ),
              Expanded(child: _titles(l10n, look, count)),
              if (resets && !_narrow(context)) _defaults(l10n),
            ],
          ),
          if (resets && _narrow(context))
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _defaults(l10n, flush: true),
            ),
          const Divider(height: 1, color: AppColors.border),
          ...children,
        ],
      ),
    );
  }

  static bool _narrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppDimensions.payrollCfgPopin;

  Widget _titles(AppLocalizations l10n, PayrollSectionLook look, int count) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs / 2,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  look.title,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (look.isNew) _NewPill(l10n.payrollCfgNew),
              if (count > 0)
                PayrollConfigModified(label: l10n.payrollCfgCountShort(count)),
            ],
          ),
          Text(
            look.subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );

  Widget _defaults(AppLocalizations l10n, {bool flush = false}) => TextButton(
    onPressed: () => form.draft.resetToDefaults(section),
    style: TextButton.styleFrom(
      minimumSize: const Size(0, AppDimensions.minTouchTarget),
      padding: flush ? EdgeInsets.zero : null,
      foregroundColor: AppColors.textSecondary,
      textStyle: AppTypography.labelMedium.copyWith(
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
      ),
    ),
    child: Text(l10n.payrollCfgDefaults),
  );
}

class _NewPill extends StatelessWidget {
  final String label;

  const _NewPill(this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    decoration: const BoxDecoration(
      color: AppColors.gestureOkSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(
      label,
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.gestureOk,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
