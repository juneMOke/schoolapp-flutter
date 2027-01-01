import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Le mouvement de la famille Résultats (tableau de bord, saisie des notes,
/// bulletins) : le même langage partout, et rien en « réduire les
/// animations ».

/// L'animation est-elle permise ? (reduced-motion respecté partout.)
bool resultsMotion(BuildContext context) =>
    !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);

/// Un nombre qui monte vers sa valeur, et défile vers la suivante quand la
/// page change de question. Sans animation, la valeur est posée d'emblée.
class ResultsCount extends StatelessWidget {
  final double? value;
  final String Function(double value) format;
  final TextStyle style;

  /// Le texte sans valeur.
  final String empty;

  const ResultsCount({
    super.key,
    required this.value,
    required this.format,
    required this.style,
    this.empty = '—',
  });

  @override
  Widget build(BuildContext context) {
    final target = value;
    if (target == null) return Text(empty, style: style);
    final tempo = DashboardMotion.of(context);
    if (!resultsMotion(context) || !tempo.figuresMove) {
      return Text(format(target), style: style);
    }
    // Le lecteur d'écran ne lit que la valeur finale (A14) : les chiffres
    // qui défilent ne sont pas annoncés.
    return Semantics(
      label: format(target),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: target),
          duration: tempo.count,
          curve: AppMotion.outCurve,
          builder: (context, v, _) => Text(format(v), style: style),
        ),
      ),
    );
  }
}

/// Une jauge horizontale qui pousse depuis zéro (`percent` sur 100), et
/// glisse vers sa nouvelle valeur quand elle change.
class ResultsGauge extends StatelessWidget {
  final double? percent;
  final Color color;
  final Color track;
  final double height;

  /// Un repère vertical (la moitié des points), en % de la largeur.
  final double? marker;

  /// Le trait clair d'un bandeau sombre ; foncé par défaut.
  final Color markerColor;

  /// Un dégradé, du clair au plein, dans le remplissage.
  final bool fade;

  /// Le bout du remplissage arrondi, comme celui du rail.
  final bool roundEnd;

  const ResultsGauge({
    super.key,
    required this.percent,
    required this.color,
    this.track = AppColors.rtbGaugeTrack,
    this.height = AppDimensions.rtbGauge,
    this.marker,
    this.markerColor = AppColors.rtbGaugeMarker,
    this.fade = false,
    this.roundEnd = false,
  });

  Widget _end(Widget fill) => roundEnd
      ? ClipRRect(borderRadius: BorderRadius.circular(height / 2), child: fill)
      : fill;

  @override
  Widget build(BuildContext context) {
    final target = ((percent ?? 0) / 100).clamp(0.0, 1.0);
    Widget bar(double f, Color c) => SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(height / 2),
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: track)),
                  // L'Align prend toute la largeur offerte : sans lui, la pile
                  // n'était large que du remplissage et le rail disparaissait
                  // (recette du 2026-12-09, « les jauges ne sont pas pleines »).
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: f,
                      heightFactor: 1,
                      child: _end(
                        fade
                            ? DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color.lerp(c, Colors.white, 0.4)!,
                                      c,
                                    ],
                                  ),
                                ),
                              )
                            : ColoredBox(color: c),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (marker != null)
            Align(
              alignment: Alignment(-1 + 2 * (marker! / 100).clamp(0.0, 1.0), 0),
              child: OverflowBox(
                maxHeight: height + AppDimensions.rtbGaugeMarkerOverhang * 2,
                child: Container(
                  width: AppDimensions.rtbGaugeMarker,
                  height: height + AppDimensions.rtbGaugeMarkerOverhang * 2,
                  color: markerColor,
                ),
              ),
            ),
        ],
      ),
    );
    final tempo = DashboardMotion.of(context);
    if (!resultsMotion(context) || !tempo.figuresMove) {
      return bar(target, color);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: tempo.gauge,
      curve: AppMotion.outCurve,
      builder: (context, f, _) => TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: color),
        duration: AppMotion.standard,
        builder: (context, c, _) => bar(f, c ?? color),
      ),
    );
  }
}

