import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/step_page_card.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';

/// Les paliers de l'assistant (§04.2), mesurés sur l'écran entier.
class AssistantLayoutMode {
  /// Sous 760 : disposition téléphone.
  final bool compact;

  /// Dès 976 (Q12) : aperçu à droite.
  final bool side;

  /// Sous 480 de haut (Q11) : frise réduite, bandeau d'aperçu masqué.
  final bool low;

  const AssistantLayoutMode({
    required this.compact,
    required this.side,
    required this.low,
  });

  factory AssistantLayoutMode.of(Size size) => AssistantLayoutMode(
    compact: size.width < AppBreakpoints.detailCompactMax,
    side: size.width >= AppBreakpoints.sideBySideMin,
    low: size.height < AppBreakpoints.bannerCompactMaxHeight,
  );
}

/// La disposition plein écran : frise, zone de saisie qui défile (carte +
/// aperçu), pied fixe.
class AssistantLayout extends StatelessWidget {
  final AssistantLayoutMode mode;
  final AssistantStep step;
  final Widget stepper;
  final Widget stepBody;
  final Widget? issueBanner;
  final Widget sidePreview;
  final Widget bannerPreview;
  final Widget footer;

  const AssistantLayout({
    super.key,
    required this.mode,
    required this.step,
    required this.stepper,
    required this.stepBody,
    required this.issueBanner,
    required this.sidePreview,
    required this.bannerPreview,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pad = mode.compact ? AppSpacing.md : AppSpacing.xl;
    final card = _AnimatedCard(
      step: step,
      child: StepPageCard(
        key: ValueKey(step),
        uppercaseEyebrow: false,
        eyebrow: step.optional
            ? l10n.asstStepEyebrowOptional(step.number, step.label(l10n))
            : l10n.asstStepEyebrow(step.number, step.label(l10n)),
        title: step.title(l10n),
        subtitle: step.help(l10n),
        accentColor: step.tone,
        icon: step.icon,
        child: WizardFieldsGridScope(
          threeColumnMin: AppBreakpoints.asstFormGridThreeColMin,
          child: stepBody,
        ),
      ),
    );
    final cardColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        if (issueBanner != null) ...[
          const SizedBox(height: AppSpacing.md),
          issueBanner!,
        ],
      ],
    );
    final Widget body;
    if (mode.side) {
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.asstContentMaxWidth,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StepScroll(
                  step: step,
                  padding: EdgeInsets.fromLTRB(pad, pad, AppSpacing.lg, pad),
                  child: cardColumn,
                ),
              ),
              SizedBox(
                width: AppDimensions.asstPreviewWidth,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(0, pad, pad, pad),
                  child: sidePreview,
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      body = _StepScroll(
        step: step,
        padding: EdgeInsets.all(pad),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.asstCardMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!mode.low) ...[
                  bannerPreview,
                  const SizedBox(height: AppSpacing.md),
                ],
                cardColumn,
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surfaceRaised,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: mode.low ? 0 : AppSpacing.sm,
            ),
            child: stepper,
          ),
        ),
        Expanded(
          child: ColoredBox(color: AppColors.surface, child: body),
        ),
        footer,
      ],
    );
  }
}

/// L'entrée de la carte d'une étape : fondu + glissement (etStepIn), coupé
/// quand le système réduit les animations.
class _AnimatedCard extends StatelessWidget {
  final AssistantStep step;
  final Widget child;

  const _AnimatedCard({required this.step, required this.child});

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : AppMotion.stepIn,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => reduce
          ? child
          : FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.02),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
      child: child,
    );
  }
}

/// Chaque étape repart du haut (sinon la suivante s'ouvre à la hauteur où
/// l'on avait laissé la précédente).
class _StepScroll extends StatefulWidget {
  final AssistantStep step;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _StepScroll({
    required this.step,
    required this.padding,
    required this.child,
  });

  @override
  State<_StepScroll> createState() => _StepScrollState();
}

class _StepScrollState extends State<_StepScroll> {
  final _controller = ScrollController();

  @override
  void didUpdateWidget(covariant _StepScroll oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step && _controller.hasClients) {
      _controller.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _controller,
    padding: widget.padding,
    child: widget.child,
  );
}
