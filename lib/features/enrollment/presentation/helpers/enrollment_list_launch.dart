import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_list_filters.dart';

/// Filtre à appliquer à l'arrivée sur une liste d'inscription, posé par le
/// tableau de bord (R30, I21 : « un lien vers une liste arrive déjà
/// filtré »).
///
/// La coquille ouvre les sous-menus sans paramètres d'adresse : ce relais
/// porte le filtre jusqu'à la page, qui le consomme une seule fois à son
/// ouverture (à défaut, elle repart de « Tous »).
class EnrollmentListLaunch {
  /// Le relais enregistré, ou `null` (harnais de test qui ne le monte pas) :
  /// sans relais, la page repart simplement de « Tous ».
  static EnrollmentListLaunch? get maybe =>
      GetIt.I.isRegistered<EnrollmentListLaunch>()
      ? GetIt.I<EnrollmentListLaunch>()
      : null;

  DossierFilter? _dossier;
  ArrearsFilter? _arrears;
  FirstEnrollmentQuery? _firstEnrollment;

  /// Première inscription v2 ouvre cette question (avenant U8).
  void requestFirstEnrollment(FirstEnrollmentQuery query) =>
      _firstEnrollment = query;

  FirstEnrollmentQuery? takeFirstEnrollment() {
    final q = _firstEnrollment;
    _firstEnrollment = null;
    return q;
  }

  void requestDossier(DossierFilter filter) => _dossier = filter;

  void requestArrears(ArrearsFilter filter) => _arrears = filter;

  /// Rend le filtre demandé, puis l'oublie.
  DossierFilter? takeDossier() {
    final f = _dossier;
    _dossier = null;
    return f;
  }

  ArrearsFilter? takeArrears() {
    final f = _arrears;
    _arrears = null;
    return f;
  }
}
