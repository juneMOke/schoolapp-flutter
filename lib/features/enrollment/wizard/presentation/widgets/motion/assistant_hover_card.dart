import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// M8 (spec v2.1, Q16) : une carte qui se soulève au survol (ombre et bord
/// plus marqué, 200 ms) et s'entoure du contour or doux de 3 px quand un de
/// ses boutons a le focus clavier. Sans fondu en mouvement réduit.
class AssistantHoverCard extends StatefulWidget {
  final Widget child;

  const AssistantHoverCard({super.key, required this.child});

  @override
  State<AssistantHoverCard> createState() => _AssistantHoverCardState();
}

class _AssistantHoverCardState extends State<AssistantHoverCard> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) {
        // Seul le focus clavier dessine le contour, pas un appui au doigt.
        final keyboard =
            FocusManager.instance.highlightMode ==
            FocusHighlightMode.traditional;
        setState(() => _focus = f && keyboard);
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : AppMotion.standard,
          curve: AppMotion.outCurve,
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            boxShadow: _hover
                ? const [
                    BoxShadow(
                      color: AppColors.asstCardHoverShadow,
                      offset: Offset(0, 10),
                      blurRadius: 24,
                    ),
                  ]
                : const [],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: _focus
                ? Border.all(
                    color: AppColors.orDoux,
                    width: AppDimensions.asstFocusRing,
                  )
                : _hover
                ? Border.all(color: AppColors.borderStrong)
                : null,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
