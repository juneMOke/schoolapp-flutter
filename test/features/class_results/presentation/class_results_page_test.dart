import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sections/class_landmarks.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/class_results/data/wire/class_results_wire.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_student_avatar.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_row.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_dialog.dart';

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
      expect(find.byType(ClassSheetDialog), findsOneWidget);
      expect(find.text('Points forts'), findsOneWidget);
    });

    testWidgets('Par cours tient sans débordement — $format', (tester) async {
      await h.pump(
        tester,
        query: '$opening&vue=cours',
        size: format.size,
        textScale: format.textScale,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Carte de chaleur élèves × cours'), findsOneWidget);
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
    expect(
      find.textContaining('n’est saisi que pour 5 cours sur 8'),
      findsOneWidget,
    );
    expect(find.textContaining('résultats provisoires'), findsWidgets);
  });

  testWidgets('la fiche s’ouvre en fenêtre, suit les flèches et l’adresse', (
    tester,
  ) async {
    await h.pump(tester, query: opening);
    await tester.tap(find.text('MBAYA NUMBI Emmanuel').last);
    await tester.pumpAndSettle();
    expect(find.byType(ClassSheetDialog), findsOneWidget);
    expect(h.address['eleve'], studentIdOf(2));
    expect(find.text('2 / 11'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(h.address['eleve'], studentIdOf(3));
    expect(find.text('3 / 11'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(ClassSheetDialog), findsNothing);
    expect(h.address.containsKey('eleve'), isFalse);
  });

  testWidgets('retirer l’élève de l’adresse ferme la fiche', (tester) async {
    await h.pump(tester, query: '$opening&eleve=${studentIdOf(2)}');
    expect(find.byType(ClassSheetDialog), findsOneWidget);
    h.router!.go('$classResultsPath?$opening');
    await tester.pumpAndSettle();
    expect(find.byType(ClassSheetDialog), findsNothing);
    expect(find.text('Classe 7e A · 2ème trimestre'), findsOneWidget);
  });

  testWidgets('un filtre rapide réduit la liste et s’écrit dans l’adresse', (
    tester,
  ) async {
    await h.pump(tester, query: opening);
    await tester.tap(find.text('À accompagner'));
    await tester.pumpAndSettle();
    expect(h.address['filtre'], 'echec');
    expect(find.byType(ClassRankingRow), findsNWidgets(4));
    await tester.enterText(find.byType(TextField).last, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun élève ne correspond.'), findsOneWidget);
  });

  testWidgets('les repères désignent trois élèves et ouvrent leur fiche', (
    tester,
  ) async {
    await h.pump(tester, query: opening);
    expect(find.text('+5 pts'), findsOneWidget);
    expect(find.text('-1 pts'), findsOneWidget);
    expect(find.text('à 1 pt de la réussite'), findsOneWidget);
    await tester.tap(find.text('Plus proche du seuil'));
    await tester.pumpAndSettle();
    expect(h.address['eleve'], studentIdOf(7));
  });

  testWidgets('sur tablette, un repère laisse la photo à son titre', (
    tester,
  ) async {
    final photos = find.descendant(
      of: find.byType(ClassLandmarks),
      matching: find.byType(ClassStudentAvatar),
    );
    await h.pump(tester, query: opening);
    expect(photos, findsNWidgets(3));
    tester.view.physicalSize = const Size(800, 1280);
    await tester.pumpAndSettle();
    expect(photos, findsNothing);
    await tester.tap(find.text('Plus proche du seuil'));
    await tester.pumpAndSettle();
    expect(h.address['eleve'], studentIdOf(7));
  });

  testWidgets('les pastilles portent la moyenne et changent de classe', (
    tester,
  ) async {
    await h.pump(tester, query: opening);
    expect(find.text('61 %'), findsWidgets);
    await tester.tap(find.text('7e B').first);
    await tester.pumpAndSettle();
    expect(h.address['classe'], otherClassroomId);
  });

  testWidgets('changer de temps fait glisser la ligne vers son rang', (
    tester,
  ) async {
    await h.pump(tester, query: opening);
    when(
      () => h.repository.classResults(
        academicYearId: any(named: 'academicYearId'),
        classroomId: any(named: 'classroomId'),
        cibleKey: 'TRIMESTER:SOUS_PERIODE:3',
      ),
    ).thenAnswer((_) async {
      final json = richClassResultsJson(cible: 'TRIMESTER:SOUS_PERIODE:3');
      final rows = json['eleves'] as List;
      json['eleves'] = [rows[1], rows[0], ...rows.skip(2)];
      return Right(ClassResultsWire.classResults(json));
    });
    final row = find.byKey(ValueKey(studentIdOf(1)));
    double dy() => tester
        .getTopLeft(
          find.descendant(of: row, matching: find.byType(ClassRankingRow)),
        )
        .dy;
    final before = dy();
    await tester.tap(find.text('P3').first);
    await tester.pump();
    await tester.pump();
    expect(dy(), closeTo(before, 2), reason: 'part de son ancienne place');
    await tester.pumpAndSettle();
    expect(dy(), greaterThan(before + 40));
  });

  testWidgets('Par cours : du plus faible, puis l’ordre du bulletin', (
    tester,
  ) async {
    await h.pump(tester, query: '$opening&vue=cours');
    double dy(String course) => tester.getTopLeft(find.text(course).first).dy;
    expect(dy('Mathématiques'), lessThan(dy('Éducation physique')));
    expect(find.text('-2 pts vs niveau'), findsOneWidget);
    expect(find.text('Enseignant non affecté'), findsOneWidget);
    await tester.tap(find.text('Français').first);
    await tester.pumpAndSettle();
    expect(find.byType(ClassStudentAvatar), findsNWidgets(10));
  });

  testWidgets('le non classé ferme la liste', (tester) async {
    await h.pump(tester, query: opening);
    final last = tester.getTopLeft(find.text('TSHIMANGA ILUNGA Bénédicte'));
    final ninth = tester.getTopLeft(find.text('KALONJI NUMBI Moïse').last);
    expect(last.dy, greaterThan(ninth.dy));
  });

  testWidgets('la fiche d’un non classé le dit, sans chiffres', (tester) async {
    await h.pump(tester, query: '$opening&eleve=${studentIdOf(11)}');
    expect(
      find.text('Aucune note pour cet élève : il n’est pas classé.'),
      findsOneWidget,
    );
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
    expect(find.text('Réessayer'), findsNothing);
    expect(find.textContaining('résultats de cette classe'), findsOneWidget);
    expect(find.text("Contacter l'administrateur"), findsOneWidget);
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
    expect(find.text('Aucun résultat pour cette classe'), findsOneWidget);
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
    expect(find.text('7e B'), findsOneWidget);
    expect(find.text('Aucun cours au barème'), findsOneWidget);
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
