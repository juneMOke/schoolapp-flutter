import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une marche du podium, comme la maquette : avatar d'identité (64 dp) avec
/// la pastille « 1er / 2e / 3e » à la couleur de la médaille, nom, classe ·
/// niveau, puis le pourcentage entier et l'écart côte à côte. Les trois
/// marches ont la même hauteur ; sur téléphone, une ligne par marche.
class ResultsPodiumStep extends StatelessWidget {
  final ResultsStudent student;

  /// 0 : or, 1 : argent, 2 : bronze.
  final int medal;
  final bool showClass;
  final bool compact;

  /// Le pourcentage compte jusqu'à sa valeur à l'arrivée (palmarès, spec
  /// §4.10). Désactivé par défaut.
  final bool countUp;

  const ResultsPodiumStep({
    super.key,
    required this.student,
    required this.medal,
    required this.showClass,
    required this.compact,
    this.countUp = false,
  });

  static const _medals = [
    (AppColors.rtbGold, AppColors.rtbGoldFrom, AppColors.rtbGoldTo),
    (AppColors.rtbSilver, AppColors.rtbSilverFrom, AppColors.rtbSilverTo),
    (AppColors.rtbBronze, AppColors.rtbBronzeFrom, AppColors.rtbBronzeTo),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (ink, from, to) = _medals[medal.clamp(0, 2)];
    final place = student.place ?? medal + 1;
    final avatar = Stack(
      clipBehavior: Clip.none,
      children: [
        PersonAvatar(
          firstName: student.prenom ?? student.postnom ?? '',
          lastName: student.nom,
          personId: student.studentId,
          size: compact ? AvatarSize.lg : AvatarSize.xl,
        ),
        Positioned(
          right: -AppDimensions.spacingS,
          bottom: -AppDimensions.spacingXS,
          child: Container(
            height: AppDimensions.rtbPodiumBadge,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingS - AppDimensions.spacingXS / 2,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ink,
              borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
              border: Border.all(
                color: AppColors.surfaceRaised,
                width: AppDimensions.rtbRankMarker,
              ),
            ),
            child: Text(
              l10n.rtbPodiumPlace('$place'),
              style: AppTextStyles.badge.copyWith(color: AppColors.textOnDark),
            ),
          ),
        ),
      ],
    );
    final align = compact ? TextAlign.start : TextAlign.center;
    final where = showClass
        ? [student.classe, student.niveau].whereType<String>().join(' · ')
        : '';
    final texts = Column(
      crossAxisAlignment: compact
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          student.fullName,
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodyStrong.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        if (where.isNotEmpty)
          Text(
            where,
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
    final delta = student.deltaPts;
    final pctStyle = AppTextStyles.sectionTitle.copyWith(
      fontSize: AppDimensions.rtbPodiumScore,
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final pct = countUp
        ? ResultsCount(
            value: student.pourcentage,
            format: (v) => '${ResultsFormat.whole(v)}%',
            style: pctStyle,
            empty: '${ResultsFormat.whole(null)}%',
          )
        : Text('${ResultsFormat.whole(student.pourcentage)}%', style: pctStyle);
    // Côte à côte sur une marche ; l'écart sous le pourcentage au téléphone,
    // où la ligne partage sa largeur avec le nom.
    final score = compact
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              pct,
              if (delta != null) ResultsDeltaChip(delta: delta),
            ],
          )
        : Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppDimensions.spacingS,
            runSpacing: AppDimensions.spacingXS,
            children: [
              pct,
              if (delta != null) ResultsDeltaChip(delta: delta),
            ],
          );
    final card = Container(
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [from, to],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.rtbGroupRadius),
        border: Border.all(color: ink.withValues(alpha: 0.35)),
      ),
      child: compact
          ? Row(
              children: [
                avatar,
                const SizedBox(width: AppDimensions.spacingM),
                Expanded(child: texts),
                const SizedBox(width: AppDimensions.spacingS),
                score,
              ],
            )
          : Column(
              children: [
                avatar,
                const SizedBox(height: AppDimensions.spacingM),
                texts,
                const SizedBox(height: AppDimensions.spacingS),
                score,
              ],
            ),
    );
    // Se soulève au survol ; un reflet passe une fois sur la carte du 1er.
    return ResultsLift(child: medal == 0 ? ResultsShine(child: card) : card);
  }
}
