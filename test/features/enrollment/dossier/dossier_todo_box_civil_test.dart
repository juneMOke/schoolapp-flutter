import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/todo/dossier_todo_box.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// v2.2 (dossier R16) : date, lieu de naissance et nationalité manquants
/// tiennent en une seule carte « Compléter : état civil ».
void main() {
  Future<void> pump(WidgetTester tester, List<DossierGap> gaps) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DossierTodoBox(gaps: gaps, onGap: (_) {}),
            ),
          ),
        ),
      );

  testWidgets('trois manques d état civil, une seule carte', (tester) async {
    await pump(tester, const [
      DossierGap.firstName,
      DossierGap.birthDate,
      DossierGap.birthPlace,
      DossierGap.nationality,
      DossierGap.address,
    ]);
    expect(find.text('Compléter : état civil'), findsOneWidget);
    expect(find.text('Compléter : prénom'), findsOneWidget);
    expect(find.text('Compléter : lieu de naissance'), findsNothing);
    expect(find.text('Compléter : nationalité'), findsNothing);
  });

  testWidgets('la nationalité seule suffit à montrer la carte', (tester) async {
    await pump(tester, const [DossierGap.nationality]);
    expect(find.text('Compléter : état civil'), findsOneWidget);
  });
}
