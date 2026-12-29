import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_progress.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Semaine 16 / 44 · 36 % » au-dessus de la barre de l'année, jalonnée au
/// début de chaque période.
class CalendarWeekTrack extends StatelessWidget {
  final SchoolYearProgress progress;
  final DateTime startDate;
  final DateTime endDate;

  /// Le début de chaque période montrée.
  final List<DateTime> marks;

  const CalendarWeekTrack({
    super.key,
    required this.progress,
    required this.startDate,
    required this.endDate,
    required this.marks,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final percent = (progress.ratio * 100).round();
    final style = AppTypography.labelSmall.copyWith(
      color: AppColors.kubaBannerOn,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: l10n.agdYearTrack(progress.week, progress.weekCount, percent),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.schoolCalendarWeek(progress.week, progress.weekCount),
                  style: style,
                ),
              ),
              Text(l10n.schoolCalendarPercent(percent), style: style),
            ],
          ),
          const SizedBox(height: AppSpacing.xs / 2),
          SizedBox(
            height: AppDimensions.agdYearTrackMark,
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  _track(constraints.maxWidth, progress.ratio),
            ),
          ),
        ],
      ),
    );
  }

  Widget _track(double width, double ratio) {
    final span = endDate.difference(startDate).inDays;
    return Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        _bar(width, color: AppColors.calendarProgressTrack),
        _bar(
          width * ratio,
          gradient: const LinearGradient(
            colors: [AppColors.calendarProgressStart, AppColors.agendaHeroGold],
          ),
        ),
        if (span > 0)
          for (final mark in marks)
            PositionedDirectional(
              start: (width * mark.difference(startDate).inDays / span).clamp(
                0,
                width - AppDimensions.agdYearTrackMarkWidth,
              ),
              top: 0,
              bottom: 0,
              width: AppDimensions.agdYearTrackMarkWidth,
              child: const ColoredBox(color: AppColors.agdYearTrackMark),
            ),
      ],
    );
  }

  Widget _bar(double width, {Color? color, Gradient? gradient}) => Container(
    width: width,
    height: AppDimensions.agdYearTrackHeight,
    decoration: BoxDecoration(
      color: color,
      gradient: gradient,
      borderRadius: AppRadius.brPill,
    ),
  );
}
