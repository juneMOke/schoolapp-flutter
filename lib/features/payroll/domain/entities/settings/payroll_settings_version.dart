import 'package:equatable/equatable.dart';

/// Un champ changé : son nom sur le fil (`cnssEmployerPermille`,
/// `currencyRules.USD.iprFlatInCents`, `payments.declarationEnabled`) et ses
/// deux valeurs telles que le serveur les sert ; `null` : il n'en avait pas.
class PayrollSettingChange extends Equatable {
  final String field;
  final Object? before;
  final Object? after;

  const PayrollSettingChange({
    required this.field,
    required this.before,
    required this.after,
  });

  @override
  List<Object?> get props => [field, before, after];
}

/// Un enregistrement du barème, du plus récent au plus ancien dans la liste.
class PayrollSettingsVersion extends Equatable {
  final int rank;

  /// La version en vigueur.
  final bool current;

  /// Instant ISO de l'enregistrement.
  final String at;

  /// `null` : l'auteur n'est plus nommable.
  final String? authorName;
  final List<PayrollSettingChange> changes;

  const PayrollSettingsVersion({
    required this.rank,
    required this.current,
    required this.at,
    required this.authorName,
    required this.changes,
  });

  @override
  List<Object?> get props => [rank, current, at, authorName, changes];
}
