import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/hero/class_timetable_hero.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/states/class_timetable_empty_states.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/states/class_timetable_error_state.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/states/timetable_skeleton.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_board.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Agenda & Horaires ▸ Emploi du temps : l'emploi du temps d'une classe,
/// consulté en semaine ou à la journée, et construit en brouillon. L'adresse
/// retient la classe, la vue, le jour et la semaine.
class ClassTimetablePage extends StatelessWidget {
  /// L'instant présent ; l'horloge par défaut.
  final DateTime Function() clock;

  const ClassTimetablePage({super.key, this.clock = DateTime.now});

  static const classParam = 'classe';
  static const modeParam = 'vue';
  static const dayParam = 'jour';
  static const weekParam = 'semaine';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GetIt.instance<ClassTimetableCubit>()..load(pull: true),
    child: BlocListener<ClassTimetableCubit, ClassTimetableState>(
      listenWhen: _refused,
      listener: (context, _) => _forgetClass(context),
      child: _screen(),
    ),
  );

  Widget _screen() =>
      // Une case écrasée par un autre appareil : prévenir une fois.
      BlocConsumer<ClassTimetableCubit, ClassTimetableState>(
        listenWhen: (a, b) => (b.view?.superseded ?? 0) > 0 && a.view != b.view,
        listener: (context, state) => AppSnackBar.showInfo(
          context,
          AppLocalizations.of(
            context,
          )!.classTimetableSuperseded(state.view!.superseded),
        ),
        builder: (context, state) {
          final cubit = context.read<ClassTimetableCubit>();
          return LocationParamsSync(
            current: {
              classParam: state.classroomId,
              modeParam: state.mode?.name,
              dayParam: state.day?.wire,
              weekParam: state.week == null
                  ? null
                  : CalendarDays.format(state.week!),
            },
            // La classe reprise de la mémoire n'est pas un geste.
            quietKeys: {if (state.remembered) classParam},
            onLocation: (values) => _follow(cubit, values),
            child: AppPageBackground(
              width: PageContentWidth.wide,
              child: OnlineOnly(
                builder: (context, online) => PageActionShortcut(
                  action: PageAction.refresh,
                  onInvoke: () => unawaited(cubit.load(pull: true)),
                  child: _body(state, cubit, online: online),
                ),
              ),
            ),
          );
        },
      );

  void _follow(ClassTimetableCubit cubit, Map<String, String?> values) {
    unawaited(cubit.selectClass(values[classParam]));
    unawaited(cubit.setWeek(CalendarDays.tryParse(values[weekParam])));
    cubit
      ..setMode(
        ClassTimetableMode.values
            .where((m) => m.name == values[modeParam])
            .firstOrNull,
      )
      ..setDay(
        values[dayParam] == null ? null : WeekdayX.fromWire(values[dayParam]),
      );
  }

  /// Une classe inconnue se referme parfois avant le rendu suivant : l'écran
  /// n'a pas changé, il faut corriger l'adresse ici.
  static bool _refused(ClassTimetableState a, ClassTimetableState b) =>
      a.classroomId != null && a.selected == null && b.classroomId == null;

  void _forgetClass(BuildContext context) {
    final router = LocationQuery.ownedBy(context);
    if (router == null) return;
    Router.neglect(
      context,
      () => LocationQuery.write(router, {classParam: null}),
    );
  }

  Widget _body(
    ClassTimetableState state,
    ClassTimetableCubit cubit, {
    required bool online,
  }) {
    if (state.status == ClassTimetableStatus.ready &&
        state.options.isNotEmpty) {
      return TimetableBoard(
        state: state,
        cubit: cubit,
        online: online,
        clock: clock,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        const ClassTimetableHero(),
        switch (state.status) {
          ClassTimetableStatus.loading => const TimetableSkeleton(picker: true),
          ClassTimetableStatus.failure => ClassTimetableErrorState(
            failure: state.failure ?? const StorageFailure(),
            onRetry: () => unawaited(cubit.load(pull: true)),
          ),
          ClassTimetableStatus.ready => const NoClassState(),
        },
      ],
    );
  }
}
