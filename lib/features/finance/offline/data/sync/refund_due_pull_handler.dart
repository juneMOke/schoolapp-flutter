import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/refund_due_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/refund_due_dto.dart';

/// Clé de routage du flux `finance.refund-dues` côté client.
const String kRefundDuesResource = 'refund_dues';

/// La descente des remboursements à faire (contrat §1.6), sous le droit des
/// créances. Curseur scopé par école.
class RefundDuePullHandler implements PullHandler {
  final Dio _dio;
  final KeysetPullRunner _runner;
  final RefundDueDao _dao;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;
  final int Function() _now;

  const RefundDuePullHandler({
    required Dio dio,
    required KeysetPullRunner runner,
    required RefundDueDao dao,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
    required int Function() now,
  }) : _dio = dio,
       _runner = runner,
       _dao = dao,
       _currentUser = currentUser,
       _extras = extras,
       _now = now;

  static const int pageLimit = 500;

  static String cursorKey(String schoolId) => '$kRefundDuesResource@$schoolId';

  @override
  String get resource => kRefundDuesResource;

  @override
  List<Perm> get requiredPermissions => const [Perm.financeChargeRead];

  @override
  bool get isBaseline => false;

  /// Un 304 remonte en `DioException`, comme le lit `KeysetPullRunner`.
  Future<RefundDuePageDto> _fetch(String? cursor) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncRefundDuesEndpoint,
      queryParameters: {'cursor': ?cursor, 'limit': pageLimit},
      options: Options(extra: _extras),
    );
    return RefundDuePageDto.fromJson(response.data ?? const {});
  }

  @override
  Future<PullOutcome> pull() async {
    final schoolId = _currentUser.schoolId;
    if (schoolId == null || schoolId.isEmpty) {
      return const PullOutcome.error('Aucune école courante');
    }
    final result = await _runner.run(
      cursorKey: cursorKey(schoolId),
      label: kRefundDuesResource,
      fetch: _fetch,
      apply: (items, _) => _dao.applyPulled(items, _now()),
    );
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
