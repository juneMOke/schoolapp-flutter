import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/wizard/wizard_step_progression.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une étape de [WizardIconStepper].
class WizardIconStepItem {
  final String label;
  final IconData icon;

  /// Teinte de l'étape quand elle est courante.
  final Color tone;

  /// Ligne sous le libellé (« facultatif »), ou rien.
  final String? hint;

  /// Ce que lit un lecteur d'écran (« Étape 2 sur 8, Adresse, faite »).
  final String semanticsLabel;

  const WizardIconStepItem({
    required this.label,
    required this.icon,
    required this.tone,
    required this.semanticsLabel,
    this.hint,
  });
}

/// Frise d'assistant à pastilles iconées (née avec l'assistant d'inscription
/// v2) : une pastille par étape reliée par un trait, faite = coche verte,
/// courante = teinte de l'étape avec un halo, à venir = grisée et inerte.
///
/// La mécanique (qui est fait, qui est atteignable) est celle de
/// [WizardStepProgression] ; seul l'habillage est neuf. En [compact] (sous
/// 760), les pastilles rétrécissent, seule l'étape courante garde son libellé,
/// et chaque pastille garde une cible de 48 dp.
class WizardIconStepper extends StatelessWidget {
  final List<WizardIconStepItem> items;
  final WizardStepProgression progression;
  final ValueChanged<int> onStepTap;
  final bool compact;

  const WizardIconStepper({
    super.key,
    required this.items,
    required this.progression,
    required this.onStepTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final dot = compact
        ? AppDimensions.asstStepDotCompact
        : AppDimensions.asstStepDot;
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) _column(i, dot, reduceMotion),
      ],
    );
    if (!compact) return FittedBox(fit: BoxFit.scaleDown, child: row);
    // En compact, seul le libellé courant s'écrit : sous sa pastille, mais
    // sur toute la largeur — sa colonne (un huitième) le couperait.
    final current = progression.currentStep.clamp(0, items.length - 1);
    final x = -1 + 2 * (current + 0.5) / items.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Align(
          alignment: Alignment(x, 0),
          child: Text(
            items[current].label,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _column(int i, double dot, bool reduceMotion) {
    final status = progression.statusAt(i);
    final item = items[i];
    final cell = _StepCell(
      item: item,
      status: status,
      dot: dot,
      compact: compact,
      reduceMotion: reduceMotion,
      leftActive: i > 0 && _connectorActive(i - 1),
      rightActive: _connectorActive(i),
      leftTone: i > 0 ? _toneOf(i - 1) : null,
      rightTone: _toneOf(i),
      isFirst: i == 0,
      isLast: i == items.length - 1,
      onTap: status.canTap && !status.isCurrent ? () => onStepTap(i) : null,
    );
    return compact
        ? Expanded(child: cell)
        : SizedBox(width: AppDimensions.asstStepColumn, child: cell);
  }

  /// Le trait après [i] s'allume quand la suivante est faite ou courante.
  bool _connectorActive(int i) {
    if (i >= items.length - 1) return false;
    final left = progression.statusAt(i);
    final right = progression.statusAt(i + 1);
    return left.isDone && (right.isDone || right.isCurrent);
  }

  Color _toneOf(int i) => items[i].tone;
}

class _StepCell extends StatelessWidget {
  final WizardIconStepItem item;
  final WizardStepStatus status;
  final double dot;
  final bool compact;
  final bool reduceMotion;
  final bool leftActive;
  final bool rightActive;
  final Color? leftTone;
  final Color rightTone;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  const _StepCell({
    required this.item,
    required this.status,
    required this.dot,
    required this.compact,
    required this.reduceMotion,
    required this.leftActive,
    required this.rightActive,
    required this.leftTone,
    required this.rightTone,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  Color get _ink => status.isCurrent
      ? item.tone
      : status.isDone
      ? AppColors.asstStepDone
      : AppColors.asstStepIdleInk;

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion ? Duration.zero : AppMotion.fast;
    final showLabel = !compact;
    return Semantics(
      button: onTap != null,
      selected: status.isCurrent,
      label: item.semanticsLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: AppDimensions.minTouchTarget,
                child: Row(
                  children: [
                    Expanded(child: _track(!isFirst, leftActive, leftTone)),
                    AnimatedContainer(
                      duration: duration,
                      width: dot,
                      height: dot,
                      decoration: _decoration(),
                      child: Icon(
                        status.isDone && !status.isCurrent
                            ? Icons.check_rounded
                            : item.icon,
                        size: compact
                            ? AppDimensions.asstStepGlyphCompact
                            : AppDimensions.asstStepGlyph,
                        color: status.isCurrent || status.isDone
                            ? AppColors.blancCasse
                            : AppColors.asstStepIdleInk,
                      ),
                    ),
                    Expanded(child: _track(!isLast, rightActive, rightTone)),
                  ],
                ),
              ),
              if (showLabel) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  item.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  softWrap: true,
                  overflow: TextOverflow.visible,
                  style: AppTextStyles.caption.copyWith(
                    color: _ink,
                    fontWeight: status.isCurrent || status.isDone
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                if (item.hint != null && !compact)
                  Text(
                    item.hint!,
                    textAlign: TextAlign.center,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.asstStepIdleInk,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _track(bool visible, bool active, Color? tone) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      height: AppDimensions.asstStepTrack,
      color: active
          ? (tone ?? AppColors.asstStepDone)
          : AppColors.asstStepTrack,
    );
  }

  BoxDecoration _decoration() {
    if (status.isCurrent) {
      return BoxDecoration(
        color: item.tone,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: item.tone.withValues(alpha: AppDimensions.asstStepHaloAlpha),
            spreadRadius: AppDimensions.asstStepHalo,
          ),
        ],
      );
    }
    if (status.isDone) {
      return const BoxDecoration(
        color: AppColors.asstStepDone,
        shape: BoxShape.circle,
      );
    }
    return BoxDecoration(
      color: AppColors.asstStepIdleFill,
      shape: BoxShape.circle,
      border: Border.all(
        color: AppColors.asstStepIdleBorder,
        width: AppDimensions.asstStepIdleBorder,
      ),
    );
  }
}
