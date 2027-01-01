import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/repositories/fee_schedule_repository.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_request.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';
import 'package:dartz/dartz.dart';

/// La fenêtre d'un frais (FbmEditor) : saisie, contrôles R3, répartition R4,
/// portée R5, suppression R6. L'écriture part EN LIGNE (U3) ; un échec garde
/// la saisie.
class FeeEditorCubit extends Cubit<FeeEditorState> {
  final FeeScheduleRepository _repository;
  final FeeEditorRequest request;

  /// L'id d'un frais créé, choisi une fois : un second essai après une
  /// panne réseau ne crée pas de doublon.
  final String _newId;
  int _nextUid;

  FeeEditorCubit(
    this._repository,
    this.request, {
    required String Function() newId,
  }) : _newId = newId(),
       _nextUid = 1000,
       super(request.initialState());

  void setName(String name) => emit(_edited(state.copyWith(name: name)));

  void setNature(String code) => emit(_edited(state.copyWith(feeCode: code)));

  void setCurrency(String currency) =>
      emit(_edited(state.copyWith(currency: currency)));

  void setTotal(int? cents) => emit(
    _edited(
      cents == null
          ? state.copyWith(clearTotal: true)
          : state.copyWith(totalCents: cents),
    ),
  );

  void setDay(int uid, DateTime day) => _row(uid, (v) => v.copyWith(day: day));

  void setAmount(int uid, int? cents) => _row(
    uid,
    (v) =>
        cents == null ? v.copyWith(clearCents: true) : v.copyWith(cents: cents),
  );

  void addRow() => emit(
    _edited(
      state.copyWith(
        rows: [...state.rows, EditorRow(_nextUid++, const DraftInstallment())],
      ),
    ),
  );

  void removeRow(int uid) {
    if (state.rows.length <= 1) return;
    emit(
      _edited(state.copyWith(rows: [...state.rows.where((r) => r.uid != uid)])),
    );
  }

  /// R4 : inactif tant que le total est vide.
  void splitEqually() {
    final total = state.totalCents;
    if (total == null || total <= 0) return;
    final shares = FeeDraftRules.splitEqually(total, state.rows.length);
    emit(
      _edited(
        state.copyWith(
          rows: [
            for (final (i, r) in state.rows.indexed)
              EditorRow(r.uid, r.value.copyWith(cents: shares[i])),
          ],
          amountsRevision: state.amountsRevision + 1,
        ),
      ),
    );
  }

  void setScope(FeeEditScope scope) => emit(state.copyWith(scope: scope));

  void showCycle(String cycleId) =>
      emit(state.copyWith(pickerCycleId: cycleId));

  /// Le choix des classes garde la sélection d'un cycle à l'autre.
  void toggleLevel(String levelId) {
    final next = {...state.levelIds};
    if (!next.remove(levelId)) next.add(levelId);
    emit(_edited(state.copyWith(levelIds: next)));
  }

  void askDelete() => emit(state.copyWith(confirmingDelete: true));

  void keepFee() => emit(state.copyWith(confirmingDelete: false));

  /// Les niveaux qu'emporte l'écriture : la portée (R5).
  List<String> get targetLevels {
    if (state.mode == FeeEditorMode.create) return [...state.levelIds];
    final level = request.levelId!;
    if (state.mode == FeeEditorMode.edit &&
        state.scope == FeeEditScope.wholeCycle) {
      final cycle = request.data.cycleOfLevel(level);
      return [for (final l in cycle?.levels ?? const []) l.id];
    }
    return [level];
  }

  /// I6 : contrôle (R3), puis enregistre.
  Future<void> save() async {
    if (state.busy) return;
    final year = request.data.year;
    final problem = FeeDraftRules.firstProblem(
      name: state.name,
      totalCents: state.totalCents,
      installments: state.installments,
      levelCount: targetLevels.length,
      yearStart: year.startDate,
      yearEnd: year.endDate,
    );
    if (problem != null) {
      emit(state.copyWith(problem: problem, attempt: state.attempt + 1));
      return;
    }
    emit(
      state.copyWith(
        status: FeeEditorStatus.saving,
        clearProblem: true,
        clearFailure: true,
      ),
    );
    final write = FeeItemWrite(
      id: request.item?.id ?? _newId,
      academicYearId: year.id,
      name: state.name.trim(),
      feeCode: state.feeCode ?? request.item?.feeCode ?? '',
      currency: state.currency,
      levelIds: targetLevels,
      installments: [
        for (final (i, r) in state.rows.indexed)
          FeeInstallmentWrite(
            rank: i + 1,
            day: r.value.day!,
            amountInCents: r.value.cents!,
          ),
      ],
    );
    final result = state.mode == FeeEditorMode.create
        ? await _repository.create(write)
        : await _repository.update(write);
    _settle(result, FeeEditorStatus.saved);
  }

  /// R6 : retire le frais de la classe affichée.
  Future<void> delete() async {
    final item = request.item;
    if (item == null || state.busy) return;
    emit(state.copyWith(status: FeeEditorStatus.deleting, clearFailure: true));
    final result = await _repository.delete(item.id, levelId: request.levelId);
    _settle(result, FeeEditorStatus.deleted);
  }

  void _settle(Either<Failure, FeeWriteOutcome> result, FeeEditorStatus done) {
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: FeeEditorStatus.failed,
          failure: failure,
          attempt: state.attempt + 1,
          confirmingDelete: false,
        ),
      ),
      (outcome) => emit(state.copyWith(status: done, outcome: outcome)),
    );
  }

  void _row(int uid, DraftInstallment Function(DraftInstallment) change) =>
      emit(
        _edited(
          state.copyWith(
            rows: [
              for (final r in state.rows)
                r.uid == uid ? EditorRow(uid, change(r.value)) : r,
            ],
          ),
        ),
      );

  /// Une saisie efface le refus affiché ; un échec serveur passé redevient
  /// une saisie en cours.
  static FeeEditorState _edited(FeeEditorState s) => s.copyWith(
    clearProblem: true,
    status: s.status == FeeEditorStatus.failed
        ? FeeEditorStatus.editing
        : s.status,
  );
}
