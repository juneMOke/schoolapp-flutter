import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_actions.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/enrollment_finalize_confirm_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../../../test_helpers/reference_formats.dart';

/// Ce que la modale a rendu en se refermant.
class _Result {
  bool? validated;
}

/// La confirmation de validation finale d'une inscription : une modale carte
/// (en-tête, corps, pied), comme la popin de sortie du parcours.
void main() {
  Future<_Result> open(WidgetTester tester) async {
    final result = _Result();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result.validated =
                  await EnrollmentFinalizeConfirmDialog.show(context),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('titre en en-tête sombre, message au corps, actions au pied', (
    tester,
  ) async {
    await open(tester);

    final header = find.byType(EteeloDialogDarkHeader);
    expect(header, findsOneWidget);
    expect(
      find.descendant(of: header, matching: find.text('DERNIÈRE ÉTAPE')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: header,
        matching: find.text("Valider l'inscription ?"),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('file de synchronisation'), findsOneWidget);

    final footer = find.byType(EteeloDialogActions);
    expect(
      find.descendant(of: footer, matching: find.text('Annuler')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: footer, matching: find.text("Valider l'inscription")),
      findsOneWidget,
    );
  });

  testWidgets('« Valider l\'inscription » rend vrai', (tester) async {
    final result = await open(tester);
    await tester.tap(find.text("Valider l'inscription"));
    await tester.pumpAndSettle();
    expect(result.validated, isTrue);
  });

  testWidgets('« Annuler » et la croix rendent faux', (tester) async {
    var result = await open(tester);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(result.validated, isFalse);

    result = await open(tester);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(result.validated, isFalse);
  });

  for (final format in kReferenceFormats) {
    testWidgets('tient en $format', (tester) async {
      applyReferenceFormat(tester, format);
      await open(tester);
      expect(tester.takeException(), isNull);
      expect(find.text("Valider l'inscription"), findsOneWidget);
    });
  }
}
