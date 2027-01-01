import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_settlement_pill.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_gauge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une carte par fiche de paie, la plus récente d'abord. Sur un écran étroit,
/// seul le mois affiché se voit : les autres se déplient.
class PayrollRecordMonths extends StatefulWidget {
  final List<PayrollStatementRow> rows;
  final String selected;
  final ValueChanged<String> onSelect;

  const PayrollRecordMonths({
    super.key,
    required this.rows,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<PayrollRecordMonths> createState() => _PayrollRecordMonthsState();
}

class _PayrollRecordMonthsState extends State<PayrollRecordMonths> {
  bool _all = false;

  /// Au-delà, les mois plus anciens se déplient aussi sur un grand écran.
  static const int _shownWide = 5;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final rows = widget.rows;
      final narrow = box.maxWidth < AppBreakpoints.dataTableCardsMax;
      final chosen = rows.indexWhere((r) => r.month.month == widget.selected);
      final visible = _all
          ? rows
          : narrow
          ? [if (chosen >= 0) rows[chosen]]
          : [...rows.take(_shownWide), if (chosen >= _shownWide) rows[chosen]];
      final hidden = rows.length - visible.length;
      final perRow = (box.maxWidth / AppDimensions.payrollMonthCardMin)
          .floor()
          .clamp(1, _shownWide);
      final width = (box.maxWidth - (perRow - 1) * AppSpacing.sm) / perRow;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final row in visible)
                SizedBox(width: width, child: _card(context, l10n, row)),
            ],
          ),
          if (hidden > 0 || _all && rows.length > 1)
            TextButton.icon(
              onPressed: () => setState(() => _all = !_all),
              icon: Icon(_all ? Icons.expand_less : Icons.expand_more),
              label: Text(
                _all
                    ? l10n.payrollRecordMonthsLess
                    : l10n.payrollRecordMonthsMore(hidden),
              ),
            ),
        ],
      );
    },
  );

  Widget _card(
    BuildContext context,
    AppLocalizations l10n,
    PayrollStatementRow row,
  ) {
    final month = row.month;
    final selected = month.month == widget.selected;
    final standing = row.standing;
    final tone = standing == null
        ? PayrollTone.of(month.phase)
        : PayrollSettlementPill.toneOf(standing);
    final state = standing == null
        ? PayrollLabels.phase(l10n, month.phase)
        : PayrollSettlementPill.labelOf(l10n, standing);
    final part = row.dueInCents <= 0
        ? null
        : (row.receivedInCents / row.dueInCents).clamp(0.0, 1.0);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.stateHover : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brLg,
          side: BorderSide(
            color: selected ? AppColors.bleuArdoise : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => widget.onSelect(month.month),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.payrollMonthCardHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected
                        ? AppColors.bleuArdoise
                        : AppColors.textMuted,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            PayrollDebtLabels.monthTitle(context, month.month),
                            style: AppTypography.labelLarge.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          state,
                          style: AppTypography.labelSmall.copyWith(
                            color: tone.ink,
                          ),
                        ),
                        if (standing != null && part != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          PayrollGauge(value: part, color: tone.color),
                        ],
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        PayrollLabels.money(row.dueInCents, row.currency),
                        style: AppTypography.labelLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        standing == null || part == null
                            ? l10n.payrollRecordNet
                            : l10n.payrollRecordReceivedPart(
                                (part * 100).floor(),
                              ),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
