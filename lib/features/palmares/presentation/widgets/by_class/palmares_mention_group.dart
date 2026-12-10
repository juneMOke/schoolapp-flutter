import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un groupe de la liste de proclamation (§4.11) : pastille de la couleur
/// de la mention, nom, effectif en pastille et, à droite, le seuil, sur un
/// filet de la couleur ; puis une ligne par élève, séparée par un trait fin.
class PalmaresMentionGroup extends StatelessWidget {
  final PalmaresMentionLines group;
  final int seuil;

  const PalmaresMentionGroup({
    super.key,
    required this.group,
    required this.seuil,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mention = group.mention;
    final ink = ResultsMentionLook.ink(mention);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: AppDimensions.spacingS),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: ink.withValues(alpha: PalmaresTones.groupRuleAlpha),
                width: AppDimensions.rplGroupRule,
              ),
            ),
          ),
          // spaceBetween : le seuil, s'il est plus court que sa part, se
          // colle quand même à droite (maquette).
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Gauche et seuil se partagent la largeur et se rognent
              // plutôt que de déborder (360 ×1,3).
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: AppDimensions.rplGroupDot,
                      height: AppDimensions.rplGroupDot,
                      decoration: BoxDecoration(
                        color: ink,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingS),
                    Flexible(
                      child: Text(
                        ResultsMentionLook.label(l10n, mention),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingS),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacingS,
                      ),
                      decoration: BoxDecoration(
                        color: ResultsMentionLook.soft(mention),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.rtbChipRadius,
                        ),
                      ),
                      child: Text(
                        '${group.lines.length}',
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // « Sous le seuil » n'a pas de seuil d'entrée (maquette).
              if (mention != null) ...[
                const SizedBox(width: AppDimensions.spacingS),
                Flexible(
                  child: Text(
                    l10n.rplMentionFrom(PalmaresText.threshold(mention, seuil)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        for (final line in group.lines) PalmaresLineRow(line: line),
      ],
    );
  }
}

/// Une ligne : place (les trois premières en terre cuite), avatar, nom, %
/// (rouge sous le seuil), et la décision — en colonne au-delà de 700, sous
/// le nom en deçà.
class PalmaresLineRow extends StatelessWidget {
  final PalmaresLine line;

  const PalmaresLineRow({super.key, required this.line});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final decision = line.decision;
    final eleve = line.eleve;
    final place = line.place;
    final podium = place != null && place <= 3;
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < AppBreakpoints.palmaresCompactMax;
        final name = Text(
          PalmaresText.name(eleve.nom, eleve.postnom, eleve.prenom),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        );
        // La ligne s'éclaire au survol (spec §4.10).
        return ResultsHover(
          builder: (context, hovered) => AnimatedContainer(
            duration: resultsMotion(context) ? AppMotion.fast : Duration.zero,
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingXS,
              vertical: AppDimensions.spacingXS,
            ),
            decoration: BoxDecoration(
              color: hovered ? AppColors.rtbHoverWash : null,
              border: const Border(
                bottom: BorderSide(
                  color: AppColors.border,
                  width: AppDimensions.rtbDivider,
                ),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: narrow
                      ? AppDimensions.rclPlaceColumn
                      : AppDimensions.rplPlaceColumn,
                  child: Text(
                    PalmaresText.place(l10n, place, line.exAequo),
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: podium
                          ? AppColors.terreCuiteInk
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                PersonAvatar(
                  firstName: eleve.prenom ?? '',
                  lastName: eleve.nom,
                  personId: eleve.studentId,
                  studentPhotoOf: eleve.studentId,
                  size: AppDimensions.rplLineAvatar,
                ),
                const SizedBox(width: AppDimensions.spacingM),
                Expanded(
                  child: narrow && decision != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            name,
                            Text(
                              PalmaresText.decision(l10n, decision),
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: _decisionInk(decision),
                              ),
                            ),
                          ],
                        )
                      : name,
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Text(
                  PalmaresText.percent(l10n, line.pourcentage),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    // Navy pour toute mention, rouge sous le seuil (maquette).
                    color: line.mention == null
                        ? ResultsMentionLook.ink(null)
                        : AppColors.bleuProfond,
                  ),
                ),
                if (!narrow && decision != null) ...[
                  const SizedBox(width: AppDimensions.spacingM),
                  _DecisionPill(decision: decision),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static Color _decisionInk(PalmaresDecision d) =>
      d == PalmaresDecision.passe ? AppColors.rtbUpInk : AppColors.rtbDownInk;
}

class _DecisionPill extends StatelessWidget {
  final PalmaresDecision decision;

  const _DecisionPill({required this.decision});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pass = decision == PalmaresDecision.passe;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS,
        vertical: AppDimensions.spacingXS,
      ),
      decoration: BoxDecoration(
        color: pass ? AppColors.rtbClosedSoft : AppColors.rtbDownSoft,
        borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
      ),
      child: Text(
        PalmaresText.decision(l10n, decision),
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.w700,
          color: pass ? AppColors.rtbUpInk : AppColors.rtbDownInk,
        ),
      ),
    );
  }
}
