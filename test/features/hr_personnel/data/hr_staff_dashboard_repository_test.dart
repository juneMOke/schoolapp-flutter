import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:retrofit/retrofit.dart' hide Headers;
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/hr_personnel/data/hr_local_dashboard_reader.dart';
import 'package:school_app_flutter/features/hr_personnel/data/hr_staff_dashboard_api.dart';
import 'package:school_app_flutter/features/hr_personnel/data/repositories/hr_staff_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_local_dashboard.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_seniority_band.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_stats.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

import '../hr_personnel_builders.dart' show agent, snapshotOf;

class _MockApi extends Mock implements HrStaffDashboardApi {}

class _MockLocal extends Mock implements HrLocalDashboardReader {}

class _MockConnectivity extends Mock implements ConnectivityService {}

/// `StaffStatsDto` tel que le swagger du back le décrit
/// (`feat/hr-staff-dashboard`, 2026-10-24).
Map<String, dynamic> _stats() => {
  'asOf': '2026-10-24',
  'headcount': 42,
  'sexes': {'women': 19, 'men': 21, 'unknown': 2},
  'seniority': {'average': 7.4, 'base': 39},
  'dean': {
    'staffMemberId': 'd-1',
    'lastName': 'MBUYI',
    'middleName': 'KABEYA',
    'firstName': 'Béatrice',
    'entryDate': '1998-09-01',
    'years': 28,
  },
  'categories': [
    {'category': 'ENSEIGNANT', 'women': 12, 'men': 15, 'unknown': 2},
    {'category': 'ADMINISTRATIF', 'women': 5, 'men': 3, 'unknown': 0},
    {'category': 'APPUI', 'women': 2, 'men': 3, 'unknown': 0},
  ],
};

/// `StaffMemberPageDto` : un agent complet, un agent aux champs nuls et sans
/// `dossier` (appelant sans `hr.document.read`).
Map<String, dynamic> _page() => {
  'totalElements': 42,
  'page': 0,
  'size': 20,
  'items': [
    {
      'id': 'a-1',
      'staffNumber': 'CF-AG-0012',
      'lastName': 'MBUYI',
      'middleName': 'KABEYA',
      'firstName': 'Béatrice',
      'sex': 'F',
      'category': 'ENSEIGNANT',
      'jobTitle': 'Professeure de français',
      'entryDate': '1998-09-01',
      'seniorityYears': 28,
      'contractKind': 'PERMANENT',
      'branches': ['Français', 'Latin'],
      'dossier': {'provided': 3, 'required': 4},
    },
    {
      'id': 'a-2',
      'staffNumber': 'CF-AG-0013',
      'lastName': 'KALALA',
      'middleName': null,
      'firstName': null,
      'sex': null,
      'category': 'APPUI',
      'jobTitle': null,
      'entryDate': null,
      'seniorityYears': null,
      'contractKind': null,
    },
  ],
};

