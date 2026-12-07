import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_wire.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_result.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/resultats/data/models/periode_scolaire_model.dart';
import 'package:school_app_flutter/features/resultats/domain/usecases/get_periodes_scolaires_usecase.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

import 'bulletins_fakes.dart';

void main() {
  group('lecture des réponses', () {
    test('liste filtrée : noms, rang nul, scellé par editiqueDocumentId', () {
      final list = BulletinsWire.bulletins([
        {
          'id': 'b1',
          'statut': 'BROUILLON',
          'rang': 1,
          'pourcentage': 67.9,
          'numeroBulletin': 'CPL-BU-2627-000001',
          'editiqueDocumentId': 'doc-1',
          'scelleLe': '2026-12-06T09:30:00Z',
          'decision': 'PASSE',
          'eleve': {'nom': 'Babiene', 'postNom': null, 'prenom': 'Marie'},
        },
        {
          'id': 'b2',
          'rang': null,
          'pourcentage': 0,
          'eleve': {'nom': 'X'},
        },
        {'nom': 'sans id'},
      ]);
      expect(list, hasLength(2));
      expect(list.first.scelle, isTrue);
      expect(list.first.nom, 'Babiene');
      expect(list.first.postNom, isNull);
      expect(list.first.scelleLe, isNotNull);
      expect(list.last.scelle, isFalse);
      expect(list.last.classe, isFalse);
    });

    test(
      'liste paginée ({content: [...]}) acceptée, objet illisible refusé',
      () {
        expect(
          BulletinsWire.bulletins({
            'content': [
              {'id': 'b1'},
            ],
          }),
          hasLength(1),
        );
        expect(() => BulletinsWire.bulletins('x'), throwsFormatException);
      },
    );

    test('clôture : comptes en nombres ou en listes, numéros', () {
      final r = BulletinsWire.cloture({
        'terminal': false,
        'emis': 3,
        'ignores': ['a'],
        'numeros': ['N1', 'N2', 'N3'],
      });
      expect(
        r,
        const ClotureResult(
          terminal: false,
          emis: 3,
          ignores: 1,
          numeros: ['N1', 'N2', 'N3'],
        ),
      );
    });

    test('périodes : scellement et bulletinsScelles lus, absents = aucun', () {
      final p = PeriodeScolaireModel.fromJson(const {
        'periodeScolaireId': 'p1',
        'ordre': 1,
        'uniteBulletin': 'ETAPE',
        'scellement': 'PARTIEL',
        'bulletinsScelles': 4,
        'sousPeriodes': [
          {
            'sousPeriodeId': 'e1',
            'ordre': 1,
            'scellement': 'COMPLET',
            'bulletinsScelles': 8,
          },
          {'sousPeriodeId': 'e2', 'ordre': 2},
        ],
      }).toEntity();
      expect(p.scellement, Scellement.partiel);
      expect(p.bulletinsScelles, 4);
      expect(p.sousPeriodes.first.scellement, Scellement.complet);
      expect(p.sousPeriodes.first.bulletinsScelles, 8);
      expect(p.sousPeriodes.last.scellement, Scellement.aucun);
    });

    test('la cible nomme le bon paramètre', () {
      expect(
        const BulletinCible(classroomId: 'c', id: 'e1', etape: true).toQuery(),
        {'classroomId': 'c', 'sousPeriodeId': 'e1'},
      );
      expect(
        const BulletinCible(classroomId: 'c', id: 's1', etape: false).toQuery(),
        {'classroomId': 'c', 'periodeScolaireId': 's1'},
      );
    });
  });

  group('les cases et ce qui se clôture', () {
    test('par étape : à plat, dans l\'ordre des périodes puis des étapes', () {
      final unites = BulletinUnite.of(cplPeriodes());
      expect(unites.map((u) => u.id), ['e1', 'e2', 'e3', 'e4']);
      expect(unites.map((u) => u.numero), [1, 2, 3, 4]);
      expect(unites.every((u) => u.etape), isTrue);
    });

    test('une étape partielle compte pour l\'ordre ; elle se reprend', () {
      final unites = BulletinUnite.of(cplPeriodes());
      expect(unites.prochaine?.id, 'e3');
      // Choisie, la partielle propose la reprise ; ailleurs, la prochaine.
      expect(unites.aCloturer('e2')?.id, 'e2');
      expect(unites.aCloturer('e1')?.id, 'e3');
      expect(unites.aCloturer('e4')?.id, 'e3');
      expect(unites.parDefaut?.id, 'e2');
    });

    test('toutes les étapes scellées : plus rien à clôturer', () {
      final unites =
          BulletinUnite.of(
                cplPeriodes(e2: Scellement.complet, e3: Scellement.complet),
              )
              .map(
                (u) => u.id == 'e4'
                    ? const BulletinUnite(
                        id: 'e4',
                        etape: true,
                        numero: 4,
                        scellement: Scellement.complet,
                      )
                    : u,
              )
              .toList();
      expect(unites.prochaine, isNull);
      expect(unites.aCloturer('e4'), isNull);
    });

    test('par période : dans l\'ordre aussi, la prochaine seulement', () {
      final unites = BulletinUnite.of(semestres());
      expect(unites.parEtape, isFalse);
      expect(unites.map((u) => u.libelle), ['Semestre 1', 'Semestre 2']);
      expect(unites.prochaine?.id, 's2');
      // S2 choisie ou non, c'est elle qui se clôture : S1 est déjà scellée.
      expect(unites.aCloturer('s2')?.id, 's2');
      expect(unites.aCloturer('s1')?.id, 's2');
      expect(unites.parDefaut?.id, 's1');
    });

    test('par période : S2 attend S1 tant que S1 n\'a aucune pièce', () {
      final unites = BulletinUnite.of(semestres(s1: Scellement.aucun));
      expect(unites.prochaine?.id, 's1');
      expect(unites.aCloturer('s2')?.id, 's1');
    });
  });

  group('BulletinsCubit', () {
    late FakeResultatsRepository resultats;
    late FakeBulletinsRepository repo;
    late BulletinsCubit cubit;

    setUp(() {
      resultats = FakeResultatsRepository(Right(cplPeriodes()));
      repo = FakeBulletinsRepository(
        list: Right([
          bulletin('3'),
          bulletin('2', rang: 2),
          bulletin('9', scelle: false, rang: 1),
          bulletin('1', rang: 1, nom: 'BABIENE'),
          bulletin('4', nom: 'BEGO'),
        ]),
      );
      cubit = BulletinsCubit(GetPeriodesScolairesUseCase(resultats), repo);
    });

    tearDown(() => cubit.close());

    test(
      'ouvre sur la dernière étape scellée, liste les seuls scellés par place',
      () async {
        await cubit.open('c');
        expect(cubit.state.status, BulletinsStatus.ready);
        expect(cubit.state.selectedId, 'e2');
        expect(repo.listed.single.toQuery(), {
          'classroomId': 'c',
          'sousPeriodeId': 'e2',
        });
        expect(cubit.state.bulletins.map((b) => b.id), ['1', '2', '4', '3']);
      },
    );

    test('l\'étape de l\'adresse prime ; une étape inconnue retombe', () async {
      await cubit.open('c', selectedId: 'e4');
      expect(cubit.state.selectedId, 'e4');
      await cubit.open('c', selectedId: 'zz');
      expect(cubit.state.selectedId, 'e2');
    });

    test('choisir une étape relit sa liste ; reload garde le choix', () async {
      await cubit.open('c');
      await cubit.select('e1');
      expect(repo.listed.last.id, 'e1');
      await cubit.reload();
      expect(cubit.state.selectedId, 'e1');
      expect(resultats.calls, 2);
    });

    test(
      'un échec des périodes donne l\'erreur ; de la liste, l\'erreur de liste',
      () async {
        resultats.periodes = const Left(NetworkFailure());
        await cubit.open('c');
        expect(cubit.state.status, BulletinsStatus.failure);
        expect(cubit.state.errorType, ResultatsErrorType.network);

        resultats.periodes = Right(cplPeriodes());
        repo.list = const Left(UnauthorizedFailure());
        await cubit.reload();
        expect(cubit.state.status, BulletinsStatus.ready);
        expect(cubit.state.listStatus, BulletinsStatus.failure);
        expect(cubit.state.listErrorType, ResultatsErrorType.forbidden);
      },
    );
  });

  group('ClotureCubit', () {
    const cible = BulletinCible(classroomId: 'c', id: 'e3', etape: true);

    Future<ClotureState> run(FakeBulletinsRepository repo) async {
      final cubit = ClotureCubit(repo);
      await cubit.cloturer(cible);
      final state = cubit.state;
      await cubit.close();
      return state;
    }

    test('succès : le résultat est gardé', () async {
      final state = await run(
        FakeBulletinsRepository(
          cloture: const Right(
            ClotureResult(
              terminal: false,
              emis: 8,
              ignores: 0,
              numeros: ['A', 'B'],
            ),
          ),
        ),
      );
      expect(state.status, ClotureStatus.done);
      expect(state.result?.emis, 8);
    });

    test('chaque refus a sa raison', () async {
      Future<ClotureFailure?> kind(Failure f) async =>
          (await run(FakeBulletinsRepository(cloture: Left(f)))).failure;
      expect(
        await kind(
          const ApiValidationFailure(
            code: ApiErrorCode.businessRule,
            detailCode: 'STAGE_PREVIOUS_OPEN',
          ),
        ),
        ClotureFailure.previousOpen,
      );
      expect(await kind(const ConflictFailure()), ClotureFailure.inProgress);
      expect(await kind(const NetworkFailure()), ClotureFailure.uncertain);
      expect(await kind(const ServerFailure('504')), ClotureFailure.uncertain);
      expect(await kind(const UnauthorizedFailure()), ClotureFailure.forbidden);
      expect(
        await kind(
          const ApiValidationFailure(
            code: ApiErrorCode.businessRule,
            detailCode: 'GRID_NOT_ASSIGNED',
          ),
        ),
        ClotureFailure.refused,
      );
    });

    test('un second appel pendant le premier est ignoré', () async {
      final repo = FakeBulletinsRepository();
      final cubit = ClotureCubit(repo);
      unawaited(cubit.cloturer(cible));
      await cubit.cloturer(cible);
      expect(repo.closed, hasLength(1));
      await cubit.close();
    });
  });

  group('BulletinPrintCubit', () {
    test(
      'un PDF reçu change le compteur ; NO_SEALED_BULLETIN est signalé',
      () async {
        final repo = FakeBulletinsRepository();
        final cubit = BulletinPrintCubit(repo);
        await cubit.request(const BulletinPrintRequest.eleve('b1'));
        expect(cubit.state.serial, 1);
        expect(repo.opened, ['b1']);

        repo.document = const Left(
          ApiValidationFailure(
            code: ApiErrorCode.businessRule,
            detailCode: 'NO_SEALED_BULLETIN',
          ),
        );
        await cubit.request(
          const BulletinPrintRequest.classe(
            BulletinCible(classroomId: 'c', id: 'e1', etape: true),
          ),
        );
        expect(cubit.state.serial, 1);
        expect(cubit.state.nothingSealed, isTrue);
        await cubit.close();
      },
    );
  });
}
