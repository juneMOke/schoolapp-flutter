import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/refund_due_pull_handler.dart';
import 'package:school_app_flutter/core/offline/pull_coordinator.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_scope.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/enrollment_pull_repository.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/local/fee_schedule_read_dao.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/online/fee_documents_api.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/online/fee_items_api.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/repositories/fee_schedule_repository_impl.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/repositories/fee_schedule_repository.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_request.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

/// Finances v2 · frais et échéances : le barème lu sur la tablette (le
/// référentiel), écrit en ligne (contrat §1, U3) ; après chaque écriture, le
/// référentiel est retiré pour que la lecture locale suive.
void registerFinFees(GetIt getIt) {
  getIt.registerLazySingleton<FeeScheduleRepository>(
    () => FeeScheduleRepositoryImpl(
      dao: FeeScheduleReadDao(getIt<Database>()),
      api: FeeItemsApi(getIt<Dio>()),
      documents: FeeDocumentsApi(getIt<Dio>(), getIt<Map<String, dynamic>>()),
      extras: getIt<Map<String, dynamic>>(),
      schoolId: () => getIt<CurrentUserContext>().schoolId,
      refreshReferential: () async {
        final result = await getIt<TenantScope>().run(
          getIt<EnrollmentPullRepository>().syncReferential,
        );
        // Le barème a changé les créances des élèves : elles redescendent
        // tout de suite, sans retenir l'écran.
        unawaited(
          getIt<PullCoordinator>().pullSubset(const {
            'finance_student_charges',
            'finance_payments',
            kRefundDuesResource,
          }),
        );
        return result.isRight();
      },
    ),
  );
  getIt.registerFactory<FinFeesCubit>(
    () => FinFeesCubit(getIt<FeeScheduleRepository>()),
  );
  getIt.registerFactoryParam<FeeEditorCubit, FeeEditorRequest, void>(
    (request, _) => FeeEditorCubit(
      getIt<FeeScheduleRepository>(),
      request,
      newId: () => getIt<Uuid>().v4(),
    ),
  );
}
