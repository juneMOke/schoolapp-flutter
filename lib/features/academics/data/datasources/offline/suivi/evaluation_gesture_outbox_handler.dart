import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/outbox_push_access.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_evaluation_sujet_api.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/evaluation_outbox_handler.dart'
    show ChapitresAwaitingAck, kChapitreNotYetSyncedCode;
import 'package:school_app_flutter/features/academics/data/datasources/offline/suivi/evaluation_gesture_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/sujet/evaluation_child_outbox_support.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/sujet/evaluation_sujet_outbox_handler.dart'
    show kEvaluationSujetAggregateType;
import 'package:school_app_flutter/features/academics/data/datasources/offline/sujet/evaluation_view_applier.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/suivi/evaluation_gesture_models.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';

/// Pousse un geste sur une évaluation (`PUT …/evaluations/{id}/cadre` ou
/// `…/annonce`), dernier enregistrement gagnant.
///
/// - L'évaluation doit être accusée ; la fiche attend aussi les chapitres
///   qu'elle cite et un sujet enregistré avant elle.
/// - 200 : la réponse est l'évaluation que le serveur retient. Elle fait foi,
///   que notre geste ait gagné ou non — le serveur borne une horloge en
///   avance, comparer les heures tromperait.
/// - 422 : refus définitif, le code est gardé et les valeurs du serveur
///   reviennent à l'écran. 409 `CHAPITRE_NOT_YET_SYNCED` : attente.
class EvaluationGestureOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final EvaluationGesture gesture;
  final AcademicsEvaluationSujetApi api;
  final EvaluationGestureLocalDataSource gestures;
  final EvaluationViewApplier views;
  final EvaluationChildOutboxSupport support;
  final Map<String, dynamic> requiredAuth;
  final ChapitresAwaitingAck? chapitresAwaitingAck;
  final Clock now;

  const EvaluationGestureOutboxHandler({
    required this.gesture,
    required this.api,
    required this.gestures,
    required this.views,
    required this.support,
    required this.requiredAuth,
    this.chapitresAwaitingAck,
    this.now = systemClock,
  });

  @override
  String get aggregateType => gesture.aggregateType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kGradeWritePushAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final EvaluationGesturePushModel request;
    try {
      request = EvaluationGesturePushModel.fromJsonString(entry.payload);
    } catch (_) {
      return const OutboxDispatchResult.failed('Invalid gesture payload');
    }
    final foreign = support.attribution(request.authorId);
    if (foreign != null) return foreign;

    final result = await _send(entry, request);
    if (result.outcome == OutboxDispatchOutcome.failed) {
      final code = EvaluationGestureCodes.known.contains(result.error)
          ? result.error
          : EvaluationGestureCodes.rejected;
      try {
        await gestures.settle(
          gesture: gesture,
          evaluationId: request.evaluationId,
          pushedUpdatedAt: request.clientUpdatedAt,
          rejectionCode: code,
        );
      } catch (_) {
        // Le refus reste définitif même si l'écriture locale échoue.
      }
    }
    return result;
  }

  Future<OutboxDispatchResult> _send(
    OutboxEntry entry,
    EvaluationGesturePushModel request,
  ) async {
    try {
      final gate = await support.evaluationGate(request.evaluationId);
      if (gate != null) return gate;
      if (gesture == EvaluationGesture.cadre) {
        final waiting = await _ficheMustWait(entry, request);
        if (waiting != null) return waiting;
      }
      final view = await switch (gesture) {
        EvaluationGesture.cadre => api.replaceCadre(
          requiredAuth,
          request.evaluationId,
          request.toBody(),
        ),
        EvaluationGesture.annonce => api.announce(
          requiredAuth,
          request.evaluationId,
          request.toBody(),
        ),
      };
      // Les valeurs du serveur d'abord : une coupure entre les deux laisse le
      // geste en attente, et l'envoi se rejoue sans effet.
      await views.apply([view], now());
      await gestures.settle(
        gesture: gesture,
        evaluationId: request.evaluationId,
        pushedUpdatedAt: request.clientUpdatedAt,
      );
      return const OutboxDispatchResult.acked();
    } on DioException catch (e) {
      final code = ApiErrorParser.detailCodeOf(e.response);
      final status = e.response?.statusCode;
      if (status == 409 && code == kChapitreNotYetSyncedCode) {
        return const OutboxDispatchResult.blocked('Chapitre pas encore accusé');
      }
      if (status == 422) {
        return OutboxDispatchResult.failed(
          code ?? EvaluationGestureCodes.rejected,
        );
      }
      return support.classify(e);
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
  }

  Future<OutboxDispatchResult?> _ficheMustWait(
    OutboxEntry entry,
    EvaluationGesturePushModel request,
  ) async {
    final awaiting = chapitresAwaitingAck;
    if (awaiting != null && await awaiting(request.chapitreIds)) {
      return const OutboxDispatchResult.blocked('Chapitre pas encore accusé');
    }
    // Un sujet de devoir (avec sa remise) enregistré avant un changement de
    // type serait refusé s'il arrivait après.
    return support.waitForOlder(entry, const {kEvaluationSujetAggregateType});
  }
}
