import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/student_finder_entry.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/student_finder_repository.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/student_finder_cubit.dart';

import '../fixtures/class_results_rich.dart';

class _Repo extends Mock implements ClassResultsRepository {}

class _Roster implements StudentFinderRepository {
  final List<StudentFinderEntry> entries;
  _Roster(this.entries);

  @override
  Future<List<StudentFinderEntry>> activeMembers(String academicYearId) async =>
      entries;
}

void main() {
  group('ClassResultsCubit', () {
    late _Repo repo;
    setUp(() => repo = _Repo());

    blocTest<ClassResultsCubit, ClassResultsState>(
      'CIBLE_NOT_OFFERED : repart une fois sur le défaut nommé',
      build: () {
        when(
          () => repo.classResults(
            academicYearId: 'y',
            classroomId: classroomId,
            cibleKey: 'X',
          ),
        ).thenAnswer(
          (_) async => const Left(
            ApiValidationFailure(
              code: ApiErrorCode.businessRule,
              detailCode: 'CIBLE_NOT_OFFERED',
              details: {'defaultCibleKey': t2},
            ),
          ),
        );
        when(
          () => repo.classResults(
            academicYearId: 'y',
            classroomId: classroomId,
            cibleKey: t2,
          ),
        ).thenAnswer((_) async => Right(richClassResults()));
        return ClassResultsCubit(repo);
      },
      act: (c) => c.load('y', classroomId, 'X'),
      verify: (c) {
        expect(c.state.status, ClassResultsStatus.success);
        expect(c.state.cibleKey, t2);
        expect(c.state.corrected, isTrue);
      },
    );

    blocTest<ClassResultsCubit, ClassResultsState>(
      'une réponse arrivée après un changement de classe est jetée',
      build: () {
        when(
          () => repo.classResults(
            academicYearId: any(named: 'academicYearId'),
            classroomId: classroomId,
            cibleKey: any(named: 'cibleKey'),
          ),
        ).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return Right(richClassResults());
        });
        when(
          () => repo.classResults(
            academicYearId: any(named: 'academicYearId'),
            classroomId: otherClassroomId,
            cibleKey: any(named: 'cibleKey'),
          ),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        return ClassResultsCubit(repo);
      },
      act: (c) async {
        final first = c.load('y', classroomId, null);
        await c.load('y', otherClassroomId, null);
        await first;
      },
      verify: (c) {
        expect(c.state.classroomId, otherClassroomId);
        expect(c.state.status, ClassResultsStatus.failure);
      },
    );
  });

  group('StudentFinderCubit', () {
    StudentFinderEntry entry(
      int i,
      String nom,
      String? postnom,
      String prenom,
    ) => StudentFinderEntry(
      studentId: 's$i',
      classroomId: 'c',
      nom: nom,
      postnom: postnom,
      prenom: prenom,
    );

    test('moins de 2 lettres : rien ne part', () async {
      final cubit = StudentFinderCubit(
        _Roster([entry(1, 'KABAMBA', null, 'Élodie')]),
      );
      await cubit.search('y', 'k');
      expect(cubit.state.searched, isFalse);
      await cubit.close();
    });

    test('sans accents, sur chaque partie du nom, jamais à cheval', () async {
      final cubit = StudentFinderCubit(
        _Roster([
          entry(1, 'KABAMBA', null, 'Élodie'),
          entry(2, 'MBAYA', 'NUMBI', 'Emmanuel'),
          // « ab » à cheval sur « KAB » + « A » ne doit pas trouver ceci.
          entry(3, 'KA', 'BIBI', 'Zoé'),
        ]),
      );
      await cubit.search('y', 'elod');
      expect(cubit.state.matches.single.studentId, 's1');
      await cubit.search('y', 'kab');
      expect(cubit.state.matches.map((e) => e.studentId), ['s1']);
      await cubit.close();
    });

    test('au plus 8, le début du nom d’abord', () async {
      final cubit = StudentFinderCubit(
        _Roster([
          for (var i = 0; i < 12; i++) entry(i, 'ZAKA$i', null, 'Paul'),
          entry(99, 'KAPEND', null, 'Anne'),
        ]),
      );
      await cubit.search('y', 'ka');
      expect(cubit.state.matches, hasLength(8));
      expect(cubit.state.matches.first.studentId, 's99');
      await cubit.close();
    });
  });
}
