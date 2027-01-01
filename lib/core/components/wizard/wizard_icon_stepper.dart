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
      leftTones: (_pathTone(i - 0.5), _pathTone(i.toDouble())),
      rightTones: (_pathTone(i.toDouble()), _pathTone(i + 0.5)),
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

  /// La couleur du chemin parcouru en [position] : un seul dégradé, de la
  /// teinte de la première étape à celle de l'étape courante.
  Color _pathTone(double position) {
    final current = progression.currentStep.clamp(0, items.length - 1);
    if (current == 0) return items.first.tone;
    final t = (position / current).clamp(0.0, 1.0);
    return Color.lerp(items.first.tone, items[current].tone, t)!;
  }
}

class _StepCell extends StatefulWidget {
  final WizardIconStepItem item;
  final WizardStepStatus status;
  final double dot;
  final bool compact;
  final bool reduceMotion;
  final bool leftActive;
  final bool rightActive;
  final (Color, Color) leftTones;
  final (Color, Color) rightTones;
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
    required this.leftTones,
    required this.rightTones,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  @override
  State<_StepCell> createState() => _StepCellState();
}

/// M3 (spec Assistant d'inscription v2.1) : la pastille qui devient courante
/// ou faite rebondit (0,4 → 1,12 → 1, 550 ms) ; le trait se remplit dans le
/// même temps. Rien en mouvement réduit.
class _StepCellState extends State<_StepCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppMotion.trackFill,
    value: 1,
  );

  /// Q16 : la pastille focalisée au clavier s'entoure de l'or doux.
  bool _focused = false;

  WizardStepStatus get status => widget.status;
  WizardIconStepItem get item => widget.item;
  double get dot => widget.dot;
  bool get compact => widget.compact;
  bool get reduceMotion => widget.reduceMotion;
  VoidCallback? get onTap => widget.onTap;

  @override
  void didUpdateWidget(covariant _StepCell old) {
    super.didUpdateWidget(old);
    final becameCurrent = status.isCurrent && !old.status.isCurrent;
    final becameDone = status.isDone && !status.isCurrent && !old.status.isDone;
    if ((becameCurrent || becameDone) && !reduceMotion) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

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
        onFocusChange: (f) => setState(() => _focused = f),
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
                    Expanded(
                      child: _track(
                        !widget.isFirst,
                        widget.leftActive,
                        widget.leftTones,
                        fromStart: true,
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _pop,
                      builder: (context, child) => Transform.scale(
                        scale:
                            AppDimensions.asstStepPopFrom +
                            (1 - AppDimensions.asstStepPopFrom) *
                                AppMotion.overshoot.transform(_pop.value),
                        child: child,
                      ),
                      child: AnimatedContainer(
                        duration: duration,
                        width: dot,
                        height: dot,
                        decoration: _withFocus(_decoration()),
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
                    ),
                    Expanded(
                      child: _track(
                        !widget.isLast,
                        widget.rightActive,
                        widget.rightTones,
                        fromStart: true,
                      ),
                    ),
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
                        : FontWeight.w600,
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

  /// Le trait : une piste grise, et la couleur qui s'allonge (ou se
  /// raccourcit) de gauche à droite.
  Widget _track(
    bool visible,
    bool active,
    (Color, Color) tones, {
    required bool fromStart,
  }) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      height: AppDimensions.asstStepTrack,
      color: AppColors.asstStepTrack,
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: active ? 1 : 0),
        duration: reduceMotion ? Duration.zero : AppMotion.trackFill,
        curve: AppMotion.glide,
        builder: (context, f, _) => FractionallySizedBox(
          widthFactor: f,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [tones.$1, tones.$2]),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _withFocus(BoxDecoration d) => _focused
      ? d.copyWith(
          border: Border.all(
            color: AppColors.orDoux,
            width: AppDimensions.asstFocusRing,
          ),
        )
      : d;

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
      return BoxDecoration(
        color: AppColors.asstStepDone,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.asstStepDone.withValues(
              alpha: AppDimensions.asstStepHaloAlpha,
            ),
            spreadRadius: AppDimensions.asstStepDoneHalo,
          ),
        ],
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
