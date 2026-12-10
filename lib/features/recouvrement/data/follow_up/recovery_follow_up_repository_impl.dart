import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/date_only_json_helper.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_recovery_line.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/payment_promise_dao.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_change_bus.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_gestures.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_mark_dao.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up_rules.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_follow_up_repository.dart';

/// Les créances de l'année sur [feeCodes], au jour `today` (`yyyy-MM-dd`).
typedef RecoveryPositionsReader =
    Future<List<LocalRecoveryLine>> Function({
      required String academicYearId,
      required List<String> feeCodes,
      required String today,
    });

class RecoveryFollowUpRepositoryImpl implements RecoveryFollowUpRepository {
  final RecoveryMarkDao _marks;
  final PaymentPromiseDao _promises;
  final RecoveryPositionsReader _positions;
  final RecoveryFollowUpChangeBus _bus;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;

  /// Réveille l'envoi après un geste ; `null` en test.
  final void Function()? _kick;
  final Clock _now;

  RecoveryFollowUpRepositoryImpl({
    required RecoveryMarkDao marks,
    required PaymentPromiseDao promises,
    required RecoveryPositionsReader positions,
    required RecoveryFollowUpChangeBus bus,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    void Function()? kick,
    Clock now = systemClock,
  }) : _marks = marks,
       _promises = promises,
       _positions = positions,
       _bus = bus,
       _currentUser = currentUser,
       _ids = ids,
       _kick = kick,
       _now = now;

  static const int reasonMaxLength = 200;

  @override
  Stream<Set<String>> get changes => _bus.stream;

  DateTime get _today =>
      SchoolTime.today(DateTime.fromMillisecondsSinceEpoch(_now()));

  String get _recordedAt => DateTime.fromMillisecondsSinceEpoch(
    _now(),
    isUtc: true,
  ).toIso8601String();

  String? get _schoolId {
    final id = _currentUser.schoolId;
    return id == null || id.isEmpty ? null : id;
  }

  @override
  Future<Either<Failure, RecoveryFollowUpBook>> load(
    String academicYearId,
  ) async {
    final schoolId = _schoolId;
    if (schoolId == null) return const Right(RecoveryFollowUpBook.empty);
    try {
      final marks = await _marks.forYear(
        schoolId: schoolId,
        academicYearId: academicYearId,
      );
      final promises = <String, PaymentPromise>{};
      for (final p in await _promises.forYear(
        schoolId: schoolId,
        academicYearId: academicYearId,
      )) {
        // Triées de la plus récente à la plus ancienne : la première vivante
        // est la bonne.
        if (p.live) promises.putIfAbsent(p.studentId, () => p);
      }
      final today = _today;
      final codes = {for (final m in marks) ...?m.question?.feeCodes}.toList()
        ..sort();
      final lines = codes.isEmpty
          ? const <LocalRecoveryLine>[]
          : await _positions(
              academicYearId: academicYearId,
              feeCodes: codes,
              today: DateOnlyJsonHelper.toJson(today),
            );
      final charges = <String, List<RecoveryChargePosition>>{};
      for (final line in lines) {
        charges.putIfAbsent(line.studentId, () => []).addAll(line.charges);
      }
      return Right(
        RecoveryFollowUpBook(
          marks: {
            for (final m in marks)
              m.studentId: RecoveryMarkView(
                m,
                RecoveryFollowUpRules.markState(
                  m,
                  charges: charges[m.studentId] ?? const [],
                  promise: promises[m.studentId],
                  today: today,
                ),
              ),
          },
          promises: promises,
        ),
      );
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> mark(
    Iterable<String> studentIds, {
    required String academicYearId,
    required RecoveryMarkQuestion question,
  }) {
    final at = _recordedAt;
    return _write(
      studentIds.toSet(),
      (schoolId) => _marks.write(
        [
          for (final id in studentIds.toSet())
            RecoveryMarkGesture(
              markId: RecoveryMarkIds.of(
                studentId: id,
                academicYearId: academicYearId,
              ),
              studentId: id,
              academicYearId: academicYearId,
              kind: RecoveryMarkGestureKind.mark,
              feeCodes: question.feeCodes,
              rule: question.rule.wire,
              thresholdInCents: question.threshold?.amountInCents,
              thresholdCurrency: question.threshold?.currency,
              recordedAt: at,
              authorId: _currentUser.uid,
            ),
        ],
        schoolId: schoolId,
        nowMs: _now(),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> lift(
    Iterable<String> studentIds, {
    required String academicYearId,
    required String reason,
  }) {
    final motive = reason.trim();
    if (motive.isEmpty || motive.length > reasonMaxLength) {
      return Future.value(const Left(LiftReasonRequiredFailure()));
    }
    final at = _recordedAt;
    return _write(
      studentIds.toSet(),
      (schoolId) => _marks.write(
        [
          for (final id in studentIds.toSet())
            RecoveryMarkGesture(
              markId: RecoveryMarkIds.of(
                studentId: id,
                academicYearId: academicYearId,
              ),
              studentId: id,
              academicYearId: academicYearId,
              kind: RecoveryMarkGestureKind.lift,
              reason: motive,
              recordedAt: at,
              authorId: _currentUser.uid,
            ),
        ],
        schoolId: schoolId,
        nowMs: _now(),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> promise({
    required String studentId,
    required String academicYearId,
    required DateTime promisedFor,
    Money? amount,
    String? note,
  }) async {
    final live = await _promises.liveOf(
      studentId: studentId,
      academicYearId: academicYearId,
    );
    // La garde ne vaut qu'à la création : modifier une promesse dont la date
    // est passée reste permis (§ 2.2).
    if (live == null &&
        !RecoveryFollowUpRules.promisedForAccepted(promisedFor, _today)) {
      return const Left(PromisedForInPastFailure());
    }
    final trimmed = note?.trim();
    return _write(
      {studentId},
      (schoolId) => _promises.write(
        PaymentPromiseGesture(
          id: live?.id ?? _ids.newId(),
          studentId: studentId,
          academicYearId: academicYearId,
          kind: PaymentPromiseGestureKind.set,
          promisedFor: DateOnlyJsonHelper.toJson(promisedFor),
          amountInCents: amount?.amountInCents,
          currency: amount?.currency,
          note: trimmed == null || trimmed.isEmpty ? null : trimmed,
          recordedAt: _recordedAt,
          authorId: _currentUser.uid,
        ),
        schoolId: schoolId,
        nowMs: _now(),
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> cancelPromise({
    required String studentId,
    required String academicYearId,
    String? reason,
  }) async {
    final live = await _promises.liveOf(
      studentId: studentId,
      academicYearId: academicYearId,
    );
    if (live == null) return const Right(unit);
    final motive = reason?.trim();
    return _write(
      {studentId},
      (schoolId) => _promises.write(
        PaymentPromiseGesture(
          id: live.id,
          studentId: studentId,
          academicYearId: academicYearId,
          kind: PaymentPromiseGestureKind.cancel,
          reason: motive == null || motive.isEmpty ? null : motive,
          recordedAt: _recordedAt,
          authorId: _currentUser.uid,
        ),
        schoolId: schoolId,
        nowMs: _now(),
      ),
    );
  }

  Future<Either<Failure, Unit>> _write(
    Set<String> students,
    Future<void> Function(String schoolId) write,
  ) async {
    final schoolId = _schoolId;
    if (schoolId == null) return const Left(AuthFailure());
    if (students.isEmpty) return const Right(unit);
    try {
      await write(schoolId);
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
    _bus.emit(students);
    _kick?.call();
    return const Right(unit);
  }
}
