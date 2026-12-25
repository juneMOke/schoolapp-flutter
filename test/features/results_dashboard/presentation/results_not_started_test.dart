import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_closure_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_filling_wire.dart';

import '../fixtures/results_fixtures.dart';
import 'results_dashboard_harness.dart';

/// Une étape pas commencée n'attend aucune note : le serveur la dit remplie à
/// 100 %, toutes classes prêtes. L'écran ne doit pas le répéter.
void main() {
  late ResultsDashboardHarness h;

  setUpAll(ResultsDashboardHarness.registerFallbacks);
  tearDown(() => h.tearDown());

  Map<String, dynamic> copy(Object? v) => Map<String, dynamic>.from(v! as Map);

  const refusal = "La 5ème période n'a pas encore commencé.";

  testWidgets('Clôture : le refus seul, ni « 100 % » ni « prêtes »', (
    tester,
  ) async {
    h = ResultsDashboardHarness()..setUp();
    final json = copy(resultsJson('closure'));
    final line = copy((json['lignes'] as List).first);
    line.addAll({
      'saisiePercent': 100.0,
      'classesPretes': 2,
      'classes': 2,
      'peutCloturer': false,
      'refusCloture': {'code': 'TARGET_NOT_STARTED', 'message': refusal},
      'classesDetail': [
        for (final c in line['classesDetail'] as List)
          {
            ...copy(c),
            'saisiePercent': 100.0,
            'prete': true,
            'etat': 'A_VENIR',
          },
      ],
    });
    when(() => h.repository.closureBoard(any())).thenAnswer(
      (_) async => Right(
        ResultsClosureWire.board({
          ...json,
          'lignes': [line],
        }),
      ),
    );
    await h.pump(tester, size: const Size(1440, 4000), query: 'vue=cloture');
    expect(tester.takeException(), isNull);
    expect(find.text(refusal), findsOneWidget);
    expect(find.textContaining('2 / 2'), findsNothing);
    expect(find.text('6e B'), findsNothing);
  });

  testWidgets('bandeau et Remplissage : « À venir », jamais « 0 / 0 »', (
    tester,
  ) async {
    final page = copy(resultsJson('dashboard_school_v2'));
    final school = copy(page['ecole']);
    final fill = copy(school['remplissage'])
      ..addAll({
        'classes': 0,
        'pretes': 0,
        'pourcentage': null,
        'notesManquantes': 0,
      });
    school
      ..['remplissage'] = fill
      ..['frises'] = [
        for (final f in school['frises'] as List)
          {
            ...copy(f),
            'groupes': [
              for (final g in copy(f)['groupes'] as List)
                {
                  ...copy(g),
                  'cases': [
                    for (final c in copy(g)['cases'] as List)
                      {
                        ...copy(c),
                        if (copy(c)['cibleKey'] == fill['cibleKey'])
                          'statut': 'A_VENIR',
                      },
                  ],
                },
            ],
          },
      ];
    h = ResultsDashboardHarness()
      ..setUp(
        dashboard: () =>
            ResultsDashboardWire.dashboard({...page, 'ecole': school}),
      );
    final filling = copy(resultsJson('filling'));
    filling['synthese'] = {
      ...copy(filling['synthese']),
      'classes': 0,
      'pretes': 0,
      'presque': 0,
      'enRetard': 0,
    };
    filling['niveaux'] = [
      for (final n in filling['niveaux'] as List)
        {
          ...copy(n),
          'classes': 0,
          'pretes': 0,
          'lignes': [
            for (final c in copy(n)['lignes'] as List)
              {...copy(c), 'etat': 'A_VENIR'},
          ],
        },
    ];
    when(
      () => h.repository.filling(any(), any()),
    ).thenAnswer((_) async => Right(ResultsFillingWire.filling(filling)));
    await h.pump(tester, size: const Size(1440, 4000));
    expect(tester.takeException(), isNull);
    // Deux tuiles du bandeau, puis l'onglet.
    expect(find.text('À venir'), findsAtLeastNWidgets(3));
    expect(find.text("Cette période n'a pas encore commencé."), findsOneWidget);
    expect(find.textContaining('/ 0'), findsNothing);
    expect(find.textContaining('toutes prêtes'), findsNothing);
  });
}
