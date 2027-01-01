import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_ref_local_data_source.dart';
import 'package:school_app_flutter/features/course_programme/data/repositories/programme_online_reader.dart';
import 'package:school_app_flutter/features/course_programme/data/sync/programme_read_api.dart';
import 'package:school_app_flutter/features/course_programme/data/local/chapitre_children_write_dao.dart';
import 'package:school_app_flutter/features/course_programme/data/local/programme_blobs.dart';
import 'package:school_app_flutter/features/course_programme/data/repositories/chapitre_children_repository_impl.dart';
import 'package:school_app_flutter/features/course_programme/data/sync/programme_transfer_api.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/chapitre_children_repository.dart';
import 'package:school_app_flutter/features/course_programme/data/local/chapitre_dao.dart';
import 'package:school_app_flutter/features/course_programme/data/local/chapitre_write_dao.dart';
import 'package:school_app_flutter/features/course_programme/data/repositories/programme_repository_impl.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/programme_repository.dart';

/// Les dépôts des chapitres de classe, lus par le journal et par Mes cours. Appelé par [registerCourseProgramme], après
/// les DAO et la synchro.
void registerCourseProgrammePresentation(GetIt getIt) {
  getIt.registerLazySingleton<ProgrammeRepository>(
    () => ProgrammeRepositoryImpl(
      dao: getIt<ChapitreDao>(),
      writer: getIt<ChapitreWriteDao>(),
      evaluations: getIt<AcademicsLocalDataSource>(),
      cours: getIt<AcademicsRefLocalDataSource>(),
      online: ProgrammeOnlineReader(
        api: ProgrammeReadApi(getIt<Dio>()),
        extras: getIt<Map<String, dynamic>>(),
      ),
      ids: getIt<IdGenerator>(),
      currentUser: getIt<CurrentUserContext>(),
      syncEngine: getIt<SyncEngine>(),
    ),
  );
  getIt.registerLazySingleton<ChapitreChildrenRepository>(
    () => ChapitreChildrenRepositoryImpl(
      writer: getIt<ChapitreChildrenWriteDao>(),
      blobs: getIt<ProgrammeBlobs>(),
      transfer: getIt<ProgrammeTransferApi>(),
      ids: getIt<IdGenerator>(),
      currentUser: getIt<CurrentUserContext>(),
      extras: getIt<Map<String, dynamic>>(),
      syncEngine: getIt<SyncEngine>(),
    ),
  );
}
