import 'package:school_app_flutter/features/classes/data/board/classes_past_year_source.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_years.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_past_years_reader.dart';

class ClassDashYearsImpl implements ClassDashYears {
  final RecoveryPastYearsReader _years;
  final ClassesPastYearSource _kept;
  final ClassesBoardRepository _boards;

  const ClassDashYearsImpl({
    required RecoveryPastYearsReader years,
    required ClassesPastYearSource kept,
    required ClassesBoardRepository boards,
  }) : _years = years,
       _kept = kept,
       _boards = boards;

  @override
  Future<List<ClassDashYear>> pastYears(String currentYearId) async {
    try {
      return [
        for (final year in await _years.pastAcademicYears(currentYearId))
          ClassDashYear(id: year.id, name: year.name),
      ];
    } catch (_) {
      // Sans la liste, la page garde l'année en cours.
      return const [];
    }
  }

  /// La copie gardée d'abord : une année passée ne change plus, inutile de la
  /// retirer du serveur à chaque ouverture.
  @override
  Future<int?> studentsOf(String yearId) async {
    final board = await _keptBoard(yearId) ?? await _pulledBoard(yearId);
    if (board == null) return null;
    final figures = ClassDashFigures.of(board);
    return figures.classCount == 0 ? null : figures.load.total;
  }

  Future<ClassesBoard?> _keptBoard(String yearId) async {
    try {
      return (await _kept.read(yearId))?.$1;
    } catch (_) {
      return null;
    }
  }

  Future<ClassesBoard?> _pulledBoard(String yearId) async {
    final past = await _boards.readPast(yearId);
    return past.fold((_) => null, (p) => p.board);
  }
}
