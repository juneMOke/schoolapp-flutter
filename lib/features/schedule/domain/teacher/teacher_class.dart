import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';

/// Une classe du professeur, telle que l'emploi du temps la montre : ce qui la
/// situe dans le calendrier, sa salle et son effectif.
class TeacherClass extends Equatable {
  final TimetableClassOption option;
  final int students;

  const TeacherClass({required this.option, required this.students});

  String get id => option.classroomId;

  @override
  List<Object?> get props => [option, students];
}

/// Un professeur de la « Vue professeur », réservée à la direction.
class TimetableTeacher extends Equatable {
  final String id;
  final String name;

  /// Ses matières, dans l'ordre alphabétique : « Mathématiques ».
  final List<String> subjects;

  const TimetableTeacher({
    required this.id,
    required this.name,
    required this.subjects,
  });

  @override
  List<Object?> get props => [id, name, subjects];
}
