import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';

import '../../../test_helpers/reference_formats.dart';
import '../fixtures/class_results_rich.dart';
import 'class_results_harness.dart';

void main() {
  late ClassResultsHarness h;

  setUp(() => h = ClassResultsHarness()..setUp());
  tearDown(() => h.tearDown());

  const opening = 'classe=$classroomId&cible=$t2';

  for (final format in kReferenceFormats) {
    testWidgets('la classe tient sans débordement — $format', (tester) async {
      await h.pump(
        tester,
        query: opening,
        size: format.size,
        textScale: format.textScale,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Classe 7e A · 2ème trimestre'), findsOneWidget);
    });

    testWidgets('la fiche tient sans débordement — $format', (tester) async {
      await h.pump(
        tester,
        query: '$opening&eleve=${studentIdOf(2)}',
        size: format.size,
        textScale: format.textScale,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('MBAYA NUMBI Emmanuel'), findsOneWidget);
    });

    testWidgets('Par cours tient sans débordement — $format', (tester) async {
      await h.pump(
        tester,
        query: '$opening&vue=cours',
        size: format.size,
        textScale: format.textScale,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Moyenne de la classe'), findsWidgets);
    });
  }

  testWidgets('sans classe dans l’adresse, la première classe s’ouvre', (
    tester,
  ) async {
    await h.pump(tester);
    verify(
      () => h.repository.classResults(
        academicYearId: 'ay-1',
        classroomId: classroomId,
        cibleKey: null,
      ),
    ).called(1);
    expect(h.address['classe'], classroomId);
    expect(h.address['cible'], t2);
  });

  testWidgets('le bandeau provisoire dit l’examen incomplet', (tester) async {
    await h.pump(tester, query: opening);
    expect(find.textContaining('5 cours saisis sur 8'), findsOneWidget);
    expect(find.text('Résultats provisoires'), findsOneWidget);
  });

  testWidgets('toucher un élève ouvre sa fiche et l’écrit dans l’adresse', (
    tester,
  ) async {
    await h.pump(tester, query: opening);
    await tester.tap(find.text('MBAYA NUMBI').first);
    await tester.pumpAndSettle();
    expect(h.address['eleve'], studentIdOf(2));
    expect(find.text('2 / 11'), findsOneWidget);
    // ‹ › et les flèches suivent l'ordre de la liste.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(h.address['eleve'], studentIdOf(3));
    await tester.tap(find.text('Classe 7e A').first);
    await tester.pumpAndSettle();
    expect(h.address.containsKey('eleve'), isFalse);
  });

  testWidgets('une barre de la répartition filtre le classement', (
    tester,
  ) async {
    await h.pump(tester, query: opening);
    await tester.tap(find.bySemanticsLabel(RegExp('40-49')).first);
    await tester.pumpAndSettle();
    expect(h.address['tranche'], '40-49');
    expect(find.text('Moyenne 40-49 %'), findsOneWidget);
    expect(find.text('4 élèves'), findsOneWidget);
  });

  testWidgets('le non classé ferme la liste', (tester) async {
    await h.pump(tester, query: opening);
    final last = tester.getTopLeft(find.text('TSHIMANGA ILUNGA'));
    final ninth = tester.getTopLeft(find.text('KALONJI NUMBI'));
    expect(last.dy, greaterThan(ninth.dy));
  });

  testWidgets('la fiche d’un non classé le dit, sans chiffres', (tester) async {
    await h.pump(tester, query: '$opening&eleve=${studentIdOf(11)}');
    expect(find.text('Élève non classé'), findsOneWidget);
    expect(find.text('Bulletin'), findsOneWidget);
  });

  testWidgets('« Retrouver un élève » ouvre la fiche dans sa classe', (
    tester,
  ) async {
    await h.pump(tester, query: opening);
    await tester.enterText(find.byType(TextField).first, 'kab');
    await tester.pumpAndSettle();
    expect(find.text('KABAMBA MUTOMBO Élodie'), findsOneWidget);
    await tester.tap(find.text('KABAMBA MUTOMBO Élodie'));
    await tester.pumpAndSettle();
    expect(h.address['classe'], otherClassroomId);
    expect(h.address['eleve'], studentIdOf(42));
  });

  testWidgets('une cible non offerte repart sur le défaut du serveur', (
    tester,
  ) async {
    when(
      () => h.repository.classResults(
        academicYearId: any(named: 'academicYearId'),
        classroomId: any(named: 'classroomId'),
        cibleKey: 'SEMESTER:PERIODE:1',
      ),
    ).thenAnswer(
      (_) async => const Left(
        ApiValidationFailure(
          code: ApiErrorCode.businessRule,
          detailCode: 'CIBLE_NOT_OFFERED',
          details: {'defaultCibleKey': t2},
        ),
      ),
    );
    await h.pump(tester, query: 'classe=$classroomId&cible=SEMESTER:PERIODE:1');
    expect(h.address['cible'], t2);
    expect(find.text('Classe 7e A · 2ème trimestre'), findsOneWidget);
  });

  testWidgets('un 403 ne propose jamais « Réessayer »', (tester) async {
    when(
      () => h.repository.classResults(
        academicYearId: any(named: 'academicYearId'),
        classroomId: any(named: 'classroomId'),
        cibleKey: any(named: 'cibleKey'),
      ),
    ).thenAnswer((_) async => const Left(UnauthorizedFailure()));
    await h.pump(tester, query: opening);
    expect(find.byType(EteeloButton), findsNothing);
  });

  testWidgets('aucune note : l’état vide propose la saisie', (tester) async {
    when(
      () => h.repository.classResults(
        academicYearId: any(named: 'academicYearId'),
        classroomId: any(named: 'classroomId'),
        cibleKey: any(named: 'cibleKey'),
      ),
    ).thenAnswer((_) async => Right(richClassResults(vide: true)));
    await h.pump(tester, query: opening);
    expect(find.text('Aucune note pour cette étape'), findsOneWidget);
    expect(find.text('Ouvrir la saisie des notes'), findsOneWidget);
  });

  testWidgets('une classe sans cours laisse choisir une autre classe', (
    tester,
  ) async {
    when(
      () => h.repository.classResults(
        academicYearId: any(named: 'academicYearId'),
        classroomId: classroomId,
        cibleKey: any(named: 'cibleKey'),
      ),
    ).thenAnswer(
      (_) async => const Left(
        ApiValidationFailure(
          code: ApiErrorCode.businessRule,
          detailCode: 'NO_COURSE',
        ),
      ),
    );
    await h.pump(tester, query: opening, size: const Size(360, 740));
    expect(tester.takeException(), isNull);
    expect(find.text('Classe'), findsOneWidget);
    expect(find.text('7e A'), findsOneWidget);
  });

  testWidgets('F5 avec un filtre : l’année tardive ne perd pas la classe', (
    tester,
  ) async {
    final years = StreamController<AcademicYearContextState>();
    addTearDown(years.close);
    whenListen(
      h.year,
      years.stream,
      initialState: const AcademicYearContextState(
        status: AcademicYearContextLoadStatus.loading,
      ),
    );
    await h.pump(
      tester,
      query: 'classe=$otherClassroomId&cible=$t2&filtre=echec',
    );
    years.add(
      const AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: AcademicYear(
            id: 'ay-1',
            name: '2026-2027',
            current: true,
          ),
          schoolLevelGroups: [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(h.address['classe'], otherClassroomId);
    expect(h.address['cible'], t2);
    expect(h.address['filtre'], 'echec');
  });
}
