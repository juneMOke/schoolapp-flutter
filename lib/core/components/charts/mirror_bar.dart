import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Deux effectifs en miroir autour d'un axe : une pyramide à une ligne.
///
/// Composée pour l'effectif par classe (TDB Inscriptions v2, bloc C) : les
/// filles s'étendent à gauche de l'axe, les garçons à droite, chaque nombre
/// à l'extérieur de sa barre. `EteeloSplitBar` ne convenait pas : c'est une
/// barre à 100 %, qui dit des parts, pas des effectifs comparables d'une
/// ligne à l'autre.
///
/// Toutes les lignes d'un tableau partagent [scaleMax] — la plus grande
/// valeur d'un côté ou de l'autre —, sans quoi une classe de 20 aurait des
/// barres aussi longues qu'une classe de 60. L'axe tombe au milieu de la
/// largeur reçue : d'une ligne à l'autre, il reste aligné.
///
/// [compact] : la variante du téléphone, au demi-axe court
/// ([AppDimensions.mirrorBarCompactHalfWidth]).
class MirrorBar extends StatelessWidget {
  final int left;
  final int right;
  final int scaleMax;
  final Color leftColor;
  final Color rightColor;
  final bool compact;

  /// Lu à la place du dessin : « 35 filles, 49 garçons ».
  final String semanticsLabel;

  const MirrorBar({
    super.key,
    required this.left,
    required this.right,
    required this.scaleMax,
    required this.leftColor,
    required this.rightColor,
    required this.semanticsLabel,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final tempo = DashboardMotion.of(context);
    final animate =
        !MediaQuery.disableAnimationsOf(context) && tempo.figuresMove;
    // Mesurer avec le style effectivement peint : le Text hérite de la police
    // du thème (DefaultTextStyle) avant d'appliquer le nôtre.
    final ambient = DefaultTextStyle.of(context).style;
    TextStyle numberStyle(Color color) => ambient
        .merge(AppTextStyles.caption)
        .copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontFeatures: AppTextStyles.tabularFigures,
        );
    // La place d'un nombre est celle du plus large possible : sans elle,
    // l'axe se décalerait d'une ligne à l'autre selon les chiffres.
    final reserve =
        (TextPainter(
              text: TextSpan(
                text: formatCount(math.max(scaleMax, math.max(left, right))),
                style: numberStyle(leftColor),
              ),
              textDirection: Directionality.of(context),
              textScaler: textScaler,
              maxLines: 1,
            )..layout()).width
            // Un texte rendu occupe sa largeur arrondie au pixel supérieur.
            .ceilToDouble() +
        AppDimensions.mirrorBarLabelGap +
        AppDimensions.mirrorBarAxisGap / 2;

    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final half = constraints.maxWidth.isFinite
              ? constraints.maxWidth / 2
              : AppDimensions.mirrorBarCompactHalfWidth + reserve;
          final barMax = compact
              ? AppDimensions.mirrorBarCompactHalfWidth
              : math.max(0.0, half - reserve);
          double lengthOf(int v) =>
              scaleMax <= 0 ? 0 : barMax * (v / scaleMax).clamp(0, 1);

          return Row(
            mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
            children: [
              _half(
                expand: !compact,
                alignment: MainAxisAlignment.end,
                children: [
                  Text(formatCount(left), style: numberStyle(leftColor)),
                  const SizedBox(width: AppDimensions.mirrorBarLabelGap),
                  _bar(
                    duration: tempo.bars,
                    lengthOf(left),
                    leftColor,
                    towardsAxis: Alignment.centerRight,
                    animate: animate,
                  ),
                  const SizedBox(width: AppDimensions.mirrorBarAxisGap / 2),
                ],
              ),
              _half(
                expand: !compact,
                alignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(width: AppDimensions.mirrorBarAxisGap / 2),
                  _bar(
                    duration: tempo.bars,
                    lengthOf(right),
                    rightColor,
                    towardsAxis: Alignment.centerLeft,
                    animate: animate,
                  ),
                  const SizedBox(width: AppDimensions.mirrorBarLabelGap),
                  Text(formatCount(right), style: numberStyle(rightColor)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _half({
    required bool expand,
    required MainAxisAlignment alignment,
    required List<Widget> children,
  }) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: alignment,
      children: children,
    );
    return expand
        ? Expanded(
            child: Row(mainAxisAlignment: alignment, children: [row]),
          )
        : row;
  }

  /// Une demi-barre, qui fonce vers l'axe : la lecture part du centre. Elle
  /// pousse depuis l'axe à son arrivée (rien en « réduire les animations »).
  Widget _bar(
    double length,
    Color color, {
    required Alignment towardsAxis,
    required bool animate,
    required Duration duration,
  }) {
    if (!animate) return _barOf(length, color, towardsAxis);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: length),
      duration: duration,
      curve: AppMotion.outCurve,
      builder: (context, l, _) => _barOf(l, color, towardsAxis),
    );
  }

  Widget _barOf(double length, Color color, Alignment towardsAxis) {
    // Arrondie au bout, à peine contre l'axe : les deux moitiés se lisent
    // séparément, de part et d'autre d'un fin interstice.
    const outer = Radius.circular(AppDimensions.mirrorBarRadius);
    const inner = Radius.circular(AppDimensions.mirrorBarAxisRadius);
    final radius = BorderRadius.horizontal(
      left: towardsAxis == Alignment.centerRight ? outer : inner,
      right: towardsAxis == Alignment.centerLeft ? outer : inner,
    );
    return Container(
      width: length,
      height: AppDimensions.mirrorBarHeight,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: towardsAxis == Alignment.centerRight
              ? Alignment.centerLeft
              : Alignment.centerRight,
          end: towardsAxis,
          colors: [
            color.withValues(alpha: AppDimensions.mirrorBarFadeAlpha),
            color,
          ],
        ),
      ),
    );
  }
}
