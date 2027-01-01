import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Aucun élève inscrit dans l'année (§5, zones B–D) : le bandeau reste à
/// zéro, et la vue d'ensemble renvoie vers Première inscription.
class InsTdbNoStudents extends StatelessWidget {
  final String yearName;
  final VoidCallback onOpenFirstRegistration;

  const InsTdbNoStudents({
    super.key,
    required this.yearName,
    required this.onOpenFirstRegistration,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.insTdbNoStudentsTitle,
      description: l10n.insTdbNoStudentsBody(yearName),
      medallionIcon: Icons.person_add_alt_rounded,
      accentColor: AppColors.terreCuite,
      fullWidthCard: true,
      primaryAction: EteeloButton.primary(
        label: l10n.insTdbNoStudentsOpen,
        icon: Icons.person_add_alt_rounded,
        fullWidth: false,
        onPressed: onOpenFirstRegistration,
      ),
    );
  }
}
