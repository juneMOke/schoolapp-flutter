import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/lesson_card.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/lesson_content_panel.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/lesson_rail.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Partie « Leçons » : le sommaire, et la leçon choisie.
class LessonsPart extends StatefulWidget {
  final OpenChapter open;

  /// Nulle ou retirée : celle où en sont les classes.
  final String? lessonId;
  final ValueChanged<String> onLesson;
  final String Function() newId;
  final VoidCallback? onJournal;

  /// Nuls : le compte lit seulement.
  final ValueChanged<ProgrammeLesson>? onSkip;
  final void Function(ProgrammeLesson lesson, List<ProgrammeClass> classes)?
  onPutBack;
  final Future<Failure?> Function(String lessonId, List<LessonBlock> blocks)?
  onContent;

  const LessonsPart({
    super.key,
    required this.open,
    required this.lessonId,
    required this.onLesson,
    required this.newId,
    required this.onJournal,
    required this.onSkip,
    required this.onPutBack,
    required this.onContent,
  });

  @override
  State<LessonsPart> createState() => _LessonsPartState();
}

class _LessonsPartState extends State<LessonsPart> {
  bool _forward = true;

  /// Sans choix, la leçon ouverte reste la même quand l'avancement change.
  late String? _default = widget.open.currentLesson?.id;

  ProgrammeLesson? get _lesson => _find(widget.lessonId) ?? _fallback;

  ProgrammeLesson? get _fallback {
    final kept = _find(_default);
    if (kept != null) return kept;
    final current = widget.open.currentLesson;
    _default = current?.id;
    return current;
  }

  ProgrammeLesson? _find(String? id) =>
      widget.open.chapter.lessons.where((l) => l.id == id).firstOrNull;

  int _rank(String? id) =>
      widget.open.chapter.lessons.indexWhere((l) => l.id == id);

  void _show(ProgrammeLesson lesson) {
    if (lesson.id == _lesson?.id) return;
    setState(() => _forward = _rank(lesson.id) > _rank(_lesson?.id));
    widget.onLesson(lesson.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final open = widget.open;
    final lesson = _lesson;
    if (lesson == null) {
      return EteeloEmptyResult(
        medallionIcon: Icons.checklist_rounded,
        label: l10n.crsChNoLessonTitle,
        description: open.mine
            ? l10n.crsChNoLessonHint
            : l10n.crsChNoLessonSchool,
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final strip = box.maxWidth < AppBreakpoints.chapterRailMin * scale;
        final rail = LessonRail(
          open: open,
          selected: lesson,
          onLesson: _show,
          strip: strip,
        );
        final view = EtStepSwitcher(
          stepKey: lesson.id,
          forward: _forward,
          child: _view(l10n, lesson),
        );
        return strip
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [rail, view],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.lg,
                children: [
                  SizedBox(width: AppDimensions.crsChRail * scale, child: rail),
                  Expanded(child: view),
                ],
              );
      },
    );
  }

  Widget _view(AppLocalizations l10n, ProgrammeLesson lesson) {
    final lessons = widget.open.chapter.lessons;
    final rank = lessons.indexOf(lesson);
    final (skip, put, content) = (
      widget.onSkip,
      widget.onPutBack,
      widget.onContent,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        LessonCard(
          open: widget.open,
          lesson: lesson,
          onJournal: widget.onJournal,
          onSkip: skip == null ? null : () => skip(lesson),
          onPutBack: put == null ? null : (classes) => put(lesson, classes),
        ),
        LessonContentPanel(
          key: ValueKey(lesson.id),
          blocks: widget.open.sheet.contentOf(lesson.id),
          newId: widget.newId,
          save: content == null ? null : (blocks) => content(lesson.id, blocks),
        ),
        if (lessons.length > 1)
          LayoutBuilder(
            builder: (context, box) {
              final previous = rank == 0
                  ? null
                  : _NeighbourCard(
                      rank: rank,
                      lesson: lessons[rank - 1],
                      next: false,
                      onTap: () => _show(lessons[rank - 1]),
                    );
              final next = rank == lessons.length - 1
                  ? null
                  : _NeighbourCard(
                      rank: rank + 2,
                      lesson: lessons[rank + 1],
                      next: true,
                      onTap: () => _show(lessons[rank + 1]),
                    );
              return box.maxWidth <
                      AppBreakpoints.dialogCompactMax *
                          MediaQuery.textScalerOf(context).scale(1)
                  ? Column(spacing: AppSpacing.sm, children: [?previous, ?next])
                  : IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.md,
                        children: [
                          Expanded(child: previous ?? const SizedBox.shrink()),
                          Expanded(child: next ?? const SizedBox.shrink()),
                        ],
                      ),
                    );
            },
          ),
      ],
    );
  }
}

/// « Leçon suivante : 4. Multiplication et division ».
class _NeighbourCard extends StatelessWidget {
  final int rank;
  final ProgrammeLesson lesson;
  final bool next;
  final VoidCallback onTap;

  const _NeighbourCard({
    required this.rank,
    required this.lesson,
    required this.next,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(AppDimensions.rtbPanelRadius);
    final arrow = Container(
      width: AppDimensions.crsTile,
      height: AppDimensions.crsTile,
      decoration: const BoxDecoration(
        color: AppColors.crsJnSoft,
        borderRadius: AppRadius.brMd,
      ),
      child: Icon(
        next ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded,
        size: AppDimensions.agendaActionIcon,
        color: AppColors.bleuArdoise,
      ),
    );
    final words = Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: next
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            next ? l10n.mcrNextLesson : l10n.mcrPreviousLesson,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            '$rank. ${lesson.title}',
            textAlign: next ? TextAlign.end : TextAlign.start,
            style: AppTypography.titleSmall,
          ),
        ],
      ),
    );
    return Semantics(
      button: true,
      child: DecoratedBox(
        decoration: ResultsPanel.decoration(),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                spacing: AppSpacing.md,
                children: next ? [words, arrow] : [arrow, words],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
