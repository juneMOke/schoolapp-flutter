import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/month/calendar_month_painters.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le fond d'un jour du mois (maquette `CalMonthView`) : cases jointives
/// séparées d'un filet, le week-end teinté, un jour hors du mois hachuré,
/// aujourd'hui en pastille terre cuite avec « Aujourd'hui », le 1er avec son
/// mois, le jour touché encadré d'ardoise, et « +n autres » quand des
/// éléments ne tiennent pas.
///
/// Les bandes se posent par-dessus (`CalendarMonthBand`) ; la case reste la
/// cible du jour (CAL-I6), et un jour libre survolé propose « + Ajouter ».
class CalendarMonthDayCell extends StatelessWidget {
  final DateTime day;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final bool narrow;
  final bool first;
  final double headerHeight;

  /// La marge au-dessus du numéro.
  final double top;
  final int hidden;

  /// Jour libre, et le droit d'ajouter.
  final bool canAdd;

  /// Ce que contient le jour, pour le lecteur d'écran : les bandes, posées
  /// par-dessus, ne disent pas à quels jours elles s'étendent.
  final List<String> titles;
  final VoidCallback? onTap;

  const CalendarMonthDayCell({
    super.key,
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.narrow,
    required this.first,
    required this.headerHeight,
    required this.top,
    required this.hidden,
    this.canAdd = false,
    this.titles = const [],
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = [
      l10n.agdYearDayItems(
        MaterialLocalizations.of(context).formatFullDate(day),
        titles.length,
      ),
      if (isToday) l10n.schoolCalendarToday,
      ...titles,
    ].join(', ');
    final weekend = day.weekday >= DateTime.saturday;
    final background = isSelected
        ? AppColors.calendarSelectedSurface
        : !inMonth
        ? null
        : isToday
        ? AppColors.calendarTodaySurface
        : weekend
        ? AppColors.calendarWeekendSurface
        : AppColors.surfaceRaised;
    final shortMonth = MaterialLocalizations.of(
      context,
    ).formatShortMonthDay(day).replaceAll(RegExp(r'\d'), '').trim();
    return Semantics(
      selected: isSelected,
      child: EteeloActivatable(
        onActivate: onTap,
        semanticLabel: label,
        builder: (context, highlight) => ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: highlight.any && !isSelected
                  ? AppColors.calendarHover
                  : background,
              border: first
                  ? null
                  : const Border(
                      left: BorderSide(color: AppColors.calendarMonthGridLine),
                    ),
            ),
            child: CustomPaint(
              painter: inMonth || isSelected
                  ? null
                  : const CalendarHatchPainter(),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  top,
                  AppSpacing.sm,
                  AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: headerHeight,
                      child: Row(
                        children: [
                          _DayNumber(
                            day: day.day,
                            isToday: isToday,
                            dim: !inMonth,
                            weekend: weekend,
                          ),
                          if (isToday && !narrow) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                l10n.schoolCalendarToday,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: AppTypography.calendarCount.copyWith(
                                  color: AppColors.terreCuite,
                                ),
                              ),
                            ),
                          ] else if (day.day == 1 && !narrow) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                shortMonth,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.fade,
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (canAdd && highlight.any)
                      _AddPill(label: l10n.schoolCalendarAdd)
                    else if (hidden > 0)
                      Text(
                        l10n.calendarMonthMore(hidden),
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.fade,
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.bleuArdoise,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « + Ajouter » au survol d'un jour libre ; toute la case répond.
class _AddPill extends StatelessWidget {
  final String label;

  const _AddPill({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: const BoxDecoration(
      color: AppColors.bleuProfond,
      borderRadius: AppRadius.brPill,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.add_rounded,
          size: AppDimensions.agdYearAddPillIcon,
          color: AppColors.textOnDark,
        ),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
            style: AppTypography.calendarCount.copyWith(
              color: AppColors.textOnDark,
            ),
          ),
        ),
      ],
    ),
  );
}

class _DayNumber extends StatelessWidget {
  final int day;
  final bool isToday;
  final bool dim;
  final bool weekend;

  const _DayNumber({
    required this.day,
    required this.isToday,
    required this.dim,
    required this.weekend,
  });

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(
      minWidth: AppDimensions.calendarTodayDot,
      minHeight: AppDimensions.calendarTodayDot,
    ),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    alignment: Alignment.center,
    decoration: isToday
        ? const BoxDecoration(
            color: AppColors.terreCuite,
            borderRadius: AppRadius.brPill,
          )
        : null,
    child: Text(
      '$day',
      maxLines: 1,
      softWrap: false,
      style: AppTypography.labelMedium.copyWith(
        fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
        color: isToday
            ? AppColors.textOnDark
            : dim
            ? AppColors.textMutedAa
            : weekend
            ? AppColors.textSecondary
            : AppColors.textPrimary,
      ),
    ),
  );
}
