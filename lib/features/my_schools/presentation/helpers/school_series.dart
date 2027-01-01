import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une part d'un graphique : une école, ou une province quand elles sont trop
/// nombreuses pour se lire une à une (R10, Q7).
class SchoolSeries {
  final String label;
  final Color color;
  final List<SchoolFigures> schools;

  const SchoolSeries(this.label, this.color, this.schools);

  int get students =>
      schools.fold(0, (sum, s) => sum + (s.students?.count ?? 0));

  /// Les encaissements par mois, dans UNE monnaie.
  Map<DateTime, int> monthly(String currency) {
    final months = <DateTime, int>{};
    for (final school in schools) {
      for (final m in school.monthly ?? const <MonthlyCollection>[]) {
        if (m.amount.currency != currency) continue;
        months[m.month] = (months[m.month] ?? 0) + m.amount.cents;
      }
    }
    return months;
  }

  static bool byProvince(int schoolCount) =>
      schoolCount > MySchoolsDimensions.searchFrom;

  static List<SchoolSeries> of(
    List<SchoolFigures> schools,
    Map<String, SchoolLook> looks,
    AppLocalizations l10n,
  ) {
    final known = [
      for (final school in schools)
        if (looks[school.id] case final look?) (school, look),
    ];
    if (!byProvince(known.length)) {
      return [
        for (final (school, look) in known)
          SchoolSeries(look.label, look.tint.start, [school]),
      ];
    }
    // La province est saisie librement par chaque école : la casse et les
    // espaces ne font pas deux provinces.
    final groups = <String, (String, List<SchoolFigures>)>{};
    for (final (school, look) in known) {
      final province = SchoolLook.provinceName(look.school.province ?? '');
      final (_, members) = groups.putIfAbsent(
        SchoolLook.fold(province),
        () => (province.isEmpty ? l10n.msNoProvince : province, []),
      );
      members.add(school);
    }
    final keys = groups.keys.toList()
      // « Non précisée » en dernier.
      ..sort((a, b) {
        if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
        return a.compareTo(b);
      });
    return [
      for (final (index, key) in keys.indexed)
        SchoolSeries(
          groups[key]!.$1,
          SchoolTint.values[index % SchoolTint.values.length].start,
          groups[key]!.$2,
        ),
    ];
  }
}
