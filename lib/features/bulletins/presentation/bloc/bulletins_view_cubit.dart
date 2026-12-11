import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';

/// Le filtre de la liste et les bulletins cochés (spec B15, B16). Changer
/// de classe, de case ou de filtre vide la sélection.
class BulletinsViewState extends Equatable {
  final BulletinsFilter filter;
  final Set<String> selected;

  const BulletinsViewState({
    this.filter = BulletinsFilter.tous,
    this.selected = const {},
  });

  @override
  List<Object?> get props => [filter, selected];
}

class BulletinsViewCubit extends Cubit<BulletinsViewState> {
  BulletinsViewCubit() : super(const BulletinsViewState());

  /// Un autre filtre vide la sélection : un geste ne touche jamais une
  /// ligne que le filtre cache.
  void filter(BulletinsFilter filter) =>
      emit(BulletinsViewState(filter: filter));

  void toggle(String key) {
    final selected = {...state.selected};
    if (!selected.remove(key)) selected.add(key);
    emit(BulletinsViewState(filter: state.filter, selected: selected));
  }

  /// Tout cocher parmi [keys] (la liste filtrée), ou tout décocher s'ils le
  /// sont déjà tous.
  void toggleAll(Iterable<String> keys) {
    final all = keys.toSet();
    final every = all.isNotEmpty && all.every(state.selected.contains);
    emit(
      BulletinsViewState(
        filter: state.filter,
        selected: every ? const {} : all,
      ),
    );
  }

  void clearSelection() => emit(BulletinsViewState(filter: state.filter));

  /// Une autre classe ou une autre case : tout repart de zéro.
  void reset() => emit(const BulletinsViewState());
}
