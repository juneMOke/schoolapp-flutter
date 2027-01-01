import 'dart:async';
import 'dart:convert';

import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_message_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_message_local_model.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_read_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_gesture_payload.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_recurrence_repository.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_policy.dart';

/// Sauter, arrêter : un message au fil de l'origine, ce qui attend sur sa
/// ligne et l'entrée de file, dans une seule transaction.
class ExpenseRecurrenceRepositoryImpl implements ExpenseRecurrenceRepository {
  final ExpenseReadDao _reader;
  final ExpenseMessageDao _messages;
  final CurrentUserContext _currentUser;
  final IdGenerator _ids;
  final SyncEngine? _syncEngine;
  final DateTime Function() _now;

  ExpenseRecurrenceRepositoryImpl({
    required ExpenseReadDao reader,
    required ExpenseMessageDao messages,
    required CurrentUserContext currentUser,
    required IdGenerator ids,
    SyncEngine? syncEngine,
    DateTime Function()? now,
  }) : _reader = reader,
       _messages = messages,
       _currentUser = currentUser,
       _ids = ids,
       _syncEngine = syncEngine,
       _now = now ?? DateTime.now;

  @override
  Future<Either<Failure, Unit>> skip(
    Expense origin, {
    required DateTime dueDate,
    required String note,
    String? actorName,
  }) => _apply(
    origin,
    ExpenseGesture.skipDue,
    note: note,
    actorName: actorName,
    dueDate: ExpenseDay.format(dueDate),
  );

  @override
  Future<Either<Failure, Unit>> stop(
    Expense origin, {
    required String note,
    String? actorName,
  }) => _apply(
    origin,
    ExpenseGesture.stopRecurrence,
    note: note,
    actorName: actorName,
  );

  Future<Either<Failure, Unit>> _apply(
    Expense origin,
    ExpenseGesture gesture, {
    required String note,
    String? actorName,
    String? dueDate,
  }) async {
    final schoolId = _currentUser.schoolId ?? '';
    if (schoolId.isEmpty) return const Left(StorageFailure('Aucune école'));
    final actorId = _currentUser.uid;
    if (actorId == null) return const Left(AuthFailure('Aucune session'));
    try {
      // Relue : un pull a pu arrêter la série depuis l'affichage.
      final row = await _reader.find(origin.id);
      final current = row?.toEntity();
      if (row == null || current == null) {
        return const Left(NotFoundFailure('Dépense inconnue'));
      }
      if (!ExpenseGesturePolicy.allows(gesture, current, accountId: actorId)) {
        return const Left(ConflictFailure('Série arrêtée'));
      }
      // Le fil ordonne les gestes sur son horloge (F31).
      final last = current.lastMessageAt?.toUtc();
      final clock = _now();
      final now = last != null && !clock.toUtc().isAfter(last)
          ? last.add(const Duration(milliseconds: 1))
          : clock;
      final messageId = _ids.newId();
      await _messages.appendGesture(
        ExpenseMessageLocalModel(
          id: messageId,
          schoolId: schoolId,
          expenseId: current.id,
          body: note,
          act: ExpenseMessageDao.recurrenceAct,
          authorId: actorId,
          authorName: actorName,
          createdAt: now.toUtc().toIso8601String(),
        ),
        columns: {if (dueDate == null) 'recurrence_stop_pending': 1},
        skippedDue: dueDate,
        entry: OutboxEntry(
          id: ExpenseWriteDao.gestureEntryId(messageId),
          aggregateType: ExpenseWriteDao.gestureAggregateType,
          aggregateId: current.id,
          operation: OutboxOperation.create,
          payload: jsonEncode(
            ExpenseGesturePayload(
              expenseId: current.id,
              gesture: gesture,
              messageId: messageId,
              body: note,
              decidedAt: now.toUtc().toIso8601String(),
              dueDate: dueDate,
              authorId: actorId,
            ).toJson(),
          ),
          schoolId: schoolId,
          createdAt: now.millisecondsSinceEpoch,
        ),
      );
      final engine = _syncEngine;
      if (engine != null) unawaited(engine.flush());
      return const Right(unit);
    } catch (e) {
      return Left(StorageFailure('Geste non enregistré : $e'));
    }
  }
}
