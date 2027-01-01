import 'package:get_it/get_it.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_evaluation_sujet_api.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/evaluation_outbox_handler.dart'
    show ChapitresAwaitingAck;
import 'package:school_app_flutter/features/academics/data/datasources/offline/suivi/evaluation_gesture_local_data_source.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/suivi/evaluation_gesture_outbox_handler.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/sujet/evaluation_child_outbox_support.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/sujet/evaluation_view_applier.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/suivi/evaluation_gesture_repository_impl.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_gesture_repository.dart';

/// Registrar des gestes sur une évaluation (Cours v2) : « Date et barème » et
/// l'annonce. Appelé par `registerEvaluationSujet`, une fois le support et
/// l'applicateur enregistrés.
void registerEvaluationGestures(GetIt getIt) {
  getIt.registerLazySingleton<EvaluationGestureLocalDataSource>(
    () => EvaluationGestureLocalDataSource(getIt<Database>()),
  );
  getIt.registerLazySingleton<EvaluationGestureRepository>(
    () => EvaluationGestureRepositoryImpl(
      localDataSource: getIt<EvaluationGestureLocalDataSource>(),
      currentUser: getIt<CurrentUserContext>(),
      syncEngine: getIt<SyncEngine>(),
    ),
  );
  for (final gesture in EvaluationGesture.values) {
    getIt<SyncEngine>().registerHandler(
      EvaluationGestureOutboxHandler(
        gesture: gesture,
        api: getIt<AcademicsEvaluationSujetApi>(),
        gestures: getIt<EvaluationGestureLocalDataSource>(),
        views: getIt<EvaluationViewApplier>(),
        support: getIt<EvaluationChildOutboxSupport>(),
        requiredAuth: getIt<Map<String, dynamic>>(),
        // Résolu à l'envoi : le programme s'enregistre après ce module.
        chapitresAwaitingAck: (ids) async =>
            getIt.isRegistered<ChapitresAwaitingAck>() &&
            await getIt<ChapitresAwaitingAck>()(ids),
      ),
    );
  }
}
