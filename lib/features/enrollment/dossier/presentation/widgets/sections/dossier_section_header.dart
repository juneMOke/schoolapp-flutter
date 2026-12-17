import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_edit_button.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête d'une section (bloc C) : pastille à la teinte de l'étape,
/// numéro, titre (point ocre d'un manque), « En modification » ou
/// « Modifier ».
class DossierSectionHeader extends StatelessWidget {
  final DossierSection section;
  final String? subtitle;
  final bool incomplete;
  final DossierSectionAction? action;
  final bool editing;
  final double actionOpacity;
  final bool reduce;

  const DossierSectionHeader({
    super.key,
    required this.section,
    required this.subtitle,
    required this.incomplete,
    required this.action,
    required this.editing,
    required this.actionOpacity,
    required this.reduce,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = section.tone;
    final action = this.action;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [PdTones.soft(tone), AppColors.surfaceRaised],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: PdDim.sectionIcon,
              height: PdDim.sectionIcon,
              decoration: BoxDecoration(
                color: tone,
                borderRadius: AppRadius.brSm,
              ),
              child: Icon(
                section.icon,
                size: PdDim.sectionGlyph,
                color: AppColors.textOnDark,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              '${section.number}',
              style: AppTypography.labelSmall.copyWith(color: tone),
            ),
            const SizedBox(width: AppSpacing.tight),
            Expanded(child: _title(l10n)),
            if (editing) ...[
              const SizedBox(width: AppSpacing.sm),
              // Le badge garde sa largeur (le titre passe à la ligne), sans
              // jamais dépasser sa part de l'en-tête (texte ×1,3).
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      MediaQuery.sizeOf(context).width * PdDim.editBadgeShare,
                ),
                child: _EditingBadge(tone: tone, label: l10n.pdEditing),
              ),
            ],
            if (action != null) ...[
              const SizedBox(width: AppSpacing.sm),
              AnimatedOpacity(
                opacity: actionOpacity,
                duration: reduce ? Duration.zero : AppMotion.fast,
                child: DossierEditButton(
                  label: action.label,
                  tone: tone,
                  onTap: action.onTap,
                  semanticLabel: l10n.pdEditSection(section.title(l10n)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _title(AppLocalizations l10n) {
    final subtitle = this.subtitle;
    final title = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: section.title(l10n)),
          if (incomplete)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Semantics(
                label: l10n.pdSectionIncomplete,
                child: Container(
                  margin: const EdgeInsets.only(left: AppSpacing.sm),
                  width: PdDim.sectionDot,
                  height: PdDim.sectionDot,
                  decoration: const BoxDecoration(
                    color: AppColors.warning,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
      style: AppTypography.titleMedium.copyWith(
        fontFamily: AppTypography.displayMedium.fontFamily,
        color: AppColors.bleuProfond,
      ),
    );
    if (subtitle == null) return title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        Text(
          subtitle,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// « En modification » : pastille pleine à la teinte du bloc.
class _EditingBadge extends StatelessWidget {
  final Color tone;
  final String label;

  const _EditingBadge({required this.tone, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(color: tone, borderRadius: AppRadius.brPill),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.edit_outlined,
          size: PdDim.editGlyph,
          color: AppColors.textOnDark,
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textOnDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
