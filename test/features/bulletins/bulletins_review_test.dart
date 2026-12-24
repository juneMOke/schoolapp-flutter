import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_wire.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_remise_resultat.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_document_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';
import 'package:school_app_flutter/features/resultats/domain/usecases/get_periodes_scolaires_usecase.dart';

import '../../test_helpers/reference_formats.dart';
import '../class_results/fixtures/class_results_rich.dart';
import 'bulletins_fakes.dart';
import 'bulletins_screen_harness.dart';

/// Les défauts trouvés par la revue adversariale de la page Bulletins v2.
List<PeriodeScolaire> _year({
  Scellement p1 = Scellement.complet,
  int? p2Missing,
}) => [
  PeriodeScolaire(
    id: 't1',
    ordre: 1,
    decoupage: Decoupage.trimestre,
    statut: StatutPeriode.ouverte,
    sousPeriodes: [
      SousPeriodeResume(
        id: 'p1',
        ordre: 1,
        statut: StatutPeriode.ouverte,
        scellement: p1,
        bulletinsScelles: 8,
      ),
      SousPeriodeResume(
        id: 'p2',
        ordre: 2,
        statut: StatutPeriode.ouverte,
        bulletinsIncomplets: p2Missing,
      ),
    ],
  ),
];

const _class = 'classe=11111111-1111-4111-8111-111111111111';

