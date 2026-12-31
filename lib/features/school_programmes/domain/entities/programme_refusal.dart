import 'package:school_app_flutter/core/error/failures.dart';

/// Ce que le serveur refuse sur un programme (`detailCode` d'un 422).
enum ProgrammeRefusal {
  changed('PROGRAMME_CHANGED'),
  chapterStarted('CHAPITRE_STARTED'),
  chapterInUse('CHAPITRE_IN_USE'),
  chapterDuplicate('CHAPITRE_DUPLICATE'),
  chapterOfTeacher('CHAPITRE_OF_TEACHER'),
  lessonInUse('LECON_IN_USE'),
  lessonRequired('LECON_REQUIRED'),
  lessonNotMarked('LECON_NOT_MARKED'),
  periodUnknown('SOUS_PERIODE_MISMATCH'),
  branchUnknown('COURS_PROGRAMME_MISMATCH');

  const ProgrammeRefusal(this.code);
  final String code;

  static ProgrammeRefusal? of(Failure failure) {
    final code = failure is ApiErrorDetails ? failure.detailCode : null;
    return values.where((r) => r.code == code).firstOrNull;
  }

  /// L'écran montrait une version dépassée : il faut la relire.
  bool get outdated => switch (this) {
    changed ||
    chapterStarted ||
    lessonNotMarked ||
    periodUnknown ||
    branchUnknown => true,
    _ => false,
  };
}
