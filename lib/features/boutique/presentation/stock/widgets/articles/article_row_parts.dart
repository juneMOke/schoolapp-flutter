import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';

/// « 4 · 0 », teinté selon l'état de la taille.
class ArticleSizeTag extends StatelessWidget {
  final String? size;
  final StockLevel level;
  final int threshold;

  const ArticleSizeTag({
    super.key,
    required this.size,
    required this.level,
    required this.threshold,
  });

  @override
  Widget build(BuildContext context) {
    final state = level.stateFor(threshold);
    final tone = StockPill.toneOf(state);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.tight,
        vertical: AppDimensions.finFeesPillPadV,
      ),
      decoration: BoxDecoration(color: tone.soft, borderRadius: AppRadius.brSm),
      child: Text(
        size == null
            ? '${level.available}'
            : '${articleSizeShort(size!)} · ${level.available}',
        style: AppTypography.labelSmall.copyWith(
          color: tone.strong,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Un geste en bout de ligne : icône seule, nommée par sa bulle.
class ArticleRowAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const ArticleRowAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: AppDimensions.finFeesPanelGlyph),
      color: AppColors.financeInk,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppDimensions.rowEyeSquare),
        minimumSize: const Size.square(AppDimensions.rowEyeSquare),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.standard,
        tapTargetSize: isMousePlatform(context)
            ? MaterialTapTargetSize.shrinkWrap
            : MaterialTapTargetSize.padded,
        backgroundColor: AppColors.surfaceRaised,
        side: const BorderSide(color: AppColors.finBillEyeBorder),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      ),
    ),
  );
}
