import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/class_evaluations_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Orga pédagogique ▸ Évaluations : une classe, un cours, une évaluation, en
/// lecture. L'adresse retient où l'on est.
class ClassEvaluationsPage extends StatefulWidget {
  const ClassEvaluationsPage({super.key, this.now = DateTime.now});

  static const classParam = 'classe';
  static const viewParam = 'vue';
  static const courseParam = 'cours';
  static const evaluationParam = 'evaluation';
  static const tabParam = 'onglet';

  final DateTime Function() now;

  @override
  State<ClassEvaluationsPage> createState() => _ClassEvaluationsPageState();
}

class _ClassEvaluationsPageState extends State<ClassEvaluationsPage> {
  late final _cubit = context.read<ClassEvaluationsCubit>();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  static Map<String, String?> _params(ClassEvaluationsState s) => {
    // La première classe est celle de l'adresse nue.
    ClassEvaluationsPage.classParam:
        s.classroomId == s.classes?.firstOrNull?.classroomId
        ? null
        : s.classroomId,
    ClassEvaluationsPage.viewParam: s.view == ClassView.courses
        ? null
        : s.view.name,
    ClassEvaluationsPage.courseParam: s.courseId,
    ClassEvaluationsPage.evaluationParam: s.evaluationId,
    ClassEvaluationsPage.tabParam: s.evaluationId != null
        ? s.sheetTab?.name
        : s.courseId != null && s.courseTab != CourseTab.evaluations
        ? s.courseTab.name
        : null,
  };

  void _onLocation(Map<String, String?> values) {
    T? named<T extends Enum>(List<T> all, String key) =>
        all.where((v) => v.name == values[key]).firstOrNull;
    final evaluation = values[ClassEvaluationsPage.evaluationParam];
    _cubit.follow(
      classroomId: values[ClassEvaluationsPage.classParam],
      view:
          named(ClassView.values, ClassEvaluationsPage.viewParam) ??
          ClassView.courses,
      courseId: values[ClassEvaluationsPage.courseParam],
      courseTab: evaluation != null
          ? _cubit.state.courseTab
          : named(CourseTab.values, ClassEvaluationsPage.tabParam) ??
                CourseTab.evaluations,
      evaluationId: evaluation,
      sheetTab: evaluation == null
          ? null
          : named(SheetTab.values, ClassEvaluationsPage.tabParam),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ClassEvaluationsCubit, ClassEvaluationsState>(
        builder: (context, state) => LocationParamsSync(
          current: _params(state),
          onLocation: _onLocation,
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
                    if (!online)
                      EteeloNotice.warning(
                        AppLocalizations.of(context)!.oevOffline,
                      ),
                    ClassEvaluationsView(
                      state: state,
                      cubit: _cubit,
                      today: widget.now(),
                      online: online,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
