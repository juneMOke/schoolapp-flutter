import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les états d'un onglet (règle 10) : squelette au premier chargement,
/// erreur partagée, sinon la réponse — l'ancienne reste pendant un
/// rechargement.
class PalmaresFetchView<T> extends StatelessWidget {
  final PalmaresFetchStatus status;
  final T? value;
  final Failure? failure;
  final VoidCallback onRetry;
  final Widget Function(T value) builder;

  const PalmaresFetchView({
    super.key,
    required this.status,
    required this.value,
    required this.failure,
    required this.onRetry,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final current = value;
    if (status == PalmaresFetchStatus.failure && failure != null) {
      return ResultsDashboardErrorState(failure: failure!, onRetry: onRetry);
    }
    if (current == null) {
      return EteeloListSkeleton(
        rowCount: 6,
        semanticsLabel: AppLocalizations.of(context)!.rplLoading,
      );
    }
    return builder(current);
  }
}
