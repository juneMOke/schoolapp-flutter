import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les refus de la fenêtre (R3) : ceux que la tablette voit avant d'envoyer,
/// et ceux du serveur (`detailCode` du contrat §1.3, puis la famille).
abstract final class FeeEditorMessages {
  static String problem(
    FeeDraftProblem p,
    AppLocalizations l10n, {
    required String yearName,
    required int sumCents,
    required int totalCents,
    required String currency,
  }) => switch (p) {
    FeeDraftProblem.nameRequired => l10n.finFeesErrName,
    FeeDraftProblem.totalRequired => l10n.finFeesErrTotal,
    FeeDraftProblem.ranksInvalid => l10n.finFeesErrRanks,
    FeeDraftProblem.dateRequired => l10n.finFeesErrDate,
    FeeDraftProblem.dateOutOfYear => l10n.finFeesErrOutOfYear(yearName),
    FeeDraftProblem.notOrdered => l10n.finFeesErrOrder,
    FeeDraftProblem.amountRequired => l10n.finFeesErrAmount,
    FeeDraftProblem.sumMismatch => l10n.finFeesErrSum(
      MoneyFormat.compact(Money(sumCents, currency)),
      MoneyFormat.compact(Money(totalCents, currency)),
    ),
    FeeDraftProblem.levelsRequired => l10n.finFeesErrLevels,
  };

  /// Le refus du serveur ; `null` si [failure] est absent.
  static String? failure(
    Failure? failure,
    AppLocalizations l10n, {
    required String yearName,
    required String currency,
  }) {
    if (failure == null) return null;
    if (failure is ApiValidationFailure) {
      final known = _detail(failure, l10n, yearName, currency);
      if (known != null) return known;
    }
    return switch (failure) {
      NetworkFailure() => l10n.finFeesErrNetwork,
      UnauthorizedFailure() => l10n.finFeesErrForbidden,
      InvalidCredentialsFailure() || AuthFailure() => l10n.finFeesErrSession,
      // 404 `FEE_ITEM_NOT_FOUND` (avenant B1) : le frais, ou le frais sur
      // ce niveau. L'intercepteur réduit tout 404 à [NotFoundFailure].
      NotFoundFailure() => l10n.finFeesErrNotFound,
      _ => l10n.finFeesErrServer,
    };
  }

  /// Le code incident d'un 500, s'il y en a un.
  static String? incident(Failure? failure, AppLocalizations l10n) {
    final id = failure is ApiServerFailure ? failure.incidentId : null;
    return id == null || id.isEmpty ? null : l10n.finFeesErrIncident(id);
  }

  static String? _detail(
    ApiValidationFailure f,
    AppLocalizations l10n,
    String yearName,
    String currency,
  ) {
    int cents(String key) => (f.details?[key] as num?)?.toInt() ?? 0;
    return switch (f.detailCode) {
      'FEE_NAME_REQUIRED' => l10n.finFeesErrName,
      'FEE_TOTAL_REQUIRED' => l10n.finFeesErrTotal,
      'INSTALLMENT_DATE_REQUIRED' => l10n.finFeesErrDate,
      'INSTALLMENT_OUT_OF_YEAR' => l10n.finFeesErrOutOfYear(yearName),
      'INSTALLMENTS_NOT_ORDERED' => l10n.finFeesErrOrder,
      'INSTALLMENT_AMOUNT_REQUIRED' => l10n.finFeesErrAmount,
      'INSTALLMENTS_SUM_MISMATCH' => l10n.finFeesErrSum(
        MoneyFormat.compact(Money(cents('sum'), currency)),
        MoneyFormat.compact(Money(cents('total'), currency)),
      ),
      'LEVELS_REQUIRED' => l10n.finFeesErrLevels,
      'FEE_CURRENCY_LOCKED' => l10n.finFeesErrCurrencyLocked,
      // Avenant B1 (A5).
      'FEE_CODE_LOCKED' => l10n.finFeesErrCodeLocked,
      'INSTALLMENT_RANKS_INVALID' => l10n.finFeesErrRanks,
      'ACADEMIC_YEAR_REQUIRED' => l10n.finFeesErrYearRequired,
      'UNKNOWN_SCHOOL_LEVEL' => l10n.finFeesErrUnknownLevel,
      'DUPLICATE_LEVEL' => l10n.finFeesErrDuplicateLevel,
      _ => null,
    };
  }
}
