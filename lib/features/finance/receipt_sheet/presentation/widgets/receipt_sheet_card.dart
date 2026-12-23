import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte blanche de la fiche.
class ReceiptSheetCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color border;

  /// Un liseré gauche épais (« Versement annulé »).
  final Color? edge;

  const ReceiptSheetCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDimensions.finReceiptInset),
    this.color = AppColors.surfaceRaised,
    this.border = AppColors.finReceiptBorder,
    this.edge,
  });

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: color, borderRadius: AppRadius.brMd),
    foregroundDecoration: BoxDecoration(
      borderRadius: AppRadius.brMd,
      border: Border.all(color: border),
    ),
    child: Stack(
      children: [
        if (edge case final edge?)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: AppDimensions.finReceiptEdge,
            child: ColoredBox(color: edge),
          ),
        Padding(padding: padding, child: child),
      ],
    ),
  );
}

/// Les lignes de la fiche, un filet gris clair entre elles.
class ReceiptSheetLines extends StatelessWidget {
  final List<Widget> lines;

  const ReceiptSheetLines({super.key, required this.lines});

  @override
  Widget build(BuildContext context) => ReceiptSheetCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.finReceiptInset,
      vertical: AppSpacing.xs / 2,
    ),
    child: Column(
      children: [
        for (final (i, line) in lines.indexed)
          i == 0
              ? line
              : DecoratedBox(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.finReceiptRule),
                    ),
                  ),
                  child: line,
                ),
      ],
    ),
  );
}

/// « Montant versé ……… 85 000 FC » : icône, libellé, valeur à droite.
class ReceiptSheetLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool struck;

  const ReceiptSheetLine({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.struck = false,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm - 0.5),
    child: Row(
      children: [
        Icon(
          icon,
          size: AppDimensions.finReceiptIcon,
          color: AppColors.finReceiptIcon,
        ),
        const SizedBox(width: AppSpacing.sm),
        // La valeur prend sa place d'abord : c'est le libellé qui se replie.
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 5,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.finance.copyWith(
              fontSize: AppTypography.bodySmall.fontSize,
              fontWeight: FontWeight.w700,
              color: struck
                  ? AppColors.finDashCancel
                  : valueColor ?? AppColors.financeInk,
              decoration: struck ? TextDecoration.lineThrough : null,
              decorationColor: AppColors.finDashCancel,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ),
  );
}
