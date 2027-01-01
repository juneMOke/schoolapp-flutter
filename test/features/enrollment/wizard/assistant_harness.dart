import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_event.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_offline_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_side_menu_frame.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/geo/address_geo_catalog.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:uuid/uuid.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/reduction_grant_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_enrollment_duplicates_use_case.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/reduction_selection_cubit.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_offline_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/assistant_draft_writer.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_duplicate_port.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/repositories/dossier_repository.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_port.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_view.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/grantable_reduction.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../student_photo/student_photo_test_module.dart';

class MockAssistantRepo extends Mock implements EnrollmentOfflineRepository {}

class MockAssistantGrants extends Mock implements ReductionGrantRepository {}

class MockDocsLoad extends Mock implements LoadStudentDocumentsUseCase {}

class MockDocsAdd extends Mock implements AddStudentDocumentUseCase {}

class MockDocsRemove extends Mock implements RemoveStudentDocumentUseCase {}

class MockDocsLevels extends Mock implements LoadReportCardLevelsUseCase {}

class MockAssistantOfflineBloc
    extends MockBloc<EnrollmentOfflineEvent, EnrollmentOfflineState>
    implements EnrollmentOfflineBloc {}

class MockAssistantFinance extends Mock implements FinanceOfflineRepository {}

class MockAssistantWriter extends Mock implements AssistantDraftWriter {}

class MockAssistantDossier extends Mock implements DossierRepository {}

class MockAssistantProbe extends Mock
    implements ProbeEnrollmentDuplicatesUseCase {}

/// Une école : primaire (1re à 6e) et secondaire (7e, 8e).
final assistantYear = AssistantYear(
  id: 'y26',
  name: '2026-2027',
  groups: [
    SchoolLevelGroupBundle(
      group: const SchoolLevelGroup(id: 'pri', name: 'Primaire', code: 'P'),
      levels: [
        for (var i = 1; i <= 6; i++)
          SchoolLevel(
            id: 'p$i',
            name: i == 1
                ? '1ère primaire'
                : '$i'
                      'ème primaire',
            code: 'P$i',
            displayOrder: i,
            splitIntoClassrooms: false,
          ),
      ],
    ),
    const SchoolLevelGroupBundle(
      group: SchoolLevelGroup(id: 'sec', name: 'Secondaire', code: 'S'),
      levels: [
        SchoolLevel(
          id: 's7',
          name: '7ème',
          code: 'S7',
          displayOrder: 1,
          splitIntoClassrooms: false,
        ),
        SchoolLevel(
          id: 's8',
          name: '8ème',
          code: 'S8',
          displayOrder: 2,
          splitIntoClassrooms: false,
        ),
      ],
    ),
  ],
);

/// Le banc de l'assistant : un vrai [AssistantCubit] sur des doublures.
class AssistantHarness {
  /// Les réductions que l'école propose à l'étape Frais (aucune par défaut).
  final List<GrantableReduction> reductions;

  /// Les pièces déjà ajoutées à l'étape Pièces (aucune par défaut).
  final List<StudentDocument> documents;

  /// L'identité de l'école (« Déjà chez nous » en reprend le nom).
  final SchoolIdentityCubit? school;

  final repo = MockAssistantRepo();
  final finance = MockAssistantFinance();
  final writer = MockAssistantWriter();
  final offline = MockAssistantOfflineBloc();
  final probe = MockAssistantProbe();
  final dossier = MockAssistantDossier();
  late final AssistantCubit cubit;

