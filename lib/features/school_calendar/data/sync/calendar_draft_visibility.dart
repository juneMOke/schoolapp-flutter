import 'package:school_app_flutter/core/auth/permissions.dart';

/// Le serveur ne rend les brouillons (et leurs événements) qu'à un compte qui
/// tient un droit d'écriture du calendrier (K10). Un ensemble inconnu compte
/// comme « ne les voit pas » : les relire plus tard ne coûte qu'un tirage.
bool canSeeCalendarDrafts(List<String>? permissions) {
  final held = permissions?.toSet() ?? const <String>{};
  return const [
    Perm.calendarPublish,
    Perm.calendarAssessmentWrite,
    Perm.calendarLifeWrite,
    Perm.calendarHolidayWrite,
  ].any((p) => held.contains(p.wire));
}
