import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Le professeur que la direction consulte dans le module Cours, gardé sur
/// l'appareil pour chaque école et partagé par ses écrans.
class TeacherViewMemory {
  static const _prefix = 'ui.courses_teacher.';

  final FlutterSecureStorage _storage;
  final String? Function() _schoolId;

  const TeacherViewMemory(this._storage, {required String? Function() schoolId})
    : _schoolId = schoolId;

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
  /// `null` : le compte est revenu à son propre emploi du temps.
  Future<void> write(String? teacherId) async {
    final schoolId = _schoolId();
    if (schoolId == null) return;
    try {
      await _storage.write(key: '$_prefix$schoolId', value: teacherId);
    } catch (_) {}
  }
}
