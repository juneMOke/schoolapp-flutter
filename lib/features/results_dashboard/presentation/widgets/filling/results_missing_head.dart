import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête sombre de « Ce qui manque » : la classe, son état, son anneau et
/// ses trois compteurs.
class ResultsMissingHead extends StatelessWidget {
  final ResultsClassFill classe;
  final String level;
  final ResultsFillStage stage;

  /// Une feuille du bas : la poignée, et des marges plus serrées.
  final bool sheet;

  const ResultsMissingHead({
    super.key,
    required this.classe,
    required this.level,
    required this.stage,
    required this.sheet,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final counts = classe.counts;
    final look = ResultsFillLook.of(l10n, classe.state);
    final side = sheet ? AppSpacing.lg : AppDimensions.rdPanelPad;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.kubaBannerStart,
            AppColors.kubaBannerMid,
            AppColors.kubaBannerEnd,
          ],
        ),
      ),
      child: Stack(
        children: [
          const KubaPatternLayer(),
          // Le halo de l'état, en haut à droite.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topRight,
                  radius: 0.9,
                  colors: [
                    look.color.withValues(alpha: AppDimensions.rdGlowAlpha),
                    look.color.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: AppDimensions.insBannerFiletHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.orDoux, Colors.transparent],
                  stops: [0, AppDimensions.insSectionFiletFadeStop],
                ),
              ),
            ),
          ),
          if (sheet)
            const Positioned(
              top: AppSpacing.sm,
              left: 0,
              right: 0,
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.kubaBannerOnFaint,
                    borderRadius: AppRadius.brPill,
                  ),
                  child: SizedBox(
                    width: AppDimensions.rdHandleWidth,
                    height: AppDimensions.rdHandleHeight,
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              side,
              AppSpacing.sectionGap,
              side,
              AppDimensions.rdTabPad,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _identity(l10n, look)),
                    const SizedBox(width: AppSpacing.md),
                    _ring(look),
                    const SizedBox(width: AppSpacing.md),
                    _close(context, l10n),
                  ],
                ),
                const SizedBox(height: AppDimensions.rdTilePad),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _figure(counts.emptyCourses, l10n.rdFigEmptyCoursesShort),
                      const SizedBox(width: AppSpacing.sm),
                      _figure(counts.partialCourses, l10n.rdFigPartialCourses),
                      const SizedBox(width: AppSpacing.sm),
                      _figure(counts.incompleteStudents, l10n.rdFigStudents),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _identity(AppLocalizations l10n, ResultsFillLook look) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        l10n.rdDialogEyebrow(stage.code ?? stage.label ?? '—', level),
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.orDoux,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: AppSpacing.xs / 2),
      Semantics(
        header: true,
        child: Text(
          l10n.rdClassLabel(classe.name),
          style: AppTypography.rdHeroTitleCompact.copyWith(
            color: AppColors.kubaBannerOn,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.kubaBannerTile,
          borderRadius: AppRadius.brPill,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.rdFriseGap,
            vertical: AppSpacing.xs / 2 + 1,
          ),
          child: Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.tight),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: look.color,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(
                        dimension: AppDimensions.rdDotSmall,
                      ),
                    ),
                  ),
                ),
                TextSpan(
                  text: l10n.rdDialogState(
                    look.label,
                    l10n.rdMissing(classe.counts.missing),
                  ),
                ),
              ],
            ),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.kubaBannerOn,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );

  Widget _ring(ResultsFillLook look) => SizedBox.square(
    dimension: AppDimensions.rdRingDialog,
    child: Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: ResultsRing(
            fraction: (classe.counts.percent ?? 0) / 100,
            size: AppDimensions.rdRingDialog,
            stroke: AppDimensions.rdRingDialogStroke,
            color: look.color,
            completeColor: look.color,
            track: AppColors.kubaBannerOnFaint,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ResultsCount(
            value: classe.counts.percent?.toDouble(),
            format: (v) => '${v.round()}%',
            style: AppTypography.titleLarge.copyWith(
              fontFamily: AppTypography.rdTab.fontFamily,
              fontWeight: FontWeight.w700,
              color: AppColors.kubaBannerOn,
            ),
          ),
        ),
      ],
    ),
  );

  /// 38 à l'œil, 48 au doigt.
  Widget _close(BuildContext context, AppLocalizations l10n) {
    final side = pointerTarget(context, AppDimensions.rdDialogClose);
    return Transform.translate(
      offset: Offset(0, (AppDimensions.rdDialogClose - side) / 2),
      child: IconButton(
        tooltip: l10n.rdClose,
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.of(context).maybePop(),
        style: IconButton.styleFrom(
          fixedSize: Size.square(side),
          minimumSize: Size.square(side),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Container(
          width: AppDimensions.rdDialogClose,
          height: AppDimensions.rdDialogClose,
          decoration: const BoxDecoration(
            color: AppColors.kubaBannerTile,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.close_rounded,
            size: AppDimensions.rdTabIcon,
            color: AppColors.kubaBannerOn,
          ),
        ),
      ),
    );
  }

  Widget _figure(int value, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.rdFriseGap,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResultsCount(
            value: value.toDouble(),
            format: (v) => '${v.round()}',
            style: AppTypography.rdTab.copyWith(
              fontSize: AppTypography.titleLarge.fontSize,
              color: AppColors.kubaBannerOn,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.kubaBannerOnMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    ),
  );
}
