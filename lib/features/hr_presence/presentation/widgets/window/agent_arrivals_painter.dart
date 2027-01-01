import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_schedule.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';

/// La courbe des arrivées : tôt en haut, tard en bas ; vert avant l'heure,
/// ocre dans la tolérance, rouge au-delà. Un jour sans heure coupe le trait.
class AgentArrivalsPainter extends CustomPainter {
  final List<HrAttendanceDay> days;
  final PresenceSchedule? schedule;

  /// De 0 à 1 : la part tracée.
  final double progress;

  const AgentArrivalsPainter({
    required this.days,
    required this.schedule,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(
      AppDimensions.hrPresFileCurveLeft,
      0,
      size.width - AppSpacing.sm,
      size.height - AppDimensions.hrPresFileCurveBottom,
    );
    final times = [for (final day in days) ClockTime.tryParse(day.arrival)];
    final marks = [
      for (final time in times) ?time?.minutes,
      if (schedule case final s?) ...[s.start.minutes, s.lastOnTime.minutes],
    ];
    final low = marks.reduce(math.min) - AppDimensions.hrPresFileCurveMargin;
    final high = marks.reduce(math.max) + AppDimensions.hrPresFileCurveMargin;
    double y(int minutes) =>
        area.top + area.height * (minutes - low) / (high - low);
    double x(int index) => days.length == 1
        ? area.center.dx
        : area.left + area.width * index / (days.length - 1);

    _bands(canvas, area, y);
    _days(canvas, area, x);
    _trace(canvas, area, times, x, y);
  }

  void _bands(Canvas canvas, Rect area, double Function(int) y) {
    final schedule = this.schedule;
    if (schedule == null) return;
    final start = y(schedule.start.minutes);
    final end = y(schedule.lastOnTime.minutes);
    void band(double top, double bottom, Color color) => canvas.drawRect(
      Rect.fromLTRB(area.left, top, area.right, bottom),
      Paint()..color = color,
    );
    band(area.top, start, AppColors.presenceMarkPresentSoft);
    band(start, end, AppColors.presenceMarkLateSoft);
    band(end, area.bottom, AppColors.presenceMarkAbsentSoft);
    _limit(canvas, area, start, schedule.start, AppColors.presenceMarkPresent);
    if (schedule.toleranceMinutes > 0) {
      _limit(
        canvas,
        area,
        end,
        schedule.lastOnTime,
        AppColors.presenceMarkLate,
      );
    }
  }

  static void _limit(
    Canvas canvas,
    Rect area,
    double y,
    ClockTime time,
    Color color,
  ) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = area.left; x < area.right; x += AppSpacing.tight) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + AppSpacing.xs, area.right), y),
        pen,
      );
    }
    final text = _text(time.wire, AppColors.textSecondary);
    text.paint(
      canvas,
      Offset(area.left - text.width - AppSpacing.xs, y - text.height / 2),
    );
  }

  /// Les quantièmes, éclaircis quand le mois se remplit.
  void _days(Canvas canvas, Rect area, double Function(int) x) {
    final step = (days.length / AppDimensions.hrPresFileCurveLabels).ceil();
    for (var i = 0; i < days.length; i += math.max(step, 1)) {
      final text = _text(
        '${int.parse(days[i].date.substring(8))}',
        AppColors.textMutedAa,
      );
      text.paint(
        canvas,
        Offset(x(i) - text.width / 2, area.bottom + AppSpacing.xs),
      );
    }
  }

  void _trace(
    Canvas canvas,
    Rect area,
    List<ClockTime?> times,
    double Function(int) x,
    double Function(int) y,
  ) {
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          0,
          -AppSpacing.sm,
          area.left + (area.width + AppSpacing.sm) * progress,
          area.bottom + AppSpacing.sm,
        ),
      );
    final line = Paint()
      ..color = AppColors.bleuArdoise.withValues(alpha: 0.6)
      ..strokeWidth = AppDimensions.hrPresFileCurveStroke
      ..style = PaintingStyle.stroke;
    Offset? last;
    for (final (index, time) in times.indexed) {
      final point = time == null ? null : Offset(x(index), y(time.minutes));
      if (last != null && point != null) canvas.drawLine(last, point, line);
      last = point;
    }
    for (final (index, time) in times.indexed) {
      if (time == null) continue;
      final point = Offset(x(index), y(time.minutes));
      canvas
        ..drawCircle(
          point,
          AppDimensions.hrPresFileCurveDot + 1,
          Paint()..color = AppColors.surfaceRaised,
        )
        ..drawCircle(
          point,
          AppDimensions.hrPresFileCurveDot,
          Paint()..color = PresenceTone.of(days[index].status).color,
        );
    }
    canvas.restore();
  }

  static TextPainter _text(String text, Color color) => TextPainter(
    text: TextSpan(
      text: text,
      style: AppTypography.labelSmall.copyWith(
        color: color,
        fontSize: AppDimensions.hrPresFileDayNote,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(AgentArrivalsPainter old) =>
      old.progress != progress || old.days != days || old.schedule != schedule;
}
