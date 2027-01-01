import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_review_cubit.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';
import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_entry.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_lesson.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_seance_key.dart';
import 'package:school_app_flutter/features/class_journal/domain/repositories/journal_repository.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_calendar.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_ids.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/journal_entry_use_cases.dart';
import 'package:school_app_flutter/features/class_journal/domain/usecases/prefill_journal_use_case.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_change_source.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_week_cubit.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_detail.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_enums.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_objectif.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/programme.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/programme_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_row.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';

import '../../journal_fixtures.dart';

/// Les cours : de vrais identifiants, l'entrée d'une séance s'en déduit.
const k7A = '11111111-1111-4111-8111-1111111111a7';
const k7B = '11111111-1111-4111-8111-1111111111b7';
const k8A = '11111111-1111-4111-8111-1111111111a8';

const lessonsOf7B = {
  k7B: [
    JournalLessonRef(id: 'l1', title: 'Découvrir', settled: true),
    JournalLessonRef(
      id: 'l2',
      title: 'Prendre 1/2 d\'un tout',
      goal: 'Partager',
    ),
    JournalLessonRef(id: 'l3', title: 'S\'exercer'),
  ],
};

String slot(int order) => '22222222-2222-4222-8222-22222222220$order';

final _slots = [
  for (final s in kSchoolSlots)
    TimeSlot(
      id: slot(s.order),
      order: s.order,
      startTime: s.startTime,
      endTime: s.endTime,
    ),
];

class _Programme extends Mock implements ProgrammeRepository {}

class MemoryJournal extends Fake implements JournalRepository {
  final Map<String, JournalEntry> entries = {};
  final List<JournalEntry> saved = [];
  Failure? refusal;

  @override
  Future<Either<Failure, List<JournalEntry>>> entriesOfCours(
    Set<String> coursIds,
  ) async => Right([
    for (final e in entries.values)
      if (coursIds.contains(e.coursId)) e,
  ]);

  @override
  Future<Either<Failure, JournalEntry>> save(
    JournalSeanceKey key, {
    required JournalFields fields,
    String? chapitreId,
    JournalLesson? lesson,
  }) async {
    if (refusal case final failure?) return Left(failure);
    final entry = JournalEntry(
      id: JournalIds.entryId(key),
      coursId: key.coursId,
      date: key.date,
      timeSlotId: key.timeSlotId,
      chapitreId: chapitreId,
      lesson: lesson,
      fields: fields,
      syncState: RecordSyncState.pending,
      clientUpdatedAt: DateTime.utc(2026, 10, 14, 10, 0, saved.length),
    );
    entries[entry.id] = entry;
    saved.add(entry);
    return Right(entry);
  }
}

/// Le suivi de la direction, en mémoire.
class MemoryReview extends Cubit<JournalReview> implements JournalReviewCubit {
  final List<String> read = [];
  final List<(String, String)> replies = [];

  MemoryReview([super.review = JournalReview.empty]);

  void show(JournalReview review) => emit(review);

  @override
  Future<void> refresh() async {}

  @override
  Future<void> markRead(List<String> remarkIds) async => read.addAll(remarkIds);

  @override
  Future<Failure?> reply(String remarkId, String id, String text) async {
    replies.add((remarkId, text));
    return null;
  }
}

/// Une semaine de Mme Kashala : maths en 7A, 7B et 8A. Mercredi 14 octobre
/// 2026, 10 h 35 à Kinshasa — la 4e heure se tient.
class JournalWeekBench {
  final MemoryJournal journal = MemoryJournal();
  final _Programme _programme = _Programme();
  DateTime instant = DateTime.utc(2026, 10, 14, 9, 35);
  List<CalendarElement> Function(DateTime day) closedOn = (_) => const [];
  Failure? failure;
  bool withCourses = true;
  int reads = 0;

  /// Les leçons des chapitres, par cours ; vide, l'école n'en donne pas.
  Map<String, List<JournalLessonRef>> lessons = const {};

  static final wednesday = DateTime(2026, 10, 14);
  static final year = AcademicYear(
    id: 'ay',
    name: '2026-2027',
    startDate: DateTime(2026, 9, 7),
    endDate: DateTime(2027, 7, 2),
    current: true,
  );

  static const chapters = {
    k7A: ('ch-7a', 'Fractions', 6),
    k7B: ('ch-7b', 'Proportionnalité', 7),
    k8A: ('ch-8a', 'Proportionnalité', 3),
  };

  static const written = JournalFields(
    cb: 'Traiter des situations où il faut additionner des fractions',
    objectif: 'Être capable d\'additionner et soustraire des fractions',
    contenu: 'Fractions : addition et soustraction',
    strategie: 'Exercices gradués, Remédiation',
    ressources: 'Fiche de synthèse, fractions',
    evaluation: 'Devoir à domicile : exercices 6 et 7 du manuel',
  );

