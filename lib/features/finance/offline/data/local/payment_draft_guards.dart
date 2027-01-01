import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_reconciliation.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

/// Les gardes money-grade d'un brouillon d'encaissement, avant toute écriture.
///
/// Partagées par l'encaissement et le remplaçant d'une correction, via
/// `PaymentComposer`. Rendent les lignes de perçu à écrire — celles du
/// brouillon, ou l'identité quand il n'en porte pas.
abstract final class PaymentDraftGuards {
  static Either<Failure, List<TenderDraft>> check(RecordPaymentDraft draft) {
    // Invariant FRONT §6 step7 / §8 : le total du paiement = Σ des
    // allocations — **devise par devise**.
    //
    // Le serveur a resserré `ALLOCATION_SUM_MISMATCH` : un total juste
    // globalement mais mal réparti est désormais refusé. La comparaison
    // scalaire d'avant laissait passer 1 000 $ + 2 000 FC déclarés contre
    // 2 000 $ + 1 000 FC imputés — le total « collait », la répartition non.
    // Le 422 tombait alors sur de l'argent physiquement reçu, reçu déjà
    // imprimé, et l'immobilisait en SYNC_ERROR. Ce fail-fast LOCAL est ce qui
    // l'empêche d'arriver.
    final allocationsBag = MoneyBag.sumBy(
      draft.allocations,
      (a) => Money.parse(a.amountInCents, a.currency),
    );
    final declaredBag = draft.amounts ?? allocationsBag;

    if (declaredBag != allocationsBag) {
      return Left(
        ValidationFailure(
          'Total du paiement ($declaredBag) ≠ somme des allocations '
          '($allocationsBag), devise par devise.',
        ),
      );
    }

    // Un versement à deux devises est un cas NOMINAL : c'est un acte de
    // guichet, donc un versement, un reçu, une notification — pas deux.
    //
    // Reste le refus du versement vide : rien à encaisser n'est pas un
    // encaissement.
    if (allocationsBag.isEmpty || allocationsBag.isAllZero) {
      return const Left(ValidationFailure('Aucun montant à encaisser.'));
    }

    // SECONDE garde, et elle porte sur autre chose que la première.
    //
    // Celle du dessus compare de l'imputé à de l'imputé — `amounts` est en
    // devise de créance — et reste juste quoi qu'il arrive. Celle-ci confronte
    // ce qui est entré dans le TIROIR à ce qui a été imputé, via le taux :
    // sans elle, encaisser 100 000 FC pour une créance de 50 $ quand le taux
    // du jour en vaut 145 000 laisse la créance éteinte, la caisse cohérente,
    // et 45 000 FC partis — invisible à tout contrôle existant.
    //
    // `null` = le parent a réglé dans la devise de la créance : l'identité,
    // c'est-à-dire le cas courant, qui ne coûte aucune arithmétique.
    final tenderDrafts =
        draft.tenders ?? TenderComposition.identityFor(allocationsBag.entries);
    if (draft.isCounterV2) {
      // Le guichet v2 (arrondi, rendu, taux exact, mobile money) : le verdict
      // du serveur, rendu ici, pour qu'un 422 — TERMINAL sur de l'argent déjà
      // pris et un reçu déjà imprimé — n'arrive jamais jusqu'à lui. Le rendu
      // tient en une entrée au plus (`@Size(max = 1)` du serveur).
      final refusal = draft.changeGiven.length > 1
          ? CounterRefusal.changeGivenNotAllowed
          : CounterReconciliation.verdict(
              method: draft.method,
              allocations: allocationsBag.entries,
              tenders: tenderDrafts,
              changeGiven: draft.changeGiven,
              externalReference: draft.externalReference?.trim(),
            );
      if (refusal != null) return Left(CounterRefusalFailure(refusal));
    } else {
      // Un versement d'avant la v2 garde son juge, donc son verdict.
      final violation = TenderComposition.check(
        allocations: allocationsBag.entries,
        tenders: tenderDrafts,
      );
      if (violation != null) {
        return Left(ValidationFailure(violation.message));
      }
    }

    return Right(tenderDrafts);
  }
}
