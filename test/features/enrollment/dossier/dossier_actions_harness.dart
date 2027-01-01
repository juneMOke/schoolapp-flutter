import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_cache_entry.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document_type.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/list_cached_documents_use_case.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/pages/dossier_page.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sheet/dossier_sheet_launcher.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/domain/entities/level_correction.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/domain/repositories/level_correction_repository.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/domain/usecases/level_correction_use_cases.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/bloc/level_correction_status_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../enrollment_suspension/suspension_test_module.dart';
import '../../student_photo/student_photo_test_module.dart';
import 'dossier_harness.dart';

class MockConnectivity extends Mock implements ConnectivityService {}

class MockListCached extends Mock implements ListCachedDocumentsUseCase {}

class MockEditiqueBloc
    extends MockBloc<EditiqueDocumentEvent, EditiqueDocumentState>
    implements EditiqueDocumentBloc {}

class _MockLevelCorrectionRepository extends Mock
    implements LevelCorrectionRepository {}

/// Une fiche reçue du serveur (octets factices : l'aperçu est remplacé).
EditiqueDocument sheetDocument() => EditiqueDocument(
  type: EditiqueDocumentType.enrollmentSheet,
  bytes: Uint8List.fromList(const [37, 80, 68, 70]),
  fileName: 'fiche.pdf',
  documentNumber: 'ETL-FI-2627-063941',
);

/// Une fiche gardée sur la tablette.
EditiqueCacheEntry keptSheet() => const EditiqueCacheEntry(
  id: 'c1',
  documentId: 'doc-1',
  documentNumber: 'ETL-FI-2627-000001',
  docType: 'FI',
  schoolId: 'school',
  sizeBytes: 10,
  contentSha256: 'sha',
  emittedAt: 10,
  createdAt: 1,
  lastAccessedAt: 1,
);

/// Le module de correction de niveau, avec [latest] pour dernière
/// correction de l'inscription (`null` : aucune).
Future<void> Function() registerLevelCorrectionModule(LevelCorrection? latest) {
  final repository = _MockLevelCorrectionRepository();
  final changes = StreamController<Set<String>>.broadcast();
  when(() => repository.changes).thenAnswer((_) => changes.stream);
  when(
    () => repository.latestFor(any()),
  ).thenAnswer((_) async => Right<Never, LevelCorrection?>(latest));
  getIt.registerFactoryParam<LevelCorrectionStatusCubit, String, void>(
    (enrollmentId, _) => LevelCorrectionStatusCubit(
      LoadLevelCorrectionUseCase(repository),
      changes: changes.stream,
      enrollmentId: enrollmentId,
    ),
  );
  return () async {
    await changes.close();
    try {
      await getIt.unregister<LevelCorrectionStatusCubit>();
    } catch (_) {}
  };
}

/// Le banc des gestes du dossier : celui de la lecture, avec la fiche
/// (connectivité, cache, BLoC d'éditique) et une correction de niveau au
/// choix.
class DossierActionsHarness extends DossierHarness {
  final connectivity = MockConnectivity();
  final cached = MockListCached();
  final editique = MockEditiqueBloc();

  DossierActionsHarness(super.view) {
    sheetAnswers(
      const EditiqueDocumentState(status: EditiqueDocumentStatus.loading),
    );
  }

  /// La fiche répond [state] (chargement par défaut).
  void sheetAnswers(EditiqueDocumentState state) => whenListen(
    editique,
    const Stream<EditiqueDocumentState>.empty(),
    initialState: state,
  );

  @override
  Future<void> pump(
    WidgetTester tester, {
    Size window = const Size(1280, 800),
    double textScale = 1,
    DossierRights rights = DossierRights.all,
    bool motion = false,
    bool settle = true,
    LevelCorrection? correction,
  }) async {
    addTearDown(DossierSheetLauncher.reset);
    addTearDown(registerInertStudentPhotoModule());
    addTearDown(registerInertSuspensionModule());
    addTearDown(registerLevelCorrectionModule(correction));
    getIt
      ..registerSingleton<ConnectivityService>(connectivity)
      ..registerSingleton<ListCachedDocumentsUseCase>(cached)
      ..registerFactory<EditiqueDocumentBloc>(() => editique);
    addTearDown(() async {
      await getIt.unregister<ConnectivityService>();
      await getIt.unregister<ListCachedDocumentsUseCase>();
      await getIt.unregister<EditiqueDocumentBloc>();
    });
    when(() => connectivity.isOnline()).thenAnswer((_) async => true);
    when(
      () => cached(
        studentId: any(named: 'studentId'),
        academicYearId: any(named: 'academicYearId'),
      ),
    ).thenAnswer((_) async => const []);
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
}

/// [view] désactivé aujourd'hui, avec son entrée d'historique.
DossierView suspendedOf(DossierView view) => DossierView(
  detail: view.detail,
  firstSchooling: view.firstSchooling,
  gaps: view.gaps,
  recordedAt: view.recordedAt,
  confirmedBy: view.confirmedBy,
  fees: view.fees,
  attachments: view.attachments,
  hasPhoto: view.hasPhoto,
  suspension: DossierSuspension(periodId: 'sp9', since: DateTime(2026, 12, 17)),
  history: [
    DossierHistoryEntry(
      kind: DossierHistoryKind.deactivated,
      at: DateTime(2026, 12, 17, 10, 5),
    ),
    ...view.history,
  ],
);

/// [view] avec une pièce : l'acte de naissance.
DossierView withBirthCertificate(DossierView view) => DossierView(
  detail: view.detail,
  firstSchooling: view.firstSchooling,
  gaps: view.gaps,
  recordedAt: view.recordedAt,
  confirmedBy: view.confirmedBy,
  fees: view.fees,
  history: view.history,
  attachments: const [
    DossierAttachment(
      id: 'doc-acte',
      kind: StudentDocumentKind.birthCertificate,
      fileName: 'acte.pdf',
      state: StudentDocumentState.synced,
      mimeType: 'application/pdf',
      sizeBytes: 4,
    ),
  ],
);
