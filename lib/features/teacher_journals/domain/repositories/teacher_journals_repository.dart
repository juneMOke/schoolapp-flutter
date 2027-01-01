import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';

/// Les journaux des enseignants, suivis par la direction. Tout est en ligne :
/// sa tablette n'a ni les emplois du temps ni les journaux.
abstract interface class TeacherJournalsRepository {
  /// [monday] nul : la semaine en cours, selon le serveur.
  Future<Either<Failure, TeacherJournalsWeek>> week({DateTime? monday});

  Future<Either<Failure, JournalGesture>> sign(String teacherId, DateTime day);

  Future<Either<Failure, Unit>> unsign(String teacherId, DateTime day);
}
