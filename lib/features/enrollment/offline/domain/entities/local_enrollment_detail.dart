import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/rules/annual_matriculation_number.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_generated_document.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';

/// Détail complet d'un dossier (inscription + élève + tuteurs + documents).
class LocalEnrollmentDetail extends Equatable {
  final LocalEnrollment enrollment;
  final LocalStudent student;
  final List<LocalParent> parents;
  final List<LocalGeneratedDocument> documents;

  const LocalEnrollmentDetail({
    required this.enrollment,
    required this.student,
    this.parents = const [],
    this.documents = const [],
  });

  /// Le matricule à montrer : celui de l'année, le classique à défaut.
  String? get displayMatricule => AnnualMatriculationNumber.shown(
    annual: enrollment.annualMatriculationNumber,
    classic: student.matriculationNumber,
  );

  @override
  List<Object?> get props => [enrollment, student, parents, documents];
}
