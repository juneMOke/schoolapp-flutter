import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_rank_move.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_threshold_bar.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_sparkline.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_student_avatar.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_layout.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_medal.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cases d'une ligne du classement, selon la place disponible.
class ClassRankingCells extends StatelessWidget {
  final ClassResultsStudent student;
  final ClassResults results;
  final ClassRankingLayout layout;
  final bool hovered;

  const ClassRankingCells({
    super.key,
    required this.student,
    required this.results,
    required this.layout,
    required this.hovered,
  });

  int get _seuil => results.entete.seuil;

  /// Arrondi à l'unité — vers le bas sous le seuil : 49,6 ne se lit pas
  /// « 50 » en rouge.
  static String whole(double? value, int seuil) =>
      value == null ? '—' : '${value < seuil ? value.floor() : value.round()}';

  /// L'encre d'une colonne de période : vert, bleu, rouge.
  static Color scoreInk(double? value, int seuil) => value == null
      ? AppColors.textMutedAa
      : value < seuil
      ? AppColors.rdLateInk
      : value >= seuil + 20
      ? AppColors.rdReadyInk
      : AppColors.bleuArdoise;

  @override
  Widget build(BuildContext context) {
    final s = student;
    final wide = layout.wide;
    final figure = AppTypography.resultsBannerControl.copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final percent = Text(
      s.pourcentage == null ? '—' : '${whole(s.pourcentage, _seuil)}%',
      maxLines: 1,
      textAlign: TextAlign.end,
      style: AppTypography.rdFriseValue.copyWith(
        fontSize: AppTypography.titleMedium.fontSize,
        color: s.pourcentage == null
            ? AppColors.textMutedAa
            : resultsRateTone(s.pourcentage, _seuil),
      ),
    );
    return Row(
      children: [
        _medal(wide ? AppDimensions.rcvMedal : AppDimensions.rcvMedalCompact),
        if (wide)
          SizedBox(
            width: layout.sized(AppDimensions.rcvRank) - AppDimensions.rcvMedal,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppDimensions.rdFriseCellGap,
              ),
              child: ClassRankMove(student: s, showSame: true),
            ),
          )
        else
          const SizedBox(width: AppSpacing.md),
        // Dans la même part que « Élève » de l'en-tête : les colonnes tombent
        // sous leur titre.
        Expanded(
          flex: 2,
          child: Row(
            children: [
              ClassStudentAvatar(
                identity: s.identite,
                size: wide
                    ? AppDimensions.rcvAvatar
                    : AppDimensions.rdMedallion,
              ),
              const SizedBox(width: AppDimensions.rdFriseGap),
              Expanded(child: _name(context)),
            ],
          ),
        ),
        if (wide)
          for (final c in layout.columns)
            SizedBox(
              width: layout.sized(AppDimensions.rcvScore),
              child: Text(
                whole(s.colonnes[c.cle], _seuil),
                textAlign: TextAlign.end,
                style: figure.copyWith(
                  color: scoreInk(s.colonnes[c.cle], _seuil),
                ),
              ),
            ),
        if (layout.full) ...[
          const SizedBox(width: AppDimensions.rdTilePad),
          SizedBox(
            width: layout.sized(AppDimensions.rcvEvolution),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: s.nonClasse
                  ? Text(
                      '—',
                      style: figure.copyWith(color: AppColors.textMutedAa),
                    )
                  : ClassResultsSparkline(
                      values: s.parcours,
                      seuil: _seuil,
                      width: AppDimensions.rcvSpark,
                    ),
            ),
          ),
          Expanded(
            child: ClassThresholdBar(
              value: s.nonClasse ? null : s.pourcentage,
              marker: _seuil.toDouble(),
              color: resultsRateTone(s.pourcentage, _seuil),
            ),
          ),
        ],
        const SizedBox(width: AppSpacing.xs),
        SizedBox(
          width: layout.sized(
            wide
                ? AppDimensions.rcvPercent - AppSpacing.xs
                : AppDimensions.rcvPercentCompact,
          ),
          child: percent,
        ),
        SizedBox(
          width: wide ? AppDimensions.rdTilePad : AppDimensions.rdFriseGap,
        ),
        _eye(context),
      ],
    );
  }

  Widget _medal(double size) {
    final place = student.place;
    if (student.nonClasse || place == null) {
      return DottedMedal(size: size);
    }
    return ResultsMedal(place: place, size: size);
  }

  Widget _name(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = student;
    final pct = s.pourcentage;
    final (text, ink) = s.nonClasse || pct == null
        ? (l10n.rcvUnranked, AppColors.textMutedAa)
        : pct < _seuil
        ? (l10n.rclBelowThreshold, AppColors.rdLateInk)
        : (
            s.mention == null ? '' : ResultsMentionLook.label(l10n, s.mention),
            pct >= _seuil + 20 ? AppColors.rdReadyInk : AppColors.textSecondary,
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.identite.fullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.bleuProfond,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
        Row(
          children: [
            if (!layout.wide && (s.evolution?.deltaPlaces ?? 0) != 0) ...[
              ClassRankMove(student: s),
              const SizedBox(width: AppSpacing.xs + 1),
            ],
            if (s.exAequo) ...[
              Text(
                l10n.rclExAequo,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 1),
            ],
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: ink,
                  letterSpacing: 0,
                  fontWeight: ink == AppColors.textMutedAa
                      ? FontWeight.w400
                      : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _eye(BuildContext context) {
    final motion = resultsMotion(context);
    return AnimatedScale(
      scale: hovered && motion ? AppDimensions.rclHeatHoverScale : 1,
      duration: motion ? AppMotion.medium : Duration.zero,
      child: AnimatedContainer(
        duration: motion ? AppMotion.medium : Duration.zero,
        width: layout.wide
            ? AppDimensions.rdRowEye
            : AppDimensions.rcvMedalCompact,
        height: layout.wide
            ? AppDimensions.rdRowEye
            : AppDimensions.rcvMedalCompact,
        decoration: BoxDecoration(
          color: hovered ? AppColors.bleuArdoise : AppColors.rdEye,
          borderRadius: BorderRadius.circular(AppDimensions.rdRowEyeRadius),
        ),
        child: Icon(
          Icons.visibility_outlined,
          size: AppDimensions.rdRowEyeIcon,
          color: hovered ? AppColors.surfaceRaised : AppColors.bleuArdoise,
        ),
      ),
    );
  }
}
