import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/classes/domain/board/distribution_plan.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_state.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/verdict_digest.dart';

export 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_state.dart';

/// Les gestes de la page Répartition.
///
/// Avant chaque écriture, le niveau est relu : un calcul fait sur une lecture
/// dépassée ne s'enregistre pas, il est refait et l'écran le dit.
class ClassDistributionCubit extends Cubit<ClassDistributionState> {
  final ClassesBoardRepository _board;
  final ClassroomMovementRepository _movements;
  late final StreamSubscription<MovementVerdict> _verdicts;
  Future<void>? _inFlight;
  final _digest = VerdictDigest();
  Timer? _glow;
  int _computation = 0;

  /// Le geste en cours enregistre le calcul montré.
  bool _applying = false;

  /// La lecture arrivée pendant un geste, à suivre dès qu'il finit.
  ({BoardLevel? level})? _missed;

  ClassDistributionCubit({
    required ClassesBoardRepository board,
    required ClassroomMovementRepository movements,
    required Stream<MovementVerdict> verdicts,
  }) : _board = board,
       _movements = movements,
       super(const ClassDistributionState()) {
    _verdicts = verdicts.listen(
      (v) => _say(
        ServerVerdicts(
          _digest.add(
            ServerVerdict(
              levelId: v.schoolLevelId,
              skipped: v.skipped,
              enrollmentRefused: v.enrollmentRefused,
              refusal: v.refusal,
            ),
          ),
        ),
      ),
    );
  }

  /// « Voir l'aperçu » : [level] rend le niveau tel que l'écran le montre à
  /// la fin de l'attente.
  Future<void> preview(
    BoardLevel? Function() level, {
    Duration wait = AppMotion.spinnerCycle,
  }) async {
    if (state.isBusy || state.isComputing) return;
    final run = ++_computation;
    emit(state.copyWith(isComputing: true, keepPlan: false));
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    if (isClosed || run != _computation) return;
    final current = level();
    emit(
      state.copyWith(
        isComputing: false,
        keepPlan: false,
        plan: current == null
            ? null
            : DistributionPlan.of(current, MovementKind.distribution),
      ),
    );
  }

  /// Le rééquilibrage de [level], à montrer avant de l'appliquer.
  void openRebalance(BoardLevel level) => emit(
    state.copyWith(
      keepPlan: false,
      plan: DistributionPlan.of(level, MovementKind.rebalance),
    ),
  );

  /// Abandonne le calcul montré, ou celui en cours.
  void closePlan() {
    _computation++;
    if (isClosed || (state.plan == null && !state.isComputing)) return;
    emit(state.copyWith(isComputing: false, keepPlan: false));
  }

  /// La lecture a changé : le calcul montré suit.
  void follow(BoardLevel? level) {
    final plan = state.plan;
    if (plan == null) return;
    if (state.isBusy) {
      _missed = (level: level);
      return;
    }
    _refreshPlan(plan, level);
  }

  /// L'éclat est passé, ou le niveau ouvert a changé.
  void forgetMoved() {
    if (!isClosed && state.moved.isNotEmpty) {
      emit(state.copyWith(moved: const {}));
    }
  }

  /// Vrai si le calcul montré tient toujours.
  bool _refreshPlan(DistributionPlan plan, BoardLevel? level) {
    final next = level == null || level.id != plan.levelId
        ? null
        : plan.on(level);
    if (next == plan) return true;
    emit(
      state.copyWith(
        keepPlan: false,
        plan: next,
        planChanged: next != null,
        notice: PlanChanged(closed: next == null),
      ),
    );
    return false;
  }

  /// Enregistre le calcul montré, tel quel.
  Future<bool> applyPlan({
    required String yearId,
    required MovementAuthor author,
  }) => _guarded(() async {
    final plan = state.plan;
    if (plan == null || plan.lines.isEmpty) return false;
    _applying = true;
    final fresh = await _level(yearId, plan.levelId);
    if (isClosed) return false;
    return fresh.fold(_fail, (level) async {
      // Fermé, ou recalculé, pendant la relecture : rien ne part.
      if (state.plan != plan || !_refreshPlan(plan, level)) return false;
      return _record(yearId, plan, author);
    });
  });

  /// « Placer automatiquement » : chacun vers la meilleure classe.
  Future<bool> placeAll({
    required String yearId,
    required String levelId,
    required MovementAuthor author,
  }) => _guarded(() async {
    final fresh = await _level(yearId, levelId);
    if (isClosed) return false;
    return fresh.fold(_fail, (level) async {
      final plan = level == null
          ? null
          : DistributionPlan.of(level, MovementKind.autoPlacement);
      if (plan == null) {
        _say(const StudentMovedAway());
        return false;
      }
      return _record(yearId, plan, author);
    });
  });

