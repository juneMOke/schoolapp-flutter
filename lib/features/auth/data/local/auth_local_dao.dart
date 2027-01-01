import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/auth/data/local/auth_local_models.dart';
import 'package:school_app_flutter/features/auth/data/session_permissions.dart';

/// Accès aux tables `auth_local` (ADR-010 §5) : profil vu online, vérificateur,
/// session locale et garde d'horloge. Purement stockage — la politique (fraîcheur,
/// révocation, ordre flush-avant-wipe) vit dans les couches supérieures.
///
/// **Invariant de wipe (D-09/D-11)** : [wipeSession] efface la session et
/// détache le `session_started_at` de l'utilisateur, mais **jamais**
/// [auth_local_user] (invariant « vu sur ce device », D-01) ni l'outbox.
class AuthLocalDao {
  final DatabaseExecutor _db;

  const AuthLocalDao(this._db);

  static const String userTable = 'auth_local_user';
  static const String sessionTable = 'auth_local_session';
  static const String membershipTable = 'auth_local_membership';

  // ── auth_local_user ────────────────────────────────────────────────────────

  /// Insère ou met à jour l'enregistrement utilisateur (login online). Le
  /// vérificateur et `user_version` sont réécrits à chaque login online — ils
  /// suivent un éventuel changement de mot de passe / de rôle serveur.
  ///
  /// Range aussi le rôle et les droits de l'école de [user] : se connecter dans
  /// une école, c'est l'ouvrir sur cet appareil.
  Future<void> upsertUser(AuthLocalUserRecord user) async {
    await _db.insert(
      userTable,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    if (user.schoolId.isEmpty) return;
    await _writeMembership(
      AuthLocalMembershipRecord(
        userId: user.userId,
        schoolId: user.schoolId,
        role: user.role,
        permissions: user.permissions,
        lastOpenedAt: user.sessionStartedAt ?? user.lastServerSeenAt,
      ),
    );
  }

  // ── auth_local_membership ──────────────────────────────────────────────────

  Future<void> _writeMembership(AuthLocalMembershipRecord membership) =>
      _db.insert(
        membershipTable,
        membership.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  /// Range [membership] et en fait la dernière école ouverte du compte — celle
  /// qu'une connexion hors ligne rouvrira.
  Future<void> openMembership(AuthLocalMembershipRecord membership) async {
    await _writeMembership(membership);
    await _db.update(
      userTable,
      {
        'school_id': membership.schoolId,
        'role': membership.role,
        'permissions': membership.toMap()['permissions'],
      },
      where: 'user_id = ?',
      whereArgs: [membership.userId],
    );
  }

  /// L'école [schoolId] telle que ce compte la connaît ici, ou `null` s'il ne
  /// l'a jamais ouverte sur cet appareil.
  Future<AuthLocalMembershipRecord?> getMembership(
    String userId,
    String schoolId,
  ) async {
    final rows = await _db.query(
      membershipTable,
      where: 'user_id = ? AND school_id = ?',
      whereArgs: [userId, schoolId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AuthLocalMembershipRecord.fromMap(rows.first);
  }

  /// Les écoles déjà ouvertes ici par ce compte, la plus récente d'abord.
  Future<List<AuthLocalMembershipRecord>> getMemberships(String userId) async =>
      [
        for (final row in await _db.query(
          membershipTable,
          where: 'user_id = ?',
          whereArgs: [userId],
          orderBy: 'last_opened_at DESC, school_id ASC',
        ))
          AuthLocalMembershipRecord.fromMap(row),
      ];

  Future<AuthLocalUserRecord?> getUserByEmail(String email) async {
    final rows = await _db.query(
      userTable,
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AuthLocalUserRecord.fromMap(rows.first);
  }

  Future<AuthLocalUserRecord?> getUser(String userId) async {
    final rows = await _db.query(
      userTable,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AuthLocalUserRecord.fromMap(rows.first);
  }

  /// Utilisateur de la session courante (join `auth_local_session` → user), ou
  /// null si aucune session active.
  ///
  /// Rendu **avec le rôle et les droits de l'école ouverte**, jamais ceux d'une
  /// autre école du compte.
  Future<AuthLocalUserRecord?> getSessionUser() async {
    final session = await getSession();
    if (session == null) return null;
    final user = await getUser(session.userId);
    final schoolId = session.schoolId;
    if (user == null || schoolId == null || schoolId.isEmpty) return user;
    final membership = await getMembership(user.userId, schoolId);
    if (membership != null) return user.inSchool(membership);
    if (user.schoolId == schoolId) return user;
    // École ouverte sans rattachement rangé : aucun droit plutôt que ceux
    // d'une autre école.
    return user.inSchool(
      AuthLocalMembershipRecord(
        userId: user.userId,
        schoolId: schoolId,
        role: '',
        permissions: const [],
        lastOpenedAt: 0,
      ),
    );
  }

  /// Avance l'ancre temporelle serveur (D-07). `ms` = header `Date` du serveur,
  /// jamais l'horloge device.
  Future<void> updateLastServerSeen(String userId, int ms) async {
    await _db.update(
      userTable,
      {'last_server_seen_at': ms},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Met à jour la valeur de révocation connue localement (login/refresh).
  Future<void> updateUserVersion(String userId, int version) async {
    await _db.update(
      userTable,
      {'user_version': version},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Avance la borne offline par utilisateur (amendement m4) : posée à chaque
  /// contact online porteur d'une borne refresh (login online, refresh rotatif).
  /// Jamais appelée offline — le temps ne peut que dégrader (D-08).
  Future<void> updateRefreshExpiresAt(String userId, int ms) async {
    await _db.update(
      userTable,
      {'refresh_expires_at': ms},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Réécrit les permissions du compte (ADR-014 §4) à chaque contact serveur
  /// qui en porte — login online et refresh. Le dernier mot du serveur fait
  /// foi, y compris l'ensemble vide : un compte dépouillé de ses droits doit
  /// les perdre aussi hors ligne.
  ///
  /// Ne rien faire sur `null` : la réponse ne portait pas le champ, elle ne dit
  /// donc rien de ce compte. Écrire ici effacerait une copie durable valide au
  /// premier contact d'un backend qui ignore encore ADR-014.
  ///
  /// Les droits sont ceux de [schoolId] : la copie du compte ne suit que si
  /// c'est bien sa dernière école ouverte.
  Future<void> updatePermissions(
    String userId,
    List<String>? permissions, {
    required String schoolId,
  }) async {
    if (permissions == null) return;
    final values = {'permissions': SessionPermissions.encode(permissions)};
    for (final table in const [membershipTable, userTable]) {
      await _db.update(
        table,
        values,
        where: 'user_id = ? AND school_id = ?',
        whereArgs: [userId, schoolId],
      );
    }
  }

  /// Brûle la fenêtre offline du compte (révocation D-09 / refresh rejeté
  /// définitivement) : le prochain login de ce compte devra être online.
  Future<void> clearRefreshExpiresAt(String userId) async {
    await _db.update(
      userTable,
      {'refresh_expires_at': null},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // ── auth_local_session (singleton id = 1) ────────────────────────────────────

  Future<void> upsertSession(AuthLocalSessionRecord session) async {
    await _db.insert(
      sessionTable,
      session.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AuthLocalSessionRecord?> getSession() async {
    final rows = await _db.query(sessionTable, where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return AuthLocalSessionRecord.fromMap(rows.first);
  }

  Future<void> setChoosingSchool(bool choosing) => _db.update(sessionTable, {
    'choosing_school': choosing ? 1 : 0,
  }, where: 'id = 1');

  Future<void> updateDegradedMode(SessionMode mode, {required int at}) async {
    await _db.update(sessionTable, {
      'degraded_mode': mode.wire,
      'last_evaluated_at': at,
    }, where: 'id = 1');
  }

  /// Wipe de session (révocation D-09) : supprime la ligne de session et
  /// détache `session_started_at`. **Ne touche ni `auth_local_user` ni
  /// l'outbox** (D-11). L'utilisateur reste « vu sur ce device » → re-login
  /// online puis offline possible.
  Future<void> wipeSession(String userId) async {
    await _db.delete(sessionTable, where: 'id = 1');
    await _db.update(
      userTable,
      {'session_started_at': null},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Ouvre une session locale : pose `session_started_at` sur l'utilisateur.
  Future<void> markSessionStarted(String userId, {required int at}) async {
    await _db.update(
      userTable,
      {'session_started_at': at},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}
