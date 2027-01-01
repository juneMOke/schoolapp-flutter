import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';

/// Pourquoi un libellé ne s'ajoute pas.
enum PayrollChoiceError { required, tooLong, twice, full }

/// Une liste de l'école (façons de donner l'accord, motifs de signalement).
/// Un choix enregistré se retire en s'archivant : un ancien paiement garde son
/// libellé (contrat §6).
abstract final class PayrollChoiceList {
  static const int maxLabel = 80;
  static const int _maxCode = 40;

  static List<PayrollChoice> active(List<PayrollChoice> list) => [
    for (final choice in list)
      if (!choice.archived) choice,
  ];

  static String _key(String label) => label.trim().toLowerCase();

  /// [renaming] : le code du choix qu'on renomme.
  static PayrollChoiceError? check(
    List<PayrollChoice> list,
    String label, {
    String? renaming,
  }) {
    if (label.trim().isEmpty) return PayrollChoiceError.required;
    if (label.trim().length > maxLabel) return PayrollChoiceError.tooLong;
    if (list.any((c) => c.code != renaming && _key(c.label) == _key(label))) {
      return PayrollChoiceError.twice;
    }
    if (renaming == null &&
        active(list).length >= PayrollPaymentSettings.maxActiveChoices) {
      return PayrollChoiceError.full;
    }
    return null;
  }

  static List<PayrollChoice> add(List<PayrollChoice> list, String label) => [
    ...list,
    PayrollChoice(code: _codeOf(list, label), label: label.trim()),
  ];

  static List<PayrollChoice> rename(
    List<PayrollChoice> list,
    String code,
    String label,
  ) => [
    for (final choice in list)
      choice.code == code
          ? PayrollChoice(
              code: code,
              label: label.trim(),
              archived: choice.archived,
            )
          : choice,
  ];

  /// Retire un choix : archivé s'il est déjà enregistré ([saved]), oublié
  /// sinon. Le dernier choix actif reste.
  static List<PayrollChoice> remove(
    List<PayrollChoice> list,
    String code, {
    required List<PayrollChoice> saved,
  }) {
    if (active(list).length <= 1) return list;
    return saved.any((choice) => choice.code == code)
        ? _archive(list, code, archived: true)
        : [
            for (final choice in list)
              if (choice.code != code) choice,
          ];
  }

  static List<PayrollChoice> restore(List<PayrollChoice> list, String code) =>
      active(list).length >= PayrollPaymentSettings.maxActiveChoices
      ? list
      : _archive(list, code, archived: false);

  static List<PayrollChoice> _archive(
    List<PayrollChoice> list,
    String code, {
    required bool archived,
  }) => [
    for (final choice in list)
      choice.code == code
          ? PayrollChoice(code: code, label: choice.label, archived: archived)
          : choice,
  ];

  /// Un code lisible, tiré du libellé, unique dans la liste, archivés compris.
  static String _codeOf(List<PayrollChoice> list, String label) {
    const from = 'àâäáãéèêëíìîïóòôöõúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final plain = label.toLowerCase().split('').map((char) {
      final index = from.indexOf(char);
      return index < 0 ? char : to[index];
    }).join();
    var base = plain
        .replaceAll(RegExp('[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '')
        .toUpperCase();
    if (base.isEmpty) base = 'CHOIX';
    // De la place pour le numéro qui départage deux libellés voisins.
    if (base.length > _maxCode - 4) base = base.substring(0, _maxCode - 4);
    var code = base;
    for (var n = 2; list.any((choice) => choice.code == code); n++) {
      code = '${base}_$n';
    }
    return code;
  }
}
