import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';

/// Un instant du fil : ISO-8601 en UTC.
String boutiqueWireInstant(int ms) =>
    DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toIso8601String();

/// Le stock d'un produit dans une taille, tel que le serveur le tient
/// (contrat Boutique v2 §2 et §3.4).
class StockLevelDto {
  final String productId;
  final String? size;
  final int onHand;
  final int reserved;
  final int overdrawn;

  /// Le serveur ne sert une ligne que d'un produit ouvert (compté ou reçu) :
  /// sa présence suffit, aucun champ ne le dit.
  final bool opened;
  final String? countedAt;
  final int version;

  const StockLevelDto({
    required this.productId,
    this.size,
    this.onHand = 0,
    this.reserved = 0,
    this.overdrawn = 0,
    this.opened = true,
    this.countedAt,
    this.version = 0,
  });

  /// Sans produit ou sans quantité en rayon, la ligne est écartée ; le reste
  /// de la page passe.
  static StockLevelDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final productId = raw.text('productId');
    final onHand = raw.integer('onHand');
    if (productId == null || onHand == null) return null;
    return StockLevelDto(
      productId: productId,
      size: raw.text('size'),
      onHand: onHand,
      reserved: raw.integer('reserved') ?? 0,
      overdrawn: raw.integer('overdrawn') ?? 0,
      opened: raw.flag('opened') ?? true,
      countedAt: raw.instant('countedAt'),
      version: raw.integer('version') ?? 0,
    );
  }

  static List<StockLevelDto> listOf(Object? raw) =>
      raw is List ? [for (final item in raw) ?tryParse(item)] : const [];
}

/// Page du flux `boutique.stock-levels`.
class StockLevelPageDto extends ParsedKeysetPage<StockLevelDto> {
  StockLevelPageDto._(ParsedKeysetPage<StockLevelDto> parsed)
    : super(items: parsed.items, page: parsed.page, skipped: parsed.skipped);

  factory StockLevelPageDto.fromJson(Map<String, dynamic> json) =>
      StockLevelPageDto._(
        ParsedKeysetPage.fromJson(json, StockLevelDto.tryParse),
      );
}

/// Le sort d'un élément de lot (remise ou geste de stock).
class BoutiqueLotResult {
  final String id;
  final bool applied;
  final String? code;
  final bool retryable;
  final String? anomaly;
  final List<StockLevelDto> stockLevels;

  const BoutiqueLotResult({
    required this.id,
    required this.applied,
    this.code,
    this.retryable = false,
    this.anomaly,
    this.stockLevels = const [],
  });

  static BoutiqueLotResult? _tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final status = raw.text('status');
    if (id == null || status == null) return null;
    return BoutiqueLotResult(
      id: id,
      applied: status == 'APPLIED',
      code: raw.text('code'),
      retryable: raw.flag('retryable') ?? false,
      anomaly: raw.text('anomaly'),
      stockLevels: StockLevelDto.listOf(raw['stockLevels']),
    );
  }

  /// Les résultats d'une réponse, qu'elle soit une liste ou `{results: […]}`.
  static List<BoutiqueLotResult> listOf(Object? body) {
    final raw = body is Map ? body['results'] : body;
    return raw is List ? [for (final item in raw) ?_tryParse(item)] : const [];
  }
}
