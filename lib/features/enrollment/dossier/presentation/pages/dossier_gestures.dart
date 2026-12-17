import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/documents/first_enrollment_documents.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_candidate.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_target.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/suspension_flow.dart';

/// Les gestes déjà en place ailleurs, repris tels quels par le dossier :
/// la fiche d'inscription (I6, fenêtre commune de la liste) et la
/// désactivation / réactivation (I7, Q5, fenêtres communes). Le dossier se
/// relit ensuite de lui-même (flux de changements) ; [onDone] force une
/// relecture au cas où.
class DossierGestures {
  final BuildContext context;
  final DossierFacts facts;
  final VoidCallback onDone;

  const DossierGestures(this.context, this.facts, {required this.onDone});

  DossierView get _view => facts.view;

  Future<void> printSheet() {
    final e = _view.detail.enrollment;
    return FirstEnrollmentDocuments(context).printSheet(
      enrollmentId: e.id,
      studentId: e.studentId,
      academicYearId: e.academicYearId,
    );
  }

  Future<void> deactivate() async {
    final done = await SuspensionFlow.suspend(context, [
      _candidate,
    ], doneDuration: AppMotion.noticeHold);
    if (done > 0 && context.mounted) onDone();
  }

  Future<void> reactivate() async {
    final done = await SuspensionFlow.reactivate(context, [_candidate]);
    if (done > 0 && context.mounted) onDone();
  }

  SuspensionCandidate get _candidate {
    final e = _view.detail.enrollment;
    final s = _view.detail.student;
    return SuspensionCandidate(
      target: SuspensionTarget(
        enrollmentId: e.id,
        studentId: e.studentId,
        academicYearId: e.academicYearId,
      ),
      lastName: s.lastName,
      middleName: s.surname,
      firstName: s.firstName,
      classLabel: facts.levelName,
    );
  }
}
