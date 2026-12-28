import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';

/// Où mène une fenêtre quand on la quitte autrement que par « Fermer ». La
/// fenêtre se referme d'abord ; la page, qui a la navigation, fait la suite.
sealed class ClassDashExit {
  const ClassDashExit();
}

/// La Répartition, sur le niveau de la classe.
class ClassDashToDistribution extends ClassDashExit {
  final ClassDashRow row;

  const ClassDashToDistribution(this.row);
}

/// Les Listes d'élèves, sur la classe.
class ClassDashToLists extends ClassDashExit {
  final ClassDashRow row;

  const ClassDashToLists(this.row);
}

/// Le dossier d'un élève.
class ClassDashToDossier extends ClassDashExit {
  final String enrollmentId;

  const ClassDashToDossier(this.enrollmentId);
}
