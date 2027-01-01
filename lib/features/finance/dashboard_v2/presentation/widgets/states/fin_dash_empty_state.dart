import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Aucun encaissement · {période} » (§5, capture 27) : la période se
/// relâche en un geste, vers l'année scolaire.
class FinDashEmptyState extends StatelessWidget {
  final String period;
  final VoidCallback? onSchoolYear;

  const FinDashEmptyState({super.key, required this.period, this.onSchoolYear});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.finDashEmptyTitle(period),
      description: l10n.finDashEmptyBody,
      medallionIcon: Icons.payments_outlined,
      fullWidthCard: true,
      primaryAction: onSchoolYear == null
          ? null
          : EteeloButton.primary(
              label: l10n.finDashSeeSchoolYear,
              icon: Icons.calendar_month_outlined,
              onPressed: onSchoolYear,
              fullWidth: false,
            ),
    );
  }
}
