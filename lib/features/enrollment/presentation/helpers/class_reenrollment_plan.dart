import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/reenrollment_ids.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_line.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/target_school_level_resolver.dart';

/// Un élève retenu pour la réinscription de sa classe, et sa ligne de lot.
class ClassReenrollmentEntry {
  final EnrollmentSummary summary;
  final ReenrollmentBatchLine line;
  final String targetLevelName;

  const ClassReenrollmentEntry({
    required this.summary,
    required this.line,
    required this.targetLevelName,
  });
}

/// Ce que donnerait « Réinscrire la classe » sur les lignes affichées (R23,
/// R24) — calcul pur, sans écriture.
///
/// - **admis** : candidat sans dossier de l'année, sans ligne en attente ni
///   tranchée, ni ajourné, ni de la dernière classe, avec un niveau visé ;
/// - **ajournés** : exclus et nommés (ils se réinscrivent un par un) ;
/// - **déjà réinscrits** : un dossier de l'année existe, ou le lot l'a fait.
class ClassReenrollmentPlan {
  final List<ClassReenrollmentEntry> admitted;
  final List<EnrollmentSummary> adjourned;
  final int alreadyReenrolled;

  /// Niveau précédent commun (« 5ème primaire »), s'il l'est.
  final String? previousLevelName;

  const ClassReenrollmentPlan({
    required this.admitted,
    required this.adjourned,
    required this.alreadyReenrolled,
    this.previousLevelName,
  });

  bool get isEmpty =>
      admitted.isEmpty && adjourned.isEmpty && alreadyReenrolled == 0;

  /// Niveau visé commun (« 6ème primaire »), s'il l'est.
  String? get targetLevelName {
    final names = {for (final e in admitted) e.targetLevelName};
    return names.length == 1 ? names.single : null;
  }

  factory ClassReenrollmentPlan.of(
    List<EnrollmentSummary> rows, {
    required List<SchoolLevelGroupBundle> referential,
    required String targetAcademicYearId,
    required String enrollmentDate,
  }) {
    final admitted = <ClassReenrollmentEntry>[];
    final adjourned = <EnrollmentSummary>[];
    final levelNames = <String>{};
    var already = 0;
    final levelNameById = {
      for (final bundle in referential)
        for (final level in bundle.levels) level.id: level.name,
    };
    for (final row in rows) {
      final info = row.reenrollment;
      if (info == null) continue;
      if (info.previousLevelName case final name?) levelNames.add(name);
      final batch = ReenrollmentBatchStatus.fromWire(info.batchStatus);
      final settled = info.batchStatus != null && batch.settledEnrolled;
      if (row.enrollmentId.isNotEmpty || settled) {
        already++;
        continue;
      }
      if (info.batchStatus == ReenrollmentBatchStatus.pending.wire) continue;
      // Un uuid5 de lot annulé au serveur ne resert pas : l'élève revient
      // par l'assistant unitaire, sous un id neuf.
      if (info.batchCode == 'ENROLLMENT_CANCELLED') continue;
      if (info.adjourned) {
        adjourned.add(row);
        continue;
      }
      if (info.lastLevel) continue;
      final target = resolveTargetSchoolLevel(
        schoolLevelGroups: referential,
        previousSchoolLevelLabel: info.previousLevelName,
        previousSchoolLevelGroupLabel: info.previousLevelGroupName,
        validatedPreviousYear: info.outcome != 'REPEATING',
      );
      if (target == null) continue;
      admitted.add(
        ClassReenrollmentEntry(
          summary: row,
          targetLevelName: levelNameById[target.schoolLevelId] ?? '',
          line: ReenrollmentBatchLine(
            enrollmentId: ReenrollmentIds.enrollmentId(
              studentId: row.student.id,
              targetAcademicYearId: targetAcademicYearId,
            ),
            studentId: row.student.id,
            academicYearId: targetAcademicYearId,
            schoolLevelGroupId: target.schoolLevelGroupId,
            schoolLevelId: target.schoolLevelId,
            enrollmentDate: enrollmentDate,
          ),
        ),
      );
    }
    return ClassReenrollmentPlan(
      admitted: admitted,
      adjourned: adjourned,
      alreadyReenrolled: already,
      previousLevelName: levelNames.length == 1 ? levelNames.single : null,
    );
  }
}
