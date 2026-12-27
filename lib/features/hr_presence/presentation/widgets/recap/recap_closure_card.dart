import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/motion/et_resize.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_step_panel.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_step_texts.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_stepper.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Clôture du mois » : quatre étapes, chacune ouvre ce qu'il faut régler.
/// L'étape en cours est ouverte d'office ; on peut en regarder une autre.
class RecapClosureCard extends StatefulWidget {
  final HrPresenceRecapState state;
  final HrRecapClosing closing;

  const RecapClosureCard({
    super.key,
    required this.state,
    required this.closing,
  });

  @override
  State<RecapClosureCard> createState() => _RecapClosureCardState();
}

class _RecapClosureCardState extends State<RecapClosureCard> {
  HrRecapStep? _picked;
  bool _forward = true;

  @override
  void didUpdateWidget(RecapClosureCard old) {
    super.didUpdateWidget(old);
    // Un autre mois, ou une étape franchie : on suit la clôture.
    if (old.state.month != widget.state.month ||
        old.closing.current != widget.closing.current) {
      _picked = null;
      _forward = widget.closing.current.index >= old.closing.current.index;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final closing = widget.closing;
    final recap = closing.recap;
    final gestures = RecapGestures(context);
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    final texts = RecapStepTexts(closing: closing, canClose: gestures.canClose);
    final step = _picked ?? closing.current;
    void close() => unawaited(gestures.close(recap));
    // Le panneau de l'étape 3 porte déjà le bouton.
    final showButton =
        gestures.canClose &&
        !closing.isClosed &&
        !(closing.canClose && step == HrRecapStep.closed) &&
        (!compact || closing.canClose);
    final button = KubaButton(
      label: l10n.hrPresRecapCloseSend,
      icon: Icons.lock_outline,
      tone: KubaButtonTone.outline,
      quietWhenDisabled: true,
      height: AppDimensions.minTouchTarget,
      busy: widget.state.closingBusy,
      onPressed: closing.canClose ? close : null,
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.md : AppSpacing.sectionGap,
              vertical: AppSpacing.md,
            ),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [_head(l10n), if (showButton) button],
                  )
                : Row(
                    spacing: AppSpacing.md,
                    children: [
                      Expanded(child: _head(l10n)),
                      if (showButton) button,
                    ],
                  ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: EdgeInsets.all(
              compact ? AppSpacing.md : AppSpacing.sectionGap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                ?_notice(l10n),
                RecapStepper(
                  closing: closing,
                  texts: texts,
                  selected: step,
                  compact: compact,
                  onSelect: (value) => setState(() {
                    _forward = value.index >= step.index;
                    _picked = value;
                  }),
                ),
                EtResize(
                  duration: AppMotion.layout,
                  child: EtStepSwitcher(
                    stepKey: '${widget.state.month}-${step.name}',
                    forward: _forward,
                    child: RecapStepPanel(
                      state: widget.state,
                      closing: closing,
                      step: step,
                      heading: compact ? texts.detail(context, step) : null,
                      stacked: compact,
                      onClose: close,
                      onReopen: () => unawaited(gestures.reopen(recap)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _head(AppLocalizations l10n) => Row(
    children: [
      Container(
        width: AppDimensions.hrPresRecapCardIcon,
        height: AppDimensions.hrPresRecapCardIcon,
        decoration: const BoxDecoration(
          color: AppColors.bleuArdoiseSoft,
          borderRadius: AppRadius.brSm,
        ),
        child: const Icon(
          Icons.checklist_rounded,
          size: AppSpacing.lg,
          color: AppColors.bleuArdoise,
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.hrPresRecapCloseCard,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _progress(l10n),
          ],
        ),
      ),
    ],
  );

  /// Où en est la clôture. Une étape franchie s'annonce, avec celle qui
  /// s'ouvre.
  Widget _progress(AppLocalizations l10n) {
    final closing = widget.closing;
    final text = [
      l10n.hrPresRecapStepsDone(closing.doneCount),
      if (widget.state.isCurrentMonth && !closing.isClosed)
        l10n.hrPresRecapCurrentMonth,
    ].join(' · ');
    final next = closing.current;
    return Semantics(
      liveRegion: true,
      label: closing.doneCount == HrRecapStep.values.length
          ? text
          : [
              text,
              l10n.hrPresRecapStepA11y(
                next.index + 1,
                RecapStepTexts.label(l10n, next),
                l10n.hrPresRecapStepStateCurrent,
              ),
            ].join(' · '),
      excludeSemantics: true,
      child: Text(
        text,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    );
  }

  /// Une réouverture en attente, ou refusée : le motif du refus dit si
  /// recommencer a un sens.
  Widget? _notice(AppLocalizations l10n) {
    if (widget.closing.reopenPending) {
      return EteeloNotice.tinted(
        message: l10n.hrPresenceRecapReopenedOnTablet,
        icon: Icons.lock_open,
        ink: AppColors.presenceMarkLateInk,
        background: AppColors.presenceMarkLateSoft,
      );
    }
    if (!widget.closing.reopenRefused) return null;
    return EteeloNotice.tinted(
      message: switch (widget.closing.refusalCode) {
        'MONTH_REOPEN_FORBIDDEN' ||
        'HTTP_403' => l10n.hrPresenceRecapRefusedForbidden,
        'PAYROLL_ALREADY_VALIDATED' => l10n.hrPresenceRecapRefusedPayroll,
        'MONTH_REOPEN_OUT_OF_YEAR' => l10n.hrPresenceRecapRefusedOutOfYear,
        _ => l10n.hrPresenceRecapCloseRefused,
      },
      icon: Icons.sync_problem,
      ink: AppColors.presenceMarkAbsentInk,
      background: AppColors.presenceMarkAbsentSoft,
    );
  }
}
