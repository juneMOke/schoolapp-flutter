import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lesson_parts.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La leçon d'une séance : son titre, et son rang dans le chapitre.
class SheetLessonText extends StatelessWidget {
  final SheetLine line;
  final int remarks;

  const SheetLessonText(this.line, {super.key, this.remarks = 0});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blank = line.line.isBlank;
    final missing = line.line.status == JournalStatus.missing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          blank
              ? (missing ? l10n.tjnNotFilled : l10n.tjnNotYet)
              : JournalTexts.lesson(line.line) ??
                    line.lesson ??
                    line.chapter ??
                    l10n.crsJnFreeChapter,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(
            color: blank
                ? (missing ? AppColors.error : AppColors.textSecondary)
                : AppColors.textPrimary,
            fontWeight: blank ? null : FontWeight.w600,
          ),
        ),
        if (line.rank != null || remarks > 0)
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (line.rank case final rank?)
                EteeloTonePill(
                  icon: Icons.book_outlined,
                  label: rank.done
                      ? l10n.tjnLessonDone(rank.rank, rank.count)
                      : l10n.tjnLesson(rank.rank, rank.count),
                  ink: AppColors.bleuArdoise,
                  soft: AppColors.crsJnSoft,
                ),
              if (remarks > 0)
                EteeloTonePill(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: l10n.tjnRemarks(remarks),
                  ink: AppColors.warningInk,
                  soft: AppColors.crsTodoSoft,
                ),
            ],
          ),
        if (!line.line.scheduled)
          Text(
            l10n.journalOffTimetable,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.warningInk,
            ),
          ),
      ],
    );
  }
}

class SheetFill extends StatelessWidget {
  final SheetLine line;

  const SheetFill(this.line, {super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.tight,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      JournalFillPill(status: line.line.status),
      JournalFillMeter(count: line.line.entry?.fields.filledCount ?? 0),
    ],
  );
}
