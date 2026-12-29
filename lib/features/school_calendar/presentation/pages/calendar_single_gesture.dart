/// Une seule fenêtre à la fois : un second appui, avant que la première ne
/// couvre la page (ou pendant que le PDF se compose), ne fait rien.
abstract final class CalendarSingleGesture {
  static final _busy = Expando<bool>();

  /// Joue [gesture] si [owner] (le cubit de l'écran) n'en a pas déjà un.
  static Future<void> run(Object owner, Future<void> Function() gesture) async {
    if (_busy[owner] ?? false) return;
    _busy[owner] = true;
    try {
      await gesture();
    } finally {
      _busy[owner] = null;
    }
  }
}
