import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_commands.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_command_outcome.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/justification/staff_justification_flow.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/staff_attendance_notices.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Justifier un retard ou une absence depuis n'importe quel écran du module :
/// la ligne est relue sur la tablette, le geste est celui du registre — donc
/// possible sur un jour validé, jusqu'à la clôture du mois.
///
/// Rend `true` si quelque chose a été écrit : l'appelant relit ses chiffres.
Future<bool> justifyHrPresenceDay(
  BuildContext context, {
  required String staffMemberId,
  required String day,
}) async {
  if (!PermissionGate.allowsAccess(context, kStaffAttendanceWriteAccess)) {
    _tell(context, StaffAttendanceNoticeKind.forbidden);
    return false;
  }
  final snapshot = await _snapshotOf(day);
  if (!context.mounted) return false;
  final row = snapshot == null ? null : _rowOf(snapshot, staffMemberId, day);
  final record = row?.record;
  if (snapshot == null || row == null || record == null) {
    AppSnackBar.showWarning(
      context,
      AppLocalizations.of(context)!.hrPresenceJustifyNotHere,
    );
    return false;
  }
  if (!record.status.isIncident) return false;
  final closed = StaffCommandOutcome.closedToJustification(snapshot, day);
  if (closed != null) {
    showStaffAttendanceNotice(context, closed);
    return false;
  }
  final answer = await StaffJustificationFlow.ask(
    context,
    name: row.member.displayName,
    record: record,
  );
  if (answer == null) return false;
  // Relue : une descente a pu corriger la ligne pendant la saisie.
  final fresh = await _snapshotOf(day);
  if (!context.mounted) return false;
  final notice = await getIt<StaffAttendanceCommands>().justify(
    fresh ?? snapshot,
    (fresh == null ? null : _rowOf(fresh, staffMemberId, day)) ?? row,
    answer.justification,
  );
  if (StaffJustificationFlow.accepted(notice) && context.mounted) {
    await answer.settleAttachment(context);
  }
  if (notice == null) return false;
  if (context.mounted) showStaffAttendanceNotice(context, notice);
  return StaffJustificationFlow.accepted(notice);
}

/// Le mois de [day], sur la tablette.
Future<StaffAttendanceSnapshot?> _snapshotOf(String day) async {
  final month = SchoolDayCalendar.monthOf(day);
  final loaded = await getIt<LoadStaffAttendanceUseCase>()(
    from: SchoolDayCalendar.firstOf(month),
    to: SchoolDayCalendar.daysOf(month).last,
  );
  return loaded.fold((_) => null, (value) => value);
}

void _tell(BuildContext context, StaffAttendanceNoticeKind kind) =>
    showStaffAttendanceNotice(context, StaffAttendanceNotice(kind));

StaffDayRow? _rowOf(
  StaffAttendanceSnapshot snapshot,
  String staffMemberId,
  String day,
) => StaffDayRegister.build(
  snapshot,
  day: day,
  query: StaffDayQuery.none,
).all.where((row) => row.member.id == staffMemberId).firstOrNull;