  AssistantHarness({
    List<LocalFeeTariff> tariffs = const [],
    this.reductions = const [],
    this.documents = const [],
    this.school,
    AssistantReturningPort? returning,
    bool online = false,
  }) {
    registerFallbackValue(
      const AssistantDraftTarget(
        enrollmentId: '',
        studentId: '',
        academicYearId: '',
      ),
    );
    registerFallbackValue(const AssistantForm());
    registerFallbackValue(
      const EnrollmentIdentity(
        lastName: '',
        firstName: '',
        surname: '',
        dateOfBirth: '',
      ),
    );
    when(
      () => repo.startDraft(),
    ).thenReturn(const DraftIds(enrollmentId: 'e1', studentId: 's1'));
    when(
      () => finance.getFeeTariffsForYear(any()),
    ).thenAnswer((_) async => Right(tariffs));
    when(
      () => repo.getDraftDetail(any()),
    ).thenAnswer((_) async => const Left(StorageFailure('absent')));
    // Après la confirmation, l'écran de fin relit le dossier tant que le
    // matricule manque.
    when(
      () => repo.getDetail(any()),
    ).thenAnswer((_) async => const Left(StorageFailure('absent')));
    when(
      () => repo.markNotDuplicate(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => writer.write(
        target: any(named: 'target'),
        form: any(named: 'form'),
        passedStage: any(named: 'passedStage'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => probe(
        typed: any(named: 'typed'),
        studentId: any(named: 'studentId'),
        enrollmentId: any(named: 'enrollmentId'),
        academicYearId: any(named: 'academicYearId'),
        familyNames: any(named: 'familyNames'),
      ),
    ).thenAnswer((_) async => const Right([]));
    cubit = AssistantCubit(
      repository: repo,
      finance: finance,
      writer: writer,
      isOnline: () async => online,
      returning: returning,
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    Size window = const Size(1280, 800),
    double textScale = 1,
    AssistantLaunch launch = const AssistantLaunch(),
    AuthBloc? sideMenu,
    Stream<EnrollmentOfflineState> offlineStates = const Stream.empty(),
  }) async {
    // Les paliers se lisent sur l'écran (MediaQuery), pas sur la surface.
    tester.view.physicalSize = window * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    whenListen(
      offline,
      offlineStates,
      initialState: const EnrollmentOfflineInitial(),
    );
    final unregister = registerInertStudentPhotoModule();
    addTearDown(unregister);
    // Les réductions de l'étape Frais (D2).
    final grants = MockAssistantGrants();
    when(grants.grantable).thenAnswer((_) async => Right(reductions));
    when(
      () => grants.grantedFor(any()),
    ).thenAnswer((_) async => const Right([]));
    getIt.registerFactory(() => ReductionSelectionCubit(grants));
    getIt.registerFactory<ProbeEnrollmentDuplicatesUseCase>(() => probe);
    getIt.registerFactory<AssistantDuplicatePort>(
      () => AssistantDuplicatePort(probe: probe, dossier: dossier),
    );
    addTearDown(() => getIt.unregister<AssistantDuplicatePort>());
    // Pièces (étape 6) : aucune pièce, deux bulletins attendus.
    final docsLoad = MockDocsLoad();
    when(() => docsLoad(any())).thenAnswer((_) async => Right(documents));
    final docsLevels = MockDocsLevels();
    when(() => docsLevels(any())).thenAnswer(
      (_) async => const [
        ReportCardLevel(
          schoolLevelId: 'p4',
          levelKey: 'P4',
          levelName: '4ème primaire',
        ),
        ReportCardLevel(
          schoolLevelId: 'p5',
          levelKey: 'P5',
          levelName: '5ème primaire',
        ),
      ],
    );
    getIt.registerFactory(
      () => StudentDocumentsCubit(
        load: docsLoad,
        add: MockDocsAdd(),
        remove: MockDocsRemove(),
        levels: docsLevels,
      ),
    );
    addTearDown(() => getIt.unregister<StudentDocumentsCubit>());
    getIt.registerFactory(() => const IdGenerator(Uuid()));
    addTearDown(() => getIt.unregister<IdGenerator>());
    addTearDown(() => getIt.unregister<ProbeEnrollmentDuplicatesUseCase>());
    addTearDown(() => getIt.unregister<ReductionSelectionCubit>());
    // L'adresse est sur le premier écran (v2.2) : le catalogue se lit une
    // fois, hors horloge simulée.
    await tester.runAsync(AddressGeoCatalog.load);
    await cubit.start(launch, assistantYear);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          onExit: RouteExitGuard.onExit,
          builder: (_, _) {
            final page = MultiBlocProvider(
              providers: [
                BlocProvider<EnrollmentOfflineBloc>.value(value: offline),
                BlocProvider.value(value: cubit),
                if (school case final school?)
                  BlocProvider<SchoolIdentityCubit>.value(value: school),
              ],
              child: AssistantView(launch: launch),
            );
            // Comme la route réelle : le menu de l'école à gauche.
            return sideMenu == null
                ? page
                : ShellSideMenuFrame(
                    subMenuId: MenuConstants.premiereInscriptionId,
                    child: page,
                  );
          },
        ),
        GoRoute(
          path: '/home/:subMenu',
          builder: (_, state) =>
              Text('écran ${state.pathParameters['subMenu']}'),
        ),
      ],
    );
    final app = MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
    );
    await tester.pumpWidget(
      sideMenu == null
          ? app
          : BlocProvider<AuthBloc>.value(value: sideMenu, child: app),
    );
    await tester.pumpAndSettle();
  }
}
