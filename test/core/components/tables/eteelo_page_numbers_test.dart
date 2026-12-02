import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  group('slotsFor', () {
    test('tout tient : toutes les pages', () {
      expect(EteeloPageNumbers.slotsFor(1, 3, 7), [1, 2, 3]);
    });

    test('près du début, de la fin, au milieu', () {
      expect(EteeloPageNumbers.slotsFor(2, 10, 7), [1, 2, 3, 4, 5, null, 10]);
      expect(EteeloPageNumbers.slotsFor(9, 10, 7), [1, null, 6, 7, 8, 9, 10]);
      expect(EteeloPageNumbers.slotsFor(5, 10, 7), [
        1,
        null,
        4,
        5,
        6,
        null,
        10,
      ]);
    });

    test('trop étroit pour « … » : des pages voisines de la courante', () {
      expect(EteeloPageNumbers.slotsFor(5, 9, 4), [4, 5, 6, 7]);
      expect(EteeloPageNumbers.slotsFor(1, 9, 3), [1, 2, 3]);
      expect(EteeloPageNumbers.slotsFor(9, 9, 3), [7, 8, 9]);
      expect(EteeloPageNumbers.slotsFor(5, 9, 1), [5]);
    });

    test('jamais plus de cases que de places', () {
      for (var slots = 1; slots <= 9; slots++) {
        for (var current = 1; current <= 20; current++) {
          final result = EteeloPageNumbers.slotsFor(current, 20, slots);
          expect(result.length, lessThanOrEqualTo(slots));
          expect(result, contains(current));
        }
      }
    });
  });

  Future<List<int>> pump(WidgetTester tester, double width) async {
    final asked = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: EteeloPageNumbers(
                currentPage: 1,
                totalPages: 3,
                onPageSelected: asked.add,
              ),
            ),
          ),
        ),
      ),
    );
    return asked;
  }

  testWidgets('un numéro mène à sa page, la flèche à la suivante', (
    tester,
  ) async {
    final asked = await pump(tester, 400);
    await tester.tap(find.text('3'));
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
    // Page courante et flèche « précédente » en page 1 : inertes.
    await tester.tap(find.text('1'));
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    expect(asked, [3, 2]);
  });

  testWidgets('cibles de 48 dp', (tester) async {
    await pump(tester, 400);
    expect(tester.getSize(find.byTooltip('Aller à la page 2')).height, 48);
  });

  testWidgets('à l\'étroit, seule la page courante reste entre les flèches', (
    tester,
  ) async {
    await pump(tester, 160);
    expect(tester.takeException(), isNull);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsNothing);
  });
}
