import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/screen_back_scope.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/teacher_journals/data/teacher_journals_wire.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_sheet_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/sheet/teacher_sheet_view.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_journals_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Orga pédagogique ▸ Journal des enseignants : la semaine de chacun.
/// L'adresse retient la semaine, la tuile, l'enseignant ouvert et son jour.
class TeacherJournalsPage extends StatefulWidget {
  const TeacherJournalsPage({super.key});

  static const weekParam = 'semaine';
  static const viewParam = 'vue';
  static const teacherParam = 'enseignant';
  static const dayParam = 'jour';

  @override
  State<TeacherJournalsPage> createState() => _TeacherJournalsPageState();
}

class _TeacherJournalsPageState extends State<TeacherJournalsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<TeacherJournalsCubit>().load());
  }

  static Map<String, String?> _params(TeacherJournalsState state) => {
    TeacherJournalsPage.weekParam: switch (state.monday) {
      final monday? => TeacherJournalsWire.dayParam(monday),
      null => null,
    },
    TeacherJournalsPage.viewParam: state.view == JournalsView.all
        ? null
        : state.view.name,
    TeacherJournalsPage.teacherParam: state.teacherId,
    TeacherJournalsPage.dayParam: switch (state.day) {
      final day? when state.teacherId != null => TeacherJournalsWire.dayParam(
        day,
      ),
      _ => null,
    },
  };

  void _onLocation(Map<String, String?> values) =>
      context.read<TeacherJournalsCubit>().follow(
        monday: DateTime.tryParse(values[TeacherJournalsPage.weekParam] ?? ''),
        view:
            JournalsView.values
                .where((v) => v.name == values[TeacherJournalsPage.viewParam])
                .firstOrNull ??
            JournalsView.all,
        teacherId: values[TeacherJournalsPage.teacherParam],
        day: DateTime.tryParse(values[TeacherJournalsPage.dayParam] ?? ''),
      );

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherJournalsCubit, TeacherJournalsState>(
        builder: (context, state) {
          final cubit = context.read<TeacherJournalsCubit>();
          return LocationParamsSync(
            current: _params(state),
            onLocation: _onLocation,
            child: ScreenBackScope(
              canPop: state.teacherId == null,
              onBack: cubit.closeTeacher,
              child: AppPageBackground(
                width: PageContentWidth.wide,
                child: PageActionShortcut(
                  action: PageAction.refresh,
                  onInvoke: () {
                    unawaited(cubit.load());
                    if (state.teacherId != null) {
                      unawaited(context.read<TeacherSheetCubit>().load());
                    }
                  },
                  child: OnlineOnly(
                    builder: (context, online) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.lg,
                      children: [
                        if (!online && state.load == JournalsLoad.ready)
                          EteeloNotice.warning(
                            AppLocalizations.of(context)!.tjnOffline,
                          ),
                        state.teacherId == null
                            ? TeacherJournalsView(
                                state: state,
                                cubit: cubit,
                                online: online,
                              )
                            : TeacherSheetView(
                                state: state,
                                cubit: cubit,
                                online: online,
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}
