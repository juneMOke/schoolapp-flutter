import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_notice_scope.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_publish_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_actions_row.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_detail_view.dart';

import 'calendar_2026_fixture.dart';

const kDirector = CalendarRights(
  writableNatures: {
    CalendarNature.assessment,
    CalendarNature.exam,
    CalendarNature.holidayBreak,
    CalendarNature.schoolLife,
  },
  canPublish: true,
  canAnnounce: true,
);

/// Conseiller pédagogique : interrogations et examens, sans publication.
const kAdvisor = CalendarRights(
  writableNatures: {CalendarNature.assessment, CalendarNature.exam},
);

/// Secrétariat : la vie de l'école seulement.
const kSecretary = CalendarRights(writableNatures: {CalendarNature.schoolLife});

const kTeacher = CalendarRights();

Future<SchoolCalendarCubit> openYear(
  Calendar2026Repository repository, {
  DateTime? today,
}) async {
  final cubit = SchoolCalendarCubit(
    repository,
    schoolToday: () => today ?? kToday,
  );
  await cubit.load();
  await cubit.open('2026-2027');
  return cubit;
}

/// La page ouverte sur un calendrier, gestes branchés, sans le shell.
class YearHost extends StatelessWidget {
  final SchoolCalendarCubit cubit;
  final CalendarRights rights;
  final bool online;

  const YearHost({
    super.key,
    required this.cubit,
    this.rights = kDirector,
    this.online = true,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CalendarNoticeScope(
      child: BlocBuilder<SchoolCalendarCubit, SchoolCalendarState>(
        bloc: cubit,
        builder: (context, state) {
          final calendar = state.calendar!;
          final actions = SchoolCalendarPageActions(context, cubit, rights);
          final draft = state.phaseOf(calendar) == CalendarPhase.draft;
          return AppPageBackground(
            width: PageContentWidth.wide,
            child: CalendarDetailView(
              state: state,
              cubit: cubit,
              calendar: calendar,
              rights: rights,
              online: online,
              actions: CalendarActions(
                back: () {},
                openElement: (e) => unawaited(actions.openElement(e)),
                addOn: (day) => unawaited(actions.edit(day: day)),
                print: () {},
                duplicate: rights.canPublish && online && !draft ? () {} : null,
                publishEnabled: online,
                publish: rights.canPublish && draft
                    ? () => unawaited(actions.publish(online: online))
                    : null,
              ),
            ),
          );
        },
      ),
    ),
  );
}
