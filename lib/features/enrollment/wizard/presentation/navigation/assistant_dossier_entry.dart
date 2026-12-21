import 'package:school_app_flutter/features/enrollment/dossier/presentation/navigation/dossier_route.dart';

/// LE point d'entrée « ouvrir le dossier » de l'assistant (écran de fin,
/// fenêtre des doublons). Aujourd'hui la fiche routée ; à rebrancher ici,
/// et seulement ici, sur la fenêtre du dossier v2.2.
abstract final class AssistantDossierEntry {
  static String location(String enrollmentId) =>
      DossierRoute.location(enrollmentId);
}
