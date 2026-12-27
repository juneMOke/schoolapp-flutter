import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux lignes d'un message du registre (§7), et la teinte de sa pastille.
class RegisterNoticeText {
  final PresenceStatus status;
  final String title;
  final String? detail;

  const RegisterNoticeText(this.status, this.title, [this.detail]);

  /// `null` : une annonce que le registre ne redit pas à sa façon.
  static RegisterNoticeText? of(
    AppLocalizations l10n,
    StaffAttendanceNotice notice, {
    required bool online,
  }) {
    final name = notice.name ?? '';
    return switch (notice.kind) {
      StaffAttendanceNoticeKind.markedPresent => RegisterNoticeText(
        PresenceStatus.present,
        l10n.hrPresRegToastPresent(name),
        _arrival(l10n, notice),
      ),
      StaffAttendanceNoticeKind.markedLate => RegisterNoticeText(
        PresenceStatus.late,
        l10n.hrPresRegToastLate(name),
        _arrival(l10n, notice),
      ),
      StaffAttendanceNoticeKind.markedAbsent => RegisterNoticeText(
        PresenceStatus.absent,
        l10n.hrPresRegToastAbsent(name),
        _absence(l10n, notice),
      ),
      StaffAttendanceNoticeKind.cleared => RegisterNoticeText(
        PresenceStatus.none,
        l10n.presenceMarkToastCleared(name),
      ),
      StaffAttendanceNoticeKind.remainingMarked => RegisterNoticeText(
        PresenceStatus.present,
        l10n.staffAttendanceToastRemaining(notice.count ?? 0),
        online ? l10n.hrPresRegToastSending : l10n.hrPresRegToastStored,
      ),
      StaffAttendanceNoticeKind.reportValidated => RegisterNoticeText(
        PresenceStatus.present,
        l10n.staffAttendanceToastValidated,
        online
            ? l10n.hrPresRegToastReportSending
            : l10n.hrPresRegToastReportStored,
      ),
      StaffAttendanceNoticeKind.reportReopened => RegisterNoticeText(
        PresenceStatus.none,
        l10n.hrPresRegToastReopened,
        l10n.hrPresRegToastReopenedDetail,
      ),
      StaffAttendanceNoticeKind.dayFrozen => RegisterNoticeText(
        PresenceStatus.late,
        l10n.hrPresRegToastFrozen,
        l10n.hrPresRegToastFrozenDetail,
      ),
      StaffAttendanceNoticeKind.justified => RegisterNoticeText(
        PresenceStatus.present,
        l10n.hrPresRegToastJustified,
        [
          name,
          if (notice.reason case final reason?)
            StaffAttendanceLabels.reason(l10n, reason),
        ].join(' · '),
      ),
      StaffAttendanceNoticeKind.justificationRemoved => RegisterNoticeText(
        PresenceStatus.none,
        l10n.hrPresRegToastJustificationRemoved,
        name,
      ),
      _ => null,
    };
  }

  static String? _arrival(AppLocalizations l10n, StaffAttendanceNotice notice) {
    final time = notice.time;
    final late = notice.lateMinutes ?? 0;
    if (time == null) return null;
    return late > 0
        ? l10n.hrPresRegToastLateAt(time.wire, late)
        : l10n.hrPresRegToastArrivedAt(time.wire);
  }

  /// Un vacataire à l'heure n'a pas de retenue : on ne lui en annonce pas.
  static String _absence(AppLocalizations l10n, StaffAttendanceNotice notice) =>
      switch (notice.reason) {
        final reason? => l10n.hrPresRegAbsentJustified(
          StaffAttendanceLabels.reason(l10n, reason),
        ),
        null =>
          notice.isHourly
              ? l10n.hrPresRegRowUnjustified
              : l10n.hrPresRegToastUnjustified,
      };
}
