import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/banners/dossier_banners.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('fr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('tuteur en double : la raison et « Corriger les tuteurs »', (
    tester,
  ) async {
    var fixed = 0;
    await tester.pumpWidget(
      _app(
        DossierSyncBanner(
          pending: false,
          error: DossierRefusal.duplicateGuardian,
          onFixGuardians: () => fixed++,
        ),
      ),
    );
    expect(find.textContaining('exactement le même nom'), findsOneWidget);
    await tester.tap(find.text('Corriger les tuteurs'));
    expect(fixed, 1);
  });

  testWidgets('numéro partagé : la raison, l’action', (tester) async {
    await tester.pumpWidget(
      _app(
        DossierSyncBanner(
          pending: false,
          error: DossierRefusal.sharedPhone,
          onFixGuardians: () {},
        ),
      ),
    );
    expect(find.textContaining('même numéro figure'), findsOneWidget);
    expect(find.text('Corriger les tuteurs'), findsOneWidget);
  });

  testWidgets('sans droit de modifier : la raison, sans action', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const DossierSyncBanner(
          pending: false,
          error: DossierRefusal.duplicateGuardian,
        ),
      ),
    );
    expect(find.textContaining('exactement le même nom'), findsOneWidget);
    expect(find.text('Corriger les tuteurs'), findsNothing);
  });

  testWidgets('refus inconnu : le texte générique, sans action', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        DossierSyncBanner(
          pending: false,
          error: 'SOMETHING_ELSE',
          onFixGuardians: () {},
        ),
      ),
    );
    expect(find.text('Refusé par le serveur — à corriger'), findsOneWidget);
    expect(find.text('Corriger les tuteurs'), findsNothing);
  });
}
