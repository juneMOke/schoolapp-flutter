import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_square_close.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// L'en-tête d'un lecteur : la pièce et son état ([badge]), sa référence, le ×
/// carré.
class ReaderHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? badge;
  final VoidCallback onClose;

  const ReaderHeader({
    super.key,
    required this.title,
    required this.onClose,
    this.subtitle,
    this.badge,
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      minHeight: AppDimensions.finReceiptPreviewHead,
    ),
    child: Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.finReceiptHeadH,
        right: AppSpacing.md,
        top: AppSpacing.xs,
        bottom: AppSpacing.xs,
      ),
      child: Row(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.kubaBannerStart,
              borderRadius: AppRadius.brSm,
            ),
            child: SizedBox.square(
              dimension: AppDimensions.finReceiptPreviewIcon,
              child: Icon(
                Icons.description_outlined,
                size: AppDimensions.finReceiptHeadH,
                color: AppColors.orDoux,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTypography.serifTitle.copyWith(
                        fontSize: AppTypography.titleMedium.fontSize,
                        fontWeight: FontWeight.w700,
                        color: AppColors.financeInk,
                      ),
                    ),
                    ?badge,
                  ],
                ),
                if (subtitle case final text? when text.trim().isNotEmpty)
                  Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          ReaderSquareClose(
            onClose: onClose,
            fill: AppColors.surfaceRaised,
            ink: AppColors.financeBodyInk,
            border: AppColors.finReceiptButtonBorder,
            size: AppDimensions.finReceiptSmallButton,
          ),
        ],
      ),
    ),
  );
}

/// L'état de la pièce, à côté de son titre (« Original », « Annulé »).
class ReaderBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color ink;
  final Color fill;

  const ReaderBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.ink,
    required this.fill,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppDimensions.finDashMethodIcon, color: ink),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ],
      ),
    ),
  );
}
