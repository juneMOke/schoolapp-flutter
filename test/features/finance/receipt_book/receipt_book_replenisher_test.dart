import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/finance/offline/domain/receipt_book/receipt_book_flag_reader.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_replenisher.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_range_dao.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_range.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../offline_full_db.dart';

class _Api extends Mock implements ReceiptBookApi {}

class _Flag implements ReceiptBookFlagReader {
  bool on = true;
  @override
  Future<bool> receiptBookNumbering() async => on;

  @override
  Future<String?> receiptVerifyBaseUrl() async => null;
}

class _Enrollment implements TabletEnrollmentRepository {
  TabletEnrollment? value = const TabletEnrollment(
    deviceId: 'dev-1',
    code: 'C2',
    label: 'Hall',
    generation: 0,
  );
  @override
  Future<TabletEnrollment?> current() async => value;
  @override
  Future<Either<Failure, TabletEnrollment>> enroll(String label) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, TabletEnrollment>> reenroll(String label) =>
      throw UnimplementedError();
  @override
  Future<void> markRevoked(DateTime at) async {
    final v = value;
    if (v != null && !v.isRevoked) value = v.revoked(at);
  }

  @override
  Future<List<int>?> sign(List<int> message) async => null;
}

class _Ids extends Fake implements IdGenerator {
  int n = 0;
  @override
  String newId() => 'req-${++n}';
}

ReceiptRange _range(String requestId, {int first = 1, int last = 200}) =>
    ReceiptRange(
      requestId: requestId,
      rangeId: 'range-$requestId',
      deviceId: 'dev-1',
      prefix: 'CF-RC-2627-C2-',
      first: first,
      last: last,
    );

DioException _refused(String code) {
  final options = RequestOptions(path: '/sync/receipt-ranges');
  return DioException(
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: code == 'DEVICE_NOT_ENROLLED' ? 403 : 409,
      data: {'detailCode': code},
    ),
  );
}

