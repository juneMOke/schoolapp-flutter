import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/resultats/presentation/widgets/states/resultats_results_error_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';

import '../../test_helpers/reference_formats.dart';
import 'bulletins_screen_harness.dart';

BulletinsPreparation incomplete() => const BulletinsPreparation(
  total: 11,
  complets: 8,
  bulletinsIncomplets: 3,
  elevesSansNote: 1,
  parCours: [
    PreparationCours(
      ligneBaremeId: 'fr',
      libelle: 'Français',
      colonne: PreparationColonne.journalier,
      eleves: 2,
    ),
  ],
  parEleve: [
    PreparationEleve(
      studentId: 'x',
      nom: 'KALEMA Richi',
      sansNote: false,
      cours: ['fr'],
    ),
  ],
);

void main() {
  late BulletinsScreenHarness h;

  setUp(() {
    h = BulletinsScreenHarness()..setUp();
  });

  tearDown(() => h.tearDown());

  testAtReferenceFormats('une étape scellée : bandeau, remise, liste', (
    tester,
    format,
  ) async {
    await h.pump(tester);
    // La dernière case scellée s'ouvre ; la classe et la case vont dans
    // l'adresse.
    expect(h.address['etape'], 'p2');
    expect(find.text('Bulletins · Classe 7e A · 2ème période'), findsOneWidget);
    expect(find.text('Bulletins scellés · 2ème période'), findsOneWidget);
    expect(find.text('Remis · 1'), findsOneWidget);
    expect(find.text('Visible par les parents · 2'), findsOneWidget);
    expect(find.text('Non remis · 10'), findsOneWidget);
    expect(find.textContaining('Prochaine étape à sceller'), findsOneWidget);
    expect(find.text('ELEVE1 Prénom'), findsOneWidget);
  });

  testAtReferenceFormats('la prochaine étape, incomplète : avant de sceller', (
    tester,
    format,
  ) async {
    h.repo.prep = Right(incomplete());
    await h.pump(
      tester,
      query: 'classe=11111111-1111-4111-8111-111111111111&etape=t1',
    );
    expect(find.text('Avant de sceller · 1er trimestre'), findsOneWidget);
    expect(find.text('Français · 2 élèves'), findsOneWidget);
    expect(find.text('1 élève sans aucune note'), findsOneWidget);
    expect(find.text('Sceller les bulletins · 1er trimestre'), findsOneWidget);
  });

  testWidgets('sceller : la case à cocher avant de confirmer', (tester) async {
    setTestWindow(tester, const Size(1440, 2400));
    h.repo.prep = Right(incomplete());
    await h.pump(tester);
    await tester.tap(find.text('Préparer le scellement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sceller les bulletins · 1er trimestre'));
    await tester.pumpAndSettle();
    expect(find.text('3 bulletins incomplets'), findsOneWidget);
    await tester.tap(find.text('Sceller les 11 bulletins'));
    await tester.pumpAndSettle();
    expect(h.repo.closed, isEmpty);
    await tester.tap(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sceller les 11 bulletins'));
    // La clôture tourne (le bouton aussi) : pas d'attente de repos.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(h.repo.closed.single.id, 't1');
  });

  testWidgets('une étape à venir ne se choisit pas', (tester) async {
    setTestWindow(tester, const Size(1440, 2400));
    await h.pump(tester);
    await tester.tap(find.text('P4'));
    await tester.pumpAndSettle();
    expect(h.address['etape'], 'p2');
  });

  testWidgets('cocher deux bulletins puis les marquer comme remis', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1440, 2400));
    await h.pump(tester, permissions: secretaryPerms);
    // La secrétaire remet ; elle ne scelle pas.
    expect(find.textContaining('Sceller les bulletins'), findsNothing);
    await tester.tap(
      find.bySemanticsLabel('Sélectionner le bulletin de ELEVE3'),
    );
    await tester.tap(
      find.bySemanticsLabel('Sélectionner le bulletin de ELEVE4'),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 sélectionnés'), findsOneWidget);
    await tester.tap(find.text('Marquer comme remis'));
    await tester.pumpAndSettle();
    expect(h.repo.delivered.single, ['b3', 'b4']);
    expect(find.text('2 bulletins marqués comme remis.'), findsOneWidget);
    expect(find.text('2 sélectionnés'), findsNothing);
  });

  testWidgets('sans le droit de remise : pas de bouton', (tester) async {
    setTestWindow(tester, const Size(1440, 2400));
    await h.pump(tester, permissions: const ['academics.result.read']);
    await tester.tap(
      find.bySemanticsLabel('Sélectionner le bulletin de ELEVE3'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Imprimer la sélection'), findsOneWidget);
    expect(find.text('Marquer comme remis'), findsNothing);
  });

  testWidgets('ouvrir un bulletin : sa page, l\'adresse, le retour', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1440, 2400));
    // Le PDF ne se dessine pas en test : l'échec suffit à voir la page.
    h.repo.document = const Left(NetworkFailure());
    await h.pump(tester);
    await tester.tap(find.text('ELEVE3 Prénom'));
    await tester.pumpAndSettle();
    expect(h.address['apercu'], 'b3');
    await tester.tap(find.text('Voir le bulletin'));
    await tester.pumpAndSettle();
    expect(h.address['eleve'], 'b3');
    expect(h.address.containsKey('apercu'), isFalse);
    expect(find.text('3 / 11'), findsOneWidget);
    // L'échec passe par l'état d'erreur partagé (réseau : « Réessayer »).
    expect(find.byType(ResultatsResultsErrorState), findsOneWidget);
    await tester.tap(find.byTooltip('Bulletin suivant'));
    await tester.pumpAndSettle();
    expect(h.address['eleve'], 'b4');
    await tester.tap(find.text('Bulletins · Classe 7e A'));
    await tester.pumpAndSettle();
    expect(h.address.containsKey('eleve'), isFalse);
    expect(find.text('Bulletins scellés · 2ème période'), findsOneWidget);
  });

  testWidgets('l\'adresse rouvre un bulletin', (tester) async {
    setTestWindow(tester, const Size(1440, 2400));
    h.repo.document = const Left(NetworkFailure());
    await h.pump(
      tester,
      query: 'classe=11111111-1111-4111-8111-111111111111&etape=p2&eleve=b5',
    );
    expect(find.text('5 / 11'), findsOneWidget);
  });

  testWidgets('une classe sans découpage de l\'année', (tester) async {
    await h.tearDown();
    h = BulletinsScreenHarness()..setUp(annee: const []);
    setTestWindow(tester, const Size(1440, 2400));
    await h.pump(tester);
    expect(find.text('Aucune étape ni période'), findsOneWidget);
  });

  testWidgets('l\'aperçu : les cours, le voisin, la remise, Échap', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1440, 1200));
    await h.pump(tester);
    await tester.tap(find.text('ELEVE1 Prénom'));
    await tester.pumpAndSettle();
    expect(find.text('Ce que dit le bulletin'), findsOneWidget);
    expect(find.text('Mathématiques'), findsOneWidget);
    // Remis avant-hier : la remise ne s'annule plus.
    expect(find.text('Marquer comme remis'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(h.address['apercu'], 'b2');
    expect(h.repo.coursAsked, ['b1', 'b2']);
    await tester.tap(find.text('Marquer comme remis'));
    await tester.pumpAndSettle();
    expect(h.repo.delivered.single, ['b2']);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Ce que dit le bulletin'), findsNothing);
    expect(h.address.containsKey('apercu'), isFalse);
    expect(find.text('Bulletins scellés · 2ème période'), findsOneWidget);
  });

  testWidgets('l\'adresse rouvre un aperçu', (tester) async {
    setTestWindow(tester, const Size(1440, 1200));
    await h.pump(
      tester,
      query: 'classe=11111111-1111-4111-8111-111111111111&etape=p2&apercu=b5',
    );
    expect(find.text('Ce que dit le bulletin'), findsOneWidget);
    expect(h.address['apercu'], 'b5');
  });

  testAtReferenceFormats('l\'aperçu tient à tous les formats', (
    tester,
    format,
  ) async {
    await h.pump(
      tester,
      query: 'classe=11111111-1111-4111-8111-111111111111&etape=p2&apercu=b2',
    );
    expect(find.text('Voir le bulletin'), findsOneWidget);
  });

  testWidgets('sceller sans examen : le cours est nommé, puis déclaré', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1440, 2400));
    h.repo.launch = const Left(
      ApiValidationFailure(
        code: ApiErrorCode.businessRule,
        detailCode: 'EXAM_REQUIRED',
        details: {
          'cours': [
            {
              'coursId': 'geo',
              'libelle': 'Géographie',
              'periodeScolaireId': 't1',
            },
          ],
        },
      ),
    );
    await h.pump(tester);
    await tester.tap(find.text('Préparer le scellement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sceller les bulletins · 1er trimestre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sceller les 8 bulletins'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Géographie'), findsWidgets);
    expect(find.textContaining('Personne n\'a de note d\'examen'), findsOne);
    await tester.tap(find.text('Sans examen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Déclarer sans examen'));
    await tester.pumpAndSettle();
    expect(h.repo.declared.single.$1, 'geo');
    // Plus rien ne manque : le refus s'efface, la préparation se relit.
    expect(
      find.textContaining('Personne n\'a de note d\'examen'),
      findsNothing,
    );
  });
}
