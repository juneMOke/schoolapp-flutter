import 'package:equatable/equatable.dart';

enum UntreatedDecision {
  accepted('ACCEPTEE'),
  redo('REPRISE_DEMANDEE');

  const UntreatedDecision(this.wire);
  final String wire;

  static UntreatedDecision? fromWire(String? value) =>
      values.where((d) => d.wire == value).firstOrNull;
}

/// Une leçon qu'un enseignant a laissée de côté dans une classe.
class UntreatedLesson extends Equatable {
  final String lessonId;
  final String courseId;
  final String lessonTitle;
  final String chapterTitle;
  final int? chapterRank;
  final String subject;
  final String className;
  final String? teacher;
  final String reason;
  final DateTime? markedAt;
  final UntreatedDecision? decision;

  const UntreatedLesson({
    required this.lessonId,
    required this.courseId,
    required this.lessonTitle,
    required this.chapterTitle,
    this.chapterRank,
    required this.subject,
    required this.className,
    this.teacher,
    this.reason = '',
    this.markedAt,
    this.decision,
  });

  /// Une leçon n'a qu'une marque par cours.
  String get key => '$lessonId|$courseId';

  @override
  List<Object?> get props => [
    lessonId,
    courseId,
    lessonTitle,
    chapterTitle,
    chapterRank,
    subject,
    className,
    teacher,
    reason,
    markedAt,
    decision,
  ];
}
