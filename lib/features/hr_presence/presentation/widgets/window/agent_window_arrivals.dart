import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_schedule.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_arrivals_painter.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Heures d'arrivée » : la moyenne du serveur, les jours au-delà de la
/// tolérance, et la courbe des arrivées du mois.
class AgentWindowArrivals extends StatelessWidget {
  final HrAttendanceAgentMonth month;

  /// `null` : l'horaire de l'école n'est pas lu, la courbe se passe de bandes.
  final PresenceSchedule? schedule;

  const AgentWindowArrivals({
    super.key,
    required this.month,
    required this.schedule,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = [
      for (final day in month.days)
        if (!day.future) day,
    ];
    final hasTimes = days.any((day) => ClockTime.tryParse(day.arrival) != null);
    final average = month.averageArrival;
    return AgentWindowCard(
      icon: Icons.schedule,
      title: l10n.hrPresFileArrivals,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              if (average != null)
                _figure(
                  l10n.hrPresFileArrivalAverage,
                  average,
                  AppColors.presenceMarkPresentInk,
                ),
              _figure(
                l10n.hrPresFileBeyond,
                l10n.hrPresFileDayCount(month.kpis.late),
                month.kpis.late > 0
                    ? AppColors.presenceMarkLateInk
                    : AppColors.presenceMarkPresentInk,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (hasTimes)
            _curve(context, days)
          else
            Text(
              l10n.hrPresFileArrivalsNone,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
        ],
      ),
    );
  }

  static Widget _figure(String label, String value, Color ink) => Text.rich(
    TextSpan(
      text: '$label ',
      children: [
        TextSpan(
          text: value,
          style: TextStyle(color: ink, fontWeight: FontWeight.w700),
        ),
      ],
    ),
    style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
  );

  // Les jours sont dits un par un dans le calendrier : la courbe se tait.
  Widget _curve(BuildContext context, List<HrAttendanceDay> days) =>
      ExcludeSemantics(
        child: SizedBox(
          height: AppDimensions.hrPresFileCurveHeight,
          child: TweenAnimationBuilder<double>(
            key: ValueKey((month.agent.staffMemberId, month.month)),
            tween: Tween(begin: 0, end: 1),
            duration: etDuration(context, AppMotion.dashTrace),
            curve: AppMotion.glide,
            builder: (context, progress, _) => CustomPaint(
              size: Size.infinite,
              painter: AgentArrivalsPainter(
                days: days,
                schedule: schedule,
                progress: progress,
              ),
            ),
          ),
        ),
      );
}
