import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payment.dart';

export 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payment.dart';

/// Une page de la liste, et les totaux **de toute la sélection filtrée**.
class FeesPaymentsPage extends Equatable {
  final List<FeesPayment> items;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  /// Lignes d'encaissement (pas des paiements) sous filtre sans pièce scellée.
  final int withoutReceiptNumber;

  /// Une entrée par devise présente dans la sélection ; jamais additionnées.
  final List<FeesCurrencyTotal> totals;

  const FeesPaymentsPage({
    required this.items,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    this.withoutReceiptNumber = 0,
    this.totals = const [],
  });

  static const FeesPaymentsPage empty = FeesPaymentsPage(
    items: [],
    page: 0,
    size: 0,
    totalElements: 0,
    totalPages: 0,
  );

  bool get isEmpty => totalElements == 0;

  @override
  List<Object?> get props => [
    items,
    page,
    size,
    totalElements,
    totalPages,
    withoutReceiptNumber,
    totals,
  ];
}

class FeesCurrencyTotal extends Equatable {
  final String currency;
  final int amount;

  /// Lignes d'encaissement de cette devise dans la sélection.
  final int lines;

  const FeesCurrencyTotal({
    required this.currency,
    required this.amount,
    required this.lines,
  });

  @override
  List<Object?> get props => [currency, amount, lines];
}
