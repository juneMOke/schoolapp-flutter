import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/widgets/eteelo_phone_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sélecteur de pays de [EteeloPhoneInput] (R12, spec Inscriptions v1).
void main() {
  late TextEditingController controller;

  setUp(() => controller = TextEditingController());
  tearDown(() => controller.dispose());

  String shown(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> pump(
    WidgetTester tester, {
    List<PhoneCountry>? selectable = PhoneCountry.selectable,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: EteeloPhoneInput(
              controller: controller,
              label: 'Téléphone',
              selectableCountries: selectable,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('sans liste, la case reste figée (défaut du socle inchangé)', (
    tester,
  ) async {
    await pump(tester, selectable: null);
    expect(find.byType(PopupMenuButton<Object>), findsNothing);
    expect(find.byIcon(Icons.expand_more_rounded), findsNothing);
  });

  testWidgets('la case lit le pays dans la valeur', (tester) async {
    controller.text = '+242061234567';
    await pump(tester);
    expect(find.text('+242'), findsOneWidget);
    // Le 0 fait partie d'un numéro de Brazzaville : il reste affiché.
    expect(shown(tester), '061234567');
  });

  testWidgets('choisir un pays garde la partie nationale et recompose', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), '470123456');
    expect(controller.text, '+243470123456');

    await tester.tap(find.byIcon(Icons.expand_more_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belgique'));
    await tester.pumpAndSettle();

    expect(controller.text, '+32470123456');
    expect(find.text('+32'), findsOneWidget);
  });

  testWidgets('« Autre pays » ouvre la saisie libre, indicatif compris', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byIcon(Icons.expand_more_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Autre pays'));
    await tester.pumpAndSettle();

    expect(shown(tester), '+');
    await tester.enterText(find.byType(TextField), '+15551234567');
    expect(controller.text, '+15551234567');
    expect(find.byIcon(Icons.public), findsOneWidget);
  });

  testWidgets('au Congo-Brazzaville, le 0 de tête n\'est pas retiré', (
    tester,
  ) async {
    controller.text = '+242';
    await pump(tester);
    await tester.enterText(find.byType(TextField), '061234567');
    expect(controller.text, '+242061234567');
  });
}
