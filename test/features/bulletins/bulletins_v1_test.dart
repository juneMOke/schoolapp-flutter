import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_wire.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_edition.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_remise_resultat.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_view_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/resultats/data/models/periode_scolaire_model.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_closure_wire.dart';

import '../class_results/fixtures/class_results_rich.dart';
import 'bulletins_fakes.dart';

void main() {
  group('lecture des réponses v1', () {
    test('liste : remise, publication, rectificatif et pièce remplacée', () {
      final list = BulletinsWire.bulletins([
        {
          'id': 'b1',
          'studentId': 's1',
          'eleve': {'nom': 'Kalema'},
          'numeroBulletin': 'ETL-BU-2627-008241',
          'editiqueDocumentId': 'd2',
          'remisLe': '2027-04-10',
          'publieLe': '2027-04-09T08:00:00Z',
          'rectificatif': 1,
          'remplace': {
            'rectificatif': null,
            'scelleLe': '2027-04-09T07:00:00Z',
            'documentId': 'd1',
          },
        },
        {
          'id': 'b2',
          'eleve': {'nom': 'Sumbu'},
          'numeroBulletin': 'ETL-BU-2627-008242',
          'editiqueDocumentId': 'd3',
          'publieLe': '2027-04-09T08:00:00Z',
        },
        {
          'id': 'b3',
          'eleve': {'nom': 'Bego'},
          'numeroBulletin': 'ETL-BU-2627-008243',
          'editiqueDocumentId': 'd4',
        },
      ]);
      expect(list[0].studentId, 's1');
      expect(list[0].numeroImprime, 'ETL-BU-2627-008241-R1');
      expect(list[0].remisLe, DateTime(2027, 4, 10));
      expect(list[0].remplace?.documentId, 'd1');
      // Remis et publié compte « Remis » (contrat §1.1).
      expect(list[0].remise, BulletinRemise.remis);
      expect(list[1].remise, BulletinRemise.envoye);
      expect(list[2].remise, BulletinRemise.nonRemis);
      expect(list[2].numeroImprime, 'ETL-BU-2627-008243');
    });

    test('préparation : cours, colonnes, élèves sans note', () {
      final p = BulletinsWire.preparation({
        'total': 11,
        'complets': 8,
        'bulletinsIncomplets': 3,
        'elevesSansNote': 1,
        'examen': false,
        'parCours': [
          {
            'ligneBaremeId': 'fr',
            'libelle': 'Français',
            'colonne': 'JOURNALIER',
            'eleves': 3,
          },
          {
            'ligneBaremeId': 'geo',
            'libelle': 'Géographie',
            'colonne': 'EXAMEN',
            'eleves': 10,
          },
        ],
        'parEleve': [
          {
            'studentId': 's1',
            'nom': 'KALEMA Richi',
            'sansNote': false,
            'cours': [
              {'ligneBaremeId': 'fr', 'colonne': 'JOURNALIER'},
            ],
          },
          {'studentId': 's2', 'nom': 'SUMBU', 'sansNote': true, 'cours': []},
        ],
      });
      expect(p.complets, 8);
      expect(p.parCours[1].colonne, PreparationColonne.examen);
      expect(p.libelleDe('fr'), 'Français');
      expect(p.eleve('s2')?.sansNote, isTrue);
      expect(p.eleve('s1')?.cours, ['fr']);
    });

    test('remise : une issue par ligne, codes lus', () {
      final r = BulletinsWire.remises({
        'remisLe': '2027-04-10',
        'resultats': [
          {'bulletinId': 'a', 'statut': 'APPLIED', 'remisLe': '2027-04-10'},
          {'bulletinId': 'b', 'statut': 'ALREADY_DELIVERED'},
          {'bulletinId': 'c', 'statut': 'REJECTED', 'code': 'NOT_SEALED'},
          {
            'bulletinId': 'd',
            'statut': 'REJECTED',
            'code': 'REMISE_NOT_TODAY',
            'remisLe': '2027-04-09',
          },
        ],
      });
      expect(r.appliquees, 1);
      expect(r.lignes[1].statut, RemiseLigneStatut.alreadyDelivered);
      expect(r.lignes[3].statut, RemiseLigneStatut.notToday);
      expect(r.refusees, 2);
    });

    test('éditions : statut, numéro imprimé, empreinte en minuscules', () {
      final e = BulletinsWire.editions([
        {
          'documentId': 'd2',
          'numero': 'ETL-BU-2627-008241',
          'rectificatif': 1,
          'statut': 'EN_VIGUEUR',
          'empreinte': 'ABC',
        },
        {
          'documentId': 'd1',
          'numero': 'ETL-BU-2627-008241',
          'statut': 'REMPLACEE',
          'motif': 'Note corrigée',
        },
      ]);
      expect(e.first.numeroImprime, 'ETL-BU-2627-008241-R1');
      expect(e.first.empreinte, 'abc');
      expect(e.last.statut, BulletinEditionStatut.remplacee);
      expect(e.last.numeroImprime, 'ETL-BU-2627-008241');
    });
  });

  group('les cases de la v1', () {
    test('état, prochaine, à venir, clé de Résultats par classe', () {
      final unites = BulletinUnite.of(trimestres());
      expect(unites.map((u) => u.id), ['p1', 'p2', 't1', 'p3', 'p4', 't2']);
      final byId = {for (final u in unites) u.id: u};
      expect(byId['p1']!.etat, BulletinUniteEtat.scellee);
      expect(byId['p1']!.scelleLe, DateTime(2026, 10, 30));
      expect(byId['t1']!.etat, BulletinUniteEtat.prete);
      expect(byId['t1']!.examen, isTrue);
      expect(byId['p3']!.etat, BulletinUniteEtat.incomplete);
      expect(byId['p4']!.etat, BulletinUniteEtat.aVenir);
      expect(byId['t2']!.etat, BulletinUniteEtat.aVenir);
      expect(unites.prochaine?.id, 't1');
      expect(unites.choisissable(byId['p3']!), isTrue);
      expect(unites.choisissable(byId['p4']!), isFalse);
      expect(byId['p3']!.cibleKey, 'TRIMESTER:SOUS_PERIODE:3');
      expect(byId['t1']!.cibleKey, 'TRIMESTER:PERIODE:1');
      // Ouvre sur la dernière case scellée.
      expect(unites.parDefaut?.id, 'p2');
    });
  });

  group('les lignes de la liste', () {
    test('scellées : par place, non classés par nom à la fin ; filtres', () {
      final rows = BulletinsRows.scelles([
        bulletin('3', nom: 'ZOLA'),
        bulletin('2', rang: 2),
        bulletin('1', rang: 1),
        bulletin('4', nom: 'AMANI'),
      ], null);
      expect(rows.map((r) => r.key), ['1', '2', '4', '3']);
      expect(rows.where((r) => r.classe).length, 2);
      expect(
        BulletinsRows.filter(rows, BulletinsFilter.nonRemis),
        hasLength(4),
      );
      expect(
        BulletinsRows.filter(rows, BulletinsFilter.remisOuEnvoyes),
        isEmpty,
      );
    });

    test('provisoires : places de Résultats par classe, ce qui manque', () {
      final results = richClassResults();
      final rows = BulletinsRows.provisoires(
        results,
        BulletinsPreparation(
          total: 11,
          complets: 9,
          bulletinsIncomplets: 2,
          elevesSansNote: 1,
          parEleve: [
            PreparationEleve(
              studentId: studentIdOf(2),
              nom: 'X',
              sansNote: false,
              cours: const ['fr', 'geo'],
            ),
            PreparationEleve(
              studentId: studentIdOf(11),
              nom: 'Y',
              sansNote: true,
              cours: const [],
            ),
          ],
        ),
      );
      expect(rows, hasLength(11));
      expect(rows.first.place, 1);
      expect(rows.last.classe, isFalse);
      final incomplets = BulletinsRows.filter(rows, BulletinsFilter.incomplets);
      expect(incomplets.map((r) => r.studentId), [
        studentIdOf(2),
        studentIdOf(11),
      ]);
      expect(incomplets.first.manquantes, 2);
      expect(incomplets.last.aucuneNote, isTrue);
    });
  });

  group('lecture des étapes et de la réouverture', () {
    test('période : incomplets, sans note, date de scellement', () {
      final model = PeriodeScolaireModel.fromJson(const {
        'id': 'p1',
        'numero': 1,
        'libelle': '1ère période',
        'scellement': 'SCELLE',
        'bulletinsScelles': 11,
        'bulletinsIncomplets': 0,
        'elevesSansNote': 2,
        'scelleLe': '2026-10-30T08:15:00Z',
      });
      expect(model.bulletinsIncomplets, 0);
      expect(model.elevesSansNote, 2);
      expect(model.scelleLe, DateTime.utc(2026, 10, 30, 8, 15).toLocal());
    });

    test('réouverture : bulletins remis', () {
      final line = ResultsClosureWire.line({
        'cibleKey': 'TRIMESTRE:PERIODE:1',
        'rouvrable': {
          'cibleKey': 'TRIMESTRE:PERIODE:1',
          'code': 'P1',
          'possible': true,
          'bulletinsRemis': 7,
        },
      });
      expect(line.rouvrable?.bulletinsRemis, 7);
    });
  });

  group('BulletinsRemiseCubit', () {
    test('découpe par 100, compte appliquées et refusées', () async {
      final repo = FakeBulletinsRepository();
      final cubit = BulletinsRemiseCubit(repo);
      final ids = [for (var i = 0; i < 230; i++) 'b$i'];
      await cubit.remettre(ids);
      expect(repo.delivered.map((b) => b.length), [100, 100, 30]);
      expect(cubit.state.serial, 1);
      expect(cubit.state.resultat?.appliquees, 230);
      expect(cubit.state.busy, isNull);
      await cubit.close();
    });

    test('un échec garde ce qui est passé et le dit', () async {
      final repo = FakeBulletinsRepository()
        ..remise = const Left(NetworkFailure());
      final cubit = BulletinsRemiseCubit(repo);
      await cubit.annuler(['a']);
      expect(repo.undone, [
        ['a'],
      ]);
      expect(cubit.state.error, ResultatsErrorType.network);
      expect(cubit.state.geste, RemiseGeste.annuler);
      await cubit.close();
    });
  });

  group('BulletinsViewCubit', () {
    test('sélection, tout cocher, remise à zéro', () async {
      final cubit = BulletinsViewCubit();
      cubit.toggle('a');
      cubit.toggleAll(['a', 'b']);
      expect(cubit.state.selected, {'a', 'b'});
      cubit.toggleAll(['a', 'b']);
      expect(cubit.state.selected, isEmpty);
      cubit.toggle('a');
      // Un autre filtre vide la sélection : rien de caché n'est touché.
      cubit.filter(BulletinsFilter.nonRemis);
      expect(cubit.state.selected, isEmpty);
      expect(cubit.state.filter, BulletinsFilter.nonRemis);
      cubit.reset();
      expect(cubit.state.filter, BulletinsFilter.tous);
      await cubit.close();
    });
  });

  group('BulletinsCibleCubit', () {
    late MockClassResultsRepository results;

    setUp(() {
      results = MockClassResultsRepository();
      when(
        () => results.classResults(
          academicYearId: any(named: 'academicYearId'),
          classroomId: any(named: 'classroomId'),
          cibleKey: any(named: 'cibleKey'),
        ),
      ).thenAnswer((_) async => Right(richClassResults()));
    });

    test('case non scellée : résultats et préparation', () async {
      final repo = FakeBulletinsRepository();
      final cubit = BulletinsCibleCubit(repo, results);
      final p3 = BulletinUnite.of(trimestres()).firstWhere((u) => u.id == 'p3');
      await cubit.load((academicYearId: 'ay', classroomId: 'c', unite: p3));
      expect(cubit.state.results, isNotNull);
      expect(cubit.state.preparation?.total, 8);
      expect(repo.prepared.single.id, 'p3');
      verify(
        () => results.classResults(
          academicYearId: 'ay',
          classroomId: 'c',
          cibleKey: 'TRIMESTER:SOUS_PERIODE:3',
        ),
      ).called(1);
      await cubit.close();
    });

    test(
      'case scellée : pas de préparation ; échec des résultats lu',
      () async {
        when(
          () => results.classResults(
            academicYearId: any(named: 'academicYearId'),
            classroomId: any(named: 'classroomId'),
            cibleKey: any(named: 'cibleKey'),
          ),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        final repo = FakeBulletinsRepository();
        final cubit = BulletinsCibleCubit(repo, results);
        final p1 = BulletinUnite.of(trimestres()).first;
        await cubit.load((academicYearId: 'ay', classroomId: 'c', unite: p1));
        expect(repo.prepared, isEmpty);
        expect(cubit.state.resultsStatus, BulletinsCibleStatus.failure);
        expect(cubit.state.resultsError, ResultatsErrorType.network);
        await cubit.close();
      },
    );

    test('422 NO_COURSE : un refus métier, pas une panne', () async {
      when(
        () => results.classResults(
          academicYearId: any(named: 'academicYearId'),
          classroomId: any(named: 'classroomId'),
          cibleKey: any(named: 'cibleKey'),
        ),
      ).thenAnswer(
        (_) async => const Left(
          ApiValidationFailure(
            code: ApiErrorCode.businessRule,
            detailCode: BulletinsCibleCubit.noCourseCode,
          ),
        ),
      );
      final cubit = BulletinsCibleCubit(FakeBulletinsRepository(), results);
      final p3 = BulletinUnite.of(trimestres()).firstWhere((u) => u.id == 'p3');
      await cubit.load((academicYearId: 'ay', classroomId: 'c', unite: p3));
      expect(cubit.state.resultsStatus, BulletinsCibleStatus.failure);
      expect(cubit.state.noCourse, isTrue);
      await cubit.close();
    });
  });

  test('un bulletin scellé sans remise : non remis', () {
    expect(bulletin('1').remise, BulletinRemise.nonRemis);
    expect(
      BulletinScelle(id: 'x', nom: 'A', remisLe: DateTime(2027)).remise,
      BulletinRemise.remis,
    );
  });
}