/// Le survol d'un élément de la page (spec §4.7) : [builder] reçoit `true`
/// tant que le pointeur est dessus. Sans souris (tablette), il reste `false`.
class ResultsHover extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered) builder;

  const ResultsHover({super.key, required this.builder});

  @override
  State<ResultsHover> createState() => _ResultsHoverState();
}

class _ResultsHoverState extends State<ResultsHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: widget.builder(context, _hovered),
  );
}

/// Une carte qui se soulève avec une ombre au survol (podium, classe en
/// préparation). En « réduire les animations », elle ne bouge pas.
class ResultsLift extends StatelessWidget {
  final Widget child;
  final double radius;

  /// De combien la carte se soulève.
  final double rise;

  const ResultsLift({
    super.key,
    required this.child,
    this.radius = AppDimensions.rtbGroupRadius,
    this.rise = AppDimensions.rtbHoverLift,
  });

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    return ResultsHover(
      builder: (context, hovered) {
        final up = hovered && motion;
        return AnimatedContainer(
          duration: motion ? AppMotion.fast : Duration.zero,
          curve: AppMotion.outCurve,
          transform: Matrix4.translationValues(0, up ? -rise : 0, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: up
                    ? AppColors.rtbHoverShadow
                    : AppColors.rtbHoverShadowNone,
                blurRadius: AppDimensions.rtbHoverShadowBlur,
                offset: const Offset(0, AppDimensions.rtbHoverShadowY),
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// Un reflet qui passe une fois sur [child] après son entrée en cascade (la
/// carte du 1er). Rien en « réduire les animations ».
class ResultsShine extends StatefulWidget {
  final Widget child;
  final double radius;

  /// Le reflet passe à chaque survol plutôt qu'une fois après l'entrée (le
  /// bouton or du palmarès). Désactivé par défaut.
  final bool onHover;

  const ResultsShine({
    super.key,
    required this.child,
    this.radius = AppDimensions.rtbGroupRadius,
    this.onHover = false,
  });

  @override
  State<ResultsShine> createState() => _ResultsShineState();
}

class _ResultsShineState extends State<ResultsShine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: AppMotion.shine,
  );
  Timer? _timer;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled || widget.onHover || !resultsMotion(context)) return;
    _scheduled = true;
    final wait =
        AppMotion.stagger * EntranceRank.of(context) + AppMotion.entranceSlow;
    _timer = Timer(wait, () {
      if (mounted) _sweep.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stack = _stack();
    if (!widget.onHover) return stack;
    return MouseRegion(
      onEnter: (_) {
        if (resultsMotion(context) && !_sweep.isAnimating) {
          _sweep.forward(from: 0);
        }
      },
      child: stack,
    );
  }

  Widget _stack() => Stack(
    // La carte garde toute la place offerte (marche du podium étirée) :
    // une pile lâche la réduirait à son contenu.
    fit: StackFit.passthrough,
    children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: AnimatedBuilder(
              animation: _sweep,
              builder: (context, _) {
                final t = _sweep.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                // Une bande claire en biais, de la gauche vers la droite.
                final x = -1.5 + 3 * t;
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(x - 0.5, -1),
                      end: Alignment(x + 0.5, 1),
                      colors: const [
                        AppColors.rtbShineClear,
                        AppColors.rtbShine,
                        AppColors.rtbShineClear,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ],
  );
}

/// Un titre qui se renouvelle quand son texte change : l'ancien s'efface,
/// le nouveau monte en fondu (bandeau de la saisie des notes, du palmarès).
/// Sans animation, le texte change d'emblée.
class ResultsTitleSwap extends StatelessWidget {
  final String text;
  final TextStyle style;

  const ResultsTitleSwap({super.key, required this.text, required this.style});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: resultsMotion(context) ? AppMotion.titleSwap : Duration.zero,
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, AppDimensions.coteTitleSlide),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    ),
    layoutBuilder: (current, previous) => Stack(
      alignment: AlignmentDirectional.topStart,
      children: [...previous, ?current],
    ),
    child: Text(text, key: ValueKey(text), style: style),
  );
}
