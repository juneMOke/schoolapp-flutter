import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_class_change.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';

import 'dossier_actions_harness.dart';
import 'dossier_fixtures.dart';
import 'dossier_review_fixtures.dart';

/// Revue du dossier v2 : les gestes suivent le statut, comme la liste (P11) ;
/// un dossier annulé se lit sans geste (P13).
const _sheet = 'Fiche d’inscription';
const _deactivate = 'Désactiver l’élève';

void main() {
  setUpAll(() {
    registerFallbackValue(const AcademicYearContextRequested());
    registerFallbackValue(
      const EditiqueEnrollmentSheetRequested(enrollmentId: 'fallback'),
    );
  });

  testWidgets('terminé et synchronisé : fiche, désactivation, classe', (
    tester,
  ) async {
    final h = DossierActionsHarness(benoit());
    await h.pump(tester);
    expect(find.text(_sheet), findsWidgets);
    expect(find.text(_deactivate), findsOneWidget);
    expect(find.byType(DossierClassChangeButton), findsOneWidget);
    await h.dispose(tester);
  });

  for (final sync in [SyncState.pendingSync, SyncState.syncError]) {
    testWidgets('en attente ou refusé ($sync) : pas de fiche', (tester) async {
      final h = DossierActionsHarness(reshaped(benoit(), syncState: sync));
      await h.pump(tester);
      expect(find.text(_sheet), findsNothing);
      expect(find.text(_deactivate), findsOneWidget);
      await h.dispose(tester);
    });
  }

  testWidgets('pas encore terminé : ni fiche, ni désactivation, ni classe', (
    tester,
  ) async {
    final h = DossierActionsHarness(
      reshaped(benoit(), status: OfflineEnrollmentStatus.inProgress),
    );
    await h.pump(tester);
    expect(find.text(_sheet), findsNothing);
    expect(find.text(_deactivate), findsNothing);
    expect(find.byType(DossierClassChangeButton), findsNothing);
    expect(find.text('Modifier le dossier'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('annulé : lecture seule, aucun geste', (tester) async {
    final h = DossierActionsHarness(
      reshaped(benoit(), status: OfflineEnrollmentStatus.cancelled),
    );
    await h.pump(tester);
    expect(find.text('Modifier le dossier'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^Modifier : ')), findsNothing);
    expect(find.text(_sheet), findsNothing);
    expect(find.text(_deactivate), findsNothing);
    expect(find.byType(DossierClassChangeButton), findsNothing);
    await h.dispose(tester);
  });
}
