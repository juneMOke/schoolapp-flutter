import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/decimal_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';
import 'package:school_app_flutter/features/finance/domain/rules/charge_cascade_allocation.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_conversion.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_payment_plan.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_reconciliation.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/finance_offline_enums.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

/// Compose un [RecordPaymentDraft] depuis les frais cochés au guichet v2,
/// par les règles de [CounterConversion] (contrat Finances v2 §2.2).
///
/// - Même devise : une ligne de perçu d'identité par devise.
/// - Frais en $ réglés en FC, montants à imputer : **une** règle A sur leur
///   total (un seul arrondi au 500 FC, borné à 250 FC).
/// - Frais en $, montant versé en FC : une règle A bis par ligne (sa propre
///   ligne de perçu), ou la règle A si le versé couvre tout le reste.
/// - Frais en FC réglés en $ : **une** règle B sur leur total (dollar entier
///   supérieur, un seul rendu en francs, taux inverse exact).
/// - Mobile money : identité seulement (devise du frais, taux 1).
abstract final class CounterPaymentPlanner {
  static Either<Failure, CounterPaymentPlan> plan(CounterPaymentRequest r) {
    final lines = [
      for (final line in r.lines)
        if (line.amountInCents > 0) line,
    ];
    if (lines.isEmpty) {
      return const Left(ValidationFailure('Aucun montant à encaisser.'));
    }
    final mobileMoney = r.method == PaymentMethod.mobileMoney;

    final allocations = <AllocationDraft>[];
    final identity = <String, int>{};
    final deposits = <TenderDraft>[];
    var dollarsInFrancs = 0; // A : centimes de $ réglés en francs
    var francsInDollars = 0; // B : centimes de FC réglés en dollars
    int? rate;

    for (final line in lines) {
      final fee = CurrencyCode.normalize(line.feeCurrency);
      final paid = CurrencyCode.normalize(line.paidCurrency);
      var allocated = line.amountInCents;

      if (fee == paid) {
        if (line.amountKind == CounterAmountKind.tendered &&
            allocated > line.remainingInCents) {
          allocated = line.remainingInCents;
        }
        identity[fee] = (identity[fee] ?? 0) + allocated;
      } else {
        if (mobileMoney) {
          return const Left(
            CounterRefusalFailure(
              CounterRefusal.mobileMoneyConversionNotAllowed,
            ),
          );
        }
        if (line.rateMicros <= 0 || (rate != null && rate != line.rateMicros)) {
          return const Left(
            CounterRefusalFailure(CounterRefusal.invalidExchangeRate),
          );
        }
        rate = line.rateMicros;
        final dollarFee = fee == CurrencyCode.usd && paid == CurrencyCode.cdf;
        final francFee = fee == CurrencyCode.cdf && paid == CurrencyCode.usd;
        if (!dollarFee && !francFee) {
          return Left(
            ValidationFailure('Conversion $paid → $fee non offerte.'),
          );
        }
        if (francFee) {
          if (line.amountKind == CounterAmountKind.tendered) {
            // B bis : un acompte en dollars (arbitrage du 18/12).
            final deposit = CounterConversion.dollarDeposit(
              line.amountInCents,
              line.remainingInCents,
              line.rateMicros,
            );
            allocated = deposit.allocationCdfCents;
            if (!deposit.fits) {
              return const Left(
                ValidationFailure('Ni acompte ni dollar entier.'),
              );
            }
            if (allocated <= 0) {
              return const Left(
                ValidationFailure('Montant versé trop faible.'),
              );
            }
            if (deposit.asB) {
              francsInDollars += allocated;
            } else {
              deposits.add(
                TenderDraft(
                  amountInCents: deposit.givenUsdCents,
                  currency: CurrencyCode.usd,
                  pivotCurrency: CurrencyCode.cdf,
                  rateMicros: DecimalRate.tryParse(
                    deposit.tenderRate,
                  )!.roundedMicros,
                  rateText: deposit.tenderRate,
                ),
              );
            }
          } else {
            francsInDollars += allocated;
          }
        } else if (line.amountKind == CounterAmountKind.allocated) {
          dollarsInFrancs += allocated;
        } else {
          final deposit = CounterConversion.francDeposit(
            line.amountInCents,
            line.remainingInCents,
            line.rateMicros,
          );
          allocated = deposit.allocationUsdCents;
          if (allocated <= 0) {
            return const Left(ValidationFailure('Montant versé trop faible.'));
          }
          final whole = CounterConversion.francsForDollars(
            line.remainingInCents,
            line.rateMicros,
          ).collectedCdfCents;
          if (deposit.settles && deposit.collectedCdfCents == whole) {
            // Le versé couvre le perçu de A : règle A, l'excédent se rend sur
            // place, hors du versement. Un versé qui solde sans l'atteindre
            // (la valeur exacte, sous l'arrondi) garde sa propre ligne : le
            // tiroir n'a reçu que lui.
            dollarsInFrancs += allocated;
          } else {
            deposits.add(
              TenderDraft(
                amountInCents: deposit.collectedCdfCents,
                currency: CurrencyCode.cdf,
                pivotCurrency: CurrencyCode.usd,
                rateMicros: line.rateMicros,
                roundingInCents: deposit.roundingCdfCents,
              ),
            );
          }
        }
      }
      final split = _allocationsOf(line, allocated, fee);
      // La cascade ne perd rien : un montant au-delà des tranches encaisserait
      // de l'argent que personne n'a imputé.
      if (split.fold(0, (s, a) => s + a.amountInCents) != allocated) {
        return const Left(ValidationFailure('Montant au-delà du reste.'));
      }
      allocations.addAll(split);
    }

    final currencies = identity.keys.toList()..sort();
    final tenders = <TenderDraft>[
      for (final currency in currencies)
        if (identity[currency]! > 0)
          TenderDraft(
            amountInCents: identity[currency]!,
            currency: currency,
            pivotCurrency: currency,
          ),
    ];
    if (dollarsInFrancs > 0) {
      final a = CounterConversion.francsForDollars(dollarsInFrancs, rate!);
      tenders.add(
        TenderDraft(
          amountInCents: a.collectedCdfCents,
          currency: CurrencyCode.cdf,
          pivotCurrency: CurrencyCode.usd,
          rateMicros: rate,
          roundingInCents: a.roundingCdfCents,
        ),
      );
    }
    tenders.addAll(deposits);
    Money? change;
    if (francsInDollars > 0) {
      final b = CounterConversion.dollarsForFrancs(francsInDollars, rate!);
      tenders.add(
        TenderDraft(
          amountInCents: b.givenUsdCents,
          currency: CurrencyCode.usd,
          pivotCurrency: CurrencyCode.cdf,
          rateMicros: DecimalRate.tryParse(b.tenderRate)!.roundedMicros,
          rateText: b.tenderRate,
          roundingInCents: b.roundingCdfCents,
        ),
      );
      if (b.changeCdfCents > 0) {
        change = Money(b.changeCdfCents, CurrencyCode.cdf);
      }
    }

    // Un reste de moins de 250 FC s'arrondit à zéro franc : rien n'entrerait
    // dans le tiroir, et le serveur n'en verrait aucune ligne.
    if (tenders.any((t) => t.amountInCents <= 0)) {
      return const Left(ValidationFailure('Montant versé trop faible.'));
    }

    final draft = RecordPaymentDraft(
      studentId: r.studentId,
      academicYearId: r.academicYearId,
      method: r.method.apiValue,
      paidAt: r.paidAt,
      payerFirstName: r.payerFirstName,
      payerLastName: r.payerLastName,
      payerMiddleName: r.payerMiddleName,
      payerPhoneNumber: r.payerPhoneNumber,
      payerRelationship: r.payerRelationship,
      mobileMoneyOperator: mobileMoney ? r.mobileMoneyOperator : null,
      externalReference: r.externalReference,
      tenders: tenders,
      changeGiven: [?change],
      allocations: allocations,
    );

    // Le verdict du serveur, dès l'aperçu : la référence d'un mobile money
    // n'y est pas exigée (l'écran la saisit après), l'écriture l'exigera.
    final refusal = CounterReconciliation.verdict(
      method: draft.method,
      allocations: [
        for (final a in allocations) Money.parse(a.amountInCents, a.currency),
      ],
      tenders: tenders,
      changeGiven: draft.changeGiven,
      checkReference: false,
    );
    if (refusal != null) return Left(CounterRefusalFailure(refusal));

    final collected = <String, int>{};
    for (final tender in tenders) {
      collected[tender.currency] =
          (collected[tender.currency] ?? 0) + tender.amountInCents;
    }
    return Right(
      CounterPaymentPlan(
        draft: draft,
        collected: [
          for (final entry in collected.entries) Money(entry.value, entry.key),
        ],
        changeGiven: change,
      ),
    );
  }

  /// Ce que [allocated] règle : la créance de la ligne, ou ses tranches en
  /// cascade, la plus ancienne d'abord. Une tranche que la cascade n'atteint
  /// pas ne part pas.
  static List<AllocationDraft> _allocationsOf(
    CounterFeeLine line,
    int allocated,
    String currency,
  ) {
    if (line.installments.isEmpty) {
      return [
        AllocationDraft(
          studentChargeId: line.studentChargeId,
          feeTariffId: line.feeTariffId,
          feeCode: line.feeCode,
          studentChargeLabel: line.label,
          amountInCents: allocated,
          currency: currency,
        ),
      ];
    }
    final cents = cascadeAllocation(
      amountInCents: allocated,
      remainingInCents: [for (final i in line.installments) i.remainingInCents],
    );
    return [
      for (final (index, i) in line.installments.indexed)
        if (cents[index] > 0)
          AllocationDraft(
            studentChargeId: i.studentChargeId,
            feeTariffId: i.feeTariffId,
            feeCode: line.feeCode,
            studentChargeLabel: i.label,
            amountInCents: cents[index],
            currency: currency,
          ),
    ];
  }
}
