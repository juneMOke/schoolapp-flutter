import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_local_data_source.dart';

/// Ce que partagent les envois rattachés à une évaluation — le sujet, le
/// journal des copies : la garde d'auteur, la garde « évaluation accusée » et
/// le classement des erreurs réseau.
class EvaluationChildOutboxSupport {
  final AcademicsLocalDataSource academics;
  final CurrentUserContext? currentUser;

  /// La file, pour l'ordre entre les envois d'une même évaluation.
  final OutboxDao? outbox;

  const EvaluationChildOutboxSupport({
    required this.academics,
    this.currentUser,
    this.outbox,
  });

  /// Un envoi plus ancien de la même évaluation, d'un des [types], est encore
  /// en file : on attend qu'il parte.
  Future<OutboxDispatchResult?> waitForOlder(
    OutboxEntry entry,
    Set<String> types,
  ) async {
    final waiting = await outbox?.hasOlderPending(
      entryId: entry.id,
      aggregateId: entry.aggregateId,
      types: types,
    );
    return waiting ?? false
        ? const OutboxDispatchResult.blocked('Un envoi plus ancien attend')
        : null;
  }

  /// Tablette partagée : voir [OutboxDispatchResult.blockForeignAuthor].
  OutboxDispatchResult? attribution(String? authorId) =>
      OutboxDispatchResult.blockForeignAuthor(authorId, currentUser?.uid);

  /// L'évaluation doit être connue du serveur : en attente → on attend ;
  /// refusée ou évincée → l'écriture ne pourra jamais s'y rattacher.
  Future<OutboxDispatchResult?> evaluationGate(String evaluationId) async {
    final evaluation = await academics.getEvaluation(evaluationId);
    if (evaluation == null) {
      return const OutboxDispatchResult.failed('Évaluation absente');
    }
    return switch (evaluation.syncState) {
      SyncState.pendingSync => const OutboxDispatchResult.blocked(
        'Évaluation non synchronisée — partira après elle',
      ),
      SyncState.syncError => const OutboxDispatchResult.failed(
        'Évaluation refusée par le serveur',
      ),
      _ => null,
    };
  }

  /// Erreurs hors refus métier : 404 (évaluation pas encore acquittée) et
  /// réseau, 5xx, 401 → nouvel essai ; 403 sans code (droit retiré) → retenu
  /// jusqu'au retour du droit ; 400 et autre 403 → terminal.
  OutboxDispatchResult classify(DioException e) {
    final failure = e.error;
    final message = failure is Failure ? failure.message : e.message;
    if (e.response?.statusCode == 404) {
      return OutboxDispatchResult.retry(message);
    }
    if (isOutboxPermissionDenial(e)) {
      return const OutboxDispatchResult.permissionDenied();
    }
    if (failure is ValidationFailure || failure is UnauthorizedFailure) {
      return OutboxDispatchResult.failed(message ?? 'Rejected');
    }
    return OutboxDispatchResult.retry(message);
  }
}
