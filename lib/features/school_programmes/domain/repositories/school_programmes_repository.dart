import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';

/// Ce que le serveur accepte au plus.
abstract final class ProgrammeLimits {
  static const int title = 255;
  static const int lessons = 100;
  static const int message = 500;
}

/// Un chapitre à enregistrer. [lessons] est la liste entière, dans l'ordre :
/// une leçon sans `id` est neuve, une leçon absente est retirée.
typedef ChapterDraft = ({
  String branchId,
  String title,
  String? periodId,
  List<({String? id, String title, String? goal, String? code})> lessons,
});

typedef UntreatedLessons = ({
  List<UntreatedLesson> waiting,
  List<UntreatedLesson> seen,
});

/// Les programmes de l'école, vus et réglés par la direction. Tout se lit et
/// s'écrit en ligne ; chaque geste rend le programme entier à jour.
abstract interface class SchoolProgrammesRepository {
  /// Sans [levelId], le serveur choisit le premier niveau.
  Future<Either<Failure, ProgrammesOverview>> overview({
    required String academicYearId,
    String? levelId,
  });

  Future<Either<Failure, ProgrammeDetail>> detail(String programmeId);

  Future<Either<Failure, List<OrderChange>>> changes(String programmeId);

  Future<Either<Failure, UntreatedLessons>> untreated({
    required String academicYearId,
    required String levelId,
  });

  /// [chapterId] nul : un chapitre neuf.
  Future<Either<Failure, ProgrammeDetail>> saveChapter(
    ProgrammeDetail programme, {
    String? chapterId,
    required ChapterDraft draft,
  });

  Future<Either<Failure, ProgrammeDetail>> deleteChapter(
    ProgrammeDetail programme,
    String chapterId,
  );

  /// Un chapitre d'enseignant devient un chapitre de l'école.
  Future<Either<Failure, ProgrammeDetail>> adoptChapter(
    ProgrammeDetail programme,
    String chapterId,
  );

  Future<Either<Failure, ProgrammeDetail>> saveOrder(
    ProgrammeDetail programme, {
    required List<({String id, String? periodId})> chapters,
    String? message,
  });

  Future<Either<Failure, UntreatedLesson>> decide(
    UntreatedLesson lesson,
    UntreatedDecision decision, {
    String? message,
  });
}
