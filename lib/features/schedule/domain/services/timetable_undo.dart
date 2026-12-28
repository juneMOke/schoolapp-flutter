/// Les retours en arrière d'un brouillon (contrat F5), en mémoire de l'écran.
///
/// Chaque pas porte ce qu'il faut écrire pour revenir : un échange ou une copie
/// se défont d'un coup. Au-delà de [limit], le plus ancien tombe.
class TimetableUndo<T> {
  static const limit = 30;

  final List<List<T>> _steps = [];

  int get length => _steps.length;

  void push(List<T> inverse) {
    if (inverse.isEmpty) return;
    _steps.add(inverse);
    if (_steps.length > limit) _steps.removeAt(0);
  }

  /// Le dernier pas, retiré ; `null` s'il n'y en a plus.
  List<T>? pop() => _steps.isEmpty ? null : _steps.removeLast();

  void clear() => _steps.clear();
}
