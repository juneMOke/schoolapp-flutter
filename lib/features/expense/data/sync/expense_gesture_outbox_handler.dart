import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_message_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_sync_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_gesture_payload.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_push_failure.dart';
import 'package:school_app_flutter/core/offline/outbox_school_guard.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_api.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_models.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';

/// Handler d'outbox de l'agrégat `EXPENSE_GESTURE` — **un geste du circuit**.
///
/// ## La garde d'ordre (F31), et son échappatoire
///
/// Le serveur accepte une séquence **à condition qu'elle arrive dans
/// l'ordre** (Q4), et le socle ne le garantit pas : le moteur ne lit jamais
/// `aggregate_id`, poursuit après un `retry`, et son backoff retire une
/// entrée de la course pendant 1 à 256 s. L'ordre est donc à la charge de ce
/// handler, et le registre d'ordre est **le fil** : un geste ne part que s'il
/// porte le plus ancien message non accusé de sa dépense, sinon il attend en
/// `blocked` — ni tentative consommée, ni poison.
///
/// ⚠️ **`blocked` ne s'épuise jamais.** Sans échappatoire, un prédécesseur
/// refusé pour de bon gèlerait derrière lui tous les gestes de la même
/// demande, pour toujours. Un geste qui échoue condamne donc **sur-le-champ**
/// la suite qu'il portait (`rejectFrom`), et la ligne passe « à corriger » —
/// un état dont on sort. Un message mort reste au fil, mais il ne barre plus
/// la route : le geste neuf par lequel l'agent vient réparer est le plus
/// ancien EN ATTENTE, donc il part.
///
/// ## Les deux 409, aux conduites opposées (F34)
///
/// Seul le `detailCode` les sépare, et s'y tromper réécrit la décision d'un
/// collègue : `DECISION_ALREADY_TAKEN` réaligne et **ne rejoue jamais** ;
/// `TRANSITION_OUT_OF_ORDER` rejoue et **ne réaligne jamais**.
class ExpenseGestureOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final ExpenseSyncApi _api;
  final ExpenseSyncDao _dao;
  final ExpenseMessageDao _messages;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const ExpenseGestureOutboxHandler({
    required ExpenseSyncApi api,
    required ExpenseSyncDao dao,
    required ExpenseMessageDao messages,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _api = api,
       _dao = dao,
       _messages = messages,
       _currentUser = currentUser,
       _extras = extras,
       _now = now;

  @override
  String get aggregateType => ExpenseWriteDao.gestureAggregateType;

  /// Le droit dépend du geste : chacun part sur sa route, et chaque route a
  /// le sien (`ExpenseSyncController`).
  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) {
    final ExpenseGesture gesture;
    try {
      gesture = ExpenseGesturePayload.fromJson(
        jsonDecode(entry.payload) as Map<String, dynamic>,
      ).gesture;
    } catch (_) {
      // Illisible : le dispatch le dira lui-même.
      return null;
    }
    return switch (gesture) {
      ExpenseGesture.approve ||
      ExpenseGesture.refuse ||
      ExpenseGesture.visa ||
      ExpenseGesture.flag => kExpenseDecideAccess,
      ExpenseGesture.pay => kExpensePayAccess,
      ExpenseGesture.reopen => kExpenseReopenAccess,
      ExpenseGesture.retract ||
      ExpenseGesture.resubmit ||
      ExpenseGesture.remind ||
      ExpenseGesture.comment ||
      ExpenseGesture.skipDue => kExpenseWriteAccess,
      ExpenseGesture.stopRecurrence => kExpenseStopRecurrenceAccess,
    };
  }

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final ExpenseGesturePayload payload;
    try {
      payload = ExpenseGesturePayload.fromJson(
        jsonDecode(entry.payload) as Map<String, dynamic>,
      );
    } catch (e) {
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }
    final hold = outboxForeignSchoolHold(entry, _currentUser.schoolId);
    if (hold != null) return hold;

    final result = await _dispatch(payload, entry);
    // Réglé, dans un sens ou dans l'autre : le serveur dit la série.
    if (payload.gesture.isRecurrence &&
        (result.outcome == OutboxDispatchOutcome.acked ||
            result.outcome == OutboxDispatchOutcome.failed)) {
      await _dao.releaseRecurrence(
        payload.expenseId,
        dueDate: payload.dueDate,
        nowMs: _now(),
      );
    }
    return result;
  }

  Future<OutboxDispatchResult> _dispatch(
    ExpenseGesturePayload payload,
    OutboxEntry entry,
  ) async {
    final order = payload.gesture.isRecurrence
        ? null
        : await _orderGuard(payload);
    if (order != null) return order;

    try {
      final ack = await _send(payload);
      if (payload.gesture.isRecurrence) {
        await _dao.applyRecurrenceAck(
          ack.expense,
          schoolId: entry.schoolId ?? '',
          nowMs: _now(),
        );
      } else {
        await _dao.applyGestureAck(
          ack.expense,
          settledMessageId: payload.messageId,
          schoolId: entry.schoolId ?? '',
          nowMs: _now(),
        );
      }
      await _messages.markMessage(payload.messageId, ExpenseSyncState.synced);
      return const OutboxDispatchResult.acked();
    } on DioException catch (e) {
      return _classify(e, payload, entry);
    } catch (e) {
      // Échec LOCAL après un POST peut-être accusé : le rejeu est inerte par
      // l'uuid du message, donc sûr.
      return OutboxDispatchResult.retry(e.toString());
    }
  }

  /// Le geste porte-t-il le plus ancien message **en attente** de sa
  /// dépense ?
  ///
  /// Rend `null` quand il peut partir.
  Future<OutboxDispatchResult?> _orderGuard(
    ExpenseGesturePayload payload,
  ) async {
    // L'échappatoire se CONSOMME ici : un geste antérieur a échoué, et il a
    // condamné la suite qu'il portait. Attendre son tour reviendrait à ne
    // jamais partir.
    final mine = await _messages.stateOf(payload.messageId);
    if (mine == ExpenseSyncState.rejected) {
      return const OutboxDispatchResult.failed(
        'Un geste antérieur sur cette demande a été refusé : '
        'la suite ne peut plus partir dans l\'ordre',
      );
    }
    final oldest = await _messages.oldestPendingId(payload.expenseId);
    // Plus rien en attente : le message a déjà été accusé, et l'entrée court
    // après un geste réglé. Elle part quand même — le rejeu est inerte.
    if (oldest == null || oldest == payload.messageId) return null;
    return const OutboxDispatchResult.blocked(
      'Un geste antérieur sur cette demande attend encore son tour',
    );
  }

  Future<ExpenseSyncResponseDto> _send(ExpenseGesturePayload payload) {
    final body = payload.toWireJson();
    final id = payload.expenseId;
    return switch (payload.gesture) {
      ExpenseGesture.approve ||
      ExpenseGesture.refuse => _api.decideExpense(_extras, id, body),
      ExpenseGesture.pay => _api.payExpense(_extras, id, body),
      ExpenseGesture.reopen => _api.reopenExpense(_extras, id, body),
      ExpenseGesture.retract => _api.retractExpense(_extras, id, body),
      ExpenseGesture.resubmit => _api.resubmitExpense(_extras, id, body),
      ExpenseGesture.remind => _api.remindExpense(_extras, id, body),
      ExpenseGesture.comment => _api.commentExpense(_extras, id, body),
      ExpenseGesture.visa => _api.visaExpense(_extras, id, body),
      ExpenseGesture.flag => _api.flagExpense(_extras, id, body),
      ExpenseGesture.skipDue => _api.skipRecurrenceDue(_extras, id, body),
      ExpenseGesture.stopRecurrence => _api.stopRecurrence(_extras, id, body),
    };
  }

  Future<OutboxDispatchResult> _classify(
    DioException e,
    ExpenseGesturePayload payload,
    OutboxEntry entry,
  ) async {
    final failure = ExpensePushFailure.of(e);
    if (failure.isTombstoned) {
      await _dao.deleteExpense(payload.expenseId);
      return const OutboxDispatchResult.acked();
    }
    if (failure.isSettledElsewhere) {
      // Un collègue a tranché. On se range derrière son état — fil compris —
      // et le geste s'arrête là. Le rejouer écraserait sa décision.
      final canonical = failure.canonical;
      if (canonical != null) {
        await _dao.applyGestureAck(
          canonical,
          settledMessageId: payload.messageId,
          schoolId: entry.schoolId ?? '',
          nowMs: _now(),
        );
      }
      await _messages.markMessage(payload.messageId, ExpenseSyncState.rejected);
      return OutboxDispatchResult.failed(failure.reason);
    }
    // `TRANSITION_OUT_OF_ORDER` et les transitoires se rejouent — et surtout
    // le premier ne réaligne RIEN : la ligne locale est juste.
    if (isOutboxPermissionDenial(e)) {
      return const OutboxDispatchResult.permissionDenied();
    }
    if (failure.isRetriableConflict || failure.isTransient) {
      return OutboxDispatchResult.retry(failure.reason);
    }
    // La série n'est pas une marche du circuit : son refus ne condamne rien
    // de ce qui suit au fil.
    if (payload.gesture.isRecurrence) {
      await _messages.markMessage(payload.messageId, ExpenseSyncState.rejected);
      return OutboxDispatchResult.failed(failure.reason);
    }
    // 403 avec code, 422 : terminal (un 403 sans code, droit retiré, est
    // retenu plus haut). Le geste est défait côté serveur — il n'a jamais
    // eu lieu —, défait ici aussi, et la ligne passe « à corriger » (A4, F22).
    //
    // Et la suite meurt avec lui : une séquence dont la première marche a
    // cédé est incohérente, et la laisser en attente la gèlerait pour
    // toujours derrière un prédécesseur qui ne partira plus.
    await _messages.rejectFrom(
      payload.expenseId,
      fromCreatedAt: payload.decidedAt,
    );
    // Un COMMENTAIRE refusé ne rend pas la dépense « à corriger » : il n'y a
    // rien à corriger dans une demande parce qu'un mot n'a pas pu s'écrire.
    if (payload.gesture.changesState) {
      await _dao.markGestureRejected(
        payload.expenseId,
        code: failure.storedCode,
        reason: failure.reason,
        nowMs: _now(),
        undo: payload.undo,
        basedOn: payload.basedOn,
      );
    }
    return OutboxDispatchResult.failed(failure.reason);
  }
}
