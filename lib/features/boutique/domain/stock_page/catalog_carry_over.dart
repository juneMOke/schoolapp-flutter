import 'package:equatable/equatable.dart';

enum CarrySkipReason {
  alreadyInYear('ALREADY_IN_YEAR'),
  codeTaken('CODE_TAKEN'),
  noLevelMatched('NO_LEVEL_MATCHED'),
  unknown('');

  final String wire;

  const CarrySkipReason(this.wire);

  static CarrySkipReason fromWire(Object? wire) =>
      values.firstWhere((r) => r.wire == wire, orElse: () => unknown);
}

/// Ce que la reprise du catalogue a fait, et ce qu'elle laisse à l'école.
class CatalogCarryOver extends Equatable {
  final int copied;

  /// Les codes laissés de côté, avec leur raison.
  final List<(String code, CarrySkipReason reason)> skipped;

  /// Le nombre de prix par niveau à saisir : leur niveau n'a pas d'équivalent.
  final int missingPrices;

  const CatalogCarryOver({
    required this.copied,
    this.skipped = const [],
    this.missingPrices = 0,
  });

  @override
  List<Object?> get props => [copied, skipped, missingPrices];
}
