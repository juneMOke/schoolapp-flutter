import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_overview.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_agent_name.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_table_total.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Reçu par agent » (R7) : ce qui est vraiment sorti, salaires et arriérés à
/// part, et le total de toutes les lignes filtrées.
class PaymentsReceivedTable extends StatelessWidget {
  final List<PayrollReceivedByAgent> rows;

  /// Toutes les lignes, pour le total (la page n'en montre qu'une partie).
  final List<PayrollReceivedByAgent> all;
  final PayrollSnapshot snapshot;
  final ValueChanged<PayrollReceivedByAgent> onOpen;

  const PaymentsReceivedTable({
    super.key,
    required this.rows,
    required this.all,
    required this.snapshot,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < AppBreakpoints.dataTableCardsMax
        ? _cards(context)
        : _table(context),
  );

  Widget _total(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String sum(int Function(PayrollReceivedByAgent) of) =>
        PayrollPaymentLabels.amounts(
          PayrollPaymentLabels.sum([for (final r in all) (r.currency, of(r))]),
        );
    return PaymentTableTotal(
      label: l10n.payrollPaymentsAgentsPaid(
        {for (final r in all) r.staffMemberId.toLowerCase()}.length,
      ),
      muted: l10n.payrollPaymentsReceivedTotals(
        sum((r) => r.salariesInCents),
        sum((r) => r.arrearsInCents),
      ),
      strong: l10n.payrollPaymentsTotal(sum((r) => r.totalInCents)),
    );
  }

  Widget _row(int index, List<double?> widths, List<Widget> cells) =>
      ResultsCascade(
        key: ValueKey((rows[index].staffMemberId, rows[index].currency)),
        index: index,
        stagger: AppMotion.rowStagger,
        child: EteeloColumnTableRow(
          widths: widths,
          onTap: () => onOpen(rows[index]),
          hoverBackground: AppColors.rowHoverWarm,
          focusOutline: AppColors.orDoux,
          cells: cells,
        ),
      );

  Widget _name(PayrollReceivedByAgent row, [Widget? below]) => PaymentAgentName(
    member: snapshot.member(row.staffMemberId),
    staffMemberId: row.staffMemberId,
    below: below,
  );

  static Widget _figure(
    int cents,
    String currency, {
    Color? color,
    bool strong = false,
  }) => Text(
    cents == 0
        ? PayrollPaymentLabels.none
        : PayrollPaymentLabels.money(cents, currency),
    textAlign: TextAlign.end,
    style: EteeloColumnTableRow.figures(
      color: cents == 0 ? AppColors.textMutedAa : color,
      strong: strong,
    ),
  );

  Widget _table(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const widths = <double?>[
      null,
      AppDimensions.payColFigure,
      AppDimensions.payColFigure,
      AppDimensions.payColFigure,
      AppDimensions.payColAgents,
      AppDimensions.minTouchTarget,
    ];
    return EteeloColumnTable(
      minWidth: AppDimensions.payTableMinWidth,
      widths: widths,
      frozenFirstColumn: true,
      tone: ListingTones.financeTable,
      endAligned: const {1, 2, 3, 4},
      headers: [
        l10n.payrollPaymentsColAgent,
        l10n.payrollPaymentsKindSalaries,
        l10n.payrollPaymentsKindArrears,
        l10n.payrollPaymentsColTotal,
        l10n.payrollPaymentsColDisbursements,
        '',
      ],
      rowCount: rows.length,
      footer: _total(context),
      row: (context, index) {
        final row = rows[index];
        return _row(index, widths, [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.payRowInner,
            ),
            child: _name(row),
          ),
          _figure(
            row.salariesInCents,
            row.currency,
            color: AppColors.gestureOk,
          ),
          _figure(row.arrearsInCents, row.currency, color: AppColors.error),
          _figure(
            row.totalInCents,
            row.currency,
            color: AppColors.financeInk,
            strong: true,
          ),
          Text(
            '${row.payments.length}',
            textAlign: TextAlign.end,
            style: EteeloColumnTableRow.figures(),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: EteeloRowEyeButton(
              tooltip: l10n.payrollPaymentsOpen(
                snapshot.member(row.staffMemberId)?.fullName ??
                    row.staffMemberId,
              ),
              onPressed: () => onOpen(row),
            ),
          ),
        ]);
      },
    );
  }

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: ListingTones.financeTable.frame,
      child: ClipRRect(
        borderRadius: AppRadius.brLg,
        child: ColoredBox(
          color: AppColors.surfaceRaised,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, row) in rows.indexed)
                _row(
                  index,
                  const [null],
                  [
                    Row(
                      children: [
                        Expanded(
                          child: _name(
                            row,
                            Text(
                              l10n.payrollPaymentsCount(row.payments.length),
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textMutedAa,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _figure(
                          row.totalInCents,
                          row.currency,
                          color: AppColors.financeInk,
                          strong: true,
                        ),
                      ],
                    ),
                  ],
                ),
              _total(context),
            ],
          ),
        ),
      ),
    );
  }
}
