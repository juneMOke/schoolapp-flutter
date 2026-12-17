import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_class_change.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_attachments_read.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sheet/dossier_sheet_launcher.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/level_correction/consultation_level_correction.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_document_opener.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/student_suspension.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_candidate.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_target.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/suspension_flow.dart';
import 'package:school_app_flutter/features/student_photo/presentation/edit/student_photo_launcher.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les gestes déjà en place ailleurs, repris tels quels par le dossier : la
/// fiche (G4, I6), la photo (G5), une pièce (G6), la classe (G3) et la
/// désactivation / réactivation (I7, Q5). Le dossier se relit ensuite de
/// lui-même (flux de changements) ; [onDone] force une relecture au cas où.
class DossierGestures {
  final BuildContext context;
  final DossierFacts facts;
  final VoidCallback onDone;

  const DossierGestures(this.context, this.facts, {required this.onDone});

  DossierView get _view => facts.view;
  String get _name => DossierTexts.studentName(_view.detail.student);

  /// [canPhoto] : « Ajouter une photo » dans le bandeau de la fiche.
  Future<void> printSheet({required bool canPhoto}) {
    final e = _view.detail.enrollment;
    return DossierSheetLauncher.open(
      context,
      enrollmentId: e.id,
      studentId: e.studentId,
      academicYearId: e.academicYearId,
      studentName: _name,
      hasPhoto: _view.hasPhoto,
      onAddPhoto: canPhoto ? addPhoto : null,
    );
  }

  /// G5 : prendre la photo (la carte, le bandeau de la fiche).
  Future<void> addPhoto() async {
    if (!context.mounted) return;
    await StudentPhotoLauncher.capture(
      context,
      studentId: _view.detail.enrollment.studentId,
      studentName: _name,
    );
  }

  /// G6 : les octets gardés sur l'appareil, sans partage ; un message si le
  /// fichier n'est pas là.
  Future<void> openAttachment(DossierAttachment a) => openStudentDocumentFile(
    context,
    documentId: a.id,
    fileName: a.fileName,
    mimeType: a.mimeType,
    sizeBytes: a.sizeBytes,
    title: DossierAttachmentsRead.titleOf(
      AppLocalizations.of(context)!,
      a.kind,
    ),
  );

  /// G3 : `null` sans classe au dossier (rien à changer).
  DossierClassChange? classChange(AcademicYearContext? year) {
    final levels = levelOptionsFromAcademicYearContext(year);
    final subject = consultationLevelCorrectionSubject(_view.detail, levels);
    return subject == null
        ? null
        : DossierClassChange(subject: subject, levels: levels);
  }

  Future<void> deactivate() async {
    final done = await SuspensionFlow.suspend(context, [
      _candidate,
    ], doneDuration: AppMotion.noticeHold);
    if (done > 0 && context.mounted) onDone();
  }

  Future<void> reactivate() async {
    // Le rappel « depuis quand, pourquoi » de la fenêtre (comme la v1).
    final done = await SuspensionFlow.reactivate(context, [
      _candidate,
    ], suspension: _openSuspension);
    if (done > 0 && context.mounted) onDone();
  }

  StudentSuspension? get _openSuspension {
    final open = _view.suspension;
    if (open == null) return null;
    final e = _view.detail.enrollment;
    return StudentSuspension(
      id: open.periodId,
      enrollmentId: e.id,
      studentId: e.studentId,
      academicYearId: e.academicYearId,
      suspendedAt: open.since,
      suspendedBy: open.by?.name,
      reason: SuspensionReason.fromWire(open.reason),
      precision: open.precision,
    );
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
