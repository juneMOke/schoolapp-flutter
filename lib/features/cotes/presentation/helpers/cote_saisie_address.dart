import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/list/cote_student_query.dart';

/// L'adresse de la Saisie des notes :
/// `?classe=…&vue=…&cours=…&etape=…&portee=…&cible=…&eleve=…&recherche=…&filtre=…`.
/// Un F5 retrouve la classe, la vue (la fiche d'un cours à une étape, ou le
/// bulletin d'un élève), et la liste telle qu'on l'avait filtrée.
abstract final class CoteSaisieAddress {
  static const classe = 'classe';
  static const portee = 'portee';
  static const cible = 'cible';
  static const eleve = 'eleve';
  static const recherche = 'recherche';
  static const filtre = 'filtre';
  static const vue = 'vue';
  static const cours = 'cours';
  static const etape = 'etape';

  /// Tout retirer : plus de classe ouverte.
  static const Map<String, String?> cleared = {
    classe: null,
    portee: null,
    cible: null,
    eleve: null,
    recherche: null,
    filtre: null,
    // La vue suit l'utilisateur d'une classe à l'autre ; le cours, non.
    cours: null,
    etape: null,
  };

  static CoteScope? scopeOf(GoRouter router) {
    final value = LocationQuery.read(router, portee);
    final match = CotePortee.values.where((p) => p.name == value).firstOrNull;
    if (match == null) return null;
    return CoteScope(portee: match, cibleId: LocationQuery.read(router, cible));
  }

  /// La recherche et le filtre de l'adresse ; un filtre inconnu vaut « tous ».
  static CoteStudentQuery queryOf(GoRouter? router) {
    if (router == null) return CoteStudentQuery();
    final value = LocationQuery.read(router, filtre);
    return CoteStudentQuery(
      text: LocationQuery.read(router, recherche) ?? '',
      filter:
          CoteStudentFilter.values.where((f) => f.name == value).firstOrNull ??
          CoteStudentFilter.all,
    );
  }

  /// « Tous » et la recherche vide ne s'écrivent pas : l'adresse reste courte.
  static Map<String, String?> ofQuery(CoteStudentQuery query) => {
    recherche: query.text.isEmpty ? null : query.text,
    filtre: query.filter == CoteStudentFilter.all ? null : query.filter.name,
  };

  /// La vue de l'adresse ; sans elle, la fiche d'un cours.
  static CoteCourseSelection selectionOf(GoRouter? router) {
    if (router == null) return CoteCourseSelection();
    final value = LocationQuery.read(router, vue);
    return CoteCourseSelection(
      view:
          CoteSaisieView.values.where((v) => v.name == value).firstOrNull ??
          CoteSaisieView.cours,
      coursId: LocationQuery.read(router, cours),
      unitId: LocationQuery.read(router, etape),
    );
  }

  /// La fiche d'un cours est la vue par défaut : elle ne s'écrit pas.
  static Map<String, String?> ofSelection(CoteCourseSelection selection) => {
    vue: selection.view == CoteSaisieView.cours ? null : selection.view.name,
    cours: selection.coursId,
    etape: selection.unitId,
  };
}
