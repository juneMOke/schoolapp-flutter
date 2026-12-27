import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';

/// L'affichage du registre (Arrivées ou Liste détaillée) retenu par la
/// tablette. Une préférence, rien de secret : rangée au même endroit que celle
/// de la barre latérale, faute d'autre magasin sur toutes les plateformes.
class StaffRegisterViewStore {
  static const _key = 'ui.staff_register_view';

  final FlutterSecureStorage _storage;

  const StaffRegisterViewStore(this._storage);

  /// `null` : aucun choix encore fait, ou lecture impossible.
  Future<CollectionViewMode?> read() async {
    try {
      final name = await _storage.read(key: _key);
      return CollectionViewMode.values
          .where((mode) => mode.name == name)
          .firstOrNull;
    } catch (_) {
      return null;
    }
  }

  /// Une écriture en échec n'empêche rien : l'écran garde l'affichage choisi.
  Future<void> write(CollectionViewMode mode) async {
    try {
      await _storage.write(key: _key, value: mode.name);
    } catch (_) {}
  }
}
