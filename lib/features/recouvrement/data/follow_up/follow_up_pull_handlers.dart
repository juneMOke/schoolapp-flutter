import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/follow_up_sync_support.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/payment_promise_dao.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_api.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_change_bus.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_dto.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_mark_dao.dart';

/// L'année dont on tire les flux : l'année courante de l'école, lue dans le
/// référentiel local. `null` tant qu'il n'est pas descendu.
typedef CurrentYearResolver = Future<String?> Function(String schoolId);

/// La descente d'un flux du suivi (Recouvrement v3, § 2) : **par année**
/// (`academicYearId` exigé, 400 sinon), levées et annulées comprises, sans
/// état — la tablette le calcule sur ses créances.
class FollowUpPullHandler<I> implements PullHandler {
  @override
  final String resource;
  final KeysetPullRunner _runner;
  final Future<KeysetPageDto<I>> Function(String yearId, String? cursor) _fetch;
  final Future<int> Function(List<I> items, String schoolId, int nowMs) _apply;
  final RecoveryFollowUpChangeBus _bus;
  final CurrentUserContext _currentUser;
  final CurrentYearResolver _currentYear;

  const FollowUpPullHandler._({
    required this.resource,
    required KeysetPullRunner runner,
    required Future<KeysetPageDto<I>> Function(String, String?) fetch,
    required Future<int> Function(List<I>, String, int) apply,
    required RecoveryFollowUpChangeBus bus,
    required CurrentUserContext currentUser,
    required CurrentYearResolver currentYear,
  }) : _runner = runner,
       _fetch = fetch,
       _apply = apply,
       _bus = bus,
       _currentUser = currentUser,
       _currentYear = currentYear;

  /// Une marque pèse une centaine d'octets.
  static const int pageLimit = 500;

  static FollowUpPullHandler<RecoveryMarkDeltaDto> marks({
    required RecoveryFollowUpApi api,
    required RecoveryMarkDao dao,
    required KeysetPullRunner runner,
    required RecoveryFollowUpChangeBus bus,
    required CurrentUserContext currentUser,
    required CurrentYearResolver currentYear,
    required Map<String, dynamic> extras,
  }) => FollowUpPullHandler<RecoveryMarkDeltaDto>._(
    resource: kRecoveryMarksResource,
    runner: runner,
    fetch: (year, cursor) => api.pullMarks(
      extras,
      academicYearId: year,
      cursor: cursor,
      limit: pageLimit,
    ),
    apply: (items, school, nowMs) =>
        dao.applyPulled(items, schoolId: school, nowMs: nowMs),
    bus: bus,
    currentUser: currentUser,
    currentYear: currentYear,
  );

  static FollowUpPullHandler<PaymentPromiseDeltaDto> promises({
    required RecoveryFollowUpApi api,
    required PaymentPromiseDao dao,
    required KeysetPullRunner runner,
    required RecoveryFollowUpChangeBus bus,
    required CurrentUserContext currentUser,
    required CurrentYearResolver currentYear,
    required Map<String, dynamic> extras,
  }) => FollowUpPullHandler<PaymentPromiseDeltaDto>._(
    resource: kPaymentPromisesResource,
    runner: runner,
    fetch: (year, cursor) => api.pullPromises(
      extras,
      academicYearId: year,
      cursor: cursor,
      limit: pageLimit,
    ),
    apply: (items, school, nowMs) =>
        dao.applyPulled(items, schoolId: school, nowMs: nowMs),
    bus: bus,
    currentUser: currentUser,
    currentYear: currentYear,
  );

  /// Curseur scopé par école et par année : changer d'année ne reprend pas
  /// l'autre là où elle s'était arrêtée.
  static String cursorKey(String resource, String schoolId, String yearId) =>
      '$resource@$schoolId@$yearId';

  @override
  List<Perm> get requiredPermissions => const [Perm.financeChargeRead];

  @override
  bool get isBaseline => false;

  @override
  Future<PullOutcome> pull() async {
    final schoolId = _currentUser.schoolId;
    if (schoolId == null || schoolId.isEmpty) {
      return const PullOutcome.error('Aucune session active');
    }
    final yearId = await _currentYear(schoolId);
    if (yearId == null || yearId.isEmpty) {
      return const PullOutcome.error(
        'Année courante indisponible (référentiel local non chargé)',
      );
    }
    final Either<Failure, KeysetPullResult> result = await _runner.run<I>(
      cursorKey: cursorKey(resource, schoolId, yearId),
      label: resource,
      fetch: (cursor) => _fetch(yearId, cursor),
      apply: (items, nowMs) => _apply(items, schoolId, nowMs),
    );
    return result.fold((failure) => PullOutcome.error(failure.toString()), (
      outcome,
    ) {
      if (outcome.notModified) return const PullOutcome.notModified();
      _bus.emitAll();
      return PullOutcome.updated(
        upserted: outcome.upserted,
        serverTimeMs: outcome.serverTimeMs,
      );
    });
  }
}
