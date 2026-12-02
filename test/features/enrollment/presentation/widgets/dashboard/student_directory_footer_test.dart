import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/directory/student_directory_footer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, double width, {int pages = 3}) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              width: width,
              child: StudentDirectoryFooter(
                range: '1–8 sur 17 élèves',
                currentPage: 1,
                totalPages: pages,
                onPageSelected: (_) {},
                exportNote: 'Note export',
              ),
            ),
          ),
        ),
      );

  testWidgets('plage, pages numérotées, puis la note d\'export', (
    tester,
  ) async {
    await pump(tester, 700);
    expect(find.text('1–8 sur 17 élèves'), findsOneWidget);
    expect(find.byType(EteeloPageNumbers), findsOneWidget);
    expect(find.text('Note export'), findsOneWidget);
    // Côte à côte quand la place le permet.
    expect(
      tester.getCenter(find.text('1–8 sur 17 élèves')).dy,
      closeTo(tester.getCenter(find.text('2')).dy, 12),
    );
  });

  testWidgets('à l\'étroit, la plage passe au-dessus des pages', (
    tester,
  ) async {
    await pump(tester, 320);
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.text('1–8 sur 17 élèves')).dy,
      lessThan(tester.getTopLeft(find.text('1')).dy),
    );
  });

  testWidgets('une seule page : pas de numéros', (tester) async {
    await pump(tester, 700, pages: 1);
    expect(find.byType(EteeloPageNumbers), findsNothing);
  });
}
