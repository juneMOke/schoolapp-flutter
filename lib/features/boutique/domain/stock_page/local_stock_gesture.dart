import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';

/// Une réception ou un comptage fait sur ce poste, que le serveur n'a pas
/// encore pris ([refusedBecause] `null`) ou qu'il a refusé.
class LocalStockGesture extends Equatable {
  final String id;
  final StockGestureKind kind;
  final String articleId;
  final String articleLabel;
  final DateTime recordedAt;
  final String? authorName;
  final List<StockGestureSize> sizes;
  final bool refused;

  /// Le code du refus, ou la cause écrite par la file.
  final String? refusedBecause;

  const LocalStockGesture({
    required this.id,
    required this.kind,
    required this.articleId,
    required this.articleLabel,
    required this.recordedAt,
    this.authorName,
    this.sizes = const [],
    this.refused = false,
    this.refusedBecause,
  });

  int get units => sizes.fold(0, (sum, size) => sum + size.quantity);

  @override
  List<Object?> get props => [
    id,
    kind,
    articleId,
    articleLabel,
    recordedAt,
    authorName,
    sizes,
    refused,
    refusedBecause,
  ];
}
