import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_nature_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les jours du mois en cartes qui défilent : l'abrégé, le numéro, un point
/// par nature du jour. Le jour choisi se tient au milieu.
class CalendarDayStrip extends StatefulWidget {
  final List<DateTime> days;
  final DateTime selected;
  final DateTime today;
  final List<CalendarElement> elements;
  final ValueChanged<DateTime> onSelect;

  const CalendarDayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.today,
    required this.elements,
    required this.onSelect,
  });

  @override
  State<CalendarDayStrip> createState() => _CalendarDayStripState();
}

class _CalendarDayStripState extends State<CalendarDayStrip> {
  final _scroll = ScrollController();

  static const _step = AppDimensions.agdYearDayCard + AppSpacing.tight;

  @override
  void initState() {
    super.initState();
    _center(animate: false);
  }

  @override
  void didUpdateWidget(CalendarDayStrip old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _center(animate: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _center({
    required bool animate,
  }) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_scroll.hasClients) return;
    final index = widget.days.indexOf(widget.selected);
    if (index < 0) return;
    final position = _scroll.position;
    final target =
        (index * _step -
                (position.viewportDimension - AppDimensions.agdYearDayCard) / 2)
            .clamp(0.0, position.maxScrollExtent);
    if (!animate || etReduceMotion(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: AppMotion.layout,
        curve: AppMotion.easeOut,
      );
    }
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _scroll,
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      spacing: AppSpacing.tight,
      children: [
        for (final day in widget.days)
          _DayCard(
            day: day,
            selected: day == widget.selected,
            isToday: day == widget.today,
            elements: [
              for (final e in widget.elements)
                if (e.covers(day)) e,
            ],
            onTap: () => widget.onSelect(day),
          ),
      ],
    ),
  );
}

class _DayCard extends StatelessWidget {
  final DateTime day;
  final bool selected;
  final bool isToday;
  final List<CalendarElement> elements;
  final VoidCallback onTap;

  const _DayCard({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.elements,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = selected
        ? AppColors.textOnDark
        : CalendarDays.isWeekend(day)
        ? AppColors.textMuted
        : AppColors.bleuProfond;
    final short = l10n
        .calendarWeekdayShort('${day.weekday}')
        .replaceAll('.', '')
        .toUpperCase();
    final natures = {for (final e in elements) e.nature};
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.agdYearDayItems(
        CalendarLabels.weekdayDay(context, day),
        elements.length,
      ),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brLg,
        child: AnimatedContainer(
          duration: etDuration(context, AppMotion.fast),
          width: AppDimensions.agdYearDayCard,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.agdYearDayCardHeight,
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: selected ? AppColors.bleuProfond : AppColors.surfaceRaised,
            borderRadius: AppRadius.brLg,
            border: Border.all(
              color: selected
                  ? AppColors.bleuProfond
                  : isToday
                  ? AppColors.orDoux
                  : AppColors.border,
            ),
            boxShadow: selected ? AppElevation.shadowRaised : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                short,
                maxLines: 1,
                style: AppTypography.calendarCount.copyWith(
                  color: selected ? AppColors.kubaBannerOnMuted : ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${day.day}',
                style: AppTypography.agdYearDayNumber.copyWith(color: ink),
              ),
              const SizedBox(height: AppSpacing.xs / 2),
              SizedBox(
                height: AppDimensions.agdYearDayDot,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.xs / 2,
                  children: [
                    for (final nature in natures)
                      Container(
                        width: AppDimensions.agdYearDayDot,
                        decoration: BoxDecoration(
                          color: nature.tone.tone,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
