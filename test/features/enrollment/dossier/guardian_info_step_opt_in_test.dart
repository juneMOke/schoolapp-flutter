import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_draft_event.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_step_controller.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info_step.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux entrées opt-in du dossier v2 sur l'étape Tuteurs v1 : les
/// tuteurs remis à l'hôte (aucun évènement du bloc) et la corbeille masquée.
/// Sans elles, l'étape écrit toujours le brouillon par le bloc.
class _MockOfflineBloc extends Mock implements EnrollmentOfflineBloc {}

const _parent = ParentSummary(
  id: 'parent-1',
  firstName: 'Jean',
  lastName: 'Dupont',
  surname: 'K',
  identificationNumber: 'ID-123',
  phoneNumber: '+243812345678',
  email: 'jean.dupont@example.com',
  relationshipType: RelationshipType.guardian,
);

void main() {
  late _MockOfflineBloc bloc;

  setUpAll(() {
    registerFallbackValue(
      const SaveDraftGuardiansRequested(studentId: 'x', parents: []),
    );
  });

  setUp(() {
    bloc = _MockOfflineBloc();
    when(
      () => bloc.stream,
    ).thenAnswer((_) => const Stream<EnrollmentOfflineState>.empty());
    when(() => bloc.state).thenReturn(const EnrollmentOfflineInitial());
  });

  Future<EnrollmentStepSubmitController> pump(
    WidgetTester tester, {
    ValueChanged<List<ConfirmParentDraft>>? onDrafts,
    bool allowRemoval = true,
  }) async {
    final controller = EnrollmentStepSubmitController();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider<EnrollmentOfflineBloc>.value(
              value: bloc,
              child: GuardianInfoStep(
                parentDetails: const [_parent],
                studentId: 'student-1',
                enrollmentId: 'enrollment-1',
                showInlineSaveButton: false,
                stepController: controller,
                onDraftsSubmitted: onDrafts,
                allowRemoval: allowRemoval,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return controller;
  }

  Future<void> editFirstName(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(TextField, 'Jean').first,
      'Jeanne',
    );
    await tester.pump();
  }

  testWidgets('par défaut : la corbeille est offerte et « Enregistrer » '
      'écrit le brouillon par le bloc', (tester) async {
    final controller = await pump(tester);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

    await editFirstName(tester);
    controller.submitForm();
    await tester.pump();

    verify(
      () => bloc.add(any(that: isA<SaveDraftGuardiansRequested>())),
    ).called(1);
  });

  testWidgets('opt-in : les tuteurs vont à l’hôte, aucun évènement du bloc', (
    tester,
  ) async {
    final received = <List<ConfirmParentDraft>>[];
    final controller = await pump(tester, onDrafts: received.add);

    await editFirstName(tester);
    controller.submitForm();
    await tester.pump();

    verifyNever(() => bloc.add(any()));
    expect(received, hasLength(1));
    expect(received.single.single.firstName.toLowerCase(), 'jeanne');
    expect(received.single.single.lastName, 'Dupont');
  });

  testWidgets('allowRemoval faux : aucune corbeille', (tester) async {
    await pump(tester, onDrafts: (_) {}, allowRemoval: false);

    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
  });
}
