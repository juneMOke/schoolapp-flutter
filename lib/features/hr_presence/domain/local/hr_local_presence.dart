import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_overview.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_sheet.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Tout ce que la tablette sait des présences de l'année en cours, et les
/// réponses des quatre écrans calculées dessus.
///
/// Un mois ou un agent qu'elle n'a pas se répond par l'erreur réseau, jamais
/// par des zéros : elle ne tient que l'année scolaire courante.
class HrLocalPresence {
  static const _notHere = NetworkFailure('Aucune connexion.');

  final PresenceSheet sheet;
  final StaffAttendanceSnapshot snapshot;
  final HrSchoolYear? year;

  /// `null` pour qui ne voit pas la paie.
  final PayrollSnapshot? payroll;
  final bool canClose;
  final bool canReopen;

  /// Le premier jour lu sur la tablette.
  final String knownFrom;

  const HrLocalPresence({
    required this.sheet,
    required this.snapshot,
    required this.year,
    required this.payroll,
    required this.canClose,
    required this.canReopen,
    required this.knownFrom,
  });

  HrLocalProfiles get _profiles => HrLocalProfiles(sheet, year: year);
  HrLocalRecap get _recap => HrLocalRecap(sheet, payroll: payroll);

  Either<Failure, HrAttendanceDashboard> dashboard({
    required String from,
    required String to,
  }) => from.compareTo(knownFrom) < 0 && _hadClasses(from)
      ? const Left(_notHere)
      : Right(HrLocalDashboardView.of(sheet, from: from, to: to));

  Either<Failure, HrAttendanceOverview> overview() => Right(
    HrLocalOverview.of(
      sheet,
      year: year,
      book: _recap.payBook(SchoolDayCalendar.monthOf(sheet.days.today)),
    ),
  );

  Either<Failure, HrAttendanceProfiles> profiles(HrProfileScope scope) {
    final month = scope.month;
    return month != null && !_knows(month)
        ? const Left(_notHere)
        : Right(_profiles.profiles(scope));
  }

  Either<Failure, HrAttendanceAgentMonth> agentMonth(String id, String month) {
    final member = _member(id);
    if (member == null || !_knows(month)) return const Left(_notHere);
    return Right(
      _profiles.agentMonth(member, month, pay: _recap.agentPay(member, month)),
    );
  }

  Either<Failure, HrAttendanceAgentYear> agentYear(String id) {
    final member = _member(id);
    return member == null
        ? const Left(_notHere)
        : Right(_profiles.agentYear(member));
  }

  Either<Failure, HrAttendanceRecap> recap(String month) => _knows(month)
      ? Right(
          _recap.of(
            month,
            lock: snapshot.monthLock(month),
            canClose: canClose,
            canReopen: canReopen,
            isCurrentYear: year != null,
          ),
        )
      : const Left(_notHere);

  bool _knows(String month) =>
      month.compareTo(SchoolDayCalendar.monthOf(knownFrom)) >= 0;

  /// Des jours de classe existent-ils entre [from] et le premier jour connu ?
  /// Une semaine à cheval sur la rentrée n'a rien à chercher ailleurs.
  bool _hadClasses(String from) => sheet.days
      .between(from, SchoolDayCalendar.addDays(knownFrom, -1))
      .isNotEmpty;

  StaffMember? _member(String id) {
    final wanted = id.toLowerCase();
    for (final member in snapshot.members) {
      if (member.id.toLowerCase() == wanted) return member;
    }
    return null;
  }
}
