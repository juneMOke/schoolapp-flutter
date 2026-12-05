import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablets_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablets_cubit.dart';

class _Registry implements SchoolTabletsRepository {
  Either<Failure, List<SchoolTablet>> listed = const Right([
    SchoolTablet(id: 'd1', code: 'C1', label: 'Hall'),
    SchoolTablet(id: 'd2', code: 'C2', label: 'Bureau'),
  ]);
  Failure? revokeFailure;
  final reasons = <String>[];

  @override
  Future<Either<Failure, List<SchoolTablet>>> list() async => listed;

  @override
  Future<Either<Failure, SchoolTablet>> revoke(String id, String reason) async {
    reasons.add(reason);
    final failure = revokeFailure;
    if (failure != null) return Left(failure);
    return Right(
      SchoolTablet(
        id: id,
        code: id == 'd1' ? 'C1' : 'C2',
        label: id == 'd1' ? 'Hall' : 'Bureau',
        revokedAt: DateTime.utc(2026, 12, 4, 10),
      ),
    );
  }
}

class _Own implements TabletEnrollmentRepository {
  DateTime? revokedAt;
  @override
  Future<TabletEnrollment?> current() async => const TabletEnrollment(
    deviceId: 'd2',
    code: 'C2',
    label: 'Bureau',
    generation: 0,
  );
  @override
  Future<void> markRevoked(DateTime at) async => revokedAt = at;
  @override
  Future<Either<Failure, TabletEnrollment>> enroll(String label) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, TabletEnrollment>> reenroll(String label) =>
      throw UnimplementedError();
  @override
  Future<List<int>?> sign(List<int> message) async => null;
}

/// S1 §1 — la direction révoque une tablette de l'école.
void main() {
  late _Registry registry;
  late _Own own;
  late SchoolTabletsCubit cubit;

  setUp(() {
    registry = _Registry();
    own = _Own();
    cubit = SchoolTabletsCubit(registry, own);
  });

  tearDown(() => cubit.close());

  test('charge la liste et reconnaît cette tablette', () async {
    await cubit.load();
    expect(cubit.state.loading, isFalse);
    expect(cubit.state.tablets, hasLength(2));
    expect(cubit.state.ownId, 'd2');
  });

  test('échec de chargement : gardé pour l écran d erreur', () async {
    registry.listed = const Left(NetworkFailure('hors ligne'));
    await cubit.load();
    expect(cubit.state.failure, isA<NetworkFailure>());
  });

  test('révoquer une autre tablette : la ligne passe révoquée, la nôtre '
      'reste en service', () async {
    await cubit.load();
    final failure = await cubit.revoke('d1', '  Tablette perdue ');
    expect(failure, isNull);
    expect(cubit.state.tablets.first.isActive, isFalse);
    expect(cubit.state.revokingId, isNull);
    expect(own.revokedAt, isNull);
  });

  test('révoquer CETTE tablette : elle cesse aussitôt de signer', () async {
    await cubit.load();
    await cubit.revoke('d2', 'Remplacée');
    expect(own.revokedAt, DateTime.utc(2026, 12, 4, 10));
  });

  test('motif vide : rien ne part', () async {
    await cubit.load();
    await cubit.revoke('d1', '   ');
    expect(registry.reasons, isEmpty);
  });

  test('refus : l échec est rendu, la liste ne change pas', () async {
    await cubit.load();
    registry.revokeFailure = const NetworkFailure('hors ligne');
    final failure = await cubit.revoke('d1', 'Perdue');
    expect(failure, isA<NetworkFailure>());
    expect(cubit.state.tablets.first.isActive, isTrue);
    expect(cubit.state.revokingId, isNull);
  });
}
