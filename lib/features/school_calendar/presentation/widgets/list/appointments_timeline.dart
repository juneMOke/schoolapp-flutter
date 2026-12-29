import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/timeline_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/timeline_step.dart';

/// « Prochains rendez-vous » : la frise de l'année, d'aujourd'hui au dernier
/// élément, une carte par élément. Elle défile de côté, au doigt ou aux
/// flèches ; toucher un rendez-vous ouvre son détail.
class AppointmentsTimeline extends StatefulWidget {
  final String yearLabel;

  /// Rendus par [pick] : jamais vides.
  final List<CalendarElement> elements;
  final DateTime today;
  final ValueChanged<CalendarElement> onOpen;

  const AppointmentsTimeline({
    super.key,
    required this.yearLabel,
    required this.elements,
    required this.today,
    required this.onOpen,
  });

  /// Tout ce qui n'est pas fini, hors périodes, dans l'ordre des dates.
  static List<CalendarElement> pick(
    List<CalendarElement> elements,
    DateTime today,
  ) =>
      [
        for (final e in elements)
          if (e.nature != CalendarNature.period && !e.endDate.isBefore(today))
            e,
      ]..sort((a, b) {
        final byStart = a.startDate.compareTo(b.startDate);
        return byStart != 0 ? byStart : a.id.compareTo(b.id);
      });

  @override
  State<AppointmentsTimeline> createState() => _AppointmentsTimelineState();
}

class _AppointmentsTimelineState extends State<AppointmentsTimeline> {
  static const _animated = 6;

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _move(int direction, double step) {
    final position = _scroll.position;
    final target = (_scroll.offset + direction * step).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (etReduceMotion(context)) return _scroll.jumpTo(target);
    unawaited(
      _scroll.animateTo(
        target,
        duration: AppMotion.layout,
        curve: AppMotion.outCurve,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = AgendaHero.isNarrow(context);
    final step = narrow
        ? AppDimensions.agdCalStepNarrow
        : AppDimensions.agdCalStep;
    final today = narrow
        ? AppDimensions.agdCalTodayWidthNarrow
        : AppDimensions.agdCalTodayWidth;
    return Container(
      padding: EdgeInsets.all(
        narrow ? AppDimensions.agdCalPadNarrow : AppDimensions.agdCalPad,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TimelineHeader(
            yearLabel: widget.yearLabel,
            onBack: narrow ? null : () => _move(-1, step),
            onForward: narrow ? null : () => _move(1, step),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            // La place de l'ombre et du soulèvement des cartes.
            padding: const EdgeInsets.only(bottom: AppSpacing.tight),
            child: Stack(
              children: [
                PositionedDirectional(
                  start: today / 2,
                  end: 0,
                  top:
                      (AppDimensions.agdCalRail -
                          AppDimensions.agdCalRailLine) /
                      2,
                  height: AppDimensions.agdCalRailLine,
                  child: const CustomPaint(
                    painter: DashedLinePainter(
                      color: AppColors.agdCalRail,
                      dash: AppDimensions.agdCalRailDash,
                    ),
                  ),
                ),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: today,
                        child: TimelineToday(today: widget.today),
                      ),
                      for (final (i, e) in widget.elements.indexed)
                        SizedBox(
                          width: step,
                          // Au-delà de l'écran, une entrée ne se verrait pas.
                          child: i < _animated
                              ? EtRiseIn(
                                  delay: AppMotion.panelStep * (i + 3),
                                  child: _step(e),
                                )
                              : _step(e),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _step(CalendarElement e) => TimelineStep(
    element: e,
    today: widget.today,
    onTap: () => widget.onOpen(e),
  );
}
