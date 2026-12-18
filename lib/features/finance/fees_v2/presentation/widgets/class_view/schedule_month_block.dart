import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/schedule_entry_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un mois de l'échéancier : point de la frise (plein rouge si échu,
/// anneau terre cuite s'il porte la prochaine échéance, creux sinon), nom
/// du mois, pastille, cumul, puis ses échéances le long du filet.
class ScheduleMonthBlock extends StatelessWidget {
  final FeeScheduleData data;
  final ScheduleMonth month;
  final List<ScheduleEntry> entries;
  final bool last;
  final DateTime today;
  final ScheduleEntry? next;
  final String? hoveredFee;
  final void Function(String feeItemId, int rank) onFind;

  /// Cartes étroites : le montant sous le libellé.
  final bool stacked;

  const ScheduleMonthBlock({
    super.key,
    required this.data,
    required this.month,
    required this.entries,
    required this.last,
    required this.today,
    required this.next,
    required this.hoveredFee,
    required this.onFind,
    this.stacked = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final due = month.entries.any(
      (e) => FeeScheduleRules.isDue(e.installment, today),
    );
    final holdsNext = next != null && month.entries.contains(next);
    final (pill, pillBg, pillInk) = due
        ? (
            l10n.finFeesDuePill,
            AppColors.finFeesDueSoft,
            AppColors.finFeesDueInk,
          )
        : holdsNext
        ? (
            l10n.finFeesNextPill,
            AppColors.finFeesNextSoft,
            AppColors.terreCuite,
          )
        : (null, null, null);
    const rail = AppDimensions.finFeesRailWidth;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: rail,
            child: Column(
              children: [
                const SizedBox(height: AppDimensions.finFeesDotTop),
                _Dot(due: due, next: holdsNext),
                if (!last)
                  const Expanded(
                    child: VerticalDivider(
                      width: AppDimensions.finFeesTrackWidth,
                      thickness: AppDimensions.finFeesTrackWidth,
                      color: AppColors.finFeesTrack,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            FinFeesText.month(month.month, l10n),
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (pill != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppDimensions.finFeesPillPadV,
                              ),
                              decoration: BoxDecoration(
                                color: pillBg,
                                borderRadius: AppRadius.brPill,
                              ),
                              child: Text(
                                pill,
                                style: AppTypography.labelSmall.copyWith(
                                  color: pillInk,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      Text(
                        l10n.finFeesCumulative(
                          FinFeesText.bag(month.cumulative),
                        ),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  for (final e in entries) ...[
                    const SizedBox(height: AppSpacing.sm),
                    ScheduleEntryCard(
                      data: data,
                      entry: e,
                      due: FeeScheduleRules.isDue(e.installment, today),
                      next: e == next,
                      faded: hoveredFee != null && hoveredFee != e.fee.item.id,
                      onTap: () => onFind(e.fee.item.id, e.installment.rank),
                      stacked: stacked,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final bool due;
  final bool next;

  const _Dot({required this.due, required this.next});

  @override
  Widget build(BuildContext context) {
    final size = next ? AppDimensions.finFeesDotNext : AppDimensions.finFeesDot;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: due
            ? AppColors.finFeesDueInk
            : next
            ? AppColors.terreCuite
            : AppColors.surfaceRaised,
        border: Border.all(
          color: next
              ? AppColors.finFeesNextSoft
              : due
              ? AppColors.finFeesDueInk
              : AppColors.finFeesTrack,
          width: next
              ? AppDimensions.finFeesDotNextRing
              : AppDimensions.finFeesTrackWidth,
        ),
      ),
    );
  }
}
