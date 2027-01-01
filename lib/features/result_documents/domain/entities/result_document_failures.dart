import 'package:school_app_flutter/core/error/failures.dart';

/// Une génération tourne déjà dans l'école (409 `DOCUMENT_RUNNING`).
/// [runningId] : à suivre ; absent si elle ne nous est pas ouverte.
class ResultDocumentRunningFailure extends Failure {
  final String? runningId;

  const ResultDocumentRunningFailure(this.runningId)
    : super('A document generation is already running');

  @override
  List<Object?> get props => [message, runningId];
}

/// Les fichiers ne sont plus gardés (410 `DOCUMENT_FILES_EXPIRED`).
class ResultDocumentExpiredFailure extends Failure {
  const ResultDocumentExpiredFailure() : super('Document files have expired');
}
