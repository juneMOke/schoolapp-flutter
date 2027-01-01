import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_name_order.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_tally.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/school_class_days.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_timeline.dart';

/// Un agent et ce qu'il a fait sur une période.
typedef PresenceAgentTally = ({StaffMember member, PresenceTally tally});

/// Une période comptée : ses bornes effectives, ses jours de classe arrivés,
/// ses agents concernés.
typedef PresencePeriod = ({
  String from,
  String to,
  List<String> classDays,
  List<PresenceAgentTally> rows,
});

/// Le fichier du personnel et ses pointages : la seule matière que comptent
/// les quatre écrans — qui ne peuvent donc pas se contredire. Le pendant de
/// `AttendanceSheet` du serveur.
class PresenceSheet {
  final List<StaffMember> members;

  /// Par agent puis par jour `YYYY-MM-DD`.
  final Map<String, Map<String, StaffAttendanceRecord>> records;
  final SchoolClassDays days;

  const PresenceSheet({
    required this.members,
    required this.records,
    required this.days,
  });

  /// Le pointage de l'agent ce jour-là ; `null` s'il n'est pas pointé.
  StaffAttendanceRecord? marked(String staffMemberId, String day) {
    final record = records[staffMemberId]?[day];
    return record == null || record.status == PresenceStatus.none
        ? null
        : record;
  }

  PresenceTally tally(StaffMember member, Iterable<String> classDays) =>
      PresenceTally.sum(classDays.map((day) => _dayOf(member, day)));

  /// Toute l'école, ces jours-là.
  PresenceTally tallyAll(Iterable<String> classDays) =>
      PresenceTally.sum(members.map((member) => tally(member, classDays)));

  PresenceTally _dayOf(StaffMember member, String day) {
    final contract = StaffContractTimeline.currentAt(member.contracts, day);
    final hourly = contract?.isHourlyVacataire ?? false;
    final under = contract == null ? 0 : 1;
    final due = contract != null && !hourly ? 1 : 0;
    final record = marked(member.id, day);
    if (record == null) {
      return PresenceTally(
        contractDays: under,
        dueDays: due,
        unscored: due,
        hourlyUnscored: hourly ? 1 : 0,
      );
    }
    final absent = record.status == PresenceStatus.absent;
    return PresenceTally(
      contractDays: under,
      dueDays: due,
      present: record.status == PresenceStatus.present ? 1 : 0,
      late: record.status == PresenceStatus.late ? 1 : 0,
      lateMinutes: record.lateMinutes,
      justifiedAbsences: absent && record.isJustified ? 1 : 0,
      unjustifiedAbsences: absent && !record.isJustified ? 1 : 0,
      workedMinutes: record.workedMinutes ?? 0,
    );
  }

  /// Compte [from] → [to], ramené à aujourd'hui. Seuls les agents concernés —
  /// sous contrat un jour de classe, ou pointés — ont une ligne, de A à Z ;
  /// [alsoKeep] en garde d'autres.
  PresencePeriod period(
    String from,
    String to, {
    bool Function(StaffMember member)? alsoKeep,
  }) {
    final today = days.today;
    final upTo = to.compareTo(today) <= 0
        ? to
        : from.compareTo(today) > 0
        ? from
        : today;
    final classDays = days.heldBetween(from, upTo);
    final rows = [
      for (final member in members)
        if ((member: member, tally: tally(member, classDays)) case final row
            when row.tally.concernsTheAgent ||
                (alsoKeep?.call(member) ?? false))
          row,
    ]..sort((a, b) => HrNameOrder.compare(a.member, b.member));
    return (from: from, to: upTo, classDays: classDays, rows: rows);
  }

  /// Du moins au plus assidu, au taux affiché ; sans pointage en dernier ; à
  /// taux égal, l'ordre des noms.
  static int leastAssiduousFirst(PresenceAgentTally a, PresenceAgentTally b) {
    final left = a.tally.presenceRatePct;
    final right = b.tally.presenceRatePct;
    if (left != right) {
      if (left == null) return 1;
      if (right == null) return -1;
      return left.compareTo(right);
    }
    return HrNameOrder.compare(a.member, b.member);
  }

  HrAttendanceCell cell(StaffMember member, String day) {
    final record = marked(member.id, day);
    if (record == null) {
      return StaffContractTimeline.currentAt(member.contracts, day) == null
          ? HrAttendanceCell.off
          : HrAttendanceCell.none;
    }
    return switch (record.status) {
      PresenceStatus.present => HrAttendanceCell.present,
      PresenceStatus.late => HrAttendanceCell.late,
      PresenceStatus.absent when record.isJustified =>
        HrAttendanceCell.absentJustified,
      PresenceStatus.absent => HrAttendanceCell.absentUnjustified,
      PresenceStatus.none => HrAttendanceCell.none,
    };
  }

  /// L'identité d'un agent, avec le contrat de la période.
  static HrAttendanceAgent identity(
    StaffMember member,
    String from,
    String to,
  ) {
    final contract = StaffContractTimeline.over(member.contracts, from, to);
    return HrAttendanceAgent(
      staffMemberId: member.id,
      staffNumber: member.displayNumber ?? '',
      lastName: member.lastName,
      middleName: member.middleName,
      firstName: member.firstName,
      jobTitle: member.jobTitle,
      category: member.category,
      contractKind: contract?.kind,
      payMode: contract?.payMode,
    );
  }
}
