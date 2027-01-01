import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/current_permissions.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/academic_year_context_repository.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_catalog_dao.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_sheet_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/carry_over_cubit.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/boutique_stock_page_api.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/boutique_stock_page_repository_impl.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/local_stock_gesture_dao.dart';
import 'package:school_app_flutter/features/boutique/data/stock_page/stock_supplier_store.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/boutique_stock_page_repository.dart';
import 'package:school_app_flutter/features/boutique/domain/usecases/boutique_stock_use_cases.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_movements_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Boutique v2 · Articles et stock (`bq-stock`) : lue sur la tablette, gérée
/// en ligne ; réceptions et comptages passent par la file.
void registerBoutiqueStockPage(GetIt getIt) {
  getIt.registerLazySingleton<BoutiqueStockPageRepository>(
    () => BoutiqueStockPageRepositoryImpl(
      catalog: getIt<BoutiqueCatalogDao>(),
      stock: getIt<BoutiqueStockDao>(),
      gestures: LocalStockGestureDao(getIt<Database>()),
      api: BoutiqueStockPageApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
      supplierStore: StockSupplierStore(
        getIt<FlutterSecureStorage>(),
        getIt<CurrentUserContext>(),
      ),
      currentUser: getIt<CurrentUserContext>(),
      permissions: () => getIt<CurrentPermissions>().permissions,
    ),
  );
  getIt.registerFactory(
    () => BoutiqueStockCubit(getIt<BoutiqueStockPageRepository>()),
  );
  getIt.registerFactory(
    () => PriceGridCubit(getIt<BoutiqueStockPageRepository>()),
  );
  getIt.registerFactory(
    () => StockMovementsCubit(getIt<BoutiqueStockPageRepository>()),
  );
  getIt.registerFactory(
    () => ArticleSheetCubit(getIt<BoutiqueStockPageRepository>()),
  );
  getIt.registerFactory(
    () => CarryOverCubit(
      getIt<BoutiqueStockPageRepository>(),
      getIt<AcademicYearContextRepository>(),
    ),
  );
  getIt.registerFactoryParam<StockGestureCubit, StockGestureRequest, void>(
    (request, _) => StockGestureCubit(
      request,
      getIt<BoutiqueStockPageRepository>(),
      getIt<RecordStockGestureUseCase>(),
    ),
  );
  getIt.registerFactoryParam<ArticleEditorCubit, ArticleEditorRequest, void>(
    (request, _) =>
        ArticleEditorCubit(request, getIt<BoutiqueStockPageRepository>()),
  );
}
