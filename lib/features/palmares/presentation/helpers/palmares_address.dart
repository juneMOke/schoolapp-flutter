import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';

/// L'adresse du palmarès : `?classe=…&portee=…&cible=…`. Un F5 retrouve la
/// question posée.
abstract final class PalmaresAddress {
  static const classe = 'classe';
  static const portee = 'portee';
  static const cible = 'cible';

  static PalmaresQuery? queryOf(GoRouter? router) {
    if (router == null) return null;
    final classroomId = LocationQuery.read(router, classe);
    if (classroomId == null) return null;
    final scope =
        PalmaresPortee.tryParse(LocationQuery.read(router, portee)) ??
        PalmaresPortee.annee;
    final id = LocationQuery.read(router, cible);
    // Une portée fine sans cible retombe sur l'année : le serveur la refuserait.
    if (scope != PalmaresPortee.annee && id == null) {
      return PalmaresQuery(classroomId: classroomId);
    }
    return PalmaresQuery(classroomId: classroomId, portee: scope, id: id);
  }

  static Map<String, String?> of(PalmaresQuery? query) => {
    classe: query?.classroomId,
    portee: query == null || query.portee == PalmaresPortee.annee
        ? null
        : query.portee.name,
    cible: query?.portee == PalmaresPortee.annee ? null : query?.id,
  };
}
