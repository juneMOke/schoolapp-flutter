import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_v1_wire.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_wire.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'palmares_demo.dart';
import 'palmares_home_harness.dart';

/// Un dépôt dont chaque réponse attend qu'on la donne.
class _Held implements PalmaresRepository {
  final proclamations = <Completer<Either<Failure, PalmaresProclamation>>>[];
  final grids = <Completer<Either<Failure, Palmares>>>[];

  @override
  Future<Either<Failure, PalmaresProclamation>> proclamation(
    String y,
    ResultsQuestion q,
  ) {
    proclamations.add(Completer());
    return proclamations.last.future;
  }

  @override
  Future<Either<Failure, Palmares>> grid(PalmaresQuery query) {
    grids.add(Completer());
    return grids.last.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Les défauts trouvés par la revue adversariale de la page Palmarès v2.
void main() {
  group('la page', () {
    late PalmaresHomeHarness h;
    setUp(() => h = PalmaresHomeHarness()..setUp());
    tearDown(() => h.tearDown());

    testWidgets('les cours d’examen saisis viennent de la classe', (
      tester,
    ) async {
      await h.pump(tester);
      expect(find.textContaining('5 cours sur 8'), findsWidgets);
      expect(find.textContaining('0 cours sur 0'), findsNothing);
    });

    testWidgets('les ex æquo du dernier rang gardent leur prix', (
      tester,
    ) async {
      h.repository.leadersAnswer = demoLeaders();
      final top = h.repository.leadersAnswer['principale'] as List;
      final last = Map<String, dynamic>.of(top.last as Map<String, dynamic>);
      while (top.length < 11) {
        final n = top.length;
        top.add({...last, 'studentId': uid(900 + n), 'nom': 'EXAEQUO$n'});
      }
      await h.pump(tester, query: 'onglet=prix');
      expect(find.textContaining('EXAEQUO10'), findsOneWidget);
    });

    testWidgets('F5 relit la feuille de cotes ouverte', (tester) async {
      await h.pump(tester, query: 'onglet=cotes');
      await tester.sendKeyEvent(LogicalKeyboardKey.f5);
      await tester.pumpAndSettle();
      expect(h.repository.calls.where((c) => c == 'grid'), hasLength(2));
    });
  });

  test('la grille d’une autre classe ne reste pas pendant l’attente', () async {
    final held = _Held();
    final cubit = PalmaresGridCubit(held);
    const a = PalmaresQuery(classroomId: 'A', cibleKey: 'T2');
    unawaited(cubit.ensure(a));
    held.grids.last.complete(Right(PalmaresWire.parse(demoGrid())));
    await pumpEventQueue();
    expect(cubit.state.value, isNotNull);
    unawaited(
      cubit.ensure(const PalmaresQuery(classroomId: 'B', cibleKey: 'T2')),
    );
    expect(cubit.state.value, isNull);
    await cubit.close();
  });

  test('Précédent pendant un chargement repose sa question', () async {
    final held = _Held();
    final cubit = PalmaresProclamationCubit(held);
    ResultsQuestion q(String key) => ResultsQuestion(
      cibleKey: key,
      scope: ResultsScope.classroom,
      scopeId: roomA,
    );
    unawaited(cubit.load('y1', q(cible)));
    held.proclamations.last.complete(
      Right(PalmaresV1Wire.proclamation(demoProclamation())),
    );
    await pumpEventQueue();
    final first = cubit.state.answered;
    unawaited(cubit.load('y1', q('TRIMESTER:PERIODE:1')));
    unawaited(cubit.ensure('y1', first));
    expect(held.proclamations, hasLength(3));
    expect(cubit.state.question, first);
    await cubit.close();
  });

  test(
    '49,6 ne se lit pas 50, et sans cible on demande la dernière scellée',
    () {
      expect(PalmaresFormat.unit(49.6), '49');
      expect(PalmaresFormat.unit(50), '50');
      expect(PalmaresFormat.unit(62.5), '63');
      expect(
        ResultsQuestion.opening.toQuery('y1')['defaut'],
        'DERNIERE_SCELLEE',
      );
      expect(
        const ResultsQuestion(
          cibleKey: 'X',
        ).toQuery('y1').containsKey('defaut'),
        isFalse,
      );
    },
  );

  testWidgets('cérémonie : Entrée actionne le bouton qui a le focus', (
    tester,
  ) async {
    PalmaresLine line(String n, int p, double v) => PalmaresLine(
      eleve: ClassResultsIdentity(studentId: n, nom: n),
      place: p,
      pourcentage: v,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PalmaresCeremony(
          period: 'T1',
          block: PalmaresClassBlock(
            classroomId: 'A',
            classe: '7e A',
            elevesClasses: 1,
            eleves: [line('X', 1, 49.6)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.enter);
    expect(find.text('2 / 4'), findsOneWidget);
    await press(LogicalKeyboardKey.space);
    expect(find.text('3 / 4'), findsOneWidget);
    expect(find.textContaining('50 %'), findsNothing);
    Focus.of(
      tester.element(find.byIcon(Icons.chevron_left_rounded)),
    ).requestFocus();
    await tester.pumpAndSettle();
    await press(LogicalKeyboardKey.enter);
    expect(find.text('2 / 4'), findsOneWidget);
  });
}
