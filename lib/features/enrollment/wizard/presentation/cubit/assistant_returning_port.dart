import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_draft_discarder.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidates_repository.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_target.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/usecases/enrollment_suspension_use_cases.dart';

/// Ce dont l'assistant a besoin pour R5, réuni : la sonde en ligne, la
/// réactivation v1 (même geste, même outbox), et l'abandon du brouillon neuf.
class AssistantReturningPort {
  final ReturningCandidatesRepository _candidates;
  final ResolveSuspensionTargetUseCase _resolve;
  final ReactivateStudentsUseCase _reactivate;
  final LoadEnrollmentSuspensionUseCase _suspension;
  final EnrollmentDraftDiscarder _discarder;

  const AssistantReturningPort({
    required ReturningCandidatesRepository candidates,
    required ResolveSuspensionTargetUseCase resolve,
    required ReactivateStudentsUseCase reactivate,
    required LoadEnrollmentSuspensionUseCase suspension,
    required EnrollmentDraftDiscarder discarder,
  }) : _candidates = candidates,
       _resolve = resolve,
       _reactivate = reactivate,
       _suspension = suspension,
       _discarder = discarder;

  Future<Either<Failure, List<ReturningCandidate>>> find({
    required String lastName,
    required String surname,
    String? firstName,
  }) => _candidates.find(
    lastName: lastName,
    surname: surname,
    firstName: firstName,
  );

  /// L'inscription de l'élève cette année, cherchée sur la tablette.
  Future<Either<Failure, SuspensionTarget?>> targetOf({
    required String studentId,
    required String academicYearId,
  }) => _resolve(studentId: studentId, academicYearId: academicYearId);

  /// Le geste de réactivation v1, en outbox.
  Future<Either<Failure, int>> reactivate(SuspensionTarget target) =>
      _reactivate([target]);

  /// L'inscription porte-t-elle une désactivation ouverte ? (reprise d'un
  /// dossier rattaché par REACTIVATE).
  Future<bool> isSuspended(String enrollmentId) async {
    final result = await _suspension(enrollmentId);
    return result.fold((_) => false, (s) => s != null && s.isOpen);
  }

  /// L'élève provisoire part après le rattachement ; rend `true` quand une
  /// photo ou des pièces sont parties avec lui.
  Future<bool> discard({
    String? enrollmentId,
    required String studentId,
    required String attachedStudentId,
  }) async {
    final result = await _discarder.discardAttached(
      enrollmentId: enrollmentId,
      draftStudentId: studentId,
      attachedStudentId: attachedStudentId,
    );
    return result.fold((_) => false, (dropped) => dropped);
  }
}
