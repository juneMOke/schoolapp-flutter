import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_row.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_statut_buttons.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/workspace/cote_workspace.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../bloc/fake_cotes_repository.dart';
import '../cote_demo.dart';

/// Les gestes de la grille par cours : absent, dispensé, « C'est juste ».
void main() {
  late FakeCotesRepository repository;
  late CoteSaisieBloc bloc;
  late CoteCourseSelection selection;

  Future<void> pump(
    WidgetTester tester, {
    String step = 'P3',
    List<CoteCell>? cells,
  }) async {
    tester.view.physicalSize = const Size(1280, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repository = FakeCotesRepository(
      classe: coteDemoClasse,
      cells: cells ?? coteDemoCells,
    );
    bloc = CoteSaisieBloc(repository);
    final save = CoteSaveCubit(repository);
    selection = CoteCourseSelection(coursId: 'math', unitId: step);
    bloc.add(const CoteSaisieOpened('c1'));
    await tester.runAsync(
      () => bloc.stream.firstWhere((s) => s is CoteSaisieReady),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: save),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: CoteWorkspace(classroomName: '7e A', selection: selection),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    addTearDown(() async {
      selection.dispose();
      await tester.runAsync(() async {
        await save.close();
        await bloc.close();
      });
    });
  }

  Finder row(int index) => find.byType(CoteCourseRowView).at(index);

  Finder inRow(int index, String text) =>
      find.descendant(of: row(index), matching: find.text(text));

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  // L'élève sans note, à sa place dans l'ordre alphabétique de la classe.
  int absentee() => (bloc.state as CoteSaisieReady).eleves.indexWhere(
    (e) => e.studentId == 'e$coteDemoAbsentee',
  );

  testWidgets('Abs écrit le statut, et la case dit « Absent »', (tester) async {
    await pump(tester);

    await tester.tap(inRow(absentee(), 'Abs'));
    await settle(tester);

    expect(repository.statuts, [
      (
        const CoteCellKey(
          studentId: 'e$coteDemoAbsentee',
          coursId: 'math',
          colonneId: 'P3',
          nature: CoteNature.sousPeriode,
        ),
        CoteStatut.absent,
      ),
    ]);
    expect(inRow(absentee(), 'Absent'), findsWidgets);
  });

  testWidgets('un zéro se vérifie, et « C\'est juste » le confirme', (
    tester,
  ) async {
    final zero = coteDemoCell(0, 'math', 'P3', 0);
    await pump(
      tester,
      cells: [
        for (final c in coteDemoCells)
          if (c.key != zero.key) c,
        zero,
      ],
    );
    expect(find.text('Zéro : absent plutôt ?'), findsOneWidget);

    await tester.tap(find.text('C\'est juste'));
    await settle(tester);

    expect(repository.confirmed, [zero.key]);
    expect(find.text('Zéro : absent plutôt ?'), findsNothing);
  });

  testWidgets('une étape clôturée ne laisse ni saisir ni marquer absent', (
    tester,
  ) async {
    await pump(tester, step: 'P1');

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Verrouillée'), findsWidgets);
    expect(find.byType(CoteStatutButtons), findsNothing);
    expect(inRow(0, 'Abs'), findsNothing);
  });
}
