import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_min_width_scroll.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_format.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_stats.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une barre par branche sur une échelle fixe de 0 à 100 % : la moyenne de
/// classe (terre cuite sous 50 %), un point d'or pour la meilleure note, et
/// le trait des 50 % en travers. Toucher une barre classe la grille.
class PalmaresBranchChart extends StatelessWidget {
  final List<PalmaresBranchStat> branches;
  final Map<String, String> codes;
  final String? sortedLigneId;
  final ValueChanged<String> onSort;

  const PalmaresBranchChart({
    super.key,
    required this.branches,
    required this.codes,
    required this.sortedLigneId,
    required this.onSort,
  });

  static Color barColor(double percent) => percent < PalmaresStats.passPercent
      ? AppColors.terreCuite
      : AppColors.bleuArdoise;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final height = AppDimensions.palmaresBranchChart * scale;
    // Le haut garde la place du chiffre posé sur une barre à 100 %.
    final area = height - AppSpacing.xl * scale;
    const gap = AppSpacing.sm;
    // Sur un écran étroit, les barres gardent leur largeur et défilent.
    return EteeloMinWidthScroll(
      minWidth:
          branches.length *
          (AppDimensions.palmaresBranchMinWidth * scale + gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.borderStrong),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, b) in branches.indexed) ...[
                          if (i > 0) const SizedBox(width: gap),
                          Expanded(child: _bar(context, b, area)),
                        ],
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: area * PalmaresStats.passPercent / 100,
                  child: const IgnorePointer(child: PalmaresHalfLine()),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (final (i, b) in branches.indexed) ...[
                if (i > 0) const SizedBox(width: gap),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      codes[b.branche.ligneId] ?? b.branche.libelleCourt,
                      style: AppTypography.labelSmall.copyWith(
                        color: b.branche.ligneId == sortedLigneId
                            ? AppColors.bleuProfond
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, PalmaresBranchStat b, double area) {
    final l10n = AppLocalizations.of(context)!;
    final average = b.averagePercent;
    final best = b.bestPercent;
    final sorted = b.branche.ligneId == sortedLigneId;
    final barHeight = average == null
        ? 0.0
        : area * average.clamp(0, 100) / 100;
    final color = average == null
        ? AppColors.border
        : sorted
        ? AppColors.bleuProfond
        : barColor(average);
    return Semantics(
      button: true,
      selected: sorted,
      label: l10n.palmaresBranchesBarSemantics(
        b.branche.libelleCourt,
        average == null ? PalmaresFormat.dash : PalmaresFormat.percent(average),
        best == null ? PalmaresFormat.dash : PalmaresFormat.percent(best),
      ),
      excludeSemantics: true,
      child: Tooltip(
        message: b.branche.libelleCourt,
        child: InkWell(
          onTap: () => onSort(b.branche.ligneId),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimensions.palmaresBranchBarMax,
                    ),
                    child: Container(
                      width: double.infinity,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppSpacing.xs),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (average != null)
                Positioned(
                  bottom: barHeight + AppSpacing.xs,
                  left: 0,
                  right: 0,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      average.round().toString(),
                      style: AppTypography.labelSmall.copyWith(
                        color: average < PalmaresStats.passPercent
                            ? AppColors.terreCuiteDark
                            : AppColors.bleuProfond,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              if (best != null)
                Positioned(
                  bottom:
                      area * best.clamp(0, 100) / 100 -
                      AppDimensions.palmaresBestDot / 2,
                  child: const PalmaresBestDot(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le point de la meilleure note.
class PalmaresBestDot extends StatelessWidget {
  const PalmaresBestDot({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.palmaresBestDot,
    height: AppDimensions.palmaresBestDot,
    decoration: BoxDecoration(
      color: AppColors.orDoux,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.surfaceRaised),
      boxShadow: const [BoxShadow(color: AppColors.orDoux, spreadRadius: 1)],
    ),
  );
}

/// Le trait pointillé des 50 %.
class PalmaresHalfLine extends StatelessWidget {
  final double? width;

  const PalmaresHalfLine({super.key, this.width});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: AppDimensions.palmaresHalfLine,
    child: const CustomPaint(painter: _DashPainter()),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textSecondary
      ..strokeWidth = size.height;
    const dash = AppDimensions.palmaresHalfDash;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dash).clamp(0, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter oldDelegate) => false;
}
