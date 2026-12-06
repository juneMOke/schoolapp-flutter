import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_address.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Une classe au bulletin par étape (CPL) n'a pas de résultats par période :
/// ils se lisent, étape par étape et sur l'année, dans le Palmarès.
class ResultatsByStepState extends StatelessWidget {
  final String classroomId;

  const ResultatsByStepState({super.key, required this.classroomId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.resultatsByStepTitle,
      description: l10n.resultatsByStepMessage,
      medallionIcon: Icons.emoji_events_outlined,
      fullWidthCard: true,
      primaryAction: EteeloButton.primary(
        label: l10n.resultatsByStepOpenPalmares,
        icon: Icons.arrow_forward_rounded,
        fullWidth: false,
        onPressed: () => context.go(
          LocationQuery.withValues(
            // L'écran vit sous l'accueil, comme tout sous-menu.
            Uri.parse(
              AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsPalmaresId),
            ),
            {PalmaresAddress.classe: classroomId},
          ).toString(),
        ),
      ),
    );
  }
}
