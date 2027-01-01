import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/success/assistant_done_action.dart';

import '../../assistant_harness.dart';

/// R16 (assistant v2.2) : trois actions en fenêtre sur une ligne, puis
/// « Et après ? » ; la classe dite dans « Voir sa classe » et « même classe ».
void main() {
  const kd = AssistantIdentity(
    lastName: 'KABONGO',
    surname: 'MWAMBA',
    firstName: 'DANIEL',
    gender: 'MALE',
  );
  const p6 = AssistantTarget(
    academicYearId: 'y26',
    levelGroupId: 'pri',
    levelId: 'p6',
    manual: true,
  );

  Future<AssistantHarness> confirmed(WidgetTester t, Size window) async {
    final h = AssistantHarness();
    await h.pump(t, window: window);
    when(
      () => h.repo.finalizeDraft(enrollmentId: 'e1'),
    ).thenAnswer((_) async => const Right(unit));
    h.cubit.updateIdentity(kd);
    h.cubit.updateTarget(p6);
    // La confirmation n'existe qu'au dernier écran (pied « Confirmer »).
    for (var i = 1; i < AssistantScreen.values.length; i++) {
      h.cubit.next();
      await t.pump();
    }
    expect(h.cubit.state.current, AssistantScreen.review);
    await h.cubit.confirm();
    await t.pumpAndSettle();
    return h;
  }

  double top(WidgetTester t, String title) => t
      .getTopLeft(
        find.ancestor(
          of: find.text(title),
          matching: find.byType(AssistantDoneAction),
        ),
      )
      .dy;

  testWidgets('1280 : les trois actions sur une même ligne', (t) async {
    final h = await confirmed(t, const Size(1280, 900));
    expect(find.byType(AssistantDoneAction), findsNWidgets(5));
    final row = top(t, 'Ouvrir le dossier de l’élève');
    expect(top(t, 'Imprimer la fiche d’inscription'), row);
    expect(top(t, 'Voir sa classe'), row);
    expect(find.text('6ème primaire déjà choisie'), findsOneWidget);
    expect(find.textContaining('6ème primaire ·'), findsWidgets);
    await h.cubit.close();
  });

  // Parcours à 1280, puis fenêtre ramenée à 360 sur l'écran de fin : la
  // police de test, bien plus large que la vraie, ferait déborder le pied
  // des écrans de saisie à 360 (le banc aux vraies polices, lui, tient).
  testWidgets('360 : une action par ligne', (t) async {
    final h = await confirmed(t, const Size(1280, 900));
    t.view.physicalSize = const Size(360, 1600) * t.view.devicePixelRatio;
    await t.pumpAndSettle();
    expect(
      top(t, 'Voir sa classe'),
      greaterThan(top(t, 'Imprimer la fiche d’inscription')),
    );
    await h.cubit.close();
  });
}
