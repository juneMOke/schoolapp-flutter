import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/owner_scope.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_programme_pull_writer.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_sync_api.dart';

const String kTeacherProgrammesResource = 'academics_programmes';
const String kPreparationsResource = 'academics_preparations';
const String kLeconVersionsResource = 'academics_lecon_versions';

/// Le flux des suivis, un curseur par cours.
const String kLeconSuivisResourcePrefix = 'academics_lecon_suivis';

/// Le flux des objectifs cochés, un curseur par cours.
const String kObjectifsAtteintsResourcePrefix = 'academics_objectifs_atteints';

/// Les programmes de l'enseignant, entiers, sous ETag. Le jeton est scopé au
/// compte : deux enseignants d'une tablette n'ont pas les mêmes programmes.
class TeacherProgrammesPullHandler implements PullHandler {
  final TeacherProgrammeSyncApi _api;
  final TeacherProgrammePullWriter _writer;
  final SyncMetaDao _meta;
  final CurrentUserContext _currentUser;
  final Clock _now;

  const TeacherProgrammesPullHandler({
    required TeacherProgrammeSyncApi api,
    required TeacherProgrammePullWriter writer,
    required SyncMetaDao meta,
    required CurrentUserContext currentUser,
    Clock now = systemClock,
  }) : _api = api,
       _writer = writer,
       _meta = meta,
       _currentUser = currentUser,
       _now = now;

  @override
  String get resource => kTeacherProgrammesResource;

  @override
  List<Perm> get requiredPermissions => const [Perm.academicsCourseRead];

  @override
  bool get isBaseline => false;

  @override
  Future<PullOutcome> pull() async {
    final requestedAt = _now();
    final owner = _currentUser.uid;
    final key = scopedResource(kTeacherProgrammesResource, owner);
    final stored = await _meta.getCursor(key);
    try {
      final response = await _api.pullProgrammes(stored);
      final written = await _writer.replaceProgrammes(
        response.bundle,
        ownerUid: owner,
        requestedAtMs: requestedAt,
        nowMs: _now(),
      );
      await _meta.setCursor(key, cursor: response.etag, syncedAt: requestedAt);
      return PullOutcome.updated(upserted: written);
    } on DioException catch (e) {
      switch (e.response?.statusCode) {
        case 304:
          await _meta.setCursor(key, cursor: stored, syncedAt: requestedAt);
          return const PullOutcome.notModified();
        // Compte qui n'est lié à aucun enseignant.
        case 404:
          return const PullOutcome.notModified();
      }
      return PullOutcome.error(e.message ?? e.toString());
    } catch (e) {
      return PullOutcome.error(e.toString());
    }
  }
}

/// Un flux de l'enseignant à curseur unique, scopé au compte : préparations,
/// versions de leçon.
class TeacherOwnedPullHandler<I> implements PullHandler {
  static const int pageLimit = 100;

  @override
  final String resource;
  final KeysetPullRunner _runner;
  final CurrentUserContext _currentUser;
  final Future<KeysetPageDto<I>> Function(String? cursor) _fetch;
  final Future<int> Function(List<I> items, String? ownerUid, int nowMs) _apply;

  const TeacherOwnedPullHandler({
    required this.resource,
    required KeysetPullRunner runner,
    required CurrentUserContext currentUser,
    required Future<KeysetPageDto<I>> Function(String? cursor) fetch,
    required Future<int> Function(List<I>, String?, int) apply,
  }) : _runner = runner,
       _currentUser = currentUser,
       _fetch = fetch,
       _apply = apply;

  @override
  List<Perm> get requiredPermissions => const [Perm.academicsCourseRead];

  @override
  bool get isBaseline => false;

  @override
  Future<PullOutcome> pull() async {
    final owner = _currentUser.uid;
    final result = await _runner.run<I>(
      cursorKey: scopedResource(resource, owner),
      label: resource,
      fetch: _fetch,
      apply: (items, nowMs) => _apply(items, owner, nowMs),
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
