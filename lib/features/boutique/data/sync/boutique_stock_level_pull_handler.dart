import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_sync_models.dart';

const String kBoutiqueStockLevelsResource = 'boutique_stock_levels';

/// Le stock de la boutique, descendu par produit et taille (contrat §3.4).
class BoutiqueStockLevelPullHandler implements PullHandler {
  final Dio _dio;
  final KeysetPullRunner _runner;
  final BoutiqueStockDao _dao;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final Clock _now;

  const BoutiqueStockLevelPullHandler({
    required Dio dio,
    required KeysetPullRunner runner,
    required BoutiqueStockDao dao,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    Clock now = systemClock,
  }) : _dio = dio,
       _runner = runner,
       _dao = dao,
       _currentUser = currentUser,
       _extras = extras,
       _now = now;

  static const int pageLimit = 500;

  static String cursorKey(String schoolId) =>
      '$kBoutiqueStockLevelsResource@$schoolId';

  @override
  String get resource => kBoutiqueStockLevelsResource;

  @override
  List<Perm> get requiredPermissions => const [Perm.boutiqueCatalogRead];

  @override
  bool get isBaseline => false;

  Future<StockLevelPageDto> _fetch(String? cursor) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncBoutiqueStockLevelsEndpoint,
      queryParameters: {'cursor': ?cursor, 'limit': pageLimit},
      options: Options(extra: _extras),
    );
    return StockLevelPageDto.fromJson(response.data ?? const {});
  }

  @override
  Future<PullOutcome> pull() async {
    final schoolId = _currentUser.schoolId;
    if (schoolId == null || schoolId.isEmpty) {
      return const PullOutcome.error('Aucune école courante');
    }
    final result = await _runner.run(
      cursorKey: cursorKey(schoolId),
      label: kBoutiqueStockLevelsResource,
      fetch: _fetch,
      apply: (items, syncedAt) =>
          _dao.applyPulled(items, schoolId: schoolId, nowMs: syncedAt),
    );
    final serverMs = result.fold((_) => null, (o) => o.serverTimeMs);
    if (serverMs != null) {
      await _dao.saveClockSkew(serverMs: serverMs, nowMs: _now());
    }
    return result.fold(
      (failure) => PullOutcome.error(failure.toString()),
      (outcome) => outcome.notModified
          ? const PullOutcome.notModified()
          : PullOutcome.updated(
              upserted: outcome.upserted,
              serverTimeMs: outcome.serverTimeMs,
            ),
    );
  }
}
