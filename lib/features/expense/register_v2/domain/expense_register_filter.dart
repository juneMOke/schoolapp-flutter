import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';

/// Le filtre « Visa » (R4) : les déclarations de la caisse, puis où en est
/// leur contrôle.
enum ExpenseVisaFilter {
  declared,
  toVisa,
  visaed,
  flagged;

  bool matches(Expense expense) {
    if (!expense.isDeclaration || !expense.isPaid) return false;
    return switch (this) {
      declared => true,
      toVisa => expense.visaStatus == ExpenseVisaStatus.pending,
      visaed => expense.visaStatus == ExpenseVisaStatus.visaed,
      flagged => expense.visaStatus == ExpenseVisaStatus.flagged,
    };
  }
}

/// Les filtres du Registre, combinés en ET après la période.
class ExpenseRegisterFilter extends Equatable {
  /// Vide = tous.
  final Set<String> typeIds;
  final ExpenseStatus? status;
  final ExpenseVisaFilter? visa;
  final String text;

  /// La caisse, la banque ou le compte mobile money : posée seulement par un
  /// renvoi du Tableau de bord.
  final ExpenseFundingSource? source;

  /// Une seule devise : posée par le même renvoi.
  final String? currency;

  const ExpenseRegisterFilter({
    this.typeIds = const {},
    this.status,
    this.visa,
    this.text = '',
    this.source,
    this.currency,
  });

  static const none = ExpenseRegisterFilter();

  bool get hasText => text.trim().isNotEmpty;

  bool get isActive =>
      typeIds.isNotEmpty ||
      status != null ||
      visa != null ||
      source != null ||
      currency != null ||
      hasText;

  ExpenseRegisterFilter withTypes(Set<String> value) => ExpenseRegisterFilter(
    typeIds: value,
    status: status,
    visa: visa,
    text: text,
    source: source,
    currency: currency,
  );

  ExpenseRegisterFilter toggleType(String id) => withTypes(
    typeIds.contains(id) ? ({...typeIds}..remove(id)) : {...typeIds, id},
  );

  /// La case d'une famille : tout, ou plus rien si tout était coché.
  ExpenseRegisterFilter toggleFamily(Set<String> ids) => withTypes(
    typeIds.containsAll(ids) ? typeIds.difference(ids) : {...typeIds, ...ids},
  );

  ExpenseRegisterFilter withStatus(ExpenseStatus? value) =>
      ExpenseRegisterFilter(
        typeIds: typeIds,
        status: value,
        visa: visa,
        text: text,
        source: source,
        currency: currency,
      );

  ExpenseRegisterFilter withVisa(ExpenseVisaFilter? value) =>
      ExpenseRegisterFilter(
        typeIds: typeIds,
        status: status,
        visa: value,
        text: text,
        source: source,
        currency: currency,
      );

  ExpenseRegisterFilter withoutSource() => ExpenseRegisterFilter(
    typeIds: typeIds,
    status: status,
    visa: visa,
    text: text,
    currency: currency,
  );

  ExpenseRegisterFilter withoutCurrency() => ExpenseRegisterFilter(
    typeIds: typeIds,
    status: status,
    visa: visa,
    text: text,
    source: source,
  );

  ExpenseRegisterFilter withText(String value) => ExpenseRegisterFilter(
    typeIds: typeIds,
    status: status,
    visa: visa,
    text: value,
    source: source,
    currency: currency,
  );

  /// La tuile qui correspond exactement au statut et au visa choisis (R2).
  ExpenseTile? get activeTile => switch ((status, visa)) {
    (ExpenseStatus.paid, null) => ExpenseTile.disbursed,
    (ExpenseStatus.approved, null) => ExpenseTile.toPay,
    (ExpenseStatus.pending, null) => ExpenseTile.pending,
    (null, ExpenseVisaFilter.toVisa) => ExpenseTile.toVisa,
    (null, ExpenseVisaFilter.flagged) => ExpenseTile.flagged,
    _ => null,
  };

  /// Une tuile bascule : la retoucher rend statut et visa libres. Types et
  /// recherche restent.
  ExpenseRegisterFilter toggleTile(ExpenseTile tile) {
    final off = activeTile == tile;
    return ExpenseRegisterFilter(
      typeIds: typeIds,
      text: text,
      source: source,
      currency: currency,
      status: off
          ? null
          : switch (tile) {
              ExpenseTile.disbursed => ExpenseStatus.paid,
              ExpenseTile.toPay => ExpenseStatus.approved,
              ExpenseTile.pending => ExpenseStatus.pending,
              ExpenseTile.toVisa || ExpenseTile.flagged => null,
            },
      visa: off
          ? null
          : switch (tile) {
              ExpenseTile.toVisa => ExpenseVisaFilter.toVisa,
              ExpenseTile.flagged => ExpenseVisaFilter.flagged,
              _ => null,
            },
    );
  }

  bool matches(Expense expense, ExpenseType? type) {
    if (typeIds.isNotEmpty && !typeIds.contains(expense.typeId)) return false;
    // Une ligne annulée ou à régulariser garde son ancien statut : elle ne
    // répond à aucun filtre de statut ni de visa.
    final outside = expense.isWithdrawn || expense.isDeclarationToRegularize;
    if (status != null && (outside || expense.status != status)) return false;
    if (visa != null && (outside || !visa!.matches(expense))) return false;
    if (source != null && expense.fundingSource != source) return false;
    if (currency != null && expense.currency != currency) return false;
    if (!hasText) return true;
    return SearchNormalizationHelper.contains(
      [
        expense.title,
        expense.supplier ?? '',
        expense.recordedByName ?? '',
        expense.number ?? '',
        expense.slipNumber ?? '',
        type?.label ?? '',
        type?.shortLabel ?? '',
        expense.description ?? '',
      ].join(' '),
      text.trim(),
    );
  }

  @override
  List<Object?> get props => [typeIds, status, visa, text, source, currency];
}
