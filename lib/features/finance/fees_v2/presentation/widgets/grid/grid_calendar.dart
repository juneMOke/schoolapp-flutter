import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une échéance du calendrier d'un cycle : un frais, son rang, sa date.
typedef FeeCalendarSlot = ({FeeItem item, int rank, int count, DateTime day});

/// Le pied repliable d'un cycle : « Calendrier des échéances · n échéances »
/// puis, déplié, chaque échéance du cycle par date (M8 : le chevron tourne,
/// le contenu apparaît d'un coup).
class GridCalendar extends StatefulWidget {
  final FeeScheduleData data;
  final SchoolLevelGroupBundle cycle;
  final List<FeeItem> items;

  const GridCalendar({
    super.key,
    required this.data,
    required this.cycle,
    required this.items,
  });

  /// Les échéances distinctes (frais, rang) du cycle, par date.
  static List<FeeCalendarSlot> slotsOf(
    List<FeeItem> items,
    SchoolLevelGroupBundle cycle,
  ) {
    final seen = <String>{};
    final slots = <FeeCalendarSlot>[];
    for (final item in items) {
      for (final level in cycle.levels) {
        final list = item.installmentsOf(level.id);
        for (final i in list) {
          final day = i.dueDay;
          if (day == null || !seen.add('${item.id}|${i.rank}|$day')) continue;
          slots.add((item: item, rank: i.rank, count: list.length, day: day));
        }
      }
    }
    slots.sort((a, b) => a.day.compareTo(b.day));
    return slots;
  }

  @override
  State<GridCalendar> createState() => _GridCalendarState();
}

class _GridCalendarState extends State<GridCalendar> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final slots = GridCalendar.slotsOf(widget.items, widget.cycle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: AppDimensions.finFeesMarkerIcon,
                  color: AppColors.bleuArdoise,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.finFeesGridCalendar(slots.length),
                    style: FinFeesType.strong,
                  ),
                ),
                AnimatedRotation(
                  turns: _open ? AppDimensions.finFeesChevronHalfTurn : 0,
                  duration: etDuration(context, AppMotion.chevronTurn),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: AppDimensions.finFeesChevron,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [for (final s in slots) _chip(s, l10n)],
            ),
          ),
      ],
    );
  }

  Widget _chip(FeeCalendarSlot s, AppLocalizations l10n) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: const BoxDecoration(
      color: AppColors.finFeesRow,
      borderRadius: AppRadius.brMd,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          FinFeesText.day(s.day),
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.bleuProfond,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          width: AppDimensions.finFeesFeeDot,
          height: AppDimensions.finFeesFeeDot,
          decoration: BoxDecoration(
            color: FinFeesTone.ofFee(widget.data, s.item.id),
            borderRadius: const BorderRadius.all(
              Radius.circular(AppDimensions.finFeesFeeDotRadius),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          s.count <= 1
              ? s.item.name
              : '${s.item.name} · ${l10n.finFeesInstallmentOf(s.rank, s.count)}',
          style: AppTypography.bodySmall.copyWith(color: AppColors.financeInk),
        ),
      ],
    ),
  );
}
