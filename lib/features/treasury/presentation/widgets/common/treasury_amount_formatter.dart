import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/money/money_format.dart';

/// Range les milliers pendant la frappe : « 2760000 » se lit « 2 760 000 ».
/// Une saisie qui n'est pas un nombre reste telle quelle : c'est le champ qui
/// la refuse.
class TreasuryAmountFormatter extends TextInputFormatter {
  const TreasuryAmountFormatter();

  static final _number = RegExp(r'^(\d+)([.,]\d*)?$');
  static final _spaces = RegExp(r'\s');

  static String group(String text) {
    final match = _number.firstMatch(text.replaceAll(_spaces, ''));
    if (match == null) return text;
    final whole = match[1]!.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => MoneyFormat.nbsp,
    );
    return '$whole${match[2] ?? ''}';
  }

  /// Effacer un séparateur, c'est vouloir effacer le chiffre d'à côté : sans
  /// cela, l'espace reviendrait aussitôt et la touche ne ferait rien.
  static TextEditingValue _pastSeparator(
    TextEditingValue before,
    TextEditingValue after,
  ) {
    final removed = before.text.length - after.text.length;
    final at = after.selection.end;
    if (removed != 1 ||
        at < 0 ||
        !before.selection.isCollapsed ||
        before.text.replaceAll(_spaces, '') !=
            after.text.replaceAll(_spaces, '')) {
      return after;
    }
    final backwards = before.selection.end > at;
    final from = backwards ? at - 1 : at;
    if (from < 0 || from >= after.text.length) return after;
    return TextEditingValue(
      text: after.text.replaceRange(from, from + 1, ''),
      selection: TextSelection.collapsed(offset: from),
    );
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final typed = _pastSeparator(oldValue, newValue);
    final text = group(typed.text);
    if (text == typed.text) return typed;
    // Le curseur garde à sa droite les mêmes chiffres.
    final end = typed.selection.end;
    var after = end < 0
        ? 0
        : typed.text.substring(end).replaceAll(_spaces, '').length;
    var at = text.length;
    while (after > 0 && at > 0) {
      at--;
      if (!_spaces.hasMatch(text[at])) after--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }
}
