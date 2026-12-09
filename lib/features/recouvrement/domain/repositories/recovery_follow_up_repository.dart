import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';

/// Une marque et son état, jugé sur les créances de l'élève au jour de
/// l'école.
class RecoveryMarkView extends Equatable {
  final RecoveryMark mark;
  final RecoveryMarkState state;

  const RecoveryMarkView(this.mark, this.state);

  @override
  List<Object?> get props => [mark, state];
}

/// Le suivi d'une année sur ce poste : la marque de chaque élève qui en a
/// une, et sa promesse vivante.
class RecoveryFollowUpBook extends Equatable {
  /// Par élève.
  final Map<String, RecoveryMarkView> marks;

  /// La promesse **vivante** de chaque élève qui en a une, par élève.
  final Map<String, PaymentPromise> promises;

  const RecoveryFollowUpBook({this.marks = const {}, this.promises = const {}});

  static const RecoveryFollowUpBook empty = RecoveryFollowUpBook();

  /// Les élèves dont la marque compte encore (active, ou suspendue par une
  /// promesse).
  Set<String> get standingMarks => {
    for (final e in marks.entries)
      if (e.value.state.standing) e.key,
  };

  RecoveryMarkState? stateOf(String studentId) => marks[studentId]?.state;

  @override
  List<Object?> get props => [marks, promises];
}

/// Le jour promis est passé, au jour de l'école : une promesse ne se crée
/// pas pour hier (`PROMISED_FOR_IN_PAST`, même garde que le serveur).
class PromisedForInPastFailure extends ValidationFailure {
  const PromisedForInPastFailure() : super('PROMISED_FOR_IN_PAST');
}

/// Une levée sans motif (1 à 200 caractères, `REASON_REQUIRED`).
class LiftReasonRequiredFailure extends ValidationFailure {
  const LiftReasonRequiredFailure() : super('REASON_REQUIRED');
}

/// Le suivi du recouvrement : marques « à renvoyer » et promesses de
/// paiement (Recouvrement v3, § 2). Lecture locale, écriture par l'outbox.
abstract class RecoveryFollowUpRepository {
  /// Les élèves dont le suivi vient de changer ; un ensemble vide dit « tout
  /// peut avoir changé ».
  Stream<Set<String>> get changes;

  Future<Either<Failure, RecoveryFollowUpBook>> load(String academicYearId);

  /// Marque « à renvoyer » [studentIds] sous [question] — remplace la
  /// question d'une marque existante, et efface sa levée.
  Future<Either<Failure, Unit>> mark(
    Iterable<String> studentIds, {
    required String academicYearId,
    required RecoveryMarkQuestion question,
  });

  /// Lève la marque de [studentIds], avec un motif (1 à 200 caractères).
  Future<Either<Failure, Unit>> lift(
    Iterable<String> studentIds, {
    required String academicYearId,
    required String reason,
  });

  /// Pose ou modifie la promesse vivante de l'élève : la même promesse si
  /// elle existe, une nouvelle sinon.
  Future<Either<Failure, Unit>> promise({
    required String studentId,
    required String academicYearId,
    required DateTime promisedFor,
    Money? amount,
    String? note,
  });

  /// Annule la promesse vivante de l'élève ; sans effet s'il n'en a pas.
  Future<Either<Failure, Unit>> cancelPromise({
    required String studentId,
    required String academicYearId,
    String? reason,
  });
}
