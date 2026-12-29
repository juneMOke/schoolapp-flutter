import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// La dernière classe consultée, gardée sur l'appareil pour chaque école.
///
/// Dans le stockage sécurisé, comme la préférence de la barre latérale : c'est
/// le seul magasin de préférences présent sur toutes les plateformes.
class TimetableClassMemory {
  static const _prefix = 'ui.timetable_class.';

  final FlutterSecureStorage _storage;
  final String? Function() _schoolId;

  const TimetableClassMemory(
    this._storage, {
    required String? Function() schoolId,
  }) : _schoolId = schoolId;

  Future<String?> read() async {
    final schoolId = _schoolId();
    if (schoolId == null) return null;
    try {
      return await _storage.read(key: '$_prefix$schoolId');
    } catch (_) {
      return null;
    }
  }

  /// Une écriture en échec n'empêche rien : le choix reste à l'écran.
  Future<void> write(String classroomId) async {
    final schoolId = _schoolId();
    if (schoolId == null) return;
    try {
      await _storage.write(key: '$_prefix$schoolId', value: classroomId);
    } catch (_) {}
  }
}
