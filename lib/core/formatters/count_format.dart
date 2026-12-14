import 'package:school_app_flutter/core/money/money_format.dart';

/// Un effectif, un nombre d'élèves : « 468 », « 1 500 ».
///
/// Les milliers se séparent par l'espace insécable, comme les montants
/// ([MoneyFormat.nbsp]) — une seule règle d'écriture des nombres dans
/// l'application. Arrondi à l'unité : on ne compte pas des moitiés d'élève.
String formatCount(num value) {
  final rounded = value.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer(rounded < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(MoneyFormat.nbsp);
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
