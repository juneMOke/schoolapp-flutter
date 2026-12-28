import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre filles / garçons : deux couleurs séparées d'un filet blanc, sur
/// [share] de la largeur. Elle pousse à son arrivée. Les nombres sont écrits
/// à côté par l'appelant : la barre se tait au lecteur d'écran.
class ClassDashSplitBar extends StatelessWidget {
  final ClassLoad load;
  final double height;
  final double share;

  const ClassDashSplitBar({
    super.key,
    required this.load,
    required this.height,
    this.share = 1,
  });

  @override
  Widget build(BuildContext context) {
    final parts = [
      (load.girls, AppColors.clsDashGirls),
      (load.boys, AppColors.clsDashBoys),
      (load.others, AppColors.clsDashOthers),
    ].where((p) => p.$1 > 0).toList();
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: share.clamp(0, 1)),
        duration: etDuration(context, AppMotion.dashBars),
        curve: AppMotion.glide,
        builder: (context, value, child) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: value,
          child: child,
        ),
        child: ClipRRect(
          borderRadius: AppRadius.brPill,
          child: SizedBox(
            height: height,
            child: parts.isEmpty
                ? const ColoredBox(color: AppColors.clsDashRail)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppDimensions.clsDashSplitGap,
                    children: [
                      for (final (count, color) in parts)
                        Expanded(
                          flex: count,
                          child: ColoredBox(color: color),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Une barre d'une seule couleur sur sa piste (l'effectif d'une classe).
class ClassDashLoadBar extends StatelessWidget {
  final double share;
  final Color color;

  const ClassDashLoadBar({super.key, required this.share, required this.color});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: AppRadius.brPill,
      child: ColoredBox(
        color: AppColors.clsDashRail,
        child: SizedBox(
          height: AppDimensions.clsDashRowBar,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: share.clamp(0, 1)),
            duration: etDuration(context, AppMotion.dashBars),
            curve: AppMotion.glide,
            builder: (context, value, child) => FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: value,
              child: child,
            ),
            child: ColoredBox(color: color),
          ),
        ),
      ),
    ),
  );
}

/// « ■ Filles  ■ Garçons ».
class ClassDashLegend extends StatelessWidget {
  /// Des élèves n'ont ni fille ni garçon au dossier : la barre a un troisième
  /// morceau, que la légende nomme.
  final bool others;

  const ClassDashLegend({super.key, this.others = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget entry(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.tight,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppSpacing.xs),
          ),
          child: const SizedBox.square(dimension: AppDimensions.clsDashSwatch),
        ),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.financeBodyInk,
          ),
        ),
      ],
    );
    return Wrap(
      spacing: AppSpacing.gridGap,
      runSpacing: AppSpacing.xs,
      children: [
        entry(AppColors.clsDashGirls, l10n.clsDashGirls),
        entry(AppColors.clsDashBoys, l10n.clsDashBoys),
        if (others) entry(AppColors.clsDashOthers, l10n.clsDashOthers),
      ],
    );
  }
}

/// « 27 F · 15 G », chaque nombre dans sa couleur.
class ClassDashCounts extends StatelessWidget {
  final ClassLoad load;

  const ClassDashCounts({super.key, required this.load});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Text.rich(
      TextSpan(
        style: AppTypography.bodySmall.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textMutedAa,
        ),
        children: [
          TextSpan(
            text: l10n.clsDashGirlsShort(load.girls),
            style: const TextStyle(color: AppColors.clsDashGirls),
          ),
          const TextSpan(text: ' · '),
          TextSpan(
            text: l10n.clsDashBoysShort(load.boys),
            style: const TextStyle(color: AppColors.clsDashBoys),
          ),
          if (load.others > 0)
            TextSpan(text: ' · ${l10n.clsDashOthersShort(load.others)}'),
        ],
      ),
    );
  }
}
