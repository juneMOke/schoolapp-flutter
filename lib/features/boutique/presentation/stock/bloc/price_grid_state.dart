import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/price_change.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/price_input.dart';

class PriceGridState extends Equatable {
  final bool editing;

  /// Les prix que l'écran montrait à l'ouverture de la saisie, corrigés par
  /// un refus du serveur.
  final Map<PriceCell, int?> baseline;
  final Map<PriceCell, String> typed;
  final bool saving;
  final Failure? failure;

  /// Les cases changées ailleurs entre-temps : à relire avant de recommencer.
  final Set<PriceCell> stale;

  /// Les cases qui viennent d'être enregistrées ; [flashSeq] relance l'éclat.
  final Set<PriceCell> flashed;
  final int flashSeq;

  const PriceGridState({
    this.editing = false,
    this.baseline = const {},
    this.typed = const {},
    this.saving = false,
    this.failure,
    this.stale = const {},
    this.flashed = const {},
    this.flashSeq = 0,
  });

  String textOf(PriceCell cell) =>
      typed[cell] ?? PriceInput.format(baseline[cell]);

  bool isInvalid(PriceCell cell) {
    final text = typed[cell];
    if (text == null) return false;
    if (text.trim().isEmpty) return baseline[cell] != null;
    return PriceInput.parse(text) == null;
  }

  bool isChanged(PriceCell cell) {
    final text = typed[cell];
    if (text == null || isInvalid(cell)) return false;
    return PriceInput.parse(text) != baseline[cell];
  }

  bool get hasInvalid => typed.keys.any(isInvalid);

  List<PriceChange> get changes => [
    for (final cell in typed.keys)
      if (isChanged(cell))
        PriceChange(
          cell: cell,
          expectedInCents: baseline[cell],
          priceInCents: PriceInput.parse(typed[cell]!)!,
        ),
  ];

  bool get isDirty => hasInvalid || changes.isNotEmpty;

  PriceGridState copyWith({
    Map<PriceCell, int?>? baseline,
    Map<PriceCell, String>? typed,
    bool? saving,
    Failure? failure,
    Set<PriceCell>? stale,
  }) => PriceGridState(
    editing: editing,
    baseline: baseline ?? this.baseline,
    typed: typed ?? this.typed,
    saving: saving ?? this.saving,
    failure: failure,
    stale: stale ?? this.stale,
    flashed: flashed,
    flashSeq: flashSeq,
  );

  @override
  List<Object?> get props => [
    editing,
    baseline,
    typed,
    saving,
    failure,
    stale,
    flashed,
    flashSeq,
  ];
}
