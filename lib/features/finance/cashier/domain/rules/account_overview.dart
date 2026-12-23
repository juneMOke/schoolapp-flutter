import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';

/// Une tranche vue depuis « Où en est {prénom} ? ».
class AccountDue {
  final AccountFee fee;
  final AccountInstallment installment;

  /// Jours depuis l'échéance ; 0 le jour même.
  final int daysLate;

  const AccountDue(this.fee, this.installment, this.daysLate);
}

/// Ce que le compte répond d'abord (R3, R4) : l'état, les retards, ce qui est
/// à régler maintenant, les prochaines échéances, et les trois totaux par
/// devise — jamais additionnés entre devises.
class AccountOverview {
  final AccountStanding standing;

  /// Les tranches échues non payées, la plus ancienne d'abord.
  final List<AccountDue> late;

  /// Les deux prochaines tranches à venir.
  final List<AccountDue> upcoming;
  final MoneyBag dueNow;
  final MoneyBag cost;
  final MoneyBag paid;
  final MoneyBag remaining;

  const AccountOverview._({
    required this.standing,
    required this.late,
    required this.upcoming,
    required this.dueNow,
    required this.cost,
    required this.paid,
    required this.remaining,
  });

  static const upcomingShown = 2;

  factory AccountOverview.of(List<AccountFee> fees, DateTime today) {
    final late = <AccountDue>[];
    final upcoming = <AccountDue>[];
    final facts = <InstallmentFacts>[];
    for (final fee in fees) {
      for (final i in fee.installments) {
        facts.add(i.facts);
        if (i.remainingCents == 0) continue;
        if (InstallmentStanding.isDue(i.facts, today)) {
          late.add(
            AccountDue(fee, i, InstallmentStanding.daysLate(i.facts, today)),
          );
        } else {
          upcoming.add(AccountDue(fee, i, 0));
        }
      }
    }
    int byDue(AccountDue a, AccountDue b) =>
        (a.installment.dueAt ?? '￿').compareTo(b.installment.dueAt ?? '￿');
    late.sort(byDue);
    upcoming.sort(byDue);
    MoneyBag sum(int Function(AccountFee) of) =>
        MoneyBag.of([for (final f in fees) Money(of(f), f.currency)]);
    return AccountOverview._(
      standing: InstallmentStanding.accountOf(facts, today),
      late: late,
      upcoming: upcoming.take(upcomingShown).toList(),
      dueNow: MoneyBag.of([
        for (final d in late)
          Money(d.installment.remainingCents, d.installment.currency),
      ]),
      cost: sum((f) => f.costCents),
      paid: sum((f) => f.paidCents),
      remaining: sum((f) => f.remainingCents),
    );
  }

  /// « 15 % du total » (D3). Une seule devise : payé ÷ coût. Dollars et
  /// francs : les francs sont ramenés en dollars au taux du jour [usdToCdf],
  /// pour ce pourcentage seulement — aucun montant n'est jamais converti.
  /// Sans taux, `null` : le pourcentage se tait.
  int? paidPercent(ExchangeRate? usdToCdf) {
    final currencies = {for (final m in cost.entries) m.currency};
    if (currencies.isEmpty) return null;
    if (currencies.length == 1) {
      final c = currencies.single;
      final total = cost.amountIn(c)?.amountInCents ?? 0;
      if (total == 0) return null;
      return _percent(paid.amountIn(c)?.amountInCents ?? 0, total);
    }
    if (usdToCdf == null || usdToCdf.rateMicros <= 0) return null;
    int inUsd(MoneyBag bag) {
      var cents = 0;
      for (final m in bag.entries) {
        cents += m.currency == CurrencyCode.cdf
            ? m.amountInCents * ExchangeRate.scale ~/ usdToCdf.rateMicros
            : m.amountInCents;
      }
      return cents;
    }

    final total = inUsd(cost);
    return total == 0 ? null : _percent(inUsd(paid), total);
  }

  /// Arrondi, sans jamais dire 100 % tant qu'il reste à payer, ni 0 % dès
  /// qu'un versement est entré.
  static int _percent(int paid, int total) {
    if (paid >= total) return 100;
    if (paid <= 0) return 0;
    return (paid * 100 / total).round().clamp(1, 99);
  }
}
