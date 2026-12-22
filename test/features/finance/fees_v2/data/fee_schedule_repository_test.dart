import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/local/fee_item_local_model.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/local/fee_item_sync_dao.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/local/fee_schedule_read_dao.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/online/fee_documents_api.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/online/fee_items_api.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/repositories/fee_schedule_repository_impl.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/models/fee_tariff_local_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../offline_full_db.dart';
import '../fee_schedule_fixture.dart';

/// Le « serveur » : rend [status] / [body] et garde la requête reçue.
class _Server implements HttpClientAdapter {
  int status = 200;
  Map<String, dynamic> body = const {};
  RequestOptions? request;
  final methods = <String>[];

  /// Les refus à rendre d'abord, dans l'ordre.
  final refusals = <int>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    methods.add(options.method);
    final code = refusals.isEmpty ? status : refusals.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(body),
      code,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Database db;
  late _Server server;
  late FeeScheduleRepositoryImpl repo;
  var refreshes = 0;
  var reread = true;

  setUp(() async {
    db = await openFullOfflineDb();
    server = _Server();
    refreshes = 0;
    reread = true;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = server
      // L'intercepteur de l'app (`injection.dart`) : un 422 porte sa
      // `ApiValidationFailure`, `detailCode` compris.
      ..interceptors.add(
        InterceptorsWrapper(
          onError: (e, handler) => handler.reject(
            e.response?.statusCode == 409
                ? e.copyWith(error: const ConflictFailure())
                : e.response?.statusCode == 404
                ? e.copyWith(error: const NotFoundFailure())
                : e.response?.statusCode == 422
                ? DioException(
                    requestOptions: e.requestOptions,
                    response: e.response,
                    error: ApiErrorParser.validationFailure(e.response),
                    type: e.type,
                  )
                : e,
          ),
        ),
      );
    repo = FeeScheduleRepositoryImpl(
      dao: FeeScheduleReadDao(db),
      api: FeeItemsApi(dio),
      documents: FeeDocumentsApi(dio, const {}),
      extras: const {},
      schoolId: () => 'school-1',
      refreshReferential: () async {
        refreshes++;
        return reread;
      },
    );
  });

  tearDown(() => db.close());

  Future<void> seed() async {
    await FeeItemSyncDao(db).replaceForYears(
      [
        const FeeItemLocalModel(
          id: 'fi-sco',
          academicYearId: 'ay-1',
          name: 'Frais de scolarité',
          feeCode: 'TUITION',
          currency: 'USD',
          sortOrder: 1,
        ),
        const FeeItemLocalModel(
          id: 'fi-old',
          academicYearId: 'ay-1',
          name: 'Ancien frais',
          feeCode: 'OTHER',
          currency: 'USD',
          archived: true,
        ),
      ],
      academicYearIds: ['ay-1'],
    );
    for (final (rank, day, cents) in [
      (2, '2027-01-15', 8000),
      (1, '2026-09-01', 8000),
    ]) {
      await db.insert(
        'ref_fee_tariffs',
        FeeTariffLocalModel(
          id: 't-$rank',
          academicYearId: 'ay-1',
          schoolLevelId: 'p4',
          feeCode: 'TUITION',
          label: 'Frais de scolarité',
          amountInCents: cents,
          currency: 'USD',
          dueAt: day,
          feeItemId: 'fi-sco',
          installmentRank: rank,
          installmentCount: 2,
        ).toMap(),
      );
    }
    await db.insert(
      'ref_fee_tariffs',
      const FeeTariffLocalModel(
        id: 't-old',
        academicYearId: 'ay-1',
        schoolLevelId: 'p4',
        feeCode: 'OTHER',
        label: 'Ancien frais',
        amountInCents: 500,
        currency: 'USD',
        feeItemId: 'fi-old',
        installmentRank: 1,
        installmentCount: 1,
        archived: true,
      ).toMap(),
    );
  }

  test('lit les frais vivants et leurs échéances par rang', () async {
    await seed();
    final result = await repo.load(
      AcademicYearContext(
        academicYear: demoYear,
        schoolLevelGroups: demoCycles,
      ),
    );
    final data = result.fold((f) => fail('$f'), (d) => d);
    expect(data.items.map((i) => i.id), ['fi-sco']);
    final installments = data.items.single.installmentsOf('p4');
    expect(installments.map((i) => i.rank), [1, 2]);
    expect(installments.first.dueDay, DateTime(2026, 9, 1));
  });

  FeeItemWrite write({String id = 'fi-new', List<String>? levels}) =>
      FeeItemWrite(
        id: id,
        academicYearId: 'y-2026',
        name: "Frais d'examen",
        feeCode: 'OTHER',
        currency: 'USD',
        levelIds: levels ?? const ['p4', 'p5'],
        installments: [
          FeeInstallmentWrite(
            rank: 1,
            day: DateTime(2026, 10, 1),
            amountInCents: 6000,
          ),
        ],
      );

