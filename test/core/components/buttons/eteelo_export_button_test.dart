import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget button) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: button)),
    ),
  );

  Color ink(WidgetTester tester) => tester
      .widget<OutlinedButton>(find.byType(OutlinedButton))
      .style!
      .foregroundColor!
      .resolve({})!;

  testWidgets('PDF rouge, Excel vert, libellés et cible de 48 dp', (
    tester,
  ) async {
    await pump(tester, EteeloExportButton.pdf(onPressed: () {}));
    expect(find.text('PDF'), findsOneWidget);
    expect(ink(tester), AppColors.exportPdfInk);
    expect(tester.getSize(find.byType(OutlinedButton)).height, 48);

    await pump(tester, EteeloExportButton.excel(onPressed: () {}));
    expect(find.text('Excel'), findsOneWidget);
    expect(ink(tester), AppColors.exportExcelInk);
  });

  testWidgets('en cours de rendu : indicateur, et désarmé', (tester) async {
    var taps = 0;
    await pump(
      tester,
      EteeloExportButton.pdf(
        onPressed: () => taps++,
        busy: true,
        label: 'Préparation…',
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Préparation…'));
    expect(taps, 0);
  });
}
