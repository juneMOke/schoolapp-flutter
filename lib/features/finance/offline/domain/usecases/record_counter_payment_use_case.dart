import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_payment_plan.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_payment_planner.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_payment_use_case.dart';

export 'package:school_app_flutter/features/finance/domain/rules/counter_payment_plan.dart';

/// L'encaissement du guichet v2 (contrat Finances v2 §2), pour l'écran.
///
/// L'écran décrit les frais cochés ([CounterPaymentRequest], une
/// [CounterFeeLine] par tranche) ; ce cas d'usage en compose le versement
/// (conversions A, A bis et B, arrondi au 500 FC, monnaie rendue, mobile
/// money) puis l'écrit par [RecordPaymentUseCase] : mêmes gardes, même reçu
/// (UN numéro, plages par appareil), même outbox.
///
/// ## Deux appels
///
/// - [plan] — pur, synchrone, sans rien écrire : l'aperçu (ce que le parent
///   remet par devise, la monnaie à rendre) et le verdict du serveur, rendu
///   avant l'écriture. La référence d'un mobile money n'y est pas exigée.
/// - [call] — compose puis écrit ; rend l'id du versement.
///
/// ## Les refus (`Left`)
///
/// - [CounterRefusalFailure] : ce que le serveur refuserait en 422 (dont
///   `MOBILE_MONEY_REFERENCE_REQUIRED` à l'écriture) ; à dire par
///   `counterRefusalLabel`.
/// - `CashRegisterClosedFailure` : la caisse d'une devise **perçue** est close
///   aujourd'hui (le rendu en francs, lui, ne retient jamais l'encaissement ;
///   le mobile money n'entre jamais en caisse).
/// - `LevelCorrectionHoldFailure`, `ValidationFailure` (rien à encaisser,
///   conversion non offerte), `StorageFailure`.
class RecordCounterPaymentUseCase {
  final RecordPaymentUseCase _record;

  const RecordCounterPaymentUseCase(this._record);

  /// L'aperçu et le verdict, sans rien écrire.
  Either<Failure, CounterPaymentPlan> plan(CounterPaymentRequest request) =>
      CounterPaymentPlanner.plan(request);

  /// Compose et écrit le versement ; rend son id (uuid client).
  Future<Either<Failure, String>> call(CounterPaymentRequest request) => plan(
    request,
  ).fold((failure) async => Left(failure), (plan) => _record(plan.draft));
}
