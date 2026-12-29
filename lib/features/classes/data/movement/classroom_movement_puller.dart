import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_api.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sync_dao.dart';

/// Clé de routage du flux `classroom.movements` côté client.
const String kClassroomMovementsResource = 'classroom_movements';

/// L'année courante de l'école, telle que le référentiel local la connaît.
typedef CurrentAcademicYearOf = Future<String?> Function(String schoolId);

/// Descend l'historique des mouvements de l'année courante.
class ClassroomMovementPullHandler implements PullHandler {
  final ClassroomMovementApi _api;
  final KeysetPullRunner _runner;
  final ClassroomMovementSyncDao _sync;
  final ClassroomMovementChangeBus _bus;
  final CurrentUserContext _currentUser;
  final CurrentAcademicYearOf _currentYear;
  final Map<String, dynamic> _requiredAuth;

  const ClassroomMovementPullHandler({
    required ClassroomMovementApi api,
    required KeysetPullRunner runner,
    required ClassroomMovementSyncDao sync,
    required ClassroomMovementChangeBus bus,
    required CurrentUserContext currentUser,
    required CurrentAcademicYearOf currentYear,
    required Map<String, dynamic> requiredAuth,
  }) : _api = api,
       _runner = runner,
       _sync = sync,
       _bus = bus,
       _currentUser = currentUser,
       _currentYear = currentYear,
       _requiredAuth = requiredAuth;

  /// Un mouvement porte jusqu'à 500 élèves : des pages courtes.
  static const int pageLimit = 100;

  /// Un curseur ne vaut que pour l'école et l'année qui l'ont produit.
  static String cursorKey(String schoolId, String academicYearId) =>
      '$kClassroomMovementsResource@$schoolId:$academicYearId';

  @override
  String get resource => kClassroomMovementsResource;

  @override
  List<Perm> get requiredPermissions => const [Perm.classroomRead];

  @override
  bool get isBaseline => false;

  @override
  Future<PullOutcome> pull() async {
    final schoolId = _currentUser.schoolId;
    if (schoolId == null || schoolId.isEmpty) {
      return const PullOutcome.error('Aucune école courante');
    }
    final yearId = await _currentYear(schoolId);
    if (yearId == null || yearId.isEmpty) {
      return const PullOutcome.error('Année courante indisponible');
    }
    final Either<Failure, KeysetPullResult> result = await _runner.run(
      cursorKey: cursorKey(schoolId, yearId),
      label: kClassroomMovementsResource,
      fetch: (cursor) => _api.pull(
        _requiredAuth,
        academicYearId: yearId,
        cursor: cursor,
        limit: pageLimit,
      ),
      apply: _sync.applyPulled,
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
