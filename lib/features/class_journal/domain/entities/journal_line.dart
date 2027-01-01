import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_ids.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_status_rule.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_entry.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_seance_key.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';

/// « Leçon 3 sur 5 », terminée ou non.
typedef JournalTaggedLesson = ({int rank, int count, bool done});

/// L'étiquette « Chap. i · séance n » d'une séance rattachée.
class JournalChapterTag extends Equatable {
  /// Rang du chapitre dans le cours, à partir de 1.
  final int number;
  final String title;

  /// Rang de cette séance parmi les séances renseignées du chapitre ; `null`
  /// tant qu'elle n'est pas renseignée.
  final int? seanceNo;

  /// La leçon vue, son rang dans le chapitre, et si la séance l'a terminée.
  final JournalTaggedLesson? lesson;

  const JournalChapterTag({
    required this.number,
    required this.title,
    this.seanceNo,
    this.lesson,
  });

  @override
  List<Object?> get props => [number, title, seanceNo, lesson];
}

/// Une pause de la grille de sonnerie de l'école (heures `HH:mm:ss`).
class JournalBreak extends Equatable {
  final String start;
  final String end;

  const JournalBreak({required this.start, required this.end});

  @override
  List<Object?> get props => [start, end];
}

/// Une ligne de la feuille du jour : une séance, et ce qui y a été saisi.
class JournalLine extends Equatable {
  final String timeSlotId;

  /// `null` : une séance écrite dont le créneau a disparu de la grille de
  /// l'école depuis — elle reste lisible, rangée en fin de journée.
  final TimeSlot? slot;
  final String coursId;

  /// La branche (matière) du cours.
  final String subjectLabel;
  final String classroomLabel;

  /// La salle de la séance, si l'emploi du temps la dit.
  final String? room;

  /// Le rang de la classe parmi celles du professeur : sa couleur.
  final int classRank;

  /// `null` : séance vierge.
  final JournalEntry? entry;

  /// `false` : une entrée dont la séance n'est plus à l'emploi du temps
  /// actuel — elle reste lisible à sa date.
  final bool scheduled;
  final JournalStatus status;
  final JournalChapterTag? chapter;

  /// Le chapitre au programme du cours, pour une séance encore vide.
  final JournalChapterRef? planned;

  /// La pause de l'école entre la ligne précédente et celle-ci, s'il y en a.
  final JournalBreak? breakBefore;

  const JournalLine({
    required this.timeSlotId,
    required this.slot,
    required this.coursId,
    required this.subjectLabel,
    required this.classroomLabel,
    required this.status,
    this.room,
    this.classRank = 0,
    this.entry,
    this.scheduled = true,
    this.chapter,
    this.planned,
    this.breakBefore,
  });

  JournalSeanceKey keyOn(DateTime date) =>
      JournalSeanceKey(coursId: coursId, date: date, timeSlotId: timeSlotId);

  /// L'identifiant de l'entrée de cette séance, écrite ou non.
  String idOn(DateTime date) => JournalIds.entryId(keyOn(date));

  bool get isFilled =>
      status == JournalStatus.filled || status == JournalStatus.prepared;

  /// Rien n'est écrit.
  bool get isBlank => entry?.isBlank ?? true;

  /// Passée ou en cours : elle attend d'être remplie, pas préparée.
  bool isDue(DateTime date, DateTime now) =>
      JournalStatusRule.phaseOf(date, now: now, slot: slot) !=
      JournalPhase.before;

  /// Le rang d'un créneau disparu de la grille : après tous les autres.
  static const int unknownSlotOrder = 1 << 30;

  /// Le rang du créneau, pour trier ; une ligne sans créneau va en fin.
  int get order => slot?.order ?? unknownSlotOrder;

  JournalLine withBreakBefore(JournalBreak? pause) => JournalLine(
    timeSlotId: timeSlotId,
    slot: slot,
    coursId: coursId,
    subjectLabel: subjectLabel,
    classroomLabel: classroomLabel,
    status: status,
    room: room,
    classRank: classRank,
    entry: entry,
    scheduled: scheduled,
    chapter: chapter,
    planned: planned,
    breakBefore: pause,
  );

  @override
  List<Object?> get props => [
    timeSlotId,
    slot,
    coursId,
    subjectLabel,
    classroomLabel,
    room,
    classRank,
    entry,
    scheduled,
    status,
    chapter,
    planned,
    breakBefore,
  ];
}
