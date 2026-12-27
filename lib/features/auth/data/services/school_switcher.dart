import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/auth/data/services/auth_session_manager.dart';
import 'package:school_app_flutter/features/auth/data/services/token_refresher.dart';
import 'package:school_app_flutter/features/auth/domain/entities/auth_session.dart';

/// Une école prête à s'ouvrir : tout ce qui pouvait échouer sur le réseau est
/// derrière nous, et l'école de départ est encore ouverte.
class SchoolEntry {
  final String schoolId;
  final int generation;

  /// Jetons neufs, ou `null` pour une ouverture hors ligne.
  final AuthSession? fresh;

  const SchoolEntry({
    required this.schoolId,
    required this.generation,
    this.fresh,
  });
}

/// La bascule d'école, en deux temps : [prepare] parle au serveur sans rien
/// changer ici ; [enter] ferme l'école de départ et ouvre l'autre. Entre les
/// deux, l'appelant ferme les écrans — un écran de A resté ouvert écrirait dans
/// la base de B.
class SchoolSwitcher {
  final TokenRefresher _tokens;
  final AuthSessionManager _sessions;
  final ConnectivityService _connectivity;

  const SchoolSwitcher({
    required TokenRefresher tokens,
    required AuthSessionManager sessions,
    required ConnectivityService connectivity,
  }) : _tokens = tokens,
       _sessions = sessions,
       _connectivity = connectivity;

  /// En ligne, demande TOUJOURS les jetons de [schoolId], même si ceux en place
  /// sont déjà les siens : c'est cet appel qui date « Ouverte en dernier ».
  Future<Either<Failure, SchoolEntry>> prepare(String schoolId) async {
    final generation = _sessions.generation;
    if (await _isOnline()) {
      final requested = await _tokens.requestSchool(schoolId);
      final failure = requested.fold((f) => f, (_) => null);
      if (failure is! NetworkFailure) {
        return requested.map(
          (fresh) => SchoolEntry(
            schoolId: schoolId,
            generation: generation,
            fresh: fresh,
          ),
        );
      }
    }
    if (!await _sessions.canOpenOffline(schoolId)) {
      return const Left(SchoolNotOnDeviceFailure());
    }
    return Right(SchoolEntry(schoolId: schoolId, generation: generation));
  }

  Future<Either<Failure, AuthSession>> enter(SchoolEntry entry) =>
      _sessions.openSchool(
        entry.schoolId,
        fresh: entry.fresh,
        ifGeneration: entry.generation,
      );

  Future<bool> _isOnline() async {
    try {
      return await _connectivity.isOnline();
    } catch (_) {
      return true;
    }
  }
}
