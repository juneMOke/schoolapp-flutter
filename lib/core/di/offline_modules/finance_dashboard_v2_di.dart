import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_api.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_export_api.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/repositories/fin_dashboard_repository.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_dashboard_cubit.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/bloc/fin_journal_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/load_payment_correction_origin_use_case.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/bloc/receipt_presence_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Finances v2 ▸ Tableau de bord : calculé par le serveur, la dernière photo
/// datée hors ligne ; et la fiche du reçu. Ordre : source → dépôt → cubits.
void registerFinanceDashboardV2(GetIt getIt) {
  getIt.registerLazySingleton<FinDashboardRepository>(
    () => FinDashboardRepositoryImpl(
      api: FinDashboardApi(getIt<Dio>()),
      exportApi: FinDashboardExportApi(
        getIt<Dio>(),
        getIt<Map<String, dynamic>>(),
      ),
      cache: FinDashboardCacheDao(getIt<Database>()),
      currentUser: getIt<CurrentUserContext>(),
      connectivity: getIt<ConnectivityService>(),
      extras: getIt<Map<String, dynamic>>(),
    ),
  );
  getIt.registerFactory<FinDashboardCubit>(
    () => FinDashboardCubit(getIt<FinDashboardRepository>()),
  );
  getIt.registerFactory<FinJournalCubit>(
    () => FinJournalCubit(getIt<FinDashboardRepository>()),
  );
  getIt.registerFactory<ReceiptPresenceCubit>(
    () => ReceiptPresenceCubit(getIt<LoadPaymentCorrectionOriginUseCase>()),
  );
}
