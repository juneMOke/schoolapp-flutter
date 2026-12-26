import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_texts.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois statuts en cartes égales : la choisie prend le voile et la
/// bordure de son contrat ; chacune dit ce que le statut implique.
class StaffContractKindPicker extends StatelessWidget {
  final StaffContractKind? selected;
  final ValueChanged<StaffContractKind> onChanged;

  const StaffContractKindPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget card(StaffContractKind kind) => _Card(
      title: StaffContractTexts.title(l10n, kind),
      phrase: StaffContractTexts.phrase(l10n, kind),
      tone: StaffContractTone.of(kind),
      selected: selected == kind,
      onTap: () => onChanged(kind),
    );
    const kinds = StaffContractKind.values;
    final minWidth = MediaQuery.textScalerOf(
      context,
    ).scale(AppDimensions.staffContractTileWidth);
    return LayoutBuilder(
      builder: (context, constraints) {
        final inRow =
            constraints.maxWidth >=
            kinds.length * minWidth + (kinds.length - 1) * AppSpacing.sm;
        // Côte à côte, les trois cartes partagent la largeur et la hauteur ;
        // à l'étroit, elles s'empilent.
        if (!inRow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final kind in kinds) ...[
                if (kind != kinds.first) const SizedBox(height: AppSpacing.sm),
                card(kind),
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final kind in kinds) ...[
                if (kind != kinds.first) const SizedBox(width: AppSpacing.sm),
                Expanded(child: card(kind)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final String phrase;
  final StaffContractTone tone;
  final bool selected;
  final VoidCallback onTap;

  const _Card({
    required this.title,
    required this.phrase,
    required this.tone,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: EteeloActivatable(
      semanticLabel: '$title. $phrase',
      onActivate: onTap,
      builder: (context, highlight) => ExcludeSemantics(
        child: AnimatedContainer(
          duration: etDuration(context, AppMotion.standard),
          padding: const EdgeInsets.all(AppSpacing.gridGap),
          decoration: BoxDecoration(
            color: selected ? tone.soft : AppColors.surface,
            borderRadius: AppRadius.brLg,
            border: Border.all(
              color: selected || highlight.focused
                  ? tone.color
                  : highlight.hovered
                  ? tone.outline
                  : AppColors.border,
              width: selected || highlight.focused
                  ? AppDimensions.staffContractTileBorderWidth
                  : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: AppDimensions.staffContractTileIconBox,
                    height: AppDimensions.staffContractTileIconBox,
                    decoration: BoxDecoration(
                      color: selected ? tone.color : tone.soft,
                      borderRadius: AppRadius.brSm,
                    ),
                    child: Icon(
                      tone.icon,
                      size: AppDimensions.staffContractTileIconSize,
                      color: selected ? AppColors.textOnDark : tone.ink,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? tone.color : AppColors.outlineQuiet,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: AppTypography.labelFormDesktop.copyWith(
                  color: selected ? tone.ink : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                phrase,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
