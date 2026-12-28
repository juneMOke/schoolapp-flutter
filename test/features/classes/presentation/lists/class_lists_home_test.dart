import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_banner.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/class_card.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/home/quick_file_button.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';

import 'class_lists_harness.dart';

void main() {
  setUpAll(
    () => registerFallbackValue(
      const SubMenuItemSelected(menuId: '', subMenuId: '', title: ''),
    ),
  );

  const empty = ClassesBoard(academicYearId: 'year-1', cycles: []);

  testWidgets('bandeau : placés actifs, classes, filles, garçons, attente', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester);
    final banner = find.byType(ListsBanner);
    Finder tile(String text) =>
        find.descendant(of: banner, matching: find.text(text));
    // 8 + 26 + 2 actifs ; le désactivé est à part.
    expect(tile('36'), findsOneWidget);
    expect(tile('Année 2026-2027 · 4 classes · 2 cycles'), findsOneWidget);
    expect(tile('sans classe · Répartition'), findsOneWidget);
    expect(find.text('2 élèves en attente de classe'), findsOneWidget);
  });

  testWidgets('cartes : cycle, niveau, vide à 0 et boutons retenus', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester);
    expect(find.byType(ClassCard), findsOneWidget);
    await h.tap(tester, find.text('Primaire').first);
    expect(find.byType(ClassCard), findsNWidgets(3));
    expect(find.text('Primaire · 3 classes · 28 élèves'), findsOneWidget);
    expect(find.text('M. KASONGO Mwamba'), findsOneWidget);
    expect(find.textContaining('1 désactivé'), findsOneWidget);
    final vide = find.descendant(
      of: find.widgetWithText(ClassCard, '1ère primaire B'),
      matching: find.byType(QuickFileButton),
    );
    await h.tap(tester, vide.first);
    expect(h.lists.requests, isEmpty);
    expect(find.textContaining('rien à télécharger'), findsOneWidget);
  });

  testWidgets('recherche au clavier : ↓ ↓ Entrée ouvre, Échap efface', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester);
    await tester.enterText(find.byType(TextField), 'elonga');
    await tester.pumpAndSettle();
    expect(find.text('1 ÉLÈVE TROUVÉ'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Voir sa classe'), findsOneWidget);
    await h.tap(tester, find.text('Voir sa classe'));
    expect(find.text('Retour aux classes'), findsOneWidget);
    await h.tap(tester, find.text('Retour aux classes'));
    await tester.enterText(find.byType(TextField), 'kab');
    await tester.pumpAndSettle();
    expect(find.textContaining('· 8 PREMIERS'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.textContaining('PREMIERS'), findsNothing);
  });

  testWidgets('recherche sans résultat', (tester) async {
    final h = ListsHarness();
    await h.pump(tester);
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun élève trouvé pour « xyz ».'), findsOneWidget);
  });

  testWidgets('désactivé trouvé : sa classe s’ouvre avec les désactivés', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester);
    await tester.enterText(find.byType(TextField), 'mbuyi');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await h.tap(tester, find.text('Voir sa classe'));
    expect(find.textContaining('MBUYI', findRichText: true), findsWidgets);
    expect(
      tester.widget<FilterChip>(find.byType(FilterChip).last).selected,
      isTrue,
    );
  });

  testWidgets('élève sans classe : la Répartition s’ouvre à son niveau', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester, at: '/listes');
    await tester.enterText(find.byType(TextField), 'ngoyi');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('EN ATTENTE DE CLASSE'), findsOneWidget);
    await h.tap(tester, find.text('Le placer dans Répartition'));
    expect(h.location, contains(MenuConstants.organisationId));
    expect(h.location, contains('level=p1'));
  });

  testWidgets('« Ouvrir la Répartition » passe par le menu', (tester) async {
    final h = ListsHarness();
    await h.pump(tester);
    await h.tap(tester, find.text('Ouvrir la Répartition'));
    final sent =
        verify(() => h.navigation.add(captureAny())).captured.single
            as SubMenuItemSelected;
    expect(sent.subMenuId, MenuConstants.organisationId);
  });

  testWidgets('PDF d’une carte : liste simple, une seule demande', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester);
    await h.tap(tester, find.text('PDF').first);
    final request = h.lists.requests.single;
    expect(request.classroomIds, ['m1-A']);
    expect(request.options, ClassListOptions.initial(personal: true));
    expect(find.text('page du document'), findsOneWidget);
    expect(find.text('Liste téléchargée : 1ère maternelle'), findsOneWidget);
  });

  testWidgets('hors ligne : le téléchargement s’explique', (tester) async {
    final h = ListsHarness();
    await h.pump(tester, network: SyncStatus.offline);
    await h.tap(tester, find.text('Excel').first);
    expect(h.lists.requests, isEmpty);
    expect(find.textContaining('composés par le serveur'), findsOneWidget);
  });

  testWidgets('mouvement en attente : le document est retenu', (tester) async {
    final h = ListsHarness();
    h.lists.document = const Left(ClassListHeldFailure(2));
    await h.pump(tester);
    await h.tap(tester, find.text('PDF').first);
    expect(find.textContaining('2 élèves de ces classes'), findsOneWidget);
    expect(find.text('page du document'), findsNothing);
  });

  testWidgets('verdict du serveur : la correction est dite', (tester) async {
    final h = ListsHarness();
    await h.pump(tester);
    h.bus.announce(
      const MovementVerdict(movementId: 'm', schoolLevelId: 'p1', skipped: 3),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('a laissé 3 élèves'), findsOneWidget);
  });

  group('droits', () {
    testWidgets('enseignant : ses classes, ni attente, ni titulaire, ni '
        'données personnelles', (tester) async {
      final h = ListsHarness()..boards.own = {'p1-A'};
      await h.pump(tester, rights: kTeacher);
      expect(find.byType(ClassCard), findsOneWidget);
      expect(find.textContaining('en attente'), findsNothing);
      await h.tap(tester, find.text('1ère primaire A'));
      expect(find.text('Changer le titulaire'), findsNothing);
      expect(find.text('NAISSANCE'), findsNothing);
      expect(find.text('PARENT'), findsNothing);
      expect(find.text('ÂGE MOYEN'), findsNothing);
      await h.tap(tester, find.text('Télécharger').last);
      expect(find.text('Matricule'), findsWidgets);
      expect(find.text('Date de naissance'), findsNothing);
      expect(find.text('Téléphone'), findsNothing);
    });

    testWidgets('le téléphone ne cherche pas sans le droit', (tester) async {
      final h = ListsHarness()..boards.own = {'p1-C'};
      await h.pump(tester, rights: kTeacher);
      await tester.enterText(find.byType(TextField), '896558945');
      await tester.pumpAndSettle();
      expect(find.textContaining('Aucun élève trouvé'), findsOneWidget);
    });
  });

  group('états', () {
    testWidgets('aucune classe', (tester) async {
      final h = ListsHarness()..boards.board = const Right(empty);
      await h.pump(tester);
      expect(find.text("Aucune classe pour l'instant"), findsOneWidget);
    });

    testWidgets('jamais téléchargé, hors ligne', (tester) async {
      final h = ListsHarness()..boards.board = const Right(empty);
      await h.pump(tester, network: SyncStatus.offline);
      expect(find.text('Pas de connexion'), findsOneWidget);
    });

    testWidgets('descente en échec : réessayer la relance', (tester) async {
      final h = ListsHarness()..boards.board = const Right(empty);
      await h.pump(tester, sync: ClassroomStatus.failure);
      expect(find.text('Une erreur est survenue'), findsOneWidget);
    });

    testWidgets('refus : pas de « Réessayer »', (tester) async {
      final h = ListsHarness()
        ..boards.board = const Left(UnauthorizedFailure());
      await h.pump(tester);
      expect(find.text('Accès refusé'), findsOneWidget);
      expect(find.text('Réessayer'), findsNothing);
      expect(find.text("Contacter l'administrateur"), findsOneWidget);
    });
  });
}
