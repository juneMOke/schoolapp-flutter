import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/palmares_scope_bar.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

List<PeriodeScolaire> _periodes(UniteBulletin unite) => [
  for (final s in [1, 2])
    PeriodeScolaire(
      id: 'S$s',
      ordre: s,
      decoupage: Decoupage.semestre,
      statut: StatutPeriode.ouverte,
      libelle: 'Semestre $s',
      unite: unite,
      sousPeriodes: [
        for (final n in [2 * s - 1, 2 * s])
          SousPeriodeResume(id: 'P$n', ordre: n, statut: StatutPeriode.ouverte),
      ],
    ),
];

Future<void> _pump(WidgetTester tester, UniteBulletin unite) =>
    tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: PalmaresScopeBar(
            periodes: _periodes(unite),
            portee: PalmaresPortee.annee,
            cibleId: null,
            onChanged: (_, _) {},
          ),
        ),
      ),
    );

void main() {
  testWidgets('par étape : l\'année et les quatre étapes, aucun semestre', (
    tester,
  ) async {
    await _pump(tester, UniteBulletin.etape);

    expect(find.text('Semestre 1'), findsNothing);
    for (final n in [1, 2, 3, 4]) {
      expect(find.text('Étape $n'), findsOneWidget);
    }
  });

  testWidgets('par période : les semestres restent', (tester) async {
    await _pump(tester, UniteBulletin.periode);

    expect(find.text('Semestre 1'), findsOneWidget);
    expect(find.text('Semestre 2'), findsOneWidget);
  });

  test('le nom d\'une étape d\'une classe par étape', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('fr'));

    expect(
      PalmaresScopeBar.label(
        l10n,
        _periodes(UniteBulletin.etape),
        PalmaresPortee.sousPeriode,
        'P3',
      ),
      'Étape 3',
    );
  });
}