  /// Place ou transfère un élève de [from] (nul : à placer) vers [to].
  Future<bool> move({
    required String yearId,
    required String levelId,
    required String studentId,
    required String? from,
    required String to,
    required MovementAuthor author,
  }) => _guarded(() async {
    if (from == to) return false;
    final fresh = await _level(yearId, levelId);
    if (isClosed) return false;
    return fresh.fold(_fail, (level) async {
      final found = level?.find(studentId);
      if (found == null ||
          found.$2?.id != from ||
          level?.classroom(to) == null) {
        _say(const StudentMovedAway());
        return false;
      }
      if (found.$1.isSuspended) {
        _say(const StudentSuspended());
        return false;
      }
      final kind = from == null
          ? MovementKind.placement
          : MovementKind.transfer;
      return _save(
        yearId: yearId,
        levelId: levelId,
        kind: kind,
        lines: [MovementLine(studentId: studentId, from: from, to: to)],
        author: author,
        done: (id) => GestureDone(
          movementId: id,
          kind: kind,
          levelId: levelId,
          count: 1,
          studentId: studentId,
          classroomId: to,
        ),
      );
    });
  });

  /// Annule [movementId]. Attend le geste en cours au lieu de se perdre ; le
  /// message survit à la page, son « Annuler » écrit encore après elle. Rend
  /// alors ce que la page fermée ne peut plus dire.
  Future<DistributionNotice?> undo(
    String movementId, {
    required MovementAuthor author,
  }) async {
    while (_inFlight != null) {
      await _inFlight;
    }
    if (isClosed) {
      return _undone(await _movements.undo(movementId, author: author));
    }
    DistributionNotice? untold;
    await _guarded(() async {
      final result = await _movements.undo(movementId, author: author);
      final notice = _undone(result);
      isClosed ? untold = notice : _say(notice);
      return result.isRight();
    });
    return untold;
  }

  DistributionNotice _undone(Either<Failure, MovementUndone> result) =>
      result.fold(
        _failure,
        (undone) => GestureUndone(restored: undone.restored, kept: undone.kept),
      );

  Future<bool> _record(
    String yearId,
    DistributionPlan plan,
    MovementAuthor author,
  ) => _save(
    yearId: yearId,
    levelId: plan.levelId,
    kind: plan.kind,
    lines: plan.lines,
    author: author,
    done: (id) => GestureDone(
      movementId: id,
      kind: plan.kind,
      levelId: plan.levelId,
      count: plan.lines.length,
      classCount: plan.classCount,
    ),
  );

  Future<bool> _save({
    required String yearId,
    required String levelId,
    required MovementKind kind,
    required List<MovementLine> lines,
    required MovementAuthor author,
    required GestureDone Function(String id) done,
  }) async {
    final result = await _movements.record(
      academicYearId: yearId,
      schoolLevelId: levelId,
      kind: kind,
      lines: lines,
      author: author,
    );
    if (isClosed) return result.isRight();
    return result.fold(_fail, (id) {
      emit(
        state.copyWith(
          keepPlan: false,
          moved: {for (final l in lines) l.studentId},
          notice: done(id),
        ),
      );
      // Assez pour que la carte arrive et s'éclaire, pas plus : montée plus
      // tard par une recherche, elle ne se rallume pas.
      _glow?.cancel();
      _glow = Timer(AppMotion.treasuryCardGlow * 2, forgetMoved);
      return true;
    });
  }

  Future<Either<Failure, BoardLevel?>> _level(
    String yearId,
    String levelId,
  ) async => (await _board.read(yearId)).map((board) => board.level(levelId));

  /// Un seul geste à la fois : le second appui ne part pas.
  Future<bool> _guarded(Future<bool> Function() gesture) async {
    if (_inFlight != null || isClosed) return false;
    final done = Completer<void>();
    _inFlight = done.future;
    emit(state.copyWith(isBusy: true));
    try {
      return await gesture();
    } finally {
      _inFlight = null;
      _applying = false;
      done.complete();
      if (!isClosed) {
        emit(state.copyWith(isBusy: false));
        final missed = _missed;
        _missed = null;
        if (missed != null) follow(missed.level);
      }
    }
  }

  bool _fail(Failure failure) {
    final notice = _failure(failure);
    // Derrière la fenêtre du rééquilibrage, un message ne se verrait pas.
    if (_applying && state.plan?.kind == MovementKind.rebalance) {
      emit(state.copyWith(planFailure: notice));
    } else {
      _say(notice);
    }
    return false;
  }

  static DistributionNotice _failure(Failure failure) =>
      failure is MovementRefusedFailure
      ? GestureRefused(failure.refusal)
      : GestureFailed(failure);

  void _say(DistributionNotice notice) {
    if (!isClosed) emit(state.copyWith(notice: notice));
  }

  @override
  Future<void> close() async {
    _digest.dispose();
    _glow?.cancel();
    // Fermé d'abord : un « Annuler » touché aussitôt doit le voir.
    final heard = _verdicts.cancel();
    await super.close();
    await heard;
  }
}
