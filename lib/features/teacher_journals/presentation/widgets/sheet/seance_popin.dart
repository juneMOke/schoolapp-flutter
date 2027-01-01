import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_read.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/week/journal_lesson_parts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_sheet_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/remark_thread.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/sheet_line_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une séance telle que l'enseignant l'a écrite, et ses remarques. Elle suit
/// la fiche : une remarque envoyée s'y montre aussitôt.
class SheetSeancePopin extends StatefulWidget {
  final DateTime date;
  final int index;
  final bool online;

  const SheetSeancePopin({
    super.key,
    required this.date,
    required this.index,
    required this.online,
  });

  @override
  State<SheetSeancePopin> createState() => _SheetSeancePopinState();
}

class _SheetSeancePopinState extends State<SheetSeancePopin> {
  late int _index = widget.index;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherSheetCubit, TeacherSheetState>(
        builder: (context, state) {
          final sheet = state.sheet;
          final day = sheet?.on(widget.date);
          final line = day?.lines.elementAtOrNull(_index);
          return sheet == null || day == null || line == null
              ? const SizedBox.shrink()
              : _popin(context, sheet, day, line);
        },
      );

  Widget _popin(
    BuildContext context,
    TeacherJournalSheet sheet,
    SheetDay day,
    SheetLine line,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<TeacherSheetCubit>();
    final range = JournalTexts.range(l10n, line.line);
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: CoursClassTile(
        className: line.line.classroomLabel,
        toneIndex: line.line.classRank,
        size: AppDimensions.crsTileHero,
      ),
      overtitle:
          '${TeacherJournalLabels.name(l10n, sheet.teacher)}, '
          '${TimetableDates.weekdayDay(context, day.date)}',
      title: JournalTexts.course(l10n, line.line),
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            JournalFillPill(status: line.line.status),
            if (range != null) CoursHeroMeta(Icons.schedule_rounded, range),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (line.line.isBlank)
            KubaPopinCard(
              child: _Blank(missing: line.line.status == JournalStatus.missing),
            )
          else
            KubaPopinCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  SheetLessonText(line),
                  if (line.chapter case final chapter?)
                    Text(
                      chapter,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          if (!line.line.isBlank) JournalSeanceRead(line: line.line),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                PopinCardTitle(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: l10n.tjnRemarksTitle,
                ),
                RemarkThread(
                  key: ValueKey(_index),
                  remarks: day.remarksOn(line.line),
                  label: l10n.tjnRemarkOnSession,
                  onSend: !widget.online
                      ? null
                      : (id, text) => cubit.remark(
                          id: id,
                          date: day.date,
                          text: text,
                          courseId: line.line.coursId,
                          timeSlotId: line.line.timeSlotId,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      foot: day.lines.length < 2
          ? null
          : PopinPager(
              index: _index,
              count: day.lines.length,
              onIndex: (i) => setState(() => _index = i),
              previousTooltip: l10n.crsJnPrevious,
              nextTooltip: l10n.crsJnNext,
              label: l10n.tjnClose,
              icon: Icons.close_rounded,
              onOpen: () => Navigator.of(context).pop(),
            ),
    );
  }
}

/// La séance n'a rien : le dire plutôt qu'une suite de tirets.
class _Blank extends StatelessWidget {
  final bool missing;

  const _Blank({required this.missing});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      spacing: AppSpacing.sm,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: missing ? AppColors.crsLowSoft : AppColors.bleuArdoiseSoft,
            borderRadius: AppRadius.brMd,
          ),
          child: Icon(
            missing ? Icons.error_outline_rounded : Icons.schedule_rounded,
            color: missing ? AppColors.error : AppColors.bleuArdoise,
          ),
        ),
        Text(
          missing ? l10n.tjnBlankTitle : l10n.tjnNotYet,
          textAlign: TextAlign.center,
          style: AppTypography.titleSmall,
        ),
        if (missing)
          Text(
            l10n.tjnBlankHint,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}
