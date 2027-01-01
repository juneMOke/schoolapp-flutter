import 'package:school_app_flutter/features/staff/domain/services/staff_seniority.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 11 ans 3 mois », « 4 mois » — ou `null` sans date d'entrée passée.
String? staffSeniorityText(
  AppLocalizations l10n,
  String? entryDate,
  String today,
) {
  final seniority = StaffSeniority.at(entryDate, today);
  if (seniority == null) return null;
  return [
    if (seniority.years > 0) l10n.hrAgentYears(seniority.years),
    if (seniority.months > 0 || seniority.years == 0)
      l10n.hrAgentMonths(seniority.months),
  ].join(' ');
}
