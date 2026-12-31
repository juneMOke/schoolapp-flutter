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
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_pills.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les paiements, du plus récent au plus ancien (R6) : un tableau, ou une
/// carte par paiement au téléphone. Le liseré dit l'état.
class PaymentsTable extends StatelessWidget {
  final List<PayrollPaymentEntry> entries;
  final ValueChanged<PayrollPaymentEntry> onOpen;
  final Set<String> sending;

  /// La ligne qu'un geste vient de changer.
  final String? lit;

  const PaymentsTable({
    super.key,
    required this.entries,
    required this.onOpen,
    this.sending = const {},
    this.lit,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < AppBreakpoints.dataTableCardsMax
        ? _cards(context)
        : _table(context, agents: box.maxWidth >= AppBreakpoints.sideBySideMin),
  );

  Widget _row(
    BuildContext context,
    int index,
    List<double?> widths,
    List<Widget> cells,
  ) {
    final entry = entries[index];
    final look = PaymentLooks.of(entry.status);
    return ResultsCascade(
      key: ValueKey(entry.id),
      index: index,
      stagger: AppMotion.rowStagger,
      child: EteeloColumnTableRow(
        widths: widths,
        onTap: () => onOpen(entry),
        accent: look.ink,
        hoverBackground: AppColors.rowHoverWarm,
        focusOutline: AppColors.orDoux,
        flash: entry.id == lit ? look.ink : null,
        flashTrigger: entry.id == lit ? lit : null,
        cells: cells,
      ),
    );
  }

  Widget _table(BuildContext context, {required bool agents}) {
    final l10n = AppLocalizations.of(context)!;
    final widths = <double?>[
      null,
      AppDimensions.payColDate,
      if (agents) AppDimensions.payColAgents,
      AppDimensions.payColAmount,
      AppDimensions.payColStatus,
      AppDimensions.minTouchTarget,
    ];
    return EteeloColumnTable(
      minWidth: AppDimensions.payTableMinWidth,
      widths: widths,
      frozenFirstColumn: true,
      tone: ListingTones.financeTable,
      endAligned: agents ? const {2, 3} : const {2},
      headers: [
        l10n.payrollPaymentsColPayment,
        l10n.payrollPaymentsColDate,
        if (agents) l10n.payrollPaymentsColAgents,
        l10n.payrollPaymentsColAmount,
        l10n.payrollPaymentsColStatus,
        '',
      ],
      rowCount: entries.length,
      row: (context, index) {
        final entry = entries[index];
        return _row(context, index, widths, [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.payRowInner,
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: PaymentTitle(entry: entry),
            ),
          ),
          Text(
            PayrollPaymentLabels.day(context, entry.day),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (agents)
            Text(
              '${entry.lines.length}',
              textAlign: TextAlign.end,
              style: EteeloColumnTableRow.figures(),
            ),
          _amount(entry),
          PaymentPills(entry: entry, sending: sending.contains(entry.id)),
          _eye(context, l10n, entry),
        ]);
      },
    );
  }

  Widget _amount(PayrollPaymentEntry entry) => Text(
    PayrollPaymentLabels.money(entry.shownInCents, entry.currency),
    textAlign: TextAlign.end,
    style: EteeloColumnTableRow.figures(
      color: AppColors.financeInk,
      strong: true,
    ),
  );

  Widget _eye(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPaymentEntry entry,
  ) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: EteeloRowEyeButton(
      tooltip: l10n.payrollPaymentsOpen(
        PayrollPaymentLabels.title(context, entry),
      ),
      onPressed: () => onOpen(entry),
    ),
  );

  Widget _cards(BuildContext context) => DecoratedBox(
    decoration: ListingTones.financeTable.frame,
    child: ClipRRect(
      borderRadius: AppRadius.brLg,
      child: ColoredBox(
        color: AppColors.surfaceRaised,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, entry) in entries.indexed)
              _row(context, index, const [null], [_card(context, entry)]),
          ],
        ),
      ),
    ),
  );

  Widget _card(BuildContext context, PayrollPaymentEntry entry) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      Row(
        children: [
          Expanded(child: PaymentTitle(entry: entry, withAgents: true)),
          const SizedBox(width: AppSpacing.sm),
          _amount(entry),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: PaymentPills(
              entry: entry,
              sending: sending.contains(entry.id),
            ),
          ),
          Text(
            PayrollPaymentLabels.day(context, entry.day),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
    ],
  );
}

/// « Salaires · Août 2026 · 2e tranche », puis sa référence.
class PaymentTitle extends StatelessWidget {
  final PayrollPaymentEntry entry;
  final bool withAgents;

  const PaymentTitle({super.key, required this.entry, this.withAgents = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final arrears = entry.kind == PayrollPaymentKind.arrears;
    final share = entry.payment?.sharePercent;
    return Row(
      children: [
        Container(
          width: AppDimensions.payKindSquare,
          height: AppDimensions.payKindSquare,
          decoration: BoxDecoration(
            color: arrears
                ? AppColors.gestureDangerSoft
                : AppColors.gestureOkSoft,
            borderRadius: AppRadius.brSm,
          ),
          child: Icon(
            arrears ? Icons.schedule_rounded : Icons.payments_outlined,
            size: AppDimensions.payKindIcon,
            color: arrears ? AppColors.error : AppColors.gestureOk,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              EteeloOverflowText(
                PayrollPaymentLabels.title(context, entry),
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                [
                  PayrollPaymentLabels.reference(l10n, entry),
                  if (withAgents)
                    l10n.payrollPaymentsAgentsCount(entry.lines.length),
                  if (share != null && share < 100)
                    l10n.payrollPaymentsSharePart(share),
                ].join(' · '),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
