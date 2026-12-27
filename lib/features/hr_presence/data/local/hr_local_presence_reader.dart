import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/auth/current_permissions.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/data/local/hr_presence_local_dao.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_presence.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_sheet.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/school_class_days.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_repository.dart';
import 'package:school_app_flutter/features/school_calendar/data/local/school_closed_day_reader.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_attendance_repository.dart';

/// Rassemble ce que la tablette sait des présences : le pointage de l'année
/// en cours, les jours fermés du calendrier publié, et la paie pour qui la
/// voit.
///
/// Un fichier du personnel jamais descendu rend l'erreur réseau : « zéro
/// agent » serait faux.
class HrLocalPresenceReader {
  final StaffAttendanceRepository _attendance;
  final PayrollRepository Function() _payroll;
  final HrPresenceLocalDao _dao;
  final SchoolClosedDayReader _closedDays;
  final CurrentUserContext _currentUser;
  final CurrentPermissions _permissions;
  final DateTime Function() _now;

  const HrLocalPresenceReader({
    required StaffAttendanceRepository attendance,
    required PayrollRepository Function() payroll,
    required HrPresenceLocalDao dao,
    required SchoolClosedDayReader closedDays,
    required CurrentUserContext currentUser,
    required CurrentPermissions permissions,
    DateTime Function() now = DateTime.now,
  }) : _attendance = attendance,
       _payroll = payroll,
       _dao = dao,
       _closedDays = closedDays,
       _currentUser = currentUser,
       _permissions = permissions,
       _now = now;

  String get _schoolId => _currentUser.schoolId ?? '';

  Future<bool> hasUnsent() async {
    try {
      return await _dao.hasUnsent(_schoolId);
    } catch (_) {
      // La file illisible ne doit pas cacher la réponse du serveur.
      return false;
    }
  }

  Future<Either<Failure, HrLocalPresence>> read() async {
    try {
      final today = SchoolDayCalendar.dayOfFields(SchoolTime.today(_now()));
      final years = await _dao.years(_schoolId);
      final current = years.where((year) => year.current).firstOrNull;
      final monthStart = SchoolDayCalendar.firstOf(
        SchoolDayCalendar.monthOf(today),
      );
      final from = current?.from ?? monthStart;
      final loaded = await _attendance.load(
        from: from,
        to: SchoolClassDays.lastDayOf(SchoolDayCalendar.monthOf(today)),
      );
      return loaded.fold(
        (failure) async => Left(failure),
        (snapshot) async => snapshot.hasEverSynced
            ? _compose(snapshot, years, current, today: today, from: from)
            : const Left(NetworkFailure('Aucune connexion.')),
      );
    } catch (e) {
      return Left(StorageFailure('Présences de la tablette : $e'));
    }
  }

  Future<Either<Failure, HrLocalPresence>> _compose(
    StaffAttendanceSnapshot snapshot,
    List<HrLocalSchoolYear> years,
    HrLocalSchoolYear? current, {
    required String today,
    required String from,
  }) async {
    final payroll = _has(Perm.hrPayRead) ? await _payroll().load() : null;
    final bounds = (current?.from, current?.to);
    return Right(
      HrLocalPresence(
        sheet: PresenceSheet(
          members: snapshot.members,
          records: snapshot.records,
          days: SchoolClassDays(
            years: [
              for (final year in years)
                SchoolYearBounds(start: year.from, end: year.to),
            ],
            closedDays: await _closedDays.closedDays(),
            today: today,
          ),
        ),
        snapshot: snapshot,
        year: switch (bounds) {
          (final start?, final end?) => HrSchoolYear(
            name: current!.name,
            from: start,
            to: end,
          ),
          _ => null,
        },
        // Une paie illisible masque les montants, pas les présences.
        payroll: payroll?.fold<PayrollSnapshot?>((_) => null, (paid) => paid),
        canClose: _has(Perm.hrAttendanceWrite) && _has(Perm.hrAttendanceManage),
        canReopen:
            _has(Perm.hrAttendanceWrite) && _has(Perm.hrAttendanceReopen),
        knownFrom: from,
      ),
    );
  }

  /// Un ensemble de droits inconnu ne vaut pas permission.
  bool _has(Perm perm) =>
      _permissions.permissions?.contains(perm.wire) ?? false;
}
