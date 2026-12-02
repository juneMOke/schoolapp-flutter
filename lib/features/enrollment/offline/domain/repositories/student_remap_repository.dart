import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';

/// Issue d'un rattachement, vue par l'écran.
enum StudentRemapResult { remapped, targetAlreadyEnrolled, notFound }

/// Dossier refusé `DUPLICATE_STUDENT` (saisi hors ligne) : les élèves que le
/// serveur a reconnus, et le rattachement à l'un d'eux (Inscriptions v1).
abstract class StudentRemapRepository {
  Future<Either<Failure, List<ReviewNoteItem>>> duplicateMatchesOf(
    String enrollmentId,
  );

  Future<Either<Failure, StudentRemapResult>> remap({
    required String enrollmentId,
    required String toStudentId,
  });
}
