import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_fee_charge_aggregate.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_recovery_line.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/payment_promise_dao.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_api.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_change_bus.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_repository_impl.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_mark_dao.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_follow_up_repository.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

const kSchool = 'school-1';
const kYear = '0a1b2c3d-4e5f-4a6b-8c7d-8e9fa0b1c2d3';
const kAuthor = 'user-1';
const kStudent = '6f2c1d9e-0b3a-4c5d-8e7f-112233445566';

/// 2026-12-09, 09:00 à Kinshasa.
final int kNowMs = DateTime.utc(2026, 12, 9, 8).millisecondsSinceEpoch;

class MockFollowUpApi extends Mock implements RecoveryFollowUpApi {}

class FixedIds extends IdGenerator {
  FixedIds() : super(const Uuid());

  var _n = 0;

  @override
  String newId() => 'promise-${++_n}';
}

/// Une créance de scolarité de l'élève : [paid] sur 100 $, échue au 1er
/// novembre.
LocalRecoveryLine tuitionLine(String studentId, {required int paid}) =>
    LocalRecoveryLine(
      schoolLevelId: 'level-1',
      studentId: studentId,
      charges: [
        RecoveryChargePosition(
          feeCode: 'TUITION',
          position: FeeChargePosition.ofCharge(
            currency: 'USD',
            expectedInCents: 10000,
            paidInCents: paid,
            dueDay: DateTime(2026, 11),
            today: DateTime(2026, 12, 9),
          ),
        ),
      ],
    );

RecoveryFollowUpRepositoryImpl followUpRepository(
  Database db, {
  List<LocalRecoveryLine> lines = const [],
  RecoveryFollowUpChangeBus? bus,
}) => RecoveryFollowUpRepositoryImpl(
  marks: RecoveryMarkDao(db),
  promises: PaymentPromiseDao(db),
  positions:
      ({
        required String academicYearId,
        required List<String> feeCodes,
        required String today,
      }) async => lines,
  bus: bus ?? RecoveryFollowUpChangeBus(),
  currentUser: CurrentUserContext()..set(kAuthor, schoolId: kSchool),
  ids: FixedIds(),
  now: () => kNowMs,
);

/// Un suivi vide : la page se construit sans base.
class EmptyFollowUpRepository implements RecoveryFollowUpRepository {
  @override
  Stream<Set<String>> get changes => const Stream.empty();

  @override
  Future<Either<Failure, RecoveryFollowUpBook>> load(String _) async =>
      const Right(RecoveryFollowUpBook.empty);

  @override
  Future<Either<Failure, Unit>> mark(
    Iterable<String> studentIds, {
    required String academicYearId,
    required RecoveryMarkQuestion question,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> lift(
    Iterable<String> studentIds, {
    required String academicYearId,
    required String reason,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> promise({
    required String studentId,
    required String academicYearId,
    required DateTime promisedFor,
    Money? amount,
    String? note,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, Unit>> cancelPromise({
    required String studentId,
    required String academicYearId,
    String? reason,
  }) async => const Right(unit);
}
