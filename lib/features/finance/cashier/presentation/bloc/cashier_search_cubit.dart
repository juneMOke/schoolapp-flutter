import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_state.dart';

/// Encaissement v2 ▸ recherche : lit l'année sur la tablette, puis répond à
/// chaque question en mémoire (une frappe ne relit pas la base).
class CashierSearchCubit extends Cubit<CashierSearchState> {
  final CashierRepository _repository;
  final DateTime Function() _schoolToday;
  String? _yearId;

  CashierSearchCubit(
    this._repository, {
    required DateTime Function() schoolToday,
  }) : _schoolToday = schoolToday,
       super(const CashierSearchState());

  /// Lit (ou relit) l'année en gardant la question posée.
  Future<void> load(String academicYearId) async {
    if (isClosed) return;
    _yearId = academicYearId;
    emit(state.copyWith(status: CashierLoadStatus.loading));
    final result = await _repository.load(
      academicYearId,
      schoolToday: _schoolToday(),
    );
    if (isClosed || _yearId != academicYearId) return;
    result.fold(
      (failure) => emit(
        state.copyWith(status: CashierLoadStatus.failure, failure: failure),
      ),
      (snapshot) => emit(
        state.copyWith(
          status: CashierLoadStatus.ready,
          snapshot: snapshot,
          cycles: CashierSearch.cyclesOf(snapshot.students),
          matches: _matches(snapshot, state.query),
        ),
      ),
    );
  }

  Future<void> refresh() async {
    final year = _yearId;
    if (year != null) await load(year);
  }

  /// Applique une question (bandeau, adresse, page) sans relire la base.
  void apply(CashierQuery query) {
    if (query == state.query) return;
    final snapshot = state.snapshot;
    emit(
      state.copyWith(
        query: query,
        matches: snapshot == null ? const [] : _matches(snapshot, query),
      ),
    );
  }

  static List<CashierStudent> _matches(
    CashierSnapshot snapshot,
    CashierQuery query,
  ) => query.showsList
      ? CashierSearch.matching(snapshot.students, query)
      : const [];
}
