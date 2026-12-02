import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/enrollment_dashboard_v1.dart';

/// Lecture des blocs ajoutés à `GET /enrollment-stats` par la refonte
/// Inscriptions v1 (B4). Tous facultatifs : un serveur d'avant la v1 ne les
/// envoie pas, et l'écran retombe alors sur l'affichage d'origine.
abstract final class EnrollmentDashboardV1Model {
  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  static HeadcountSummary? headcountSummary(Object? raw) =>
      raw is Map<String, dynamic>
      ? HeadcountSummary(
          total: _int(raw['total']),
          deactivated: _int(raw['deactivated']),
        )
      : null;

  static NewVsFormer? newVsFormer(Object? raw) => raw is Map<String, dynamic>
      ? NewVsFormer(
          newStudents: _int(raw['newStudents']),
          formerStudents: _int(raw['formerStudents']),
          source: FormerStudentSource.fromWire(raw['source'] as String?),
        )
      : null;

  static MoneyBag moneyBag(Object? raw) => MoneyBag.of([
    for (final m in (raw as List<dynamic>? ?? const []))
      if (m is Map<String, dynamic>)
        Money.parse(_int(m['amountInCents']), (m['currency'] as String?) ?? ''),
  ]);

  static EnrollmentAlerts? alerts(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final arrears = raw['withArrears'];
    return EnrollmentAlerts(
      incompleteDossiers: _int(raw['incompleteDossiers']),
      pendingPreEnrollments: _int(raw['pendingPreEnrollments']),
      deactivated: _int(raw['deactivated']),
      withArrears: arrears is Map<String, dynamic>
          ? ArrearsAlert(
              count: _int(arrears['count']),
              totals: moneyBag(arrears['totalsByCurrency']),
            )
          : null,
    );
  }

  static ReenrollmentProgress? reenrollment(Object? raw) =>
      raw is Map<String, dynamic>
      ? ReenrollmentProgress(
          previousAcademicYearId:
              raw['previousAcademicYearId'] as String? ?? '',
          previousAcademicYearName:
              raw['previousAcademicYearName'] as String? ?? '',
          expected: _int(raw['expected']),
          reenrolled: _int(raw['reenrolled']),
          pending: _int(raw['pending']),
          notReenrolled: _int(raw['notReenrolled']),
          adjourned: _int(raw['adjourned']),
          ratePercent: _int(raw['ratePercent']),
          deadline: raw['deadline'] as String?,
          deadlinePassed: (raw['deadlinePassed'] as bool?) ?? false,
        )
      : null;
}
