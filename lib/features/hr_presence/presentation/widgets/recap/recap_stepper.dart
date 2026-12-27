import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_pulse.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_step_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre étapes en ligne, reliées : faite (coche verte), en cours (or,
/// qui pulse), à venir (gris). Toucher une étape ouvre son panneau.
class RecapStepper extends StatelessWidget {
  final HrRecapClosing closing;
  final RecapStepTexts texts;
  final HrRecapStep selected;
  final ValueChanged<HrRecapStep> onSelect;

  /// Au téléphone, l'état de l'étape s'écrit en tête de son panneau.
  final bool compact;

  const RecapStepper({
    super.key,
    required this.closing,
    required this.texts,
    required this.selected,
    required this.onSelect,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final step in HrRecapStep.values)
        Expanded(
          child: _Step(
            step: step,
            closing: closing,
            detail: texts.detail(context, step),
            selected: step == selected,
            compact: compact,
            onTap: () => onSelect(step),
          ),
        ),
    ],
  );
}

class _Step extends StatelessWidget {
  final HrRecapStep step;
  final HrRecapClosing closing;
  final String detail;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _Step({
    required this.step,
    required this.closing,
    required this.detail,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final done = closing.isDone(step);
    // Le trait avance d'un cran par étape faite, dans l'ordre où elles le sont.
    final reached = HrRecapStep.values.where(closing.isDone).length;
    final current = !done && step == closing.current;
    final failed =
        step == HrRecapStep.sent && closing.sending == HrRecapSending.failed;
    final label = RecapStepTexts.label(l10n, step);
    final ink = done
        ? AppColors.presenceMarkPresentInk
        : current || selected
        ? AppColors.financeInk
        : AppColors.textMutedAa;
    return Semantics(
      button: true,
      selected: selected,
      label: [
        l10n.hrPresRecapStepA11y(
          step.index + 1,
          label,
          done
              ? l10n.hrPresRecapStepStateDone
              : current
              ? l10n.hrPresRecapStepStateCurrent
              : l10n.hrPresRecapStepStateTodo,
        ),
        detail,
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Link(
                      visible: step.index > 0,
                      filled: step.index <= reached,
                    ),
                  ),
                  _Circle(
                    icon: done ? Icons.check : RecapStepTexts.icon(step),
                    done: done,
                    current: current,
                    failed: failed,
                    selected: selected,
                  ),
                  Expanded(
                    child: _Link(
                      visible: step != HrRecapStep.values.last,
                      filled: step.index < reached,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style:
                      (compact
                              ? AppTypography.labelSmall
                              : AppTypography.labelLarge)
                          .copyWith(color: ink, fontWeight: FontWeight.w600),
                ),
              ),
              if (!compact)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: failed
                          ? AppColors.presenceMarkAbsentInk
                          : current
                          ? AppColors.warningInk
                          : AppColors.textMutedAa,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La moitié de trait d'un côté d'une étape ; il se remplit d'un cran
/// par étape faite.
class _Link extends StatelessWidget {
  final bool visible;
  final bool filled;

  const _Link({required this.visible, required this.filled});

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      height: AppDimensions.hrPresRecapStepLine,
      color: AppColors.finFeesDateSoft,
      child: AnimatedFractionallySizedBox(
        duration: etDuration(context, AppMotion.modeSwitch),
        curve: AppMotion.outCurve,
        alignment: AlignmentDirectional.centerStart,
        widthFactor: filled ? 1 : 0,
        child: const ColoredBox(color: AppColors.vertSavane),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final IconData icon;
  final bool done;
  final bool current;
  final bool failed;
  final bool selected;

  const _Circle({
    required this.icon,
    required this.done,
    required this.current,
    required this.failed,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final fill = failed
        ? AppColors.presenceMarkAbsent
        : done
        ? AppColors.vertSavane
        : current
        ? AppColors.orDoux
        : AppColors.finFeesDateSoft;
    final ink = failed || done
        ? AppColors.textOnDark
        : current
        ? AppColors.financeInk
        : AppColors.textMutedAa;
    return RecapPulse(
      active: current && !failed,
      child: EtBump(
        trigger: done,
        duration: AppMotion.modeSwitch,
        child: Container(
          width: AppDimensions.hrPresRecapStepCircle,
          height: AppDimensions.hrPresRecapStepCircle,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            // L'étape ouverte se reconnaît à son anneau.
            border: selected
                ? Border.all(color: AppColors.surfaceRaised, width: 2)
                : null,
            boxShadow: selected
                ? [BoxShadow(color: done ? fill : ink, spreadRadius: 1.5)]
                : null,
          ),
          child: Icon(icon, size: AppSpacing.lg, color: ink),
        ),
      ),
    );
  }
}
