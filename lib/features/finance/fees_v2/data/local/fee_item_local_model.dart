/// Une ligne de `ref_fee_items` (palier v207) : un frais de l'année, tel que
/// le bundle référentiel le sert (contrat Finances v2 §1.4).
class FeeItemLocalModel {
  final String id;
  final String academicYearId;
  final String name;
  final String feeCode;
  final String currency;
  final int sortOrder;
  final bool archived;
  final int updatedAt;

  const FeeItemLocalModel({
    required this.id,
    required this.academicYearId,
    required this.name,
    required this.feeCode,
    required this.currency,
    this.sortOrder = 0,
    this.archived = false,
    this.updatedAt = 0,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'academic_year_id': academicYearId,
    'name': name,
    'fee_code': feeCode,
    'currency': currency,
    'sort_order': sortOrder,
    'archived': archived ? 1 : 0,
    'updated_at': updatedAt,
  };

  factory FeeItemLocalModel.fromMap(Map<String, Object?> m) =>
      FeeItemLocalModel(
        id: m['id'] as String,
        academicYearId: (m['academic_year_id'] as String?) ?? '',
        name: m['name'] as String,
        feeCode: m['fee_code'] as String,
        currency: m['currency'] as String,
        sortOrder: (m['sort_order'] as int?) ?? 0,
        archived: (m['archived'] as int?) == 1,
        updatedAt: (m['updated_at'] as int?) ?? 0,
      );
}
