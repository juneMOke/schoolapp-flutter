import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';

/// Le bandeau de la fenêtre : filet or, pastille (crayon bleu, ou « + »
/// terre cuite à la création), surtitre or, nom du frais, croix encadrée.
class FeeEditorHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final bool create;

  /// La devise du frais modifié : elle teinte le crayon.
  final String? currency;
  final VoidCallback onClose;

  const FeeEditorHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.create,
    this.currency,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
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
                colors: [AppColors.orDoux, AppColors.bleuArdoise],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: AppDimensions.finFeesEditorLeading,
                height: AppDimensions.finFeesEditorLeading,
                decoration: BoxDecoration(
                  color: create
                      ? AppColors.terreCuite
                      : currency == 'CDF'
                      ? AppColors.finDashCdf
                      : AppColors.bleuArdoise,
                  borderRadius: AppRadius.brMd,
                ),
                child: Icon(
                  create ? Icons.add_rounded : Icons.edit_outlined,
                  color: AppColors.kubaBannerOn,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.orDoux,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.serifTitle.copyWith(
                          color: AppColors.kubaBannerOn,
                          fontSize: AppDimensions.finFeesEditorTitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                onPressed: onClose,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(
                    AppDimensions.finFeesEditorClose,
                  ),
                  minimumSize: const Size.square(
                    AppDimensions.finFeesEditorClose,
                  ),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.standard,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  backgroundColor: AppColors.kubaBannerTile,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brMd,
                  ),
                ),
                icon: const Icon(
                  Icons.close,
                  size: AppDimensions.finFeesHeadCloseGlyph,
                  color: AppColors.kubaBannerOn,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
