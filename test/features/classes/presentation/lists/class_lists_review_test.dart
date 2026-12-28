import 'dart:async';

import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/class_card.dart';

import '../../lists_builders.dart';
import 'class_lists_harness.dart';

const _primary = 'Primaire';

/// Un primaire dont on choisit les classes.
ClassesBoard _school(
  List<BoardClass> classes, {
  List<BoardStudent> unplaced = const [],
}) => ClassesBoard(
  academicYearId: 'year-1',
  cycles: [
    BoardCycle(
      family: CycleFamily.primaire,
      name: _primary,
      levels: [level('p1', '1ère primaire', classes, unplaced: unplaced)],
    ),
  ],
);

final _elonga = student('c1', last: 'ÉLONGA');
final _zola = student('c2', last: 'ZOLA');

void main() {
  setUpAll(loadListsFonts);

  Future<void> openExport(WidgetTester tester, ListsHarness h) async {
    await h.openClass(tester, '1ère primaire C');
    await h.tap(tester, find.text('Télécharger').last);
  }

  group('fenêtre de téléchargement', () {
    testWidgets('elle suit la lecture courante', (tester) async {
      final h = ListsHarness();
      await h.pump(tester);
      await openExport(tester, h);
      expect(find.text('Total · 2 élèves'), findsOneWidget);
      h.boards.change(
        _school([
          classroom('p1-C', '1ère primaire C', [_elonga]),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('Total · 1 élève'), findsOneWidget);
    });

    testWidgets('la liste a changé pendant l’envoi : c’est dit', (
      tester,
    ) async {
      final h = ListsHarness();
      await h.pump(tester);
      await openExport(tester, h);
      h.lists.onSent = () => h.boards.board = Right(
        _school([
          classroom('p1-C', '1ère primaire C', [_elonga]),
        ]),
      );
      await h.tap(tester, find.text('Télécharger le PDF'));
      expect(find.text('page du document'), findsOneWidget);
      expect(find.textContaining('a changé pendant l’envoi'), findsNothing);
      expect(find.textContaining("a changé pendant l'envoi"), findsOneWidget);
      expect(find.textContaining('Liste téléchargée'), findsNothing);
    });

    testWidgets('l’attente s’abandonne, et la fenêtre reste', (tester) async {
      final h = ListsHarness();
      h.lists.gate = Completer<void>();
      await h.pump(tester);
      await openExport(tester, h);
      await tester.tap(find.text('Télécharger le PDF'));
      await tester.pump();
      await tester.tap(find.text("Annuler l'attente"));
      await tester.pumpAndSettle();
      expect(h.lists.cancels.single!.isAsked, isTrue);
      expect(find.text('Télécharger le PDF'), findsOneWidget);
      h.lists.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('page du document'), findsNothing);
    });

    testWidgets('délai dépassé : ni « hors ligne », ni panne', (tester) async {
      final h = ListsHarness();
      h.lists.document = const Left(UncertainOutcomeFailure());
      await h.pump(tester);
      await openExport(tester, h);
      await h.tap(tester, find.text('Télécharger le PDF'));
      expect(find.textContaining("n'a pas répondu à temps"), findsOneWidget);
      expect(find.textContaining("connectez l'appareil"), findsNothing);
    });

    testWidgets('changement d’un autre compte : la classe est nommée', (
      tester,
    ) async {
      final h = ListsHarness();
      h.lists.document = const Left(
        ClassListHeldFailure(0, foreignClassroomIds: ['p1-C']),
      );
      await h.pump(tester);
      await openExport(tester, h);
      await h.tap(tester, find.text('Télécharger le PDF'));
      expect(
        find.textContaining(
          'un autre compte attendent encore sur cet '
          'appareil (1ère primaire C)',
        ),
        findsOneWidget,
      );
      expect(find.textContaining("s'y reconnecter"), findsOneWidget);
      expect(find.textContaining('0 élève'), findsNothing);
    });

    for (final count in [30, 32, 33, 34, 45, 120]) {
      testWidgets('aperçu A4 de $count élèves : la page ne déborde pas', (
        tester,
      ) async {
        final h = ListsHarness()
          ..boards.board = Right(
            _school([classroom('p1-C', '1ère primaire C', roster('x', count))]),
          );
        await h.pump(tester);
        await openExport(tester, h);
        expect(tester.takeException(), isNull);
        expect(find.text('Total · $count élèves'), findsOneWidget);
        final more = find.textContaining('autres élèves');
        expect(more, count > 34 ? findsOneWidget : anything);
        await h.shoot(tester, 'apercu-$count');
      });
    }

    testWidgets('le document est en français, l’écran en anglais', (
      tester,
    ) async {
      final h = ListsHarness()
        ..boards.board = Right(
          _school([
            classroom('p1-C', '1ère primaire C', [_elonga, _zola]),
          ]),
        );
      await h.pump(tester, locale: const Locale('en'));
      await h.tap(tester, find.text('1ère primaire C'));
      await h.tap(tester, find.text('Download').last);
      expect(find.text('Liste des élèves'), findsOneWidget);
      expect(find.text('Total · 2 élèves'), findsOneWidget);
      expect(find.text('Éditée le 27 décembre 2026'), findsOneWidget);
      // Sans titulaire ni salle, la classe seule.
      expect(find.textContaining('Sans titulaire'), findsNothing);
      expect(find.text('Download the PDF'), findsOneWidget);
    });

    testWidgets('« une page par classe » n’est plus promis', (tester) async {
      final h = ListsHarness();
      await h.pump(tester);
      await h.tap(tester, find.text(_primary).first);
      await h.tap(tester, find.text('Télécharger tout le cycle'));
      expect(find.textContaining('une page par classe'), findsNothing);
      expect(
        find.text(
          'Un seul document pour 2 classes ; chaque classe commence une page.',
        ),
        findsOneWidget,
      );
    });
  });

  group('« Voir sa classe »', () {
    Future<void> openFile(WidgetTester tester) async {
      await tester.enterText(find.byType(TextField), 'elonga');
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('ÉLONGA', findRichText: true).last);
      await tester.pumpAndSettle();
    }

    testWidgets('mène à la classe d’aujourd’hui', (tester) async {
      final h = ListsHarness();
      await h.pump(tester, at: '/listes');
      await openFile(tester);
      h.boards.change(
        _school([
          classroom('p1-A', '1ère primaire A', [_elonga]),
          classroom('p1-C', '1ère primaire C', [_zola]),
        ]),
      );
      await tester.pumpAndSettle();
      await h.tap(tester, find.text('Voir sa classe'));
      expect(h.location, contains('class=p1-A'));
    });

    testWidgets('l’élève n’a plus de classe : c’est dit', (tester) async {
      final h = ListsHarness();
      await h.pump(tester, at: '/listes');
      await openFile(tester);
      h.boards.change(
        _school(
          [
            classroom('p1-C', '1ère primaire C', [_zola]),
          ],
          unplaced: [_elonga],
        ),
      );
      await tester.pumpAndSettle();
      await h.tap(tester, find.text('Voir sa classe'));
      expect(h.location, isNot(contains('class=')));
      expect(find.textContaining("n'est plus dans une classe"), findsOneWidget);
    });
  });

  testWidgets('deux cycles de même famille se choisissent chacun', (
    tester,
  ) async {
    BoardCycle cycle(String name, String id) => BoardCycle(
      family: CycleFamily.primaire,
      name: name,
      levels: [
        level('l-$id', 'Niveau $id', [
          classroom('k-$id', 'Classe $id', [student('s-$id')]),
        ], cycleName: name),
      ],
    );
    final h = ListsHarness()
      ..boards.board = Right(
        ClassesBoard(
          academicYearId: 'year-1',
          cycles: [cycle('Primaire', 'un'), cycle('Primaire anglais', 'deux')],
        ),
      );
    await h.pump(tester, at: '/listes', size: const Size(700, 1200));
    expect(find.text('Classe un'), findsOneWidget);
    await h.tap(tester, find.text('Primaire anglais'));
    expect(find.text('Classe deux'), findsOneWidget);
    expect(find.text('Classe un'), findsNothing);
    expect(h.location, contains('cycle='));
  });

  group('PDF rapide', () {
    testWidgets('une seule demande à la fois, toutes cartes confondues', (
      tester,
    ) async {
      final h = ListsHarness();
      final gate = h.lists.gate = Completer<void>();
      await h.pump(tester);
      await h.tap(tester, find.text(_primary).first);
      Finder pdf(String name) => find.descendant(
        of: find.widgetWithText(ClassCard, name),
        matching: find.text('PDF'),
      );
      await tester.tap(pdf('1ère primaire A'));
      await tester.pump();
      await tester.tap(pdf('1ère primaire C'));
      await tester.pump();
      expect(h.lists.requests, hasLength(1));
      expect(find.textContaining('déjà en préparation'), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('accueil quitté : le document attend un geste', (tester) async {
      final h = ListsHarness();
      final gate = h.lists.gate = Completer<void>();
      await h.pump(tester);
      await tester.tap(find.text('PDF').first);
      await tester.pump();
      await tester.tap(find.text('1ère maternelle').last);
      await tester.pump(const Duration(seconds: 1));
      gate.complete();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('page du document'), findsNothing);
      expect(find.text('Liste prête : 1ère maternelle'), findsOneWidget);
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text('page du document'), findsOneWidget);
    });
  });

  group('titulaire', () {
    Future<void> open(WidgetTester tester, ListsHarness h) async {
      await h.openClass(tester, '1ère primaire A');
      await h.tap(tester, find.text('Changer le titulaire'));
    }

    Future<void> pickAlice(WidgetTester tester, ListsHarness h) async {
      await h.tap(tester, find.text('LÉMBA Alice'));
      await h.tap(tester, find.text('Enregistrer'));
    }

    int rereads(ListsHarness h) =>
        verify(() => h.offline.add(const ClassroomsSyncRequested())).callCount;

    testWidgets('en place mais absent du fichier : il reste montré', (
      tester,
    ) async {
      final h = ListsHarness();
      h.lists.staff = const Right([
        HomeroomCandidate(
          id: 't2',
          lastName: 'LÉMBA',
          surname: '',
          firstName: 'Alice',
        ),
      ]);
      await h.pump(tester);
      await open(tester, h);
      final row = find.widgetWithText(ListTile, 'KASONGO Mwamba');
      expect(tester.widget<ListTile>(row).selected, isTrue);
    });

    testWidgets('recherche par mots, dans n’importe quel ordre', (
      tester,
    ) async {
      final h = ListsHarness();
      await h.pump(tester);
      await open(tester, h);
      await tester.enterText(find.byType(TextField).last, 'alice lem');
      await tester.pumpAndSettle();
      expect(find.text('LÉMBA Alice'), findsOneWidget);
      expect(find.text('KASONGO Mwamba'), findsNothing);
    });

    testWidgets('lecture en échec : son propre message', (tester) async {
      final h = ListsHarness();
      h.lists.staff = const Left(ServerFailure());
      await h.pump(tester);
      await open(tester, h);
      expect(find.textContaining("n'ont pas pu être lus"), findsOneWidget);
      expect(find.textContaining("n'a pas été enregistré"), findsNothing);
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('404 à la lecture : sans « Réessayer »', (tester) async {
      final h = ListsHarness();
      h.lists.staff = const Left(NotFoundFailure());
      await h.pump(tester);
      await open(tester, h);
      expect(find.textContaining('introuvable'), findsOneWidget);
      expect(find.textContaining('Réessayer'), findsNothing);
    });

    testWidgets('404 à l’enregistrement : le même choix ne se renvoie pas', (
      tester,
    ) async {
      final h = ListsHarness();
      h.lists.saved = const Left(NotFoundFailure());
      await h.pump(tester);
      await open(tester, h);
      rereads(h);
      await pickAlice(tester, h);
      expect(find.textContaining("n'existe plus"), findsOneWidget);
      expect(find.textContaining('Réessaye'), findsNothing);
      expect(rereads(h), 1);
      await h.tap(tester, find.text('Enregistrer'));
      expect(h.lists.homerooms, hasLength(1));
    });

    testWidgets('sans réponse : les classes sont relues ; enregistré quand '
        'même, la fenêtre se ferme', (tester) async {
      final h = ListsHarness();
      h.lists.saved = const Left(UncertainOutcomeFailure());
      await h.pump(tester);
      await open(tester, h);
      rereads(h);
      await pickAlice(tester, h);
      expect(find.textContaining("n'a pas répondu à temps"), findsOneWidget);
      expect(find.textContaining('en ligne'), findsNothing);
      expect(rereads(h), 1);
      h.boards.change(
        _school([
          classroom(
            'p1-A',
            '1ère primaire A',
            [_elonga],
            teacher: const BoardTeacher(
              id: 't2',
              lastName: 'LÉMBA',
              surname: '',
              firstName: 'Alice',
              gender: ClassGender.female,
            ),
          ),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.text('Titulaire enregistré : LÉMBA Alice'), findsOneWidget);
      expect(find.text('Titulaire de la classe'), findsNothing);
    });
  });
}
