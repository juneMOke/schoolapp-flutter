import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_pull_repository.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/sync_staff_pulls_use_case.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_writes.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_cubit.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/money/exchange_rate_reader.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/di/offline_modules/expense_declaration_di.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/academic_year_context_repository.dart';
import 'package:school_app_flutter/features/auth/data/local/auth_local_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_message_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_read_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_rh_visibility.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_sync_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_type_dao.dart';
import 'package:school_app_flutter/features/expense/data/local/expense_write_dao.dart';
import 'package:school_app_flutter/features/expense/data/repositories/expense_pull_repository_impl.dart';
import 'package:school_app_flutter/features/expense/data/repositories/expense_repository_impl.dart';
import 'package:school_app_flutter/features/expense/data/stats/expense_stats_api.dart';
import 'package:school_app_flutter/features/expense/data/stats/expense_stats_repository_impl.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_gesture_outbox_handler.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_outbox_handler.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_pull_handler.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_sync_api.dart';
import 'package:school_app_flutter/features/expense/data/sync/expense_withdrawal_outbox_handler.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_pull_repository.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_advance_guard.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_repository.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_stats_repository.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/declare_expense_use_case.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/expense_write_use_cases.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/find_expense_use_case.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/load_expense_register_use_case.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/load_expense_thread_use_case.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/sync_expense_pulls_use_case.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_dashboard_cubit.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_period_memory.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_queue_cubit.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_cubit.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Registrar du module **Dépenses** — le registre des frais de
/// fonctionnement. Appelé depuis `registerOfflineModules`.
///
/// **Aucune frontière franchie.** Le pull du socle (`enrollment`) remplit
/// `ref_expense_types` par un seam qui résout [ExpenseTypeDao] paresseusement ;
/// le module ne dépend d'aucun autre module métier — la lecture du taux passe
/// par le socle (`ExchangeRateReader`), la rentrée par le contexte académique.
void registerExpenseOffline(GetIt getIt) {
  getIt.registerLazySingleton<ExpenseTypeDao>(
    () => ExpenseTypeDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ExpenseReadDao>(
    () => ExpenseReadDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ExpenseWriteDao>(
    () => ExpenseWriteDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ExpenseMessageDao>(
    () => ExpenseMessageDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ExpenseSyncDao>(
    () => ExpenseSyncDao(getIt<Database>()),
  );
  getIt.registerLazySingleton<ExpenseSyncApi>(
    () => ExpenseSyncApi(getIt<Dio>()),
  );

  // ── Registre local ──────────────────────────────────────────────────────
  getIt.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(
      reader: getIt<ExpenseReadDao>(),
      writer: getIt<ExpenseWriteDao>(),
      types: getIt<ExpenseTypeDao>(),
      messages: getIt<ExpenseMessageDao>(),
      currentUser: getIt<CurrentUserContext>(),
      ids: getIt<IdGenerator>(),
      rates: getIt<ExchangeRateReader>(),
      // Résolue À CHAQUE lecture, jamais capturée : une rentrée figée au
      // montage survivrait au changement d'année.
      schoolYearStart: () async =>
          (await getIt<AcademicYearContextRepository>().loadCurrentContext())
              .fold((_) => null, (context) => context.academicYear.startDate),
      syncEngine: getIt<SyncEngine>(),
      // Tenu par la Paie, enregistrée après ce module : lu à la première
      // résolution du dépôt, pas à l'enregistrement.
      advanceGuard: getIt.isRegistered<ExpenseAdvanceGuard>()
          ? getIt<ExpenseAdvanceGuard>()
          : null,
    ),
  );
  getIt.registerFactory<LoadExpenseRegisterUseCase>(
    () => LoadExpenseRegisterUseCase(getIt<ExpenseRepository>()),
  );
  getIt.registerFactory<LoadExpenseThreadUseCase>(
    () => LoadExpenseThreadUseCase(getIt<ExpenseRepository>()),
  );
  getIt.registerFactory<SaveExpenseUseCase>(
    () => SaveExpenseUseCase(getIt<ExpenseRepository>()),
  );
  getIt.registerFactory<WithdrawExpenseUseCase>(
    () => WithdrawExpenseUseCase(getIt<ExpenseRepository>()),
  );
  getIt.registerFactory<RestoreExpenseUseCase>(
    () => RestoreExpenseUseCase(getIt<ExpenseRepository>()),
  );
  getIt.registerFactory<ApplyExpenseGestureUseCase>(
    () => ApplyExpenseGestureUseCase(getIt<ExpenseRepository>()),
  );
  getIt.registerFactory<FindExpenseUseCase>(
    () => FindExpenseUseCase(getIt<ExpenseRepository>()),
  );
  getIt.registerFactory<SyncExpensePullsUseCase>(
    () => SyncExpensePullsUseCase(getIt<PullCoordinator>()),
  );

  // ── Présentation ────────────────────────────────────────────────────────
  // La période se partage entre les deux écrans : un porteur mémoire, pas un
  // BLoC — les cubits restent des factories (règle n°2). Scopé au compte et à
  // l'école : la période d'une autre session n'a rien à faire ici.
  getIt.registerLazySingleton<ExpensePeriodMemory>(
    () =>
        ExpensePeriodMemory(owner: () => getIt<CurrentUserContext>().ownerKey),
  );
  getIt.registerFactory<ExpenseSnapshotSource>(
    () => ExpenseSnapshotSource(
      load: getIt<LoadExpenseRegisterUseCase>(),
      bus: getIt<PullCompletionBus>(),
      engine: getIt<SyncEngine>(),
    ),
  );
  getIt.registerFactory<ExpenseRegisterCubit>(
    () => ExpenseRegisterCubit(
      source: getIt<ExpenseSnapshotSource>(),
      memory: getIt<ExpensePeriodMemory>(),
      save: getIt<SaveExpenseUseCase>(),
      withdraw: getIt<WithdrawExpenseUseCase>(),
      restore: getIt<RestoreExpenseUseCase>(),
      gesture: getIt<ApplyExpenseGestureUseCase>(),
      thread: getIt<LoadExpenseThreadUseCase>(),
      declare: getIt<DeclareExpenseUseCase>(),
    ),
  );
  getIt.registerLazySingleton<ExpenseRegisterMemory>(
    () => ExpenseRegisterMemory(
      owner: () => getIt<CurrentUserContext>().ownerKey,
    ),
  );
  getIt.registerFactory<ExpenseRegisterV2Cubit>(
    () => ExpenseRegisterV2Cubit(
      source: getIt<ExpenseSnapshotSource>(),
      memory: getIt<ExpenseRegisterMemory>(),
      writes: ExpenseWrites(
        save: getIt<SaveExpenseUseCase>(),
        declare: getIt<DeclareExpenseUseCase>(),
        gesture: getIt<ApplyExpenseGestureUseCase>(),
        withdraw: getIt<WithdrawExpenseUseCase>(),
        restore: getIt<RestoreExpenseUseCase>(),
        thread: getIt<LoadExpenseThreadUseCase>(),
      ),
      today: () => SchoolTime.today(DateTime.now()),
    ),
  );
  getIt.registerFactory<ExpenseQueueV2Cubit>(
    () => ExpenseQueueV2Cubit(
      source: getIt<ExpenseSnapshotSource>(),
      memory: getIt<ExpenseRegisterMemory>(),
      writes: ExpenseWrites(
        save: getIt<SaveExpenseUseCase>(),
        declare: getIt<DeclareExpenseUseCase>(),
        gesture: getIt<ApplyExpenseGestureUseCase>(),
        withdraw: getIt<WithdrawExpenseUseCase>(),
        restore: getIt<RestoreExpenseUseCase>(),
        thread: getIt<LoadExpenseThreadUseCase>(),
      ),
      today: () => SchoolTime.today(DateTime.now()),
    ),
  );
  getIt.registerFactory<SalariesCubit>(
    () => SalariesCubit(
      load: getIt<LoadPayrollUseCase>(),
      disburse: getIt<DisbursePayrollUseCase>(),
      signals: StaffSyncSignals(
        pulls: SyncStaffPullsUseCase(
          getIt<PullCoordinator>(),
          resources: kPayrollScreenResources,
        ),
        bus: getIt<PullCompletionBus>(),
        engine: getIt<SyncEngine>(),
      ),
      memory: getIt<ExpenseRegisterMemory>(),
      ids: getIt<IdGenerator>(),
      now: () => SchoolTime.today(DateTime.now()),
    ),
  );
  getIt.registerFactory<ExpenseQueueCubit>(
    () => ExpenseQueueCubit(
      source: getIt<ExpenseSnapshotSource>(),
      gesture: getIt<ApplyExpenseGestureUseCase>(),
      thread: getIt<LoadExpenseThreadUseCase>(),
    ),
  );
  // ── Tableau de bord, calculé par le serveur (v4) ────────────────────────
  getIt.registerLazySingleton<ExpenseStatsApi>(
    () => ExpenseStatsApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
  );
  getIt.registerLazySingleton<ExpenseStatsRepository>(
    () => ExpenseStatsRepositoryImpl(
      getIt<ExpenseStatsApi>(),
      getIt<AcademicYearContextRepository>(),
      getIt<ExpenseTypeDao>(),
      getIt<CurrentUserContext>(),
    ),
  );
  getIt.registerFactory<ExpenseDashboardCubit>(
    () => ExpenseDashboardCubit(
      repository: getIt<ExpenseStatsRepository>(),
      memory: getIt<ExpensePeriodMemory>(),
      registerMemory: getIt<ExpenseRegisterMemory>(),
    ),
  );

  // ── Descente ────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ExpensePullRepository>(
    () => ExpensePullRepositoryImpl(
      api: getIt<ExpenseSyncApi>(),
      dao: getIt<ExpenseSyncDao>(),
      syncMetaDao: getIt<SyncMetaDao>(),
      currentUser: getIt<CurrentUserContext>(),
      requiredAuth: getIt<Map<String, dynamic>>(),
      // Un poste qui gagne `hr.pay.read` reprend le flux depuis le début : le
      // bloc R.H. des avances est caviardé à la descente (T14).
      rhVisibility: ExpenseRhVisibility(
        syncMetaDao: getIt<SyncMetaDao>(),
        readsPayroll: () async {
          final user = await getIt<AuthLocalDao>().getSessionUser();
          return user?.permissions?.contains(Perm.hrPayRead.wire);
        },
      ),
    ),
  );
  getIt<PullCoordinator>().registerHandler(
    ExpensePullHandler(getIt<ExpensePullRepository>()),
  );

  // ── Remontée → SyncEngine ───────────────────────────────────────────────
  getIt<SyncEngine>().registerHandler(
    ExpenseOutboxHandler(
      api: getIt<ExpenseSyncApi>(),
      dao: getIt<ExpenseSyncDao>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
  getIt<SyncEngine>().registerHandler(
    ExpenseWithdrawalOutboxHandler(
      api: getIt<ExpenseSyncApi>(),
      reader: getIt<ExpenseReadDao>(),
      writer: getIt<ExpenseWriteDao>(),
      dao: getIt<ExpenseSyncDao>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
  registerExpenseDeclaration(getIt);
  getIt<SyncEngine>().registerHandler(
    ExpenseGestureOutboxHandler(
      api: getIt<ExpenseSyncApi>(),
      dao: getIt<ExpenseSyncDao>(),
      messages: getIt<ExpenseMessageDao>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
}
