import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_impact.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_changes.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Avant d'enregistrer : chaque réglage avant → après, et l'effet sur la paie
/// en préparation. Rend `true` quand la direction confirme.
class PayrollConfigRecapPopin extends StatefulWidget {
  final List<PayrollSettingChange> changes;
  final PayrollSettingsImpact impact;

  /// Une déclaration sans plafond s'ouvre : elle se confirme à part.
  final bool unlimited;

  const PayrollConfigRecapPopin({
    super.key,
    required this.changes,
    required this.impact,
    required this.unlimited,
  });

  static Future<bool> show(
    BuildContext context,
    PayrollConfigRecapPopin popin,
  ) async => await showKubaPopin<bool>(context, popin) ?? false;

  @override
  State<PayrollConfigRecapPopin> createState() =>
      _PayrollConfigRecapPopinState();
}

class _PayrollConfigRecapPopinState extends State<PayrollConfigRecapPopin> {
  bool _confirmed = false;

  bool get _open => !widget.unlimited || _confirmed;

  void _submit() => Navigator.of(context).pop(true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      width: AppDimensions.payrollCfgPopin,
      overtitle: l10n.payrollCfgSave,
      title: l10n.payrollCfgRecapTitle(widget.changes.length),
      onSubmit: _open ? _submit : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          PayrollConfigChanges(changes: widget.changes),
          _impact(l10n),
          if (widget.unlimited)
            CheckboxListTile(
              value: _confirmed,
              onChanged: (value) => setState(() => _confirmed = value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              tileColor: AppColors.gestureWarnSoft,
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.brLg),
              title: Text(
                l10n.payrollCfgRecapNoLimit,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.presenceMarkLateInk,
                ),
              ),
            ),
          PayrollConfigHint(l10n.payrollCfgRecapKeep),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.payrollCfgRecapReview,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KubaButton(
          label: l10n.payrollCfgSave,
          icon: Icons.check_rounded,
          onPressed: _open ? _submit : null,
        ),
      ],
    );
  }

  Widget _impact(AppLocalizations l10n) {
    final impact = widget.impact;
    final month = impact.month;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.gestureWarnSoft,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.orDoux),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            month == null
                ? l10n.payrollCfgRecapNone
                : l10n.payrollCfgRecapApplies(
                    PayrollDashboardLabels.monthTitle(context, month),
                    l10n.payrollTbAgents(impact.agents),
                  ),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.financeInk,
            ),
          ),
          for (final net in impact.nets)
            Text(
              l10n.payrollCfgRecapNet(
                PayrollLabels.money(net.before, net.currency),
                PayrollLabels.money(net.after, net.currency),
              ),
              style: AppTypography.finance.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}
