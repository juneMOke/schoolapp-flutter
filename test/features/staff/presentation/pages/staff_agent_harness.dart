import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_dossier_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_contract_use_cases.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_document_use_cases.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_member_use_cases.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_creation_draft_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_ports.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_creation_draft_keeper.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_snapshot_source.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_agent_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:uuid/uuid.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

class MockSaveMember extends Mock implements SaveStaffMemberUseCase {}

class MockLoadMember extends Mock implements LoadStaffMemberUseCase {}

class MockLoadContracts extends Mock implements LoadStaffContractsUseCase {}

class MockAddContract extends Mock implements AddStaffContractUseCase {}

class MockCorrectContract extends Mock implements CorrectStaffContractUseCase {}

class MockLoadDossier extends Mock implements LoadStaffDossierUseCase {}

class MockAddDocument extends Mock implements AddStaffDocumentUseCase {}

class MockOpenDocument extends Mock implements OpenStaffDocumentUseCase {}

class MockRetryContract extends Mock implements RetryStaffContractUseCase {}

class MockDiscardContract extends Mock implements DiscardStaffContractUseCase {}

class MockRetryDocument extends Mock implements RetryStaffDocumentUseCase {}

class MockLoadDraft extends Mock implements LoadStaffCreationDraftUseCase {}

class MockSaveDraft extends Mock implements SaveStaffCreationDraftUseCase {}

class MockClearDraft extends Mock implements ClearStaffCreationDraftUseCase {}

class MockAgentSource extends Mock implements StaffSnapshotSource {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockSyncStatusCubit extends MockCubit<SyncStatusState>
    implements SyncStatusCubit {}

/// La page agent montée sur des cas d'usage simulés, partagée par les tests
/// de la page : un seul endroit qui sait ce que la page tire de `GetIt`.
class StaffAgentHarness {
  final save = MockSaveMember();
  final load = MockLoadMember();
  final loadContracts = MockLoadContracts();
  final addContract = MockAddContract();
  final correctContract = MockCorrectContract();
  final loadDossier = MockLoadDossier();
  final addDocument = MockAddDocument();
  final openDocument = MockOpenDocument();
  final retryContract = MockRetryContract();
  final discardContract = MockDiscardContract();
  final retryDocument = MockRetryDocument();
  final loadDraft = MockLoadDraft();
  final saveDraft = MockSaveDraft();
  final clearDraft = MockClearDraft();
  final source = MockAgentSource();

  /// Ce que la page lit et écrit, sur les simulacres de ce banc.
  StaffAgentPorts ports() => StaffAgentPorts(
    saveMember: save,
    loadMember: load,
    loadContracts: loadContracts,
    addContract: addContract,
    correctContract: correctContract,
    retryContract: retryContract,
    discardContract: discardContract,
    drafts: StaffCreationDraftKeeper(
      load: loadDraft,
      save: saveDraft,
      clear: clearDraft,
    ),
    source: source,
  );

  /// Les réponses par défaut : tout s'écrit, rien n'existe.
  void stub() {
    when(() => source.watch(any())).thenReturn(() {});
    when(source.pull).thenAnswer((_) async {});
    when(() => save(any())).thenAnswer(
      (call) async =>
          Right((call.positionalArguments.single as StaffMemberDraft).id),
    );
    when(
      () => addContract(any(), any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => correctContract(
        any(),
        reason: any(named: 'reason'),
        replacement: any(named: 'replacement'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    when(() => loadDraft()).thenAnswer((_) async => const Right(null));
    when(() => saveDraft(any())).thenAnswer((_) async => const Right(unit));
    when(() => clearDraft()).thenAnswer((_) async => const Right(unit));
    when(
      () => loadDossier(any()),
    ).thenAnswer((_) async => const Right(StaffDossierSnapshot.empty));
    when(() => loadContracts(any())).thenAnswer((_) async => const Right([]));
  }

  /// Les vraies polices : sans elles, chaque lettre est un carré et les
  /// largeurs mesurées ne disent rien de l'écran.
  static Future<void> loadFonts() async {
    Future<void> load(String family, List<String> paths) async {
      final loader = FontLoader(family);
      for (final path in paths) {
        final bytes = File(path).readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }

    const i = 'assets/fonts/inter/Inter_18pt';
    await load('Inter', [
      '$i-Regular.ttf',
      '$i-Medium.ttf',
      '$i-SemiBold.ttf',
      '$i-Bold.ttf',
    ]);
    const l = 'assets/fonts/lora/Lora';
    await load('Lora', [
      '$l-Regular.ttf',
      '$l-Medium.ttf',
      '$l-SemiBold.ttf',
      '$l-Bold.ttf',
    ]);
    await load('Roboto Mono', [
      'assets/fonts/roboto_mono/RobotoMono-Regular.ttf',
      'assets/fonts/roboto_mono/RobotoMono-Bold.ttf',
    ]);
  }

  static void registerFallbacks() {
    registerFallbackValue(const StaffMemberDraft(id: 'x'));
    registerFallbackValue(const StaffContractDraft());
    registerFallbackValue(() {});
    registerFallbackValue(
      const StaffCreationDraft(member: StaffMemberDraft(id: 'x')),
    );
    registerFallbackValue(
      const StaffContract(
        id: 'x',
        staffMemberId: 'x',
        kind: null,
        effectiveFrom: 'x',
        recordedAt: 'x',
        syncState: RecordSyncState.synced,
      ),
    );
  }

  /// Enregistre les cas d'usage et les cubits que la page résout, avec des
  /// réponses vides par défaut.
  void register(GetIt getIt) {
    stub();
    getIt
      ..registerSingleton<IdGenerator>(const IdGenerator(Uuid()))
      ..registerFactory<StaffDossierCubit>(
        () => StaffDossierCubit(
          load: loadDossier,
          add: addDocument,
          open: openDocument,
          retry: retryDocument,
          source: source,
        ),
      )
      ..registerFactory<StaffAgentPorts>(ports);
  }

  /// Monte la page. [permissions] : `null` monte sans session — la porte
  /// laisse alors tout passer ; une liste simule le compte qui les détient.
  Future<void> pump(
    WidgetTester tester, {
    StaffMember? member,
    List<StaffMember> others = const [],
    String prefill = '',
    double textScale = 1,
    bool reduceMotion = false,
    List<String>? permissions,
    SyncStatus? network,
    Size size = const Size(1280, 900),
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    Widget page = StaffAgentPage(
      member: member,
      others: others,
      prefill: prefill,
      today: '2026-09-29',
    );
    if (permissions != null) {
      final auth = _MockAuthBloc();
      final state = AuthState(
        status: AuthStatus.authenticated,
        permissions: permissions,
      );
      when(() => auth.state).thenReturn(state);
      whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
      page = BlocProvider<AuthBloc>.value(value: auth, child: page);
    }
    if (network != null) {
      final cubit = _MockSyncStatusCubit();
      final state = SyncStatusState(status: network);
      when(() => cubit.state).thenReturn(state);
      whenListen(
        cubit,
        const Stream<SyncStatusState>.empty(),
        initialState: state,
      );
      page = BlocProvider<SyncStatusCubit>.value(value: cubit, child: page);
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child!,
        ),
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    );
    await settle(tester);
  }

  /// Quelques images : la page porte des indicateurs qui tournent, elle ne se
  /// pose jamais.
  static Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  /// Ouvre une étape et laisse ses cubits, nés à la première lecture, se
  /// relire puis se peindre.
  static Future<void> openStep(WidgetTester tester, String title) async {
    await tester.tap(find.text(title).first);
    await settle(tester);
  }
}
