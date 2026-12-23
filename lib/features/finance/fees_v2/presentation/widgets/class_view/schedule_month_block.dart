import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fin_fees_find_target.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/schedule_entry_card.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un mois de l'échéancier : point de la frise (plein rouge si échu,
/// anneau terre cuite s'il porte la prochaine échéance, creux sinon), nom
/// du mois, pastille, cumul, puis ses échéances le long du filet.
class ScheduleMonthBlock extends StatelessWidget {
  final FeeScheduleData data;
  final ScheduleMonth month;
  final List<ScheduleEntry> entries;
  final bool first;
  final DateTime today;
  final ScheduleEntry? next;
  final String? hoveredFee;
  final FinFeesHighlight? highlight;
  final ValueChanged<String?> onHover;
  final ValueChanged<String> onFind;

  /// Cartes étroites : le montant sous le libellé.
  final bool stacked;

  const ScheduleMonthBlock({
    super.key,
    required this.data,
    required this.month,
    required this.entries,
    required this.first,
    required this.today,
    required this.next,
    required this.hoveredFee,
    required this.highlight,
    required this.onHover,
    required this.onFind,
    this.stacked = false,
  });

  int? _haloOf(ScheduleEntry e) {
    final h = highlight;
    final mine =
        h != null &&
        h.feeItemId == e.fee.item.id &&
        h.rank == e.installment.rank;
    return mine ? h.seq : null;
  }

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
            width: AppDimensions.finFeesRailDot,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                // Le filet part du point et suit les échéances du mois.
                const Positioned(
                  top: AppDimensions.finFeesDotNext / 2,
                  bottom: 0,
                  width: AppDimensions.finFeesTrackWidth,
                  child: ColoredBox(color: AppColors.finFeesTrack),
                ),
                if (!first)
                  const Positioned(
                    top: 0,
                    height: AppDimensions.finFeesDotNext / 2,
                    width: AppDimensions.finFeesTrackWidth,
                    child: ColoredBox(color: AppColors.finFeesTrack),
                  ),
                _Dot(due: due, next: holdsNext),
              ],
            ),
          ),
          const SizedBox(width: rail - AppDimensions.finFeesRailDot),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppDimensions.finFeesDotNext,
                    ),
                    child: Wrap(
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
                              style: FinFeesType.title,
                            ),
                            if (pill != null)
                              FinFeesPill(
                                label: pill,
                                background: pillBg!,
                                ink: pillInk!,
                              ),
                          ],
                        ),
                        Text(
                          l10n.finFeesCumulative(
                            FinFeesText.bag(month.cumulative),
                          ),
                          style: FinFeesType.note,
                        ),
                      ],
                    ),
                  ),
                  for (final (i, e) in entries.indexed) ...[
                    SizedBox(height: i == 0 ? AppSpacing.xs : AppSpacing.tight),
                    FinFeesFindTarget(
                      haloId: _haloOf(e),
                      borderRadius: AppRadius.brMd,
                      child: ScheduleEntryCard(
                        data: data,
                        entry: e,
                        due: FeeScheduleRules.isDue(e.installment, today),
                        next: e == next,
                        faded:
                            hoveredFee != null && hoveredFee != e.fee.item.id,
                        linked: hoveredFee == e.fee.item.id,
                        onHover: (v) => onHover(v ? e.fee.item.id : null),
                        onTap: () => onFind(e.fee.item.id),
                        stacked: stacked,
                      ),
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

/// Le point de la frise : rouge cerclé de rose (échu), terre cuite cerclé
/// d'orangé (prochaine échéance), anneau gris-bleu (à venir).
class _Dot extends StatelessWidget {
  final bool due;
  final bool next;

  const _Dot({required this.due, required this.next});

  @override
  Widget build(BuildContext context) {
    final (size, fill, ring, width) = due
        ? (
            AppDimensions.finFeesDotIdle,
            AppColors.finFeesDueInk,
            AppColors.finFeesDotDueRing,
            AppDimensions.finFeesDotRing,
          )
        : next
        ? (
            AppDimensions.finFeesDotNext,
            AppColors.terreCuite,
            AppColors.finFeesNextSoft,
            AppDimensions.finFeesDotNextRing,
          )
        : (
            AppDimensions.finFeesDotIdle,
            AppColors.surfaceRaised,
            AppColors.finFeesDotIdle,
            AppDimensions.finFeesDotIdleRing,
          );
    // Tous centrés à la même hauteur que le nom du mois.
    return SizedBox(
      height: AppDimensions.finFeesDotNext,
      child: OverflowBox(
        minWidth: 0,
        minHeight: 0,
        maxWidth: size,
        maxHeight: size,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill,
            border: Border.all(color: ring, width: width),
          ),
        ),
      ),
    );
  }
}
