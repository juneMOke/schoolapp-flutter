import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/board/distribution_plan.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';

/// Ce que l'écran doit dire, une fois.
sealed class DistributionNotice extends Equatable {
  const DistributionNotice();

  @override
  List<Object?> get props => const [];
}

/// Un geste est enregistré ; [movementId] sert à l'annuler.
class GestureDone extends DistributionNotice {
  final String movementId;
  final MovementKind kind;
  final String levelId;
  final int count;
  final int classCount;

  /// Pour un geste sur un seul élève.
  final String? studentId;
  final String? classroomId;

  const GestureDone({
    required this.movementId,
    required this.kind,
    required this.levelId,
    required this.count,
    this.classCount = 1,
    this.studentId,
    this.classroomId,
  });

  @override
  List<Object?> get props => [
    movementId,
    kind,
    levelId,
    count,
    classCount,
    studentId,
    classroomId,
  ];
}

class GestureUndone extends DistributionNotice {
  final int restored;
  final int kept;

  const GestureUndone({required this.restored, required this.kept});

  @override
  List<Object?> get props => [restored, kept];
}

/// Le geste n'est pas parti : l'app en dit la raison.
class GestureRefused extends DistributionNotice {
  final MovementRefusal refusal;

  const GestureRefused(this.refusal);

  @override
  List<Object?> get props => [refusal];
}

class GestureFailed extends DistributionNotice {
  final Failure failure;

  const GestureFailed(this.failure);

  @override
  List<Object?> get props => [failure];
}

/// Les élèves ont changé pendant qu'un calcul était ouvert : il est refait,
/// ou fermé ([closed]) s'il n'a plus d'objet.
class PlanChanged extends DistributionNotice {
  final bool closed;

  const PlanChanged({this.closed = false});

  @override
  List<Object?> get props => [closed];
}

/// L'élève n'est plus là où l'écran le montrait.
class StudentMovedAway extends DistributionNotice {
  const StudentMovedAway();
}

/// Un élève désactivé ne se place ni ne se transfère.
class StudentSuspended extends DistributionNotice {
  const StudentSuspended();
}

/// Le serveur n'a pas fait ce que l'écran montrait, pour un niveau ou
/// plusieurs.
class ServerVerdicts extends DistributionNotice {
  final List<ServerVerdict> verdicts;

  const ServerVerdicts(this.verdicts);

  @override
  List<Object?> get props => [verdicts];
}

class ServerVerdict extends Equatable {
  final String levelId;

  /// Laissés dans la classe où le serveur les avait.
  final int skipped;

  /// Non placés : leur inscription a été refusée.
  final int enrollmentRefused;
  final String? refusal;

  const ServerVerdict({
    required this.levelId,
    this.skipped = 0,
    this.enrollmentRefused = 0,
    this.refusal,
  });

  /// Deux verdicts d'un même niveau s'additionnent.
  ServerVerdict operator +(ServerVerdict other) => ServerVerdict(
    levelId: levelId,
    skipped: skipped + other.skipped,
    enrollmentRefused: enrollmentRefused + other.enrollmentRefused,
    refusal: refusal,
  );

  @override
  List<Object?> get props => [levelId, skipped, enrollmentRefused, refusal];
}

class ClassDistributionState extends Equatable {
  /// Un geste s'enregistre : aucun autre ne part.
  final bool isBusy;

  /// « Calcul de la répartition… ».
  final bool isComputing;

  /// L'aperçu ou le rééquilibrage à l'écran.
  final DistributionPlan? plan;

  /// Le calcul montré a été refait depuis son ouverture.
  final bool planChanged;

  /// Le rééquilibrage n'a pas pu s'enregistrer : sa fenêtre le dit.
  final DistributionNotice? planFailure;

  final DistributionNotice? notice;

  /// Avance à chaque annonce : la même se redit.
  final int noticeId;

  /// Les élèves qui viennent de bouger, à éclairer.
  final Set<String> moved;

  /// Avance à chaque geste, et à lui seul : l'éclat ne se rejoue pas à
  /// l'annonce suivante.
  final int movedId;

  const ClassDistributionState({
    this.isBusy = false,
    this.isComputing = false,
    this.plan,
    this.planChanged = false,
    this.planFailure,
    this.notice,
    this.noticeId = 0,
    this.moved = const {},
    this.movedId = 0,
  });

  /// [plan] remplacé quand [keepPlan] est faux, `null` compris. Un nouveau
  /// geste ou un autre calcul efface [planFailure].
  ClassDistributionState copyWith({
    bool? isBusy,
    bool? isComputing,
    DistributionPlan? plan,
    bool keepPlan = true,
    bool? planChanged,
    DistributionNotice? planFailure,
    DistributionNotice? notice,
    Set<String>? moved,
  }) => ClassDistributionState(
    isBusy: isBusy ?? this.isBusy,
    isComputing: isComputing ?? this.isComputing,
    plan: keepPlan ? this.plan : plan,
    planChanged: planChanged ?? (keepPlan && this.planChanged),
    planFailure:
        planFailure ?? (keepPlan && isBusy != true ? this.planFailure : null),
    notice: notice ?? this.notice,
    noticeId: notice == null ? noticeId : noticeId + 1,
    moved: moved ?? this.moved,
    movedId: moved == null || moved.isEmpty ? movedId : movedId + 1,
  );

  @override
  List<Object?> get props => [
    isBusy,
    isComputing,
    plan,
    planChanged,
    planFailure,
    notice,
    noticeId,
    moved,
    movedId,
  ];
}