  test('créer envoie le corps du contrat (avec l’année), lit le bilan '
      'rétroactif puis relit le référentiel', () async {
    // Un frais neuf est rétroactif : POST rend la forme de PUT et DELETE.
    server
      ..status = 201
      ..body = {
        'feeItem': {'id': 'fi-new', 'academicYearId': 'y-2026'},
        'retroactive': {
          'createdCharges': 4,
          'revisedCharges': 0,
          'reopenedCharges': 0,
          'cancelledCharges': 0,
          'carriedOver': <Object>[],
          'refundsDue': <Object>[],
        },
        'archived': false,
      };
    final result = await repo.create(write());
    final outcome = result.fold((f) => fail('$f'), (o) => o);
    expect(outcome.feeItemId, 'fi-new');
    expect(outcome.createdCharges, 4);
    expect(outcome.updatedCharges, 0);
    expect(outcome.touchedCharges, 4);
    expect(outcome.archived, isFalse);
    expect(refreshes, 1);
    expect(server.request!.method, 'POST');
    expect(server.request!.path, '/api/v1/finance/fee-items');
    final sent = server.request!.data as Map<String, dynamic>;
    expect(sent['academicYearId'], 'y-2026');
    expect(sent['levels'], hasLength(2));
    expect(sent['levels'][0], {
      'schoolLevelId': 'p4',
      'installments': [
        {'rank': 1, 'dueDate': '2026-10-01', 'amountInCents': 6000},
      ],
    });
  });

  test('modifier n’envoie pas l’année et lit le bilan rétroactif', () async {
    server.body = {
      'feeItem': {'id': 'fi-sco'},
      'retroactive': {
        // Les réouvertes sont comptées parmi les révisées (avenant B1).
        'revisedCharges': 3,
        'reopenedCharges': 1,
        'cancelledCharges': 2,
        'carriedOver': [
          {'amountInCents': 500, 'currency': 'USD'},
          {'amountInCents': 100000, 'currency': 'CDF'},
        ],
        'refundsDue': [
          {'amountInCents': 200, 'currency': 'USD'},
        ],
      },
      'archived': false,
    };
    final result = await repo.update(write(id: 'fi-sco', levels: ['p4']));
    final outcome = result.fold((f) => fail('$f'), (o) => o);
    expect(server.request!.method, 'PUT');
    expect(server.request!.path, '/api/v1/finance/fee-items/fi-sco');
    final sent = server.request!.data as Map<String, dynamic>;
    expect(sent.containsKey('academicYearId'), isFalse);
    expect(outcome.feeItemId, 'fi-sco');
    expect(outcome.createdCharges, 0);
    expect(outcome.touchedCharges, 5);
    expect(outcome.carriedOver.amountIn('USD'), const Money(500, 'USD'));
    expect(outcome.carriedOver.amountIn('CDF'), const Money(100000, 'CDF'));
    expect(outcome.refundsDue.amountIn('USD'), const Money(200, 'USD'));
    expect(refreshes, 1);
  });

  test('un DELETE qui efface tout le frais rend feeItem: null', () async {
    server.body = {
      'feeItem': null,
      'retroactive': {
        'revisedCharges': 0,
        'reopenedCharges': 0,
        'cancelledCharges': 0,
        'carriedOver': <Object>[],
        'refundsDue': <Object>[],
      },
      'archived': false,
    };
    final result = await repo.delete('fi-old');
    final outcome = result.fold((f) => fail('$f'), (o) => o);
    expect(server.request!.queryParameters, isEmpty);
    expect(outcome.feeItemId, isNull);
    expect(outcome.archived, isFalse);
    expect(refreshes, 1);
  });

  test(
    'réponse perdue à la création : le frais n’est pas créé deux fois',
    () async {
      server
        ..refusals.add(409)
        ..body = {
          'feeItem': {'id': 'fi-new'},
        };
      final result = await repo.create(write());
      expect(result.fold((_) => null, (o) => o.feeItemId), 'fi-new');
      expect(server.methods, ['POST', 'PUT']);
      expect(refreshes, 1);
    },
  );

  test('déjà supprimé : le but est atteint, le barème se relit', () async {
    server.refusals.add(404);
    final result = await repo.delete('fi-old');
    expect(result.isRight(), isTrue);
    expect(refreshes, 1);
  });

  test('enregistré sans relecture : le bilan le dit', () async {
    reread = false;
    server.body = {
      'feeItem': {'id': 'fi-sco'},
    };
    final result = await repo.update(write(id: 'fi-sco', levels: ['p4']));
    expect(result.fold((_) => null, (o) => o.stale), isTrue);
  });

  test('supprimer vise la classe ; un 422 rend son detailCode', () async {
    server
      ..status = 422
      ..body = {
        'code': 'VALIDATION_ERROR',
        'detailCode': 'FEE_CURRENCY_LOCKED',
        'message': 'currency locked',
      };
    final result = await repo.delete('fi-sco', levelId: 'p4');
    expect(server.request!.method, 'DELETE');
    expect(server.request!.path, '/api/v1/finance/fee-items/fi-sco');
    expect(server.request!.queryParameters, {'schoolLevelId': 'p4'});
    final failure = result.fold((f) => f, (_) => fail('succès inattendu'));
    expect(failure, isA<ApiValidationFailure>());
    expect((failure as ApiValidationFailure).detailCode, 'FEE_CURRENCY_LOCKED');
    expect(refreshes, 0);
  });
}