  JournalWeekBench() {
    for (final MapEntry(:key, :value) in chapters.entries) {
      final chapitre = Chapitre(
        id: value.$1,
        coursId: key,
        ordre: value.$3 - 1,
        titre: value.$2,
        statut: ChapitreStatut.enCours,
        objectifs: const [
          ChapitreObjectif(
            id: 'o',
            texte: 'Être capable de restituer le vocabulaire',
          ),
        ],
        strategies: const ['Jeu de rôle', 'Exposé magistral'],
      );
      when(() => _programme.loadProgramme(key)).thenAnswer(
        (_) async => Right(
          Programme(
            coursId: key,
            chapitres: [ProgrammeChapitre(chapitre: chapitre)],
          ),
        ),
      );
      when(() => _programme.loadChapitre(value.$1)).thenAnswer(
        (_) async =>
            Right(ChapitreDetail(chapitre: chapitre, numero: value.$3)),
      );
    }
    write(k7A, DateTime(2026, 10, 12), slot(1), written);
    write(k7A, DateTime(2026, 10, 13), slot(1), written);
    write(k7A, wednesday, slot(3), written);
  }

  static String id(String cours, DateTime date, String slot) =>
      JournalIds.entryId(
        JournalSeanceKey(coursId: cours, date: date, timeSlotId: slot),
      );

  void write(
    String cours,
    DateTime date,
    String slot,
    JournalFields fields, {
    DateTime? at,
  }) {
    final key = JournalSeanceKey(coursId: cours, date: date, timeSlotId: slot);
    journal.entries[JournalIds.entryId(key)] = entryOf(
      id: JournalIds.entryId(key),
      coursId: cours,
      date: date,
      slot: slot,
      chapitreId: chapters[cours]!.$1,
      fields: fields,
      clientUpdatedAt: at,
    );
  }

  /// Une séance de mercredi déjà écrite, avec sa leçon ; rend son identifiant.
  String entryOn(String cours, String slot, {required JournalLesson lesson}) {
    write(cours, wednesday, slot, written);
    final key = id(cours, wednesday, slot);
    final e = journal.entries[key]!;
    journal.entries[key] = JournalEntry(
      id: e.id,
      coursId: e.coursId,
      date: e.date,
      timeSlotId: e.timeSlotId,
      chapitreId: e.chapitreId,
      lesson: lesson,
      fields: e.fields,
      syncState: e.syncState,
      clientUpdatedAt: e.clientUpdatedAt,
    );
    return key;
  }

  static const _rooms = {
    k7A: ('7e CTEB A', 'Salle 12'),
    k7B: ('7e CTEB B', 'Salle 14'),
    k8A: ('8e CTEB A', 'Salle 21'),
  };

  static final _sessions = {
    (Weekday.mon, slot(1)): k7A,
    (Weekday.tue, slot(1)): k7A,
    (Weekday.tue, slot(2)): k8A,
    (Weekday.wed, slot(3)): k7A,
    (Weekday.wed, slot(4)): k7B,
    (Weekday.thu, slot(1)): k8A,
    (Weekday.thu, slot(4)): k8A,
    (Weekday.fri, slot(2)): k7B,
  };

  WeeklyTimetable get _timetable => WeeklyTimetable(
    academicYearId: 'ay',
    teacherId: 't1',
    days: Weekday.values,
    rows: [
      for (final slot in _slots)
        TimetableRow(
          timeSlot: slot,
          cells: {
            for (final d in Weekday.values)
              d: switch (withCourses ? _sessions[(d, slot.id)] : null) {
                final cours? => TimetableCell(
                  sessionId: '$cours-$d',
                  coursId: cours,
                  classroomId: 'room-$cours',
                  classroomLabel: _rooms[cours]!.$1,
                  room: _rooms[cours]!.$2,
                  teacherId: 't1',
                  teacherLabel: 'Prof',
                  subjectLabel: 'Mathématiques',
                ),
                null => null,
              },
          },
        ),
    ],
  );

  Future<Either<Failure, JournalDaySources>> load(AcademicYear year) async {
    reads++;
    if (failure case final f?) return Left(f);
    return Right(
      JournalDaySources(
        timetable: _timetable,
        courses: const {},
        entries: withCourses ? [...journal.entries.values] : const [],
        chapters: {
          for (final MapEntry(:key, value: c) in chapters.entries)
            c.$1: JournalChapterRef(
              id: c.$1,
              number: c.$3,
              title: c.$2,
              lessons: lessons[key] ?? const [],
            ),
        },
        planned: {
          for (final MapEntry(:key, :value) in chapters.entries)
            key: JournalChapterRef(
              id: value.$1,
              number: value.$3,
              title: value.$2,
              lessons: lessons[key] ?? const [],
            ),
        },
        calendar: JournalCalendar(
          courseDays: withCourses
              ? Weekday.values.take(5).toSet()
              : const <Weekday>{},
          yearStart: year.startDate,
          yearEnd: year.endDate,
        ),
        classOrder: const ['room-$k7A', 'room-$k7B', 'room-$k8A'],
        rule: JournalFillRule(evaluationRequiredFrom: DateTime(2027, 2)),
      ),
    );
  }

  PrefillJournalUseCase get prefill => PrefillJournalUseCase(
    seed: LoadJournalFormSeedUseCase(programme: _programme, journal: journal),
    chapter: LoadJournalChapterUseCase(_programme),
  );

  JournalWeekCubit cubit({JournalChangeSource? source}) => JournalWeekCubit(
    source: source,
    load: load,
    prefill: prefill,
    save: SaveJournalEntryUseCase(journal),
    closedDayOf: (day) async => closedOn(day),
    clock: () => instant,
  );
}
