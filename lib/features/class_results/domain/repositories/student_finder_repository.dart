import 'package:school_app_flutter/features/class_results/domain/entities/student_finder_entry.dart';

/// Le roster de l'école sur l'appareil, pour « Retrouver un élève ».
abstract class StudentFinderRepository {
  /// Les élèves affectés (ACTIVE) dans une classe de l'année.
  Future<List<StudentFinderEntry>> activeMembers(String academicYearId);
}
