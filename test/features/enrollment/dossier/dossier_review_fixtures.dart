import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';

/// [view] avec un autre statut, état de synchro ou refus, d'autres tuteurs
/// ou un autre élève.
DossierView reshaped(
  DossierView view, {
  OfflineEnrollmentStatus? status,
  SyncState? syncState,
  EnrollmentType? type,
  List<LocalParent>? parents,
  LocalStudent? student,
  String? syncError,
}) {
  final e = view.detail.enrollment;
  return DossierView(
    detail: LocalEnrollmentDetail(
      enrollment: LocalEnrollment(
        id: e.id,
        studentId: e.studentId,
        enrollmentType: type ?? e.enrollmentType,
        status: status ?? e.status,
        academicYearId: e.academicYearId,
        schoolLevelId: e.schoolLevelId,
        schoolLevelGroupId: e.schoolLevelGroupId,
        enrollmentDate: e.enrollmentDate,
        syncState: syncState ?? e.syncState,
        firstSchooling: e.firstSchooling,
      ),
      student: student ?? view.detail.student,
      parents: parents ?? view.detail.parents,
    ),
    firstSchooling: view.firstSchooling,
    gaps: view.gaps,
    recordedAt: view.recordedAt,
    confirmedBy: view.confirmedBy,
    fees: view.fees,
    attachments: view.attachments,
    suspension: view.suspension,
    history: view.history,
    pendingSync: view.pendingSync,
    syncError: syncError ?? view.syncError,
  );
}
