import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_student_cubit.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_list_item.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/search_local_enrollments_use_case.dart';

class _MockSearch extends Mock implements SearchLocalEnrollmentsUseCase {}

LocalEnrollmentListItem _item(
  String lastName, {
  String? classroom = '6e A',
  String? levelId = 'lvl-6',
  SyncState syncState = SyncState.synced,
}) => LocalEnrollmentListItem(
  enrollmentId: 'enr-$lastName',
  studentId: 'elv-$lastName',
  firstName: 'Daniel',
  lastName: lastName,
  dateOfBirth: '2015-01-01',
  gender: OfflineGender.male,
  enrollmentType: EnrollmentType.newEnrollment,
  status: OfflineEnrollmentStatus.completed,
  enrollmentDate: '2026-09-01',
  syncState: syncState,
  schoolLevelId: levelId,
  schoolLevelName: '6e année',
  classroomName: classroom,
);

void main() {
  late _MockSearch search;

  PosStudentCubit build() =>
      PosStudentCubit(search: search, academicYearId: 'ay-1');

  void answer(Either<Failure, List<LocalEnrollmentListItem>> value) => when(
    () => search.currentYearEnrolled(academicYearId: 'ay-1'),
  ).thenAnswer((_) async => value);

  setUp(() => search = _MockSearch());

  test('rien avant deux lettres ni sans classe', () async {
    answer(Right([_item('Kabongo')]));
    final cubit = build();
    await cubit.load();
    cubit.search('k');

    expect(cubit.state.waitsForInput, isTrue);
    expect(cubit.state.matches, isEmpty);
  });

  test('par nom, accents repliés, ou par classe', () async {
    answer(Right([_item('Mwépu', classroom: '5e B'), _item('Kabongo')]));
    final cubit = build();
    await cubit.load();

    cubit.search('mwepu');
    expect(cubit.state.matches.single.beneficiary.studentId, 'elv-Mwépu');

    cubit.search('6e a');
    expect(cubit.state.matches.single.beneficiary.studentId, 'elv-Kabongo');

    cubit.search('');
    cubit.pick('5e B');
    expect(cubit.state.matches.single.beneficiary.studentId, 'elv-Mwépu');
    cubit.pick('5e B');
    expect(cubit.state.group, isNull);
  });

  test('ni inscription non synchronisée, ni élève sans niveau', () async {
    answer(
      Right([
        _item('Attente', syncState: SyncState.pendingSync),
        _item('Sansniveau', levelId: null),
      ]),
    );
    final cubit = build();
    await cubit.load();
    cubit.pick('6e A');

    expect(cubit.state.matches, hasLength(2));
    expect(cubit.state.matches.any((s) => s.isSelectable), isFalse);
  });

  test('une lecture ratée se dit et se rejoue', () async {
    answer(const Left(StorageFailure('x')));
    final cubit = build();
    await cubit.load();
    expect(cubit.state.status, PosStudentStatus.failure);

    answer(Right([_item('Kabongo')]));
    await cubit.load();
    expect(cubit.state.status, PosStudentStatus.ready);
  });
}
