import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';

/// Les fournisseurs déjà utilisés par l'école, gardés sur la tablette : une
/// réception hors ligne les propose encore. Une liste perdue ne coûte qu'une
/// saisie, donc jamais d'erreur ici.
class StockSupplierStore {
  static const _prefix = 'boutique.stock_suppliers';

  final FlutterSecureStorage _storage;
  final CurrentUserContext _currentUser;

  const StockSupplierStore(this._storage, this._currentUser);

  String get _key => '$_prefix.${_currentUser.schoolId}';

  Future<List<String>> read() async {
    try {
      final raw = await _storage.read(key: _key);
      final names = raw == null ? null : jsonDecode(raw);
      return names is List ? [...names.whereType<String>()] : const [];
    } catch (_) {
      return const [];
    }
  }

  Future<void> write(List<String> names) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(names));
    } catch (_) {}
  }
}
