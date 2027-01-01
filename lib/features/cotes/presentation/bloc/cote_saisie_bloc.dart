import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/repositories/cotes_repository.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_input.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_edit_step.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_replacement.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

/// La source de vérité de l'écran. Tous les événements passent à la file, un à
/// la fois : l'ordre des frappes est garanti, et une relecture de la base ne
/// peut pas doubler une écriture en cours.
class CoteSaisieBloc extends Bloc<CoteSaisieEvent, CoteSaisieState> {
  final CotesRepository _repository;
  final CoteCalculator _calculator;

  /// Une cellule vient d'être posée. Le scope y branche l'enregistrement.
  void Function()? onCellWritten;

  String? _classroomId;
  CoteSaisieOpened? _lastOpened;
  Timer? _highlight;

  /// Les cases en cours de frappe : une relecture de la base ne les efface pas.
  final Map<CoteCellKey, CoteCell> _previews = {};

  CoteSaisieBloc(
    this._repository, {
    CoteCalculator calculator = const CoteCalculator(),
    this.onCellWritten,
  }) : _calculator = calculator,
       super(const CoteSaisieIdle()) {
    on<CoteSaisieEvent>(
      _dispatch,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  String? get classroomId => _classroomId;

  /// Une case reçoit une frappe que rien n'a encore écrite : la cote ne
  /// s'écrit qu'en quittant la case. Écoutable : la garde de sortie de la
  /// page se relit sans rebâtir la grille à chaque frappe.
  final ValueNotifier<bool> uncommittedCell = ValueNotifier(false);

  void _syncUncommitted() => uncommittedCell.value = _previews.isNotEmpty;

  Future<void> _dispatch(
    CoteSaisieEvent event,
    Emitter<CoteSaisieState> emit,
  ) => switch (event) {
    final CoteSaisieOpened e => _onOpened(e, emit),
    CoteSaisieRetried() => _onRetried(emit),
    CoteSaisieClosed() => _onClosed(emit),
    final CoteScopeChanged e => _onScope(e, emit),
    final CoteStudentSelected e => _onSelect(e.studentId, emit),
    final CoteStudentStepped e => _onStep(e, emit),
    final CoteCellTyped e => _onTyped(e, emit),
    final CoteCellCommitted e => _onCommitted(e, emit),
    final CoteCellReverted e => _onReverted(e, emit),
    final CoteStatutToggled e => _onStatut(e, emit),
    final CoteValuesConfirmed e => _onConfirmed(e, emit),
    final CoteReplacementUndone e => _onUndone(e, emit),
    final CoteRejectedDiscarded e => _onDiscarded(e, emit),
    CoteCellsRefreshed() => _onRefreshed(emit),
    CoteHighlightCleared() => _onHighlightCleared(emit),
    final CoteSaisieSettled e => _onSettled(e),
  };

  Future<void> _onOpened(
    CoteSaisieOpened event,
    Emitter<CoteSaisieState> emit,
  ) async {
    _lastOpened = event;
    _classroomId = event.classroomId;
    _previews.clear();
    _syncUncommitted();
    emit(const CoteSaisieLoading());
    final result = await _repository.load(event.classroomId);
    result.fold((failure) => emit(_failureState(failure)), (snapshot) {
      emit(_readyOrEmpty(snapshot, event));
    });
  }

  /// Recharger garde l'élève et la portée à l'écran.
  Future<void> _onRetried(Emitter<CoteSaisieState> emit) {
    final last = _lastOpened;
    if (last == null) return Future.value();
    final s = state;
    return _onOpened(
      s is CoteSaisieReady
          ? CoteSaisieOpened(
              last.classroomId,
              scope: s.scope,
              eleveId: s.currentId,
            )
          : last,
      emit,
    );
  }

  CoteSaisieState _failureState(Failure failure) {
    if (failure is ApiValidationFailure &&
        failure.detailCode == 'GRID_NOT_ASSIGNED') {
      return const CoteSaisieEmpty(CoteEmptyReason.noCourses);
    }
    return CoteSaisieFailure(
      _errorType(failure),
      incidentCode: failure is ApiErrorDetails ? failure.incidentId : null,
    );
  }

  ResultatsErrorType _errorType(Failure failure) => switch (failure) {
    NetworkFailure() => ResultatsErrorType.network,
    NotFoundFailure() => ResultatsErrorType.notFound,
    ValidationFailure() => ResultatsErrorType.validation,
    UnauthorizedFailure() => ResultatsErrorType.forbidden,
    InvalidCredentialsFailure() => ResultatsErrorType.invalidCredentials,
    ServerFailure() => ResultatsErrorType.server,
    StorageFailure() => ResultatsErrorType.storage,
    AuthFailure() => ResultatsErrorType.auth,
    _ => ResultatsErrorType.unknown,
  };

  CoteSaisieState _readyOrEmpty(CoteSnapshot snapshot, CoteSaisieOpened event) {
    final classe = snapshot.classe;
    final cours = classe.allCours;
    if (classe.eleves.isEmpty) {
      return const CoteSaisieEmpty(CoteEmptyReason.noStudents);
    }
    if (cours.isEmpty || classe.periodes.isEmpty) {
      return const CoteSaisieEmpty(CoteEmptyReason.noCourses);
    }
    final eleves = [...classe.eleves]..sort(_compareNames);
    final year = yearColumns(classe);
    final opening = defaultScope(classe, singleColumn: event.singleColumn);
    var scope = event.scope ?? opening;
    var columns = columnsFor(classe, scope);
    if (columns.isEmpty) {
      scope = opening;
      columns = columnsFor(classe, scope);
    }
    final known = eleves.any((e) => e.studentId == event.eleveId);
    final cells = CoteCellTable.of(
      _withoutStaleInvalid(snapshot.cells, year, cours),
    );
    final calcs = _calcAll(eleves, cours, columns, cells);
    return CoteSaisieReady(
      classe: classe,
      cours: cours,
      eleves: eleves,
      cells: cells,
      scope: scope,
      year: year,
      columns: columns,
      currentId: known ? event.eleveId! : eleves.first.studentId,
      calcs: calcs,
      ranking: _calculator.rank(calcs),
      progress: _calculator.progress(calcs.values),
      fromCache: snapshot.fromCache,
    );
  }

  /// Une frappe à corriger sur une colonne close ou un cours arrêté ne se corrigera plus : elle ne
  /// doit pas laisser l'élève incomplet pour toujours.
  List<CoteCell> _withoutStaleInvalid(
    List<CoteCell> cells,
    List<CoteColumn> year,
    List<CoteCours> cours,
  ) {
    final stopped = {
      for (final c in cours)
        if (c.arrete) c.coursId,
    };
    final locked = {
      for (final column in year)
        if (column.isInput && column.locked) column.id,
    };
    return [
      for (final cell in cells)
        if (cell.invalidRaw != null &&
            (locked.contains(cell.key.colonneId) ||
                stopped.contains(cell.key.coursId)))
          _clearedInvalid(cell)
        else
          cell,
    ];
  }

  CoteCell _clearedInvalid(CoteCell cell) {
    unawaited(_repository.clearInvalid(cell.key));
    return cell.withInvalidRaw(null);
  }

  static int _compareNames(CoteEleve a, CoteEleve b) =>
      a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase());

  Map<String, CoteEleveCalc> _calcAll(
    List<CoteEleve> eleves,
    List<CoteCours> cours,
    List<CoteColumn> columns,
    CoteCellTable cells,
  ) => {
    for (final eleve in eleves)
      eleve.studentId: _calculator.calcEleve(
        studentId: eleve.studentId,
        cours: cours,
        columns: columns,
        cells: cells,
      ),
  };

  Future<void> _onClosed(Emitter<CoteSaisieState> emit) async {
    _lastOpened = null;
    _classroomId = null;
    emit(const CoteSaisieIdle());
  }

  Future<void> _onScope(
    CoteScopeChanged event,
    Emitter<CoteSaisieState> emit,
  ) async {
    final s = state;
    if (s is! CoteSaisieReady) return;
    final columns = columnsFor(s.classe, event.scope);
    if (columns.isEmpty) return;
    emit(_recomputed(s, scope: event.scope, columns: columns));
  }

  CoteSaisieReady _recomputed(
    CoteSaisieReady s, {
    CoteScope? scope,
    List<CoteColumn>? columns,
    CoteCellTable? cells,
    Set<CoteCellKey>? changedKeys,
    int? changedNotice,
    int? changedCount,
  }) {
    final nextColumns = columns ?? s.columns;
    final nextCells = cells ?? s.cells;
    final calcs = _calcAll(s.eleves, s.cours, nextColumns, nextCells);
    return s.copyWith(
      scope: scope,
      columns: nextColumns,
      cells: nextCells,
      calcs: calcs,
      ranking: _calculator.rank(calcs),
      progress: _calculator.progress(calcs.values),
      changedKeys: changedKeys,
      changedNotice: changedNotice,
      changedCount: changedCount,
    );
  }

  Future<void> _onSelect(
    String studentId,
    Emitter<CoteSaisieState> emit,
  ) async {
    final s = state;
    if (s is! CoteSaisieReady || !s.calcs.containsKey(studentId)) return;
    emit(s.copyWith(currentId: studentId));
  }

  Future<void> _onStep(
    CoteStudentStepped event,
    Emitter<CoteSaisieState> emit,
  ) async {
    final s = state;
    if (s is! CoteSaisieReady) return;
    final next = s.currentIndex + event.delta;
    if (next < 0 || next >= s.eleves.length) return;
    emit(s.copyWith(currentId: s.eleves[next].studentId));
  }

  /// Le maximum de la cellule, `null` si elle ne se saisit pas.
  int? _maxOf(CoteSaisieReady s, CoteCellKey key) {
    final column = s.year.where((c) => c.isInput && c.id == key.colonneId);
    final course = s.cours.where((c) => c.coursId == key.coursId);
    if (column.isEmpty || course.isEmpty) return null;
    if (course.first.arrete ||
        column.first.locked ||
        !column.first.appliesTo(course.first)) {
      return null;
    }
    return column.first.maxFor(course.first);
  }

  Future<void> _onTyped(
    CoteCellTyped event,
    Emitter<CoteSaisieState> emit,
  ) async {
    final s = state;
    if (s is! CoteSaisieReady) return;
    final max = _maxOf(s, event.key);
    if (max == null) return;
    final step = nextCoteEdit(
      _repository,
      event.base,
      parseCoteInput(event.raw, max),
      event.raw,
    );
    final preview = step?.cell ?? event.base;
    _previews[event.key] = preview;
    _syncUncommitted();
    emit(_withCell(s, preview, event.key.studentId));
  }

  Future<void> _onCommitted(
    CoteCellCommitted event,
    Emitter<CoteSaisieState> emit,
  ) async {
    _previews.remove(event.key);
    _syncUncommitted();
    final s = state;
    final classroomId = _classroomId;
    if (s is! CoteSaisieReady || classroomId == null) return;
    final max = _maxOf(s, event.key);
    if (max == null) return;
    final step = nextCoteEdit(
      _repository,
      event.base,
      parseCoteInput(event.raw, max),
      event.raw,
    );
    if (step == null) {
      emit(_withCell(s, event.base, event.key.studentId));
      return;
    }
    await _apply(s, step, event.base, classroomId, emit);
  }

  /// Montre [step], l'écrit, et revient à [base] si l'appareil refuse. Changer
  /// une cote déjà posée se signale : « Annuler » la rend.
  Future<bool> _apply(
    CoteSaisieReady s,
    CoteEditStep step,
    CoteCell base,
    String classroomId,
    Emitter<CoteSaisieState> emit, {
    bool announce = true,
  }) async {
    final studentId = base.key.studentId;
    emit(_withCell(s, step.cell, studentId));
    final result = await step.write(classroomId);
    final current = state;
    if (result.isLeft()) {
      if (current is CoteSaisieReady) {
        emit(
          _withCell(
            current,
            base,
            studentId,
          ).copyWith(storageFailures: current.storageFailures + 1),
        );
      }
      return false;
    }
    if (!step.sends) return true;
    onCellWritten?.call();
    final replaced =
        announce && base.hasOwnEntry && !base.isRejected && !base.isInvalid;
    if (replaced && current is CoteSaisieReady) {
      emit(
        current.copyWith(
          replacement: CoteReplacement(
            before: base,
            after: step.cell,
            sequence: (current.replacement?.sequence ?? 0) + 1,
          ),
        ),
      );
    }
    return true;
  }

  CoteCell _cellOf(CoteSaisieReady s, CoteCellKey key) =>
      s.cells.cell(key.studentId, key.coursId, key.colonneId) ??
      CoteCell(key: key);

  Future<void> _onStatut(
    CoteStatutToggled event,
    Emitter<CoteSaisieState> emit,
  ) async {
    _previews.remove(event.key);
    _syncUncommitted();
    final s = state;
    final classroomId = _classroomId;
    if (s is! CoteSaisieReady || classroomId == null) return;
    if (_maxOf(s, event.key) == null) return;
    final base = event.base ?? _cellOf(s, event.key);
    final step = toggleCoteStatut(_repository, base, event.statut);
    await _apply(s, step, base, classroomId, emit);
  }

  Future<void> _onConfirmed(
    CoteValuesConfirmed event,
    Emitter<CoteSaisieState> emit,
  ) async {
    final classroomId = _classroomId;
    for (final key in event.keys) {
      final s = state;
      if (s is! CoteSaisieReady || classroomId == null) return;
      final cell = _cellOf(s, key);
      if (_maxOf(s, key) == null || cell.ownValue == null || cell.isVerified) {
        continue;
      }
      final step = CoteEditStep(
        cell: cell.confirmed(),
        sends: true,
        write: (id) => _repository.confirmValue(classroomId: id, key: key),
      );
      await _apply(s, step, cell, classroomId, emit, announce: false);
    }
  }

  Future<void> _onUndone(
    CoteReplacementUndone event,
    Emitter<CoteSaisieState> emit,
  ) async {
    final s = state;
    final classroomId = _classroomId;
    final replacement = event.replacement;
    if (s is! CoteSaisieReady || classroomId == null) return;
    if (_maxOf(s, replacement.key) == null) return;
    final cell = _cellOf(s, replacement.key);
    // Une frappe en cours dans cette case, ou une écriture depuis : on n'y
    // touche plus.
    if (_previews.containsKey(cell.key) || !replacement.stillIn(cell)) return;
    final step = restoreCoteEntry(_repository, replacement.before);
    await _apply(s, step, cell, classroomId, emit, announce: false);
  }

  Future<void> _onReverted(
    CoteCellReverted event,
    Emitter<CoteSaisieState> emit,
  ) async {
    _previews.remove(event.base.key);
    _syncUncommitted();
    final s = state;
    if (s is CoteSaisieReady) {
      emit(_withCell(s, event.base, event.base.key.studentId));
    }
  }

  CoteSaisieReady _withCell(
    CoteSaisieReady s,
    CoteCell cell,
    String studentId,
  ) {
    final cells = s.cells.withCell(cell);
    final calcs = {
      ...s.calcs,
      studentId: _calculator.calcEleve(
        studentId: studentId,
        cours: s.cours,
        columns: s.columns,
        cells: cells,
      ),
    };
    return s.copyWith(
      cells: cells,
      calcs: calcs,
      ranking: _calculator.rank(calcs),
      progress: _calculator.progress(calcs.values),
    );
  }

  Future<void> _onDiscarded(
    CoteRejectedDiscarded event,
    Emitter<CoteSaisieState> emit,
  ) async {
    final s = state;
    if (s is! CoteSaisieReady) return;
    final result = await _repository.discardRejected(event.key);
    if (result.isRight()) await _onRefreshed(emit);
  }

  Future<void> _onRefreshed(Emitter<CoteSaisieState> emit) async {
    final classroomId = _classroomId;
    final s = state;
    if (s is! CoteSaisieReady || classroomId == null) return;
    final cells = await _repository.readCells(classroomId);
    // Pas `Ready` ici (un chargement) : les signalements attendent le prochain
    // passage, ils ne se consomment pas dans le vide.
    final superseded = await _repository.takeSuperseded(classroomId);
    final changed = superseded.getOrElse(() => const <CoteCellKey>[]);
    cells.fold((_) {}, (list) {
      final current = state;
      if (current is! CoteSaisieReady) return;
      emit(
        _recomputed(
          current,
          cells: _previews.values.fold<CoteCellTable>(
            CoteCellTable.of(list),
            (table, preview) => table.withCell(preview),
          ),
          changedKeys: changed.isEmpty ? null : changed.toSet(),
          changedNotice: changed.isEmpty ? null : current.changedNotice + 1,
          changedCount: changed.isEmpty ? null : changed.length,
        ),
      );
    });
    if (changed.isNotEmpty && !isClosed) {
      _highlight?.cancel();
      _highlight = Timer(AppMotion.changedCellHighlight, () {
        if (!isClosed) add(const CoteHighlightCleared());
      });
    }
  }

  Future<void> _onHighlightCleared(Emitter<CoteSaisieState> emit) async {
    final s = state;
    if (s is CoteSaisieReady) emit(s.copyWith(changedKeys: const {}));
  }

  /// Les bornes posées par [settled] et pas encore atteintes.
  final Set<Completer<void>> _barriers = {};

  /// Se complète quand les événements reçus jusqu'ici sont traités : une
  /// case quittée juste avant est alors écrite dans la file de l'appareil.
  /// La fermeture du bloc complète aussi l'attente — une sortie ne reste
  /// jamais suspendue.
  Future<void> settled() {
    if (isClosed) return Future<void>.value();
    final done = Completer<void>();
    _barriers.add(done);
    add(CoteSaisieSettled(done));
    return done.future;
  }

  Future<void> _onSettled(CoteSaisieSettled event) async {
    if (_barriers.remove(event.done)) event.done.complete();
  }

  @override
  Future<void> close() {
    for (final done in _barriers) {
      done.complete();
    }
    _barriers.clear();
    _highlight?.cancel();
    uncommittedCell.dispose();
    return super.close();
  }
}
