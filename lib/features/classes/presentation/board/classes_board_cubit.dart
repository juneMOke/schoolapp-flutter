import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';

enum ClassesBoardStatus { loading, ready, failure }

/// L'année que la page montre.
class ClassesBoardScope extends Equatable {
  final String academicYearId;

  /// Une année passée se tire du serveur ; l'année courante est sur la
  /// tablette.
  final bool isCurrent;

  /// N'afficher que les classes de l'enseignant connecté.
  final bool ownClassesOnly;

  const ClassesBoardScope({
    required this.academicYearId,
    this.isCurrent = true,
    this.ownClassesOnly = false,
  });

  @override
  List<Object?> get props => [academicYearId, isCurrent, ownClassesOnly];
}

class ClassesBoardState extends Equatable {
  final ClassesBoardStatus status;
  final ClassesBoardScope? scope;
  final ClassesBoard? board;
  final Failure? failure;

  /// Posé quand une année passée vient de la copie gardée, faute de réseau.
  final DateTime? staleSince;

  const ClassesBoardState({
    this.status = ClassesBoardStatus.loading,
    this.scope,
    this.board,
    this.failure,
    this.staleSince,
  });

  @override
  List<Object?> get props => [status, scope, board, failure, staleSince];
}

/// Tient la lecture commune d'un onglet à l'autre, et la relit dès qu'un
/// geste, un tirage ou une désactivation la change.
class ClassesBoardCubit extends Cubit<ClassesBoardState> {
  final ClassesBoardRepository _repository;
  StreamSubscription<void>? _changes;
  bool _reading = false;
  bool _again = false;

  ClassesBoardCubit(this._repository) : super(const ClassesBoardState()) {
    _changes = _repository.changes.listen((_) {
      final scope = state.scope;
      if (scope == null) return;
      unawaited(scope.isCurrent ? refresh() : _rereadPast(scope));
    });
  }

  /// Ouvre une année ; sans effet si elle est déjà à l'écran.
  Future<void> open(ClassesBoardScope scope) async {
    if (scope == state.scope && state.status != ClassesBoardStatus.failure) {
      return;
    }
    emit(ClassesBoardState(scope: scope));
    await refresh();
  }

  /// Relit sans repasser par le chargement. Les annonces qui tombent pendant
  /// une lecture n'en demandent qu'une de plus.
  Future<void> refresh() async {
    if (_reading) {
      _again = true;
      return;
    }
    _reading = true;
    try {
      do {
        _again = false;
        await _read();
      } while (_again && !isClosed);
    } finally {
      _reading = false;
    }
  }

  Future<void> _read() async {
    final scope = state.scope;
    if (scope == null) return;
    final result = scope.isCurrent
        ? await _current(scope)
        : await _past(scope.academicYearId);
    if (isClosed) return;
    // L'année a changé pendant la lecture : celle-ci ne vaut plus.
    if (scope != state.scope) {
      _again = true;
      return;
    }
    emit(
      result.fold(
        (failure) => state.board == null
            ? ClassesBoardState(
                status: ClassesBoardStatus.failure,
                scope: scope,
                failure: failure,
              )
            : state,
        (read) => ClassesBoardState(
          status: ClassesBoardStatus.ready,
          scope: scope,
          board: read.$1,
          staleSince: read.$2,
        ),
      ),
    );
  }

  Future<Either<Failure, (ClassesBoard, DateTime?)>> _current(
    ClassesBoardScope scope,
  ) async {
    final board = await _repository.read(scope.academicYearId);
    if (!scope.ownClassesOnly) return board.map((b) => (b, null));
    final own = await _repository.ownClassroomIds();
    return board.flatMap((b) => own.map((ids) => (b.restrictedTo(ids), null)));
  }

  Future<Either<Failure, (ClassesBoard, DateTime?)>> _past(
    String yearId,
  ) async => (await _repository.readPast(
    yearId,
  )).map((past) => (past.board, past.isFresh ? null : past.fetchedAt));

  /// Une année passée ne se retire pas du serveur à chaque annonce : seuls les
  /// motifs de ses inactifs ont pu arriver depuis.
  Future<void> _rereadPast(ClassesBoardScope scope) async {
    if (state.board == null) return;
    final past = await _repository.rereadPast(scope.academicYearId);
    if (isClosed || scope != state.scope || state.board == null) return;
    past.fold(
      (_) {},
      (read) => emit(
        ClassesBoardState(
          status: ClassesBoardStatus.ready,
          scope: scope,
          board: read.board,
          staleSince: state.staleSince,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
