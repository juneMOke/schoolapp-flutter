import 'package:flutter/services.dart';

/// La saisie d'un prix : des francs ou des dollars, deux décimales au plus.
abstract final class PriceInput {
  static final _shape = RegExp(r'^\d{1,8}([.,]\d{1,2})?$');
  static final _typing = RegExp(r'^\d{0,8}([.,]\d{0,2})?$');

  /// Refuse la frappe entière plutôt que d'en garder un morceau : un prix
  /// tronqué en silence serait un autre prix.
  static final List<TextInputFormatter> formatters = [
    TextInputFormatter.withFunction(
      (before, after) => _typing.hasMatch(after.text) ? after : before,
    ),
  ];

  /// Les centimes, ou `null` si le texte n'est pas un prix.
  static int? parse(String text) {
    final clean = text.trim();
    if (!_shape.hasMatch(clean)) return null;
    final parts = clean.split(RegExp('[.,]'));
    final cents = parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0'));
    return int.parse(parts[0]) * 100 + cents;
  }

  static String format(int? cents) {
    if (cents == null) return '';
    final rest = cents % 100;
    final whole = '${cents ~/ 100}';
    return rest == 0 ? whole : '$whole,${'$rest'.padLeft(2, '0')}';
  }
}
