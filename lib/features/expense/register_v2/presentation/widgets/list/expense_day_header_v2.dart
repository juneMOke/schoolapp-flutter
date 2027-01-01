import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_day.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_day_header_frame.dart';

/// L'en-tête d'un jour (R3) : flèche, date, nombre, rubriques (5 au plus,
/// replié), « {n} en attente », barre, décaissé et engagé.
class ExpenseDayHeaderV2 extends StatelessWidget {
  final ExpenseRegisterDay day;
  final Map<String, ExpenseType> types;
  final bool open;
  final VoidCallback onToggle;

  const ExpenseDayHeaderV2({
    super.key,
    required this.day,
    required this.types,
    required this.open,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) => ExpenseDayHeaderFrame(
    day: day.day,
    count: day.expenses.length,
    typeIds: day.typeIds,
    types: types,
    open: open,
    onToggle: onToggle,
    middle: Wrap(
      spacing: AppSpacing.sm + 2,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (day.pendingCount > 0) _Pending(count: day.pendingCount),
        _DayBar(day: day),
      ],
    ),
    amounts: _Amounts(day: day),
  );
}

class _Pending extends StatelessWidget {
  final int count;

  const _Pending({required this.count});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.feeStatusPartialSoft,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.schedule,
            size: AppDimensions.expenseStatusIconSizeSmall,
            color: AppColors.feeStatusPartialInk,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            AppLocalizations.of(context)!.depRegPendingCount(count),
            style: AppTypography.depMicro.copyWith(
              height: 1.2,
              color: AppColors.feeStatusPartialInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Payé, approuvé, en attente, en part du nombre ; le reste (refusées,
/// retirées) laisse voir le fond. Décorative.
class _DayBar extends StatelessWidget {
  final ExpenseRegisterDay day;

  const _DayBar({required this.day});

  @override
  Widget build(BuildContext context) {
    final rest =
        day.expenses.length -
        day.paidCount -
        day.approvedCount -
        day.pendingCount;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.brPill,
        child: SizedBox(
          width: AppDimensions.depDayBarWidth,
          height: AppDimensions.depDayBarHeight,
          child: Row(
            children: [
              for (final (count, color) in [
                (day.paidCount, AppColors.feeStatusPaid),
                (day.approvedCount, AppColors.bleuArdoise),
                (day.pendingCount, AppColors.orDoux),
                (rest, AppColors.depDayTrack),
              ])
                if (count > 0)
                  Expanded(
                    flex: count,
                    child: ColoredBox(
                      color: color,
                      child: const SizedBox.expand(),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Amounts extends StatelessWidget {
  final ExpenseRegisterDay day;

  const _Amounts({required this.day});

  static bool _any(Map<String, ExpenseTally> t) =>
      t.values.any((v) => v.count > 0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.depMicro.copyWith(color: AppColors.textMutedAa);
    if (day.hasNoAmount) return Text(l10n.depRegDayNothing, style: muted);
    Widget part(String word, Map<String, ExpenseTally> sums, Color ink) =>
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$word  '),
              TextSpan(
                text: ExpenseRegisterLabels.tallies(sums),
                style: AppTypography.resultsBannerControl.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          style: muted,
        );
    return Wrap(
      spacing: AppSpacing.md,
      alignment: WrapAlignment.end,
      children: [
        if (_any(day.disbursed))
          part(l10n.depRegDisbursedWord, day.disbursed, AppColors.financeInk),
        if (_any(day.committed))
          part(l10n.depRegCommittedWord, day.committed, AppColors.bleuArdoise),
      ],
    );
  }
}
