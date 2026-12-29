import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_class_memory.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';

import 'timetable_samples.dart';

class MockReader extends Mock implements ClassTimetableReader {}

class MockEditor extends Mock implements TimetableEditor {}

class MockMemory extends Mock implements TimetableClassMemory {}

class MockEngine extends Mock implements SyncEngine {}

class MockCoordinator extends Mock implements PullCoordinator {}

/// [view] avec un autre brouillon ; les cases le suivent.
ClassTimetableView redraft(
  ClassTimetableView view, {
  required String? draftId,
  String? pendingGesture,
  List<ClassTimetableCell>? draft,
  List<ClassTimetableCell>? ended,
  bool hasPending = false,
  int? publishedVersion,
}) => ClassTimetableView(
  classroom: view.classroom,
  grid: view.grid,
  slots: view.slots,
  header: ClassTimetableHeader(
    id: 'h',
    classroomId: view.classroom.classroomId,
    academicYearId: 'y',
    revision: 1,
    draftId: draftId,
    pendingGesture: pendingGesture,
    publishedVersion: publishedVersion ?? view.header?.publishedVersion,
  ),
  published: view.published,
  draft: draft ?? view.draft,
  programme: view.programme,
  othersKnown: view.othersKnown,
  bookings: view.bookings,
  hasPending: hasPending,
  ended: ended ?? view.ended,
);

/// Une base d'emplois du temps en mémoire : les gestes changent vraiment ce que
/// le lecteur rend.
class LiveTimetable {
  final views = <String, ClassTimetableView>{
    '7a': published7a(),
    '8b': draft8b(),
  };
  final reader = MockReader();
  final editor = MockEditor();
  final memory = MockMemory();
  final engine = MockEngine();
  final coordinator = MockCoordinator();

  /// Les lots de cases enregistrés, avec leur classe.
  final saved = <(String, List<CellChange>)>[];
  void Function()? flushed;

  /// Une fois : tient le prochain geste ouvert.
  Completer<void>? hold;
  DateTime today = DateTime.utc(2026, 12, 27);

  LiveTimetable() {
    registerFallbackValue(<CellChange>[]);
    registerFallbackValue(<ClassTimetableCell>[]);
    registerFallbackValue(<String>{});
    registerFallbackValue(sampleClasses.first);
    registerFallbackValue(views['7a']!);
    registerFallbackValue(() {});
    when(() => reader.classOptions()).thenAnswer((_) async => options);
    when(() => reader.cycles()).thenAnswer((_) async => sampleCycles);
    when(() => reader.everPulled()).thenAnswer((_) async => true);
    when(() => reader.load(any())).thenAnswer((i) async {
      final option = i.positionalArguments.single as TimetableClassOption;
      return views[option.classroomId]!;
    });
    when(() => reader.discard(any())).thenAnswer((i) async {
      for (final id in views.keys.toList()) {
        views[id] = redraft(
          views[id]!,
          draftId: views[id]!.header?.draftId,
          ended: const [],
        );
      }
    });
    when(() => memory.read()).thenAnswer((_) async => null);
    when(() => memory.write(any())).thenAnswer((_) async {});
    when(() => editor.start(any())).thenAnswer((i) async {
      final view = i.positionalArguments.single as ClassTimetableView;
      final id = view.classroom.classroomId;
      await _held();
      views[id] = redraft(
        views[id]!,
        draftId: 'neuf-$id',
        pendingGesture: 'START',
        draft: view.published,
      );
      return const Right<Failure, Unit>(unit);
    });
    when(() => editor.setCells(any(), any())).thenAnswer((i) async {
      final view = i.positionalArguments.first as ClassTimetableView;
      final changes = i.positionalArguments.last as List<CellChange>;
      await _held();
      saved.add((view.classroom.classroomId, changes));
      _place(view.classroom.classroomId, changes);
      return const Right<Failure, Unit>(unit);
    });
    when(() => editor.publish(any())).thenAnswer((i) async {
      final view = i.positionalArguments.single as ClassTimetableView;
      final id = view.classroom.classroomId;
      // La base n'apprend la publication qu'au tirage.
      _onPull = () => views[id] = redraft(
        views[id]!,
        draftId: null,
        draft: const [],
        publishedVersion: 1,
      );
      return const Right<Failure, Unit>(unit);
    });
    when(() => coordinator.pullSubset(any())).thenAnswer((_) async {
      _onPull?.call();
      return const PullRunReport();
    });
    when(() => engine.addFlushCompleteListener(any())).thenAnswer((i) {
      flushed = i.positionalArguments.single as void Function();
      return () => flushed = null;
    });
  }

  void Function()? _onPull;

  List<TimetableClassOption> get options => [
    for (final o in sampleClasses)
      TimetableClassOption(
        classroomId: o.classroomId,
        name: o.name,
        cycleCode: o.cycleCode,
        cycleName: o.cycleName,
        levelCode: o.levelCode,
        levelName: o.levelName,
        room: o.room,
        isPublished: views[o.classroomId]?.header?.isPublished ?? o.isPublished,
        hasDraft: views[o.classroomId]?.hasDraft ?? false,
      ),
  ];

  Future<void> _held() async {
    final gate = hold;
    hold = null;
    await gate?.future;
  }

  void _place(String id, List<CellChange> changes) {
    final view = views[id]!;
    final cells = {for (final c in view.draft) (c.day, c.slotId): c};
    for (final change in changes) {
      final key = (change.day, change.slot.id);
      cells.remove(key);
      final course = change.course;
      if (course == null) continue;
      cells[key] = ClassTimetableCell(
        id: '$id-${change.day.wire}-${change.slot.id}',
        classroomId: id,
        classroomLabel: view.classroom.name,
        status: TimetableCellStatus.draft,
        draftId: view.header?.draftId,
        day: change.day,
        slotId: change.slot.id,
        range: MinuteRange.fromClocks(
          change.slot.startTime,
          change.slot.endTime,
        )!,
        coursId: course.coursId,
        teacherId: course.teacherId,
        subjectLabel: course.branchLabel,
        teacherLabel: course.teacherLabel,
      );
    }
    views[id] = redraft(
      view,
      draftId: view.header?.draftId,
      pendingGesture: view.header?.pendingGesture,
      draft: cells.values.toList(),
    );
  }

  /// Le contenu du brouillon : jour, créneau, cours.
  Set<String> placed(String id) => {
    for (final c in views[id]!.draft)
      if (!c.isEmpty) '${c.day.wire} ${c.slotId} ${c.coursId}',
  };

  ClassTimetableCubit cubit() => ClassTimetableCubit(
    reader,
    memory: memory,
    editor: editor,
    coordinator: coordinator,
    engine: engine,
    schoolToday: () => today,
  );

  Future<ClassTimetableCubit> opened(String classroomId) async {
    final cubit = this.cubit();
    await cubit.load();
    await cubit.selectClass(classroomId);
    return cubit;
  }
}
