import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_status_rule.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_display.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le statut d'une séance, en pastille claire.
class JournalFillPill extends StatelessWidget {
  final JournalStatus status;

  const JournalFillPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final visual = journalStatusVisual(status, AppLocalizations.of(context)!);
    return EteeloTonePill(
      icon: visual.icon,
      label: visual.label,
      ink: visual.color,
      soft: switch (status) {
        JournalStatus.filled => AppColors.crsDoneSoft,
        JournalStatus.prepared ||
        JournalStatus.inProgress => AppColors.crsJnSoft,
        JournalStatus.toPrepare => AppColors.crsNeutralSoft,
        JournalStatus.missing => AppColors.crsTodoSoft,
        JournalStatus.rejected => AppColors.crsLowSoft,
      },
    );
  }
}

/// Les sept rubriques, une par trait, et leur compte.
class JournalFillMeter extends StatelessWidget {
  final int count;

  const JournalFillMeter({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final full = count == JournalFields.count;
    return Semantics(
      label: l10n.crsJnFieldsSpoken(count),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimensions.crsJnMeterGap,
        children: [
          for (var i = 0; i < JournalFields.count; i++)
            Container(
              width: AppDimensions.crsJnMeterBar,
              height: AppDimensions.crsJnMeterHeight,
              decoration: BoxDecoration(
                color: i >= count
                    ? AppColors.crsJnMeterRest
                    : full
                    ? AppColors.vertSavane
                    : AppColors.bleuProfond,
                borderRadius: AppRadius.brSm,
              ),
            ),
          const SizedBox(width: AppSpacing.xs / 2),
          Text(
            l10n.crsJnFieldsCount(count),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// L'heure d'une séance ; pendant qu'elle se tient, une barre avance.
class JournalHour extends StatelessWidget {
  final JournalLine line;
  final DateTime date;
  final DateTime now;
  final bool end;

  const JournalHour({
    super.key,
    required this.line,
    required this.date,
    required this.now,
    this.end = false,
  });

  double? get _progress {
    final range = MinuteRange.fromClocks(
      line.slot?.startTime,
      line.slot?.endTime,
    );
    final running =
        JournalStatusRule.phaseOf(date, now: now, slot: line.slot) ==
        JournalPhase.during;
    if (range == null || !running) return null;
    final minute = now.hour * 60 + now.minute;
    return (minute - range.startMinute) *
        100 /
        (range.endMinute - range.startMinute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          JournalTexts.start(l10n, line),
          style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700),
        ),
        if (line.slot case final slot?)
          Text(
            l10n.crsJnUntil(journalHhmm(slot.endTime)),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        if (_progress case final percent?)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: SizedBox(
              width: AppDimensions.crsJnHourBar,
              child: ResultsGauge(
                percent: percent,
                color: AppColors.info,
                track: AppColors.crsJnSoft,
                height: AppDimensions.crsJnMeterHeight,
              ),
            ),
          ),
      ],
    );
  }
}

/// La leçon d'une séance : ce qui est écrit, sinon le chapitre au programme.
class JournalLessonText extends StatelessWidget {
  final JournalLine line;

  const JournalLessonText({super.key, required this.line});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    if (line.isBlank) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (line.planned case final chapter?) ...[
            Text(l10n.crsJnPlanned, style: muted),
            Text(
              l10n.crsJnChapterTitle(chapter.number, chapter.title),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else
            Text(l10n.crsJnNoPlanned, style: muted),
          if (!line.scheduled) _offTimetable(l10n),
        ],
      );
    }
    final objectif = line.entry?.fields.objectif.trim() ?? '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          JournalTexts.lesson(line) ??
              line.chapter?.title ??
              l10n.crsJnFreeChapter,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
        if (objectif.isNotEmpty)
          Text(
            objectif,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        if (line.chapter case final tag?)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                EteeloTonePill(
                  icon: Icons.book_outlined,
                  label: JournalTexts.chapter(l10n, tag),
                  ink: AppColors.terreCuiteDark,
                  soft: AppColors.terreCuiteSoft,
                ),
                if (tag.lesson?.done ?? false) const JournalLessonDonePill(),
              ],
            ),
          ),
        if (!line.scheduled) _offTimetable(l10n),
      ],
    );
  }

  static Widget _offTimetable(AppLocalizations l10n) => Text(
    l10n.journalOffTimetable,
    style: AppTypography.bodySmall.copyWith(color: AppColors.warningInk),
  );
}

/// « Leçon terminée ».
class JournalLessonDonePill extends StatelessWidget {
  const JournalLessonDonePill({super.key});

  @override
  Widget build(BuildContext context) => EteeloTonePill(
    icon: Icons.check_rounded,
    label: AppLocalizations.of(context)!.crsJnLessonDone,
    ink: AppColors.vertSavane,
    soft: AppColors.accueilFinancesSoft,
  );
}

/// « ── Récréation, 10:00 à 10:20 ── » entre deux séances.
class JournalBreakLine extends StatelessWidget {
  final JournalBreak pause;

  const JournalBreakLine({super.key, required this.pause});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.crsNoticeTo,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.tight,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned.fill(
            child: Center(child: Divider(height: 1, color: AppColors.border)),
          ),
          Container(
            color: AppColors.crsNoticeTo,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              AppLocalizations.of(
                context,
              )!.crsJnBreak(journalHhmm(pause.start), journalHhmm(pause.end)),
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
