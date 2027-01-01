import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_cells.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les lignes des prêts et avances : un tableau, ou des cartes au téléphone.
class PayrollLoansTable extends StatelessWidget {
  final List<PayrollDashboardAdvance> rows;
  final ValueChanged<PayrollDashboardAdvance> onOpen;

  const PayrollLoansTable({
    super.key,
    required this.rows,
    required this.onOpen,
  });

  static const Color _tone = AppColors.gestureWarn;

  static String kind(AppLocalizations l10n, PayrollDashboardAdvance advance) =>
      advance.isLoan
      ? l10n.payrollTbLoan(advance.installments)
      : l10n.payrollTbAdvance;

  static String? reason(
    AppLocalizations l10n,
    PayrollDashboardAdvance advance,
  ) => switch (advance.reason) {
    final reason? => PayrollLabels.reason(l10n, reason),
    null => advance.reasonDetail,
  };

  static int percent(PayrollDashboardAdvance advance) =>
      (advance.repaidShare * 100).floor();

  Color? _accent(PayrollDashboardAdvance advance) =>
      advance.phase.isOngoing ? _tone : AppColors.vertSavane;

  Widget _month(AppLocalizations l10n, PayrollDashboardAdvance advance) {
    final taken = advance.takenThisMonthInCents;
    if (taken > 0) {
      return PayrollDashPill(
        label: PayrollDashboardLabels.minus(taken, advance.currency),
        ink: AppColors.presenceMarkLateInk,
        soft: AppColors.gestureWarnSoft,
      );
    }
    return Text(
      advance.phase == PayrollAdvancePhase.settled
          ? l10n.payrollTbRepaid
          : l10n.payrollTbNothing,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    );
  }

  @override
  Widget build(BuildContext context) =>
      PayrollWindow.isNarrow(context) ? _cards(context) : _table(context);

  Widget _table(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final roomy = box.maxWidth >= AppDimensions.payrollTbRoomy;
      final widths = <double?>[
        null,
        roomy ? 240 : 150,
        roomy ? 210 : 116,
        roomy ? 130 : 96,
        roomy ? 130 : 96,
        AppDimensions.minTouchTarget,
      ];
      return PayrollDashTable(
        minWidth: AppDimensions.payrollTbLoansMinWidth,
        widths: widths,
        endAligned: const {3, 4},
        headers: [
          l10n.payrollColAgent,
          l10n.payrollTbColKind,
          l10n.payrollTbColRepayment,
          l10n.payrollDashColRemaining,
          l10n.payrollTbColThisMonth,
          '',
        ],
        rowCount: rows.length,
        row: (context, index) {
          final advance = rows[index];
          return PayrollDashTable.rowOf(
            id: advance.advanceId,
            index: index,
            widths: widths,
            accent: _accent(advance),
            onTap: () => onOpen(advance),
            cells: [
              PayrollDashName(
                staffMemberId: advance.staffMemberId,
                fullName: advance.fullName,
              ),
              _kind(context, l10n, advance),
              PayrollDashGauge(percent: percent(advance), color: _tone),
              _left(l10n, advance),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _month(l10n, advance),
              ),
              PayrollDashTable.eye(
                l10n.payrollTbOpenLoan(advance.fullName),
                () => onOpen(advance),
              ),
            ],
          );
        },
      );
    },
  );

  Widget _kind(
    BuildContext context,
    AppLocalizations l10n,
    PayrollDashboardAdvance advance,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        kind(l10n, advance),
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      EteeloOverflowText(
        [
          ?reason(l10n, advance),
          PayrollLabels.day(context, advance.grantedOn),
        ].join(' · '),
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
      ),
    ],
  );

  Widget _left(
    AppLocalizations l10n,
    PayrollDashboardAdvance advance,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      PayrollDashTable.figure(
        advance.phase == PayrollAdvancePhase.settled
            ? l10n.payrollTbSettled
            : PayrollLabels.money(advance.remainingInCents, advance.currency),
        strong: true,
      ),
      Text(
        l10n.payrollTbOutOf(
          PayrollLabels.money(advance.amountInCents, advance.currency),
        ),
        textAlign: TextAlign.end,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
      ),
    ],
  );

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollDashCards(
      rowCount: rows.length,
      card: (context, index) {
        final advance = rows[index];
        return PayrollDashCards.cardOf(
          id: advance.advanceId,
          index: index,
          accent: _accent(advance),
          semanticsHint: l10n.payrollTbOpenLoan(advance.fullName),
          onTap: () => onOpen(advance),
          child: Column(
            spacing: AppSpacing.sm,
            children: [
              Row(
                children: [
                  Expanded(
                    child: PayrollDashName(
                      staffMemberId: advance.staffMemberId,
                      fullName: advance.fullName,
                      detail: [
                        kind(l10n, advance),
                        ?reason(l10n, advance),
                      ].join(' · '),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  PayrollDashTable.figure(
                    advance.phase == PayrollAdvancePhase.settled
                        ? l10n.payrollTbSettled
                        : PayrollLabels.money(
                            advance.remainingInCents,
                            advance.currency,
                          ),
                    strong: true,
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: PayrollDashGauge(
                      percent: percent(advance),
                      color: _tone,
                    ),
                  ),
                  if (advance.takenThisMonthInCents > 0) ...[
                    const SizedBox(width: AppSpacing.md),
                    Flexible(
                      child: Text(
                        l10n.payrollDashTakenThisMonth(
                          PayrollLabels.money(
                            advance.takenThisMonthInCents,
                            advance.currency,
                          ),
                        ),
                        textAlign: TextAlign.end,
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.presenceMarkLateInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
