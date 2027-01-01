import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../enrollment_level_correction/level_correction_test_module.dart';
import '../../enrollment_suspension/suspension_test_module.dart';
import '../../student_photo/student_photo_test_module.dart';
import 'dossier_fixtures.dart';

class MockYearBloc
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

/// Monte la page « Dossier d'un élève » sur un dépôt simulé. Le contexte
/// d'année est VIDE au départ : la page doit le demander elle-même (I1) ;
/// [yearLoaded] le rend chargé après la demande.
class DossierHarness {
  final year = MockYearBloc();
  late FakeDossierRepository repo;
  late DossierCubit cubit;
  final edited = <DossierSection>[];
  int editAll = 0;

  DossierHarness(DossierView view, {bool yearLoaded = true}) {
    repo = FakeDossierRepository(view);
    cubit = DossierCubit(repo);
    whenListen(
      year,
      Stream<AcademicYearContextState>.fromIterable([
        if (yearLoaded)
          const AcademicYearContextState(
            status: AcademicYearContextLoadStatus.success,
            context: dossierYear,
          ),
      ]),
      initialState: const AcademicYearContextState.initial(),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    Size window = const Size(1280, 800),
    double textScale = 1,
    DossierRights rights = DossierRights.all,
    bool motion = false,
    bool settle = true,
  }) async {
    addTearDown(registerInertStudentPhotoModule());
    addTearDown(registerInertSuspensionModule());
    addTearDown(registerInertLevelCorrectionModule());
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: !motion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: BlocProvider<AcademicYearContextBloc>.value(
          value: year,
          child: DossierPage(
            enrollmentId: 'e1',
            cubit: cubit,
            rights: rights,
            today: () => DateTime(2026, 12, 17),
            onEdit: edited.add,
            onEditAll: () => editAll++,
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pump();
      await tester.pumpAndSettle();
    }
  }

  /// Démonte la page, puis ferme cubit et dépôt sans les attendre (la
  /// fermeture d'un flux attend des microtâches que la zone du test ne
  /// rend plus après le démontage).
  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(cubit.close());
    unawaited(repo.dispose());
    await tester.pump();
  }
}
