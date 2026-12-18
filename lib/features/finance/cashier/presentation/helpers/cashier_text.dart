import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_text.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';

/// Les textes d'un élève à l'Encaissement.
abstract final class CashierText {
  /// « Banza Kasongo Josué » : nom, post-nom, prénom (D2).
  static String fullName(CashierStudent s) => [
    s.lastName,
    s.surname,
    s.firstName,
  ].where((p) => p.trim().isNotEmpty).join(' ');

  /// Le nom découpé en morceaux, `true` pour ceux que la frappe [query]
  /// désigne : le début d'un mot, sans casse ni accent (R1). Le pliage se
  /// fait lettre par lettre, la longueur reste donc celle du nom affiché.
  static List<(String, bool)> highlight(String name, String query) {
    final terms = FirstEnrollmentText.words(query);
    if (terms.isEmpty) return [(name, false)];
    final folded = [
      for (final rune in name.runes)
        FirstEnrollmentText.fold(String.fromCharCode(rune)),
    ];
    final chars = [for (final rune in name.runes) String.fromCharCode(rune)];
    final hit = List<bool>.filled(chars.length, false);
    for (final term in terms) {
      for (var i = 0; i < chars.length; i++) {
        final wordStart = i == 0 || folded[i - 1].trim().isEmpty;
        if (!wordStart || !_matchesAt(folded, i, term)) continue;
        for (var k = 0; k < term.length && i + k < hit.length; k++) {
          hit[i + k] = true;
        }
      }
    }
    final parts = <(String, bool)>[];
    final buffer = StringBuffer();
    bool? current;
    for (var i = 0; i < chars.length; i++) {
      if (current != null && hit[i] != current) {
        parts.add((buffer.toString(), current));
        buffer.clear();
      }
      current = hit[i];
      buffer.write(chars[i]);
    }
    if (current != null) parts.add((buffer.toString(), current));
    return parts;
  }

  static bool _matchesAt(List<String> folded, int at, String term) {
    if (at + term.length > folded.length) return false;
    for (var k = 0; k < term.length; k++) {
      if (folded[at + k] != term[k]) return false;
    }
    return true;
  }
}
