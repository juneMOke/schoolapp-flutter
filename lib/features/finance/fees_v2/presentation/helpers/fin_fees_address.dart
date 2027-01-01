import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';

/// Ce que l'adresse retient (Q2) : la vue, le cycle et la classe.
abstract final class FinFeesAddress {
  static const view = 'vue';
  static const cycle = 'cycle';
  static const level = 'classe';
  static const keys = [view, cycle, level];

  static const _byClass = 'classe';
  static const _grid = 'grille';

  static Map<String, String?> toParams(FinFeesState s) => {
    view: s.view == FinFeesView.grid ? _grid : _byClass,
    cycle: s.cycleId,
    level: s.levelId,
  };

  static FinFeesView? viewOf(String? raw) => switch (raw) {
    _grid => FinFeesView.grid,
    _byClass => FinFeesView.byClass,
    _ => null,
  };
}
