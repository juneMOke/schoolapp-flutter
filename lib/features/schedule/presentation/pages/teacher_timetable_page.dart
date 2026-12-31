import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/offline/online_only.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_navigation.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/bootstrap_context_error.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/bloc/schedule_error_type.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/bloc/teacher_week_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/widgets/teacher_timetable_board.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/widgets/teacher_timetable_hero.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_timetable_skeleton.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_view_mode.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/states/schedule_results_error_state.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Cours ▸ Emploi du temps : la semaine datée du professeur connecté, en
/// lecture seule ; la direction (`teacher.read`) peut en regarder un autre.
/// L'adresse retient la vue, le jour, la semaine et le professeur.
class TeacherTimetablePage extends StatefulWidget {
  /// L'instant présent ; l'horloge par défaut.
  final DateTime Function() clock;

  const TeacherTimetablePage({super.key, this.clock = DateTime.now});

  static const modeParam = 'vue';
  static const dayParam = 'jour';
  static const weekParam = 'semaine';
  static const teacherParam = 'prof';

  @override
  State<TeacherTimetablePage> createState() => _TeacherTimetablePageState();
}

class _TeacherTimetablePageState extends State<TeacherTimetablePage> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<AcademicYearContextBloc>();
      if (bloc.state.status == AcademicYearContextLoadStatus.initial) {
        bloc.add(const AcademicYearContextRequested());
      }
      _start(bloc.state);
    });
  }

  static String? _yearOf(AcademicYearContextState state) {
    final id = state.context?.academicYear.id ?? '';
    return state.status == AcademicYearContextLoadStatus.success &&
            id.isNotEmpty
        ? id
        : null;
  }

  void _start(AcademicYearContextState year) {
    final id = _yearOf(year);
    if (_started || id == null) return;
    _started = true;
    unawaited(
      context.read<TeacherWeekCubit>().start(
        id,
        direction: PermissionGate.allows(context, const [Perm.teacherRead]),
      ),
    );
  }

  void _follow(TeacherWeekCubit cubit, Map<String, String?> values) {
    final day = values[TeacherTimetablePage.dayParam];
    unawaited(cubit.selectTeacher(values[TeacherTimetablePage.teacherParam]));
    unawaited(
      cubit.setWeek(
        CalendarDays.tryParse(values[TeacherTimetablePage.weekParam]),
      ),
    );
    cubit
      ..setMode(
        ScheduleViewMode.values
            .where((m) => m.name == values[TeacherTimetablePage.modeParam])
            .firstOrNull,
      )
      ..setDay(day == null ? null : WeekdayX.fromWire(day));
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AcademicYearContextBloc, AcademicYearContextState>(
        listenWhen: (a, b) => a.status != b.status || a.context != b.context,
        listener: (context, state) => _start(state),
        buildWhen: (a, b) => a.status != b.status || a.context != b.context,
        builder: (context, year) {
          final failed =
              year.status == AcademicYearContextLoadStatus.failure ||
              (year.status == AcademicYearContextLoadStatus.success &&
                  _yearOf(year) == null);
          if (failed) {
            return AppPageBackground(
              width: PageContentWidth.wide,
              child: BootstrapContextError(onLogout: _logout),
            );
          }
          return BlocBuilder<TeacherWeekCubit, TeacherWeekState>(
            builder: _screen,
          );
        },
      );

  void _logout() => context.read<AuthBloc>().add(const AuthLogoutRequested());

  Future<void> _contactAdmin() =>
      launchUrl(Uri(scheme: 'mailto', path: AppConstants.supportEmail));

  Widget _screen(BuildContext context, TeacherWeekState state) {
    final cubit = context.read<TeacherWeekCubit>();
    return LocationParamsSync(
      current: {
        TeacherTimetablePage.modeParam: state.mode?.name,
        TeacherTimetablePage.dayParam: state.day?.wire,
        TeacherTimetablePage.weekParam: state.week == null
            ? null
            : CalendarDays.format(state.week!),
        TeacherTimetablePage.teacherParam: state.teacherId,
      },
      // Le professeur repris de la mémoire n'est pas un geste.
      quietKeys: {if (state.remembered) TeacherTimetablePage.teacherParam},
      onLocation: (values) => _follow(cubit, values),
      child: AppPageBackground(
        width: PageContentWidth.wide,
        child: PageActionShortcut(
          action: PageAction.refresh,
          onInvoke: () => unawaited(cubit.reload()),
          child: OnlineOnly(
            builder: (context, online) =>
                _body(context, state, cubit, online: online),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    TeacherWeekState state,
    TeacherWeekCubit cubit, {
    required bool online,
  }) {
    // Au téléphone, la journée se lit sans défiler de côté.
    final mode =
        state.mode ??
        (AgendaHero.isNarrow(context)
            ? ScheduleViewMode.day
            : ScheduleViewMode.week);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        TeacherTimetableHero(state: state, cubit: cubit, mode: mode),
        if (!online && state.status == TeacherWeekStatus.ready)
          EteeloNotice.warning(AppLocalizations.of(context)!.crsTtOffline),
        switch (state.status) {
          TeacherWeekStatus.loading => const ScheduleTimetableSkeleton(),
          TeacherWeekStatus.failure => ScheduleResultsErrorState(
            type: ScheduleErrorType.of(state.failure ?? const StorageFailure()),
            onRetry: () => unawaited(cubit.reload()),
            onReconnect: _logout,
            onContactAdmin: () => unawaited(_contactAdmin()),
          ),
          TeacherWeekStatus.ready => TeacherTimetableBoard(
            state: state,
            cubit: cubit,
            mode: mode,
            clock: widget.clock,
            onOpenSeance: CoursNavigation.journalOpener(context),
          ),
        },
      ],
    );
  }
}
