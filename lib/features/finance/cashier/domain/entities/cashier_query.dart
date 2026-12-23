import 'package:equatable/equatable.dart';

/// Ce que la caissière a choisi dans le bandeau (spec R1) : un cycle, une
/// classe (le niveau), un nom, et la page de la liste. Vit dans l'adresse
/// (Q2).
class CashierQuery extends Equatable {
  final String? cycleId;
  final String? levelId;
  final String text;
  final int page;

  const CashierQuery({
    this.cycleId,
    this.levelId,
    this.text = '',
    this.page = 0,
  });

  static const int pageSize = 15;

  bool get hasText => text.trim().isNotEmpty;

  /// La liste n'apparaît qu'avec une classe ou un nom (R1) ; un cycle seul
  /// montre ses classes.
  bool get showsList => levelId != null || hasText;

  CashierQuery withCycle(String? cycleId) =>
      CashierQuery(cycleId: cycleId, text: text);

  CashierQuery withLevel(String? levelId) =>
      CashierQuery(cycleId: cycleId, levelId: levelId, text: text);

  CashierQuery withText(String text) =>
      CashierQuery(cycleId: cycleId, levelId: levelId, text: text);

  CashierQuery withPage(int page) => CashierQuery(
    cycleId: cycleId,
    levelId: levelId,
    text: text,
    page: page < 0 ? 0 : page,
  );

  @override
  List<Object?> get props => [cycleId, levelId, text, page];
}
