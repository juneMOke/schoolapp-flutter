import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';

/// Lectures de la sonde des tuteurs à la saisie (R13, R15), sur les parents
/// déjà connus de la tablette. Lecture seule.
class GuardianProbeDao {
  final Database _db;

  const GuardianProbeDao(this._db);

  /// Le parent qui porte déjà [phone] (principal ou secondaire), hors
  /// [excludedId]. Comparaison sur l'E.164 canonique complet.
  Future<LocalParent?> ownerOfPhone(String phone, {String? excludedId}) async {
    final id = await findParentIdByPhone(_db, phone, excludedId: excludedId);
    return id == null ? null : _parent(id);
  }

  /// Un parent de même nom, post-nom et prénom (casse et espaces repliés),
  /// hors [excludedId] — R15, simple alerte. Rien sans les trois noms : un
  /// nom seul rapprocherait des familles entières.
  Future<LocalParent?> homonymOf({
    required String lastName,
    required String surname,
    required String firstName,
    String? excludedId,
  }) async {
    String norm(String value) => value.trim().toLowerCase();
    if ([lastName, surname, firstName].any((v) => v.trim().isEmpty)) {
      return null;
    }
    final rows = await _db.rawQuery(
      'SELECT id FROM parents '
      ' WHERE LOWER(TRIM(last_name)) = ? '
      "   AND LOWER(TRIM(COALESCE(surname, ''))) = ? "
      '   AND LOWER(TRIM(first_name)) = ? '
      '${excludedId == null ? '' : 'AND id != ? '}'
      ' LIMIT 1',
      [norm(lastName), norm(surname), norm(firstName), ?excludedId],
    );
    return rows.isEmpty ? null : _parent(rows.first['id'] as String);
  }

  Future<LocalParent?> _parent(String id) async {
    final rows = await _db.query(
      'parents',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ParentLocalModel.fromMap(rows.first).toEntity(
      OfflineRelationshipType.other,
      secondaryPhones: await secondaryPhonesOf(_db, id),
    );
  }
}
