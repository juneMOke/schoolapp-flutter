import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';

/// Changer d'étape (spec v2.1 §6.2 M2, Q14, Q15) : l'étape quittée glisse et
/// s'efface (220 ms) pendant que la nouvelle glisse de 28 px depuis la droite
/// en avant, depuis la gauche en arrière (380 ms). Le changement est annoncé
/// aux lecteurs d'écran (« Étape n sur 8 · … »). En mouvement réduit, la
/// nouvelle étape est en place aussitôt.
class AssistantStepTransition extends StatefulWidget {
  final AssistantScreen step;

  /// L'annonce du changement d'étape.
  final String announcement;
  final Widget child;

  const AssistantStepTransition({
    super.key,
    required this.step,
    required this.announcement,
    required this.child,
  });

  @override
  State<AssistantStepTransition> createState() =>
      _AssistantStepTransitionState();
}

class _AssistantStepTransitionState extends State<AssistantStepTransition> {
  /// 1 en avant, −1 en arrière.
  double _direction = 1;

  /// Q15 : le focus va au nouvel écran (son conteneur), pas au bouton
  /// quitté.
  final _focus = FocusNode(debugLabel: 'assistant-screen', skipTraversal: true);

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AssistantStepTransition old) {
    super.didUpdateWidget(old);
    if (old.step == widget.step) return;
    _direction = widget.step.index >= old.step.index ? 1 : -1;
    final message = widget.announcement;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus.requestFocus();
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Focus(focusNode: _focus, child: _switcher(context));
  }

  Widget _switcher(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) return widget.child;
    final current = widget.child.key;
    return AnimatedSwitcher(
      duration: AppMotion.stepSlide,
      reverseDuration: AppMotion.standard,
      switchInCurve: AppMotion.glide,
      switchOutCurve: AppMotion.inCurve,
      layoutBuilder: (currentChild, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [
          // L'étape quittée ne reçoit plus aucun clic.
          for (final p in previous) IgnorePointer(child: p),
          ?currentChild,
        ],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == current;
        final shift = AppDimensions.asstStepSlide * _direction;
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final t = animation.value;
            // Entrante : de +shift à 0 ; sortante (t de 1 à 0) : vers −shift.
            final dx = incoming ? shift * (1 - t) : -shift * (1 - t);
            return Opacity(
              opacity: t.clamp(0.0, 1.0),
              child: Transform.translate(offset: Offset(dx, 0), child: child),
            );
          },
        );
      },
      child: widget.child,
    );
  }
}
