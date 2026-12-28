import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/calendar_summary.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendar_card_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendar_menu.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/crescent_accent.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une carte de calendrier : médaillon, année et dates, pastilles, barre des
/// natures, puis « Modifié il y a … » ou « Publié le … ». Toute la carte
/// ouvre le calendrier ; « ⋮ » porte ce que le compte peut en faire.
class CalendarCard extends StatelessWidget {
  final SchoolCalendar calendar;
  final CalendarPhase phase;
  final CalendarSummary summary;
  final DateTime today;
  final VoidCallback onOpen;

  /// Faux pour qui ne prépare pas les calendriers : pas de « à vérifier ».
  final bool showToVerify;

  /// L'année vers laquelle dupliquer ; `null` : pas offert.
  final String? duplicateYear;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;

  const CalendarCard({
    super.key,
    required this.calendar,
    required this.phase,
    required this.summary,
    required this.today,
    required this.onOpen,
    this.showToVerify = true,
    this.duplicateYear,
    this.onDuplicate,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tint = CalendarCardTint.of(phase);
    final past =
        phase == CalendarPhase.archived || phase == CalendarPhase.ended;
    return Stack(
      children: [
        EtHoverLift(
          borderRadius: AppRadius.brLg,
          builder: (context, _) => EtPressable(
            onTap: onOpen,
            borderRadius: AppRadius.brLg,
            semanticLabel: l10n.schoolCalendarTitleYear(calendar.yearLabel),
            child: CustomPaint(
              foregroundPainter: CrescentAccent(
                color: tint.accent,
                radius: AppRadius.brLg,
                top: true,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [tint.surface, AppColors.surfaceRaised],
                    stops: const [0, 0.7],
                  ),
                  borderRadius: AppRadius.brLg,
                  border: Border.all(color: tint.border),
                  boxShadow: AppElevation.shadowKpi,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md - AppSpacing.xs / 2,
                  children: [
                    _title(context, tint),
                    CalendarCardBadges(
                      calendar: calendar,
                      phase: phase,
                      summary: summary,
                      showToVerify: showToVerify,
                    ),
                    CalendarNatureBar(summary: summary, faded: past),
                    Text(
                      _foot(context),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          top: AppSpacing.xs,
          end: AppSpacing.xs,
          child: CalendarMenu(
            duplicateYear: duplicateYear,
            onDuplicate: onDuplicate,
            onDelete: onDelete,
          ),
        ),
      ],
    );
  }

  Widget _title(BuildContext context, CalendarCardTint tint) => Padding(
    // La place du menu « ⋮ ».
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.xxl),
    child: Row(
      spacing: AppSpacing.md - AppSpacing.xs / 2,
      children: [
        Container(
          width: AppDimensions.calendarCardMedallion,
          height: AppDimensions.calendarCardMedallion,
          decoration: BoxDecoration(
            color: tint.accent,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.calendar_today_outlined,
            size: AppDimensions.calendarCardMedallionIcon,
            color: AppColors.textOnDark,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                calendar.yearLabel,
                style: AppTypography.calendarCardYear.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                CalendarLabels.yearRange(
                  context,
                  calendar.startDate,
                  calendar.endDate,
                ),
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  String _foot(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final published = calendar.publishedAt;
    final updated = calendar.updatedAt;
    return [
      if (phase != CalendarPhase.draft && published != null)
        l10n.schoolCalendarPublishedOn(
          CalendarLabels.dayWithYear(context, published),
        )
      else if (updated != null)
        l10n.schoolCalendarModifiedAgo(daysSince(updated, today)),
      l10n.schoolCalendarSchoolItems(summary.schoolCount),
    ].join(' · ');
  }
}
