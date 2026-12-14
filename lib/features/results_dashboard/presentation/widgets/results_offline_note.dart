import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Hors ligne, la dernière réponse gardée pour cette question : datée, et
/// dite comme telle. Clôture et listes d'élèves demandent le réseau.
class ResultsOfflineNote extends StatelessWidget {
  final DateTime at;

  const ResultsOfflineNote({super.key, required this.at});

  @override
  Widget build(BuildContext context) => DashboardOfflineNote(
    message: AppLocalizations.of(
      context,
    )!.rtbOfflineCopy(ResultsFormat.instant(context, at)),
  );
}
