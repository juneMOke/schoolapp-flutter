import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_edit_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_page.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../enrollment_level_correction/level_correction_test_module.dart';
import '../../enrollment_suspension/suspension_test_module.dart';
import '../../student_photo/student_photo_test_module.dart';
import 'dossier_fixtures.dart';
import 'dossier_harness.dart';
import '../wizard/assistant_harness.dart'
    show MockDocsAdd, MockDocsLevels, MockDocsLoad, MockDocsRemove;

/// Les pièces : aucune au dossier, aucun bulletin attendu.
void registerInertDocuments() {
  if (getIt.isRegistered<StudentDocumentsCubit>()) return;
  final load = MockDocsLoad();
  when(() => load(any())).thenAnswer((_) async => const Right([]));
  final levels = MockDocsLevels();
  when(() => levels(any())).thenAnswer((_) async => const []);
  getIt.registerFactory(
    () => StudentDocumentsCubit(
      load: load,
      add: MockDocsAdd(),
      remove: MockDocsRemove(),
      levels: levels,
    ),
  );
  addTearDown(() => getIt.unregister<StudentDocumentsCubit>());
}

/// Le dépôt simulé qui garde chaque enregistrement et rend [saveResult].
class RecordingDossierRepository extends FakeDossierRepository {
  final saves = <DossierEdit>[];
  Either<Failure, Unit> saveResult = const Right(unit);

  RecordingDossierRepository(super.view);

  @override
  Future<Either<Failure, Unit>> save(DossierEdit edit) async {
    saves.add(edit);
    return saveResult;
  }
}

/// Monte le dossier AVEC sa modification intégrée (aucun remplaçant de
/// « Modifier ») sur un dépôt qui enregistre.
class DossierEditHarness {
  final year = MockYearBloc();
  late RecordingDossierRepository repo;
  late DossierCubit cubit;
  late DossierEditCubit edit;

  /// L'école connectée : son nom accompagne « Déjà chez nous ».
  final SchoolIdentityCubit? school;

  DossierEditHarness(DossierView view, {this.school}) {
    repo = RecordingDossierRepository(view);
    cubit = DossierCubit(repo);
    edit = DossierEditCubit(repo);
    whenListen(
      year,
      Stream<AcademicYearContextState>.fromIterable(const [
        AcademicYearContextState(
          status: AcademicYearContextLoadStatus.success,
          context: dossierYear,
        ),
      ]),
      initialState: const AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: dossierYear,
      ),
    );
  }

  Widget page({
    DossierRights rights = DossierRights.all,
    DossierSection? initialSection,
  }) => BlocProvider<AcademicYearContextBloc>.value(
    value: year,
    child: DossierPage(
      enrollmentId: 'e1',
      cubit: cubit,
      editCubit: edit,
      rights: rights,
      initialSection: initialSection,
      today: () => DateTime(2026, 12, 17),
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    Size window = const Size(1280, 800),
    DossierRights rights = DossierRights.all,
    DossierSection? initialSection,
    Widget Function(Widget page)? host,
    double textScale = 1,
  }) async {
    addTearDown(registerInertStudentPhotoModule());
    addTearDown(registerInertSuspensionModule());
    addTearDown(registerInertLevelCorrectionModule());
    registerInertDocuments();
    if (!getIt.isRegistered<IdGenerator>()) {
      getIt.registerSingleton<IdGenerator>(const IdGenerator(Uuid()));
      addTearDown(() => getIt.unregister<IdGenerator>());
    }
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final school = this.school;
    final bare = page(rights: rights, initialSection: initialSection);
    final content = school == null
        ? bare
        : BlocProvider<SchoolIdentityCubit>.value(value: school, child: bare);
    await tester.pumpWidget(
      host?.call(content) ??
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('fr'),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(textScale),
              ),
              child: child!,
            ),
            home: content,
          ),
    );
    await settle(tester);
  }

  /// Laisse passer les animations (le catalogue d'adresses tourne tant
  /// qu'il charge : pas de `pumpAndSettle`).
  static Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// « Modifier » de la section [sectionTitle] (en-tête de sa carte).
  Future<void> tapEdit(WidgetTester tester, String sectionTitle) async {
    final button = find.bySemanticsLabel('Modifier : $sectionTitle');
    await tester.ensureVisible(button.first);
    await tester.tap(button.first);
    await settle(tester);
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(cubit.close());
    unawaited(edit.close());
    unawaited(repo.dispose());
    await tester.pump();
  }
}
