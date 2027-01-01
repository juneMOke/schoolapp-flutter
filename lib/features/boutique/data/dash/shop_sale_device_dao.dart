import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/boutique/data/local/boutique_stock_dao.dart';
import 'package:school_app_flutter/features/boutique/data/sync/boutique_stock_sync_models.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// La fiche, et le produit de stock de chaque ligne (par identifiant).
typedef ShopSaleOnDevice = ({
  ShopSaleSheet sheet,
  Map<String, String> products,
});

/// Ce que l'appareil sait d'une vente : la fiche sans réseau, et ce qui s'y
/// range après une annulation.
class ShopSaleDeviceDao {
  final Database _db;

  const ShopSaleDeviceDao(this._db);

  /// Les remises encore en file, par ligne : la vente elle-même peut manquer
  /// à l'appareil (année passée, autre guichet).
  Future<Map<String, int>> queued(String saleId) async {
    final rows = await _db.rawQuery(
      'SELECT line_id, SUM(quantity) AS q FROM boutique_sale_deliveries '
      "WHERE sale_id = ? AND sync_status = 'PENDING_SYNC' GROUP BY line_id",
      [saleId],
    );
    return {
      for (final row in rows)
        row['line_id'] as String: (row['q'] as num).toInt(),
    };
  }

  /// `null` : la vente n'est pas sur l'appareil.
  Future<ShopSaleOnDevice?> read({
    required String schoolId,
    required String saleId,
  }) async {
    final sales = await _db.query(
      'boutique_sales',
      where: 'id = ? AND school_id = ?',
      whereArgs: [saleId, schoolId],
      limit: 1,
    );
    if (sales.isEmpty) return null;
    final sale = sales.first;
    final lines = await _db.rawQuery(
      '''
      SELECT l.*, a.family AS family,
        COALESCE(a.product_id, a.id) AS stock_product_id, (
        SELECT MAX(d.delivered_at) FROM boutique_sale_deliveries d
        WHERE d.line_id = l.id AND d.sync_status <> 'SYNC_ERROR'
      ) AS last_delivery
      FROM boutique_sale_lines l
      LEFT JOIN ref_boutique_articles a ON a.id = l.article_id
      WHERE l.sale_id = ? ORDER BY l.position ASC
      ''',
      [saleId],
    );
    final tenders = await _db.query(
      'boutique_sale_tenders',
      where: 'sale_id = ?',
      whereArgs: [saleId],
    );
    final soldAt = _instant(sale['sold_at'])!;
    final cancelledAt = _instant(sale['cancelled_at']);
    final paid = MoneyBag.sumBy(
      tenders,
      (t) => Money.parse(
        (t['amount_in_cents'] as num).toInt(),
        t['currency'] as String,
      ),
    );
    final sheet = ShopSaleSheet(
      saleId: saleId,
      soldAt: soldAt,
      receiptNumber: _text(sale['receipt_number']),
      receiptDocumentId: _text(sale['receipt_document_id']),
      payerName: _text(sale['payer_name']),
      payerPhoneNumber: _text(sale['payer_phone_number']),
      cashierName: _text(sale['collected_by_name']),
      lines: [for (final l in lines) _line(l, soldAt)],
      collected: paid.entries,
      tenders: [
        for (final t in tenders)
          ShopSheetTender(
            amount: Money.parse(
              (t['amount_in_cents'] as num).toInt(),
              t['currency'] as String,
            ),
            pivotCurrency: t['pivot_currency'] as String,
            rate:
                double.tryParse('${t['rate_text']}') ??
                (t['rate_micros'] as num) / ExchangeRate.scale,
          ),
      ],
      changeGiven: switch (sale['change_given_in_cents']) {
        final num cents when cents > 0 => Money(
          cents.toInt(),
          CurrencyCode.cdf,
        ),
        _ => null,
      },
      cancellation: cancelledAt == null
          ? null
          : SaleCancellation(
              cancelledAt: cancelledAt,
              cancelledByName: _text(sale['cancelled_by_name']),
              reason: SaleCancelReason.fromWire(
                sale['cancellation_reason_code'],
              ),
              note: _text(sale['cancellation_note']),
            ),
      cancellable: false,
      cancelRefusal: null,
      fromDevice: true,
    );
    return (
      sheet: sheet,
      products: {
        for (final l in lines)
          if (l['stock_product_id'] case final String product)
            l['id'] as String: product,
      },
    );
  }

  ShopSheetLine _line(Map<String, Object?> l, DateTime soldAt) {
    final quantity = (l['quantity'] as num).toInt();
    final delivered = (l['delivered_quantity'] as num?)?.toInt() ?? quantity;
    return ShopSheetLine(
      id: l['id'] as String,
      articleId: l['article_id'] as String,
      label: l['article_label'] as String,
      family: ArticleFamily.fromWire(l['family']),
      size: _text(l['size']),
      quantity: quantity,
      remaining: (quantity - delivered).clamp(0, quantity),
      studentName: _text(l['beneficiary_name']),
      classLabel: null,
      unitPriceInCents: (l['unit_price_in_cents'] as num).toInt(),
      lineTotalInCents: (l['line_total_in_cents'] as num).toInt(),
      currency: l['currency'] as String,
      // Le rayon le dira : c'est le stock local qui l'autorise.
      deliverableQuantity: 0,
      deliveredAt:
          _instant(l['last_delivery']) ?? (delivered > 0 ? soldAt : null),
    );
  }

  /// Range l'annulation sans attendre la descente ; une vente absente de
  /// l'appareil n'y change que le stock.
  Future<void> markCancelled({
    required String schoolId,
    required String saleId,
    required SaleCancellation cancellation,
    required List<StockLevelDto> levels,
    required int nowMs,
  }) => _db.transaction((txn) async {
    await txn.update(
      'boutique_sales',
      {
        'cancelled_at': cancellation.cancelledAt.toIso8601String(),
        'cancelled_by_name': cancellation.cancelledByName,
        'cancellation_reason_code': cancellation.reason?.wire,
        'cancellation_note': cancellation.note,
        'updated_at': nowMs,
      },
      where: 'id = ? AND school_id = ? AND cancelled_at IS NULL',
      whereArgs: [saleId, schoolId],
    );
    await BoutiqueStockDao.applyLevelsIn(
      txn,
      levels,
      schoolId: schoolId,
      nowMs: nowMs,
    );
  });

  static String? _text(Object? raw) {
    final text = raw is String ? raw.trim() : '';
    return text.isEmpty ? null : text;
  }

  static DateTime? _instant(Object? raw) =>
      raw is String ? DateTime.tryParse(raw)?.toUtc() : null;
}
