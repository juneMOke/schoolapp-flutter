import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_enrollment_api.dart';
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
      ),
    )
    ..registerFactory<TabletEnrollmentCubit>(
      () => TabletEnrollmentCubit(getIt<TabletEnrollmentRepository>()),
    );
}
