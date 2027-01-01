import 'package:school_app_flutter/features/academics/presentation/helpers/cours_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_holding.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_calendar.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/states/journal_states.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_teachers_cubit.dart';
import 'package:school_app_flutter/features/class_journal/presentation/pages/journal_direction_page.dart';
import 'package:school_app_flutter/features/class_journal/presentation/pages/journal_page.dart';
import 'package:school_app_flutter/features/course_programme/presentation/widgets/common/programme_write_gate.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_review_cubit.dart';

/// Le journal de classe selon qui regarde :
/// - qui vise les journaux (`academics.journal.review`) est mené au Journal des
///   enseignants, à la semaine demandée ;
/// - sans ce droit, la direction (`teacher.read`) : le journal d'un professeur, lu en ligne,
///   en lecture seule. Elle détient aussi `academics.programme.write`
///   (gabarit `FULL_SCHOOL_ACCESS`) : c'est `teacher.read`, absent du gabarit
///   `TEACHER`, qui la distingue ;
/// - le professeur (`academics.programme.write`) : son journal, sur la
///   tablette, ses séances s'ouvrent en saisie ;
/// - sinon : son journal en lecture seule.
class JournalCoordinatorPage extends StatelessWidget {
  const JournalCoordinatorPage({super.key});

  @override
  Widget build(BuildContext context) => PermissionHoldingBuilder(
    requires: const [Perm.academicsJournalReview],
    builder: (context, review) => review == PermissionHolding.granted
        ? const _ToTeacherJournals()
        : _reader(),
  );

  Widget _reader() => PermissionHoldingBuilder(
    requires: const [Perm.teacherRead],
    builder: (context, read) {
      if (read == PermissionHolding.granted) {
        return BlocProvider<JournalTeachersCubit>(
          create: (_) => GetIt.instance<JournalTeachersCubit>()
            ..lastDate = switch (CoursNavigation.requestedDay(context)) {
              final day? => JournalCalendar.civilDay(day),
              null => null,
            }
            ..load(),
          child: const JournalDirectionPage(),
        );
      }
      return PermissionHoldingBuilder(
        requires: ProgrammeWriteGate.requires,
        builder: (context, write) =>
            _OwnJournal(editable: write == PermissionHolding.granted),
      );
    },
  );
}

/// Un passage : l'écran d'arrivée remplace celui-ci.
class _ToTeacherJournals extends StatefulWidget {
  const _ToTeacherJournals();

  @override
  State<_ToTeacherJournals> createState() => _ToTeacherJournalsState();
}

class _ToTeacherJournalsState extends State<_ToTeacherJournals> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      CoursNavigation.openTeacherJournals(
        context,
        day: CoursNavigation.requestedDay(context),
      );
    });
  }

  @override
  Widget build(BuildContext context) =>
      const AppPageBackground(child: JournalSkeleton());
}

class _OwnJournal extends StatelessWidget {
  final bool editable;

  const _OwnJournal({required this.editable});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<JournalWeekCubit>(
        create: (_) => GetIt.instance<JournalWeekCubit>(),
      ),
      BlocProvider<JournalReviewCubit>(
        create: (_) => GetIt.instance<JournalReviewCubit>(),
      ),
    ],
    child: JournalPage(editable: editable),
  );
}
