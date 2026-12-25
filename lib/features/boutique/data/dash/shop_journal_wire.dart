import 'package:school_app_flutter/features/boutique/data/sync/shop_change_given.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/boutique/data/dash/shop_dash_wire.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_journal.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';

/// `GET /boutique/v2/sales` et `/{id}` (contrat §4).
abstract final class ShopJournalWire {
  static ShopJournalPage page(Json json, ShopJournalView view) {
    final counts = json['counts'] as Json;
    return ShopJournalPage(
      situationAt: ShopWire.instant(json['situationAt']),
      from: ShopWire.dayOrNull(json['from']),
      to: ShopWire.dayOrNull(json['to']),
      page: ShopWire.count(json, 'page'),
      size: ShopWire.count(json, 'size'),
      totalElements: ShopWire.count(json, 'totalElements'),
      counts: {
        null: ShopWire.count(counts, 'all'),
        SaleStatus.delivered: ShopWire.count(counts, 'delivered'),
        SaleStatus.toDeliver: ShopWire.count(counts, 'toDeliver'),
        SaleStatus.cancelled: ShopWire.count(counts, 'cancelled'),
      },
      collected: ShopWire.amounts(json['collected']),
      rows: [
        for (final item in ShopWire.objects(json['items']))
          view == ShopJournalView.sale ? _sale(item) : _student(item),
      ],
    );
  }

  static ShopSaleRow _sale(Json json) {
    final items = _items(json['lines']);
    return ShopSaleRow(
      saleId: json['saleId'] as String,
      soldAt: ShopWire.instant(json['soldAt']),
      receiptNumber: ShopWire.text(json['receiptNumber']),
      status:
          SaleStatus.fromWire(json['status'] as String?) ??
          SaleStatus.of(
            cancelled: false,
            remaining: items.map((item) => item.remaining),
          ),
      payerName: ShopWire.text(json['payerName']),
      students: [
        for (final s in ShopWire.objects(json['students']))
          ?ShopWire.text(s['fullName']),
      ],
      items: items,
      collected: ShopWire.amounts(json['collected']),
      changeGiven: _change(json),
    );
  }

  static Money? _change(Json json) =>
      switch (ShopChangeGiven.fromWire(json['changeGiven'])) {
        final cents? => Money(cents, CurrencyCode.cdf),
        null => null,
      };

  static ShopStudentRow _student(Json json) => ShopStudentRow(
    studentId: json['studentId'] as String,
    fullName: ShopWire.text(json['fullName']) ?? '',
    classLabel: ShopWire.text(json['classLabel']),
    items: _items(json['lines']),
    saleId: ShopWire.text(json['lastSaleId']),
  );

  static List<ShopJournalItem> _items(Object? raw) => [
    for (final line in ShopWire.objects(raw))
      ShopJournalItem(
        label: line['label'] as String,
        size: ShopWire.text(line['size']),
        quantity: ShopWire.count(line, 'quantity'),
        remaining: ShopWire.count(line, 'remaining'),
      ),
  ];

  static ShopSaleSheet sheet(Json json) {
    final students = {
      for (final s in ShopWire.objects(json['students'])) s['id']: s,
    };
    final cancellation = json['cancellation'];
    return ShopSaleSheet(
      saleId: json['saleId'] as String,
      soldAt: ShopWire.instant(json['soldAt']),
      receiptNumber: ShopWire.text(json['receiptNumber']),
      receiptDocumentId: ShopWire.text(json['receiptDocumentId']),
      payerName: ShopWire.text(json['payerName']),
      payerPhoneNumber: ShopWire.text(json['payerPhoneNumber']),
      cashierName: ShopWire.text(json['cashierName']),
      lines: [
        for (final line in ShopWire.objects(json['lines']))
          _line(line, students[line['studentId']]),
      ],
      collected: ShopWire.amounts(json['collected']),
      tenders: [
        for (final t in ShopWire.objects(json['tenders']))
          ShopSheetTender(
            amount: Money.parse(
              ShopWire.count(t, 'amountInCents'),
              t['currency'] as String,
            ),
            pivotCurrency: Money.parse(
              0,
              (t['pivotCurrency'] ?? t['currency']) as String,
            ).currency,
            rate: double.tryParse('${t['rate']}') ?? 1,
          ),
      ],
      changeGiven: _change(json),
      cancellation: cancellation is Json
          ? ShopJournalWire.cancellation(cancellation)
          : null,
      cancellable: json['cancellable'] == true,
      cancelRefusal: SaleCancelRefusal.fromWire(json['cancelRefusal']),
    );
  }

  static ShopSheetLine _line(Json line, Json? student) {
    final deliveries = ShopWire.objects(line['deliveries']);
    return ShopSheetLine(
      id: line['id'] as String,
      articleId: line['articleId'] as String,
      label: line['label'] as String,
      family: ArticleFamily.fromWire(line['family']),
      size: ShopWire.text(line['size']),
      quantity: ShopWire.count(line, 'quantity'),
      remaining: ShopWire.count(line, 'remaining'),
      studentName: ShopWire.text(student?['fullName']),
      classLabel: ShopWire.text(student?['classLabel']),
      unitPriceInCents: ShopWire.count(line, 'unitPriceInCents'),
      lineTotalInCents: ShopWire.count(line, 'lineTotalInCents'),
      currency: Money.parse(0, line['currency'] as String).currency,
      // Un serveur d'avant ce champ dit seulement « le rayon en a ».
      deliverableQuantity: line['deliverable'] != true
          ? 0
          : line['deliverableQuantity'] == null
          ? ShopWire.count(line, 'remaining')
          : ShopWire.count(line, 'deliverableQuantity'),
      deliveredAt: deliveries.isEmpty
          ? null
          : ShopWire.instant(deliveries.last['deliveredAt']),
    );
  }

  static SaleCancellation cancellation(Json json) => SaleCancellation(
    cancelledAt: ShopWire.instant(json['cancelledAt']),
    cancelledByName: ShopWire.text(json['cancelledByName']),
    reason: SaleCancelReason.fromWire(json['reasonCode']),
    note: ShopWire.text(json['note']),
  );
}
