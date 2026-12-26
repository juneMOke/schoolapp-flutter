import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_money_text.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_period_tabs.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/bloc/expense_overview_cubit.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_hero_frame.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_tile_face.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : l'année, le taux du jour, la période et quatre tuiles. Seul le
/// décaissé suit la période ; le reste est « à ce jour » (§1.2).
class ExpenseOverviewHero extends StatelessWidget {
  final ExpenseOverviewState state;
  final ValueChanged<ExpenseRegisterPeriod> onPeriod;
  final VoidCallback onToPay;
  final VoidCallback onPending;
  final VoidCallback onVisa;

  const ExpenseOverviewHero({
    super.key,
    required this.state,
    required this.onPeriod,
    required this.onToPay,
    required this.onPending,
    required this.onVisa,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overview = state.overview;
    final rate = state.local.usdToCdf;
    final range = state.range;
    final gap = SizedBox(
      height: ExpenseLayout.isNarrow(context) ? AppSpacing.md : AppSpacing.lg,
    );
    return ExpenseHeroFrame(
      foot: AppSpacing.lg,
      overtitle: overview == null
          ? l10n.depTdbOverPlain
          : l10n.depTdbOver(overview.context.schoolYear),
      title: l10n.depTdbTitle,
      action: rate == null
          ? null
          : _RateChip(rate: '1 \$ = ${ExpenseMoneyText.rate(rate)}'),
      children: [
        gap,
        ExpensePeriodTabs(
          period: state.period,
          range: range,
          today: state.today,
          yearStart: state.local.yearStart,
          overridden: false,
          yearLabel: l10n.depTdbYear,
          yearWindow: range == null
              ? null
              : l10n.finDashWindowSchoolYear(formatLongDay(range.from, l10n)),
          onChanged: onPeriod,
        ),
        if (overview != null) ...[
          gap,
          ExpenseTileGrid(stacks: true, tiles: _tiles(l10n, overview)),
        ],
      ],
    );
  }

  List<Widget> _tiles(AppLocalizations l10n, ExpenseOverview overview) {
    final salaries = {
      for (final c in overview.currencies) c.currency: ?c.ofWhichSalaries,
    };
    final toDate = overview.toDate;
    final oldest = toDate.toPay.oldestDays;
    return [
      ExpenseTileFace(
        large: true,
        icon: Icons.payments_outlined,
        edge: AppColors.depTileDisbursed,
        label: l10n.depTdbTileOut,
        figures: ExpenseOverviewLabels.figures({
          for (final c in overview.currencies) c.currency: c.disbursed,
        }),
        detail: [
          l10n.depTdbTileOutDetail(overview.disbursedCount),
          if (!overview.salariesVisible)
            l10n.depTdbNoSalaries
          else if (salaries.values.any((t) => t.count > 0))
            l10n.depTdbOfSalaries(ExpenseOverviewLabels.amounts(salaries)),
        ].join(' · '),
      ),
      ExpenseTileFace(
        large: true,
        icon: Icons.how_to_reg_outlined,
        edge: AppColors.depTileToPay,
        label: l10n.depTdbTileToPay,
        figures: ExpenseOverviewLabels.figures(toDate.toPay.byCurrency),
        detail: [
          l10n.depTdbTileToPayDetail(toDate.toPay.count),
          if (oldest != null && toDate.toPay.count > 0)
            l10n.depTdbOldest(oldest),
        ].join(' · '),
        onTap: onToPay,
      ),
      ExpenseTileFace(
        large: true,
        icon: Icons.schedule,
        edge: AppColors.depTilePending,
        label: l10n.depTdbTilePending,
        tag: l10n.depTdbOffTotals,
        figures: ExpenseOverviewLabels.figures(toDate.pending.byCurrency),
        detail: l10n.depTdbTilePendingDetail(toDate.pending.count),
        onTap: onPending,
      ),
      ExpenseTileFace(
        large: true,
        icon: Icons.approval_outlined,
        edge: AppColors.depTileToVisa,
        label: l10n.depTdbTileVisa,
        figures: ExpenseOverviewLabels.figures(toDate.toVisa.byCurrency),
        detail: l10n.depTdbTileVisaDetail(toDate.toVisa.count),
        alert: toDate.flagged.count > 0
            ? l10n.depTdbFlagged(toDate.flagged.count)
            : null,
        onTap: onVisa,
      ),
    ];
  }
}

class _RateChip extends StatelessWidget {
  final String rate;

  const _RateChip({required this.rate});

  @override
  Widget build(BuildContext context) {
    final name = AppLocalizations.of(context)!.depTdbRate('').trim();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.kubaBannerTile,
          borderRadius: AppRadius.brPill,
          border: Border.all(color: AppColors.calendarBannerTileBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.tight,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.currency_exchange_rounded,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.orDoux,
              ),
              const SizedBox(width: AppSpacing.tight),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    text: '$name  ',
                    children: [
                      TextSpan(
                        text: rate,
                        style: const TextStyle(
                          color: AppColors.kubaBannerOn,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  style: AppTypography.depControl.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