void main() {
  const cible = BulletinCible(classroomId: 'c1', id: 'p1', etape: true);

  group('la page', () {
    late BulletinsScreenHarness h;

    Future<void> open(
      WidgetTester tester, {
      List<PeriodeScolaire>? annee,
      String query = '',
      void Function()? given,
    }) async {
      h = BulletinsScreenHarness()..setUp(annee: annee);
      addTearDown(h.tearDown);
      setTestWindow(tester, const Size(1440, 2400));
      given?.call();
      await h.pump(tester, query: query);
    }

    testWidgets('une étape scellée en partie se reprend', (tester) async {
      await open(
        tester,
        annee: _year(p1: Scellement.partiel, p2Missing: 0),
        given: () => h.repo.prep = const Right(
          BulletinsPreparation(
            total: 3,
            complets: 3,
            bulletinsIncomplets: 0,
            elevesSansNote: 0,
          ),
        ),
      );
      expect(
        find.text('3 élèves n\'ont pas encore leur bulletin.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Reprendre le scellement'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sceller les 3 bulletins'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(h.repo.closed.single.id, 'p1');
    });

    testWidgets('sans préparation lue, personne n\'est dit complet', (
      tester,
    ) async {
      await open(
        tester,
        query: '$_class&etape=t1',
        given: () => h.repo.prep = const Left(NetworkFailure()),
      );
      expect(find.text('Complet'), findsNothing);
      expect(find.text('Provisoire'), findsWidgets);
      expect(find.text('Incomplets 0'), findsNothing);
    });

    testWidgets('la prochaine étape n\'a pas commencé : elle le dit', (
      tester,
    ) async {
      await open(tester, annee: _year(), query: '$_class&etape=p2');
      expect(find.textContaining('n\'a pas encore commencé'), findsOneWidget);
      expect(find.textContaining('Sceller les bulletins'), findsNothing);
      await tester.tap(find.text('P1'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(
          'Elle n\'a pas encore commencé.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text('Préparer le scellement'), findsNothing);
    });

    testWidgets('un refus de remise se lit dans l\'aperçu, pour cet élève', (
      tester,
    ) async {
      await open(
        tester,
        query: '$_class&etape=p2&apercu=b2',
        given: () => h.repo.remise = const Right(
          RemiseResultat([
            RemiseLigne(bulletinId: 'b2', statut: RemiseLigneStatut.rejected),
          ]),
        ),
      );
      final refus = find.descendant(
        of: find.byType(Dialog),
        matching: find.textContaining('n\'est plus scellé'),
      );
      await tester.tap(find.text('Marquer comme remis'));
      await tester.pumpAndSettle();
      expect(
        refus.evaluate().isNotEmpty ||
            find.textContaining('n\'est plus scellé').evaluate().length > 1,
        isTrue,
      );
      final before = find
          .textContaining('n\'est plus scellé')
          .evaluate()
          .length;
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('n\'est plus scellé').evaluate().length,
        before - 1,
      );
    });

    testWidgets('l\'adresse d\'un élève retrouve son bulletin scellé', (
      tester,
    ) async {
      await open(tester, query: '$_class&etape=p2&apercu=${studentIdOf(5)}');
      expect(find.text('Ce que dit le bulletin'), findsOneWidget);
      expect(h.address['apercu'], 'b5');
    });

    testWidgets('Ctrl+P imprime le bulletin ouvert, pas la classe', (
      tester,
    ) async {
      await open(
        tester,
        query: '$_class&etape=p2&eleve=b5',
        given: () => h.repo.document = const Left(NetworkFailure()),
      );
      h.repo.opened.clear();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(h.repo.opened, ['b5']);
    });
  });

  test(
    'quitter la classe pendant le lancement : rien sous la suivante',
    () async {
      final repo = FakeBulletinsRepository()..launchGate = Completer();
      final cubit = ClotureCubit(repo);
      final launched = cubit.cloturer(cible);
      cubit.dismiss();
      expect(cubit.state.status, ClotureStatus.idle);
      repo.launchGate!.complete();
      await launched;
      expect(cubit.state.status, ClotureStatus.idle);
      await cubit.close();
    },
  );

  group('BulletinsCubit', () {
    test('une étape choisie pendant une relecture est gardée', () async {
      final periodes = FakeResultatsRepository(Right(trimestres()));
      final cubit = BulletinsCubit(
        GetPeriodesScolairesUseCase(periodes),
        FakeBulletinsRepository(),
      );
      await cubit.open('c1', selectedId: 'p1');
      periodes.gate = Completer();
      final reload = cubit.reload();
      await cubit.select('p2');
      periodes.gate!.complete();
      await reload;
      expect(cubit.state.selectedId, 'p2');
      await cubit.close();
    });

    test('un premier chargement raté garde l\'étape de l\'adresse', () async {
      final periodes = FakeResultatsRepository(const Left(NetworkFailure()));
      final cubit = BulletinsCubit(
        GetPeriodesScolairesUseCase(periodes),
        FakeBulletinsRepository(),
      );
      await cubit.open('c1', selectedId: 'p1');
      periodes.periodes = Right(trimestres());
      await cubit.reload();
      expect(cubit.state.selectedId, 'p1');
      await cubit.close();
    });
  });

  test('document : une réponse en retard et une pièce remplacée', () async {
    final repo = FakeBulletinsRepository();
    final cubit = BulletinDocumentCubit(repo, MockClassResultsRepository());
    BulletinRow row(String doc) => BulletinRow(
      key: 'b1',
      nom: 'KALEMA',
      studentId: 's1',
      bulletin: BulletinScelle(
        id: 'b1',
        nom: 'KALEMA',
        editiqueDocumentId: doc,
      ),
    );
    Future<void> open(BulletinRow r, String key) =>
        cubit.open(r, cible: cible, cibleKey: key);
    await open(row('d1'), 'P1');
    expect(cubit.covers(row('d1'), 'P1'), isTrue);
    expect(cubit.covers(row('d2'), 'P1'), isFalse);
    expect(cubit.covers(row('d1'), 'P2'), isFalse);
    await open(row('d1'), 'P1');
    expect(repo.opened, hasLength(1));
    await open(row('d2'), 'P1');
    expect(repo.opened, hasLength(2));
    // L'ancienne demande répond après la nouvelle : elle est jetée.
    repo.pdfGates['b1'] = Completer();
    repo.document = const Left(NetworkFailure());
    final late = open(row('d3'), 'P1');
    cubit.forget();
    repo.pdfGates['b1']!.complete();
    await late;
    expect(cubit.state.status, BulletinDocumentStatus.idle);
    await cubit.close();
  });

  test('préparation : cases, cours distincts et annonce du serveur', () {
    final p = BulletinsWire.preparation({
      'total': 11,
      'complets': 9,
      'bulletinsIncomplets': 2,
      'elevesSansNote': 0,
      'bulletinsANumeroter': 4,
      'notesAZero': 3,
      'examensManquants': [
        {'coursId': 'geo', 'libelle': 'Géographie', 'periodeScolaireId': 't1'},
      ],
      'parCours': [
        for (final c in ['JOURNALIER', 'EVAL_ETAPE'])
          {
            'ligneBaremeId': 'fr',
            'libelle': 'Français',
            'colonne': c,
            'eleves': 1,
          },
      ],
      'parEleve': [
        {
          'studentId': 's1',
          'nom': 'KALEMA',
          'sansNote': false,
          'cours': [
            {'ligneBaremeId': 'fr', 'colonne': 'JOURNALIER'},
            {'ligneBaremeId': 'fr', 'colonne': 'EVAL_ETAPE'},
          ],
        },
      ],
    });
    expect(p.parEleve.single.cases, 2);
    expect(p.parEleve.single.cours, ['fr']);
    expect(p.coursIncomplets, 1);
    expect(p.numerotes, 4);
    expect(p.notesAZero, 3);
    expect(p.examensManquants, const [
      BulletinExamenManquant(
        coursId: 'geo',
        libelle: 'Géographie',
        periodeScolaireId: 't1',
      ),
    ]);
  });
}
