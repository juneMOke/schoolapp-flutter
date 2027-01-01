import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/pull_handler.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/dossier_change_bus.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_event_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/sync/dossier_event_api.dart';

/// Clé de routage du flux `enrollment.dossier-events` côté client.
const String kEnrollmentDossierEventsResource = 'enrollment_dossier_events';

/// La descente du journal du dossier (contrat §2.4), accordée par
/// `enrollment.read` comme les inscriptions (ADR-015). Curseur scopé par
/// école : une tablette réaffectée ne reprend pas l'autre là où elle s'était
/// arrêtée.
class DossierEventPullHandler implements PullHandler {
  final DossierEventApi _api;
  final KeysetPullRunner _runner;
  final DossierEventDao _dao;
  final DossierChangeBus _bus;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _extras;

  const DossierEventPullHandler({
    required DossierEventApi api,
    required KeysetPullRunner runner,
    required DossierEventDao dao,
    required DossierChangeBus bus,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> extras,
  }) : _api = api,
       _runner = runner,
       _dao = dao,
       _bus = bus,
       _currentUser = currentUser,
       _extras = extras;

  /// Une ligne pèse quelques centaines d'octets.
  static const int pageLimit = 500;

  static String cursorKey(String schoolId) =>
      '$kEnrollmentDossierEventsResource@$schoolId';

  @override
  String get resource => kEnrollmentDossierEventsResource;

  @override
  List<Perm> get requiredPermissions => const [Perm.enrollmentRead];

  @override
  bool get isBaseline => false;

  @override
  Future<PullOutcome> pull() async {
    final schoolId = _currentUser.schoolId;
    if (schoolId == null || schoolId.isEmpty) {
      return const PullOutcome.error('Aucune école courante');
    }
    final result = await _runner.run(
      cursorKey: cursorKey(schoolId),
      label: kEnrollmentDossierEventsResource,
      fetch: (cursor) => _api.pull(_extras, cursor, pageLimit),
      apply: (items, _) => _dao.applyPulled(items),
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
