import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_changes.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'un enregistrement du barème a changé, avant → après.
class PayrollVersionPopin extends StatelessWidget {
  final PayrollSettingsVersion version;

  const PayrollVersionPopin({super.key, required this.version});

  static Future<void> show(
    BuildContext context,
    PayrollSettingsVersion version,
  ) => showKubaPopin<void>(context, PayrollVersionPopin(version: version));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      width: AppDimensions.payrollCfgPopin,
      overtitle: [
        l10n.payrollCfgHistoryVersion(version.rank),
        if (version.current) l10n.payrollCfgHistoryCurrent,
        ?version.authorName,
      ].join(' · '),
      title: PayrollConfigTexts.moment(context, version.at),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (version.changes.isEmpty)
            PayrollConfigHint(l10n.payrollCfgHistoryChanges(0))
          else
            PayrollConfigChanges(changes: version.changes),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.payrollCfgClose,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
