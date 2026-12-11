import 'package:equatable/equatable.dart';

/// Ce que vise une clôture ou une liste de bulletins : une étape
/// (`sousPeriodeId`, classe par étape) ou une période (`periodeScolaireId`).
class BulletinCible extends Equatable {
  final String classroomId;
  final String id;

  /// Vrai : une étape ; faux : une période.
  final bool etape;

  const BulletinCible({
    required this.classroomId,
    required this.id,
    required this.etape,
  });

  /// Les paramètres de requête communs aux routes ; [studentIds] restreint
  /// un PDF de classe à une sélection (≤ 100, ordre de la classe imposé).
  Map<String, dynamic> toQuery({List<String>? studentIds}) => {
    'classroomId': classroomId,
    etape ? 'sousPeriodeId' : 'periodeScolaireId': id,
    if (studentIds != null && studentIds.isNotEmpty) 'studentIds': studentIds,
  };

  @override
  List<Object?> get props => [classroomId, id, etape];
}
