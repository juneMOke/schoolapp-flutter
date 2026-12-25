import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sheet/results_sheet_nav_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête sombre d'une fiche : ce qu'elle montre, « 2 / 11 » et ses
/// flèches, puis l'élève, qui glisse dans le sens du parcours.
class ResultsSheetHead extends StatelessWidget {
  final String eyebrow;

  /// L'élève affiché ; `null` : pas encore connu.
  final Object? studentKey;
  final Widget? student;
  final int index;
  final int count;
  final bool back;
  final bool moved;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const ResultsSheetHead({
    super.key,
    required this.eyebrow,
    required this.studentKey,
    required this.student,
    required this.index,
    required this.count,
    required this.back,
    required this.moved,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl - 4,
              AppDimensions.rdTabPad,
              AppSpacing.xl - 4,
              AppDimensions.rdTabPad,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        eyebrow,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.orDoux,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (index >= 0)
                      Text(
                        l10n.rclSheetPosition(index + 1, count),
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.kubaBannerOnMuted,
                        ),
                      ),
                    const SizedBox(width: AppSpacing.sm),
                    ResultsSheetNavButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: l10n.rclSheetPrevious,
                      onPressed: onPrevious,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ResultsSheetNavButton(
                      icon: Icons.chevron_right_rounded,
                      tooltip: l10n.rclSheetNext,
                      onPressed: onNext,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    ResultsSheetNavButton(
                      icon: Icons.close_rounded,
                      tooltip: l10n.rdClose,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (student != null)
                  ResultsSlideIn(
                    key: ValueKey(studentKey),
                    fromStart: back,
                    enabled: moved,
                    child: student!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
