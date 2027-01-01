import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_close.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';

/// Le cadre des fenêtres du tableau de bord v2 : un en-tête sombre, puis le
/// contenu dans une carte. Au téléphone, une feuille du bas.
class ResultsBoardDialog extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;

  /// Le contenu ; il défile de lui-même.
  final Widget child;
  final Widget? footer;
  final double width;

  /// L'en-tête des fenêtres de geste (clôturer, rouvrir) : sur-titre en
  /// capitales, titre sans empattement.
  final bool gesture;

  /// Un médaillon avant le titre, et une lueur de sa couleur à droite.
  final Widget? leading;
  final Color? tint;

  const ResultsBoardDialog({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.child,
    this.subtitle,
    this.footer,
    this.width = AppDimensions.rdListWidth,
    this.gesture = false,
    this.leading,
    this.tint,
  });

  static Future<V?> show<V>(BuildContext context, WidgetBuilder builder) =>
      etShowPopin<V>(
        context,
        (c) => ResultsUnitScope.carry(
          context,
          ResultsBoardText(child: Builder(builder: builder)),
        ),
        blurred: true,
        overShell: true,
      );

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final sheet = size.width < AppBreakpoints.detailCompactMax;
    const corner = Radius.circular(AppDimensions.rdDialogRadius);
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: sheet ? Alignment.bottomCenter : Alignment.center,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: sheet ? double.infinity : width,
              maxHeight: sheet
                  ? size.height - AppDimensions.rdDialogMargin
                  : size.height - AppDimensions.rdDialogMargin,
            ),
            child: Material(
              color: AppColors.rdSheet,
              clipBehavior: Clip.antiAlias,
              borderRadius: sheet
                  ? const BorderRadius.vertical(top: corner)
                  : const BorderRadius.all(corner),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _head(context, sheet),
                  Flexible(child: child),
                  if (footer != null)
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceRaised,
                        border: Border(
                          top: BorderSide(color: AppColors.rdNeutralCell),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.md,
                        ),
                        child: footer,
                      ),
                    ),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _head(BuildContext context, bool sheet) => DecoratedBox(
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
        if (tint case final tint?)
          Positioned.fill(child: ResultsHeadTint(color: tint)),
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
          padding: EdgeInsets.symmetric(
            horizontal: sheet ? AppSpacing.lg : AppDimensions.rdPanelPad,
            vertical: AppDimensions.rdTabPad,
          ),
          child: Row(
            crossAxisAlignment: leading == null
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: AppDimensions.rdTilePad),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gesture ? eyebrow.toUpperCase() : eyebrow,
                      style: gesture
                          ? AppTypography.labelSmall.copyWith(
                              color: AppColors.orDoux,
                              letterSpacing: 1.2,
                            )
                          : AppTypography.labelMedium.copyWith(
                              color: AppColors.orDoux,
                              fontWeight: FontWeight.w600,
                            ),
                    ),
                    const SizedBox(height: AppSpacing.xs / 2),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style:
                            (gesture
                                    ? AppTypography.titleLarge
                                    : AppTypography.rdSerif)
                                .copyWith(color: AppColors.kubaBannerOn),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        subtitle!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.kubaBannerOnMuted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const ResultsBoardClose(),
            ],
          ),
        ),
      ],
    ),
  );
}

/// La carte blanche qui porte les lignes d'une liste.
class ResultsBoardListCard extends StatelessWidget {
  final Widget child;

  const ResultsBoardListCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: Material(
      color: AppColors.surfaceRaised,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brLg,
        side: BorderSide(color: AppColors.rdNeutralCell),
      ),
      child: child,
    ),
  );
}

/// La lueur d'un en-tête sombre, dans son coin haut droit.
class ResultsHeadTint extends StatelessWidget {
  final Color color;

  const ResultsHeadTint({super.key, required this.color});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: Alignment.topRight,
        radius: 1.1,
        colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
      ),
    ),
  );
}
