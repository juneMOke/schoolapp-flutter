import 'package:equatable/equatable.dart';

/// Une échéance d'un frais pour un niveau : une ligne de `ref_fee_tariffs`
/// (contrat Finances v2 §1.1, une ligne par (frais, niveau, rang)).
class FeeInstallment extends Equatable {
  final String tariffId;

  /// Rang 1..n dans l'échéancier du (frais, niveau).
  final int rank;

  /// Le jour d'échéance, ramené à minuit (`SchoolTime.dueDay`) ; `null` si
  /// la ligne n'en porte pas.
  final DateTime? dueDay;

  final int amountInCents;

  const FeeInstallment({
    required this.tariffId,
    required this.rank,
    required this.dueDay,
    required this.amountInCents,
  });

  @override
  List<Object?> get props => [tariffId, rank, dueDay, amountInCents];
}

/// Un **frais** de l'année (`FeeItem`, contrat §1.1) : nom, nature, devise
/// unique (R1), et son échéancier **par niveau** (R2) — deux niveaux peuvent
/// différer (la classe isolée de R5).
class FeeItem extends Equatable {
  final String id;
  final String name;

  /// La nature (`TUITION`…), pour les agrégats et la section.
  final String feeCode;
  final String currency;
  final int sortOrder;

  /// Niveau → échéances vivantes (non archivées), rangées par rang.
  final Map<String, List<FeeInstallment>> byLevel;

  const FeeItem({
    required this.id,
    required this.name,
    required this.feeCode,
    required this.currency,
    required this.sortOrder,
    required this.byLevel,
  });

  List<FeeInstallment> installmentsOf(String levelId) =>
      byLevel[levelId] ?? const [];

  bool appliesTo(String levelId) => installmentsOf(levelId).isNotEmpty;

  @override
  List<Object?> get props => [id, name, feeCode, currency, sortOrder, byLevel];
}

/// Une nature de frais proposée à la saisie : son code et le titre que
/// l'école lui donne.
class FeeNature extends Equatable {
  final String code;
  final String label;

  const FeeNature({required this.code, required this.label});

  @override
  List<Object?> get props => [code, label];
}
