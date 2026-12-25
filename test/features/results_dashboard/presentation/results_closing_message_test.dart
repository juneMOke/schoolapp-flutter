import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_line_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

ResultsClassReadiness _class(String id, {bool ready = false, int none = 0}) =>
    ResultsClassReadiness(
      classroomId: id,
      classe: id,
      prete: ready,
      elevesSansNote: none,
      etat: ready ? ResultsFillState.ready : ResultsFillState.late,
    );

/// La phrase au pied du bloc Clôture, quand l'examen de [missing] manque.
Future<void> _pump(
  WidgetTester tester, {
  required List<ResultsClassReadiness> classes,
  required List<String> missing,
}) => tester.pumpWidget(
  MaterialApp(
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: ResultsClosureLineView(
          line: ResultsClosureLine(
            cibleKey: 'TRIMESTER:PERIODE:1',
            code: 'T1',
            rythme: ResultsRythme.values.first,
            uniteCloture: 'TRIMESTRE',
            classes: classes.length,
            elevesSansNote: classes.fold(0, (n, c) => n + c.elevesSansNote),
            classesDetail: classes,
            peutCloturer: true,
            examensManquants: [
              for (final id in missing)
                ResultsMissingExams(classroomId: id, classe: id),
            ],
          ),
          cases: const [],
          closing: const SchoolClosingState(),
          onClass: (_) {},
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('la clôture laisse de côté les classes sans examen', (
    tester,
  ) async {
    await _pump(
      tester,
      classes: [_class('a'), _class('b'), _class('c')],
      missing: ['a', 'b'],
    );
    expect(
      find.text(
        'Vous pouvez clôturer maintenant, sauf les 2 classes ci-dessus. '
        'Ailleurs, les notes manquantes compteront 0 pour T1.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('les non classés d’une classe refusée ne sont pas annoncés', (
    tester,
  ) async {
    await _pump(
      tester,
      classes: [_class('a', none: 3), _class('b', ready: true)],
      missing: ['a'],
    );
    expect(
      find.text('Vous pouvez clôturer maintenant, sauf la classe ci-dessus.'),
      findsOneWidget,
    );
    await _pump(
      tester,
      classes: [_class('a', none: 3), _class('b', none: 2)],
      missing: ['a'],
    );
    expect(
      find.textContaining('Ailleurs, 2 élèves sans aucune note'),
      findsOneWidget,
    );
  });

  testWidgets('toutes refusées : la phrase dit quoi faire', (tester) async {
    await _pump(tester, classes: [_class('a')], missing: ['a']);
    expect(
      find.textContaining('Aucune classe ne peut être clôturée pour T1'),
      findsOneWidget,
    );
    expect(find.textContaining('Vous pouvez clôturer'), findsNothing);
  });
}
