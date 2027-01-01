import 'package:equatable/equatable.dart';

/// Un élève servi par une vente, et sa classe de l'année.
class SaleBeneficiary extends Equatable {
  final String studentId;

  /// `null` : la fiche de l'élève est introuvable (élève purgé).
  final String? fullName;

  /// `null` : l'élève n'est placé dans aucune classe de l'année.
  final String? classId;
  final String? classLabel;

  const SaleBeneficiary({
    required this.studentId,
    this.fullName,
    this.classId,
    this.classLabel,
  });

  @override
  List<Object?> get props => [studentId, fullName, classId, classLabel];
}
