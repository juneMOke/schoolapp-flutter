import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_layout.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'en-tête terre cuite du classement.
class ClassRankingHead extends StatelessWidget {
  final ClassRankingLayout layout;

  const ClassRankingHead({super.key, required this.layout});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.labelMedium.copyWith(
      color: AppColors.surfaceRaised,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    Text label(String text, {TextAlign? align}) => Text(
      text,
      textAlign: align,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    return ColoredBox(
      color: AppColors.terreCuite,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppDimensions.rcvHead),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              SizedBox(
                width: layout.sized(AppDimensions.rcvRank),
                child: label(l10n.rcvColRank),
              ),
              Expanded(flex: 2, child: label(l10n.rclColStudent)),
              for (final c in layout.columns)
                SizedBox(
                  width: layout.sized(AppDimensions.rcvScore),
                  child: label(
                    c.isExam ? l10n.rcvColExam : c.code,
                    align: TextAlign.end,
                  ),
                ),
              if (layout.full) ...[
                const SizedBox(width: AppDimensions.rdTilePad),
                SizedBox(
                  width: layout.sized(AppDimensions.rcvEvolution),
                  child: label(l10n.rclColEvolution),
                ),
                Expanded(child: label(l10n.rclColAverage)),
              ],
              SizedBox(
                width:
                    layout.sized(AppDimensions.rcvPercent) +
                    AppDimensions.rdTilePad +
                    AppDimensions.rdRowEye,
                child: label(l10n.rcvColDetail, align: TextAlign.end),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
