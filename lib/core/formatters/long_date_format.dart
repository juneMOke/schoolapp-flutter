import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Date d'une phrase, d'une fiche ou d'un titre : « 29 novembre 2026 »,
/// « 1er décembre 2026 » (R35, spec Inscriptions v1). Les tableaux, listes et
/// champs gardent `jj/mm/aaaa` (`formatLocalDay`).
///
/// Le jour est **lu brut** (sans fuseau) : un jour du calendrier n'est pas un
/// instant, comme pour `formatLocalDay`.
String formatLongDay(DateTime day, AppLocalizations l10n) {
  final dayLabel = day.day == 1 ? l10n.longDateFirstDay : '${day.day}';
  return l10n.longDatePattern(dayLabel, _month(l10n, day.month), '${day.year}');
}

String _month(AppLocalizations l10n, int month) => switch (month) {
  1 => l10n.longDateMonth1,
  2 => l10n.longDateMonth2,
  3 => l10n.longDateMonth3,
  4 => l10n.longDateMonth4,
  5 => l10n.longDateMonth5,
  6 => l10n.longDateMonth6,
  7 => l10n.longDateMonth7,
  8 => l10n.longDateMonth8,
  9 => l10n.longDateMonth9,
  10 => l10n.longDateMonth10,
  11 => l10n.longDateMonth11,
  _ => l10n.longDateMonth12,
};
