import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/directory/student_directory_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  Future<List<StudentDirectoryRow>> pump(
    WidgetTester tester,
    List<StudentDirectoryRow> rows,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <StudentDirectoryRow>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: StudentDirectoryTable(rows: rows, onOpen: opened.add),
          ),
        ),
      ),
    );
    return opened;
  }

  testWidgets('une ligne ouvre la vue dossier de l\'élève (Q3)', (
    tester,
  ) async {
    const row = StudentDirectoryRow(
      studentId: 's1',
      enrollmentId: 'e1',
      lastName: 'ILUNGA',
    );
    final opened = await pump(tester, const [row]);

    await tester.tap(find.text('ILUNGA'));

    expect(opened, [row]);
  });

  testWidgets('sans inscription connue, la ligne ne s\'ouvre pas', (
    tester,
  ) async {
    final opened = await pump(tester, const [
      StudentDirectoryRow(studentId: 's2', lastName: 'BANZA'),
    ]);

    await tester.tap(find.text('BANZA'), warnIfMissed: false);

    expect(opened, isEmpty);
  });
}
