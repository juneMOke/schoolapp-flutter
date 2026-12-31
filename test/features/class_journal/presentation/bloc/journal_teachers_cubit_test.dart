import 'package:school_app_flutter/features/schedule/data/teacher/teacher_view_memory.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_teacher.dart';
import 'package:school_app_flutter/features/class_journal/domain/repositories/journal_direction_repository.dart';
import 'package:school_app_flutter/features/class_journal/presentation/bloc/journal_teachers_cubit.dart';

class _MockDirection extends Mock implements JournalDirectionRepository {}

class _Memory extends Mock implements TeacherViewMemory {}

void main() {
  late _MockDirection direction;

  setUp(() => direction = _MockDirection());

  test('charge les enseignants ; le choix survit à un rechargement', () async {
    when(() => direction.teachers()).thenAnswer(
      (_) async =>
          const Right([JournalTeacher(id: 't', displayName: 'Mokili')]),
    );
    final cubit = JournalTeachersCubit(direction);

    await cubit.load();
    cubit.select('t');
    await cubit.load();

    expect(cubit.state.loading, isFalse);
    expect(cubit.state.teachers.single.id, 't');
    expect(cubit.state.selectedId, 't');
    await cubit.close();
  });

  test('un échec de lecture se garde pour l\'afficher', () async {
    when(
      () => direction.teachers(),
    ).thenAnswer((_) async => const Left(NetworkFailure('hors ligne')));
    final cubit = JournalTeachersCubit(direction);

    await cubit.load();

    expect(cubit.state.failure, isA<NetworkFailure>());
    await cubit.close();
  });

  test(
    'rouvre le professeur consulté en dernier, s\'il existe encore',
    () async {
      final memory = _Memory();
      when(() => memory.write(any())).thenAnswer((_) async {});
      when(() => direction.teachers()).thenAnswer(
        (_) async =>
            const Right([JournalTeacher(id: 't', displayName: 'Mokili')]),
      );
      for (final (remembered, selected) in [('t', 't'), ('parti', null)]) {
        when(() => memory.read()).thenAnswer((_) async => remembered);
        final cubit = JournalTeachersCubit(direction, memory: memory);
        await cubit.load();
        expect(cubit.state.selectedId, selected);
        cubit.select('t');
        await cubit.close();
      }
      verify(() => memory.write('t')).called(2);
    },
  );
}
