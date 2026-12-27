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

  ArrearsFilter? _arrears;
  FirstEnrollmentQuery? _firstEnrollment;
  FirstEnrollmentArrival? _arrival;

  /// I19 (v2.2) : l'assistant confirme une inscription et rend la main à la
  /// liste ; elle dira « Classe {classe} affichée, triée par nom. » une fois.
  void requestFirstEnrollmentArrival(FirstEnrollmentArrival arrival) =>
      _arrival = arrival;

  FirstEnrollmentArrival? takeFirstEnrollmentArrival() {
    final a = _arrival;
    _arrival = null;
    return a;
  }

  /// Première inscription v2 ouvre cette question (avenant U8).
  void requestFirstEnrollment(FirstEnrollmentQuery query) =>
      _firstEnrollment = query;

  FirstEnrollmentQuery? takeFirstEnrollment() {
    final q = _firstEnrollment;
    _firstEnrollment = null;
    return q;
  }

  /// L'école a changé : un filtre demandé là-bas ne s'ouvre pas ici.
  void onSessionChanged() {
    _arrears = null;
    _firstEnrollment = null;
    _arrival = null;
  }

  void requestArrears(ArrearsFilter filter) => _arrears = filter;

  /// Rend le filtre demandé, puis l'oublie.
  ArrearsFilter? takeArrears() {
    final f = _arrears;
    _arrears = null;
    return f;
  }
}

/// Le retour d'une inscription confirmée vers la liste (I19).
class FirstEnrollmentArrival {
  /// « 1ère maternelle » : la classe affichée.
  final String levelName;

  /// La ligne à éclairer à l'arrivée (M6), si l'assistant la connaît.
  final String? enrollmentId;

  const FirstEnrollmentArrival({required this.levelName, this.enrollmentId});
}
