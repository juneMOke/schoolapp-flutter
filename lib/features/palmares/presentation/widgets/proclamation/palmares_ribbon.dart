import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_mention_look.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le ruban d'une mention, son nombre d'élèves et un filet (R5). Il s'étire
/// de gauche à droite à chaque lecture (M2).
class PalmaresRibbon extends StatelessWidget {
  final ResultsMention? mention;
  final String detail;

  /// À droite, au lieu du filet (la flèche de « Sous le seuil »).
  final Widget? trailing;

  static const _maxShare = 0.62;

  const PalmaresRibbon({
    super.key,
    required this.mention,
    required this.detail,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = palmaresMentionLook(mention);
    final ribbon = Container(
      constraints: const BoxConstraints(minHeight: AppDimensions.rpvRibbon),
      padding: const EdgeInsetsDirectional.only(
        start: AppDimensions.rdFriseGap + AppDimensions.rpvRibbonEdge,
        end: AppDimensions.rdTilePad,
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          ResultsMentionLook.label(l10n, mention),
          style: AppTypography.resultsBannerControl.copyWith(color: look.ink),
        ),
      ),
    );
    final edged = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: ClipRRect(
            borderRadius: const BorderRadiusDirectional.horizontal(
              end: AppRadius.pill,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: look.soft,
                border: BorderDirectional(
                  start: BorderSide(
                    color: look.edge,
                    width: AppDimensions.rpvRibbonEdge,
                  ),
                ),
              ),
              child: ribbon,
            ),
          ),
        ),
      ],
    );
    final text = Text(
      detail,
      style: AppTypography.rdCardNote.copyWith(color: AppColors.textMutedAa),
    );
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          ConstrainedBox(
            // Un nom long passe à la ligne plutôt que de chasser le compte.
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth * _maxShare,
            ),
            child: !resultsMotion(context)
                ? edged
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: AppMotion.listCascade,
                    curve: AppMotion.spring,
                    child: edged,
                    builder: (context, t, child) => ClipRect(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: t,
                        child: child,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: AppDimensions.rdFriseGap),
          if (trailing == null) ...[
            // Le reste de la place, bornée : le filet prend ce qu'il laisse.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.max(
                  0,
                  constraints.maxWidth * (1 - _maxShare) -
                      AppDimensions.rdFriseGap * 2,
                ),
              ),
              child: text,
            ),
            const SizedBox(width: AppDimensions.rdFriseGap),
            const Expanded(
              child: Divider(height: 1, color: AppColors.rdNeutralCell),
            ),
          ] else ...[
            Expanded(child: text),
            trailing!,
          ],
        ],
      ),
    );
  }
}
