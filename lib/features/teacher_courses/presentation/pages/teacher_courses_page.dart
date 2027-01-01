import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_navigation.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/common/programme_write_gate.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/chapter_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/pages/chapter_page.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/course_view.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/courses_list.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/popins/chapter_preview_popin.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/popins/course_preview_popin.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/popins/teacher_chapter_form_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Cours ▸ Mes cours : les cours de l'enseignant, puis l'un d'eux. L'adresse
/// retient la tuile, le cours et la sous-branche.
class TeacherCoursesPage extends StatefulWidget {
  /// Le cubit d'un chapitre ouvert ; nul, celui de l'application.
  final ChapterCubit Function(String courseId, String chapterId)? chapterCubit;

  const TeacherCoursesPage({super.key, this.chapterCubit});

  static const viewParam = 'vue';
  static const courseParam = 'programme';
  static const branchParam = 'branche';
  static const chapterParam = 'chapitre';
  static const partParam = 'partie';
  static const lessonParam = 'lecon';

  @override
  State<TeacherCoursesPage> createState() => _TeacherCoursesPageState();
}

class _TeacherCoursesPageState extends State<TeacherCoursesPage> {
  TeacherCoursesCubit get _cubit => context.read<TeacherCoursesCubit>();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  void _onLocation(Map<String, String?> values) {
    _cubit.follow(
      view: values[TeacherCoursesPage.viewParam] == TeacherCoursesView.late.name
          ? TeacherCoursesView.late
          : TeacherCoursesView.all,
      courseId: values[TeacherCoursesPage.courseParam],
      branchId: values[TeacherCoursesPage.branchParam],
      chapterId: values[TeacherCoursesPage.chapterParam],
      part: ChapterPart.values.firstWhere(
        (p) => p.name == values[TeacherCoursesPage.partParam],
        orElse: () => ChapterPart.lessons,
      ),
      lessonId: values[TeacherCoursesPage.lessonParam],
    );
  }

  ChapterCubit _chapterCubit(String courseId, String chapterId) =>
      widget.chapterCubit?.call(courseId, chapterId) ??
      GetIt.instance<ChapterCubit>(param1: courseId, param2: chapterId);

  void _preview(List<TeacherCourse> courses, int index) => unawaited(
    showKubaPopin<void>(
      context,
      CoursePreviewPopin(
        courses: courses,
        index: index,
        today: _cubit.today,
        onOpen: (c) => _cubit.openCourse(c.id),
        onChapter: _previewChapter,
        onTimetable: CoursNavigation.timetableOpener(context),
      ),
    ),
  );

  void _previewChapter(TeacherCourse course, ProgrammeChapter chapter) {
    final writes =
        ProgrammeWriteGate.allows(context) &&
        !SessionWriteGate.blocksWritesOf(context);
    unawaited(
      showKubaPopin<void>(
        context,
        ChapterPreviewPopin(
          course: course,
          chapter: chapter,
          onOpen: (c) => _cubit.openChapter(course.id, c.id),
          onFix: writes ? (c) => unawaited(_fix(course, c)) : null,
          onDiscard: writes ? (c) => unawaited(_discard(c)) : null,
        ),
      ),
    );
  }

  Future<void> _fix(TeacherCourse course, ProgrammeChapter chapter) async {
    final read = await _cubit.draftOf(course, chapter.id);
    if (!mounted) return;
    await read.fold(
      (_) async => AppSnackBar.showError(
        context,
        AppLocalizations.of(context)!.mcrSaveFailed,
      ),
      (draft) => _form(course, draft),
    );
  }

  Future<void> _form(TeacherCourse course, [TeacherChapterDraft? draft]) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showKubaPopin<SavedChapter>(
      context,
      TeacherChapterFormPopin(
        course: course,
        draft: draft,
        today: _cubit.today,
        newId: _cubit.newId,
        save: (d) => _cubit.saveChapter(course, d),
      ),
    );
    if (saved == null || !mounted) return;
    unawaited(_cubit.show(saved.id));
    if (!saved.resourcesKept) {
      AppSnackBar.showError(context, l10n.mcrResourcesLost);
    } else if (draft == null) {
      AppSnackBar.showSuccess(
        context,
        l10n.mcrCreated(
          ProgrammeLabels.classes(l10n, course.programme.classes),
        ),
      );
    }
  }

  Future<void> _discard(ProgrammeChapter chapter) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showAppConfirmationDialog(
      context: context,
      title: l10n.mcrDiscardAsk(chapter.title),
      message: l10n.mcrDiscardHint,
      confirmLabel: l10n.mcrDiscard,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!sure || !mounted) return;
    final failure = await _cubit.discard(chapter.id);
    if (failure != null && mounted) {
      AppSnackBar.showError(context, l10n.mcrSaveFailed);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherCoursesCubit, TeacherCoursesState>(
        builder: (context, state) => LocationParamsSync(
          current: {
            TeacherCoursesPage.viewParam: state.view == TeacherCoursesView.all
                ? null
                : state.view.name,
            TeacherCoursesPage.courseParam: state.courseId,
            TeacherCoursesPage.branchParam: state.branchId,
            TeacherCoursesPage.chapterParam: state.chapterId,
            TeacherCoursesPage.partParam:
                state.chapterId == null || state.part == ChapterPart.lessons
                ? null
                : state.part.name,
            TeacherCoursesPage.lessonParam: state.chapterId == null
                ? null
                : state.lessonId,
          },
          onLocation: _onLocation,
          child: ScreenBackScope(
            canPop: state.courseId == null,
            onBack: state.chapterId == null
                ? _cubit.closeCourse
                : _cubit.closeChapter,
            child: switch ((state.courseId, state.chapterId)) {
              (final course?, final chapter?) => BlocProvider(
                key: ValueKey((course, chapter)),
                create: (_) => _chapterCubit(course, chapter),
                child: ChapterPage(
                  part: state.part,
                  lessonId: state.lessonId,
                  onPart: _cubit.showPart,
                  onLesson: _cubit.showLesson,
                  onBack: _cubit.closeChapter,
                ),
              ),
              _ => _page(state),
            },
          ),
        ),
      );

  Widget _page(TeacherCoursesState state) {
    final l10n = AppLocalizations.of(context)!;
    final course = state.course;
    return AppPageBackground(
      width: PageContentWidth.wide,
      child: PageActionShortcut(
        action: PageAction.refresh,
        onInvoke: () => unawaited(_cubit.refresh()),
        child: OnlineOnly(
          builder: (context, online) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              if (!online && state.data.courses.isNotEmpty)
                EteeloNotice.warning(l10n.mcrOffline),
              // Un cours retiré, ou pas encore lu : la liste dit ce qu'il en est.
              if (course == null)
                CoursesList(
                  state: state,
                  onView: _cubit.showView,
                  onOpen: (c) => _cubit.openCourse(c.id),
                  onPreview: _preview,
                  onRetry: () => unawaited(_cubit.refresh()),
                )
              else
                CourseView(
                  course: course,
                  branchId: state.branchId,
                  flash: state.flash,
                  onAdd:
                      ProgrammeWriteGate.allows(context) &&
                          !SessionWriteGate.blocksWritesOf(context)
                      ? () => unawaited(_form(course))
                      : null,
                  onBack: _cubit.closeCourse,
                  onBranch: _cubit.showBranch,
                  onChapter: (c) => _previewChapter(course, c),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
