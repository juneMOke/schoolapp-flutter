import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';

/// Un enseignant à proposer comme titulaire. [id] est celui du registre des
/// enseignants, pas celui de la fiche du personnel : le serveur n'accepte que
/// le premier.
class HomeroomCandidate extends Equatable {
  final String id;
  final String lastName;
  final String surname;
  final String firstName;

  const HomeroomCandidate({
    required this.id,
    required this.lastName,
    required this.surname,
    required this.firstName,
  });

  @override
  List<Object?> get props => [id, lastName, surname, firstName];
}

/// Ce que l'écran Listes d'élèves demande au serveur : les documents et le
/// titulaire. Les listes, elles, se lisent sur la tablette.
abstract class ClassListsRepository {
  /// Envoie la file, vérifie qu'aucun changement de ces classes n'attend, puis
  /// demande le document ([ClassListHeldFailure] sinon). [cancel] abandonne
  /// l'attente ([ClassListCancelledFailure]).
  Future<Either<Failure, PrintableDocument>> download(
    ClassListRequest request, {
    ClassListCancel? cancel,
  });

  /// Les enseignants en poste, par nom.
  Future<Either<Failure, List<HomeroomCandidate>>> teachers();

  /// Pose le titulaire, ou le retire ([teacherId] nul), sur le serveur puis sur
  /// la tablette. [UncertainOutcomeFailure] : le serveur l'a peut-être fait.
  Future<Either<Failure, Unit>> setHomeroomTeacher(
    String classroomId,
    String? teacherId,
  );
}
