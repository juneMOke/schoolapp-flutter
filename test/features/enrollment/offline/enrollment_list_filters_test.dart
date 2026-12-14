import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/reenrollment_info.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/gender.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_list_filters.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_summary.dart';

EnrollmentSummary _row(
  String id, {
  List<DossierGap> gaps = const [],
  bool suspended = false,
  String? classroomId,
  String? classroomName,
  SyncState? sync = SyncState.synced,
}) => EnrollmentSummary(
  enrollmentId: id,
  enrollmentCode: '',
  status: 'COMPLETED',
  syncState: sync,
  academicYearId: 'y',
  suspendedAt: suspended ? DateTime(2026, 10) : null,
  dossierGaps: gaps,
  classroomId: classroomId,
  classroomName: classroomName,
  student: StudentSummary(
    id: 's$id',
    firstName: 'P',
    lastName: 'N$id',
    surname: '',
    dateOfBirth: '2013-09-10',
    gender: Gender.male,
  ),
);

void main() {
  final rows = [
    _row('1'),
    _row(
      '2',
      gaps: [DossierGap.guardian],
      classroomId: 'c4',
      classroomName: '4e C',
    ),
    _row(
      '3',
      gaps: [DossierGap.address],
      classroomId: 'c4',
      classroomName: '4e C',
    ),
    _row(
      '4',
      gaps: [DossierGap.firstName],
      classroomId: 'c5',
      classroomName: '5e B',
    ),
    _row('5', gaps: [DossierGap.address]),
    _row(
      '6',
      gaps: [DossierGap.address],
      suspended: true,
      classroomId: 'c4',
      classroomName: '4e C',
    ),
    _row('7', gaps: [DossierGap.address], sync: SyncState.draft),
  ];

  List<String> ids(List<EnrollmentSummary> list) =>
      list.map((s) => s.enrollmentId).toList();

  test('un brouillon n\'est jamais « à compléter »', () {
    expect(rows.last.isIncomplete, isFalse);
  });

  test('Incomplets sans les désactivés tant que la bascule est éteinte', () {
    const filters = EnrollmentListFilters(
      showSuspended: false,
      dossier: DossierFilter.incomplete,
    );
    expect(ids(filters.apply(rows)), ['2', '3', '4', '5']);
    expect(filters.incompleteCount(rows), 4);
  });

  test('Incomplets avec les désactivés quand la bascule est mise', () {
    const filters = EnrollmentListFilters(dossier: DossierFilter.incomplete);
    expect(ids(filters.apply(rows)), ['2', '3', '4', '5', '6']);
  });

  test('Brouillons à terminer : les brouillons de l’appareil seuls', () {
    final withDraft = [
      ...rows,
      _row('d1', sync: SyncState.draft),
      _row('d2', sync: SyncState.draft, suspended: true),
    ];
    const filters = EnrollmentListFilters(
      showSuspended: false,
      dossier: DossierFilter.drafts,
    );
    final kept = filters.apply(withDraft);
    expect(ids(kept), containsAll(['d1', 'd2']));
    expect(kept.every((s) => s.isLocalDraft), isTrue);
    expect(
      EnrollmentListFilters.draftCount(withDraft),
      withDraft.where((s) => s.isLocalDraft).length,
    );
  });

  test('Désactivés seulement, bascule ignorée', () {
    const filters = EnrollmentListFilters(
      showSuspended: false,
      dossier: DossierFilter.deactivated,
    );
    expect(ids(filters.apply(rows)), ['6']);
  });

  test(
    'la barre « Par classe » compte, trie, et met les non affectés en dernier',
    () {
      const filters = EnrollmentListFilters(
        showSuspended: false,
        dossier: DossierFilter.incomplete,
      );
      expect(filters.classroomCounts(rows), const [
        ClassroomCount(classroomId: 'c4', name: '4e C', count: 2),
        ClassroomCount(classroomId: 'c5', name: '5e B', count: 1),
        ClassroomCount(classroomId: '', name: null, count: 1),
      ]);
    },
  );

  test('toucher une classe ne garde qu\'elle', () {
    const filters = EnrollmentListFilters(
      showSuspended: false,
      dossier: DossierFilter.incomplete,
      classroomId: 'c4',
    );
    expect(ids(filters.apply(rows)), ['2', '3']);
    expect(
      ids(
        filters
            .copyWith(classroomId: EnrollmentListFilters.unassigned)
            .apply(rows),
      ),
      ['5'],
    );
  });

  group('Arriérés (R22)', () {
    final owing = _row('a').withReenrollment(
      ReenrollmentInfo(
        previousBalances: MoneyBag.of([Money.parse(12000, 'USD')]),
      ),
    );
    final clean = _row('b').withReenrollment(const ReenrollmentInfo());
    final noCohort = _row('c');

    test('Avec arriérés / À jour', () {
      expect(
        ids(
          const EnrollmentListFilters(
            arrears: ArrearsFilter.withArrears,
          ).apply([owing, clean, noCohort]),
        ),
        ['a', 'c'],
      );
      expect(
        ids(
          const EnrollmentListFilters(
            arrears: ArrearsFilter.upToDate,
          ).apply([owing, clean, noCohort]),
        ),
        ['b', 'c'],
      );
    });
  });
}
