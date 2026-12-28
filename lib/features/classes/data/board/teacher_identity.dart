import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';

/// La fiche enseignant du compte connecté, dans l'école ouverte.
///
/// Un titulaire sans cours n'a rien d'autre sur la tablette qui le relie à sa
/// classe. L'identifiant est gardé par compte dans la base de l'école, pour
/// tenir hors ligne.
class TeacherIdentity {
  static const _resource = 'teacher_identity';

  final Dio _dio;
  final SyncMetaDao _meta;
  final CurrentUserContext _currentUser;
  final Map<String, dynamic> _requiredAuth;
  final int Function() _now;

  const TeacherIdentity({
    required Dio dio,
    required SyncMetaDao meta,
    required CurrentUserContext currentUser,
    required Map<String, dynamic> requiredAuth,
    required int Function() now,
  }) : _dio = dio,
       _meta = meta,
       _currentUser = currentUser,
       _requiredAuth = requiredAuth,
       _now = now;

  static String keyOf(String uid) => '$_resource@$uid';

  /// Redemande la fiche ; vrai si elle a changé. Ne lève jamais.
  ///
  /// Seule une réponse du serveur qui dit « aucune fiche » efface : réseau
  /// coupé, refus ou serveur plus ancien gardent la dernière valeur connue.
  Future<bool> refresh() async {
    final uid = _currentUser.uid;
    if (uid == null) return false;
    final session = _currentUser.generation;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        AppConstants.currentTeacherEndpoint,
        options: Options(extra: _requiredAuth),
      );
      final body = response.data;
      if (body == null || !body.containsKey('teacherId')) return false;
      final known = await _meta.getCursor(keyOf(uid));
      final teacherId = body['teacherId'] as String?;
      // Une autre école est ouverte : sa base n'est pas celle de la réponse.
      if (session != _currentUser.generation || teacherId == known) {
        return false;
      }
      await _meta.setCursor(keyOf(uid), cursor: teacherId, syncedAt: _now());
      return true;
    } catch (_) {
      return false;
    }
  }
}
