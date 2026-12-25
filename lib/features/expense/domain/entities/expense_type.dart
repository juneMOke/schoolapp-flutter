import 'package:equatable/equatable.dart';

/// Une famille de rubriques — servie avec chaque type, jamais codée en dur.
class ExpenseFamily extends Equatable {
  static const String purchases = 'PURCHASES';
  static const String services = 'SERVICES';
  static const String activities = 'ACTIVITIES';
  static const String offExpense = 'OFF_EXPENSE';

  final String code;
  final String label;
  final String shortLabel;

  /// « 60 », « 62-63 » ; `null` pour les hors dépenses.
  final String? accounts;
  final int sortOrder;

  const ExpenseFamily({
    required this.code,
    required this.label,
    required this.shortLabel,
    this.accounts,
    this.sortOrder = 0,
  });

  @override
  List<Object?> get props => [code, label, shortLabel, accounts, sortOrder];
}

/// Un type de dépense tel que l'école le nomme — lu du socle référentiel
/// (`expenseTypes`), **jamais** codé en dur dans le poste (A9).
///
/// La présentation est une donnée : libellés, icône, couleur et teinte douce
/// descendent avec le type, pour que la configuration V2 n'ait rien à
/// retoucher dans les vues.
class ExpenseType extends Equatable {
  final String id;

  /// Clé stable (`ELECTRICITE`…) : le libellé n'en est pas une, l'école le
  /// réécrira.
  final String code;
  final String label;
  final String shortLabel;

  /// Nom d'icône du jeu Eteelo (`power`, `sparkles`…).
  final String icon;

  /// `#RRGGBB`.
  final String colorHex;
  final String softColorHex;

  /// Devise que le formulaire propose pour ce poste — un défaut, jamais une
  /// contrainte.
  final String defaultCurrency;
  final int sortOrder;

  /// `false` : ne se propose plus à la saisie, mais nomme encore ses
  /// dépenses.
  final bool active;

  /// La famille de charges (contrat v2 §1.4) ; `null` tant que le référentiel
  /// n'a pas redescendu les familles.
  final ExpenseFamily? family;

  const ExpenseType({
    required this.id,
    required this.code,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.colorHex,
    required this.softColorHex,
    required this.defaultCurrency,
    required this.sortOrder,
    required this.active,
    this.family,
  });

  @override
  List<Object?> get props => [
    id,
    code,
    label,
    shortLabel,
    icon,
    colorHex,
    softColorHex,
    defaultCurrency,
    sortOrder,
    active,
    family,
  ];
}
