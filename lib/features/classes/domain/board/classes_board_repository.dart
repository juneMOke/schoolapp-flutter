import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';

/// La lecture commune des trois onglets.
abstract interface class ClassesBoardRepository {
  /// Quelque chose que la page montre a pu changer : mouvement, inscription,
  /// désactivation, classe.
  Stream<void> get changes;

  /// L'année [academicYearId], lue sur la tablette.
  Future<Either<Failure, ClassesBoard>> read(String academicYearId);

  /// Les classes où l'enseignant connecté a un cours : l'affichage s'y limite
  /// (décision 6).
  Future<Either<Failure, Set<String>>> ownClassroomIds();

  /// Une année passée : tirée du serveur puis gardée ; hors ligne, la dernière
  /// copie, avec sa date.
  Future<Either<Failure, PastYearBoard>> readPast(String academicYearId);

  /// La copie gardée, sans rien demander au serveur : ses effectifs ne bougent
  /// plus, mais les motifs des inactifs descendent à part, parfois après elle.
  Future<Either<Failure, PastYearBoard>> rereadPast(String academicYearId);
}

class PastYearBoard {
  final ClassesBoard board;
  final DateTime fetchedAt;

  /// Faux quand le serveur n'a pas répondu : c'est la copie gardée.
  final bool isFresh;

  const PastYearBoard({
    required this.board,
    required this.fetchedAt,
    required this.isFresh,
  });
}
