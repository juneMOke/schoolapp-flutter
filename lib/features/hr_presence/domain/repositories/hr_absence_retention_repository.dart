/// Les absences « à retenir » choisies sur ce poste, par `agent|jour` — un
/// repère de l'écran, jamais envoyé au serveur.
abstract class HrAbsenceRetentionRepository {
  static String keyOf(String staffMemberId, String day) =>
      '$staffMemberId|$day';

  /// Les choix du mois `YYYY-MM`.
  Future<Set<String>> ofMonth(String schoolId, String month);

  Future<void> retain(
    String schoolId,
    Iterable<({String staffMemberId, String day})> absences, {
    required int nowMs,
  });

  /// Justifier après coup efface le choix.
  Future<void> forget(String schoolId, String staffMemberId, String day);
}
