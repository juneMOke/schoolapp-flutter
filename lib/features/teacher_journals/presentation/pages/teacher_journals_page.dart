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
import 'package:school_app_flutter/features/teacher_journals/data/teacher_journals_wire.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/widgets/teacher_journals_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Orga pédagogique ▸ Journal des enseignants : la semaine de chacun.
/// L'adresse retient la semaine et la tuile.
class TeacherJournalsPage extends StatefulWidget {
  const TeacherJournalsPage({super.key});

  static const weekParam = 'semaine';
  static const viewParam = 'vue';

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
  };

  void _onLocation(Map<String, String?> values) =>
      context.read<TeacherJournalsCubit>().follow(
        monday: DateTime.tryParse(values[TeacherJournalsPage.weekParam] ?? ''),
        view:
            JournalsView.values
                .where((v) => v.name == values[TeacherJournalsPage.viewParam])
                .firstOrNull ??
            JournalsView.all,
      );

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TeacherJournalsCubit, TeacherJournalsState>(
        builder: (context, state) {
          final cubit = context.read<TeacherJournalsCubit>();
          return LocationParamsSync(
            current: _params(state),
            onLocation: _onLocation,
            child: AppPageBackground(
              width: PageContentWidth.wide,
              child: PageActionShortcut(
                action: PageAction.refresh,
                onInvoke: () => unawaited(cubit.load()),
                child: OnlineOnly(
                  builder: (context, online) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.lg,
                    children: [
                      if (!online && state.load == JournalsLoad.ready)
                        EteeloNotice.warning(
                          AppLocalizations.of(context)!.tjnOffline,
                        ),
                      TeacherJournalsView(state: state, cubit: cubit),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
}
