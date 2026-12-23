import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';

/// Ce que l'agent a tapé pour un frais converti : la valeur à régler
/// (dans la devise du frais) ou ce que le parent donne (dans l'autre).
enum CollectDriver { value, given }

/// Un frais ouvert de l'encaissement (R5) : coché ou non, payé dans quelle
/// devise, et pour combien.
///
/// Une ligne par **frais**, pas par tranche (demande du 2026-12-23, la logique
/// de la v1) : l'agent coche « Frais de scolarité », tape un montant, et la
/// cascade le répartit sur les tranches, de la plus ancienne à la plus
/// récente (`CollectOutcome.shares`).
class CollectLine extends Equatable {
  final AccountFee fee;

  /// Les tranches qui ont un reste, dans l'ordre où elles se soldent.
  final List<AccountInstallment> installments;

  /// Ce qui est échu (le jour même compris), en centimes : la part que
  /// « Encaisser ces retards » propose. Au-dessus de zéro, le frais se range
  /// sous « À régler maintenant ».
  final int dueCents;
  final bool checked;

  /// La devise dans laquelle le parent paie ce frais.
  final String payIn;

  /// Ce qui a été tapé, en centimes : dans la devise du frais si [driver]
  /// vaut [CollectDriver.value], dans [payIn] sinon. `null` = « Tout ».
  final int? typedCents;
  final CollectDriver driver;

  const CollectLine({
    required this.fee,
    required this.installments,
    this.dueCents = 0,
    this.checked = false,
    required this.payIn,
    this.typedCents,
    this.driver = CollectDriver.value,
  });

  /// La ligne d'un frais au jour [today], au montant proposé ; `null` quand
  /// il est soldé.
  static CollectLine? of(AccountFee fee, DateTime today) {
    final open = [
      for (final (index, i) in fee.installments.indexed)
        if (i.remainingCents > 0) (index, i),
    ]..sort(_oldestFirst);
    if (open.isEmpty) return null;
    var due = 0;
    for (final (_, i) in open) {
      if (InstallmentStanding.isDue(i.facts, today)) due += i.remainingCents;
    }
    final line = CollectLine(
      fee: fee,
      installments: [for (final (_, i) in open) i],
      dueCents: due,
      payIn: fee.currency,
    );
    return line.copyWith(typedCents: line.proposedCents);
  }

  /// L'échéance, puis le rang, puis l'ordre du compte : jamais un ordre
  /// laissé au hasard du tri, la cascade impute de l'argent dessus.
  static int _oldestFirst(
    (int, AccountInstallment) a,
    (int, AccountInstallment) b,
  ) {
    final byDue = compareDue(a.$2.dueAt, b.$2.dueAt);
    if (byDue != 0) return byDue;
    final byRank = (a.$2.rank ?? 0).compareTo(b.$2.rank ?? 0);
    return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
  }

  /// Sans échéance : après toutes les autres.
  static int compareDue(String? a, String? b) =>
      (a ?? '\uFFFF').compareTo(b ?? '\uFFFF');

  String get key => fee.key;
  String get feeCurrency => fee.currency;
  bool get due => dueCents > 0;
  bool get converted => payIn != feeCurrency;

  /// Plusieurs tranches ouvertes : le montant se répartit.
  bool get splits => installments.length > 1;
  int get remainingCents =>
      installments.fold(0, (s, i) => s + i.remainingCents);

  /// Le montant posé d'avance : la part échue quand le frais n'est échu
  /// qu'en partie, « Tout » (`null`) sinon.
  int? get proposedCents => due && dueCents < remainingCents ? dueCents : null;

  CollectLine copyWith({
    bool? checked,
    String? payIn,
    int? typedCents,
    bool clearTyped = false,
    CollectDriver? driver,
  }) => CollectLine(
    fee: fee,
    installments: installments,
    dueCents: dueCents,
    checked: checked ?? this.checked,
    payIn: payIn ?? this.payIn,
    typedCents: clearTyped ? typedCents : typedCents ?? this.typedCents,
    driver: driver ?? this.driver,
  );

  @override
  List<Object?> get props => [
    fee.key,
    installments,
    dueCents,
    checked,
    payIn,
    typedCents,
    driver,
  ];
}
