import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La dernière réponse gardée pour cette question, datée et dite comme telle :
/// hors ligne, ou le temps que le serveur réponde ([updating]). Clôture et
/// listes d'élèves demandent le réseau.
class ResultsOfflineNote extends StatelessWidget {
  final DateTime at;
  final bool updating;

  const ResultsOfflineNote({
    super.key,
    required this.at,
    this.updating = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = ResultsFormat.instant(context, at);
    return DashboardOfflineNote(
      icon: updating ? Icons.sync_rounded : Icons.cloud_off_outlined,
      message: updating
          ? l10n.rtbUpdatingCopy(date)
          : l10n.rtbOfflineCopy(date),
    );
  }
}
