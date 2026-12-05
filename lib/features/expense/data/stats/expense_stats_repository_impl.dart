import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/academic_year/domain/repositories/academic_year_context_repository.dart';
import 'package:school_app_flutter/features/expense/data/stats/expense_stats_api.dart';
import 'package:school_app_flutter/features/expense/data/stats/expense_stats_wire.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_window.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_stats_repository.dart';

/// Le fil est lu en entités **ici**, jamais dans un BLoC (règle 3). Une
/// réponse illisible devient un échec : un tableau à zéro ferait croire que
/// rien n'a été dépensé.
class ExpenseStatsRepositoryImpl implements ExpenseStatsRepository {
  final ExpenseStatsApi _api;
  final AcademicYearContextRepository _years;

  const ExpenseStatsRepositoryImpl(this._api, this._years);

  @override
  Future<Either<Failure, ExpenseStatsDashboard>> dashboard(
    ExpenseStatsWindow window,
  ) => guardOnline(() async {
    final raw = await _api.dashboard(window.toQueryParameters());
    try {
      return ExpenseStatsWire.dashboard(raw);
    } on TypeError {
      throw const FormatException('Réponse du tableau de bord illisible.');
    }
  });

  @override
  Future<String?> previousAcademicYearId() async {
    try {
      final result = await _years.loadPreviousContext();
      return result.fold((_) => null, (context) => context?.academicYear.id);
    } catch (_) {
      return null;
    }
  }
}
