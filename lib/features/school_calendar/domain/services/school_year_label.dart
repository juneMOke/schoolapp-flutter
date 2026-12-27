/// Le libellé « AAAA-AAAA » d'une année scolaire, qui la relie à son
/// calendrier : le nom d'une année est libre (« MONT_AMBA_2026-2027 »).
/// Même règle que `YearLabels.of` côté serveur.
class SchoolYearLabel {
  const SchoolYearLabel._();

  static final RegExp _label = RegExp(r'(\d{4})-(\d{4})');

  /// Le dernier « AAAA-AAAA » de deux années qui se suivent dans [name] ;
  /// sinon l'année de la rentrée [start], qui commence à partir de juillet.
  static String of({required String name, required DateTime start}) {
    String? found;
    for (final match in _label.allMatches(name)) {
      if (int.parse(match.group(2)!) == int.parse(match.group(1)!) + 1) {
        found = match.group(0);
      }
    }
    if (found != null) return found;
    final first = start.month >= DateTime.july ? start.year : start.year - 1;
    return '$first-${first + 1}';
  }
}
