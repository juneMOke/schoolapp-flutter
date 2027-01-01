import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_query.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/cashier_search.dart';

enum CashierLoadStatus { initial, loading, ready, failure }

/// L'Encaissement v2, page de recherche : la photo de l'année et la question
/// posée, avec ce qui s'en déduit (cycles, élèves trouvés).
class CashierSearchState extends Equatable {
  final CashierLoadStatus status;
  final CashierSnapshot? snapshot;
  final CashierQuery query;
  final List<CashierCycle> cycles;

  /// Tous les élèves qui répondent à [query], triés ; la page affichée en
  /// est une tranche (`CashierSearch.pageOf`).
  final List<CashierStudent> matches;

  /// L'échec de la dernière lecture (zone d'erreur, règle n° 10).
  final Failure? failure;

  const CashierSearchState({
    this.status = CashierLoadStatus.initial,
    this.snapshot,
    this.query = const CashierQuery(),
    this.cycles = const [],
    this.matches = const [],
    this.failure,
  });

  List<CashierStudent> get page => CashierSearch.pageOf(matches, query);

  /// Le premier chargement : rien encore à montrer.
  bool get isFirstLoad =>
      snapshot == null && status != CashierLoadStatus.failure;

  CashierCycle? get cycle {
    for (final c in cycles) {
      if (c.id == query.cycleId) return c;
    }
    return null;
  }

  CashierLevel? get level {
    for (final c in cycles) {
      for (final l in c.levels) {
        if (l.id == query.levelId) return l;
      }
    }
    return null;
  }

  CashierSearchState copyWith({
    CashierLoadStatus? status,
    CashierSnapshot? snapshot,
    CashierQuery? query,
    List<CashierCycle>? cycles,
    List<CashierStudent>? matches,
    Failure? failure,
  }) => CashierSearchState(
    status: status ?? this.status,
    snapshot: snapshot ?? this.snapshot,
    query: query ?? this.query,
    cycles: cycles ?? this.cycles,
    matches: matches ?? this.matches,
    failure: status == null ? this.failure : failure,
  );

  @override
  List<Object?> get props => [
    status,
    snapshot,
    query,
    cycles,
    matches,
    failure,
  ];
}
