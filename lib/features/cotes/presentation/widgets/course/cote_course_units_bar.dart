import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une étape (ou un examen) à saisir, avec la part des notes posées sur toute
/// la classe.
typedef CoteUnitChoice = ({String id, String label, double progress});

class CoteUnitsBar extends StatelessWidget {
  final List<CoteUnitChoice> units;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const CoteUnitsBar({
    super.key,
    required this.units,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width =
        AppDimensions.coteCourseUnitWidth *
        MediaQuery.textScalerOf(context).scale(1);
    // Une carte, comme les branches et les chiffres : le choix de l'étape
    // commande toute la fiche, il ne reste pas à plat sur la page.
    return EteeloStatsCard(
      title: l10n.coteCourseUnitsLabel,
      subtitle: l10n.coteCourseUnitsSubtitle,
      icon: Icons.flag_outlined,
      tone: DashboardSense.marque,
      toneStrength: DashboardTones.forceDe(DashboardSense.marque),
      toneSurface: false,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [for (final unit in units) _pill(l10n, unit, width)],
      ),
    );
  }

  Widget _pill(AppLocalizations l10n, CoteUnitChoice unit, double width) {
    final selected = unit.id == selectedId;
    final percent = (unit.progress * 100).round();
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.coteCourseUnitSemantics(unit.label, percent),
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.bleuProfond : AppColors.papier,
        borderRadius: AppRadius.brMd,
        child: InkWell(
          borderRadius: AppRadius.brMd,
          onTap: () => onSelected(unit.id),
          // Une largeur fixe : la barre de progression s'étirerait sinon sur
          // toute la ligne.
          child: ConstrainedBox(
            constraints: BoxConstraints.tightFor(
              width: width,
            ).copyWith(minHeight: AppDimensions.minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.tight,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.coteCourseUnitProgress(unit.label, percent),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelLarge.copyWith(
                      color: selected
                          ? AppColors.blancCasse
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  CoteProgressBar(
                    value: unit.progress,
                    color: selected ? AppColors.orDoux : AppColors.bleuArdoise,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une barre de progression mince, de 0 à 1.
class CoteProgressBar extends StatelessWidget {
  final double value;
  final Color color;

  const CoteProgressBar({super.key, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.brSm,
    child: LinearProgressIndicator(
      value: value.clamp(0, 1),
      minHeight: AppDimensions.coteCourseProgress,
      color: color,
      backgroundColor: AppColors.border,
    ),
  );
}
