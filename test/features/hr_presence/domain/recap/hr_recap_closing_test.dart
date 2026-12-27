import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';

import '../../hr_presence_builders.dart';

void main() {
  StaffAttendanceLock lock({required bool locked, RecordSyncState? sync}) =>
      StaffAttendanceLock(
        kind: StaffAttendanceLockKind.month,
        periodStart: '2026-10-01',
        locked: locked,
        syncState: sync ?? RecordSyncState.synced,
      );

  HrRecapClosing closing(
    HrAttendanceRecap recap, {
    StaffAttendanceLock? on,
    Set<String> retained = const {},
  }) => HrRecapClosing(recap: recap, lock: on, retained: retained);

  const absence = HrAttendanceUnjustifiedDay(
    staffMemberId: 'a-1',
    date: '2026-10-05',
  );

  test('l\'étape en cours est la première à faire', () {
    expect(closing(recapOf()).current, HrRecapStep.scored);
    expect(
      closing(recapOf(unscored: 0, unjustifiedDays: const [absence])).current,
      HrRecapStep.decided,
    );
    expect(
      closing(
        recapOf(unscored: 0, unjustifiedDays: const [absence]),
        retained: {'a-1|2026-10-05'},
      ).current,
      HrRecapStep.closed,
    );
    expect(closing(recapOf(closed: true)).doneCount, 4);
  });

  test('des jours non pointés n\'empêchent pas de clore ; une absence non '
      'tranchée, si', () {
    expect(closing(recapOf(closable: true)).canClose, isTrue);
    expect(
      closing(
        recapOf(closable: true, unjustifiedDays: const [absence]),
      ).canClose,
      isFalse,
    );
    expect(closing(recapOf()).canClose, isFalse);
  });

  test('clos ici, pas encore reçu : clos, mais pas transmis', () {
    final waiting = closing(
      recapOf(),
      on: lock(locked: true, sync: RecordSyncState.pending),
    );
    expect(waiting.isClosed, isTrue);
    expect(waiting.sending, HrRecapSending.pending);
    expect(waiting.current, HrRecapStep.sent);
    expect(waiting.doneCount, 3);
  });

  test('une réouverture en attente l\'emporte sur le serveur', () {
    final reopened = closing(
      recapOf(closed: true),
      on: lock(locked: false, sync: RecordSyncState.pending),
    );
    expect(reopened.isClosed, isFalse);
    expect(reopened.reopenPending, isTrue);
  });

  test('une réouverture refusée laisse le mois clos et transmis', () {
    final refused = closing(
      recapOf(closed: true),
      on: lock(locked: true, sync: RecordSyncState.failed),
    );
    expect(refused.reopenRefused, isTrue);
    expect(refused.sending, HrRecapSending.received);
  });
}
