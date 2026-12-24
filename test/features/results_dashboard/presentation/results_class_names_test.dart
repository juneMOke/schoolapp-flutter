import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_class_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_class_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 5ème Année Primaire » et « 5ème Année Primaire B » : coupés avant la fin,
/// les deux noms deviennent le même.
const _name = '5ème Année Primaire B';

Future<void> _pump(WidgetTester tester, double width, Widget child) =>
    tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    );

int? _maxLines(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(find.text(_name)).maxLines;

void main() {
  testWidgets('classement des classes : le nom passe à la ligne', (
    tester,
  ) async {
    await _pump(
      tester,
      520,
      ResultsClassRow(
        place: 1,
        classe: const ResultsRankedClass(
          classroomId: 'c',
          classe: _name,
          niveau: _name,
          tauxReussite: 80,
          moyenne: 60,
        ),
        seuil: 50,
        onTap: () {},
      ),
    );
    // Le niveau ne se répète pas quand la classe porte son nom.
    expect(find.text(_name), findsOneWidget);
    expect(_maxLines(tester), 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tuile de clôture : le nom passe à la ligne', (tester) async {
    await _pump(
      tester,
      170,
      ResultsClosureClassCard(
        item: const ResultsClassReadiness(
          classroomId: 'c',
          classe: _name,
          saisiePercent: 94,
          notesManquantes: 17,
        ),
        onTap: () {},
      ),
    );
    expect(_maxLines(tester), 2);
    expect(tester.takeException(), isNull);
  });
}
