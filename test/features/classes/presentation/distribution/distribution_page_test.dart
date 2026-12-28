import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_column.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/level_card.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_card.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_drag.dart';

import '../../../../test_helpers/reference_formats.dart';
import 'distribution_fixtures.dart';
import 'distribution_harness.dart';

const _desk = Size(1280, 1600);

/// Touche ce qui se voit ; sinon amène-le au milieu de la page, hors de la
/// barre collée — dont une copie invisible garde la place.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await Scrollable.ensureVisible(tester.element(finder.last), alignment: 0.5);
    await settle(tester);
  }
  await tester.tap(finder.hitTestable().first);
  await settle(tester);
}

void main() {
  group('accueil', () {
    testWidgets('RE1 : ouvre sur « À traiter », les tuiles filtrent', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk);
      expect(find.byType(LevelCard), findsNWidgets(3));
      expect(find.text('1ère primaire'), findsNothing);
      await _tap(tester, find.text('RÉPARTIS'));
      expect(find.byType(LevelCard), findsOneWidget);
      expect(find.text('1ère primaire'), findsOneWidget);
      expect(bench.address.queryParameters['filter'], 'repartis');
      await _tap(tester, find.text('Tous'));
      expect(find.byType(LevelCard), findsNWidgets(5));
    });

    testWidgets('RE25 : rien à traiter, puis aucun niveau', (tester) async {
      final bench = DistributionBench(board: boardOf([balanced]));
      await bench.pump(tester, size: _desk);
      expect(find.text('Rien à traiter'), findsOneWidget);
      expect(find.text('TOUT LE MONDE A SA CLASSE'), findsNothing);
      expect(find.text('tout le monde a sa classe'), findsOneWidget);
      bench.board.change(boardOf([]));
      await settle(tester);
      expect(find.text('Aucun niveau à répartir'), findsOneWidget);
    });

    testWidgets('l’enseignant ne voit que ses classes, sans geste', (
      tester,
    ) async {
      final bench = DistributionBench(
        permissions: const [Perm.classroomRead, Perm.academicsGradeWrite],
      );
      bench.board.own = {'p1a'};
      await bench.pump(tester, size: _desk);
      expect(find.byType(LevelCard), findsOneWidget);
      expect(find.text('À traiter'), findsNothing);
      await _tap(tester, find.text('1ère primaire'));
      expect(find.byType(ClassColumn), findsOneWidget);
      expect(find.text('1ère primaire B'), findsNothing);
      expect(find.text('Rééquilibrer'), findsNothing);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
      expect(find.byIcon(Icons.person_remove_outlined), findsNothing);
      expect(find.byType(StudentDraggable), findsNothing);
    });
  });

  group('états', () {
    for (final (failure, text, retry) in [
      (
        const NetworkFailure('x'),
        'Les inscriptions n\'ont pas encore été téléchargées',
        true,
      ),
      (const AuthFailure('x'), 'Votre session a expiré', false),
      (const UnauthorizedFailure('x'), 'Votre profil ne permet pas', false),
      (const ServerFailure('x'), 'Les niveaux n\'ont pas pu être lus', true),
      (const StorageFailure('x'), 'Les niveaux n\'ont pas pu être lus', true),
    ]) {
      testWidgets('RE25 : ${failure.runtimeType}', (tester) async {
        final bench = DistributionBench();
        bench.board.failure = failure;
        await bench.pump(tester, size: _desk);
        expect(find.textContaining(text), findsOneWidget);
        expect(find.text('Réessayer'), retry ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('l’année refusée ne propose pas de réessayer', (tester) async {
      final bench = DistributionBench(
        yearState: const AcademicYearContextState(
          status: AcademicYearContextLoadStatus.failure,
          insufficientPermissions: true,
        ),
      );
      await bench.pump(tester, size: _desk);
      expect(find.textContaining('Votre profil ne permet pas'), findsOneWidget);
      expect(find.text('Réessayer'), findsNothing);
    });
  });

  group('répartir', () {
    testWidgets('RE2, RE3 : l’aperçu, l’abandon, puis l’application', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=m3');
      expect(bench.movements.recorded, isEmpty);
      await _tap(tester, find.text("Voir l'aperçu de la répartition"));
      expect(
        find.textContaining("rien n'est encore enregistré"),
        findsOneWidget,
      );
      expect(find.text('12 filles'), findsOneWidget);
      expect(find.text('10 garçons'), findsOneWidget);
      await _tap(tester, find.text('Annuler'));
      expect(find.text("Voir l'aperçu de la répartition"), findsOneWidget);
      expect(bench.movements.recorded, isEmpty);

      await _tap(tester, find.text("Voir l'aperçu de la répartition"));
      await _tap(tester, find.text('Appliquer la répartition'));
      final sent = bench.movements.recorded.single;
      expect(sent.lines, hasLength(44));
      expect(sent.author, (name: 'TÉMOIN Agent', role: 'SECRETARY'));
      expect(
        find.text('Répartition appliquée : 44 élèves placés dans 2 classes'),
        findsOneWidget,
      );
      expect(find.byType(ClassColumn), findsNWidgets(2));
      for (final line in sent.lines) {
        final shown = bench.board.board
            .level('m3')!
            .classes
            .firstWhere((c) => c.students.any((s) => s.id == line.studentId));
        expect(shown.id, line.to);
      }
    });

    testWidgets('un aperçu ouvert suit la lecture et le dit', (tester) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=m3');
      await _tap(tester, find.text("Voir l'aperçu de la répartition"));
      bench.board.change(
        boardOf([
          level(
            'm3',
            '3ème maternelle',
            cycle: 'Maternelle',
            classes: toDistribute.classes,
            unplaced: toDistribute.unplaced.skip(3).toList(),
          ),
        ]),
      );
      await settle(tester);
      expect(find.textContaining('le calcul a été refait'), findsOneWidget);
      await _tap(tester, find.text('Appliquer la répartition'));
      expect(bench.movements.recorded.single.lines, hasLength(41));
    });

    testWidgets('deux appuis n’enregistrent qu’une répartition', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=m3');
      await _tap(tester, find.text("Voir l'aperçu de la répartition"));
      final gate = bench.movements.gate = Completer<void>();
      final apply = find.text('Appliquer la répartition');
      await tester.tap(apply);
      await tester.tap(apply);
      await tester.pump();
      gate.complete();
      await settle(tester);
      expect(bench.movements.recorded, hasLength(1));
    });

    for (final (refusal, text) in [
      (MovementRefusal.tooMany, '500'),
      (MovementRefusal.notReversible, 'annul'),
      (MovementRefusal.tooLate, '24'),
      (MovementRefusal.movedSince, 'depuis'),
      (MovementRefusal.nothingToMove, 'déjà une classe'),
    ]) {
      testWidgets('RE28 : le refus ${refusal.name} s’explique', (tester) async {
        final bench = DistributionBench();
        bench.movements.failure = MovementRefusedFailure(refusal);
        await bench.pump(tester, size: _desk, location: '/org?level=p3');
        await _tap(tester, find.text('Placer automatiquement'));
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.textContaining(text),
          ),
          findsOneWidget,
        );
        expect(find.text('3 élèves à placer'), findsOneWidget);
      });
    }

    testWidgets('sans le droit, le bouton reste et dit pourquoi', (
      tester,
    ) async {
      final bench = DistributionBench(
        permissions: const [Perm.classroomRead, Perm.enrollmentRead],
      );
      await bench.pump(tester, size: _desk, location: '/org?level=m3');
      await _tap(tester, find.text("Voir l'aperçu de la répartition"));
      expect(
        find.textContaining('ne permet pas de répartir les élèves'),
        findsOneWidget,
      );
      expect(find.text('Appliquer la répartition'), findsNothing);
    });
  });

  group('ajuster', () {
    testWidgets('RE6, RE7 : transférer au bouton, puis annuler', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      final student = balanced.classes.first.students.first;
      final name = tester
          .widget<StudentCard>(find.byType(StudentCard).first)
          .student;
      expect(name.id, student.id);
      await _tap(tester, find.byIcon(Icons.swap_horiz_rounded));
      expect(find.text('Recommandée'), findsOneWidget);
      expect(find.text('13 F · 13 G'), findsWidgets);
      expect(find.text('→ 14 F · 13 G'), findsOneWidget);
      await _tap(tester, find.text('Recommandée'));
      expect(bench.movements.recorded.single.lines, [
        MovementLine(studentId: student.id, from: 'p1a', to: 'p1b'),
      ]);
      expect(find.textContaining('transférée en 1ère primaire B'), findsOne);
      await tester.tap(find.text('Annuler'));
      await settle(tester);
      expect(bench.movements.undone, ['mv1']);
      expect(find.text('Annulé : 1 élève remis où il était'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('RE5 : glisser à la souris montre l’effectif d’après', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      final from = tester.getCenter(find.byType(StudentDraggable).first);
      final to = tester.getCenter(find.byType(ClassColumn).last);
      final gesture = await tester.startGesture(
        from,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(from + const Offset(30, 0));
      await tester.pump();
      await gesture.moveTo(to);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Déposer ici · 14 F · 13 G après'), findsOneWidget);
      await gesture.up();
      await settle(tester);
      expect(bench.movements.recorded.single.kind, MovementKind.transfer);
      expect(bench.movements.recorded.single.lines.single.to, 'p1b');
    });

    testWidgets('au doigt, le glisser demande un appui long', (tester) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      final from = tester.getCenter(find.byType(StudentDraggable).first);
      final to = tester.getCenter(find.byType(ClassColumn).last);
      final quick = await tester.startGesture(from);
      await quick.moveTo(to);
      await tester.pump();
      await quick.up();
      await settle(tester);
      expect(bench.movements.recorded, isEmpty);
      final held = await tester.startGesture(
        tester.getCenter(find.byType(StudentDraggable).first),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await held.moveTo(to);
      await tester.pump();
      await held.up();
      await settle(tester);
      expect(bench.movements.recorded, hasLength(1));
    });

    testWidgets('sous 760, ni poignée ni glisser', (tester) async {
      final bench = DistributionBench();
      await bench.pump(
        tester,
        size: const Size(360, 740),
        location: '/org?level=p1',
      );
      expect(find.byType(StudentDraggable), findsNothing);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsWidgets);
    });

    testWidgets('RE8 : placer un élève, puis les autres d’un geste', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p3');
      expect(find.text('3 élèves à placer'), findsOneWidget);
      expect(bench.movements.recorded, isEmpty);
      await _tap(tester, find.text('Placer'));
      await _tap(tester, find.text('Recommandée'));
      expect(bench.movements.recorded.single.kind, MovementKind.placement);
      expect(find.text('2 élèves à placer'), findsOneWidget);
      await _tap(tester, find.text('Placer automatiquement'));
      expect(bench.movements.recorded.last.lines, hasLength(2));
      expect(find.textContaining('à placer'), findsNothing);
    });

    testWidgets('RE9 : rééquilibrer applique les transferts lus', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=h1');
      await _tap(tester, find.text('Rééquilibrer'));
      expect(find.text('6 transferts suffisent'), findsOneWidget);
      await _tap(tester, find.text('Appliquer les 6 transferts'));
      expect(bench.movements.recorded.single.lines, hasLength(6));
      expect(find.text('6 transferts suffisent'), findsNothing);
      expect(find.text('Rééquilibrage : 6 transferts'), findsOneWidget);
      expect(find.text('Réparti · équilibré'), findsOneWidget);
    });

    testWidgets('RE10 : déjà au mieux, rien ne part', (tester) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      await _tap(tester, find.text('Rééquilibrer'));
      expect(find.text('Déjà au mieux'), findsOneWidget);
      await _tap(tester, find.text('Fermer'));
      expect(find.text('Déjà au mieux'), findsNothing);
      expect(bench.movements.recorded, isEmpty);
    });

    testWidgets('le rééquilibrage ouvert suit la lecture', (tester) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=h1');
      await _tap(tester, find.text('Rééquilibrer'));
      bench.board.change(
        moveLines(schoolBoard, const [
          MovementLine(studentId: 'h1a-f009', from: 'h1a', to: 'h1b'),
        ]),
      );
      await settle(tester);
      expect(find.textContaining('le calcul a été refait'), findsOneWidget);
      expect(find.text('6 transferts suffisent'), findsNothing);
    });

    testWidgets('RE12 : un désactivé se montre sur demande, sans transfert', (
      tester,
    ) async {
      final off = student(3, ClassGender.male, prefix: 'off', suspended: true);
      final bench = DistributionBench(
        board: boardOf([
          level(
            'p1',
            'P1',
            classes: [
              classroom('a', 'P1 A', [off, student(1, ClassGender.female)]),
              classroom('b', 'P1 B', [student(2, ClassGender.female)]),
            ],
          ),
        ]),
      );
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      expect(find.byType(StudentCard), findsNWidgets(2));
      expect(find.text('1 désactivé hors effectif'), findsOneWidget);
      await _tap(tester, find.text('Afficher les désactivés'));
      expect(find.byType(StudentCard), findsNWidgets(3));
      expect(find.textContaining('Désactivé depuis le'), findsOneWidget);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsNWidgets(2));
    });

    testWidgets('sans le droit de désactiver, le refus s’explique', (
      tester,
    ) async {
      final bench = DistributionBench(
        permissions: const [
          Perm.classroomRead,
          Perm.classroomAssign,
          Perm.enrollmentRead,
        ],
      );
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      await _tap(tester, find.byIcon(Icons.person_remove_outlined));
      expect(
        find.text('Votre compte ne permet pas de désactiver un élève.'),
        findsOneWidget,
      );
    });

    testWidgets('RE13 : classe unique, ni transfert ni rééquilibrage', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p2');
      expect(find.text('Rééquilibrer'), findsNothing);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
      expect(find.byType(StudentDraggable), findsNothing);
    });

    testWidgets('RE14 : classe ouverte après, rien ne se place tout seul', (
      tester,
    ) async {
      final bench = DistributionBench(
        board: boardOf([
          level(
            'l',
            'Tardif',
            classes: [classroom('la', 'Tardif A')],
            unplaced: roster('l', girls: 2, boys: 1),
          ),
        ]),
      );
      await bench.pump(tester, size: _desk, location: '/org?level=l');
      expect(bench.movements.recorded, isEmpty);
      expect(find.text('3 élèves à placer'), findsOneWidget);
      await _tap(tester, find.text('Placer automatiquement'));
      expect(bench.movements.recorded.single.lines, hasLength(3));
    });

    testWidgets('des inscrits sans classe renvoient à Configuration', (
      tester,
    ) async {
      final bench = DistributionBench(
        board: boardOf([
          level('n', 'Neuf', unplaced: roster('n', girls: 1, boys: 1)),
        ]),
      );
      await bench.pump(tester, size: _desk, location: '/org?level=n');
      expect(find.text('Aucune classe pour ce niveau'), findsOneWidget);
    });
  });

  group('adresse, recherche, historique', () {
    testWidgets('RE15 : recherche, adresse rouverte, retour', (tester) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p1&q=amba');
      final shown = find.byType(StudentCard);
      expect(shown, findsWidgets);
      expect(
        tester
            .widgetList<StudentCard>(shown)
            .every((c) => c.student.lastName == 'AMBA'),
        isTrue,
      );
      await _tap(tester, find.text('Retour aux niveaux'));
      expect(find.byType(LevelCard), findsNWidgets(3));
      expect(bench.address.queryParameters, isEmpty);
      await _tap(tester, find.text('3ème primaire'));
      expect(bench.address.queryParameters['level'], 'p3');
    });

    testWidgets('un niveau inconnu dans l’adresse a une sortie', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=zz');
      expect(find.text('Niveau introuvable'), findsOneWidget);
      await _tap(tester, find.text('Retour aux niveaux'));
      expect(find.byType(LevelCard), findsWidgets);
    });

    testWidgets('RE11, RE19 : historique, auteur, motif des écartés', (
      tester,
    ) async {
      final bench = DistributionBench();
      bench.movements.movements = [
        ClassroomMovement(
          id: 'b',
          academicYearId: 'y',
          schoolLevelId: 'p1',
          kind: MovementKind.undo,
          revertsId: 'a',
          movedAt: DateTime(2026, 12, 28, 9, 5),
          authorName: 'BOLA Ruth',
          authorRole: 'DIRECTOR',
          lines: const [MovementLine(studentId: 'p1a-f000', to: 'p1a')],
        ),
        ClassroomMovement(
          id: 'a',
          academicYearId: 'y',
          schoolLevelId: 'p1',
          kind: MovementKind.distribution,
          movedAt: DateTime(2026, 12, 27, 14, 30),
          isReverted: true,
          lines: const [
            MovementLine(studentId: 'x', to: 'p1a', outcome: 'APPLIED'),
            MovementLine(studentId: 'z', to: 'p1b', outcome: 'NOT_ENROLLED'),
            MovementLine(studentId: 'w', to: 'p1b', outcome: 'NOUVEAU'),
          ],
        ),
      ];
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      await _tap(tester, find.text('Historique (2)'));
      expect(
        find.text(
          'Annulé : Répartition par genre appliquée · 1 élève dans 1 classe',
        ),
        findsOneWidget,
      );
      expect(find.text('28 déc. · 09:05 · BOLA Ruth (direction)'), findsOne);
      expect(
        find.textContaining('inscription annulée ou pas encore'),
        findsOne,
      );
      expect(find.textContaining("le serveur ne l'a pas déplacé"), findsOne);
    });

    testWidgets('RE19, RE20 : le verdict du serveur se dit', (tester) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk);
      bench.movements.verdicts.add(
        const MovementVerdict(movementId: 'm', schoolLevelId: 'p1', skipped: 2),
      );
      await settle(tester);
      expect(
        find.textContaining('1ère primaire : 2 élèves sont restés'),
        findsOneWidget,
      );
      bench.movements.verdicts.add(
        const MovementVerdict(
          movementId: 'm',
          schoolLevelId: 'p1',
          refusal: 'LEVEL_MISMATCH',
        ),
      );
      await settle(tester);
      expect(
        find.textContaining("une des classes n'est pas de ce niveau"),
        findsOneWidget,
      );
    });
  });

  group('formats', () {
    for (final (name, address) in const [
      ('accueil', '/org?filter=tous'),
      ('à répartir', '/org?level=m3'),
      ('à placer', '/org?level=p3'),
      ('déséquilibré', '/org?level=h1'),
    ]) {
      testAtReferenceFormats(name, (tester, format) async {
        final bench = DistributionBench();
        await bench.pump(tester, location: address);
        expect(tester.takeException(), isNull);
      });
    }

    testAtReferenceFormats('aperçu', (tester, format) async {
      final bench = DistributionBench();
      await bench.pump(tester, location: '/org?level=m3');
      await _tap(tester, find.text("Voir l'aperçu de la répartition"));
      expect(find.text('Appliquer la répartition'), findsOneWidget);
    });

    testAtReferenceFormats('fenêtre de rééquilibrage', (tester, format) async {
      final bench = DistributionBench();
      await bench.pump(tester, location: '/org?level=h1');
      await _tap(tester, find.text('Rééquilibrer'));
      expect(find.text('6 transferts suffisent'), findsOneWidget);
    });

    testAtReferenceFormats('fenêtre de transfert', (tester, format) async {
      final bench = DistributionBench();
      await bench.pump(tester, location: '/org?level=p1');
      await _tap(tester, find.byIcon(Icons.swap_horiz_rounded));
      expect(find.text('Recommandée'), findsOneWidget);
    });
  });
}
