import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_follow_up_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

/// Ce que le suivi a donné, pour le message qui suit le geste.
enum RecoveryFollowUpGesture { marked, lifted, promised, promiseCancelled }

class RecoveryFollowUpState extends Equatable {
  final String? academicYearId;
  final RecoveryFollowUpBook book;

  /// La règle que l'école présélectionne (§ 1.5) : celle d'une marque posée
  /// depuis une vue qui n'en dit pas.
  final RecoveryRuleKind? schoolRule;

  /// Le dernier geste réussi, et combien d'élèves il a touchés : le
  /// message de confirmation le lit une fois.
  final RecoveryFollowUpGesture? done;
  final int doneCount;

  /// Le dernier échec (lecture ou geste).
  final Failure? failure;

  /// Incrémenté à chaque geste ou échec : deux gestes identiques de suite
  /// se distinguent.
  final int revision;

  const RecoveryFollowUpState({
    this.academicYearId,
    this.book = RecoveryFollowUpBook.empty,
    this.schoolRule,
    this.done,
    this.doneCount = 0,
    this.failure,
    this.revision = 0,
  });

  RecoveryMarkState? markOf(String studentId) => book.stateOf(studentId);

  /// La marque de l'élève compte encore (active ou suspendue).
  bool isMarked(String studentId) => markOf(studentId)?.standing ?? false;

  PaymentPromise? promiseOf(String studentId) => book.promises[studentId];

  @override
  List<Object?> get props => [
    academicYearId,
    book,
    schoolRule,
    done,
    doneCount,
    failure,
    revision,
  ];
}

/// Les marques « à renvoyer » et les promesses de paiement de l'année, sur
/// ce poste (Recouvrement v3, § 2). Se relit à chaque changement annoncé :
/// geste local, accusé, refus, descente d'un flux.
class RecoveryFollowUpCubit extends Cubit<RecoveryFollowUpState> {
  final RecoveryFollowUpRepository _repository;
  final RecoverySettingsReader? _settings;
  StreamSubscription<Set<String>>? _changes;
  RecoveryRuleKind? _schoolRule;

  RecoveryFollowUpCubit(this._repository, {RecoverySettingsReader? settings})
    : _settings = settings,
      super(const RecoveryFollowUpState());

  Future<void> load(String academicYearId) async {
    _changes ??= _repository.changes.listen((_) {
      final year = state.academicYearId;
      if (year != null) unawaited(_read(year));
    });
    final settings = _settings;
    if (settings != null) {
      try {
        _schoolRule = await settings.defaultRecoveryRule();
      } catch (_) {
        // Sans réglage lisible, la marque garde le défaut du module.
      }
    }
    await _read(academicYearId);
  }

  Future<void> _read(String academicYearId) async {
    final result = await _repository.load(academicYearId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(_next(failure: failure, year: academicYearId)),
      (book) => emit(
        RecoveryFollowUpState(
          academicYearId: academicYearId,
          book: book,
          schoolRule: _schoolRule,
          done: state.done,
          doneCount: state.doneCount,
          revision: state.revision,
        ),
      ),
    );
  }

  Future<bool> mark(
    Iterable<String> studentIds, {
    required RecoveryMarkQuestion question,
  }) => _gesture(
    RecoveryFollowUpGesture.marked,
    studentIds.length,
    (year) =>
        _repository.mark(studentIds, academicYearId: year, question: question),
  );

  Future<bool> lift(Iterable<String> studentIds, {required String reason}) =>
      _gesture(
        RecoveryFollowUpGesture.lifted,
        studentIds.length,
        (year) =>
            _repository.lift(studentIds, academicYearId: year, reason: reason),
      );

  Future<bool> promise({
    required String studentId,
    required DateTime promisedFor,
    Money? amount,
    String? note,
  }) => _gesture(
    RecoveryFollowUpGesture.promised,
    1,
    (year) => _repository.promise(
      studentId: studentId,
      academicYearId: year,
      promisedFor: promisedFor,
      amount: amount,
      note: note,
    ),
  );

  Future<bool> cancelPromise({required String studentId, String? reason}) =>
      _gesture(
        RecoveryFollowUpGesture.promiseCancelled,
        1,
        (year) => _repository.cancelPromise(
          studentId: studentId,
          academicYearId: year,
          reason: reason,
        ),
      );

  Future<bool> _gesture(
    RecoveryFollowUpGesture gesture,
    int count,
    Future<Either<Failure, Unit>> Function(String year) run,
  ) async {
    final year = state.academicYearId;
    if (year == null || count == 0) return false;
    final result = await run(year);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(_next(failure: failure, year: year));
        return false;
      },
      (_) {
        emit(
          RecoveryFollowUpState(
            academicYearId: year,
            book: state.book,
            schoolRule: _schoolRule,
            done: gesture,
            doneCount: count,
            revision: state.revision + 1,
          ),
        );
        return true;
      },
    );
  }

  RecoveryFollowUpState _next({
    required Failure failure,
    required String year,
  }) => RecoveryFollowUpState(
    academicYearId: year,
    book: state.book,
    failure: failure,
    revision: state.revision + 1,
  );

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
