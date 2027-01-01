import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';

/// Les élèves cochés (R10), par inscription. Gardés en changeant de page ou
/// de liste ; vidés par « Annuler » ou après une désactivation. Un brouillon
/// ne se coche pas.
class FirstEnrollmentSelectionCubit
    extends Cubit<Map<String, FirstEnrollmentRow>> {
  FirstEnrollmentSelectionCubit() : super(const {});

  bool has(FirstEnrollmentRow row) => state.containsKey(row.enrollmentId);

  void toggle(FirstEnrollmentRow row) {
    if (!row.isSelectable) return;
    final next = Map.of(state);
    if (next.remove(row.enrollmentId) == null) next[row.enrollmentId] = row;
    emit(next);
  }

  /// « Tout sélectionner » porte sur la page affichée : tout coché ⇒ tout
  /// décoché, sinon tout coché.
  void togglePage(List<FirstEnrollmentRow> page) {
    final selectable = page.where((r) => r.isSelectable).toList();
    if (selectable.isEmpty) return;
    final next = Map.of(state);
    if (selectable.every((r) => next.containsKey(r.enrollmentId))) {
      for (final r in selectable) {
        next.remove(r.enrollmentId);
      }
    } else {
      for (final r in selectable) {
        next[r.enrollmentId] = r;
      }
    }
    emit(next);
  }

  /// Après une relecture : chaque ligne cochée prend son nouvel état ; une
  /// ligne disparue (annulée, redevenue brouillon) se décoche.
  void retain(List<FirstEnrollmentRow> rows) {
    if (state.isEmpty) return;
    final byId = {for (final r in rows) r.enrollmentId: r};
    final next = <String, FirstEnrollmentRow>{};
    for (final id in state.keys) {
      final row = byId[id];
      if (row != null && row.isSelectable) next[id] = row;
    }
    emit(next);
  }

  void clear() => emit(const {});
}
