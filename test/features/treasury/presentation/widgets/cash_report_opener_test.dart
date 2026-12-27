import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_reports_repository.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/cash_report_opener.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../treasury_fixtures.dart';
import '../../xlsx_fixture.dart';

class _MockReports extends Mock implements TreasuryReportsRepository {}

void main() {
  late _MockReports reports;
  late int calls;

  setUpAll(() => registerFallbackValue(CashReportFormat.pdf));
  setUp(() {
    calls = 0;
    reports = _MockReports();
    GetIt.instance.registerSingleton<TreasuryReportsRepository>(reports);
  });
  tearDown(GetIt.instance.reset);

  /// Le serveur est occupé [busy] fois, puis rend la feuille.
  Future<void> open(
    WidgetTester tester, {
    required int busy,
    required bool patient,
    CashReportStatus status = CashReportStatus.finalReport,
  }) async {
    setTestWindow(tester, const Size(1280, 1000));
    when(() => reports.file(any(), any())).thenAnswer((_) async {
      if (calls++ < busy) return const Left(TooManyRequestsFailure());
      return Right(
        CashReportFile(
          bytes: cashReportXlsx(),
          fileName: 'RJ-20261022.xlsx',
          format: CashReportFormat.xlsx,
          status: status,
        ),
      );
    });
    await tester.pumpWidget(
      treasuryHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => openCashReport(
              context,
              id: 'RJ-20261022',
              title: 'Jeudi 22 octobre 2026',
              format: CashReportFormat.xlsx,
              patient: patient,
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(AppMotion.treasuryReportRetry);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('ouvert tout seul, il attend son tour', (tester) async {
    await open(tester, busy: 2, patient: true);
    expect(calls, 3);
    expect(find.text('Total encaissé'), findsOneWidget);
  });

  testWidgets('ouvert à la main, un serveur occupé se dit aussitôt', (
    tester,
  ) async {
    await open(tester, busy: 1, patient: false);
    expect(calls, 1);
    expect(find.text('Total encaissé'), findsNothing);
  });

  testWidgets('la patience a une fin', (tester) async {
    await open(tester, busy: 99, patient: true);
    expect(calls, 5);
    expect(find.text('Total encaissé'), findsNothing);
  });

  testWidgets('dans le lecteur, un rapport provisoire le dit aussi', (
    tester,
  ) async {
    await open(
      tester,
      busy: 0,
      patient: false,
      status: CashReportStatus.provisional,
    );
    expect(find.textContaining('Rapport provisoire'), findsOneWidget);
    expect(find.text('Enregistrer la feuille'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Rapport provisoire'), findsNothing);
  });
}
