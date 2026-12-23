import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « [Entrée] cours suivant » : un appui bascule vers « colonne suivante ».
/// L'info-bulle rappelle aussi les touches qui replient les rubriques.
class CoteEnterKey extends StatelessWidget {
  final CoteMove enterMove;
  final VoidCallback onToggle;

  const CoteEnterKey({
    super.key,
    required this.enterMove,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Tooltip(
      message: '${l10n.coteLegendEnterToggle}\n${l10n.coteLegendRubriqueKeys}',
      child: InkWell(
        onTap: onToggle,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, AppDimensions.coteEnterKey),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.tight,
                  vertical: AppSpacing.xs / 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  border: Border.all(color: AppColors.borderStrong),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppDimensions.coteKeyRadius),
                  ),
                ),
                child: Text(
                  l10n.coteLegendEnterKey,
                  style: AppTypography.coteKeyCap.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.tight),
              Text(
                enterMove == CoteMove.down
                    ? l10n.coteLegendEnterDown
                    : l10n.coteLegendEnterRight,
                style: AppTypography.coteGridScale.copyWith(
                  color: AppColors.textMutedAa,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
