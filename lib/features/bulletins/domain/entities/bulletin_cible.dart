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

  /// Les paramètres de requête communs aux quatre routes.
  Map<String, dynamic> toQuery() => {
    'classroomId': classroomId,
    etape ? 'sousPeriodeId' : 'periodeScolaireId': id,
  };

  @override
  List<Object?> get props => [classroomId, id, etape];
}
