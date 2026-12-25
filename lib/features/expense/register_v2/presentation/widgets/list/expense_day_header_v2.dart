import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_type_tag.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_day.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'un jour (R3) : flèche, date, nombre, rubriques (5 au plus,
/// replié), « {n} en attente », barre, décaissé et engagé.
class ExpenseDayHeaderV2 extends StatelessWidget {
  static const int maxTypes = 5;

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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final count = day.expenses.length;
    final full = dates.formatFullDate(day.day);
    final date = full.isEmpty
        ? full
        : '${full[0].toUpperCase()}${full.substring(1)}';
    final title = Row(
      children: [
        _Chevron(open: open),
        const SizedBox(width: AppSpacing.sm),
        _DateTile(day: day.day),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                ),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.expenseDayCount(count),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
                  if (!open)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final id in day.typeIds.take(maxTypes))
                          ExpenseTypeMedallion(
                            type: types[id],
                            size: AppDimensions.depDayTypeIcon,
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
    final progress = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (day.pendingCount > 0) _Pending(count: day.pendingCount),
        _DayBar(day: day),
      ],
    );
    final amounts = _Amounts(day: day);
    return Semantics(
      button: true,
      expanded: open,
      label: l10n.depRegDayA11y(date, count),
      child: Material(
        color: open ? AppColors.depDayOpen : AppColors.surfaceRaised,
        child: InkWell(
          onTap: onToggle,
          child: Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                if (box.maxWidth < AppBreakpoints.detailCompactMax) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      title,
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        runSpacing: AppSpacing.xs,
                        children: [progress, amounts],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(flex: AppDimensions.depColExpense, child: title),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(flex: AppDimensions.depColType, child: progress),
                    Expanded(
                      flex: AppDimensions.depColExpense,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: amounts,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  final bool open;

  const _Chevron({required this.open});

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.chevronTurn;
    return AnimatedContainer(
      duration: duration,
      width: AppDimensions.depDayChevron,
      height: AppDimensions.depDayChevron,
      decoration: BoxDecoration(
        color: open ? AppColors.bleuArdoise : AppColors.depDayTrack,
        borderRadius: AppRadius.brSm,
      ),
      child: AnimatedRotation(
        turns: open ? 0.25 : 0,
        duration: duration,
        child: Icon(
          Icons.chevron_right_rounded,
          size: AppDimensions.kubaBannerActionIcon,
          color: open ? AppColors.kubaBannerOn : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final DateTime day;

  const _DateTile({required this.day});

  @override
  Widget build(BuildContext context) {
    // « 5 sept. » : le mois court de la langue, sans le jour.
    final month = MaterialLocalizations.of(context)
        .formatShortMonthDay(day)
        .replaceAll(RegExp(r'\d+'), '')
        .replaceAll(',', '')
        .trim();
    return ExcludeSemantics(
      child: Container(
        width: AppDimensions.depDayTile,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brSm,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${day.day}',
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                month.toUpperCase(),
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.terreCuiteDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.feeStatusPartialInk,
              fontWeight: FontWeight.w700,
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
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    if (day.hasNoAmount) return Text(l10n.depRegDayNothing, style: muted);
    Widget part(String word, Map<String, ExpenseTally> sums, Color ink) =>
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$word  '),
              TextSpan(
                text: ExpenseRegisterLabels.tallies(sums),
                style: AppTypography.finance.copyWith(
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