/// FAC-01 / S1 §2 — approvisionner le carnet sans jamais reprendre un
/// numéro.
void main() {
  late Database db;
  late _Api api;
  late _Flag flag;
  late _Enrollment enrollment;
  late ReceiptRangeDao dao;
  late ReceiptBookReplenisher replenisher;
  late List<ReceiptRange> serverOpen;

  setUp(() async {
    db = await openFullOfflineDb();
    api = _Api();
    flag = _Flag();
    enrollment = _Enrollment();
    dao = ReceiptRangeDao(db);
    replenisher = ReceiptBookReplenisher(
      flag: flag,
      enrollment: enrollment,
      dao: dao,
      api: api,
      ids: _Ids(),
      currentYearId: () async => 'y-1',
      nowMs: () => 1,
    );
    // Le serveur connaît les plages qu'il a réservées.
    serverOpen = [];
    when(() => api.openRanges(any())).thenAnswer((_) async => serverOpen);
    when(
      () => api.reserve(
        requestId: any(named: 'requestId'),
        deviceId: any(named: 'deviceId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).thenAnswer((i) async {
      final range = _range(i.namedArguments[#requestId] as String);
      serverOpen = [...serverOpen, range];
      return range;
    });
  });

  tearDown(() => db.close());

  test('carnet vide : une plage est réservée, ses numéros servent', () async {
    await replenisher.replenish();
    expect(await dao.available('dev-1', 'y-1'), 200);
    final first = await ReceiptRangeDao.takeNext(
      db,
      deviceId: 'dev-1',
      academicYearId: 'y-1',
    );
    expect(first, 'CF-RC-2627-C2-000001');
    final second = await ReceiptRangeDao.takeNext(
      db,
      deviceId: 'dev-1',
      academicYearId: 'y-1',
    );
    expect(second, 'CF-RC-2627-C2-000002');
  });

  test('assez de numéros : rien n est demandé', () async {
    await replenisher.replenish();
    await replenisher.replenish();
    verify(
      () => api.reserve(
        requestId: any(named: 'requestId'),
        deviceId: any(named: 'deviceId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).called(1);
  });

  test('carnet désactivé ou tablette non enregistrée : rien', () async {
    flag.on = false;
    await replenisher.replenish();
    flag.on = true;
    enrollment.value = null;
    await replenisher.replenish();
    verifyNever(() => api.openRanges(any()));
    expect(await dao.available('dev-1', 'y-1'), 0);
  });

  test('réponse perdue : le rejeu part sous le MÊME id', () async {
    var calls = 0;
    when(
      () => api.reserve(
        requestId: any(named: 'requestId'),
        deviceId: any(named: 'deviceId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).thenAnswer((i) async {
      if (++calls == 1) {
        throw DioException(requestOptions: RequestOptions());
      }
      return _range(i.namedArguments[#requestId] as String);
    });
    await replenisher.replenish();
    await replenisher.replenish();
    final ids = verify(
      () => api.reserve(
        requestId: captureAny(named: 'requestId'),
        deviceId: any(named: 'deviceId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).captured;
    expect(ids, ['req-1', 'req-1']);
    expect(await dao.available('dev-1', 'y-1'), 200);
  });

  test('base perdue : les plages ouvertes du serveur sont closes, jamais '
      'reprises', () async {
    when(
      () => api.openRanges('dev-1'),
    ).thenAnswer((_) async => [_range('old', first: 401, last: 600)]);
    when(() => api.close(any())).thenAnswer((_) async {});
    await replenisher.replenish();
    verify(() => api.close('range-old')).called(1);
    final next = await ReceiptRangeDao.takeNext(
      db,
      deviceId: 'dev-1',
      academicYearId: 'y-1',
    );
    expect(next, 'CF-RC-2627-C2-000001'); // la plage neuve, pas 401
  });

  test('une clôture ratée : aucune réservation', () async {
    when(
      () => api.openRanges('dev-1'),
    ).thenAnswer((_) async => [_range('old', first: 401, last: 600)]);
    when(
      () => api.close(any()),
    ).thenThrow(DioException(requestOptions: RequestOptions()));
    await replenisher.replenish();
    expect(await dao.available('dev-1', 'y-1'), 0);
  });

  test('moins de 20 restants : une nouvelle plage s ajoute', () async {
    await replenisher.replenish();
    for (var i = 0; i < 181; i++) {
      await ReceiptRangeDao.takeNext(
        db,
        deviceId: 'dev-1',
        academicYearId: 'y-1',
      );
    }
    expect(await dao.available('dev-1', 'y-1'), 19);
    await replenisher.replenish();
    expect(await dao.available('dev-1', 'y-1'), 219);
  });

  test(
    'plage close par le serveur (révocation, fin d année) : plus servie',
    () async {
      await replenisher.replenish();
      serverOpen = []; // le serveur l'a close
      await replenisher
          .replenish(); // la referme ici, puis en réserve une neuve
      final ids = (await db.query(
        'receipt_ranges',
        where: 'closed_at IS NOT NULL',
      )).map((r) => r['range_id']);
      expect(ids, ['range-req-1']);
      final next = await ReceiptRangeDao.takeNext(
        db,
        deviceId: 'dev-1',
        academicYearId: 'y-1',
      );
      expect(next, isNotNull);
      expect(
        (await db.query(
          'receipt_ranges',
          where: 'range_id = ?',
          whereArgs: ['range-req-2'],
        )).single['next_number'],
        2,
      );
    },
  );

  test('tablette révoquée : elle se tient pour révoquée, ses plages ne '
      'servent plus, plus aucune demande', () async {
    await replenisher.replenish();
    expect(await dao.available('dev-1', 'y-1'), 200);
    // La direction révoque : le serveur a clos les plages, refuse d'en servir.
    serverOpen = [];
    when(
      () => api.reserve(
        requestId: any(named: 'requestId'),
        deviceId: any(named: 'deviceId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).thenThrow(_refused('DEVICE_NOT_ENROLLED'));
    await replenisher.replenish();
    expect(enrollment.value!.isRevoked, isTrue);
    expect(
      await ReceiptRangeDao.takeNext(
        db,
        deviceId: 'dev-1',
        academicYearId: 'y-1',
      ),
      isNull,
    );
    clearInteractions(api);
    await replenisher.replenish();
    verifyNever(() => api.openRanges(any()));
  });

  test('refus d un autre ordre : la tablette reste enregistrée', () async {
    when(
      () => api.reserve(
        requestId: any(named: 'requestId'),
        deviceId: any(named: 'deviceId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).thenThrow(_refused('RECEIPT_BOOK_DISABLED'));
    await replenisher.replenish();
    expect(enrollment.value!.isRevoked, isFalse);
  });

  test('déclarer un numéro gâché : le statut du serveur est rendu', () async {
    when(
      () => api.declareVoids(
        requestId: any(named: 'requestId'),
        deviceId: any(named: 'deviceId'),
        reasonByNumber: any(named: 'reasonByNumber'),
      ),
    ).thenAnswer((_) async => {'CF-RC-2627-C2-000438': 'VOIDED'});
    final statuses = await replenisher.declareUnused(
      requestId: 'void-1',
      deviceId: 'dev-1',
      reasonByNumber: {'CF-RC-2627-C2-000438': 'SPOILED'},
    );
    expect(statuses, {'CF-RC-2627-C2-000438': 'VOIDED'});
  });
}
