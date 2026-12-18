import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_read_dao.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_repository_impl.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Finances v2 · encaissement : la recherche et « Encaissé aujourd'hui »,
/// lus sur la tablette.
void registerFinanceCashier(GetIt getIt) {
  getIt.registerLazySingleton<CashierRepository>(
    () => CashierRepositoryImpl(
      CashierReadDao(getIt<Database>()),
      getIt<DeviceIdentityService>(),
    ),
  );
  getIt.registerFactory<CashierSearchCubit>(
    () => CashierSearchCubit(
      getIt<CashierRepository>(),
      schoolToday: () => SchoolTime.today(DateTime.now()),
    ),
  );
}
