import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';

/// L'adresse des bulletins : `?classe=…&etape=…` (l'étape ou la période
/// choisie). Un F5 ou une adresse partagée retrouve la même vue.
abstract final class BulletinsAddress {
  static const classe = 'classe';
  static const etape = 'etape';

  static ({String classroomId, String? uniteId})? of(GoRouter? router) {
    if (router == null) return null;
    final classroomId = LocationQuery.read(router, classe);
    if (classroomId == null) return null;
    return (
      classroomId: classroomId,
      uniteId: LocationQuery.read(router, etape),
    );
  }

  static Map<String, String?> values(String? classroomId, String? uniteId) => {
    classe: classroomId,
    etape: classroomId == null ? null : uniteId,
  };
}
