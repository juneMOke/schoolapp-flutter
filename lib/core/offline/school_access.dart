import 'dart:async';

/// Les écoles dont le serveur vient de retirer l'accès à ce compte.
///
/// La synchronisation s'arrête pour l'école concernée ; ses données et sa file
/// restent. Le constat **expire** : l'accès peut être rendu, et rien d'autre
/// qu'un nouvel essai ne l'apprendrait.
class SchoolAccess {
  final int Function() _now;
  final Map<String, int> _revokedAt = {};
  final StreamController<String> _revocations =
      StreamController<String>.broadcast();

  SchoolAccess({int Function()? now})
    : _now = now ?? (() => DateTime.now().millisecondsSinceEpoch);

  static const int _retryAfterMs = 5 * 60 * 1000;

  /// En-tête posé par le serveur sur un refus d'accès à l'école du jeton.
  static const String header = 'X-School-Access';
  static const String revokedValue = 'REVOKED';
  static const String notAllowedCode = 'SCHOOL_NOT_ALLOWED';

  /// L'identifiant de chaque école dont l'accès vient d'être retiré.
  Stream<String> get revocations => _revocations.stream;

  bool isRevoked(String? schoolId) {
    final at = _revokedAt[schoolId];
    if (at == null) return false;
    final elapsed = _now() - at;
    return elapsed >= 0 && elapsed < _retryAfterMs;
  }

  void markRevoked(String? schoolId) {
    if (schoolId == null || schoolId.isEmpty) return;
    final known = isRevoked(schoolId);
    _revokedAt[schoolId] = _now();
    if (!known) _revocations.add(schoolId);
  }

  void markAllowed(String? schoolId) => _revokedAt.remove(schoolId);
}
