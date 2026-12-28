import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_progress.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendar_menu.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La ligne d'année du bandeau : l'anneau de l'avancement, l'année et son
/// état, « Semaine 16 sur 44 · dates · publié le … », puis « Ouvrir le
/// calendrier ». Un brouillon y porte aussi « Publier » et son menu.
class HeroYearLine extends StatelessWidget {
  final SchoolCalendar calendar;
  final CalendarPhase phase;

  /// `null` hors de l'année scolaire.
  final SchoolYearProgress? progress;
  final DateTime today;
  final VoidCallback onOpen;
  final VoidCallback? onPublish;
  final VoidCallback? onDelete;

  const HeroYearLine({
    super.key,
    required this.calendar,
    required this.phase,
    required this.progress,
    required this.today,
    required this.onOpen,
    this.onPublish,
    this.onDelete,
  });

  bool get _draft => phase == CalendarPhase.draft;

  /// Une année terminée est pleine.
  int get _percent => ((progress?.ratio ?? 1) * 100).round();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ring = AgendaRing(
      percent: _percent,
      label: l10n.agdCalPercent(_percent),
      semantics: l10n.agdCalProgress(_percent),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final text = _text(context);
        final actions = _actions(l10n);
        if (box.maxWidth < AppDimensions.agdCalYearLineStackMax) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              ring,
              text,
              Align(alignment: AlignmentDirectional.centerEnd, child: actions),
            ],
          );
        }
        final wide = box.maxWidth >= AppDimensions.agdCalYearLineRowMin;
        return Row(
          crossAxisAlignment: wide
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            ring,
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: wide
                  ? text
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.md,
                      children: [text, actions],
                    ),
            ),
            if (wide) ...[const SizedBox(width: AppSpacing.md), actions],
          ],
        );
      },
    );
  }

  Widget _text(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.resultsBannerText.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              calendar.yearLabel,
              style: AppTypography.agendaHeroYear.copyWith(
                color: AppColors.kubaBannerOn,
              ),
            ),
            AgendaHeroPill(
              CalendarLabels.phase(l10n, phase),
              tone: switch (phase) {
                CalendarPhase.inForce => AgendaPillTone.live,
                CalendarPhase.draft => AgendaPillTone.draft,
                _ => AgendaPillTone.neutral,
              },
            ),
          ],
        ),
        Text(_facts(context), style: style),
        if (_draft)
          Text(
            l10n.agdCalDraftNotice,
            style: style.copyWith(color: AppColors.agendaHeroGold),
          ),
      ],
    );
  }

  String _facts(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final published = calendar.publishedAt;
    final updated = calendar.updatedAt;
    return [
      if (progress case final p?) l10n.agdCalWeekOf(p.week, p.weekCount),
      CalendarLabels.yearRange(context, calendar.startDate, calendar.endDate),
      if (!_draft && published != null)
        l10n.schoolCalendarPublishedLine(
          CalendarLabels.dayWithYear(context, published),
        ),
      if (_draft && updated != null)
        l10n.schoolCalendarModifiedLine(daysSince(updated, today)),
    ].join(' · ');
  }

  Widget _actions(AppLocalizations l10n) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (onPublish case final publish?)
        AgendaHeroAction(
          label: l10n.schoolCalendarPublish,
          icon: Icons.campaign_outlined,
          onPressed: publish,
        ),
      AgendaHeroAction(
        label: l10n.schoolCalendarOpen,
        trailing: Icons.arrow_forward_rounded,
        veiled: true,
        onPressed: onOpen,
      ),
      if (onDelete != null)
        CalendarMenu(color: AppColors.kubaBannerOn, onDelete: onDelete),
    ],
  );
}
