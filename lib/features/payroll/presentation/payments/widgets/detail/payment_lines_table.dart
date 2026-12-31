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
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_agent_name.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_table_total.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_proof.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les agents d'un paiement (R13), du plus gros montant au plus petit : dû, à
/// verser ou reçu, part, reste et mode.
class PaymentLinesTable extends StatelessWidget {
  final PayrollPaymentEntry entry;

  /// La page affichée.
  final List<PayrollEntryLine> lines;
  final PayrollSnapshot snapshot;
  final PayrollPaymentBook book;
  final ValueChanged<PayrollEntryLine> onOpen;

  const PaymentLinesTable({
    super.key,
    required this.entry,
    required this.lines,
    required this.snapshot,
    required this.book,
    required this.onOpen,
  });

  /// L'argent est sorti : la colonne dit « Reçu ».
  bool get _received =>
      entry.status == PayrollPaymentStatus.paid ||
      entry.status == PayrollPaymentStatus.closed;

  int _shown(PayrollEntryLine line) =>
      _received ? line.paidInCents : line.amountInCents;

  int _left(PayrollEntryLine line) {
    final left = line.dueInCents - _shown(line);
    return left < 0 ? 0 : left;
  }

  PayoutMode? _mode(PayrollEntryLine line) =>
      line.disbursements.lastOrNull?.mode ?? line.line?.plannedMode;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < AppBreakpoints.dataTableCardsMax
        ? _cards(context)
        : _table(context, full: box.maxWidth >= AppBreakpoints.sideBySideMin),
  );

  String _money(int cents) => PayrollPaymentLabels.money(cents, entry.currency);

  Widget _total(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int sum(int Function(PayrollEntryLine) of) =>
        entry.lines.fold(0, (total, line) => total + of(line));
    final due = _money(sum((l) => l.dueInCents));
    final shown = _money(sum(_shown));
    final left = _money(sum(_left));
    return PaymentTableTotal(
      label: l10n.payrollPaymentsLineTotal(
        l10n.payrollPaymentsAgentsCount(entry.lines.length),
      ),
      muted: _received
          ? l10n.payrollPaymentsLineTotalsPaid(due, shown, left)
          : l10n.payrollPaymentsLineTotals(due, shown, left),
    );
  }

  Widget _row(int index, List<double?> widths, List<Widget> cells) =>
      ResultsCascade(
        key: ValueKey(lines[index].staffMemberId),
        index: index,
        stagger: AppMotion.rowStagger,
        child: EteeloColumnTableRow(
          widths: widths,
          onTap: () => onOpen(lines[index]),
          hoverBackground: AppColors.rowHoverWarm,
          focusOutline: AppColors.orDoux,
          cells: cells,
        ),
      );

  /// Les mois couverts par un paiement d'arriérés, et l'ajustement à la main.
  Widget? _below(BuildContext context, PayrollEntryLine line, [String? lead]) {
    final l10n = AppLocalizations.of(context)!;
    final texts = [
      ?lead,
      if (entry.kind == PayrollPaymentKind.arrears)
        for (final item in line.line?.items ?? const [])
          PayrollPaymentLabels.item(context, item, book),
      if (line.line?.adjusted ?? false) l10n.payrollPaymentsAdjusted,
    ];
    return texts.isEmpty
        ? null
        : Text(
            texts.join(' · '),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          );
  }

  Widget _name(BuildContext context, PayrollEntryLine line, [String? lead]) =>
      PaymentAgentName(
        member: snapshot.member(line.staffMemberId),
        staffMemberId: line.staffMemberId,
        below: _below(context, line, lead),
      );

  Widget _table(BuildContext context, {required bool full}) {
    final l10n = AppLocalizations.of(context)!;
    final widths = <double?>[
      null,
      AppDimensions.payColFigure,
      AppDimensions.payColFigure,
      if (full) AppDimensions.payColShare,
      AppDimensions.payColFigure,
      if (full) AppDimensions.payColMode,
      AppDimensions.minTouchTarget,
    ];
    return EteeloColumnTable(
      minWidth: AppDimensions.payTableMinWidth,
      widths: widths,
      frozenFirstColumn: true,
      tone: ListingTones.financeTable,
      endAligned: full ? const {1, 2, 3, 4} : const {1, 2, 3},
      headers: [
        l10n.payrollPaymentsColAgent,
        l10n.payrollPaymentsColDue,
        _received
            ? l10n.payrollPaymentsColReceived
            : l10n.payrollPaymentsColToPay,
        if (full) l10n.payrollPaymentsColShare,
        l10n.payrollPaymentsColLeft,
        if (full) l10n.payrollPaymentsColMode,
        '',
      ],
      rowCount: lines.length,
      footer: _total(context),
      row: (context, index) {
        final line = lines[index];
        return _row(index, widths, [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.payRowInner,
            ),
            child: _name(context, line),
          ),
          Text(
            _money(line.dueInCents),
            textAlign: TextAlign.end,
            style: EteeloColumnTableRow.figures(),
          ),
          _amount(l10n, line),
          if (full)
            Text(
              l10n.payrollPaymentsSharePart(line.sharePercent),
              textAlign: TextAlign.end,
              style: EteeloColumnTableRow.figures(
                color: AppColors.textSecondary,
              ),
            ),
          _leftText(l10n, line),
          if (full) _modeText(l10n, line),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: EteeloRowEyeButton(
              tooltip: l10n.payrollPaymentsOpen(
                snapshot.member(line.staffMemberId)?.fullName ??
                    line.staffMemberId,
              ),
              onPressed: () => onOpen(line),
            ),
          ),
        ]);
      },
    );
  }

  Widget _amount(AppLocalizations l10n, PayrollEntryLine line) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        _money(_shown(line)),
        textAlign: TextAlign.end,
        style: EteeloColumnTableRow.figures(
          color: AppColors.financeInk,
          strong: true,
        ),
      ),
      if (!_received && line.isPaid)
        Text(
          l10n.payrollPaymentsLinePaid,
          style: AppTypography.labelSmall.copyWith(color: AppColors.gestureOk),
        ),
    ],
  );

  Widget _leftText(AppLocalizations l10n, PayrollEntryLine line) {
    final left = _left(line);
    return Text(
      left == 0 ? l10n.payrollPaymentsSettled : _money(left),
      textAlign: TextAlign.end,
      style: EteeloColumnTableRow.figures(
        color: left == 0 ? AppColors.gestureOk : AppColors.gestureWarn,
        strong: true,
      ),
    );
  }

  Widget _modeText(AppLocalizations l10n, PayrollEntryLine line) {
    final mode = _mode(line);
    if (mode == null) return const Text(PayrollPaymentLabels.none);
    return Row(
      children: [
        Icon(
          PayrollPayoutProof.iconOf(mode),
          size: AppDimensions.payKindIcon,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            PayrollLabels.mode(l10n, mode),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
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
              for (final (index, line) in lines.indexed)
                _row(
                  index,
                  const [null],
                  [
                    Row(
                      children: [
                        Expanded(
                          child: _name(
                            context,
                            line,
                            l10n.payrollPaymentsCardDue(switch (_mode(line)) {
                              final mode? => PayrollLabels.mode(l10n, mode),
                              null => PayrollPaymentLabels.none,
                            }, _money(line.dueInCents)),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _amount(l10n, line),
                            if (_left(line) > 0)
                              Text(
                                l10n.payrollPaymentsCardLeft(
                                  _money(_left(line)),
                                ),
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.gestureWarn,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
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
