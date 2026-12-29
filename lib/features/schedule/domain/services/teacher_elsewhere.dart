import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';

/// Les heures qu'un enseignant donne dans une autre classe.
class TeacherClassHours extends Equatable {
  final String classroomId;
  final String classroomLabel;
  final int hours;

  const TeacherClassHours({
    required this.classroomId,
    required this.classroomLabel,
    required this.hours,
  });

  @override
  List<Object?> get props => [classroomId, classroomLabel, hours];
}

/// « Kashala enseigne aussi en » : les autres classes d'un enseignant, une
/// séance valant une heure.
class TeacherElsewhere {
  const TeacherElsewhere._();

  /// D'après les versions **publiées** : un brouillon n'est pas encore un
  /// enseignement. Rangées par nom de classe.
  static List<TeacherClassHours> of(
    String? teacherId,
    Iterable<TeacherBooking> bookings,
  ) {
    if (teacherId == null || teacherId.isEmpty) return const [];
    final byClass = <String, TeacherClassHours>{};
    for (final booking in bookings) {
      if (booking.isDraft || booking.teacherId != teacherId) continue;
      byClass[booking.classroomId] = TeacherClassHours(
        classroomId: booking.classroomId,
        classroomLabel: booking.classroomLabel,
        hours: (byClass[booking.classroomId]?.hours ?? 0) + 1,
      );
    }
    return byClass.values.toList()
      ..sort((a, b) => a.classroomLabel.compareTo(b.classroomLabel));
  }
}
