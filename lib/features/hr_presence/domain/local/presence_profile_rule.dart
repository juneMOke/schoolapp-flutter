import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_tally.dart';

/// Le profil de présence d'un agent, la règle même du serveur
/// (`AttendanceProfile.of`) : la première condition tenue gagne, comparée sur
/// les comptes et jamais sur des taux déjà arrondis — 9,6 % d'absences n'est
/// pas « 10 % ».
abstract final class PresenceProfileRule {
  /// Avant dix jours pointés, un profil jugerait un accident (U8).
  static const int minScored = 10;
  static const int absencePct = 10;
  static const int unjustifiedAbsences = 3;
  static const int latePct = 15;
  static const int exemplaryPresencePct = 97;
  static const int exemplaryLatePct = 5;

  static PresenceProfile of(PresenceTally tally) {
    final scored = tally.scored;
    if (scored < minScored) return PresenceProfile.notEvaluated;
    if (100 * tally.absences >= absencePct * scored ||
        tally.unjustifiedAbsences >= unjustifiedAbsences) {
      return PresenceProfile.absentee;
    }
    if (100 * tally.late > latePct * scored) return PresenceProfile.late;
    if (100 * tally.presences >= exemplaryPresencePct * scored &&
        100 * tally.late <= exemplaryLatePct * scored) {
      return PresenceProfile.exemplary;
    }
    return PresenceProfile.regular;
  }
}
