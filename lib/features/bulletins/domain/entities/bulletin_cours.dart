import 'package:equatable/equatable.dart';

/// Un cours d'un bulletin, tel qu'il a été figé au scellement (ou calculé à
/// l'instant pour un provisoire). [pourcentage] nul : rien n'y est compté.
class BulletinCours extends Equatable {
  final String libelle;
  final double? pourcentage;

  const BulletinCours({required this.libelle, this.pourcentage});

  @override
  List<Object?> get props => [libelle, pourcentage];
}

/// Un cours dont personne n'a l'examen : le serveur refuse de sceller tant
/// qu'il n'est pas noté, ou déclaré « sans examen ».
class BulletinExamenManquant extends Equatable {
  final String coursId;
  final String libelle;
  final String? periodeScolaireId;

  const BulletinExamenManquant({
    required this.coursId,
    required this.libelle,
    this.periodeScolaireId,
  });

  /// Les cours nommés par le refus `EXAM_REQUIRED` (`details.cours`).
  static List<BulletinExamenManquant> of(Map<String, dynamic>? details) => [
    if (details?['cours'] case final List<dynamic> cours)
      for (final raw in cours)
        if (raw case {
          'coursId': final String coursId,
          'libelle': final String libelle,
        })
          BulletinExamenManquant(
            coursId: coursId,
            libelle: libelle,
            periodeScolaireId: raw['periodeScolaireId'] as String?,
          ),
  ];

  @override
  List<Object?> get props => [coursId, libelle, periodeScolaireId];
}
