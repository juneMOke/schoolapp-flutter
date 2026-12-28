import 'package:dio/dio.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/refund_due_pull_handler.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/refund_due_dao.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/refresh_ledger_before_collection_use_case.dart';
import 'package:school_app_flutter/features/finance/cashier/data/collect/counter_collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/correct_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/load_payment_correction_origin_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_payer_suggestions_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_counter_payment_use_case.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_dao.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_repository_impl.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_read_dao.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_repository_impl.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_account_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/bloc/cashier_account_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/finance_ledger_read_dao.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_exchange_rates_use_case.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Finances v2 · encaissement : la recherche, « Encaissé aujourd'hui » et le
/// compte de l'élève, lus sur la tablette.
void registerFinanceCashier(GetIt getIt) {
  getIt<PullCoordinator>().registerHandler(
    RefundDuePullHandler(
      dio: getIt<Dio>(),
      runner: KeysetPullRunner(getIt<SyncMetaDao>()),
      dao: RefundDueDao(getIt<Database>()),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
      now: () => DateTime.now().millisecondsSinceEpoch,
    ),
  );
  getIt.registerLazySingleton<CashierRepository>(
    () => CashierRepositoryImpl(
      CashierReadDao(getIt<Database>()),
      getIt<DeviceIdentityService>(),
    ),
  );
  getIt.registerLazySingleton<CashierAccountRepository>(
    () => CashierAccountRepositoryImpl(
      CashierAccountDao(getIt<Database>()),
      FinanceLedgerReadDao(getIt<Database>()),
      getIt<GetExchangeRatesUseCase>(),
      RefundDueDao(getIt<Database>()),
      getIt<PaymentReceiptResolver>(),
    ),
  );
  getIt.registerFactory<CashierAccountCubit>(
    () => CashierAccountCubit(
      getIt<CashierAccountRepository>(),
      schoolToday: () => SchoolTime.today(DateTime.now()),
    ),
  );
  getIt.registerLazySingleton<CollectRecorder>(
    () => CounterCollectRecorder(
      getIt<RecordCounterPaymentUseCase>(),
      getIt<CorrectPaymentUseCase>(),
    ),
  );
  getIt.registerFactory<CashierCollectCubit>(
    () => CashierCollectCubit(
      getIt<CashierAccountRepository>(),
      getIt<GetPayerSuggestionsUseCase>(),
      getIt<CollectRecorder>(),
      schoolToday: () => SchoolTime.today(DateTime.now()),
      loadOrigin: (id) => getIt<LoadPaymentCorrectionOriginUseCase>()(id),
      refreshLedger: (studentId, academicYearId) =>
          getIt<RefreshLedgerBeforeCollectionUseCase>()(
            studentId: studentId,
            academicYearId: academicYearId,
          ),
    ),
  );
  getIt.registerFactory<CashierSearchCubit>(
    () => CashierSearchCubit(
      getIt<CashierRepository>(),
      schoolToday: () => SchoolTime.today(DateTime.now()),
    ),
  );
}
