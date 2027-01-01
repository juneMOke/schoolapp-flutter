import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_column.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/rebalance_popin.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_card.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_drag.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'distribution_fixtures.dart';
import 'distribution_harness.dart';

const _desk = Size(1280, 1600);

/// Les défauts trouvés à la revue adversariale, un test par défaut.
void main() {
  final fr = lookupAppLocalizations(const Locale('fr'));
  final en = lookupAppLocalizations(const Locale('en'));

  Finder inPopin(Finder finder) =>
      find.descendant(of: find.byType(RebalancePopin), matching: finder);

  String? classAt(WidgetTester tester, Offset point) {
    for (final e in find.byType(ClassColumn).evaluate()) {
      if (tester.getRect(find.byWidget(e.widget)).contains(point)) {
        return (e.widget as ClassColumn).classroom.id;
      }
    }
    return null;
  }

  ScrollPosition page(WidgetTester tester) =>
      Scrollable.of(tester.element(find.byType(ClassColumn).first)).position;

  final fourClasses = boardOf([
    level(
      'q',
      'Quatre',
      classes: [
        for (final l in 'abcd'.split(''))
          classroom(
            'q$l',
            'Quatre ${l.toUpperCase()}',
            roster('q$l', girls: 4, boys: 4),
          ),
      ],
    ),
  ]);

  testWidgets('1 : lâché après un défilement, l’élève va sous le pointeur', (
    tester,
  ) async {
    final bench = DistributionBench(board: fourClasses);
    await bench.pump(
      tester,
      size: const Size(800, 900),
      location: '/org?level=q',
    );
    page(tester).jumpTo(page(tester).pixels + 300);
    await settle(tester);
    Offset centre(int i) => tester.getCenter(find.byType(ClassColumn).at(i));
    final from = tester.getCenter(find.byType(StudentDraggable).first);
    final to = Offset(centre(1).dx, from.dy);
    expect(classAt(tester, to), 'qb');
    final drag = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
    await drag.moveTo(from + const Offset(30, 0));
    await tester.pump();
    await drag.moveTo(to);
    await tester.pump();
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: to,
        scrollDelta: Offset(0, centre(3).dy - to.dy),
      ),
    );
    await settle(tester);
    expect(classAt(tester, to), 'qd');
    // La zone éclairée suit aussi, sans bouger la souris.
    final lit = find.descendant(
      of: find.byType(ClassColumn).at(3),
      matching: find.textContaining('Déposer ici'),
    );
    final followed = lit.evaluate().length;
    await drag.up();
    await settle(tester);
    expect(bench.movements.recorded.single.lines.single.to, 'qd');
    expect(followed, 1);
  });

  testWidgets('1 : lâché hors de toute classe, rien ne part', (tester) async {
    final bench = DistributionBench(board: fourClasses);
    await bench.pump(tester, size: _desk, location: '/org?level=q');
    final from = tester.getCenter(find.byType(StudentDraggable).first);
    final drag = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
    await drag.moveTo(tester.getCenter(find.byType(ClassColumn).at(1)));
    await tester.pump();
    await drag.moveTo(const Offset(640, 150));
    await tester.pump();
    await drag.up();
    await settle(tester);
    expect(bench.movements.recorded, isEmpty);
    expect(find.textContaining('Déposer ici'), findsNothing);
  });

  testWidgets('2 : au bord, la page défile tant qu’on y reste', (tester) async {
    final bench = DistributionBench();
    await bench.pump(
      tester,
      size: const Size(1280, 800),
      location: '/org?level=h1',
    );
    final from = tester.getCenter(find.byType(StudentDraggable).first);
    final drag = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
    await drag.moveTo(from + const Offset(30, 0));
    await tester.pump();
    await drag.moveTo(const Offset(400, 790));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(page(tester).pixels, greaterThan(250));
    await drag.moveTo(const Offset(400, 400));
    await tester.pump(const Duration(milliseconds: 200));
    final still = page(tester).pixels;
    await settle(tester);
    expect(page(tester).pixels, still);
    await drag.up();
    await settle(tester);
  });

  testWidgets('3 : l’échec du rééquilibrage se lit dans sa fenêtre', (
    tester,
  ) async {
    final bench = DistributionBench();
    await bench.pump(tester, size: _desk, location: '/org?level=h1');
    await tapShown(tester, find.text('Rééquilibrer'));
    const failure = StorageFailure('x');
    bench.movements.failure = failure;
    await tapShown(tester, find.text('Appliquer les 6 transferts'));
    expect(inPopin(find.text(fr.clsRepFailure(failure))), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    bench.movements.failure = null;
    await tapShown(tester, find.text('Appliquer les 6 transferts'));
    expect(bench.movements.recorded, hasLength(1));
    expect(find.byType(RebalancePopin), findsNothing);
  });

  testWidgets('4 : une classe ouverte pendant l’enregistrement', (
    tester,
  ) async {
    final bench = DistributionBench();
    await bench.pump(tester, size: _desk, location: '/org?level=m3');
    await tapShown(tester, find.text("Voir l'aperçu de la répartition"));
    final gate = bench.movements.gate = Completer<void>();
    bench.movements.onRecord = null;
    await tester.tap(find.text('Appliquer la répartition'));
    await tester.pump();
    bench.board.change(
      boardOf([
        level(
          'm3',
          toDistribute.name,
          cycle: toDistribute.cycleName,
          classes: [
            ...toDistribute.classes,
            classroom('m3c', '3ème maternelle C'),
          ],
          unplaced: toDistribute.unplaced,
        ),
      ]),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('3ème maternelle C'), findsOneWidget);
    gate.complete();
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('5 : deux classes et personne à placer', (tester) async {
    final bench = DistributionBench(
      board: boardOf([
        level(
          'e',
          'Vide',
          classes: [classroom('ea', 'Vide A'), classroom('eb', 'Vide B')],
        ),
      ]),
    );
    await bench.pump(tester, size: _desk, location: '/org?level=e');
    expect(find.textContaining('à répartir dans'), findsNothing);
    expect(find.text("Voir l'aperçu de la répartition"), findsNothing);
    expect(find.text('Aucun élève dans ce niveau'), findsOneWidget);
  });

  test('5 : zéro élève se dit « aucun »', () {
    expect(fr.clsRepToPlaceTitle(0, 2), startsWith('Aucun élève'));
    expect(fr.clsRepHistoryDistribution(0, 0), contains('aucun élève'));
    expect(en.clsRepToPlaceTitle(0, 2), startsWith('No student'));
    expect(en.clsRepHistoryDistribution(0, 0), contains('no student'));
  });

  testWidgets('6 : l’éclat tient au geste, pas à l’annonce suivante', (
    tester,
  ) async {
    final bench = DistributionBench();
    await bench.pump(
      tester,
      size: _desk,
      location: '/org?level=p1',
      motion: true,
    );
    final id = balanced.classes.first.students.first.id;
    Object? flash() => tester
        .widget<EtFlash>(
          find.ancestor(
            of: find.byWidgetPredicate(
              (w) => w is StudentCard && w.student.id == id,
            ),
            matching: find.byType(EtFlash),
          ),
        )
        .flashId;
    await tapShown(tester, find.byIcon(Icons.swap_horiz_rounded));
    await tapShown(tester, find.text('Recommandée'));
    final lit = flash();
    expect(lit, isNotNull);
    bench.movements.verdicts.add(
      const MovementVerdict(movementId: 'm', schoolLevelId: 'p3', skipped: 1),
    );
    await tester.pump();
    await tester.pump();
    expect(flash(), lit);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(flash(), isNull);
  });

  testWidgets('7 : deux classes de même initiale se nomment en entier', (
    tester,
  ) async {
    final bench = DistributionBench(
      board: boardOf([
        level(
          'six',
          '6ème',
          classes: [
            classroom('bl', '6ème Bleue', roster('bl', girls: 4, boys: 0)),
            classroom('bc', '6ème Blanche', roster('bc', girls: 0, boys: 4)),
          ],
        ),
      ]),
    );
    await bench.pump(tester, size: _desk, location: '/org?level=six');
    await tapShown(tester, find.text('Rééquilibrer'));
    expect(inPopin(find.text('6ème Bleue → 6ème Blanche')), findsNWidgets(2));
  });

  group('8 : le clavier', () {
    String? focused() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StudentCard>()
        ?.student
        .id;

    Future<void> open(WidgetTester tester, IconData icon) async {
      Focus.of(tester.element(find.byIcon(icon).first)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
    }

    testWidgets('reprend à la carte suivante après un transfert', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      final cards = tester
          .widgetList<StudentCard>(find.byType(StudentCard))
          .toList();
      await open(tester, Icons.swap_horiz_rounded);
      await tapShown(tester, find.text('Recommandée'));
      expect(bench.movements.recorded, hasLength(1));
      expect(focused(), cards[1].student.id);
    });

    testWidgets('reste sur la carte si le transfert échoue', (tester) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      final first = tester.widget<StudentCard>(find.byType(StudentCard).first);
      bench.movements.failure = const StorageFailure('x');
      await open(tester, Icons.swap_horiz_rounded);
      await tapShown(tester, find.text('Recommandée'));
      expect(focused(), first.student.id);
    });

    testWidgets('reprend au suivant du bac après un placement', (tester) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p3');
      final next = tester
          .widgetList<StudentCard>(find.byType(StudentCard))
          .elementAt(1);
      final button = find.text('Placer').first;
      Focus.of(tester.element(button)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      await tapShown(tester, find.text('Recommandée'));
      expect(bench.movements.recorded, hasLength(1));
      expect(focused(), next.student.id);
    });

    testWidgets('la carte reste montée pendant l’enregistrement', (
      tester,
    ) async {
      final bench = DistributionBench();
      await bench.pump(tester, size: _desk, location: '/org?level=p1');
      final last = tester.element(find.byType(StudentCard).last);
      final gate = bench.movements.gate = Completer<void>();
      await tapShown(tester, find.byIcon(Icons.swap_horiz_rounded));
      await tapShown(tester, find.text('Recommandée'));
      expect(last.mounted, isTrue);
      gate.complete();
      await settle(tester);
      expect(last.mounted, isTrue);
    });
  });

  testWidgets('9 : « Annuler » refusé après avoir quitté la page se dit', (
    tester,
  ) async {
    final bench = DistributionBench();
    await bench.pump(tester, size: _desk, location: '/org?level=p1');
    await tapShown(tester, find.byIcon(Icons.swap_horiz_rounded));
    await tapShown(tester, find.text('Recommandée'));
    bench.router.go('/away');
    await settle(tester);
    expect(find.text('ailleurs'), findsOneWidget);
    bench.movements.failure = const MovementRefusedFailure(
      MovementRefusal.tooLate,
    );
    await tester.tap(find.text('Annuler'));
    await settle(tester);
    expect(find.textContaining('24 heures'), findsOneWidget);
  });

  test('10 : le bac d’une classe unique', () {
    expect(fr.clsRepTrayTextSingle, 'Pas encore placés dans la classe.');
    expect(en.clsRepTrayTextSingle, 'Not placed in the class yet.');
  });

  testWidgets('11 : la fenêtre Rééquilibrer suit la lecture', (tester) async {
    final bench = DistributionBench();
    await bench.pump(tester, size: _desk, location: '/org?level=h1');
    await tapShown(tester, find.text('Rééquilibrer'));
    expect(inPopin(find.text('B')), findsNWidgets(6));
    bench.board.change(
      boardOf([
        level(
          'h1',
          uneven.name,
          cycle: uneven.cycleName,
          classes: [
            uneven.classes.first,
            BoardClass(
              id: uneven.classes.last.id,
              name: '1ère humanités Scientifique C',
              students: uneven.classes.last.students,
            ),
          ],
        ),
      ]),
    );
    await settle(tester);
    expect(inPopin(find.text('C')), findsNWidgets(6));
    expect(inPopin(find.text('B')), findsNothing);
  });

  testWidgets('12 : plusieurs verdicts se lisent ensemble', (tester) async {
    final bench = DistributionBench();
    await bench.pump(tester, size: _desk);
    bench.movements.verdicts
      ..add(
        const MovementVerdict(movementId: 'a', schoolLevelId: 'p1', skipped: 2),
      )
      ..add(
        const MovementVerdict(
          movementId: 'b',
          schoolLevelId: 'm3',
          refusal: 'LEVEL_MISMATCH',
        ),
      );
    await settle(tester);
    // Un troisième, un peu plus tard, s'ajoute aux deux premiers.
    bench.movements.verdicts.add(
      const MovementVerdict(movementId: 'c', schoolLevelId: 'p1', skipped: 1),
    );
    await settle(tester);
    expect(
      find.textContaining('1ère primaire : 3 élèves sont restés'),
      findsOneWidget,
    );
    expect(
      find.textContaining('3ème maternelle : le serveur a refusé'),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    await settle(tester);
    bench.movements.verdicts.add(
      const MovementVerdict(movementId: 'd', schoolLevelId: 'p3', skipped: 1),
    );
    await settle(tester);
    expect(find.textContaining('3ème primaire'), findsWidgets);
    expect(find.textContaining('3 élèves sont restés'), findsNothing);
  });
}