void main() {
  late _MockApi api;
  late _MockConnectivity connectivity;
  late _MockLocal local;
  late HrStaffDashboardRepositoryImpl repo;

  setUpAll(() => registerFallbackValue(Options()));

  setUp(() {
    api = _MockApi();
    connectivity = _MockConnectivity();
    local = _MockLocal();
    when(
      () => local.read(),
    ).thenAnswer((_) async => const Left(NetworkFailure('hors ligne')));
    when(() => connectivity.isOnline()).thenAnswer((_) async => true);
    repo = HrStaffDashboardRepositoryImpl(
      api: api,
      connectivity: connectivity,
      requiredAuth: const {'requiresAuth': true},
      local: local,
    );
  });

  void stubMembers(Future<Map<String, dynamic>> Function() answer) => when(
    () =>
        api.getMembers(any(), any(), any(), any(), any(), any(), any(), any()),
  ).thenAnswer((_) => answer());

  group('chiffres', () {
    test('le corps du swagger se lit en entier', () async {
      when(() => api.getStats(any())).thenAnswer((_) async => _stats());
      final stats = (await repo.stats()).getOrElse(
        () => throw StateError('échec'),
      );

      expect(stats.asOf, '2026-10-24');
      expect(stats.headcount, 42);
      expect(stats.sexes, const HrSexSplit(women: 19, men: 21, unknown: 2));
      expect(stats.averageSeniority, 7.4);
      expect(stats.seniorityBase, 39);
      expect(stats.dean!.displayName, 'Béatrice MBUYI');
      expect(stats.dean!.years, 28);
      expect(stats.categories.map((c) => c.key), [
        HrCategoryKey.teacher,
        HrCategoryKey.administrative,
        HrCategoryKey.support,
      ]);
      expect(stats.teachers, 29);
    });

    test('l\'heure du calcul se lit ; absente, elle reste nulle', () async {
      when(() => api.getStats(any())).thenAnswer(
        (_) async => {..._stats(), 'situationAt': '2026-10-24T13:05:00Z'},
      );
      final stats = (await repo.stats()).getOrElse(
        () => throw StateError('échec'),
      );
      expect(stats.situationAt, DateTime.utc(2026, 10, 24, 13, 5));

      when(() => api.getStats(any())).thenAnswer((_) async => _stats());
      final older = (await repo.stats()).getOrElse(
        () => throw StateError('échec'),
      );
      expect(older.situationAt, isNull);
    });

    test(
      'tranches, dossiers et nouveaux ; absents, ils restent inconnus',
      () async {
        when(() => api.getStats(any())).thenAnswer(
          (_) async => {
            ..._stats(),
            'seniorityBands': [
              {'band': 'LT_2', 'count': 4},
              {'band': 'Y2_5', 'count': 0},
              {'band': 'Y6_10', 'count': 15},
              {'band': 'GT_10', 'count': 20},
            ],
            'seniorityUnknown': 3,
            'dossiers': {'complete': 30, 'incomplete': 12},
            'newThisYear': 2,
          },
        );
        final stats = (await repo.stats()).getOrElse(
          () => throw StateError('échec'),
        );
        expect(stats.seniorityBands.values, [4, 0, 15, 20]);
        expect(stats.seniorityUnknown, 3);
        expect(
          stats.dossiers,
          const HrDossierTotals(complete: 30, incomplete: 12),
        );
        expect(stats.newThisYear, 2);
        expect(stats.source, HrDashboardSource.server);

        when(() => api.getStats(any())).thenAnswer((_) async => _stats());
        final older = (await repo.stats()).getOrElse(
          () => throw StateError('échec'),
        );
        expect(older.dossiers, isNull);
        expect(older.newThisYear, isNull);
      },
    );

    test('une école sans agent : zéros, ni moyenne ni doyen', () async {
      when(() => api.getStats(any())).thenAnswer(
        (_) async => {
          ..._stats(),
          'headcount': 0,
          'sexes': {'women': 0, 'men': 0, 'unknown': 0},
          'seniority': {'average': null, 'base': 0},
          'dean': null,
          'categories': <Object>[],
        },
      );
      final stats = (await repo.stats()).getOrElse(
        () => throw StateError('échec'),
      );
      expect(stats.averageSeniority, isNull);
      expect(stats.dean, isNull);
      expect(stats.categories, isEmpty);
    });

    test(
      'une catégorie que ce poste ne connaît pas se compte à part',
      () async {
        when(() => api.getStats(any())).thenAnswer(
          (_) async => {
            ..._stats(),
            'categories': [
              {'category': 'STAGIAIRE', 'women': 1, 'men': 0, 'unknown': 0},
            ],
          },
        );
        final stats = (await repo.stats()).getOrElse(
          () => throw StateError('échec'),
        );
        expect(stats.categories.single.key, HrCategoryKey.unknown);
      },
    );

    test('un compteur manquant fait échouer la lecture, pas un zéro', () async {
      when(
        () => api.getStats(any()),
      ).thenAnswer((_) async => {..._stats()}..remove('headcount'));
      final result = await repo.stats();
      expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
    });

    test(
      'hors ligne, fichier jamais descendu : l\'erreur réseau, sans appel',
      () async {
        when(() => connectivity.isOnline()).thenAnswer((_) async => false);
        final result = await repo.stats();
        expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
        verifyNever(() => api.getStats(any()));
      },
    );

    test('un 403 classé par l\'intercepteur remonte tel quel', () async {
      when(() => api.getStats(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/hr/staff-stats'),
          error: const UnauthorizedFailure(),
        ),
      );
      final result = await repo.stats();
      expect(result.fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
    });
  });

  group('sans réseau, la tablette calcule', () {
    HrLocalDashboard dashboard({required bool documentsVisible}) =>
        HrLocalDashboard.of(
          snapshotOf([agent('a'), agent('b', lastName: 'Zola')]),
          today: '2026-10-24',
          yearStart: '2026-09-07',
          documentsVisible: documentsVisible,
        );

    void onTablet({bool documentsVisible = true}) =>
        when(() => local.read()).thenAnswer(
          (_) async => Right(dashboard(documentsVisible: documentsVisible)),
        );

    test('les chiffres se disent de la tablette, sans appel', () async {
      onTablet();
      when(() => connectivity.isOnline()).thenAnswer((_) async => false);
      final stats = (await repo.stats()).getOrElse(
        () => throw StateError('échec'),
      );
      expect(stats.source, HrDashboardSource.tablet);
      expect(stats.headcount, 2);
      verifyNever(() => api.getStats(any()));
    });

    test('le réseau tombe pendant l\'appel : même repli', () async {
      onTablet();
      stubMembers(
        () async => throw DioException(
          requestOptions: RequestOptions(path: '/api/v1/hr/staff-stats'),
          type: DioExceptionType.connectionError,
        ),
      );
      final page = (await repo.members(
        HrRosterQuery.none,
        page: 0,
      )).getOrElse(() => throw StateError('échec'));
      expect(page.items.map((r) => r.id), ['a', 'b']);
    });

    test('une erreur du serveur ne se déguise pas en calcul local', () async {
      onTablet();
      when(() => api.getStats(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/hr/staff-stats'),
          error: const ServerFailure('500'),
        ),
      );
      final result = await repo.stats();
      expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
    });

    test('dossiers incomplets sans les pièces : inconnu, pas vide', () async {
      onTablet(documentsVisible: false);
      when(() => connectivity.isOnline()).thenAnswer((_) async => false);
      final result = await repo.members(
        const HrRosterQuery(incompleteOnly: true),
        page: 0,
      );
      expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
    });
  });

  group('liste', () {
    test('sans critère : seuls l\'ordre et la page partent', () async {
      stubMembers(() async => _page());
      await repo.members(HrRosterQuery.none, page: 0);
      verify(
        () => api.getMembers(
          any(),
          any(that: isNull),
          any(that: isNull),
          any(that: isNull),
          any(that: isNull),
          'NAME',
          0,
          12,
        ),
      ).called(1);
    });

    test('recherche nettoyée, filtres et ordre sur le fil', () async {
      stubMembers(() async => _page());
      await repo.members(
        const HrRosterQuery(
          text: '  kalala ',
          category: HrCategoryKey.support,
          seniority: HrSeniorityBand.twoToFive,
          incompleteOnly: true,
          sort: HrRosterSort.newest,
        ),
        page: 2,
      );
      verify(
        () => api.getMembers(
          any(),
          'kalala',
          'APPUI',
          'Y2_5',
          'INCOMPLETE',
          'NEWEST',
          2,
          12,
        ),
      ).called(1);
    });

    test('« non renseignée » ne part jamais : le serveur la refuse', () async {
      stubMembers(() async => _page());
      await repo.members(
        const HrRosterQuery(
          category: HrCategoryKey.unknown,
          sort: HrRosterSort.nameDescending,
        ),
        page: 0,
      );
      verify(
        () => api.getMembers(
          any(),
          any(that: isNull),
          any(that: isNull),
          any(that: isNull),
          any(that: isNull),
          'NAME_DESC',
          0,
          12,
        ),
      ).called(1);
    });

    test('la page se lit, champs nuls et dossier absent compris', () async {
      stubMembers(() async => _page());
      final page = (await repo.members(
        HrRosterQuery.none,
        page: 0,
      )).getOrElse(() => throw StateError('échec'));

      expect(page.totalPages, 3);
      final full = page.items.first;
      expect(full.fullName, 'MBUYI KABEYA Béatrice');
      expect(full.sex, StaffSex.female);
      expect(full.branches, ['Français', 'Latin']);
      expect(full.category, HrCategoryKey.teacher);
      expect(full.contractKind, StaffContractKind.permanent);
      expect(full.dossier, const HrDossierCount(provided: 3, required: 4));
      final bare = page.items.last;
      expect(bare.fullName, 'KALALA');
      expect(bare.sex, isNull);
      expect(bare.seniorityYears, isNull);
      expect(bare.contractKind, isNull);
      expect(bare.dossier, isNull);
    });

    test('une ligne illisible fait échouer la page', () async {
      stubMembers(
        () async => {
          ..._page(),
          'items': [
            {'id': 'a-1', 'lastName': 'MBUYI'},
          ],
        },
      );
      final result = await repo.members(HrRosterQuery.none, page: 0);
      expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
    });
  });

  group('PDF', () {
    HttpResponse<Uint8List> pdf(List<int> bytes, {String? type}) {
      final options = RequestOptions(
        path: '/api/v1/hr/staff-stats/members.pdf',
      );
      return HttpResponse(
        Uint8List.fromList(bytes),
        Response(
          requestOptions: options,
          headers: Headers.fromMap({
            Headers.contentTypeHeader: [type ?? 'application/pdf'],
            'content-disposition': [
              'attachment; filename="personnel-enseignant-20261024.pdf"',
            ],
          }),
        ),
      );
    }

    void stubReport(Future<HttpResponse<Uint8List>> Function() answer) => when(
      () =>
          api.getMembersReport(any(), any(), any(), any(), any(), any(), any()),
    ).thenAnswer((_) => answer());

    test(
      'la même question que la liste, sans page, délai de rapport',
      () async {
        stubReport(() async => pdf([0x25, 0x50, 0x44, 0x46, 0x2d]));
        final report = (await repo.report(
          const HrRosterQuery(
            text: 'mbuyi',
            category: HrCategoryKey.teacher,
            seniority: HrSeniorityBand.overTen,
            incompleteOnly: true,
            sort: HrRosterSort.oldest,
          ),
        )).getOrElse(() => throw StateError('échec'));

        expect(report.fileName, 'personnel-enseignant-20261024.pdf');
        final options =
            verify(
                  () => api.getMembersReport(
                    any(),
                    'mbuyi',
                    'ENSEIGNANT',
                    'GT_10',
                    'INCOMPLETE',
                    'OLDEST',
                    captureAny(),
                  ),
                ).captured.single
                as Options;
        expect(options.receiveTimeout, const Duration(seconds: 60));
      },
    );

    test('un 200 qui n\'est pas un PDF est refusé', () async {
      stubReport(() async => pdf('<html>'.codeUnits, type: 'text/html'));
      final result = await repo.report(HrRosterQuery.none);
      expect(result.fold((f) => f, (_) => null), isA<ServerFailure>());
    });
  });
}
