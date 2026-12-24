import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';

/// Ce que la fenêtre d'une réception ou d'un comptage reçoit à l'ouverture.
class StockGestureRequest {
  final StockShelf shelf;

  /// Réception, ou comptage.
  final bool reception;
  final String? articleId;
  final bool canAdjust;
  final String? authorName;

  const StockGestureRequest({
    required this.shelf,
    required this.reception,
    this.articleId,
    required this.canAdjust,
    this.authorName,
  });
}

enum StockGestureStatus { editing, saving, saved }

class StockGestureState extends Equatable {
  final BoutiqueArticle? article;

  /// Le geste que l'enregistrement fera : un premier comptage est un stock de
  /// départ.
  final StockGestureKind kind;

  /// Ce qui est tapé par taille ; une taille absente n'est ni reçue ni
  /// comptée.
  final Map<String?, int> typed;
  final String supplier;
  final List<String> suppliers;
  final InventoryGapReason? reason;
  final StockGestureStatus status;
  final Failure? failure;

  const StockGestureState({
    this.article,
    required this.kind,
    this.typed = const {},
    this.supplier = '',
    this.suppliers = const [],
    this.reason,
    this.status = StockGestureStatus.editing,
    this.failure,
  });

  int get units => typed.values.fold(0, (sum, n) => sum + n);

  StockGestureState copyWith({
    Map<String?, int>? typed,
    String? supplier,
    List<String>? suppliers,
    InventoryGapReason? reason,
    StockGestureStatus? status,
    Failure? failure,
  }) => StockGestureState(
    article: article,
    kind: kind,
    typed: typed ?? this.typed,
    supplier: supplier ?? this.supplier,
    suppliers: suppliers ?? this.suppliers,
    reason: reason ?? this.reason,
    status: status ?? this.status,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    article,
    kind,
    typed,
    supplier,
    suppliers,
    reason,
    status,
    failure,
  ];
}
