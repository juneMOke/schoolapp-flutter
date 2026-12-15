import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/enrollment/data/datasources/enrollment_directory_api.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

class _Repo implements EnrollmentDirectoryRepository {
  final Map<int, Completer<Either<Failure, StudentDirectoryPage>>> pending = {};

  @override
  Future<Either<Failure, StudentDirectoryPage>> students(
    StudentDirectoryQuery query,
  ) => (pending[query.page] = Completer()).future;

  @override
  Future<Either<Failure, CashReportFile>> export(
    StudentDirectoryQuery query,
    CashReportFormat format,
  ) => throw UnimplementedError();

  @override
  Future<Either<Failure, CashReportFile>> pendingReenrollmentXlsx([
    PendingReenrollmentQuery? query,
  ]) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> setReenrollmentDeadline(
    String academicYearId,
    String? deadline,
  ) => throw UnimplementedError();
}

StudentDirectoryPage _page(int n) => StudentDirectoryPage(
  rows: const [],
  counts: const StudentDirectoryCounts(),
  page: n,
  totalPages: 3,
  totalElements: 20,
  arrearsServed: false,
);

void main() {
  group('liste nominative', () {
    test('paramètres : filtres, fenêtre, sans page pour un export', () {
      const q = StudentDirectoryQuery(
        window: {'period': 'year'},
        q: ' kab ',
        type: DirectoryType.formerStudent,
        dossier: DirectoryDossier.incomplete,
        arrears: DirectoryArrears.withArrears,
        page: 2,
      );
      expect(q.toQuery(), {
        'period': 'year',
        'q': 'kab',
        'type': 'FORMER',
        // Avenant U8 : l'état exclusif de Première inscription.
        'list': 'INCOMPLETE',
        'arrears': 'WITH',
        'page': 2,
        'size': 8,
      });
      expect(q.toQuery(paged: false).containsKey('page'), isFalse);
    });

    test('une ligne : nom brut, manques, arriérés ; colonne ARREARS', () {
      final page = EnrollmentDirectoryApi.pageFromJson({
        'academicYearName': '2026-2027',
        'counts': {'total': 478, 'incomplete': 4, 'withArrears': null},
        'columns': ['IDENTITY', 'DOSSIER'],
        'content': [
          {
            'studentId': 's1',
            'lastName': 'KABONGO',
            'surname': 'MWAMBA',
            'firstName': null,
            'type': 'FORMER',
            'guardian': null,
            'dossier': {
              'missing': ['FIRST_NAME', 'GUARDIAN', 'UNKNOWN'],
              'deactivated': false,
            },
            'arrears': [
              {'amountInCents': 12000, 'currency': 'USD'},
            ],
          },
        ],
        'page': 0,
        'totalPages': 60,
        'totalElements': 478,
      });
      expect(page.arrearsServed, isFalse);
      final row = page.rows.single;
      expect(row.missing, [DossierGap.firstName, DossierGap.guardian]);
      expect(row.guardianName, isNull);
      expect(row.arrears!.entries.single, Money.parse(12000, 'USD'));
    });

    test(
      'une réponse lente d\'une page abandonnée n\'écrase pas la suivante',
      () async {
        final repo = _Repo();
        final cubit = StudentDirectoryCubit(repo);
        unawaited(cubit.goToPage(1));
        unawaited(cubit.goToPage(2));
        repo.pending[2]!.complete(Right(_page(2)));
        await Future<void>.delayed(Duration.zero);
        repo.pending[1]!.complete(Right(_page(1)));
        await Future<void>.delayed(Duration.zero);
        expect(cubit.state.page!.page, 2);
        await cubit.close();
      },
    );
  });
}
