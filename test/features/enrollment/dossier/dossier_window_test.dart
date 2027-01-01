import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_page.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/student_dossier_window.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_student.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../enrollment_level_correction/level_correction_test_module.dart';
import '../../enrollment_suspension/suspension_test_module.dart';
import '../../student_photo/student_photo_test_module.dart';
import 'dossier_fixtures.dart';
import 'dossier_harness.dart';

/// Spec dossier v2.2 : le dossier en fenêtre (R15, Q20) et les repères
/// d'un élève tout juste inscrit (Q16, Q19, sans date de naissance).
void main() {
  late FakeDossierRepository repo;
  late DossierCubit cubit;
  late MockYearBloc year;

  Future<void> open(
    WidgetTester tester,
    DossierView view, {
    Size window = const Size(1280, 800),
  }) async {
    addTearDown(registerInertStudentPhotoModule());
    addTearDown(registerInertSuspensionModule());
    addTearDown(registerInertLevelCorrectionModule());
    repo = FakeDossierRepository(view);
    cubit = DossierCubit(repo);
    year = DossierHarness(view).year;
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Le contexte d'année vit au-dessus de l'application, comme en vrai.
    await tester.pumpWidget(
      BlocProvider<AcademicYearContextBloc>.value(
        value: year,
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => StudentDossierWindow.show(
                    context,
                    enrollmentId: 'e1',
                    page: DossierPage(
                      enrollmentId: 'e1',
                      cubit: cubit,
                      rights: DossierRights.all,
                      today: () => DateTime(2026, 12, 21),
                      inWindow: true,
                    ),
                  ),
                  child: const Text('ouvrir'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  tearDown(() {
    unawaited(cubit.close());
    unawaited(repo.dispose());
  });

  testWidgets('R15 : la croix seule, sans flèche de retour ; × referme', (
    tester,
  ) async {
    await open(tester, benoit());
    expect(find.byType(DossierPage), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();
    expect(find.byType(DossierPage), findsNothing);
    expect(find.text('ouvrir'), findsOneWidget);
  });

  testWidgets('Q20 : un toucher sur le voile ne ferme pas ; Échap, si', (
    tester,
  ) async {
    await open(tester, benoit());
    await tester.tapAt(const Offset(4, 400));
    await tester.pumpAndSettle();
    expect(find.byType(DossierPage), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(DossierPage), findsNothing);
  });

  testWidgets('la fenêtre tient 1 180 dp au plus sur un poste', (tester) async {
    await open(tester, benoit(), window: const Size(1440, 900));
    expect(tester.getSize(find.byType(DossierPage)).width, 1180);
  });

  testWidgets('téléphone : la fenêtre prend presque tout l écran', (
    tester,
  ) async {
    await open(tester, benoit(), window: const Size(360, 740));
    expect(tester.getSize(find.byType(DossierPage)).width, 360 - 2 * 12);
  });

  testWidgets(
    'repères d un élève tout juste inscrit : âge « — », frais à payer à '
    'l inscription, pièces attendues comme l assistant (Q16, Q19)',
    (tester) async {
      final base = benoit(
        fees: const DossierFees(
          available: true,
          lines: [
            DossierFeeLine(
              chargeId: 'c1',
              label: 'Frais d’inscription',
              feeCode: 'REGISTRATION',
              currency: 'USD',
              expectedCents: 7500,
              paidCents: 0,
            ),
            DossierFeeLine(
              chargeId: 'c2',
              label: 'Minerval',
              feeCode: 'TUITION',
              currency: 'USD',
              expectedCents: 96500,
              paidCents: 0,
            ),
          ],
          totals: [
            DossierFeeTotal(
              currency: 'USD',
              expectedCents: 104000,
              paidCents: 0,
            ),
          ],
        ),
      );
      final student = base.detail.student;
      final view = DossierView(
        detail: LocalEnrollmentDetail(
          enrollment: base.detail.enrollment,
          student: LocalStudent(
            id: student.id,
            firstName: student.firstName,
            lastName: student.lastName,
            surname: student.surname,
            gender: student.gender,
            dateOfBirth: '',
          ),
          parents: base.detail.parents,
        ),
        firstSchooling: false,
        gaps: const [DossierGap.birthDate],
        fees: base.fees,
        reportCardsExpected: 5,
      );
      await open(tester, view);
      expect(find.text('date de naissance à compléter'), findsOneWidget);
      expect(find.textContaining('à payer à l’inscription'), findsOneWidget);
      expect(find.textContaining('75'), findsWidgets);
      expect(find.text('0 sur 6'), findsOneWidget);
      expect(find.text('6 à apporter'), findsOneWidget);
    },
  );
}
