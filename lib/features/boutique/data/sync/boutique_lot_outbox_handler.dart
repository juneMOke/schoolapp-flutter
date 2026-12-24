import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_delivery_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_sale_write_dao.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_sync_models.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';

/// L'envoi d'un lot de la boutique : même transport et même lecture des
/// refus pour les remises et pour les gestes de stock. Le serveur répond 200
/// avec un résultat par élément ; c'est lui qui décide du sort de l'entrée.
abstract class BoutiqueLotOutboxHandler
    implements OutboxWriteAccess, OutboxSyncHandler {
  final Dio _dio;
  final OutboxDao _outbox;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const BoutiqueLotOutboxHandler({
    required Dio dio,
    required OutboxDao outbox,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _dio = dio,
       _outbox = outbox,
       _extras = extras,
       _now = now;

  String get endpoint;

  /// Le corps à envoyer, sans `sentAt`.
  Map<String, dynamic> bodyOf(Map<String, dynamic> payload);

  /// Les identifiants dont on attend un résultat.
  List<String> idsOf(Map<String, dynamic> payload);

  /// Les types d'entrée plus anciens du même agrégat à laisser passer devant.
  Set<String> get waitsFor;

  /// L'écriture d'un collègue déconnecté peut-elle attendre sans nous retenir ?
  bool passesOthers(Map<String, dynamic> payload) => false;

  Future<void> onApplied(BoutiqueLotResult result, String schoolId, int nowMs);

  Future<void> onRejected(String id, String reason);

  static const String _waiting = 'En attente d\'un envoi précédent';

  /// Refus de droit rendus dans un lot en 200 : retenus, jamais perdus.
  static const Set<String> _permissionCodes = {'STOCK_ADJUST_FORBIDDEN'};

  static const Set<int> _transientStatuses = {401, 408, 409, 429};

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    final Map<String, dynamic> payload;
    final List<String> ids;
    try {
      payload = jsonDecode(entry.payload) as Map<String, dynamic>;
      ids = idsOf(payload);
    } catch (e) {
      return OutboxDispatchResult.failed('Payload illisible : $e');
    }
    if (await _outbox.hasOlderPending(
      entryId: entry.id,
      aggregateId: entry.aggregateId,
      types: waitsFor,
      ownAuthorOnly: passesOthers(payload),
    )) {
      return const OutboxDispatchResult.blocked(_waiting);
    }

    try {
      final response = await _dio.post<Object?>(
        endpoint,
        data: {...bodyOf(payload), 'sentAt': boutiqueWireInstant(_now())},
        options: Options(extra: _extras),
      );
      return await _settle(
        BoutiqueLotResult.listOf(response.data),
        ids,
        entry.schoolId ?? '',
      );
    } on DioException catch (e) {
      return _classify(e, ids);
    } catch (e) {
      // Échec local après un envoi peut-être pris en compte : le lot est
      // rejouable sur ses identifiants.
      return OutboxDispatchResult.retry(e.toString());
    }
  }

  Future<OutboxDispatchResult> _settle(
    List<BoutiqueLotResult> results,
    List<String> ids,
    String schoolId,
  ) async {
    final byId = {for (final result in results) result.id: result};
    OutboxDispatchResult? waiting;
    String? refusal;
    for (final id in ids) {
      final result = byId[id];
      if (result == null) {
        waiting = const OutboxDispatchResult.retry('Réponse incomplète');
      } else if (result.applied) {
        await onApplied(result, schoolId, _now());
      } else if (_permissionCodes.contains(result.code)) {
        waiting ??= const OutboxDispatchResult.permissionDenied();
      } else if (result.retryable) {
        waiting ??= OutboxDispatchResult.blocked(result.code ?? _waiting);
      } else {
        refusal = result.code ?? 'REJECTED';
        await onRejected(id, refusal);
      }
    }
    // Ce qui peut encore passer l'emporte : rejouer le lot est sans effet sur
    // les éléments déjà réglés.
    if (waiting != null) return waiting;
    return refusal == null
        ? const OutboxDispatchResult.acked()
        : OutboxDispatchResult.failed(refusal);
  }

  Future<OutboxDispatchResult> _classify(
    DioException e,
    List<String> ids,
  ) async {
    final status = e.response?.statusCode;
    final code = ApiErrorParser.detailCodeOf(e.response);
    final message = ApiErrorParser.serverMessageOf(e.response) ?? e.message;
    final reason = [
      code ?? (status == null ? 'réseau' : 'HTTP $status'),
      ?message,
    ].join(' — ');
    if (status == null ||
        status >= 500 ||
        _transientStatuses.contains(status)) {
      return OutboxDispatchResult.retry(reason);
    }
    if (isOutboxPermissionDenial(e)) {
      return const OutboxDispatchResult.permissionDenied();
    }
    for (final id in ids) {
      await onRejected(id, reason);
    }
    return OutboxDispatchResult.failed(reason);
  }
}

/// Réceptions et comptages. Un geste par appel, dans l'ordre pour un produit.
class BoutiqueStockGestureOutboxHandler extends BoutiqueLotOutboxHandler {
  final BoutiqueStockDao _dao;

  const BoutiqueStockGestureOutboxHandler({
    required BoutiqueStockDao dao,
    required super.dio,
    required super.outbox,
    required super.extras,
    super.now,
  }) : _dao = dao;

  @override
  String get aggregateType => BoutiqueStockDao.gestureAggregate;

  @override
  String get endpoint => AppConstants.syncBoutiqueStockGesturesEndpoint;

  @override
  Set<String> get waitsFor => const {BoutiqueStockDao.gestureAggregate};

  /// Le serveur range chaque geste à son heure. Seul l'inventaire a besoin du
  /// comptage de départ, peut-être fait par un autre.
  @override
  bool passesOthers(Map<String, dynamic> payload) =>
      (payload['gesture'] as Map<String, dynamic>)['kind'] !=
      StockGestureKind.inventory.wire;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) {
    try {
      final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
      return payload['needsAdjust'] == true
          ? kBoutiqueStockAdjustAccess
          : kBoutiqueStockWriteAccess;
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic> bodyOf(Map<String, dynamic> payload) => {
    'authorId': payload['authorId'],
    'gestures': [payload['gesture']],
  };

  @override
  List<String> idsOf(Map<String, dynamic> payload) => [
    (payload['gesture'] as Map<String, dynamic>)['id'] as String,
  ];

  @override
  Future<void> onApplied(
    BoutiqueLotResult result,
    String schoolId,
    int nowMs,
  ) => _dao.applyGestureAck(result, schoolId: schoolId, nowMs: nowMs);

  @override
  Future<void> onRejected(String id, String reason) =>
      _dao.markGestureFailed(id, reason);
}

/// Remises ultérieures. Elles attendent l'envoi de leur vente.
class BoutiqueDeliveryOutboxHandler extends BoutiqueLotOutboxHandler {
  final BoutiqueDeliveryDao _dao;

  const BoutiqueDeliveryOutboxHandler({
    required BoutiqueDeliveryDao dao,
    required super.dio,
    required super.outbox,
    required super.extras,
    super.now,
  }) : _dao = dao;

  @override
  String get aggregateType => BoutiqueDeliveryDao.aggregateType;

  @override
  String get endpoint => AppConstants.syncBoutiqueDeliveriesEndpoint;

  @override
  Set<String> get waitsFor => const {BoutiqueSaleWriteDao.aggregateType};

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kBoutiqueDeliverAccess;

  @override
  Map<String, dynamic> bodyOf(Map<String, dynamic> payload) => payload;

  @override
  List<String> idsOf(Map<String, dynamic> payload) => [
    for (final delivery in payload['deliveries'] as List<dynamic>)
      (delivery as Map<String, dynamic>)['id'] as String,
  ];

  @override
  Future<void> onApplied(
    BoutiqueLotResult result,
    String schoolId,
    int nowMs,
  ) => _dao.applyAck(result, schoolId: schoolId, nowMs: nowMs);

  @override
  Future<void> onRejected(String id, String reason) =>
      _dao.markFailed(id, reason);
}
