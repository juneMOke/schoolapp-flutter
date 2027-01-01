import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_file_preview.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_navigation.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_enums.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_ressource.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/common/programme_write_gate.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programmes_states.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/chapter_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/teacher_course_labels.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/chapter_hero.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/lessons_part.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/preparation_part.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/tracking_part.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/popins/skip_lesson_popin.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/popins/teacher_chapter_form_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Cours ▸ Mes cours ▸ un chapitre : ses leçons, le suivi des classes et sa
/// préparation. La partie et la leçon viennent de l'adresse.
class ChapterPage extends StatefulWidget {
  final ChapterPart part;
  final String? lessonId;
  final ValueChanged<ChapterPart> onPart;
  final ValueChanged<String> onLesson;
  final VoidCallback onBack;

  const ChapterPage({
    super.key,
    required this.part,
    required this.lessonId,
    required this.onPart,
    required this.onLesson,
    required this.onBack,
  });

  @override
  State<ChapterPage> createState() => _ChapterPageState();
}

class _ChapterPageState extends State<ChapterPage> {
  ChapterCubit get _cubit => context.read<ChapterCubit>();
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  void didUpdateWidget(ChapterPage old) {
    super.didUpdateWidget(old);
    if (old.part != widget.part) _forward = widget.part.index > old.part.index;
  }

  void _say(Failure? failure, [String? done]) {
    if (!mounted) return;
    if (failure != null) {
      AppSnackBar.showError(
        context,
        AppLocalizations.of(context)!.crsChSaveFailed,
      );
    } else if (done != null) {
      AppSnackBar.showSuccess(context, done);
    }
  }

  Future<void> _skip(OpenChapter open, ProgrammeLesson lesson) =>
      showKubaPopin<void>(
        context,
        SkipLessonPopin(
          open: open,
          lesson: lesson,
          save: (classes, reason) =>
              _cubit.mark(lesson.id, classes, reason: reason),
        ),
      );

  Future<void> _putBack(
    ProgrammeLesson lesson,
    List<ProgrammeClass> classes,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final failure = await _cubit.mark(lesson.id, {
      for (final c in classes) c.id,
    });
    _say(failure, l10n.crsChRestored(ProgrammeLabels.classes(l10n, classes)));
  }

  Future<void> _prepare(OpenChapter open) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showKubaPopin<SavedChapter>(
      context,
      TeacherChapterFormPopin.prepare(
        open,
        today: _cubit.today,
        newId: _cubit.newId,
        save: (draft) => _cubit.save(open, draft),
        onDelete: open.deletable ? () => unawaited(_delete(open)) : null,
      ),
    );
    if (saved == null || !mounted) return;
    unawaited(_cubit.load());
    if (!saved.resourcesKept) {
      AppSnackBar.showError(context, l10n.mcrResourcesLost);
    }
  }

  Future<void> _delete(OpenChapter open) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showAppConfirmationDialog(
      context: context,
      title: l10n.opgDeleteAsk(open.chapter.title),
      message: l10n.crsChDeleteHint,
      confirmLabel: l10n.opgDelete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!sure || !mounted) return;
    final failure = await _cubit.delete();
    if (!mounted) return;
    _say(failure, l10n.opgChapterDeleted);
    if (failure == null) widget.onBack();
  }

  Future<void> _open(ChapitreRessource r) async {
    final l10n = AppLocalizations.of(context)!;
    if (r.type == RessourceType.lien) {
      final uri = Uri.tryParse(r.url ?? '');
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }
    final read = await _cubit.openDocument(r);
    if (!mounted) return;
    await read.fold(
      (_) async =>
          AppSnackBar.showError(context, l10n.chapitreRessourceUnavailable),
      (bytes) async {
        final shown = await showEteeloFilePreview(
          context,
          title: r.nom,
          bytes: bytes,
          mimeType: r.mimeType ?? '',
          fileName: r.fileName ?? r.nom,
        );
        if (!shown && mounted) {
          AppSnackBar.showInfo(context, l10n.chapitreRessourceNotPreviewable);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) => AppPageBackground(
    width: PageContentWidth.wide,
    child: PageActionShortcut(
      action: PageAction.refresh,
      onInvoke: () => unawaited(_cubit.refresh()),
      child: BlocBuilder<ChapterCubit, ChapterState>(
        builder: (context, state) => switch (state.open) {
          final open? => _chapter(open),
          null when state.gone => _gone(),
          null when state.failure != null => ProgrammesResultsErrorState(
            failure: state.failure,
            onRetry: () => unawaited(_cubit.load()),
          ),
          null => const ProgrammesSkeleton(),
        },
      ),
    ),
  );

  Widget _gone() {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      medallionIcon: Icons.menu_book_outlined,
      label: l10n.crsChGoneTitle,
      description: l10n.crsChGoneHint,
      primaryAction: KubaButton(
        label: l10n.crsChGoneBack,
        icon: Icons.arrow_back_rounded,
        tone: KubaButtonTone.outline,
        onPressed: widget.onBack,
      ),
    );
  }

  Widget _chapter(OpenChapter open) {
    final l10n = AppLocalizations.of(context)!;
    final writes =
        ProgrammeWriteGate.allows(context) &&
        !SessionWriteGate.blocksWritesOf(context);
    final unsent = open.course.unsent[open.chapter.id];
    final refused = unsent?.state == RecordSyncState.failed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ChapterHero(
          open: open,
          part: widget.part,
          onPart: widget.onPart,
          onBack: widget.onBack,
          onPrepare: writes ? () => unawaited(_prepare(open)) : null,
        ),
        OnlineOnly(
          builder: (context, online) => online
              ? const SizedBox.shrink()
              : EteeloNotice.warning(l10n.mcrOffline),
        ),
        if (refused)
          EteeloNotice.error(TeacherCourseLabels.refusal(l10n, unsent?.code))
        else if (open.sheet.refused)
          EteeloNotice.error(l10n.crsChRefused),
        EtStepSwitcher(
          stepKey: widget.part,
          forward: _forward,
          child: switch (widget.part) {
            ChapterPart.lessons => LessonsPart(
              open: open,
              lessonId: widget.lessonId,
              onLesson: widget.onLesson,
              newId: _cubit.newId,
              onJournal: CoursNavigation.journalHomeOpener(context),
              onSkip: writes ? (l) => unawaited(_skip(open, l)) : null,
              onPutBack: writes ? (l, c) => unawaited(_putBack(l, c)) : null,
              onContent: writes ? _cubit.saveContent : null,
            ),
            ChapterPart.tracking => TrackingPart(
              open: open,
              onGoal: writes
                  ? (g, c, reached) async =>
                        _say(await _cubit.setGoal(g.id, c.id, reached: reached))
                  : null,
              onEvaluation:
                  CoursNavigation.evaluationOpener(context, '') == null
                  ? null
                  : (e) => CoursNavigation.evaluationOpener(
                      context,
                      e.coursId,
                    )?.call(e.id),
            ),
            ChapterPart.preparation => PreparationPart(
              sheet: open.sheet,
              onResource: (r) => unawaited(_open(r)),
              onAddNote: !writes
                  ? null
                  : (text) async {
                      final failure = await _cubit.addNote(text);
                      _say(failure);
                      return failure;
                    },
              onDeleteNote: writes
                  ? (id) async => _say(
                      await _cubit.deleteNote(id),
                      l10n.chapitreNoteDeleted,
                    )
                  : null,
            ),
          },
        ),
      ],
    );
  }
}
