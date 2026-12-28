import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_years.dart';

part 'classes_dash_state.dart';

/// Les choix faits sur le tableau de bord des classes, et leur forme dans
/// l'adresse.
class ClassesDashCubit extends Cubit<ClassesDashState> {
  final ClassDashYears _years;
  String? _currentYearId;

  /// La liste des années passées est lue ; vide, elle ne connaît personne.
  bool _yearsKnown = false;

  ClassesDashCubit(this._years) : super(const ClassesDashState());

  static const yearParam = 'annee';
  static const openParam = 'cycle';
  static const chartParam = 'niveaux';
  static const filterParam = 'filtre';
  static const searchParam = 'recherche';
  static const sortParam = 'tri';
  static const pageParam = 'page';
  static const sizeParam = 'taille';
  static const _ascending = 'asc';
  static const _descending = 'desc';

  /// Les tailles que propose le pied du tableau.
  static const sizes = [10, 20, 50];

  /// L'année en cours est connue : ses devancières, puis l'effectif de la
  /// dernière.
  Future<void> loadYears(String currentYearId) async {
    if (_currentYearId == currentYearId) return;
    _currentYearId = currentYearId;
    _yearsKnown = false;
    final years = await _years.pastYears(currentYearId);
    if (isClosed || _currentYearId != currentYearId) return;
    _yearsKnown = true;
    // Une adresse peut nommer une année d'une autre école.
    final known = years.any((y) => y.id == state.yearId);
    emit(
      state.copyWith(
        pastYears: years,
        yearId: known ? null : () => null,
        lastYearStudents: () => null,
      ),
    );
    await retryLastYear();
  }

  /// « vs l'an dernier » : redemandé tant que l'effectif manque (la page a pu
  /// s'ouvrir hors ligne).
  Future<void> retryLastYear() async {
    final year = state.pastYears.firstOrNull;
    if (year == null || state.lastYearStudents != null) return;
    final asked = _currentYearId;
    final students = await _years.studentsOf(year.id);
    if (isClosed || _currentYearId != asked || students == null) return;
    emit(state.copyWith(lastYearStudents: () => students));
  }

  /// [id] `null` : l'année en cours.
  void selectYear(String? id) {
    if (id == state.yearId) return;
    emit(
      state.copyWith(
        yearId: () => id,
        openCycle: () => null,
        question: state.question.copyWith(page: 1),
      ),
    );
    if (id == null) unawaited(retryLastYear());
  }

  /// Un seul cycle déplié à la fois.
  void toggleCycle(String key) => emit(
    state.copyWith(openCycle: () => state.openCycle == key ? null : key),
  );

  void showChart(String key) => emit(state.copyWith(chartCycle: () => key));

  void filterCycle(String? key) =>
      _ask(state.question.copyWith(cycleKey: () => key, page: 1));

  void search(String text) =>
      _ask(state.question.copyWith(search: text.trim(), page: 1));

  void sortBy(ClassDashSort column) => _ask(state.question.sortedBy(column));

  void goTo(int page) => _ask(state.question.copyWith(page: page));

  void setSize(int size) => _ask(state.question.copyWith(size: size, page: 1));

  void _ask(ClassDashQuestion question) =>
      emit(state.copyWith(question: question));

  /// Une valeur `null` est celle par défaut : l'adresse ne la porte pas.
  static Map<String, String?> locationOf(ClassesDashState state) {
    final q = state.question;
    const plain = ClassDashQuestion();
    return {
      yearParam: state.yearId,
      openParam: state.openCycle,
      chartParam: state.chartCycle,
      filterParam: q.cycleKey,
      searchParam: q.search.isEmpty ? null : q.search,
      sortParam: q.sort == plain.sort && q.ascending == plain.ascending
          ? null
          : '${q.sort.name}-${q.ascending ? _ascending : _descending}',
      pageParam: q.page == plain.page ? null : '${q.page}',
      sizeParam: q.size == plain.size ? null : '${q.size}',
    };
  }

  void applyLocation(Map<String, String?> params) {
    final sort = (params[sortParam] ?? '').split('-');
    final column = ClassDashSort.values.asNameMap()[sort.first];
    final page = int.tryParse(params[pageParam] ?? '') ?? 1;
    final size = int.tryParse(params[sizeParam] ?? '');
    emit(
      state.copyWith(
        yearId: () => _knownYear(params[yearParam]),
        openCycle: () => params[openParam],
        chartCycle: () => params[chartParam],
        question: ClassDashQuestion(
          cycleKey: params[filterParam],
          search: params[searchParam] ?? '',
          sort: column ?? ClassDashSort.load,
          ascending: column != null && sort.last == _ascending,
          page: page < 1 ? 1 : page,
          size: sizes.contains(size) ? size! : ClassDashQuestion.defaultSize,
        ),
      ),
    );
  }

  /// Avant la liste des années, l'adresse est crue ; après, elle est vérifiée.
  String? _knownYear(String? id) =>
      !_yearsKnown || state.pastYears.any((y) => y.id == id) ? id : null;
}
