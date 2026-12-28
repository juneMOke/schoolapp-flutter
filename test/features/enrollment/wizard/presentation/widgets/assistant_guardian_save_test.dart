import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_draft_event.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_draft_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';

import '../../assistant_harness.dart';

/// Le tuteur enregistré se dit « Brouillon enregistré à … » : un bandeau en
/// bas de l'écran couvrait « Continuer » pendant quatre secondes.
void main() {
  setUpAll(() {
    registerFallbackValue(
      const SaveDraftGuardiansRequested(studentId: 'x', parents: []),
    );
  });

  testWidgets('le tuteur enregistré ne couvre pas « Continuer »', (
    tester,
  ) async {
    final h = AssistantHarness();
    addTearDown(h.cubit.close);
    final states = StreamController<EnrollmentOfflineState>.broadcast();
    addTearDown(states.close);
    await h.pump(
      tester,
      window: const Size(1280, 1400),
      offlineStates: states.stream,
    );
    h.cubit.updateIdentity(
      const AssistantIdentity(
        lastName: 'KABONGO',
        surname: 'MWAMBA',
        firstName: 'DANIEL',
        dateOfBirth: '2012-01-14',
        gender: 'MALE',
      ),
    );
    h.cubit.updateTarget(
      const AssistantTarget(
        academicYearId: 'y26',
        levelGroupId: 'pri',
        levelId: 'p6',
        manual: true,
      ),
    );
    for (var i = 0; i < 3; i++) {
      h.cubit.next();
    }
    await tester.pumpAndSettle();
    expect(h.cubit.state.current, AssistantScreen.guardians);

    Finder field(String label) => find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is EteeloTextInput && w.label == label,
      ),
      matching: find.byType(TextField),
    );
    await tester.enterText(field('Nom'), 'KABONGO');
    await tester.enterText(field('Prénom'), 'CELINE');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '812223344');
    await tester.pumpAndSettle();

    // L'en-tête de la carte suit la saisie (maquette v2.2).
    expect(find.text('Tuteur 1'), findsNothing);
    expect(find.text('KABONGO CELINE'), findsOneWidget);
    expect(find.textContaining('+243 81 222 3344'), findsOneWidget);

    await tester.tap(find.text('Continuer'));
    await tester.pump();
    verify(
      () => h.offline.add(any(that: isA<SaveDraftGuardiansRequested>())),
    ).called(1);
    states.add(const EnrollmentDraftStepSaved());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(h.cubit.state.current, AssistantScreen.fees);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pumpAndSettle();
  });
}
