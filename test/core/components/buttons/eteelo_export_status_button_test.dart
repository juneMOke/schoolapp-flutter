import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_status_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  Future<void> press(WidgetTester t, Future<bool> Function() action) async {
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: EteeloExportStatusButton.pdf(
            onPressed: action,
            label: 'PDF',
            busyLabel: 'PDF…',
            doneLabel: 'PDF prêt',
          ),
        ),
      ),
    );
    await t.tap(find.text('PDF'));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(milliseconds: 400));
  }

  testWidgets('un fichier arrivé : « prêt »', (t) async {
    await press(t, () async => true);
    expect(find.text('PDF prêt'), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('PDF'), findsOneWidget);
  });

  testWidgets('sans fichier : retour au repos, jamais « prêt »', (t) async {
    await press(t, () async => false);
    expect(find.text('PDF prêt'), findsNothing);
    expect(find.text('PDF'), findsOneWidget);
  });
}
