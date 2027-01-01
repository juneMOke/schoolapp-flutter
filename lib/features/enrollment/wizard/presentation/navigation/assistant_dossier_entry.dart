import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/navigation/dossier_route.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/student_dossier_window.dart';

/// Les deux façons dont l'assistant ouvre un dossier.
abstract final class AssistantDossierEntry {
  /// Écran de fin (dossier v2.2, R15) : le dossier en fenêtre au-dessus de
  /// l'écran de fin, qui reste là quand on la ferme.
  static Future<void> openOver(BuildContext context, String enrollmentId) =>
      StudentDossierWindow.show(context, enrollmentId: enrollmentId);

  /// Fenêtre des doublons (« C'est lui : ouvrir son dossier ») : on quitte la
  /// saisie pour le dossier de l'élève existant, en plein écran.
  static String location(String enrollmentId) =>
      DossierRoute.location(enrollmentId);
}
