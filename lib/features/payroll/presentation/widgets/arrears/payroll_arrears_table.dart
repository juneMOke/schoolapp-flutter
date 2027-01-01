import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_debt.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_debt_register.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_total.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_gauge.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_list_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_person_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le registre, un agent par ligne, du plus ancien au plus récent : ses mois
/// dus, sa part de la dette, ce qui lui est dû et depuis quand.
class PayrollArrearsTable extends StatelessWidget {
  final PayrollDebtRegister register;
  final List<PayrollDebtor> debtors;
  final Object? question;
  final bool canPay;
  final ValueChanged<PayrollDebtor> onOpen;
  final ValueChanged<PayrollDebtor> onPay;

  const PayrollArrearsTable({
    super.key,
    required this.register,
    required this.debtors,
    required this.canPay,
    required this.onOpen,
    required this.onPay,
    this.question,
  });

  /// À partir de trois mois, le retard se dit en rouge et en mots.
  static const int lateAfterMonths = 3;

  /// Au-delà, la ligne dit combien de mois elle ne montre pas.
  static const int _shownMonths = 3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final full = box.maxWidth >= AppBreakpoints.payrollListFullMin;
      return PayrollListTable<PayrollDebtor>(
        items: debtors,
        question: question,
        keyOf: (debtor) => debtor.staffMemberId,
        accent: (_) => AppColors.error,
        onTap: onOpen,
        range: (l10n, from, to, total) => l10n.hrDashRange(from, to, total),
        columns: [
          PayrollColumn(l10n.payrollColAgent, flex: full ? 25 : 34),
          PayrollColumn(l10n.payrollArrearsColMonths, flex: full ? 22 : 27),
          if (full) PayrollColumn(l10n.payrollDebtColShare, flex: 14),
          PayrollColumn(l10n.payrollArrearsColDue, flex: 15, end: true),
          if (full) PayrollColumn(l10n.payrollArrearsColAge, flex: 13),
          PayrollColumn(l10n.payrollDebtColAction, flex: full ? 13 : 24),
          PayrollColumn.eye,
        ],
        cells: (context, debtor) => [
          _person(l10n, debtor),
          _months(l10n, debtor),
          if (full) _shares(debtor),
          _due(debtor),
          if (full) _age(context, l10n, debtor),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _action(l10n, debtor),
          ),
          _eye(l10n, debtor),
        ],
        stacked: (context, debtor) => _stacked(context, l10n, debtor),
        footer: PayrollArrearsTotal(register: register, debtors: debtors),
      );
    },
  );

  String _name(PayrollDebtor debtor) =>
      register.ledger.snapshot.member(debtor.staffMemberId)?.fullName ??
      debtor.staffMemberId;

  Widget _person(
    AppLocalizations l10n,
    PayrollDebtor debtor, {
    Widget? below,
  }) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
    child: PayrollPersonCell(
      member: register.ledger.snapshot.member(debtor.staffMemberId),
      fallback: debtor.staffMemberId,
      below:
          below ??
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              PayrollDebtLabels.origin(l10n, debtor.main).pill(),
              if (debtor.prioritized) _priority(l10n),
            ],
          ),
    ),
  );

  static Widget _priority(AppLocalizations l10n) => PayrollTag(
    l10n.payrollArrearsPriority,
    Icons.flag_outlined,
    AppColors.terreCuite,
    AppColors.terreCuiteSoft,
  ).pill();

  Widget _months(AppLocalizations l10n, PayrollDebtor debtor) {
    final hidden = debtor.debts.length - _shownMonths;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final debt in debtor.debts.take(_shownMonths))
          PayrollDebtLabels.origin(l10n, debt)
              .withLabel(
                '${PayrollDebtLabels.monthShort(l10n, debt.month)} · '
                '${PayrollLabels.money(debt.dueInCents, debt.currency)}',
              )
              .pill(),
        if (hidden > 0)
          Text(
            l10n.payrollDebtMoreMonths(hidden),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }

  Widget _shares(PayrollDebtor debtor) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final currency in debtor.currencies)
        Row(
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.payrollGaugeMax,
                ),
                child: PayrollGauge(
                  value: _share(debtor, currency),
                  color: AppColors.error,
                  track: AppColors.gestureDangerSoft,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${(_share(debtor, currency) * 100).round()} %',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
    ],
  );

  double _share(PayrollDebtor debtor, String currency) {
    final total = register.totalIn(currency);
    return total <= 0 ? 0 : debtor.dueIn(currency) / total;
  }

  Widget _due(PayrollDebtor debtor) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final currency in debtor.currencies)
        Text(
          PayrollLabels.money(debtor.dueIn(currency), currency),
          textAlign: TextAlign.end,
          style: PayrollListTable.amount(AppColors.error),
        ),
    ],
  );

  Widget _age(
    BuildContext context,
    AppLocalizations l10n,
    PayrollDebtor debtor,
  ) {
    final months = PayrollMonth.between(
      debtor.oldestMonth,
      register.currentMonth,
    );
    final late = months >= lateAfterMonths;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          [
            l10n.payrollDebtMonths(months),
            if (late) l10n.payrollArrearsLate.toLowerCase(),
          ].join(' · '),
          style: AppTypography.labelMedium.copyWith(
            color: late ? AppColors.error : AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          l10n.payrollDebtSince(
            PayrollLabels.month(context, debtor.oldestMonth),
          ),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _action(AppLocalizations l10n, PayrollDebtor debtor) {
    if (canPay && !debtor.isReserved) {
      return KubaButton(
        label: l10n.payrollDebtPay,
        icon: Icons.payments_outlined,
        height: AppDimensions.minTouchTarget,
        onPressed: () => onPay(debtor),
      );
    }
    return Text(
      debtor.isReserved ? l10n.payrollDebtReserved : l10n.payrollDebtToPay,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    );
  }

  Widget _eye(AppLocalizations l10n, PayrollDebtor debtor) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: EteeloRowEyeButton(
      tooltip: l10n.payrollDebtOpen(_name(debtor)),
      onPressed: () => onOpen(debtor),
      rowIsTarget: true,
    ),
  );

  Widget _stacked(
    BuildContext context,
    AppLocalizations l10n,
    PayrollDebtor debtor,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _person(l10n, debtor, below: _age(context, l10n, debtor)),
          ),
          _due(debtor),
        ],
      ),
      _months(l10n, debtor),
      if (debtor.prioritized)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _priority(l10n),
        ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: _action(l10n, debtor),
      ),
    ],
  );
}
