import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/class_courses_view.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/course_edit_popin.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/course_preview_popin.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/course_stop_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Orga pédagogique ▸ Cours : les cours d'une classe, leur enseignant et
/// leurs heures. L'adresse retient la classe, la tuile et le cours ouvert.
class ClassCoursesPage extends StatefulWidget {
  const ClassCoursesPage({super.key});

  static const classParam = 'classe';
  static const viewParam = 'vue';
  static const courseParam = 'cours';

  @override
  State<ClassCoursesPage> createState() => _ClassCoursesPageState();
}

class _ClassCoursesPageState extends State<ClassCoursesPage> {
  late final _cubit = context.read<ClassCoursesCubit>();
  bool _previewing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  static Map<String, String?> _params(ClassCoursesState state) => {
    // La première classe est celle de l'adresse nue.
    ClassCoursesPage.classParam:
        state.classroomId == state.classes?.firstOrNull?.classroomId
        ? null
        : state.classroomId,
    ClassCoursesPage.viewParam: state.view == CoursesView.all
        ? null
        : state.view.name,
    ClassCoursesPage.courseParam: state.courseId,
  };

  void _onLocation(Map<String, String?> values) => _cubit.follow(
    classroomId: values[ClassCoursesPage.classParam],
    view:
        CoursesView.values
            .where((v) => v.name == values[ClassCoursesPage.viewParam])
            .firstOrNull ??
        CoursesView.all,
    courseId: values[ClassCoursesPage.courseParam],
  );

  /// La fenêtre suit `state.courseId`, posé par un geste ou par l'adresse.
  Future<void> _preview() async {
    _previewing = true;
    final asked = await showKubaPopin<CourseGesture>(
      context,
      CoursePreviewPopin(cubit: _cubit),
    );
    _previewing = false;
    if (!mounted) return;
    _cubit.openCourse(null);
    switch (asked) {
      case (:final course, action: CourseAction.edit):
        await _edit(course);
      case (:final course, action: CourseAction.stop):
        await _stop(course);
      case null:
    }
  }

  Future<void> _edit(ClassCourse course) =>
      _gesture(course, CourseEditPopin(cubit: _cubit, course: course));

  Future<void> _stop(ClassCourse course) =>
      _gesture(course, CourseStopPopin(cubit: _cubit, course: course));

  Future<void> _gesture(ClassCourse course, Widget popin) async {
    final saved = await showKubaPopin<bool>(context, popin);
    if (mounted && saved == true) _cubit.highlight(course.id);
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ClassCoursesCubit, ClassCoursesState>(
        listenWhen: (_, next) =>
            !_previewing && next.data?.course(next.courseId) != null,
        listener: (context, _) => unawaited(_preview()),
        builder: (context, state) => LocationParamsSync(
          current: _params(state),
          onLocation: _onLocation,
          quietKeys: const {ClassCoursesPage.courseParam},
          child: AppPageBackground(
            width: PageContentWidth.wide,
            child: PageActionShortcut(
              action: PageAction.refresh,
              onInvoke: () => unawaited(_cubit.load()),
              child: OnlineOnly(
                builder: (context, online) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: [
                    if (!online && state.load == CoursesLoad.ready)
                      EteeloNotice.warning(
                        AppLocalizations.of(context)!.occOffline,
                      ),
                    ClassCoursesView(
                      state: state,
                      cubit: _cubit,
                      onEdit: (c) => unawaited(_edit(c)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
