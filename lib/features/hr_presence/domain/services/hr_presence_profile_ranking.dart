import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';

/// Les colonnes triables de la Fiche individuelle.
enum HrProfileSort {
  name(ascendingFirst: true),

  /// Le plus bas d'abord : c'est lui qu'on cherche.
  rate(ascendingFirst: true),
  late(ascendingFirst: false),
  absences(ascendingFirst: false);

  const HrProfileSort({required this.ascendingFirst});

  /// Le sens du premier appui ; le second l'inverse.
  final bool ascendingFirst;
}

/// La couleur d'un taux de présence mensuel (vue annuelle).
enum HrPresenceBand {
  high(97),
  good(90),
  fair(80),
  low(0);

  const HrPresenceBand(this.least);

  final int least;

  static HrPresenceBand of(int percent) =>
      values.firstWhere((band) => percent >= band.least, orElse: () => low);
}

/// Les ordres de la Fiche individuelle, calculés sur les lignes du serveur ou
/// de la tablette — les mêmes dans les deux cas.
abstract final class HrPresenceProfileRanking {
  /// À partir de combien de retards on surveille un agent.
  static const int watchedLate = 3;

  static final Comparator<HrAttendanceProfileRow> byName =
      PersonNameComparator.by(
        lastName: (row) => row.agent.lastName,
        surname: (row) => row.agent.middleName,
        firstName: (row) => row.agent.firstName,
        id: (row) => row.agent.staffMemberId,
      );

  /// Au moins une absence non justifiée, ou trois retards ; du plus grave au
  /// moins grave.
  static List<HrAttendanceProfileRow> watched(
    Iterable<HrAttendanceProfileRow> rows,
  ) =>
      [
        for (final row in rows)
          if (row.unjustifiedAbsences > 0 || row.late >= watchedLate) row,
      ]..sort(
        (a, b) => _first([
          b.unjustifiedAbsences.compareTo(a.unjustifiedAbsences),
          b.late.compareTo(a.late),
          b.lateMinutes.compareTo(a.lateMinutes),
          byName(a, b),
        ]),
      );

  /// À égalité, l'ordre alphabétique — dans les deux sens du tri. Un agent
  /// sans taux ferme la marche.
  static List<HrAttendanceProfileRow> sorted(
    Iterable<HrAttendanceProfileRow> rows,
    HrProfileSort sort, {
    required bool ascending,
  }) {
    final sign = ascending ? 1 : -1;
    return [...rows]..sort((a, b) {
      switch (sort) {
        case HrProfileSort.name:
          return sign * byName(a, b);
        case HrProfileSort.rate:
          final left = a.presenceRatePct;
          final right = b.presenceRatePct;
          if (left == null || right == null) {
            if (left == right) return byName(a, b);
            return left == null ? 1 : -1;
          }
          return _first([sign * left.compareTo(right), byName(a, b)]);
        case HrProfileSort.late:
          return _first([
            sign * a.late.compareTo(b.late),
            sign * a.lateMinutes.compareTo(b.lateMinutes),
            byName(a, b),
          ]);
        case HrProfileSort.absences:
          return _first([
            sign * a.absences.compareTo(b.absences),
            sign * a.unjustifiedAbsences.compareTo(b.unjustifiedAbsences),
            byName(a, b),
          ]);
      }
    });
  }

  static int _first(List<int> orders) =>
      orders.firstWhere((order) => order != 0, orElse: () => 0);
}
