import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_parts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Des versements reçus, dans l'ordre : par où, quand, sous quelle référence.
class SalaryTranches extends StatelessWidget {
  final List<PayrollDisbursement> disbursements;

  const SalaryTranches({super.key, required this.disbursements});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final d in disbursements)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: _row(context, d),
        ),
    ],
  );

  Widget _row(BuildContext context, PayrollDisbursement d) {
    final l10n = AppLocalizations.of(context)!;
    final reference = d.reference?.trim() ?? '';
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(PayrollLabels.day(context, d.paidAt), style: muted),
              SalaryModePill(
                mode: d.mode,
                label: SalaryLabels.channel(
                  l10n,
                  d.mode,
                  operator: d.operator,
                  bankName: d.bankName,
                ),
              ),
              if (d.mode == PayoutMode.cash)
                Text(l10n.depSalSigned, style: muted)
              else if (reference.isNotEmpty)
                Text(l10n.depSalReference(reference), style: muted),
              RecordSyncDot(state: d.syncState),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          MoneyFormat.format(d.amount),
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.feeStatusPaid,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
