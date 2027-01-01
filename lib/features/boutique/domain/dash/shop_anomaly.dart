import 'package:equatable/equatable.dart';

/// Un écart que le serveur a accepté mais que la Direction doit voir.
/// [source] et [type] sont des codes ouverts : l'écran a un texte de repli.
class ShopAnomaly extends Equatable {
  final String id;
  final String source;
  final String type;
  final DateTime detectedAt;
  final String? saleId;
  final int? appliedInCents;
  final int? expectedInCents;

  /// Celle des deux prix ; `null` sans prix.
  final String? currency;
  final String? detail;

  const ShopAnomaly({
    required this.id,
    required this.source,
    required this.type,
    required this.detectedAt,
    required this.saleId,
    required this.appliedInCents,
    required this.expectedInCents,
    required this.currency,
    required this.detail,
  });

  @override
  List<Object?> get props => [
    id,
    source,
    type,
    detectedAt,
    saleId,
    appliedInCents,
    expectedInCents,
    currency,
    detail,
  ];
}
