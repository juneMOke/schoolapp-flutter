import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_referential_dao.dart';
import 'package:school_app_flutter/features/finance/offline/domain/receipt_book/receipt_book_flag_reader.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_replenisher.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_range_dao.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/school_tablets_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/school_tablets_repository_impl.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_enrollment_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablets_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablets_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_enrollment_repository_impl.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_key_store.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/tablet_enrollment_cubit.dart';

/// Carnet de reçus et tablettes de caisse (audit FAC-01, contrat S1).
void registerReceiptBook(GetIt getIt) {
  getIt
    ..registerLazySingleton<TabletKeyStore>(
      () => TabletKeyStore(getIt<FlutterSecureStorage>()),
    )
    ..registerLazySingleton<TabletEnrollmentRepository>(
      () => TabletEnrollmentRepositoryImpl(
        keys: getIt<TabletKeyStore>(),
        api: TabletEnrollmentApi(getIt<Dio>()),
        identity: getIt<DeviceIdentityService>(),
        currentUser: getIt<CurrentUserContext>(),
        ranges: ReceiptRangeDao(getIt<Database>()),
      ),
    )
    ..registerLazySingleton<ReceiptRangeDao>(
      () => ReceiptRangeDao(getIt<Database>()),
    )
    ..registerLazySingleton<ReceiptBookReplenisher>(
      () => ReceiptBookReplenisher(
        flag: getIt<ReceiptBookFlagReader>(),
        enrollment: getIt<TabletEnrollmentRepository>(),
        dao: getIt<ReceiptRangeDao>(),
        api: ReceiptBookApi(getIt<Dio>()),
        ids: getIt<IdGenerator>(),
        currentYearId: () async {
          final school = getIt<CurrentUserContext>().schoolId;
          if (school == null || school.isEmpty) return null;
          return getIt<EnrollmentReferentialDao>().findCurrentAcademicYearId(
            school,
          );
        },
      ),
    )
    ..registerLazySingleton<SchoolTabletsRepository>(
      () => SchoolTabletsRepositoryImpl(SchoolTabletsApi(getIt<Dio>())),
    )
    ..registerFactory<SchoolTabletsCubit>(
      () => SchoolTabletsCubit(
        getIt<SchoolTabletsRepository>(),
        getIt<TabletEnrollmentRepository>(),
      ),
    )
    ..registerFactory<TabletEnrollmentCubit>(
      () => TabletEnrollmentCubit(
        getIt<TabletEnrollmentRepository>(),
        // Une tablette tout juste enregistrée réserve sa première plage sans
        // attendre le cycle suivant.
        onEnrolled: () => getIt<ReceiptBookReplenisher>().replenish(),
      ),
    );
}
