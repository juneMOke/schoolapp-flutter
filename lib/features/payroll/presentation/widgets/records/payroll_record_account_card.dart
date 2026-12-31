import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_loan_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_record_figures.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_statement_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'état du compte : ce que l'agent devait recevoir, ce qu'il a reçu, ce que
/// l'école lui doit et ce qu'il rembourse, puis mois par mois.
class PayrollRecordAccountCard extends StatelessWidget {
  final List<PayrollStatementRow> rows;
  final PayrollAgentSituation situation;

  /// La dette de l'école envers lui, arriérés créés à la main compris.
  final Map<String, int> owed;
  final String selected;
  final ValueChanged<String> onSelect;

  const PayrollRecordAccountCard({
    super.key,
    required this.rows,
    required this.situation,
    required this.owed,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final due = <String, int>{};
    final received = <String, int>{};
    for (final row in rows) {
      if (row.standing == null) continue;
      due[row.currency] = (due[row.currency] ?? 0) + row.dueInCents;
      received[row.currency] =
          (received[row.currency] ?? 0) + row.receivedInCents;
    }
    final loans = situation.loansOutstanding;
    final home = rows.isEmpty ? '' : rows.first.currency;
    return PayrollSectionCard(
      icon: Icons.list_alt_rounded,
      title: l10n.payrollRecordAccount,
      subtitle: l10n.payrollRecordAccountHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          PayrollRecordFigures(
            figures: [
              PayrollRecordFigure(
                label: l10n.payrollRecordDue,
                amounts: _or(due, home),
                ink: AppColors.textPrimary,
                soft: AppColors.surfaceAlt,
              ),
              PayrollRecordFigure(
                label: l10n.payrollRecordReceived,
                amounts: _or(received, home),
                ink: AppColors.gestureOk,
                soft: AppColors.gestureOkSoft,
              ),
              PayrollRecordFigure(
                label: l10n.payrollRecordSchoolOwes,
                amounts: _or(owed, home),
                ink: owed.isEmpty ? AppColors.gestureOk : AppColors.error,
                soft: owed.isEmpty
                    ? AppColors.gestureOkSoft
                    : AppColors.gestureDangerSoft,
              ),
              PayrollRecordFigure(
                label: l10n.payrollRecordStaffOwes,
                amounts: _or(loans, home),
                ink: loans.isEmpty
                    ? AppColors.textSecondary
                    : AppColors.gestureWarn,
                soft: AppColors.gestureWarnSoft,
              ),
            ],
          ),
          PayrollStatementTable(
            rows: rows,
            selected: selected,
            onSelect: onSelect,
          ),
          if (loans.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final advance in situation.advances)
                  if (advance.isOngoing)
                    PayrollTag(
                      l10n.payrollRecordLoanLine(
                        PayrollLoanDialog.kind(l10n, advance),
                        PayrollLabels.dated(context, advance.grantedOn),
                        PayrollLabels.money(
                          advance.remainingInCents,
                          advance.amount.currency,
                        ),
                      ),
                      Icons.volunteer_activism_outlined,
                      AppColors.gestureWarn,
                      AppColors.gestureWarnSoft,
                    ).pill(maxLines: 2),
              ],
            ),
          Text(
            l10n.payrollRecordAccountNote,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
    );
  }

  static List<String> _or(Map<String, int> amounts, String home) => [
    if (amounts.isEmpty)
      PayrollLabels.money(0, home)
    else
      for (final entry in amounts.entries)
        PayrollLabels.money(entry.value, entry.key),
  ];
}
