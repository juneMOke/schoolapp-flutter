import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_ack_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';

/// Handler d'outbox de l'agrégat ENROLLMENT (contrat `openapi_enrollment_sync`).
///
/// Décode le payload figé → reconstruit la commande typée → POST
/// `/api/v1/sync/enrollments` (agrégat) → route la réponse par statut HTTP :
///  - 201/200 : applique le remap transactionnel (matricule/email, parent
///    provisoire→canonique, doc PROV→DEFINITIVE, SYNCED) → `acked` ;
///  - 403 sans `detailCode` (droit retiré) : retenu jusqu'au retour du droit,
///    sans rien marquer (ADR-014 §13.3) ;
///  - 4xx client-terminal (400/403 avec code/404/422…) : rejet définitif que
///    rejouer ne corrigerait pas → marque SYNC_ERROR local → `failed` ;
///  - réseau / timeout / 5xx / 401 / 408 / 429 **et 409** : transitoire →
///    `retry` (backoff, idempotent sur enrollment.id). Le 409 est une course
///    d'insertion perdue, pas un rejet du dossier — cf. le commentaire du
///    routage plus bas.
class EnrollmentOutboxHandler implements OutboxWriteAccess, OutboxSyncHandler {
  final EnrollmentSyncApi _api;
  final EnrollmentAckDao _dao;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const EnrollmentOutboxHandler({
    required EnrollmentSyncApi api,
    required EnrollmentAckDao dao,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _api = api,
       _dao = dao,
       _extras = extras,
       _now = now;

  @override
  String get aggregateType => 'ENROLLMENT';

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kEnrollmentSubmitAccess;

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final EnrollmentCommand command;
    try {
      final map = jsonDecode(entry.payload) as Map<String, dynamic>;
      command = EnrollmentCommand.fromJson(map);
    } catch (e) {
      // Payload corrompu : erreur définitive (non rejouable).
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }

    try {
      final response = await _api.submit(
        _extras,
        EnrollmentAggregateRequest(command),
      );
      // 201/200 : commit (ou rejeu idempotent) → remap canonique local.
      await _dao.applyEnrollmentAck(
        response,
        enrollmentId: entry.aggregateId,
        nowMs: _now(),
        // Garde de course (Dossier v2) : un enregistrement plus récent a pu
        // remplacer l'entrée pendant l'envoi.
        entryId: entry.id,
        entryCreatedAt: entry.createdAt,
      );
      return const OutboxDispatchResult.acked();
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      // 4xx client-terminal (validation 422, payload 400, 403 avec code,
      // introuvable 404…) : rejouer ne corrigerait rien et gaspillerait le
      // backoff jusqu'au dead-letter générique → SYNC_ERROR immédiat (non
      // rejoué), avec le motif serveur s'il est présent. Restent TRANSITOIRES
      // (→ retry) : 401 (ré-auth), 408 (timeout requête), 429 (rate-limit),
      // 409, plus tout 5xx / réseau / timeout.
      //
      // 409 est explicitement REJOUABLE au contrat : le serveur abandonne la
      // transaction perdante d'une course d'insertion et documente « le rejeu,
      // en transaction neuve, obtiendra un 200 portant les valeurs canoniques ».
      // Le classer terminal brûlait le dossier — sans chemin de re-push, le seul
      // site d'enfilement ENROLLMENT exigeant `DRAFT` — et laissait tous les
      // agrégats dépendants de l'élève (paiements, cas disciplinaires) `blocked`
      // indéfiniment. Le socle documentait déjà la bonne règle
      // (`outbox_sync_handler.dart` : « 409 à rejouer »), que finance et classe
      // appliquent.
      if (isOutboxPermissionDenial(e)) {
        return const OutboxDispatchResult.permissionDenied();
      }
      if (status != null &&
          status >= 400 &&
          status < 500 &&
          status != 401 &&
          status != 408 &&
          status != 409 &&
          status != 429) {
        final message = _validationMessage(e) ?? 'Rejet serveur ($status)';
        final matches = _duplicateMatches(e);
        if (matches.isNotEmpty) {
          // Élève déjà connu du serveur : le dossier attend d'être rattaché
          // (rien de l'élève refusé n'existe là-bas).
          await _dao.markDuplicateStudent(
            entry.aggregateId,
            message,
            matches,
            nowMs: _now(),
            entryId: entry.id,
            entryCreatedAt: entry.createdAt,
          );
        } else {
          await _dao.markEnrollmentSyncError(
            entry.aggregateId,
            message,
            nowMs: _now(),
            entryId: entry.id,
            entryCreatedAt: entry.createdAt,
          );
        }
        return OutboxDispatchResult.failed(message);
      }
      // Réseau / timeout / 5xx / 401 / 408 / 429 : transitoire → retry (idempotent).
      return OutboxDispatchResult.retry(e.message ?? e.toString());
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
  }

  /// Les élèves reconnus d'un refus `DUPLICATE_STUDENT`
  /// (`details.matches[{studentId, matriculationNumber}]`), sinon rien.
  List<ReviewNoteItem> _duplicateMatches(DioException e) {
    final data = e.response?.data;
    if (data is! Map || data['detailCode'] != ReviewNoteItem.duplicateStudent) {
      return const [];
    }
    final details = data['details'];
    final matches = details is Map ? details['matches'] : null;
    if (matches is! List) return const [];
    return [
      for (final m in matches)
        if (m is Map && m['studentId'] is String)
          ReviewNoteItem(
            ReviewNoteItem.duplicateStudent,
            studentId: m['studentId'] as String,
            matriculationNumber: m['matriculationNumber'] as String?,
          ),
    ];
  }

  /// Extrait le message d'un corps d'erreur `Error {code, message, details}`.
  ///
  /// Sans phrase, le `detailCode` tient lieu de motif (contrat v2 : les refus
  /// des tuteurs — `DUPLICATE_GUARDIAN_IN_DOSSIER`, `TOO_MANY_PHONES`… — en
  /// portent un) : un refus définitif doit toujours dire pourquoi.
  String? _validationMessage(DioException e) {
    final data = e.response?.data;
    // Un refus que l'écran sait traduire garde son code, jamais la phrase
    // du serveur (Dossier v2 : `FIRST_SCHOOLING_WITH_PREVIOUS_YEAR`).
    if (data is Map && DossierRefusal.known.contains(data['detailCode'])) {
      return data['detailCode'] as String;
    }
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (data is Map && data['detailCode'] is String) {
      return data['detailCode'] as String;
    }
    return null;
  }
}
