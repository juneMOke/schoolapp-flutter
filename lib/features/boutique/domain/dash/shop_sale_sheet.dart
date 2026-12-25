import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';

/// Les motifs d'annulation (R12), dans l'ordre de l'écran.
enum SaleCancelReason {
  wrongArticle('WRONG_ARTICLE'),
  wrongQuantity('WRONG_QUANTITY'),
  wrongStudent('WRONG_STUDENT'),
  payerWithdrew('PAYER_WITHDREW'),
  duplicate('DUPLICATE');

  const SaleCancelReason(this.wire);
  final String wire;

  static SaleCancelReason? fromWire(Object? wire) =>
      values.where((r) => r.wire == wire).firstOrNull;
}

/// Pourquoi une vente ne s'annule pas (ou plus).
enum SaleCancelRefusal {
  alreadyCancelled('ALREADY_CANCELLED'),
  notAllowed('NOT_ALLOWED'),
  notToday('SALE_NOT_TODAY'),
  cashDayClosed('CASH_DAY_ALREADY_CLOSED');

  const SaleCancelRefusal(this.wire);
  final String wire;

  static SaleCancelRefusal? fromWire(Object? wire) =>
      values.where((r) => r.wire == wire).firstOrNull;
}

class ShopSheetLine extends Equatable {
  final String id;
  final String articleId;
  final String label;
  final ArticleFamily? family;
  final String? size;
  final int quantity;
  final int remaining;
  final String? studentName;
  final String? classLabel;
  final int unitPriceInCents;
  final int lineTotalInCents;
  final String currency;

  /// Ce qui peut être remis maintenant : le reste dû, borné par le rayon.
  final int deliverableQuantity;
  final DateTime? deliveredAt;

  const ShopSheetLine({
    required this.id,
    required this.articleId,
    required this.label,
    required this.family,
    required this.size,
    required this.quantity,
    required this.remaining,
    required this.studentName,
    required this.classLabel,
    required this.unitPriceInCents,
    required this.lineTotalInCents,
    required this.currency,
    required this.deliverableQuantity,
    required this.deliveredAt,
  });

  ShopSheetLine copyWith({
    int? remaining,
    int? deliverableQuantity,
    DateTime? deliveredAt,
  }) => ShopSheetLine(
    id: id,
    articleId: articleId,
    label: label,
    family: family,
    size: size,
    quantity: quantity,
    remaining: remaining ?? this.remaining,
    studentName: studentName,
    classLabel: classLabel,
    unitPriceInCents: unitPriceInCents,
    lineTotalInCents: lineTotalInCents,
    currency: currency,
    deliverableQuantity: deliverableQuantity ?? this.deliverableQuantity,
    deliveredAt: deliveredAt ?? this.deliveredAt,
  );

  bool get deliverable => deliverableQuantity > 0;

  @override
  List<Object?> get props => [
    id,
    articleId,
    label,
    family,
    size,
    quantity,
    remaining,
    studentName,
    classLabel,
    unitPriceInCents,
    lineTotalInCents,
    currency,
    deliverableQuantity,
    deliveredAt,
  ];
}

class ShopSheetTender extends Equatable {
  final Money amount;

  /// La devise du catalogue réglée par ce perçu.
  final String pivotCurrency;

  /// Unités reçues pour une unité de [pivotCurrency] ; 1 sans conversion.
  final double rate;

  const ShopSheetTender({
    required this.amount,
    required this.pivotCurrency,
    required this.rate,
  });

  bool get isConverted => amount.currency != pivotCurrency;

  /// Combien de francs pour un dollar, dans les deux sens de conversion.
  double get francsPerDollar => rate < 1 && rate > 0 ? 1 / rate : rate;

  @override
  List<Object?> get props => [amount, pivotCurrency, rate];
}

class SaleCancellation extends Equatable {
  final DateTime cancelledAt;
  final String? cancelledByName;
  final SaleCancelReason? reason;
  final String? note;

  const SaleCancellation({
    required this.cancelledAt,
    required this.cancelledByName,
    required this.reason,
    required this.note,
  });

  @override
  List<Object?> get props => [cancelledAt, cancelledByName, reason, note];
}

/// La fiche d'une vente.
class ShopSaleSheet extends Equatable {
  final String saleId;
  final DateTime soldAt;
  final String? receiptNumber;
  final String? receiptDocumentId;
  final String? payerName;
  final String? payerPhoneNumber;
  final String? cashierName;
  final List<ShopSheetLine> lines;
  final List<Money> collected;
  final List<ShopSheetTender> tenders;

  /// La monnaie rendue en francs ; [collected] reste le brut reçu.
  final Money? changeGiven;
  final SaleCancellation? cancellation;
  final bool cancellable;
  final SaleCancelRefusal? cancelRefusal;

  /// Lue sur l'appareil, sans réseau : ni annulation, ni reçu A4.
  final bool fromDevice;

  const ShopSaleSheet({
    required this.saleId,
    required this.soldAt,
    required this.receiptNumber,
    required this.receiptDocumentId,
    required this.payerName,
    required this.payerPhoneNumber,
    required this.cashierName,
    required this.lines,
    required this.collected,
    required this.tenders,
    this.changeGiven,
    required this.cancellation,
    required this.cancellable,
    required this.cancelRefusal,
    this.fromDevice = false,
  });

  ShopSaleSheet copyWith({
    List<ShopSheetLine>? lines,
    SaleCancellation? cancellation,
    bool? cancellable,
    SaleCancelRefusal? cancelRefusal,
  }) => ShopSaleSheet(
    saleId: saleId,
    soldAt: soldAt,
    receiptNumber: receiptNumber,
    receiptDocumentId: receiptDocumentId,
    payerName: payerName,
    payerPhoneNumber: payerPhoneNumber,
    cashierName: cashierName,
    lines: lines ?? this.lines,
    collected: collected,
    tenders: tenders,
    changeGiven: changeGiven,
    cancellation: cancellation ?? this.cancellation,
    cancellable: cancellable ?? this.cancellable,
    cancelRefusal: cancelRefusal ?? this.cancelRefusal,
    fromDevice: fromDevice,
  );

  int get remaining => lines.fold(0, (sum, line) => sum + line.remaining);

  int get articleCount => lines.fold(0, (sum, line) => sum + line.quantity);

  bool get isCancelled => cancellation != null;

  SaleStatus get status => SaleStatus.of(
    cancelled: isCancelled,
    remaining: lines.map((line) => line.remaining),
  );

  @override
  List<Object?> get props => [
    saleId,
    soldAt,
    receiptNumber,
    receiptDocumentId,
    payerName,
    payerPhoneNumber,
    cashierName,
    lines,
    collected,
    tenders,
    changeGiven,
    cancellation,
    cancellable,
    cancelRefusal,
    fromDevice,
  ];
}
