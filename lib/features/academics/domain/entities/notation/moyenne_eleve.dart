import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';

/// Moyenne (%) d'un élève sur une sous-période ; [moyenne] est `null` s'il n'a
/// aucune note comptée.
class MoyenneEleve extends Equatable {
  final String studentId;
  final String firstName;
  final String lastName;
  final String? middleName;
  final double? moyenne;

  /// La cote saisie pour le bulletin remplace la moyenne des évaluations.
  final bool coteSaisie;

  /// Absent ou dispensé sur le bulletin : l'élève n'a pas de moyenne ici.
  final CoteStatut? statut;

  const MoyenneEleve({
    required this.studentId,
    required this.firstName,
    required this.lastName,
    this.middleName,
    this.moyenne,
    this.coteSaisie = false,
    this.statut,
  });

  @override
  List<Object?> get props => [
    studentId,
    firstName,
    lastName,
    middleName,
    moyenne,
    coteSaisie,
    statut,
  ];
}
