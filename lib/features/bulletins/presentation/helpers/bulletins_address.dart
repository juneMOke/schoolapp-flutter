import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';

/// L'adresse des bulletins : `?classe=…&etape=…&eleve=…&apercu=…` (l'étape
/// choisie, le bulletin ouvert ou aperçu : l'id du bulletin scellé ou celui
/// de l'élève).
/// Un F5 ou une adresse partagée retrouve la même vue.
abstract final class BulletinsAddress {
  static const classe = 'classe';
  static const etape = 'etape';
  static const eleve = 'eleve';
  static const apercu = 'apercu';

  static ({
    String classroomId,
    String? uniteId,
    String? rowKey,
    String? previewKey,
  })?
  of(GoRouter? router) {
    if (router == null) return null;
    final classroomId = LocationQuery.read(router, classe);
    if (classroomId == null) return null;
    return (
      classroomId: classroomId,
      uniteId: LocationQuery.read(router, etape),
      rowKey: LocationQuery.read(router, eleve),
      previewKey: LocationQuery.read(router, apercu),
    );
  }

  static Map<String, String?> values(
    String? classroomId,
    String? uniteId, {
    String? rowKey,
    String? previewKey,
  }) => {
    classe: classroomId,
    etape: classroomId == null ? null : uniteId,
    eleve: classroomId == null || uniteId == null ? null : rowKey,
    apercu: classroomId == null || uniteId == null ? null : previewKey,
  };
}
