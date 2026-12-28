import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/room/roster_glow.dart';

import '../../../../test_helpers/reference_formats.dart';
import 'class_lists_harness.dart';

void main() {
  setUpAll(loadListsFonts);

  testWidgets('classe : titulaire, salle, rang, âge moyen, 25 lignes', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester);
    await h.openClass(tester, '1ère primaire A');
    expect(
      find.text('Titulaire : M. KASONGO Mwamba · Salle 105'),
      findsOneWidget,
    );
    // La classe vide ne compte pas dans le rang.
    expect(find.text('Classe 2 sur 3'), findsOneWidget);
    expect(find.text('ÂGE MOYEN'), findsOneWidget);
    expect(find.text('au 27 décembre 2026'), findsOneWidget);
    expect(find.byType(EteeloRowEyeButton), findsNWidgets(25));
    expect(find.text('1–25 sur 26 élèves'), findsOneWidget);
  });

  testWidgets('une carte du bas ouvre la classe par son bandeau', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester, size: const Size(360, 740));
    await h.openClass(tester, '1ère primaire C');
    final page = tester.state<ScrollableState>(
      find
          .ancestor(
            of: find.text('Retour aux classes'),
            matching: find.byType(Scrollable),
          )
          .last,
    );
    expect(page.position.pixels, 0);
  });

  testWidgets('la tuile Filles filtre ; retouchée, elle rend tout', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester);
    await h.openClass(tester, '1ère primaire A');
    await h.tap(tester, find.text('FILLES'));
    expect(find.text('13 élèves sur 26'), findsWidgets);
    await h.tap(tester, find.text('FILLES'));
    expect(find.text('26 élèves'), findsWidgets);
  });

  testWidgets('désactivés : hors effectif, montrés sur demande', (
    tester,
  ) async {
    final h = ListsHarness();
    await h.pump(tester);
    await h.openClass(tester, '1ère primaire C');
    expect(find.text('1 désactivé hors effectif'), findsOneWidget);
    expect(find.byType(EteeloRowEyeButton), findsNWidgets(2));
    await h.tap(tester, find.text('Afficher les désactivés').last);
    expect(find.byType(EteeloRowEyeButton), findsNWidgets(3));
    expect(find.text('Désactivé'), findsOneWidget);
  });

  testWidgets('précédente et suivante sautent la classe vide', (tester) async {
    final h = ListsHarness();
    await h.pump(tester);
    await h.openClass(tester, '1ère primaire A');
    await h.tap(tester, find.byTooltip('Classe suivante : 1ère primaire C'));
    expect(find.text('Classe 3 sur 3'), findsOneWidget);
    expect(find.byTooltip('Classe suivante'), findsOneWidget);
  });

  testWidgets('la ligne ouvre la fiche', (tester) async {
    final h = ListsHarness();
    await h.pump(tester);
    await h.openClass(tester, '1ère primaire C');
    await h.tap(tester, find.byType(EteeloRowEyeButton).first);
    expect(find.text('DATE DE NAISSANCE'), findsOneWidget);
    expect(find.text('BANZA Christian · Père'), findsOneWidget);
    expect(find.text('Voir le dossier'), findsOneWidget);
    expect(find.text('Voir sa classe'), findsNothing);
  });

  group('adresse', () {
    testWidgets('la classe et son filtre s’y inscrivent, et en reviennent', (
      tester,
    ) async {
      final h = ListsHarness();
      await h.pump(tester, at: '/listes?class=p1-A&sexe=boys&page=1');
      expect(find.text('13 élèves sur 26'), findsWidgets);
      await h.tap(tester, find.text('Tous').last);
      expect(h.location, '/listes?class=p1-A');
      await h.tap(tester, find.text('Retour aux classes'));
      expect(h.location, '/listes');
    });

    testWidgets('un niveau seul montre son cycle', (tester) async {
      final h = ListsHarness();
      await h.pump(tester, at: '/listes?level=p1');
      expect(
        find.text('Primaire › 1ère primaire · 3 classes · 28 élèves'),
        findsOneWidget,
      );
    });

    testWidgets('une classe inconnue ramène à l’accueil', (tester) async {
      final h = ListsHarness();
      await h.pump(tester, at: '/listes?class=partie');
      expect(find.text('Ouvrir la Répartition'), findsOneWidget);
    });
  });

  group('télécharger', () {
    testWidgets('modèle, colonnes et ordre partent tels que choisis', (
      tester,
    ) async {
      final h = ListsHarness();
      await h.pump(tester);
      await h.openClass(tester, '1ère primaire C');
      await h.tap(tester, find.text('Télécharger').last);
      await h.tap(tester, find.text('Excel').last);
      await h.tap(tester, find.text("Feuille d'appel"));
      await h.tap(tester, find.text('Téléphone'));
      await h.tap(tester, find.text('Filles puis garçons'));
      await h.tap(tester, find.text('Inclure les désactivés'));
      await h.tap(tester, find.text('Télécharger le fichier Excel'));
      final sent = h.lists.requests.single;
      expect(sent.classroomIds, ['p1-C']);
      expect(sent.options.format, ClassListFormat.xlsx);
      expect(sent.toJson(), {
        'academicYearId': 'year-1',
        'classroomIds': ['p1-C'],
        'model': 'ROLL_CALL',
        'columns': ['MATRICULE', 'GENDER', 'BIRTH_DATE', 'PHONE'],
        'order': 'GIRLS_FIRST',
        'includeSuspended': true,
      });
    });

    testWidgets('l’aperçu dit ce que dira le serveur', (tester) async {
      final h = ListsHarness();
      await h.pump(tester);
      await h.openClass(tester, '1ère primaire C');
      await h.tap(tester, find.text('Télécharger').last);
      expect(find.text('Liste des élèves'), findsOneWidget);
      expect(find.text('Total · 2 élèves'), findsOneWidget);
      await h.tap(tester, find.text('Inclure les désactivés'));
      expect(find.textContaining('(désactivé)'), findsOneWidget);
      await h.tap(tester, find.text("Feuille d'appel").first);
      for (final day in ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven']) {
        expect(find.text(day), findsOneWidget);
      }
    });

    testWidgets('le cycle, puis toute l’école, sans les classes vides', (
      tester,
    ) async {
      final h = ListsHarness();
      await h.pump(tester);
      await h.tap(tester, find.text('Primaire').first);
      await h.tap(tester, find.text('Télécharger tout le cycle'));
      expect(find.textContaining('pour 2 classes'), findsOneWidget);
      await h.tap(tester, find.text("Toute l'école"));
      await h.tap(tester, find.text('Télécharger le PDF'));
      expect(h.lists.requests.single.classroomIds, ['m1-A', 'p1-A', 'p1-C']);
    });

    testWidgets('un refus reste dans la fenêtre', (tester) async {
      final h = ListsHarness();
      h.lists.document = const Left(UnauthorizedFailure());
      await h.pump(tester);
      await h.openClass(tester, '1ère primaire C');
      await h.tap(tester, find.text('Télécharger').last);
      await h.tap(tester, find.text('Télécharger le PDF'));
      expect(find.textContaining('avec ces colonnes'), findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);
    });

    testWidgets('serveur occupé (429) : message, « Réessayer », jamais seul', (
      tester,
    ) async {
      final h = ListsHarness();
      final document = h.lists.document;
      h.lists.document = const Left(TooManyRequestsFailure());
      await h.pump(tester);
      await h.openClass(tester, '1ère primaire C');
      await h.tap(tester, find.text('Télécharger').last);
      await h.tap(tester, find.text('Télécharger le PDF'));
      expect(
        find.text(
          'Le serveur prépare déjà un autre document. '
          'Réessayez dans un instant.',
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(minutes: 1));
      expect(h.lists.requests, hasLength(1));
      h.lists.document = document;
      await h.tap(tester, find.text('Réessayer'));
      expect(h.lists.requests, hasLength(2));
      expect(find.text('page du document'), findsOneWidget);
    });

    testWidgets('pendant la préparation : une attente, un seul envoi', (
      tester,
    ) async {
      final h = ListsHarness();
      final gate = h.lists.gate = Completer<void>();
      await h.pump(tester);
      await h.openClass(tester, '1ère primaire C');
      await h.tap(tester, find.text('Télécharger').last);
      await tester.ensureVisible(find.text('Télécharger le PDF'));
      await tester.tap(find.text('Télécharger le PDF'));
      await tester.pump();
      await tester.tap(find.text('Préparation du document…'));
      await tester.pump();
      expect(h.lists.requests, hasLength(1));
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('page du document'), findsOneWidget);
    });

    testWidgets('en étroit : options, puis aperçu, puis document', (
      tester,
    ) async {
      final h = ListsHarness();
      await h.pump(tester, size: const Size(360, 740));
      await h.openClass(tester, '1ère primaire C');
      await h.tap(tester, find.text('Télécharger').last);
      expect(find.text('Télécharger le PDF'), findsNothing);
      await h.tap(tester, find.text("Voir l'aperçu"));
      await h.tap(tester, find.text('Télécharger le PDF'));
      expect(h.lists.requests, hasLength(1));
    });
  });

  group('titulaire', () {
    testWidgets('choisi parmi les enseignants, puis relu', (tester) async {
      final h = ListsHarness();
      await h.pump(tester);
      await h.openClass(tester, '1ère primaire C');
      await h.tap(tester, find.text('Choisir un titulaire'));
      await tester.enterText(find.byType(TextField).last, 'lemba');
      await tester.pumpAndSettle();
      expect(find.text('KASONGO Mwamba'), findsNothing);
      await h.tap(tester, find.text('LÉMBA Alice'));
      await h.tap(tester, find.text('Enregistrer'));
      expect(h.lists.homerooms, [('p1-C', 't2')]);
      expect(find.text('Titulaire enregistré : LÉMBA Alice'), findsOneWidget);
    });

    testWidgets('retiré', (tester) async {
      final h = ListsHarness();
      await h.pump(tester);
      await h.openClass(tester, '1ère primaire A');
      await h.tap(tester, find.text('Changer le titulaire'));
      await h.tap(tester, find.text('Retirer le titulaire'));
      await h.tap(tester, find.text('Enregistrer'));
      expect(h.lists.homerooms, [('p1-A', null)]);
    });

    testWidgets('sans droit : le bouton reste et s’explique', (tester) async {
      final h = ListsHarness();
      await h.pump(tester, rights: kSecretary);
      await h.openClass(tester, '1ère primaire A');
      await h.tap(tester, find.text('Changer le titulaire'));
      expect(find.textContaining('à la direction'), findsOneWidget);
    });

    testWidgets('hors ligne : le bouton s’explique', (tester) async {
      final h = ListsHarness();
      await h.pump(tester, network: SyncStatus.offline);
      await h.openClass(tester, '1ère primaire A');
      await h.tap(tester, find.text('Changer le titulaire'));
      expect(find.textContaining('en ligne'), findsOneWidget);
    });
  });

  testAtReferenceFormats('accueil, recherche, classe, fiche et export', (
    tester,
    format,
  ) async {
    final name = '${format.size.width.toInt()}-${format.textScale}';
    final h = ListsHarness();
    await h.pump(tester, size: null);
    await h.shoot(tester, '$name-1-accueil');
    await tester.enterText(find.byType(TextField), 'kab');
    await tester.pumpAndSettle();
    await h.shoot(tester, '$name-2-recherche');
    await h.tap(tester, find.textContaining('KAB', findRichText: true).first);
    await h.shoot(tester, '$name-3-fiche');
    await h.tap(tester, find.text('Voir sa classe'));
    expect(find.byType(RosterGlow), findsOneWidget);
    await h.shoot(tester, '$name-4-eclat');
    await h.tap(tester, find.text('Retour aux classes'));
    await h.openClass(tester, '1ère primaire A');
    await h.shoot(tester, '$name-5-classe');
    await h.tap(tester, find.text('Télécharger').last);
    await h.shoot(tester, '$name-6-export');
  });
}
