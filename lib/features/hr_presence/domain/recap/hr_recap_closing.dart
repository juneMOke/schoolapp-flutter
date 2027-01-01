import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/repositories/hr_absence_retention_repository.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';

/// Les quatre étapes de la clôture d'un mois, dans l'ordre.
enum HrRecapStep { scored, decided, closed, sent }

/// Où en est la clôture vers la Paie. Rien n'est « transmis » : la Paie lit le
/// mois clos, l'état se déduit donc du verrou.
enum HrRecapSending {
  /// Le mois n'est pas clos.
  none,

  /// Clos ici, pas encore reçu par le serveur.
  pending,

  /// Reçu : la Paie calcule sur ce mois.
  received,

  /// Le serveur a refusé la clôture posée ici.
  failed,
}

/// Où en est la clôture du mois affiché : ce qui manque, l'étape en cours.
class HrRecapClosing extends Equatable {
  final HrAttendanceRecap recap;
  final StaffAttendanceLock? lock;

  /// Les absences dont la retenue est confirmée sur cette tablette.
  final Set<String> retained;

  const HrRecapClosing({
    required this.recap,
    required this.lock,
    required this.retained,
  });

  bool get _lockPending => lock?.syncState == RecordSyncState.pending;

  bool get _lockFailed => lock?.syncState == RecordSyncState.failed;

  /// Un geste posé ici et pas encore envoyé — clôture ou réouverture —
  /// l'emporte sur ce que dit le serveur.
  bool get isClosed =>
      _lockPending ? lock!.locked : recap.closed || (lock?.locked ?? false);

  /// Une réouverture posée ici attend de partir.
  bool get reopenPending => _lockPending && !lock!.locked;

  /// La dernière réouverture a été refusée : le mois reste clos.
  bool get reopenRefused => _lockFailed && isClosed;

  String? get refusalCode => _lockFailed ? lock!.syncErrorCode : null;

  HrRecapSending get sending => switch (isClosed) {
    true => _lockPending ? HrRecapSending.pending : HrRecapSending.received,
    false => _lockFailed ? HrRecapSending.failed : HrRecapSending.none,
  };

  /// Les absences non justifiées qui attendent encore un choix. Un mois clos
  /// n'en a plus : le clore les a toutes confirmées.
  List<HrAttendanceUnjustifiedDay> get toDecide => isClosed
      ? const []
      : [
          for (final day in recap.unjustifiedDays)
            if (!retained.contains(
              HrAbsenceRetentionRepository.keyOf(day.staffMemberId, day.date),
            ))
              day,
        ];

  bool isDone(HrRecapStep step) => switch (step) {
    HrRecapStep.scored => isClosed || recap.unscored == 0,
    HrRecapStep.decided => toDecide.isEmpty,
    HrRecapStep.closed => isClosed,
    HrRecapStep.sent => sending == HrRecapSending.received,
  };

  int get doneCount => HrRecapStep.values.where(isDone).length;

  /// La première étape à faire ; tout fait, la dernière. Un envoi refusé
  /// ramène à lui : c'est là qu'on recommence.
  HrRecapStep get current => sending == HrRecapSending.failed
      ? HrRecapStep.sent
      : HrRecapStep.values.firstWhere(
          (step) => !isDone(step),
          orElse: () => HrRecapStep.sent,
        );

  /// Des jours non pointés n'empêchent pas de clore (leur nombre se
  /// confirme) ; une absence non tranchée, si.
  bool get canClose => !isClosed && recap.closable && toDecide.isEmpty;

  /// Combien d'agents payés à l'heure perdraient des jours pointables si le
  /// mois se clôturait [today] : la clôture s'ouvre au dernier jour de
  /// **classe**, parfois avant la fin du mois civil (vendredi 30, samedi 31).
  /// 0 : le mois est fini, ou personne n'est payé à l'heure.
  static int hourlyCutShort(HrAttendanceRecap recap, String today) =>
      today.compareTo(SchoolDayCalendar.daysOf(recap.month).last) >= 0
      ? 0
      : recap.staff.where((row) => row.agent.isHourly).length;

  @override
  List<Object?> get props => [recap, lock, retained];
}
