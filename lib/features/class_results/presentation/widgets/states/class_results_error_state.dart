import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'erreur de Résultats par classe, sur l'anatomie partagée (règle 10) :
/// réseau, 401, 403 (jamais « Réessayer »), 500. Deux refus métier se
/// disent sans alarme : la classe introuvable (404) et le barème sans cours
/// (`422 NO_COURSE`).
class ClassResultsErrorState extends StatelessWidget {
  static const noCourse = 'NO_COURSE';

  final Failure failure;
  final VoidCallback? onRetry;
  final VoidCallback? onReconnect;
  final VoidCallback? onContactAdmin;

  /// La fiche : un 404 dit que l'élève n'est plus dans la classe.
  final bool sheet;

  const ClassResultsErrorState({
    super.key,
    required this.failure,
    this.onRetry,
    this.onReconnect,
    this.onContactAdmin,
    this.sheet = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = this.failure;
    if (failure is NotFoundFailure) {
      return EteeloEmptyResult(
        medallionIcon: Icons.search_off_outlined,
        label: sheet ? l10n.rclSheetNotInClass : l10n.rclClassNotFound,
        fullWidthCard: true,
      );
    }
    if (failure is ApiValidationFailure && failure.detailCode == noCourse) {
      return EteeloEmptyResult(
        medallionIcon: Icons.menu_book_outlined,
        label: l10n.rclNoCourseTitle,
        description: l10n.rclNoCourseMessage,
        fullWidthCard: true,
      );
    }
    return ResultsDashboardErrorState(
      failure: failure,
      onRetry: onRetry,
      onReconnect: onReconnect,
      onContactAdmin: onContactAdmin,
      forbiddenMessage: l10n.rcvForbidden,
    );
  }
}
