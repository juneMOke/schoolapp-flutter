import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_class_change.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/banners/dossier_banners.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sheet/dossier_sheet_parts.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/domain/entities/level_correction.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/domain/usecases/level_correction_use_cases.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_target.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/usecases/enrollment_suspension_use_cases.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/bloc/suspension_gesture_cubit.dart';

import 'dossier_actions_harness.dart';
import 'dossier_fixtures.dart';

class _MockSuspend extends Mock implements SuspendStudentsUseCase {}

class _MockReactivate extends Mock implements ReactivateStudentsUseCase {}

class _MockReadBytes extends Mock implements ReadStudentDocumentBytesUseCase {}

class _MockClassrooms extends Mock
    implements LoadLevelCorrectionClassroomsUseCase {}

const _sheet = 'Fiche d’inscription';

LevelCorrection _correction(LevelCorrectionStatus status) => LevelCorrection(
  id: 'lc1',
  enrollmentId: 'e-benoit',
  studentId: 's-benoit',
  academicYearId: 'y26',
  fromSchoolLevelId: 'm1',
  toSchoolLevelId: 'm2',
  toSchoolLevelGroupId: 'mat',
  reason: 'Erreur de saisie',
  correctedAt: '2026-12-17T10:00:00Z',
  status: status,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const AcademicYearContextRequested());
    registerFallbackValue(<SuspensionTarget>[]);
    registerFallbackValue(
      const EditiqueEnrollmentSheetRequested(enrollmentId: 'fallback'),
    );
  });

  group('fiche d’inscription (G4, I6)', () {
    testWidgets('en ligne : la fiche est demandée au serveur, page fantôme '
        'pendant la composition', (tester) async {
      final h = DossierActionsHarness(benoit());
      await h.pump(tester);
      await tester.tap(find.text(_sheet).last);
      await tester.pump();
      await tester.pump();
      verify(
        () => h.editique.add(
          const EditiqueEnrollmentSheetRequested(
            enrollmentId: 'e-benoit',
            studentId: 's-benoit',
            academicYearId: 'y26',
          ),
        ),
      ).called(1);
      expect(find.byType(DossierSheetGhostPage), findsOneWidget);
      await h.dispose(tester);
    });

    testWidgets('hors ligne sans fiche gardée : un avertissement, pas de '
        'fenêtre', (tester) async {
      final h = DossierActionsHarness(benoit());
      await h.pump(tester);
      when(() => h.connectivity.isOnline()).thenAnswer((_) async => false);
      await tester.tap(find.text(_sheet).last);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Hors ligne : aucune fiche d\'inscription n\'est gardée sur la '
          'tablette pour cet élève.',
        ),
        findsOneWidget,
      );
      expect(find.byType(DossierSheetGhostPage), findsNothing);
      verifyNever(() => h.editique.add(any()));
      await h.dispose(tester);
    });

    testWidgets('hors ligne avec une fiche gardée : elle est rendue', (
      tester,
    ) async {
      final h = DossierActionsHarness(benoit());
      await h.pump(tester);
      when(() => h.connectivity.isOnline()).thenAnswer((_) async => false);
      when(
        () => h.cached(
          studentId: any(named: 'studentId'),
          academicYearId: any(named: 'academicYearId'),
        ),
      ).thenAnswer((_) async => [keptSheet()]);
      await tester.tap(find.text(_sheet).last);
      await tester.pump();
      await tester.pump();
      final sent =
          verify(() => h.editique.add(captureAny())).captured.single
              as EditiqueDocumentRestitutionRequested;
      expect(sent.documentId, 'doc-1');
      await h.dispose(tester);
    });

    testWidgets('un double appui n’ouvre qu’une fiche', (tester) async {
      final h = DossierActionsHarness(benoit());
      await h.pump(tester);
      final online = Completer<bool>();
      when(() => h.connectivity.isOnline()).thenAnswer((_) => online.future);
      await tester.tap(find.text(_sheet).last);
      await tester.tap(find.text(_sheet).last);
      online.complete(true);
      await tester.pump();
      await tester.pump();
      verify(() => h.connectivity.isOnline()).called(1);
      verify(() => h.editique.add(any())).called(1);
      await h.dispose(tester);
    });

    testWidgets('sans le droit : ni bouton de la barre, ni du panneau', (
      tester,
    ) async {
      final h = DossierActionsHarness(benoit());
      await h.pump(
        tester,
        rights: const DossierRights(
          canEdit: true,
          canSuspend: true,
          canPrint: false,
        ),
      );
      expect(find.text(_sheet), findsNothing);
      await h.dispose(tester);
    });
  });

  group('désactivation (I7, Q5)', () {
    testWidgets('désactiver puis réactiver : la vue se relit à chaque fois', (
      tester,
    ) async {
      final suspend = _MockSuspend();
      final reactivate = _MockReactivate();
      when(
        () => suspend(
          any(),
          reason: any(named: 'reason'),
          precision: any(named: 'precision'),
        ),
      ).thenAnswer((_) async => const Right(1));
      when(() => reactivate(any())).thenAnswer((_) async => const Right(1));
      getIt.registerFactory<SuspensionGestureCubit>(
        () => SuspensionGestureCubit(suspend: suspend, reactivate: reactivate),
      );
      addTearDown(() => getIt.unregister<SuspensionGestureCubit>());
      final h = DossierActionsHarness(benoit());
      await h.pump(tester);

      await tester.tap(find.text('Désactiver l’élève'));
      await tester.pumpAndSettle();
      h.repo.result = Right(suspendedOf(benoit()));
      await tester.tap(find.widgetWithText(EteeloButton, 'Désactiver').last);
      await tester.pumpAndSettle();
      verify(
        () => suspend(
          any(),
          reason: any<SuspensionReason?>(named: 'reason'),
          precision: any(named: 'precision'),
        ),
      ).called(1);
      expect(find.byType(DossierDeactivatedBanner), findsOneWidget);
      expect(find.text('Désactivé'), findsWidgets);
      expect(find.text('Désactiver l’élève'), findsNothing);
      expect(find.text('Élève désactivé'), findsWidgets);

      h.repo.result = Right(benoit());
      await tester.tap(find.text('Réactiver'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(EteeloButton, 'Réactiver').last);
      await tester.pumpAndSettle();
      verify(() => reactivate(any())).called(1);
      expect(find.byType(DossierDeactivatedBanner), findsNothing);
      expect(find.text('Désactiver l’élève'), findsOneWidget);
      await h.dispose(tester);
    });

    testWidgets('élève désactivé : « Réactiver » de 48 dp au moins', (
      tester,
    ) async {
      final h = DossierActionsHarness(ruth());
      await h.pump(tester, window: const Size(360, 740));
      final button = find.widgetWithText(EteeloButton, 'Réactiver');
      expect(button, findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      await h.dispose(tester);
    });

    testWidgets('sans le droit, un élève désactivé : bandeau sans Réactiver', (
      tester,
    ) async {
      final h = DossierActionsHarness(ruth());
      await h.pump(tester, rights: DossierRights.readOnly);
      expect(find.byType(DossierDeactivatedBanner), findsOneWidget);
      expect(find.text('Réactiver'), findsNothing);
      await h.dispose(tester);
    });
  });

  group('changer de classe (G3, Q7)', () {
    testWidgets('offert dans « Classe demandée » ; l’appui ouvre le parcours', (
      tester,
    ) async {
      final classrooms = _MockClassrooms();
      when(
        () => classrooms(
          studentId: any(named: 'studentId'),
          academicYearId: any(named: 'academicYearId'),
        ),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      getIt.registerSingleton<LoadLevelCorrectionClassroomsUseCase>(classrooms);
      addTearDown(
        () => getIt.unregister<LoadLevelCorrectionClassroomsUseCase>(),
      );
      final h = DossierActionsHarness(benoit());
      await h.pump(tester);
      final button = find.byType(DossierClassChangeButton);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      verify(
        () => classrooms(studentId: 's-benoit', academicYearId: 'y26'),
      ).called(1);
      await h.dispose(tester);
    });

    testWidgets('éteint tant qu’une correction attend', (tester) async {
      final h = DossierActionsHarness(benoit());
      await h.pump(
        tester,
        correction: _correction(LevelCorrectionStatus.pending),
      );
      final button = tester.widget<OutlinedButton>(
        find.descendant(
          of: find.byType(DossierClassChangeButton),
          matching: find.byWidgetPredicate((w) => w is OutlinedButton),
        ),
      );
      expect(button.onPressed, isNull);
      await h.dispose(tester);
    });

    testWidgets('absent sans le droit', (tester) async {
      final h = DossierActionsHarness(benoit());
      await h.pump(
        tester,
        rights: const DossierRights(
          canEdit: true,
          canSuspend: true,
          canPrint: true,
        ),
      );
      expect(find.byType(DossierClassChangeButton), findsNothing);
      await h.dispose(tester);
    });
  });

  testWidgets('une pièce absente de l’appareil : un message (G6)', (
    tester,
  ) async {
    final read = _MockReadBytes();
    when(() => read(any())).thenAnswer((_) async => null);
    getIt.registerSingleton<ReadStudentDocumentBytesUseCase>(read);
    addTearDown(() => getIt.unregister<ReadStudentDocumentBytesUseCase>());
    final h = DossierActionsHarness(withBirthCertificate(benoit()));
    await h.pump(tester);
    final tile = find.text('acte.pdf');
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    verify(() => read('doc-acte')).called(1);
    expect(
      find.text(
        'La pièce n\'est pas sur cet appareil ; elle s\'ouvrira une fois '
        'téléchargée.',
      ),
      findsOneWidget,
    );
    await h.dispose(tester);
  });
}
