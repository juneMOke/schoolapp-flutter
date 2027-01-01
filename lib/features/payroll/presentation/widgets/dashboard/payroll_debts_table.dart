import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_cells.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les lignes des arriérés : qui, quels mois, quelle part du total, combien.
class PayrollDebtsTable extends StatelessWidget {
  final List<PayrollDebt> rows;

  /// Toute la liste : la part et la jauge se jugent sur elle, pas sur la page.
  final List<PayrollDebt> all;
  final String total;
  final int agents;
  final String? Function(String staffMemberId) jobOf;
  final ValueChanged<PayrollDebt> onOpen;

  const PayrollDebtsTable({
    super.key,
    required this.rows,
    required this.all,
    required this.total,
    required this.agents,
    required this.jobOf,
    required this.onOpen,
  });

  Iterable<int> _peers(PayrollDebt debt) => all
      .where((other) => other.currency == debt.currency)
      .map((other) => other.cents);

  Widget _share(PayrollDebt debt) {
    final peers = _peers(debt);
    return PayrollDashGauge(
      percent: PayrollDashboardReading.percentOf(
        debt.cents,
        peers.fold(0, (sum, cents) => sum + cents),
      ),
      fill: PayrollDashboardReading.percentOf(
        debt.cents,
        peers.fold(0, (max, cents) => cents > max ? cents : max),
      ),
      color: AppColors.error,
    );
  }

  Widget _months(AppLocalizations l10n, PayrollDebt debt) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final month in debt.months)
        PayrollDashPill(
          label: [
            PayrollDashboardLabels.monthShort(l10n, month.month),
            PayrollLabels.money(month.cents, debt.currency),
          ].join(' · '),
          icon: month.prioritized ? Icons.flag_outlined : null,
          ink: month.prioritized
              ? AppColors.textOnDark
              : AppColors.presenceMarkAbsentInk,
          soft: month.prioritized
              ? AppColors.terreCuite
              : AppColors.gestureDangerSoft,
        ),
    ],
  );

  Widget _due(PayrollDebt debt) => PayrollDashTable.figure(
    PayrollLabels.money(debt.cents, debt.currency),
    color: AppColors.error,
    strong: true,
  );

  @override
  Widget build(BuildContext context) =>
      PayrollWindow.isNarrow(context) ? _cards(context) : _table(context);

  Text _totalLabel(AppLocalizations l10n) => Text(
    l10n.payrollTbTotal(agents),
    style: AppTypography.finance.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
    ),
  );

  Widget _table(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final roomy = box.maxWidth >= AppDimensions.payrollTbRoomy;
      final widths = <double?>[
        null,
        roomy ? 330 : 170,
        roomy ? 230 : 120,
        roomy ? 130 : 100,
        AppDimensions.minTouchTarget,
      ];
      return PayrollDashTable(
        minWidth: AppDimensions.payrollTbDebtsMinWidth,
        widths: widths,
        endAligned: const {3},
        headers: [
          l10n.payrollColAgent,
          l10n.payrollTbColMonths,
          l10n.payrollTbColShare,
          l10n.payrollTbColDue,
          '',
        ],
        rowCount: rows.length,
        row: (context, index) {
          final debt = rows[index];
          return PayrollDashTable.rowOf(
            id: (debt.staffMemberId, debt.currency),
            index: index,
            widths: widths,
            accent: AppColors.error,
            onTap: () => onOpen(debt),
            cells: [
              PayrollDashName(
                staffMemberId: debt.staffMemberId,
                fullName: debt.fullName,
                detail: jobOf(debt.staffMemberId),
              ),
              _months(l10n, debt),
              _share(debt),
              _due(debt),
              PayrollDashTable.eye(
                l10n.payrollTbOpenDebt(debt.fullName),
                () => onOpen(debt),
              ),
            ],
          );
        },
        total: [
          _totalLabel(l10n),
          const SizedBox.shrink(),
          const SizedBox.shrink(),
          PayrollDashTable.figure(total, color: AppColors.error, strong: true),
          const SizedBox.shrink(),
        ],
      );
    },
  );

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollDashCards(
      rowCount: rows.length,
      card: (context, index) {
        final debt = rows[index];
        return PayrollDashCards.cardOf(
          id: (debt.staffMemberId, debt.currency),
          index: index,
          accent: AppColors.error,
          semanticsHint: l10n.payrollTbOpenDebt(debt.fullName),
          onTap: () => onOpen(debt),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Row(
                children: [
                  Expanded(
                    child: PayrollDashName(
                      staffMemberId: debt.staffMemberId,
                      fullName: debt.fullName,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _due(debt),
                ],
              ),
              _months(l10n, debt),
            ],
          ),
        );
      },
      total: Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(child: _totalLabel(l10n)),
          Flexible(
            child: PayrollDashTable.figure(
              total,
              color: AppColors.error,
              strong: true,
            ),
          ),
        ],
      ),
    );
  }
}
