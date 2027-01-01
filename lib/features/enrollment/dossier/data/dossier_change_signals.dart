import 'dart:async';

import 'package:school_app_flutter/core/offline/id_change_bus.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';

/// Tout ce qui périme la lecture d'un dossier, en un seul flux (R1, A2) :
/// - les bus du module et des gestes voisins (enregistrement, désactivation,
///   correction de niveau, photo), filtrés sur le dossier ;
/// - la fin d'un tirage qui a écrit l'un des flux lus par le dossier ;
/// - la fin d'un envoi de la file (un accusé change l'état d'une ligne).
///
/// Un abonné reçoit des rafales : à lui de relire une fois (l'écran
/// regroupe).
class DossierChangeSignals {
  /// Bus dont les ids sont des **inscriptions** (vide = tout).
  final List<IdChangeBus> enrollmentBuses;

  /// Bus dont les ids sont des **élèves** (vide = tout).
  final List<IdChangeBus> studentBuses;
  final PullCompletionBus? pullBus;
  final SyncEngine? engine;

  const DossierChangeSignals({
    this.enrollmentBuses = const [],
    this.studentBuses = const [],
    this.pullBus,
    this.engine,
  });

  /// Les flux que le dossier lit (noms logiques des handlers de pull).
  static const Set<String> watched = {
    'enrollment_snapshots',
    'enrollments',
    'enrollment_dossier_events',
    'enrollment_suspensions',
    'student_documents',
    'student_photos',
    'finance_student_charges',
    'finance_payments',
    'enrollment_reenrollment_cohort',
  };

  Stream<void> of(String enrollmentId, {String? studentId}) {
    late final StreamController<void> controller;
    final subscriptions = <StreamSubscription<Object?>>[];
    void Function()? removeFlush;
    bool touches(Set<String> ids, String? id) =>
        ids.isEmpty || (id != null && ids.contains(id));

    controller = StreamController<void>(
      onListen: () {
        void ping() {
          if (!controller.isClosed) controller.add(null);
        }

        for (final bus in enrollmentBuses) {
          subscriptions.add(
            bus.stream
                .where((ids) => touches(ids, enrollmentId))
                .listen((_) => ping()),
          );
        }
        for (final bus in studentBuses) {
          subscriptions.add(
            bus.stream
                .where((ids) => touches(ids, studentId))
                .listen((_) => ping()),
          );
        }
        final pulls = pullBus;
        if (pulls != null) {
          subscriptions.add(
            pulls.stream
                .where((r) => r.any(watched.contains))
                .listen((_) => ping()),
          );
        }
        removeFlush = engine?.addFlushCompleteListener(ping);
      },
      onCancel: () async {
        removeFlush?.call();
        for (final s in subscriptions) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }
}
