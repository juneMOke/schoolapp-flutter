/// Les âges des listes, au jour réel (décision Q8).
abstract final class StudentAge {
  /// L'âge révolu à [today] ; `null` sans date, ou née après [today].
  static int? at(DateTime? birth, DateTime today) {
    if (birth == null) return null;
    final passed =
        today.month > birth.month ||
        (today.month == birth.month && today.day >= birth.day);
    final years = today.year - birth.year - (passed ? 0 : 1);
    return years < 0 ? null : years;
  }

  /// La moyenne des âges révolus, sans ceux dont la date manque.
  static double? mean(Iterable<DateTime?> births, DateTime today) {
    final ages = [for (final birth in births) ?at(birth, today)];
    if (ages.isEmpty) return null;
    return ages.reduce((a, b) => a + b) / ages.length;
  }
}
