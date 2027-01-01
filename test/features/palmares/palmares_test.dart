import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_wire.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/resultats_editions_repository.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_state.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

Map<String, dynamic> _json() => {
  'entete': {
    'classe': '7e A',
    'titulaire': null,
    'anneeScolaire': '2026-2027',
    'porteeLibelle': 'Année',
    'effectif': 3,
    'classes': 2,
  },
  'parties': [
    {
      'id': 'fr',
      'libelle': 'Partie française',
      'branches': [
        {
          'ligneId': 'l1',
          'libelle': 'Français',
          'libelleCourt': 'FR',
          'max': 400,
        },
        {
          'ligneId': 'l2',
          'libelle': 'Maths',
          'libelleCourt': 'MATH',
          'max': 400,
        },
      ],
    },
  ],
  'maxTotal': 800,
  'eleves': [
    {
      'studentId': 'a',
      'nom': 'MBAYA',
      'postnom': 'NUMBI',
      'prenom': 'EMMANUEL',
      'genre': 'MALE',
      'totaux': [
        {'ligneId': 'l2', 'total': 300.5},
        {'ligneId': 'l1', 'total': 280},
      ],
      'total': 580.5,
      'pourcentage': 72.56,
      'place': 1,
      'exAequo': true,
      'nonClasse': false,
    },
    {
      'studentId': 'c',
      'nom': 'KABEYA',
      'prenom': 'RUTH',
      'genre': 'FEMALE',
      'totaux': [
        {'ligneId': 'l1', 'total': null},
      ],
      'total': 0,
      'pourcentage': 0,
      'place': 9,
      'nonClasse': true,
    },
    {'nom': 'sans id'},
  ],
};

class _Repo implements ResultatsEditionsRepository {
  Either<Failure, Palmares> next = Right(PalmaresWire.parse(_json()));
  int pdfCalls = 0;
  Completer<Either<Failure, PrintableDocument>>? pdf;

  @override
  Future<Either<Failure, Palmares>> palmares(PalmaresQuery query) async => next;

  @override
  Future<Either<Failure, PrintableDocument>> palmaresPdf(
    PalmaresQuery query,
  ) async {
    pdfCalls++;
    final pending = pdf;
    if (pending != null) return pending.future;
    return const Left(ServerFailure('boom'));
  }

  @override
  Future<Either<Failure, PrintableDocument>> ficheCours(
    String coursId, {
    required bool vierge,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, PrintableDocument>> ficheEtape(
    String classroomId, {
    required String colonneId,
    required bool examen,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, PrintableDocument>> fichesClasse(
    String classroomId, {
    required bool vierge,
  }) => throw UnimplementedError();
}

void main() {
  group('fil', () {
    final palmares = PalmaresWire.parse(_json());

    test('les totaux se rangent par branche, pas par position', () {
      final a = palmares.eleves.first;
      expect(a.totaux['l1'], 280);
      expect(a.totaux['l2'], 300.5);
      expect(a.genre, ClassroomMemberGender.male);
      expect(a.place, 1);
      expect(a.exAequo, isTrue);
    });

    test('un non classé n\'a ni place, ni total, ni pourcentage', () {
      final c = palmares.eleves[1];
      expect(c.nonClasse, isTrue);
      expect(c.place, isNull);
      expect(c.total, isNull);
      expect(c.pourcentage, isNull);
      expect(c.totaux['l1'], isNull);
    });

    test('une ligne sans élève est sautée ; branches à plat', () {
      expect(palmares.eleves, hasLength(2));
      expect(palmares.branches.map((b) => b.libelleCourt), ['FR', 'MATH']);
      expect(palmares.maxTotal, 800);
    });
  });

  group('requête', () {
    test('l\'année n\'envoie pas d\'id', () {
      expect(const PalmaresQuery(classroomId: 'c', id: 'x').toQuery(), {
        'classroomId': 'c',
        'portee': 'ANNEE',
      });
      expect(
        const PalmaresQuery(
          classroomId: 'c',
          portee: PalmaresPortee.sousPeriode,
          id: 'p1',
        ).toQuery(),
        {'classroomId': 'c', 'portee': 'SOUS_PERIODE', 'id': 'p1'},
      );
    });
  });

  group('format', () {
    test('deux décimales au pourcentage, aucune inutile au total', () {
      expect(PalmaresFormat.percent(72.5), '72,50');
      expect(PalmaresFormat.score(580.5), '580,5');
      expect(PalmaresFormat.score(280), '280');
      expect(PalmaresFormat.score(null), '—');
    });
  });

  group('cubit', () {
    test('une grille absente est un vide, pas une erreur', () async {
      final repo = _Repo()
        ..next = const Left(
          ApiValidationFailure(
            code: ApiErrorCode.unprocessable,
            detailCode: 'GRID_NOT_ASSIGNED',
          ),
        );
      final cubit = PalmaresCubit(repo);
      await cubit.load(const PalmaresQuery(classroomId: 'c'));
      expect(cubit.state.status, PalmaresStatus.noGrid);
      await cubit.close();
    });

    test('le PDF refusé se dit, le tableau reste', () async {
      final repo = _Repo();
      final cubit = PalmaresCubit(repo);
      await cubit.load(const PalmaresQuery(classroomId: 'c'));
      await cubit.requestPdf();
      expect(cubit.state.status, PalmaresStatus.ready);
      expect(cubit.state.documentError, ResultatsErrorType.server);
      expect(cubit.state.documentBusy, isFalse);
      expect(repo.pdfCalls, 1);
      await cubit.close();
    });
  });

  group('revue', () {
    test('un genre inconnu ne fait pas tomber la classe', () {
      final json = _json();
      (json['eleves'] as List).first['genre'] = 'UNSPECIFIED';
      expect(PalmaresWire.parse(json).eleves.first.genre, isNull);
    });

    test('Ctrl+P avant le tableau ne demande rien', () async {
      final repo = _Repo()..next = const Left(NetworkFailure());
      final cubit = PalmaresCubit(repo);
      await cubit.requestPdf();
      await cubit.load(const PalmaresQuery(classroomId: 'c'));
      await cubit.requestPdf();
      expect(repo.pdfCalls, 0);
      await cubit.close();
    });

    test(
      'un PDF arrivé après un changement de portée ne s\'ouvre pas',
      () async {
        final repo = _Repo()..pdf = Completer();
        final cubit = PalmaresCubit(repo);
        await cubit.load(const PalmaresQuery(classroomId: 'c'));
        final pending = cubit.requestPdf();
        await cubit.load(
          const PalmaresQuery(
            classroomId: 'c',
            portee: PalmaresPortee.periode,
            id: 'S1',
          ),
        );
        repo.pdf!.complete(
          Right(
            PrintableDocument(bytes: Uint8List(1), fileName: 'palmares.pdf'),
          ),
        );
        await pending;
        expect(cubit.state.documentSerial, 0);
        expect(cubit.state.documentBusy, isFalse);
        await cubit.close();
      },
    );
  });

  test('un 429 se dit « impression en cours », pas une panne', () {
    expect(
      palmaresErrorType(const TooManyRequestsFailure()),
      ResultatsErrorType.busy,
    );
  });
}
