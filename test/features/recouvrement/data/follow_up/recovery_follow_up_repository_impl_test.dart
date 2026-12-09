import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up_rules.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_follow_up_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../offline_full_db.dart';
import 'follow_up_test_support.dart';

/// Le dépôt du suivi : gestes locaux, gardes, et état jugé sur les créances.
void main() {
  late Database db;
  setUp(() async => db = await openFullOfflineDb());
  tearDown(() => db.close());

  const question = RecoveryMarkQuestion(
    feeCodes: ['TUITION'],
    rule: RecoveryRuleKind.fullySettled,
  );

  RecoveryFollowUpBook bookOf(Either<dynamic, RecoveryFollowUpBook> r) =>
      r.fold((f) => fail('$f'), (b) => b);

  test('marquer : une ligne en attente sous l\'id uuid5, une entrée '
      'd\'outbox, et la marque active tant que l\'élève doit', () async {
    final repo = followUpRepository(
      db,
      lines: [tuitionLine(kStudent, paid: 0)],
    );

    expect(
      await repo.mark([kStudent], academicYearId: kYear, question: question),
      const Right(unit),
    );

    final view = bookOf(await repo.load(kYear)).marks[kStudent]!;
    expect(view.mark.id, 'af07b7ce-c08d-568b-81b5-fdcc2bfb57b9');
    expect(view.mark.syncState, RecordSyncState.pending);
    expect(view.mark.question, question);
    expect(view.state, RecoveryMarkState.active);

    final entries = await OutboxDao(db).pendingAll();
    expect(entries, hasLength(1));
    final payload = jsonDecode(entries.single.payload) as Map;
    expect(payload['gesture'], 'MARK');
    expect(payload['markId'], view.mark.id);
    expect(payload['rule'], 'FULLY_SETTLED');
    expect(payload['recordedAt'], '2026-12-09T08:00:00.000Z');
    expect(payload['authorId'], kAuthor);
  });

  test('l\'élève a tout payé : la marque se lève seule', () async {
    final repo = followUpRepository(
      db,
      lines: [tuitionLine(kStudent, paid: 10000)],
    );
    await repo.mark([kStudent], academicYearId: kYear, question: question);

    final book = bookOf(await repo.load(kYear));
    expect(book.marks[kStudent]!.state, RecoveryMarkState.liftedSettled);
    expect(book.standingMarks, isEmpty);
  });

  test('lever : motif exigé ; levée manuelle ensuite', () async {
    final repo = followUpRepository(
      db,
      lines: [tuitionLine(kStudent, paid: 0)],
    );
    await repo.mark([kStudent], academicYearId: kYear, question: question);

    final refused = await repo.lift(
      [kStudent],
      academicYearId: kYear,
      reason: '   ',
    );
    expect(refused, const Left(LiftReasonRequiredFailure()));

    await repo.lift([kStudent], academicYearId: kYear, reason: ' Dérogation ');
    final view = bookOf(await repo.load(kYear)).marks[kStudent]!;
    expect(view.state, RecoveryMarkState.liftedManual);
    expect(view.mark.liftReason, 'Dérogation');
    expect(await OutboxDao(db).pendingAll(), hasLength(2));
  });

  test('promettre : pas pour hier ; aujourd\'hui suspend la marque', () async {
    final repo = followUpRepository(
      db,
      lines: [tuitionLine(kStudent, paid: 0)],
    );
    await repo.mark([kStudent], academicYearId: kYear, question: question);

    expect(
      await repo.promise(
        studentId: kStudent,
        academicYearId: kYear,
        promisedFor: DateTime(2026, 12, 8),
      ),
      const Left(PromisedForInPastFailure()),
    );

    await repo.promise(
      studentId: kStudent,
      academicYearId: kYear,
      promisedFor: DateTime(2026, 12, 9),
      amount: Money.parse(5000, 'USD'),
      note: ' Le père passe vendredi ',
    );
    final book = bookOf(await repo.load(kYear));
    final promise = book.promises[kStudent]!;
    expect(promise.id, 'promise-1');
    expect(promise.amount, Money.parse(5000, 'USD'));
    expect(promise.note, 'Le père passe vendredi');
    expect(book.marks[kStudent]!.state, RecoveryMarkState.suspendedPromise);
  });

  test('modifier reprend la promesse vivante ; annuler la clôt', () async {
    final repo = followUpRepository(db);
    await repo.promise(
      studentId: kStudent,
      academicYearId: kYear,
      promisedFor: DateTime(2026, 12, 15),
    );
    await repo.promise(
      studentId: kStudent,
      academicYearId: kYear,
      promisedFor: DateTime(2026, 12, 20),
    );
    var book = bookOf(await repo.load(kYear));
    expect(book.promises[kStudent]!.id, 'promise-1');
    expect(book.promises[kStudent]!.promisedFor, DateTime(2026, 12, 20));

    await repo.cancelPromise(
      studentId: kStudent,
      academicYearId: kYear,
      reason: 'La famille se rétracte',
    );
    book = bookOf(await repo.load(kYear));
    expect(book.promises, isEmpty);

    final gestures = [
      for (final e in await OutboxDao(db).pendingAll())
        (jsonDecode(e.payload) as Map)['gesture'],
    ];
    expect(gestures, ['SET', 'SET', 'CANCEL']);
  });

  test('une promesse dont la date est passée se modifie encore', () async {
    final repo = followUpRepository(db);
    await repo.promise(
      studentId: kStudent,
      academicYearId: kYear,
      promisedFor: DateTime(2026, 12, 9),
    );
    // La garde ne vaut qu'à la création.
    final later = followUpRepository(db);
    expect(
      await later.promise(
        studentId: kStudent,
        academicYearId: kYear,
        promisedFor: DateTime(2026, 12, 1),
      ),
      const Right(unit),
    );
    expect(
      RecoveryFollowUpRules.promisedForAccepted(
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 9),
      ),
      isFalse,
    );
  });
}
