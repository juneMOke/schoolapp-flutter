import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/states/finance_stats_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'erreur de la liste des paiements (règle 10). Le 403 a son texte propre —
/// les chiffres restent visibles, seuls les noms manquent — et ne propose
/// jamais « Réessayer » ; le reste suit l'anatomie commune du pilotage.
class FeesPaymentsErrorState extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const FeesPaymentsErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  static bool isForbidden(Failure? failure) =>
      failure != null &&
      EteeloErrorType.fromFailure(failure) == EteeloErrorType.forbidden;

  @override
  Widget build(BuildContext context) {
    if (isForbidden(failure)) {
      final l10n = AppLocalizations.of(context)!;
      return EteeloErrorResult(
        type: EteeloErrorType.forbidden,
        title: l10n.feesPaymentsForbiddenTitle,
        message: l10n.feesPaymentsForbidden,
      );
    }
    return FinanceStatsResultsErrorState(failure: failure, onRetry: onRetry);
  }
}
