import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/repositories/fee_schedule_repository.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';

/// L'écran Frais et échéances : le barème de l'année lu sur la tablette, la
/// vue, le cycle et la classe choisis (dans l'adresse, Q2), le filtre de
/// l'échéancier et l'élément mis en avant.
class FinFeesCubit extends Cubit<FinFeesState> {
  final FeeScheduleRepository _repository;
  final DateTime Function() _now;
  AcademicYearContext? _context;
  int _seq = 0;

  FinFeesCubit(this._repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const FinFeesState());

  /// Le jour de l'école (Kinshasa) : « échu », « prochaine échéance ».
  DateTime get today => SchoolTime.today(_now());

  /// Lit le barème de [context] ; garde la vue, le cycle et la classe.
  Future<void> load(AcademicYearContext context) async {
    _context = context;
    if (state.data == null) {
      emit(state.copyWith(status: FinFeesStatus.loading, clearFailure: true));
    }
    final result = await _repository.load(context);
    if (isClosed) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(status: FinFeesStatus.failure, failure: failure)),
      (data) => emit(
        _placed(
          state.copyWith(
            status: FinFeesStatus.ready,
            data: data,
            clearFailure: true,
          ),
          data,
        ),
      ),
    );
  }

  /// Relit (F5, fin de synchro, après une écriture).
  Future<void> refresh() async {
    final context = _context;
    if (context != null) await load(context);
  }

  /// L'adresse (Q2) : vue, cycle, classe ; une valeur inconnue est ignorée.
  void applyAddress({FinFeesView? view, String? cycleId, String? levelId}) {
    final next = state.copyWith(view: view, cycleId: cycleId, levelId: levelId);
    final data = state.data;
    emit(data == null ? next : _placed(next, data));
  }

  void setView(FinFeesView view) => emit(state.copyWith(view: view));

  /// Changer de cycle prend sa première classe.
  void selectCycle(String cycleId) {
    final data = state.data;
    if (data == null) return;
    final cycle = data.cycles.where((c) => c.group.id == cycleId).firstOrNull;
    if (cycle == null) return;
    emit(
      state.copyWith(
        cycleId: cycleId,
        clearLevel: true,
        levelId: cycle.levels.firstOrNull?.id,
      ),
    );
  }

  void selectLevel(String levelId) {
    final data = state.data;
    final cycle = data?.cycleOfLevel(levelId);
    if (cycle == null) return;
    emit(state.copyWith(cycleId: cycle.group.id, levelId: levelId));
  }

  /// Une classe de la comparaison ou de la grille : la vue par classe.
  void openLevel(String levelId) {
    selectLevel(levelId);
    emit(state.copyWith(view: FinFeesView.byClass));
  }

  void setFilter(ScheduleFilter filter) => emit(state.copyWith(filter: filter));

  void toggleCollapsed(String feeItemId) {
    final next = {...state.collapsed};
    if (!next.remove(feeItemId)) next.add(feeItemId);
    emit(state.copyWith(collapsed: next));
  }

  /// Met en avant un frais (ou une de ses échéances) : il se déplie, la page
  /// y défile et il reçoit le halo (M3, I2, I8).
  void highlight(String feeItemId, {int? rank}) {
    final open = {...state.collapsed}..remove(feeItemId);
    emit(
      state.copyWith(
        collapsed: open,
        highlight: FinFeesHighlight(feeItemId, rank, ++_seq),
      ),
    );
  }

  /// La pièce BC de la classe affichée, ou BG de l'école (R9) : composées
  /// par le serveur (règle 14), en ligne.
  Future<Either<Failure, PrintableDocument>>? printable() {
    final data = state.data;
    if (data == null) return null;
    final yearId = data.year.id;
    if (state.view == FinFeesView.grid) return _repository.schoolGrid(yearId);
    final level = state.levelId;
    if (level == null) return null;
    return _repository.classSheet(academicYearId: yearId, levelId: level);
  }

  /// Une classe et un cycle qui existent ; sinon la première classe.
  static FinFeesState _placed(FinFeesState s, FeeScheduleData data) {
    if (data.cycles.isEmpty) return s;
    final levelCycle = s.levelId == null ? null : data.cycleOfLevel(s.levelId!);
    if (levelCycle != null) {
      return s.copyWith(cycleId: levelCycle.group.id);
    }
    final cycle =
        data.cycles.where((c) => c.group.id == s.cycleId).firstOrNull ??
        data.cycles.firstWhere(
          (c) => c.levels.isNotEmpty,
          orElse: () => data.cycles.first,
        );
    return s.copyWith(
      cycleId: cycle.group.id,
      clearLevel: true,
      levelId: cycle.levels.firstOrNull?.id,
    );
  }
}
