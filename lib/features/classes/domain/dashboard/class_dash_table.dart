import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';

/// Les quatre colonnes qui se trient. [split] range par part de filles.
enum ClassDashSort { name, load, split, inactive }

/// La question posée au détail des classes.
class ClassDashQuestion extends Equatable {
  /// `null` : tous les cycles.
  final String? cycleKey;
  final String search;
  final ClassDashSort sort;
  final bool ascending;

  /// À partir de 1.
  final int page;
  final int size;

  const ClassDashQuestion({
    this.cycleKey,
    this.search = '',
    this.sort = ClassDashSort.load,
    this.ascending = false,
    this.page = 1,
    this.size = defaultSize,
  });

  static const defaultSize = 10;

  ClassDashQuestion copyWith({
    String? Function()? cycleKey,
    String? search,
    ClassDashSort? sort,
    bool? ascending,
    int? page,
    int? size,
  }) => ClassDashQuestion(
    cycleKey: cycleKey == null ? this.cycleKey : cycleKey(),
    search: search ?? this.search,
    sort: sort ?? this.sort,
    ascending: ascending ?? this.ascending,
    page: page ?? this.page,
    size: size ?? this.size,
  );

  /// Toucher une colonne : le nom part de A, un nombre du plus grand ;
  /// toucher encore renverse.
  ClassDashQuestion sortedBy(ClassDashSort column) => copyWith(
    sort: column,
    ascending: column == sort ? !ascending : column == ClassDashSort.name,
    page: 1,
  );

  @override
  List<Object?> get props => [cycleKey, search, sort, ascending, page, size];
}

/// La réponse : toutes les lignes retenues, dans l'ordre, et la page montrée.
class ClassDashTable {
  final List<ClassDashRow> rows;
  final List<ClassDashRow> visible;
  final int page;
  final int pages;

  /// Rang de la première ligne montrée, à partir de 1 ; zéro si aucune.
  final int first;

  const ClassDashTable._({
    required this.rows,
    required this.visible,
    required this.page,
    required this.pages,
    required this.first,
  });

  factory ClassDashTable.of(ClassDashFigures figures, ClassDashQuestion q) {
    // Un cycle inconnu (adresse d'une autre école) ne vide pas la page.
    final cycle = figures.cycle(q.cycleKey);
    final rows = [
      for (final row in cycle?.rows ?? figures.rows)
        if (_matches(row, q.search)) row,
    ]..sort((a, b) => _compare(a, b, q));
    final pages = math.max(1, (rows.length / q.size).ceil());
    final page = q.page.clamp(1, pages);
    final start = (page - 1) * q.size;
    return ClassDashTable._(
      rows: rows,
      visible: rows.skip(start).take(q.size).toList(),
      page: page,
      pages: pages,
      first: rows.isEmpty ? 0 : start + 1,
    );
  }

  int get last => first == 0 ? 0 : first + visible.length - 1;

  static bool _matches(ClassDashRow row, String search) {
    final teacher = row.classroom.teacher;
    return SearchNormalizationHelper.containsAllWords([
      row.classroom.name,
      row.code,
      teacher?.lastName,
      teacher?.surname,
      teacher?.firstName,
    ], search);
  }

  static int _compare(ClassDashRow a, ClassDashRow b, ClassDashQuestion q) {
    final compared = switch (q.sort) {
      ClassDashSort.name => SearchNormalizationHelper.normalize(
        a.classroom.name,
      ).compareTo(SearchNormalizationHelper.normalize(b.classroom.name)),
      ClassDashSort.load => a.load.total.compareTo(b.load.total),
      ClassDashSort.split => _girlsShare(a).compareTo(_girlsShare(b)),
      ClassDashSort.inactive => a.inactive.compareTo(b.inactive),
    };
    if (compared == 0) return a.order.compareTo(b.order);
    return q.ascending ? compared : -compared;
  }

  /// Une classe vide passe après toutes les autres au tri décroissant.
  static double _girlsShare(ClassDashRow row) =>
      row.load.total == 0 ? -1 : row.load.girls / row.load.total;
}
