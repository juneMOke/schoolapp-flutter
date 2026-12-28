import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_single_gesture.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_list_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_print.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/event_form_dialog.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_online_dialogs.dart';

import '../../../helpers/capture_bench.dart';
import 'calendar_2026_fixture.dart';
import 'calendar_year_host.dart';

void main() {
  late SchoolCalendarCubit cubit;
  late Calendar2026Repository repository;

  Future<BuildContext> show(WidgetTester tester) async {
    repository = Calendar2026Repository();
    cubit = await openYear(repository);
    addTearDown(cubit.close);
    await CaptureBench.pump(
      tester,
      YearHost(cubit: cubit),
      size: const Size(1440, 1600),
    );
    await tester.pumpAndSettle();
    return tester.element(find.byType(Scaffold).last);
  }

  testWidgets('document du ministère : « Réessayer » relance (m9)', (
    tester,
  ) async {
    final context = await show(tester);
    unawaited(openFrameworkDocument(context, cubit));
    await tester.pumpAndSettle();
    expect(repository.documentYears, hasLength(1));
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(repository.documentYears, hasLength(2));
    await tester.pump(AppSnackBar.offerDuration);
    await tester.pumpAndSettle();
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('double appui sur créer, dupliquer : une fenêtre (m8)', (
    tester,
  ) async {
    final context = await show(tester);
    final actions = SchoolCalendarListActions(context, cubit);
    unawaited(actions.create());
    unawaited(actions.create());
    await tester.pumpAndSettle();
    expect(find.byType(NewCalendarDialog), findsOneWidget);
    Navigator.of(tester.element(find.byType(NewCalendarDialog))).pop();
    await tester.pumpAndSettle();
    final calendar = cubit.state.calendar!;
    unawaited(actions.duplicate(calendar));
    unawaited(actions.duplicate(calendar));
    await tester.pumpAndSettle();
    expect(find.byType(DuplicateCalendarDialog), findsOneWidget);
  });

  testWidgets('double appui sur « Ajouter » : une fenêtre (m8)', (
    tester,
  ) async {
    final context = await show(tester);
    final actions = SchoolCalendarPageActions(context, cubit, kDirector);
    unawaited(actions.edit());
    unawaited(actions.edit());
    await tester.pumpAndSettle();
    expect(find.byType(EventFormDialog), findsOneWidget);
  });

  test('un geste en cours retient le suivant, puis se libère (m8)', () async {
    final owner = Object();
    final gate = Completer<void>();
    var runs = 0;
    Future<void> gesture() => CalendarSingleGesture.run(owner, () {
      runs++;
      return gate.future;
    });
    final first = gesture();
    await gesture();
    expect(runs, 1);
    gate.complete();
    await first;
    await gesture();
    expect(runs, 2);
  });

  testWidgets('double appui sur imprimer : le second attend (m8)', (
    tester,
  ) async {
    final context = await show(tester);
    final first = printSchoolCalendar(context, cubit);
    var second = false;
    unawaited(printSchoolCalendar(context, cubit).then((_) => second = true));
    await tester.pump();
    expect(second, isTrue);
    unawaited(first);
  });
}
