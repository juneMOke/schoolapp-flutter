import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';

/// Une ligne par vente, ou une par élève (R10).
enum ShopJournalView {
  sale('SALE'),
  student('STUDENT');

  const ShopJournalView(this.wire);
  final String wire;
}

/// Les critères du journal, tous appliqués par le serveur.
class ShopJournalFilter extends Equatable {
  /// `null` : toutes.
  final SaleStatus? status;
  final ShopJournalView view;
  final String query;
  final String? currency;
  final ArticleFamily? family;
  final String? articleId;

  /// À remettre depuis plus de sept jours.
  final bool overdue;

  const ShopJournalFilter({
    this.status,
    this.view = ShopJournalView.sale,
    this.query = '',
    this.currency,
    this.family,
    this.articleId,
    this.overdue = false,
  });

  static const none = ShopJournalFilter();

  static const _keep = Object();

  ShopJournalFilter copyWith({
    Object? status = _keep,
    ShopJournalView? view,
    String? query,
    Object? currency = _keep,
    Object? family = _keep,
    Object? articleId = _keep,
    bool? overdue,
  }) => ShopJournalFilter(
    status: identical(status, _keep) ? this.status : status as SaleStatus?,
    view: view ?? this.view,
    query: query ?? this.query,
    currency: identical(currency, _keep) ? this.currency : currency as String?,
    family: identical(family, _keep) ? this.family : family as ArticleFamily?,
    articleId: identical(articleId, _keep)
        ? this.articleId
        : articleId as String?,
    overdue: overdue ?? this.overdue,
  );

  /// Ce que « Retirer les filtres » efface ; statut et vue restent.
  bool get hasCriteria =>
      query.trim().isNotEmpty ||
      currency != null ||
      family != null ||
      articleId != null ||
      overdue;

  ShopJournalFilter cleared() => ShopJournalFilter(status: status, view: view);

  Map<String, dynamic> toQuery() => {
    'view': view.wire,
    'status': ?status?.wire,
    'currency': ?currency,
    'family': ?family?.wire,
    'articleId': ?articleId,
    if (query.trim().isNotEmpty) 'q': query.trim(),
    if (overdue) 'overdue': true,
  };

  @override
  List<Object?> get props => [
    status,
    view,
    query.trim(),
    currency,
    family,
    articleId,
    overdue,
  ];
}

/// Un article d'une ligne du journal.
class ShopJournalItem extends Equatable {
  final String label;
  final String? size;
  final int quantity;
  final int remaining;

  const ShopJournalItem({
    required this.label,
    required this.size,
    required this.quantity,
    required this.remaining,
  });

  @override
  List<Object?> get props => [label, size, quantity, remaining];
}

sealed class ShopJournalRow extends Equatable {
  const ShopJournalRow();

  /// La vente que la ligne ouvre.
  String? get saleId;
  List<ShopJournalItem> get items;

  int get remaining => items.fold(0, (sum, item) => sum + item.remaining);
}

class ShopSaleRow extends ShopJournalRow {
  @override
  final String saleId;
  final DateTime soldAt;
  final String? receiptNumber;
  final SaleStatus status;

  /// `null` : client de passage.
  final String? payerName;
  final List<String> students;
  @override
  final List<ShopJournalItem> items;
  final List<Money> collected;

  /// La monnaie rendue en francs ; [collected] reste le brut reçu.
  final Money? changeGiven;

  const ShopSaleRow({
    required this.saleId,
    required this.soldAt,
    required this.receiptNumber,
    required this.status,
    required this.payerName,
    required this.students,
    required this.items,
    required this.collected,
    this.changeGiven,
  });

  bool get isCancelled => status == SaleStatus.cancelled;

  @override
  List<Object?> get props => [
    saleId,
    soldAt,
    receiptNumber,
    status,
    payerName,
    students,
    items,
    collected,
    changeGiven,
  ];
}

class ShopStudentRow extends ShopJournalRow {
  final String studentId;
  final String fullName;
  final String? classLabel;
  @override
  final List<ShopJournalItem> items;
  @override
  final String? saleId;

  const ShopStudentRow({
    required this.studentId,
    required this.fullName,
    required this.classLabel,
    required this.items,
    required this.saleId,
  });

  @override
  List<Object?> get props => [studentId, fullName, classLabel, items, saleId];
}

class ShopJournalPage extends Equatable {
  final DateTime situationAt;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int size;
  final int totalElements;

  /// Par statut ; la clé `null` est « toutes ».
  final Map<SaleStatus?, int> counts;

  /// Une entrée par devise, sans les annulées.
  final List<Money> collected;
  final List<ShopJournalRow> rows;
  final bool fromCache;

  const ShopJournalPage({
    required this.situationAt,
    required this.from,
    required this.to,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.counts,
    required this.collected,
    required this.rows,
    this.fromCache = false,
  });

  int get totalPages => size <= 0 ? 0 : (totalElements / size).ceil();

  ShopJournalPage cached() => ShopJournalPage(
    situationAt: situationAt,
    from: from,
    to: to,
    page: page,
    size: size,
    totalElements: totalElements,
    counts: counts,
    collected: collected,
    rows: rows,
    fromCache: true,
  );

  @override
  List<Object?> get props => [
    situationAt,
    from,
    to,
    page,
    size,
    totalElements,
    counts,
    collected,
    rows,
    fromCache,
  ];
}
